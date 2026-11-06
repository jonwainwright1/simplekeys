#!/usr/bin/env python3
"""Monitor sudden audio-level rises, optionally casting with 6 and reeling with U."""
import argparse
import datetime
import json
import math
from pathlib import Path
import sys
import time
import wave

import numpy as np

FRAME = 1024
HOP = 256


def features(samples):
    """Normalized log spectra, with 64 bands and ~5 ms frame steps at 48 kHz."""
    if len(samples) < FRAME:
        return np.empty((0, 64))
    frames = np.lib.stride_tricks.sliding_window_view(samples, FRAME)[::HOP]
    power = np.abs(np.fft.rfft(frames * np.hanning(FRAME)))[:, 1:513] ** 2
    bands = power.reshape(-1, 64, 8).mean(axis=2)
    # Relative floor makes the representation largely insensitive to volume.
    floor = np.maximum(bands.max(axis=1, keepdims=True) * 1e-5, 1e-20)
    result = np.log(np.maximum(bands, floor))
    result -= result.mean(axis=1, keepdims=True)
    return result / np.maximum(np.linalg.norm(result, axis=1, keepdims=True), 1e-12)


def best_match(samples, template):
    live = features(samples)
    count = len(template)
    if len(live) < count:
        return 0.0
    return max(float(np.sum(live[i:i + count] * template) / count)
               for i in range(len(live) - count + 1))


def load_wav(path, start, duration):
    with wave.open(str(path), 'rb') as source:
        rate = source.getframerate()
        channels = source.getnchannels()
        if source.getsampwidth() != 2 or source.getcomptype() != 'NONE':
            raise ValueError('Reference must be an uncompressed 16-bit PCM WAV.')
        samples = np.frombuffer(source.readframes(source.getnframes()), dtype='<i2')
    samples = samples.astype(np.float32).reshape(-1, channels).mean(axis=1) / 32768
    first = round(start * rate)
    last = len(samples) if duration is None else first + round(duration * rate)
    samples = samples[first:last]
    if not 0.1 <= len(samples) / rate <= 3:
        raise ValueError('Select a 0.1–3 second reference using --start/--duration.')
    if np.sqrt(np.mean(samples ** 2)) < 1e-5:
        raise ValueError('Reference is silent. Check audio routing or clip selection.')
    return rate, samples


def device_value(value):
    return int(value) if value and value.isdecimal() else value


class LevelSpike:
    """Compare block RMS with a rolling power baseline, in digital dBFS."""
    def __init__(self, rise_db=12, min_db=-45):
        self.rise_db = rise_db
        self.min_db = min_db
        self.reset()

    def reset(self):
        self.power = None
        self.elapsed = 0.0
        self.armed = True

    def update(self, audio, seconds):
        # Include all channels without canceling out-of-phase stereo signals.
        power = float(np.mean(np.asarray(audio, dtype=np.float64) ** 2))
        level = 10 * np.log10(max(power, 1e-12))
        if self.power is None:
            self.power = power
        baseline = 10 * np.log10(max(self.power, 1e-12))
        rise = float(level - baseline)
        self.elapsed += seconds
        if rise < self.rise_db / 2:
            self.armed = True
        hit = (self.elapsed >= 0.75 and self.armed
               and rise >= self.rise_db and level >= self.min_db)
        if hit:
            self.armed = False
        alpha = 1 - np.exp(-seconds / 0.5)
        self.power += alpha * (power - self.power)
        return hit, float(level), rise


