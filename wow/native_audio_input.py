"""Subprocess adapter for the bundled audio-only ScreenCaptureKit helper."""
import os
from pathlib import Path
import select
import subprocess
import sys
import time

import numpy as np


class NativeInputStream:
    def __init__(self, samplerate=48000, bundle='com.blizzard.worldofwarcraft'):
        self.rate = samplerate
        self.bundle = bundle
        self.process = None

    def __enter__(self):
        if sys.platform != 'darwin':
            raise RuntimeError('Native system capture requires macOS')
        binary = Path(__file__).resolve().with_name('native_audio_capture')
        if not binary.is_file():
            raise RuntimeError('Build the native helper first; see AUDIO_MONITOR.md')
        self.process = subprocess.Popen([str(binary), self.bundle, str(self.rate)],
                                        stdout=subprocess.PIPE, bufsize=0)
        return self

    def read(self, frames):
        remaining = frames * 4
        chunks = []
        deadline = time.monotonic() + 15
        while remaining:
            wait = deadline - time.monotonic()
            if wait <= 0 or not select.select([self.process.stdout], [], [], wait)[0]:
                raise RuntimeError('No native audio arrived for 15 seconds. Check capture permission and WoW audio.')
            data = os.read(self.process.stdout.fileno(), remaining)
            if not data:
                raise RuntimeError('Native audio helper exited. See its diagnostic message above.')
            chunks.append(data)
            remaining -= len(data)
        return np.frombuffer(b''.join(chunks), dtype='<f4').reshape(-1, 1), False

    def __exit__(self, *exc):
        if self.process is not None:
            if self.process.poll() is None:
                self.process.terminate()
            try:
                self.process.wait(timeout=3)
            except subprocess.TimeoutExpired:
                self.process.kill()
                self.process.wait()
            self.process.stdout.close()
