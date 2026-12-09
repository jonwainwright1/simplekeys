"""Desktop runner for the Foxhole salvage scripts."""

import os
from pathlib import Path
from queue import Empty, Queue
import subprocess
import sys
import tempfile
from threading import Thread
import tkinter as tk
from tkinter import ttk
from tkinter.scrolledtext import ScrolledText


SCRIPTS = Path(__file__).resolve().parent
class Runner:
    def __init__(self, window):
        self.window = window
        self.process = None
        self.stop_dir = None
        self.messages = Queue()
        self.closing = False
        self.minutes = tk.StringVar(value="15")
        self.slots = tk.StringVar(value="6")
        self.failures = tk.StringVar(value="3")
        self.station_direction = tk.StringVar(value="Right")
        self.travel_seconds = tk.StringVar(value="15")
        self.status = tk.StringVar(value="Ready")

        window.title("Foxhole salvage runner")
        window.geometry("680x440")
        window.minsize(560, 350)
        window.protocol("WM_DELETE_WINDOW", self.close)
        panel = ttk.Frame(window, padding=14)
        panel.pack(fill="both", expand=True)
        panel.columnconfigure(1, weight=1)
        panel.rowconfigure(5, weight=1)
        ttk.Label(
            panel, wraplength=520, justify="left",
            text="Equip your hammer, close menus, and stand where Foxhole shows "
                 "“Press E to use Resource Transfer Station.” Set the station's direction "
                 "from the green piles as seen on screen. Click Start and switch to Foxhole "
                 "within 4 seconds. Press F8 in Foxhole to return and unload early.",
        ).grid(row=0, column=0, columnspan=3, sticky="w", pady=(0, 10))
        options = ttk.Frame(panel)
        options.grid(row=1, column=0, columnspan=3, sticky="w")
        ttk.Label(options, text="Minutes (0 = no timer)").pack(side="left")
        self.limit = ttk.Spinbox(options, from_=0, to=240, textvariable=self.minutes, width=5)
        self.limit.pack(side="left", padx=(6, 16))
        ttk.Label(options, text="Unload at occupied slots").pack(side="left")
        self.threshold = ttk.Combobox(options, values=("6", "7"), textvariable=self.slots, width=3)
        self.threshold.pack(side="left", padx=6)
        retry_options = ttk.Frame(panel)
        retry_options.grid(row=2, column=0, columnspan=3, sticky="w", pady=(6, 0))
        ttk.Label(retry_options, text="Consecutive failures (0 = keep retrying)").pack(side="left")
        self.retry_limit = ttk.Spinbox(retry_options, from_=0, to=999, width=5,
                                      textvariable=self.failures)
        self.retry_limit.pack(side="left", padx=6)
        travel_options = ttk.Frame(panel)
        travel_options.grid(row=3, column=0, columnspan=3, sticky="w", pady=(6, 0))
        ttk.Label(travel_options, text="Drop station direction").pack(side="left")
        self.direction = ttk.Combobox(travel_options, values=("Up", "Right", "Down", "Left"),
                                      textvariable=self.station_direction, width=6)
        self.direction.pack(side="left", padx=(6, 16))
        ttk.Label(travel_options, text="Travel limit (seconds)").pack(side="left")
        self.travel_limit = ttk.Spinbox(travel_options, from_=1, to=120, width=5,
                                       textvariable=self.travel_seconds)
        self.travel_limit.pack(side="left", padx=6)
        actions = ttk.Frame(panel)
        actions.grid(row=4, column=0, columnspan=3, sticky="ew", pady=10)
        self.start_button = ttk.Button(actions, text="Start", command=self.start)
        self.start_button.pack(side="left")
        self.stop_button = ttk.Button(actions, text="Stop immediately", command=self.stop)
        self.stop_button.pack(side="left", padx=8)
        ttk.Label(actions, textvariable=self.status).pack(side="left")
        ttk.Button(actions, text="Clear log", command=self.clear_log).pack(side="right")
        self.log = ScrolledText(panel, height=10, wrap="word", state="disabled")
        self.log.grid(row=5, column=0, columnspan=3, sticky="nsew")
        self.update_controls()
        window.after(75, self.poll)

    def update_controls(self):
        running = self.process is not None
        self.limit.configure(state="disabled" if running else "normal")
        self.threshold.configure(state="disabled" if running else "readonly")
        self.retry_limit.configure(state="disabled" if running else "normal")
        self.direction.configure(state="disabled" if running else "readonly")
        self.travel_limit.configure(state="disabled" if running else "normal")
        self.start_button.configure(state="disabled" if running else "normal")
        self.stop_button.configure(state="normal" if running else "disabled")

    def append(self, line):
        self.log.configure(state="normal")
        self.log.insert("end", line)
        self.log.see("end")
        self.log.configure(state="disabled")

    def clear_log(self):
        self.log.configure(state="normal")
        self.log.delete("1.0", "end")
        self.log.configure(state="disabled")

    def start(self):
        try:
            valid_minutes = 0 <= float(self.minutes.get()) <= 240
        except ValueError:
            valid_minutes = False
        if not valid_minutes:
            self.status.set("Enter a duration from 0 to 240 minutes")
            return
        try:
            failure_limit = int(self.failures.get())
        except ValueError:
            failure_limit = -1
        if failure_limit < 0:
            self.status.set("Enter a whole number of failures, 0 or greater")
            return
        try:
            valid_travel = 1 <= float(self.travel_seconds.get()) <= 120
        except ValueError:
            valid_travel = False
        if not valid_travel:
            self.status.set("Enter a travel limit from 1 to 120 seconds")
            return
        command = [sys.executable, "-u", str(SCRIPTS / "salvage_cycle.py"),
                   "--minutes", self.minutes.get(), "--deposit-slots", self.slots.get(),
                   "--max-failures", str(failure_limit),
                   "--station-direction", self.station_direction.get().lower(),
                   "--travel-seconds", self.travel_seconds.get()]
        self.stop_dir = tempfile.TemporaryDirectory(prefix="foxhole-runner-")
        self.stop_path = Path(self.stop_dir.name) / "stop"
        environment = dict(os.environ, FOXHOLE_RUNNER_STOP=str(self.stop_path))
        try:
            self.process = subprocess.Popen(
                command, cwd=SCRIPTS, env=environment, stdout=subprocess.PIPE,
                stderr=subprocess.STDOUT, stdin=subprocess.DEVNULL, text=True,
                encoding="utf-8", errors="replace", creationflags=subprocess.CREATE_NO_WINDOW,
            )
        except OSError as error:
            self.stop_dir.cleanup()
            self.status.set("Launch failed")
            self.append(f"{error}\n")
            return
        self.append("\nGather and deposit\n")
        self.status.set("Running · Switch to Foxhole within 4 seconds")
        self.update_controls()
        Thread(target=self.read_output, args=(self.process,), daemon=True).start()

    def read_output(self, process):
        with process.stdout as output:
            for line in output:
                self.messages.put(("line", line))
        self.messages.put(("exit", process.wait()))

    def stop(self):
        if self.process is not None:
            self.stop_path.touch()
            self.status.set("Stopping…")
            self.stop_button.configure(state="disabled")

    def close(self):
        if self.process is None:
            self.window.destroy()
        else:
            self.closing = True
            self.stop()

    def poll(self):
        try:
            while True:
                kind, value = self.messages.get_nowait()
                if kind == "line":
                    self.append(value)
                    continue
                self.status.set("Stopped" if self.stop_path.exists() else
                                "Finished" if value == 0 else "Ended · See log")
                self.process = None
                self.stop_dir.cleanup()
                if self.closing:
                    self.window.destroy()
                    return
                self.update_controls()
        except Empty:
            self.window.after(75, self.poll)


if __name__ == "__main__":
    root = tk.Tk()
    Runner(root)
    root.mainloop()