class FishingKeys:
    """Send the user's bindings only while WoW is the frontmost Mac app."""
    def __init__(self, hold_seconds=0.15):
        if sys.platform != 'darwin':
            raise ValueError('--fish currently supports macOS only')
        import pyautogui
        import Quartz
        from AppKit import NSWorkspace
        if not Quartz.CGPreflightPostEventAccess():
            Quartz.CGRequestPostEventAccess()
            raise RuntimeError(
                'macOS is blocking keyboard events. In System Settings > Privacy & '
                'Security > Accessibility, enable the app running this command '
                '(for example Terminal, iTerm, VS Code, or Codex). If Python is '
                'listed separately, enable it too. Then quit/reopen the host app '
                'and rerun the launcher. No fishing keys were sent.')
        self.keyboard = pyautogui
        self.hold_seconds = hold_seconds
        self.workspace = NSWorkspace.sharedWorkspace()
        # Preserve PyAutoGUI's corner fail-safe.
        self.keyboard.FAILSAFE = True

    def check_focus(self):
        app = self.workspace.frontmostApplication()
        if app is None or app.bundleIdentifier() != 'com.blizzard.worldofwarcraft':
            raise RuntimeError('WoW lost focus. Fishing stopped; no more keys will be sent.')

    def check_stop(self):
        self.check_focus()
        self.keyboard.failSafeCheck()

    def cast(self):
        self.press('6')
        print('Sent cast: 6', flush=True)

    def reel(self):
        self.press('u')
        print('Sent reel: U', flush=True)

    def press(self, key):
        self.check_focus()
        self.keyboard.keyDown(key, _pause=False)
        try:
            time.sleep(self.hold_seconds)
        finally:
            # Always release even if the user hits the mouse-corner stop during
            # the hold; the fail-safe continues to protect all future key-downs.
            failsafe = self.keyboard.FAILSAFE
            try:
                self.keyboard.FAILSAFE = False
                self.keyboard.keyUp(key, _pause=False)
            finally:
                self.keyboard.FAILSAFE = failsafe


def create_fishing_keys(hold_seconds):
    if sys.platform == 'win32':
        from windows_fishing import WindowsFishingKeys
        return WindowsFishingKeys(hold_seconds=hold_seconds)
    if sys.platform == 'darwin':
        return FishingKeys(hold_seconds=hold_seconds)
    raise ValueError('Fishing controls support macOS and Windows 11 only.')


