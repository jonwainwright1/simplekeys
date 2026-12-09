"""Move toward user-marked salvage piles in a windowed copy of Foxhole."""
import argparse
import ctypes
from ctypes import wintypes
import math
import os
from pathlib import Path
import sys
import time
import tkinter as tk

from PIL import Image, ImageGrab, ImageTk


STOP_FILE = os.environ.get("FOXHOLE_RUNNER_STOP")


def foxhole_window():
    if STOP_FILE and Path(STOP_FILE).exists():
        return None
    user32 = ctypes.windll.user32
    user32.GetForegroundWindow.restype = wintypes.HWND
    user32.GetWindowTextW.argtypes = (wintypes.HWND, wintypes.LPWSTR, ctypes.c_int)
    handle = user32.GetForegroundWindow()
    title = ctypes.create_unicode_buffer(256)
    user32.GetWindowTextW(handle, title, len(title))
    return handle if title.value.strip() == "War" else None


def center_cursor(window):
    """Hold the mouse-driven camera offset constant during navigation."""
    user32 = ctypes.windll.user32
    user32.GetClientRect.argtypes = (wintypes.HWND, ctypes.POINTER(wintypes.RECT))
    user32.ClientToScreen.argtypes = (wintypes.HWND, ctypes.POINTER(wintypes.POINT))
    rect = wintypes.RECT()
    if foxhole_window() != window or not user32.GetClientRect(window, ctypes.byref(rect)):
        return
    center = wintypes.POINT(rect.right // 2, rect.bottom // 2)
    if not user32.ClientToScreen(window, ctypes.byref(center)):
        return
    cursor = wintypes.POINT()
    if user32.GetCursorPos(ctypes.byref(cursor)) and (cursor.x, cursor.y) == (center.x, center.y):
        return
    user32.SetCursorPos(center.x, center.y)
    time.sleep(0.30)


def choose_points(screenshot, window):
    root = tk.Tk()
    root.title("Foxhole salvage movement")
    tk.Label(
        root,
        text="Click your character's feet, then the ground beside the salvage pile. Esc quits.",
    ).pack()
    preview = screenshot.copy()
    preview.thumbnail(
        (root.winfo_screenwidth() - 60, root.winfo_screenheight() - 120),
        Image.Resampling.LANCZOS,
    )
    picture = ImageTk.PhotoImage(preview)
    canvas = tk.Canvas(root, width=picture.width(), height=picture.height())
    canvas.pack()
    canvas.create_image(0, 0, anchor="nw", image=picture)
    points = []

    def select(event):
        points.append((event.x, event.y))
        if len(points) == 2:
            user32 = ctypes.windll.user32
            user32.SetForegroundWindow.argtypes = (wintypes.HWND,)
            user32.SetForegroundWindow(window)
            root.destroy()
            return
        canvas.create_oval(
            event.x - 5, event.y - 5, event.x + 5, event.y + 5,
            outline="yellow", width=2,
        )

    canvas.bind("<Button-1>", select)
    root.bind("<Escape>", lambda _event: root.destroy())
    root.mainloop()
    return points, screenshot.width / preview.width, screenshot.height / preview.height


def move(dx, dy, speed, window, *, max_seconds=0.65):
    distance = math.hypot(dx, dy)
    if distance < 8:
        return
    # Assume screen-relative WASD and use one bounded pulse per marked target.
    keys = []
    if abs(dx) / distance >= 0.38:
        keys.append((0x44, 0x20) if dx > 0 else (0x41, 0x1E))  # D / A
    if abs(dy) / distance >= 0.38:
        keys.append((0x53, 0x1F) if dy > 0 else (0x57, 0x11))  # S / W
    duration = min(max_seconds, distance / speed)
    user32 = ctypes.windll.user32
    pressed = []
    try:
        for virtual_key, scan_code in keys:
            if foxhole_window() != window:
                return
            user32.keybd_event(virtual_key, scan_code, 0, 0)
            pressed.append((virtual_key, scan_code))
        deadline = time.monotonic() + duration
        while time.monotonic() < deadline and foxhole_window() == window:
            time.sleep(0.01)
    finally:
        for virtual_key, scan_code in reversed(pressed):
            user32.keybd_event(virtual_key, scan_code, 0x0002, 0)  # key up
    return duration


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--speed", type=float, default=200, help="estimated screen pixels per second")
    args = parser.parse_args()
    if not math.isfinite(args.speed) or args.speed <= 0:
        parser.error("--speed must be a positive finite number")
    if sys.platform != "win32":
        parser.error("this script requires Windows")

    user32 = ctypes.windll.user32
    user32.SetProcessDPIAware()
    print("Switch to the window titled War within 4 seconds.", flush=True)
    time.sleep(4)
    window = foxhole_window()
    if window is None:
        return "Foxhole was not in focus. Put it on the primary monitor and try again."
    while foxhole_window() == window:
        points, scale_x, scale_y = choose_points(ImageGrab.grab(), window)
        if len(points) != 2:
            return
        if foxhole_window() != window:
            print("Switch back to Foxhole within 5 seconds.", flush=True)
            time.sleep(5)
        if foxhole_window() != window:
            return "Foxhole was not in focus. No movement sent for this hop."
        (start_x, start_y), (end_x, end_y) = points
        move((end_x - start_x) * scale_x, (end_y - start_y) * scale_y, args.speed, window)
        time.sleep(0.25)
    return "Foxhole lost focus. Stopped."


if __name__ == "__main__":
    sys.exit(main())
