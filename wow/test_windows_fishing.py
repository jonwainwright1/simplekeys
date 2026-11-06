import contextlib
import ctypes
import io
from unittest import TestCase, main
from unittest.mock import Mock, patch

import numpy as np

from audio_cue_monitor import create_fishing_keys
from windows_fishing import INPUT, WindowsFishingKeys, WindowsInputStream, native_input_stream


class WindowsKeysTests(TestCase):
    def keys(self, executable='Wow.exe'):
        keys = WindowsFishingKeys.__new__(WindowsFishingKeys)
        keys.hold_seconds = .15
        keys.user32 = Mock()
        keys.kernel32 = Mock()
        keys.user32.GetForegroundWindow.return_value = 100

        def identify(window, pid):
            ctypes.cast(pid, ctypes.POINTER(ctypes.c_uint32))[0] = 123
            return 1

        def image(process, flags, path, size):
            path.value = 'C:\\Games\\World of Warcraft\\' + executable
            return 1

        def cursor(point):
            point._obj.x, point._obj.y = 100, 100
            return 1

        keys.user32.GetWindowThreadProcessId.side_effect = identify
        keys.kernel32.OpenProcess.return_value = 55
        keys.kernel32.QueryFullProcessImageNameW.side_effect = image
        keys.user32.GetAsyncKeyState.return_value = 0
        keys.user32.GetCursorPos.side_effect = cursor
        keys.user32.GetSystemMetrics.side_effect = lambda dimension: (1920, 1080)[dimension]
        keys.user32.SendInput.return_value = 1
        return keys

    def test_native_input_structure_matches_windows_abi(self):
        self.assertEqual(ctypes.sizeof(INPUT), 40 if ctypes.sizeof(ctypes.c_void_p) == 8 else 28)
        self.assertEqual(INPUT.data.offset, 8 if ctypes.sizeof(ctypes.c_void_p) == 8 else 4)

    def test_cast_and_reel_send_scan_codes_down_then_up(self):
        keys = self.keys()
        sent = []

        def send(count, pointer, size):
            event = ctypes.cast(pointer, ctypes.POINTER(INPUT)).contents
            sent.append((event.type, event.ki.wScan, event.ki.dwFlags, size))
            return 1

        keys.user32.SendInput.side_effect = send
        with patch('windows_fishing.time.sleep') as sleep, contextlib.redirect_stdout(io.StringIO()):
            keys.cast()
            keys.reel()
        self.assertEqual([(kind, code, flags) for kind, code, flags, _ in sent],
                         [(1, 7, 8), (1, 7, 10), (1, 22, 8), (1, 22, 10)])
        self.assertTrue(all(size == ctypes.sizeof(INPUT) for *_, size in sent))
        self.assertEqual(sleep.call_count, 2)

    def test_wrong_foreground_process_blocks_input_and_closes_handle(self):
        keys = self.keys('notepad.exe')
        with self.assertRaisesRegex(RuntimeError, 'lost focus'):
            keys.cast()
        keys.user32.SendInput.assert_not_called()
        keys.kernel32.CloseHandle.assert_called_once_with(55)

    def test_escape_blocks_keys(self):
        keys = self.keys()
        keys.user32.GetAsyncKeyState.return_value = -32768
        with self.assertRaisesRegex(RuntimeError, 'Escape'):
            keys.cast()
        keys.user32.SendInput.assert_not_called()

    def test_failed_send_is_reported(self):
        keys = self.keys()
        keys.user32.SendInput.return_value = 0
        with self.assertRaisesRegex(RuntimeError, 'rejected a keyboard event'):
            keys.cast()

    def test_interrupted_hold_still_releases(self):
        keys = self.keys()
        with patch('windows_fishing.time.sleep', side_effect=KeyboardInterrupt):
            with self.assertRaises(KeyboardInterrupt):
                keys.cast()
        self.assertEqual(keys.user32.SendInput.call_count, 2)


class WindowsAudioTests(TestCase):
    def setup_audio(self):
        audio = Mock()
        manager = audio.PyAudio.return_value
        manager.get_default_wasapi_loopback.return_value = {
            'name': 'Speakers [Loopback]', 'index': 8,
            'maxInputChannels': 2, 'defaultSampleRate': 44100}
        manager.open.return_value.is_active.return_value = True
        return audio, manager

    def test_loopback_uses_endpoint_rate_and_preserves_stereo(self):
        audio, manager = self.setup_audio()
        with patch.dict('sys.modules', {'pyaudiowpatch': audio}), \
                contextlib.redirect_stdout(io.StringIO()):
            with WindowsInputStream() as stream:
                self.assertEqual(stream.samplerate, 44100)
                callback = manager.open.call_args.kwargs['stream_callback']
                samples = np.array([[.1, -.1], [.2, -.2], [.3, -.3]], dtype='<f4')
                callback(samples.tobytes(), 3, None, 0)
                result, overflow = stream.read(2)
                np.testing.assert_array_equal(result, samples[:2])
                self.assertFalse(overflow)
                self.assertEqual(len(stream.pending), 1)
        kwargs = manager.open.call_args.kwargs
        self.assertEqual(kwargs['input_device_index'], 8)
        self.assertEqual(kwargs['rate'], 44100)
        manager.terminate.assert_called_once()
        manager.open.return_value.close.assert_called_once()

    def test_silent_output_returns_zeros_without_stalling_timers(self):
        audio, manager = self.setup_audio()
        with patch.dict('sys.modules', {'pyaudiowpatch': audio}), \
                contextlib.redirect_stdout(io.StringIO()):
            with WindowsInputStream() as stream:
                result, overflow = stream.read(8)
                self.assertEqual(result.shape, (8, 2))
                self.assertFalse(result.any())
                self.assertFalse(overflow)

    def test_open_failure_releases_manager(self):
        audio, manager = self.setup_audio()
        manager.open.side_effect = OSError('cannot open endpoint')
        with patch.dict('sys.modules', {'pyaudiowpatch': audio}):
            with self.assertRaises(OSError):
                WindowsInputStream().__enter__()
        manager.terminate.assert_called_once()

    def test_overflow_discards_stale_audio(self):
        audio, manager = self.setup_audio()
        with patch.dict('sys.modules', {'pyaudiowpatch': audio}), \
                contextlib.redirect_stdout(io.StringIO()):
            with WindowsInputStream() as stream:
                callback = manager.open.call_args.kwargs['stream_callback']
                packet = np.ones((8, 2), dtype='<f4').tobytes()
                for _ in range(33):
                    callback(packet, 8, None, 0)
                result, overflow = stream.read(8)
                self.assertTrue(overflow)
                self.assertFalse(result.any())
                self.assertTrue(stream.packets.empty())

    def test_backend_selection(self):
        self.assertIsInstance(native_input_stream('win32', 48000, 2048), WindowsInputStream)
        from native_audio_input import NativeInputStream
        self.assertIsInstance(native_input_stream('darwin', 48000, 2048), NativeInputStream)
        with patch('audio_cue_monitor.sys.platform', 'win32'), \
                patch('windows_fishing.WindowsFishingKeys') as backend:
            self.assertIs(create_fishing_keys(.2), backend.return_value)
            backend.assert_called_once_with(hold_seconds=.2)


if __name__ == '__main__':
    main()
