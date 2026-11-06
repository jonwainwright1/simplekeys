"""Windows 11 WASAPI output capture and native, foreground-checked SendInput."""
import ctypes
import ntpath
import queue
import sys
import threading
import time

import numpy as np


class KEYBDINPUT(ctypes.Structure):
    _fields_ = [('wVk', ctypes.c_uint16), ('wScan', ctypes.c_uint16),
                ('dwFlags', ctypes.c_uint32), ('time', ctypes.c_uint32),
                ('dwExtraInfo', ctypes.c_size_t)]


class MOUSEINPUT(ctypes.Structure):
    _fields_ = [('dx', ctypes.c_int32), ('dy', ctypes.c_int32),
                ('mouseData', ctypes.c_uint32), ('dwFlags', ctypes.c_uint32),
                ('time', ctypes.c_uint32), ('dwExtraInfo', ctypes.c_size_t)]


class HARDWAREINPUT(ctypes.Structure):
    _fields_ = [('uMsg', ctypes.c_uint32), ('wParamL', ctypes.c_uint16),
                ('wParamH', ctypes.c_uint16)]


class INPUTUNION(ctypes.Union):
    _fields_ = [('ki', KEYBDINPUT), ('mi', MOUSEINPUT), ('hi', HARDWAREINPUT)]


class INPUT(ctypes.Structure):
    _anonymous_ = ('data',)
    _fields_ = [('type', ctypes.c_uint32), ('data', INPUTUNION)]


class POINT(ctypes.Structure):
    _fields_ = [('x', ctypes.c_int32), ('y', ctypes.c_int32)]


class WindowsFishingKeys:
    def __init__(self, hold_seconds=0.15):
        self.hold_seconds = hold_seconds
        self.user32 = ctypes.WinDLL('user32', use_last_error=True)
        self.kernel32 = ctypes.WinDLL('kernel32', use_last_error=True)
        self.user32.SendInput.argtypes = [ctypes.c_uint32, ctypes.POINTER(INPUT), ctypes.c_int]
        self.user32.SendInput.restype = ctypes.c_uint32
        self.user32.GetForegroundWindow.restype = ctypes.c_void_p
        self.user32.GetWindowThreadProcessId.argtypes = [ctypes.c_void_p,
                                                        ctypes.POINTER(ctypes.c_uint32)]
        self.user32.GetWindowThreadProcessId.restype = ctypes.c_uint32
        self.user32.GetAsyncKeyState.argtypes = [ctypes.c_int]
        self.user32.GetAsyncKeyState.restype = ctypes.c_int16
        self.user32.GetCursorPos.argtypes = [ctypes.POINTER(POINT)]
        self.user32.GetCursorPos.restype = ctypes.c_int32
        self.user32.GetSystemMetrics.argtypes = [ctypes.c_int]
        self.user32.GetSystemMetrics.restype = ctypes.c_int
        self.kernel32.OpenProcess.argtypes = [ctypes.c_uint32, ctypes.c_int32, ctypes.c_uint32]
        self.kernel32.OpenProcess.restype = ctypes.c_void_p
        self.kernel32.QueryFullProcessImageNameW.argtypes = [ctypes.c_void_p, ctypes.c_uint32,
                                                           ctypes.c_wchar_p,
                                                           ctypes.POINTER(ctypes.c_uint32)]
        self.kernel32.QueryFullProcessImageNameW.restype = ctypes.c_int32
        self.kernel32.CloseHandle.argtypes = [ctypes.c_void_p]
        self.kernel32.CloseHandle.restype = ctypes.c_int32

    def check_focus(self):
        window = self.user32.GetForegroundWindow()
        pid = ctypes.c_uint32()
        if not window or not self.user32.GetWindowThreadProcessId(window, ctypes.byref(pid)):
            raise RuntimeError('Cannot identify the foreground app; fishing stopped.')
        process = self.kernel32.OpenProcess(0x1000, False, pid.value)
        if not process:
            raise RuntimeError('Cannot inspect foreground app; run WoW and this script normally, without administrator elevation.')
        try:
            size = ctypes.c_uint32(32768)
            path = ctypes.create_unicode_buffer(size.value)
            if not self.kernel32.QueryFullProcessImageNameW(process, 0, path, ctypes.byref(size)):
                raise RuntimeError('Cannot identify foreground executable; fishing stopped.')
            if ntpath.basename(path.value).lower() not in {
                    'wow.exe', 'wowclassic.exe', 'wow-64.exe', 'wowclassic-64.exe'}:
                raise RuntimeError('WoW lost focus. Fishing stopped; no more keys will be sent.')
        finally:
            self.kernel32.CloseHandle(process)

    def check_stop(self):
        if self.user32.GetAsyncKeyState(0x1B) & 0x8000:
            raise RuntimeError('Escape pressed; fishing stopped.')
        point = POINT()
        if not self.user32.GetCursorPos(ctypes.byref(point)):
            raise RuntimeError('Cannot check pointer stop position; fishing stopped.')
        width, height = self.user32.GetSystemMetrics(0), self.user32.GetSystemMetrics(1)
        if point.x in (0, width - 1) and point.y in (0, height - 1):
            raise RuntimeError('Pointer reached a primary-screen corner; fishing stopped.')
        self.check_focus()

    def send(self, scan_code, release=False):
        event = INPUT(type=1, ki=KEYBDINPUT(wScan=scan_code,
                                         dwFlags=0x0008 | (0x0002 if release else 0)))
        if self.user32.SendInput(1, ctypes.byref(event), ctypes.sizeof(INPUT)) != 1:
            raise RuntimeError('Windows rejected a keyboard event. Run WoW and the script at the same privilege level (normally both non-administrator).')

    def press(self, scan_code):
        self.check_stop()
        self.send(scan_code)
        try:
            time.sleep(self.hold_seconds)
        finally:
            self.send(scan_code, release=True)

    def cast(self):
        self.press(0x07)  # Physical US keyboard position of 6.
        print('Sent cast: 6', flush=True)

    def reel(self):
        self.press(0x16)  # Physical US keyboard position of U.
        print('Sent reel: U', flush=True)


