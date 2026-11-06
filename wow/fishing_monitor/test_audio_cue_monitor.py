import unittest
import contextlib
import io
import json
from pathlib import Path
import tempfile
from unittest.mock import Mock, patch

import numpy as np

from audio_cue_monitor import FishingKeys, LevelSpike, main


class LevelSpikeTests(unittest.TestCase):
    def warm(self, detector, amplitude=0.001):
        for _ in range(30):
            hit, _, _ = detector.update(np.full((2048, 2), amplitude), 2048 / 48000)
            self.assertFalse(hit)

    def test_rise_triggers_once_and_rearms_after_quiet(self):
        detector = LevelSpike()
        self.warm(detector)
        hits = [detector.update(np.full((2048, 2), 0.05), 2048 / 48000)[0]
                for _ in range(100)]
        self.assertEqual(sum(hits), 1)
        for _ in range(100):
            detector.update(np.full((2048, 2), 0.001), 2048 / 48000)
        self.assertTrue(detector.update(np.full((2048, 2), 0.05), 2048 / 48000)[0])

    def test_silence_and_tiny_noise_do_not_trigger(self):
        detector = LevelSpike()
        self.warm(detector, 0)
        self.assertFalse(detector.update(np.full((2048, 2), 1e-5), .04)[0])

    def test_level_drop_does_not_trigger(self):
        detector = LevelSpike()
        self.warm(detector, .05)
        self.assertFalse(detector.update(np.full((2048, 2), .001), .04)[0])

    def test_stereo_phase_does_not_cancel(self):
        detector = LevelSpike()
        self.warm(detector)
        stereo = np.tile([.05, -.05], (2048, 1))
        self.assertTrue(detector.update(stereo, .04)[0])

    def test_reset_requires_new_warmup(self):
        detector = LevelSpike()
        self.warm(detector)
        detector.reset()
        self.assertFalse(detector.update(np.full((2048, 2), .05), .04)[0])


class FishingKeysTests(unittest.TestCase):
    def make_keys(self):
        keys = FishingKeys.__new__(FishingKeys)
        keys.keyboard = Mock()
        keys.keyboard.FAILSAFE = True
        keys.workspace = Mock()
        keys.workspace.frontmostApplication.return_value.bundleIdentifier.return_value = (
            'com.blizzard.worldofwarcraft')
        keys.hold_seconds = .15
        return keys

    def test_holds_and_releases_binding(self):
        keys = self.make_keys()
        with patch('audio_cue_monitor.time.sleep') as sleep:
            keys.press('6')
        keys.keyboard.keyDown.assert_called_once_with('6', _pause=False)
        sleep.assert_called_once_with(.15)
        keys.keyboard.keyUp.assert_called_once_with('6', _pause=False)
        self.assertTrue(keys.keyboard.FAILSAFE)

    def test_interruption_releases_key(self):
        keys = self.make_keys()
        with patch('audio_cue_monitor.time.sleep', side_effect=KeyboardInterrupt):
            with self.assertRaises(KeyboardInterrupt):
                keys.press('u')
        keys.keyboard.keyUp.assert_called_once_with('u', _pause=False)
        self.assertTrue(keys.keyboard.FAILSAFE)

    def test_wrong_focus_sends_nothing(self):
        keys = self.make_keys()
        keys.workspace.frontmostApplication.return_value.bundleIdentifier.return_value = 'other'
        with self.assertRaises(RuntimeError):
            keys.press('u')
        keys.keyboard.keyDown.assert_not_called()

    def test_permission_denied_stops_before_sending_keys(self):
        keyboard, quartz, appkit = Mock(), Mock(), Mock()
        quartz.CGPreflightPostEventAccess.return_value = False
        with patch('audio_cue_monitor.sys.platform', 'darwin'), patch.dict(
                'sys.modules', {'pyautogui': keyboard, 'Quartz': quartz, 'AppKit': appkit}):
            with self.assertRaisesRegex(RuntimeError, 'macOS is blocking keyboard events'):
                FishingKeys()
        quartz.CGRequestPostEventAccess.assert_called_once()
        keyboard.keyDown.assert_not_called()


