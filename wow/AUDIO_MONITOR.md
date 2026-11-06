On macOS, this command prepares dependencies, builds native WoW audio capture, and runs five minutes of fishing with 6/U, a 30-second fallback, and a saved session summary. Requires Python 3.10+ and Xcode Command Line Tools. Focus WoW with chat closed during the countdown; switch away to stop. Allow recording and Accessibility permissions if prompted.

```sh
bash /Users/scalarmac/code/misc/run_fishing.sh
```

On Windows 11, this command prepares dependencies and runs the same fishing loop using WASAPI default speaker/headphone capture and native SendInput. Run it in PowerShell from the folder containing the copied scripts, with Python 3.10+ installed. All apps playing through that output can trigger a reel; WoW must use that output. Focus WoW with chat closed during the countdown; Escape or switching away stops fishing. Run WoW and the script at the same privilege level, normally neither as administrator.

```powershell
.\run_fishing.cmd
```