class WindowsInputStream:
    """Capture the default Windows playback device, never the microphone."""
    def __init__(self, blocksize=2048):
        self.blocksize = blocksize
        self.manager = None
        self.stream = None
        self.packets = queue.Queue(maxsize=32)
        self.overflow = threading.Event()

    def __enter__(self):
        import pyaudiowpatch as audio
        self.manager = audio.PyAudio()
        try:
            device = self.manager.get_default_wasapi_loopback()
            self.channels = int(device['maxInputChannels'])
            self.samplerate = int(device['defaultSampleRate'])
            if self.channels < 1:
                raise RuntimeError('Default playback device has no WASAPI loopback channels.')
            self.pending = np.empty((0, self.channels), dtype=np.float32)

            def callback(data, count, timing, status):
                if status:
                    self.overflow.set()
                if data:
                    packet = np.frombuffer(data, dtype='<f4').reshape(-1, self.channels).copy()
                    try:
                        self.packets.put_nowait(packet)
                    except queue.Full:
                        self.overflow.set()
                        # Keep current audio, rather than building up delayed bites.
                        try:
                            self.packets.get_nowait()
                        except queue.Empty:
                            pass
                        self.packets.put_nowait(packet)
                return None, audio.paContinue

            self.stream = self.manager.open(format=audio.paFloat32, input=True,
                                            channels=self.channels, rate=self.samplerate,
                                            input_device_index=int(device['index']),
                                            frames_per_buffer=self.blocksize,
                                            stream_callback=callback)
            print(f'Windows WASAPI capture: {device["name"]}, {self.samplerate} Hz.\n'
                  'Captures ALL apps on this output; route WoW here and silence other apps.', flush=True)
            return self
        except BaseException:
            self.__exit__(*sys.exc_info())
            raise

    def read(self, frames):
        if self.overflow.is_set():
            self.overflow.clear()
            self.pending = np.empty((0, self.channels), dtype=np.float32)
            while True:
                try:
                    self.packets.get_nowait()
                except queue.Empty:
                    break
            return np.zeros((frames, self.channels), dtype=np.float32), True
        deadline = time.monotonic() + frames / self.samplerate
        while len(self.pending) < frames:
            if not self.stream.is_active():
                raise RuntimeError('Windows loopback stream stopped; check the playback device.')
            try:
                packet = self.packets.get(timeout=max(0, deadline - time.monotonic()))
                self.pending = np.concatenate((self.pending, packet))
            except queue.Empty:
                # WASAPI may send no packets when nothing is playing. Return
                # timed silence so focus checks and the reel timer keep running.
                self.pending = np.concatenate((self.pending, np.zeros(
                    (frames - len(self.pending), self.channels), dtype=np.float32)))
                break
        result, self.pending = self.pending[:frames], self.pending[frames:]
        overflow = self.overflow.is_set()
        self.overflow.clear()
        return result, overflow

    def __exit__(self, *exc):
        try:
            if self.stream is not None:
                try:
                    self.stream.stop_stream()
                finally:
                    self.stream.close()
        finally:
            if self.manager is not None:
                self.manager.terminate()


def native_input_stream(platform, samplerate, blocksize):
    if platform == 'win32':
        return WindowsInputStream(blocksize=blocksize)
    if platform == 'darwin':
        from native_audio_input import NativeInputStream
        return NativeInputStream(samplerate=samplerate)
    raise ValueError('Native capture supports macOS and Windows 11 only.')
