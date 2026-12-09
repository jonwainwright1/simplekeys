"""Detect calibrated hammer impacts from Windows playback audio."""

import time

import numpy as np
import pyaudiowpatch as pa


IMPACT_THRESHOLD = 240
IMPACT_GAP_BLOCKS = 65
FIRST_SWING_TIMEOUT = 0.95
REPEATED_SWING_TIMEOUT = 1.05


class ImpactCounter:
    def __init__(self, rate, channels):
        self.channels = channels
        self.frame_size = rate // 100
        self.pending = np.empty((0, channels), dtype=np.float32)
        self.index = 0
        self.last_impact = -IMPACT_GAP_BLOCKS
        self.count = 0

    def feed(self, data):
        samples = np.frombuffer(data, np.int16).reshape(-1, self.channels)
        self.pending = np.concatenate((self.pending, samples))
        blocks = (len(self.pending) - 1) // self.frame_size
        if blocks <= 0:
            return
        consumed = blocks * self.frame_size
        diff = np.diff(self.pending[:consumed + 1], axis=0)
        levels = np.sqrt(np.mean(
            diff.reshape(blocks, self.frame_size, self.channels) ** 2, axis=(1, 2)
        ))
        for offset in np.flatnonzero(levels >= IMPACT_THRESHOLD):
            index = self.index + int(offset)
            if index - self.last_impact >= IMPACT_GAP_BLOCKS:
                self.last_impact = index
                self.count += 1
        self.index += blocks
        self.pending = self.pending[consumed:]


class HammerAudio:
    def __enter__(self):
        self.audio = pa.PyAudio()
        try:
            device = self.audio.get_default_wasapi_loopback()
            self.rate = int(device["defaultSampleRate"])
            self.channels = device["maxInputChannels"]
        except Exception:
            self.audio.terminate()
            raise
        return self

    def __exit__(self, *_):
        self.audio.terminate()

    def swing(self, click, window, target, batch_size=8, should_stop=None):
        counter = ImpactCounter(self.rate, self.channels)
        with self.audio.open(
            format=pa.paInt16, channels=self.channels, rate=self.rate, input=True,
            input_device_index=self.audio.get_default_wasapi_loopback()["index"],
            frames_per_buffer=512,
        ) as stream:
            last_hit = time.monotonic()
            quiet = False

            def stop_swing():
                nonlocal last_hit, quiet
                available = stream.get_read_available()
                if available:
                    before = counter.count
                    counter.feed(stream.read(available, exception_on_overflow=False))
                    if counter.count > before:
                        last_hit = time.monotonic()
                timeout = REPEATED_SWING_TIMEOUT if counter.count else FIRST_SWING_TIMEOUT
                quiet = time.monotonic() - last_hit >= timeout
                return counter.count >= batch_size or quiet or (
                    should_stop is not None and should_stop()
                )

            click(window, *target, hold=max(12, batch_size * 1.1), until=stop_swing)
        return counter.count, quiet