class SessionStats:
    """Count commands and save a clearly labeled estimate, including on errors."""
    def __init__(self, enabled, summary_file, channel_seconds):
        self.enabled = enabled
        self.summary_file = Path(summary_file).expanduser()
        self.channel_seconds = channel_seconds
        self.casts = 0
        self.sound_reels = 0
        self.fallback_reels = 0

    def __enter__(self):
        self.started = time.monotonic()
        self.started_at = datetime.datetime.now(datetime.timezone.utc).isoformat()
        return self

    def __exit__(self, exc_type, exc, traceback):
        if not self.enabled:
            return False
        elapsed = max(0.0, time.monotonic() - self.started)
        estimated = self.sound_reels
        unresolved = max(0, self.casts - self.sound_reels - self.fallback_reels)
        percent = 100 * estimated / self.casts if self.casts else 0.0
        status = 'completed' if exc_type is None else (
            'interrupted' if issubclass(exc_type, KeyboardInterrupt) else 'error')
        result = {
            'started_at_utc': self.started_at,
            'ended_at_utc': datetime.datetime.now(datetime.timezone.utc).isoformat(),
            'status': status,
            'duration_seconds': round(elapsed, 2),
            'casts_sent': self.casts,
            'sound_reels_sent': self.sound_reels,
            'fallback_reels_sent': self.fallback_reels,
            'unresolved_casts': unresolved,
            'estimated_successful_catches': estimated,
            'estimated_success_percent': round(percent, 1),
            'channel_seconds': self.channel_seconds,
            'platform': sys.platform,
            'loot_verified': False,
        }
        print(f'\nSession summary ({status}, {elapsed:.1f}s)\n'
              f'  Casts sent: {self.casts}\n'
              f'  Sound-triggered reels: {self.sound_reels}\n'
              f'  Fallback reels: {self.fallback_reels}\n'
              f'  Unresolved casts at stop: {unresolved}\n'
              f'  Estimated successful catches: {estimated}/{self.casts} ({percent:.1f}%)\n'
              '  Estimate counts sound-triggered reels only; loot is not verified.', flush=True)
        try:
            with self.summary_file.open('a', encoding='utf-8') as output:
                output.write(json.dumps(result, allow_nan=False) + '\n')
            print(f'  Summary saved: {self.summary_file.resolve()}', flush=True)
        except OSError as error:
            print(f'Could not save session summary: {error}', file=sys.stderr)
        return False


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    sub = parser.add_subparsers(dest='command', required=True)
    sub.add_parser('devices', help='List audio inputs and outputs')
    record = sub.add_parser('record', help='Record input as a 16-bit PCM WAV')
    record.add_argument('output')
    record.add_argument('--seconds', type=float, default=8)
    record.add_argument('--rate', type=int, default=48000)
    monitor = sub.add_parser('monitor', help='Watch for loudness rises; no recording required')
    monitor.add_argument('reference', nargs='?', help='Optional WAV for template matching instead')
    monitor.add_argument('--rise-db', type=float, default=12,
                         help='Required rise over rolling background level (default 12 dB)')
    monitor.add_argument('--min-db', type=float, default=-45,
                         help='Minimum trigger level in dBFS (default -45)')
    monitor.add_argument('--rate', type=int, default=48000)
    monitor.add_argument('--native', action='store_true',
                         help='Auto-select macOS WoW capture or Windows playback loopback')
    monitor.add_argument('--start', type=float, default=0)
    monitor.add_argument('--duration', type=float)
    monitor.add_argument('--threshold', type=float, default=0.85)
    monitor.add_argument('--cooldown', type=float, default=2)
    monitor.add_argument('--min-rms', type=float, default=0.0001)
    monitor.add_argument('--verbose', action='store_true', help='Show scores for tuning')
    monitor.add_argument('--fish', action='store_true',
                         help='macOS/Windows 11: cast with 6, reel with U, then recast')
    monitor.add_argument('--key-hold', type=float, default=0.15,
                         help='Hold fishing keys for this many seconds (default 0.15)')
    monitor.add_argument('--channel-seconds', type=float, default=30,
                         help='Fallback: reel this many seconds after casting if no cue (default 30)')
    monitor.add_argument('--session-seconds', type=float, default=300,
                         help='Stop monitoring after this many seconds (default 300)')
    monitor.add_argument('--summary-file', default=str(Path(__file__).with_name('fishing_sessions.jsonl')),
                         help='Append fishing session counts to this JSONL file')
    for command in (record, monitor):
        command.add_argument('--device', help='Input index or name; unnecessary with --native')
        command.add_argument('--channels', type=int, default=2,
                             help='Input channels (use 1 for a mono microphone)')
    args = parser.parse_args()
    if args.command == 'monitor' and args.device is None:
        args.native = True
    # Import here so the matching code can be tested without audio hardware.
    import sounddevice as sd
    if args.command == 'devices':
        print(sd.query_devices())
        return
    device = device_value(args.device)
    if args.device is None and (args.command == 'record' or not args.native):
        parser.error('Supply --device or use monitor --native')
    if args.command == 'monitor' and args.native and args.device is not None:
        parser.error('Choose either --native or --device')
    if args.channels < 1:
        parser.error('--channels must be positive')
    if args.command == 'record':
        if not 0 < args.seconds <= 60 or not 8000 <= args.rate <= 192000:
            parser.error('Use 0 < --seconds <= 60 and 8000 <= --rate <= 192000')
        print(f'Recording {args.seconds:g} seconds now. Trigger the cue.', flush=True)
        audio = sd.rec(round(args.seconds * args.rate), samplerate=args.rate,
                       channels=args.channels, device=device, dtype='float32')
        sd.wait()
        with wave.open(args.output, 'wb') as output:
            output.setnchannels(args.channels)
            output.setsampwidth(2)
            output.setframerate(args.rate)
            output.writeframes((np.clip(audio, -1, 1) * 32767).astype('<i2').tobytes())
        print(f'Saved {args.output}')
        return
    if (not 0 < args.threshold <= 1 or args.cooldown < 0 or args.start < 0
            or args.min_rms < 0 or args.session_seconds <= 0
            or not 0 < args.rise_db <= 120 or not -120 <= args.min_db <= 0
            or not 8000 <= args.rate <= 192000
            or not 0.03 <= args.key_hold <= 1
            or not math.isfinite(args.channel_seconds) or args.channel_seconds <= 2
            or (args.duration is not None and args.duration <= 0)):
        parser.error('Invalid threshold, cooldown, clip selection, or minimum RMS')
    detector = LevelSpike(args.rise_db, args.min_db)
    rate = args.rate
    reference = np.empty(0)
    template = None
    if args.reference:
        rate, reference = load_wav(args.reference, args.start, args.duration)
        template = features(reference)
    block = HOP * 8
    capacity = len(reference) + block + FRAME
    buffer = np.empty(0, dtype=np.float32)
    last_alert = float('-inf')
    last_status = 0.0
    keys = create_fishing_keys(args.key_hold) if args.fish else None
    if keys:
        print('Fishing mode: 6 casts, U reels. Focus WoW with chat closed within 5 seconds.\n'
              'Switch away from WoW or move the pointer to a screen corner to stop.\n'
              + ('macOS Accessibility access is needed for the terminal/Python host.'
                 if sys.platform == 'darwin' else 'Windows: Escape also stops fishing.'), flush=True)
        time.sleep(5)
    print('Listening locally. Ctrl+C stops. Alerts appear in this terminal.', flush=True)
    if args.native:
        from windows_fishing import native_input_stream
        audio_input = native_input_stream(sys.platform, rate, block)
    else:
        audio_input = sd.InputStream(device=device, samplerate=rate, channels=args.channels,
                                     dtype='float32', blocksize=block, latency='low')
    with SessionStats(bool(keys), args.summary_file, args.channel_seconds) as stats, audio_input as stream:
        # WASAPI uses the playback endpoint's native rate (often 44.1/48 kHz).
        actual_rate = getattr(stream, 'samplerate', rate) if args.native else rate
        if actual_rate != rate:
            if len(reference):
                old_positions = np.arange(len(reference)) / rate
                new_positions = np.arange(round(len(reference) * actual_rate / rate)) / actual_rate
                reference = np.interp(new_positions, old_positions, reference).astype(np.float32)
                template = features(reference)
            rate = actual_rate
            capacity = len(reference) + block + FRAME
        started = time.monotonic()
        recast_at = None
        reel_at = None
        ignore_until = started
        if keys:
            keys.cast()
            stats.casts += 1
            cast_finished = time.monotonic()
            reel_at = cast_finished + args.channel_seconds
            ignore_until = cast_finished + 2
            print(f'Fallback reel in {args.channel_seconds:g}s unless a sound triggers first.', flush=True)
        while True:
            audio, overflow = stream.read(block)
            if time.monotonic() - started >= args.session_seconds:
                print('Monitoring session finished.', flush=True)
                return
            if keys:
                keys.check_stop()
                now = time.monotonic()
                if now - started >= args.session_seconds:
                    print('Fishing session finished.', flush=True)
                    return
                if recast_at is not None and now >= recast_at:
                    keys.cast()
                    stats.casts += 1
                    cast_finished = time.monotonic()
                    reel_at = cast_finished + args.channel_seconds
                    detector.reset()
                    recast_at = None
                    ignore_until = cast_finished + 2
                    print(f'Fallback reel in {args.channel_seconds:g}s unless a sound triggers first.',
                          flush=True)
                if reel_at is not None and now >= reel_at:
                    print(f'Channel timer expired ({args.channel_seconds:g}s); attempting U to reel.',
                          flush=True)
                    keys.reel()
                    stats.fallback_reels += 1
                    reel_at = None
                    recast_at = time.monotonic() + 2
                    buffer = np.empty(0, dtype=np.float32)
                    continue
                if recast_at is not None or now < ignore_until:
                    buffer = np.empty(0, dtype=np.float32)
                    detector.update(audio, block / rate)
                    continue
            if overflow:
                print('Audio overflow: dropped input; resetting match buffer.', file=sys.stderr)
                buffer = np.empty(0, dtype=np.float32)
                detector.reset()
                continue
            mono = audio.mean(axis=1)
            buffer = np.concatenate((buffer, mono))[-capacity:]
            rms = float(np.sqrt(np.mean(mono ** 2)))
            hit, level, rise = detector.update(audio, block / rate)
            detail = f'level={level:.1f} dBFS rise={rise:+.1f} dB'
            if template is not None:
                score = best_match(buffer, template) if rms >= args.min_rms else 0.0
                hit = score >= args.threshold
                detail = f'score={score:.3f} rms={rms:.5f}'
            now = time.monotonic()
            if hit and now - last_alert >= args.cooldown:
                timestamp = datetime.datetime.now().strftime('%H:%M:%S')
                print(f'\n*** {timestamp} SOUND CUE DETECTED — {detail} ***', flush=True)
                last_alert = now
                buffer = np.empty(0, dtype=np.float32)
                if keys:
                    keys.reel()
                    stats.sound_reels += 1
                    reel_at = None
                    recast_at = time.monotonic() + 2
            if args.verbose and now - last_status >= 0.5:
                print(detail, flush=True)
                last_status = now


if __name__ == '__main__':
    try:
        main()
    except KeyboardInterrupt:
        print('\nStopped.')
    except Exception as error:
        print(f'Error: {error}', file=sys.stderr)
        sys.exit(1)