class FishingTimerTests(unittest.TestCase):
    def run_loop(self, sound_at=None, overflow=False, channel=3, session=9, hold=0,
                 stop_error=None, stop_at=2.75):
        clock = [0.0]
        events = []
        keys = Mock()
        def cast():
            events.append(('cast', clock[0]))
            clock[0] += hold
        keys.cast.side_effect = cast
        keys.reel.side_effect = lambda: events.append(('reel', clock[0]))
        stream = Mock()
        stream.__enter__ = Mock(return_value=stream)
        stream.__exit__ = Mock(return_value=False)

        def read(_):
            clock[0] += .25
            if stop_error is not None and clock[0] >= stop_at:
                raise stop_error
            return np.zeros((2048, 2)), overflow

        stream.read.side_effect = read
        detector = Mock()
        detector.update.side_effect = lambda *_: (clock[0] == sound_at, -20, 20)
        args = ['monitor', '--device', 'fake', '--fish', '--session-seconds', str(session)]
        if channel is not None:
            args.extend(['--channel-seconds', str(channel)])
        with tempfile.TemporaryDirectory() as directory, \
                patch('sys.argv', ['audio_cue_monitor.py'] + args +
                      ['--summary-file', str(Path(directory) / 'summary.jsonl')]), \
                patch('audio_cue_monitor.FishingKeys', return_value=keys), \
                patch('audio_cue_monitor.LevelSpike', return_value=detector), \
                patch('audio_cue_monitor.time.sleep'), \
                patch('audio_cue_monitor.time.monotonic', side_effect=lambda: clock[0]), \
                patch('sounddevice.InputStream', return_value=stream), \
                contextlib.redirect_stdout(io.StringIO()) as output, \
                contextlib.redirect_stderr(io.StringIO()):
            if stop_error is None:
                main()
            else:
                with self.assertRaises(type(stop_error)):
                    main()
            self.summary = json.loads((Path(directory) / 'summary.jsonl').read_text())
            self.summary_output = output.getvalue()
        return events

    def test_missing_cue_reels_at_deadline_then_recasts(self):
        self.assertEqual(self.run_loop(),
                         [('cast', 0), ('reel', 3), ('cast', 5), ('reel', 8)])

    def test_sound_cancels_old_deadline_and_new_cast_gets_new_timer(self):
        self.assertEqual(self.run_loop(sound_at=2.5),
                         [('cast', 0), ('reel', 2.5), ('cast', 4.5), ('reel', 7.5)])

    def test_overflow_does_not_prevent_fallback(self):
        self.assertEqual(self.run_loop(overflow=True),
                         [('cast', 0), ('reel', 3), ('cast', 5), ('reel', 8)])

    def test_default_wait_is_thirty_seconds(self):
        self.assertEqual(self.run_loop(channel=None, session=65),
                         [('cast', 0), ('reel', 30), ('cast', 32), ('reel', 62), ('cast', 64)])

    def test_timer_starts_after_cast_key_is_released(self):
        events = self.run_loop(channel=3, session=5, hold=.5)
        self.assertEqual(events, [('cast', 0), ('reel', 3.5)])

    def test_summary_counts_sound_reels_separately_from_fallbacks(self):
        self.run_loop(sound_at=2.5)
        self.assertEqual(self.summary['casts_sent'], 2)
        self.assertEqual(self.summary['sound_reels_sent'], 1)
        self.assertEqual(self.summary['fallback_reels_sent'], 1)
        self.assertEqual(self.summary['estimated_successful_catches'], 1)
        self.assertEqual(self.summary['estimated_success_percent'], 50)
        self.assertEqual(self.summary['unresolved_casts'], 0)
        self.assertFalse(self.summary['loot_verified'])
        self.assertIn('Estimated successful catches: 1/2 (50.0%)', self.summary_output)

    def test_ctrl_c_saves_summary(self):
        self.run_loop(sound_at=2.5, stop_error=KeyboardInterrupt())
        self.assertEqual(self.summary['status'], 'interrupted')
        self.assertEqual(self.summary['estimated_successful_catches'], 1)

    def test_error_saves_unresolved_cast_without_claiming_catch(self):
        self.run_loop(stop_error=RuntimeError('WoW lost focus'))
        self.assertEqual(self.summary['status'], 'error')
        self.assertEqual(self.summary['casts_sent'], 1)
        self.assertEqual(self.summary['estimated_successful_catches'], 0)
        self.assertEqual(self.summary['unresolved_casts'], 1)


if __name__ == '__main__':
    unittest.main()
