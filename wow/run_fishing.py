#!/usr/bin/env python3
"""Prepare dependencies and the detected OS backend, then run fishing."""
from pathlib import Path
import subprocess
import sys


def run(command):
    subprocess.run([str(item) for item in command], check=True)


def main():
    root = Path(__file__).resolve().parent
    if sys.platform not in ('darwin', 'win32'):
        raise RuntimeError('This launcher supports macOS and Windows 11.')
    if sys.version_info < (3, 10):
        raise RuntimeError('Install Python 3.10 or newer, then retry.')
    args = sys.argv[1:]
    mode = 'fish'
    if args and args[0] in ('--alert-only', '--prepare-only'):
        mode = 'alert' if args.pop(0) == '--alert-only' else 'prepare'
    if args and args[0] in ('-h', '--help'):
        print('Usage: run_fishing [--alert-only|--prepare-only] [monitor options]\n'
              'Automatically prepares macOS or Windows 11 capture and fishing controls.\n'
              'Examples: --channel-seconds 30 --session-seconds 3600 --rise-db 12')
        return
    print('Detected ' + ('Windows 11: WASAPI output capture + SendInput.'
                         if sys.platform == 'win32' else 'macOS: ScreenCaptureKit + Quartz input.'), flush=True)
    venv = root / '.venv-audio'
    python = venv / ('Scripts/python.exe' if sys.platform == 'win32' else 'bin/python')
    if not python.is_file():
        run([sys.executable, '-m', 'venv', venv])
    run([python, '-m', 'pip', 'install', '--disable-pip-version-check',
         '-r', root / 'requirements-fishing.txt'])
    if sys.platform == 'darwin':
        source, binary = root / 'native_audio_capture.swift', root / 'native_audio_capture'
        if not binary.is_file() or source.stat().st_mtime > binary.stat().st_mtime:
            build = root / '.native-build'
            build.mkdir(exist_ok=True)
            run(['xcrun', 'swiftc', '-parse-as-library', '-module-cache-path', build / 'cache',
                 source, '-o', build / 'native_audio_capture'])
            (build / 'native_audio_capture').replace(binary)
    if mode == 'prepare':
        print('Dependencies and OS backend ready. No capture or keys started.')
        return
    print('Open WoW. Focus it with chat closed during the five-second countdown.\n'
          'Switch away or move the pointer to a primary-screen corner to stop fishing.', flush=True)
    if sys.platform == 'win32':
        print('Windows captures all apps on the default playback output. Escape stops fishing.', flush=True)
    options = ['monitor', '--native', '--verbose']
    if mode == 'fish':
        options.append('--fish')
    process = subprocess.Popen([str(python), str(root / 'audio_cue_monitor.py'), *options, *args])
    try:
        return process.wait()
    except KeyboardInterrupt:
        # The console also delivers Ctrl+C to the monitor; let its summary flush.
        try:
            return process.wait(timeout=5)
        except subprocess.TimeoutExpired:
            process.terminate()
            return process.wait()


if __name__ == '__main__':
    try:
        sys.exit(main() or 0)
    except (OSError, RuntimeError, subprocess.CalledProcessError) as error:
        print(f'Launcher error: {error}', file=sys.stderr)
        sys.exit(1)
