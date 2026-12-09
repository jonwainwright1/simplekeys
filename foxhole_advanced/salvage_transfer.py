"""Deposit salvage into the open Foxhole Resource Transfer Station."""

import ctypes
from ctypes import wintypes
import math
from pathlib import Path
import sys
import time

import cv2

from salvage_auto import grab_client, on_station_apron, station_apron
from salvage_move import center_cursor, foxhole_window, move


def template(name):
    path = Path(__file__).with_name(name)
    image = cv2.imread(str(path), cv2.IMREAD_GRAYSCALE)
    if image is None:
        raise RuntimeError(f"Missing calibration image: {name}")
    return image


def find(image, sample):
    matches = cv2.matchTemplate(image, sample, cv2.TM_CCOEFF_NORMED)
    _, score, _, point = cv2.minMaxLoc(matches)
    return score, point


def click(window, x, y, *, right=False, hold=0, until=None, shift=False):
    user32 = ctypes.windll.user32
    user32.ClientToScreen.argtypes = (wintypes.HWND, ctypes.POINTER(wintypes.POINT))
    point = wintypes.POINT(x, y)
    if foxhole_window() != window or not user32.ClientToScreen(window, ctypes.byref(point)):
        raise RuntimeError("Foxhole lost focus.")
    cursor = wintypes.POINT()
    if not user32.GetCursorPos(ctypes.byref(cursor)) or (cursor.x, cursor.y) != (point.x, point.y):
        user32.SetCursorPos(point.x, point.y)
        time.sleep(0.08)
    if foxhole_window() != window:
        raise RuntimeError("Foxhole lost focus.")
    down, up = (8, 16) if right else (2, 4)
    if shift:
        user32.keybd_event(0xA0, 0x2A, 0, 0)  # Left Shift
    try:
        user32.mouse_event(down, 0, 0, 0, 0)
        try:
            deadline = time.monotonic() + hold
            while time.monotonic() < deadline and foxhole_window() == window:
                if until is not None and until():
                    break
                time.sleep(0.05)
        finally:
            user32.mouse_event(up, 0, 0, 0, 0)
    finally:
        if shift:
            user32.keybd_event(0xA0, 0x2A, 2, 0)
    time.sleep(0.25)


def station_screen(window, header):
    if foxhole_window() != window:
        raise RuntimeError("Foxhole lost focus.")
    gray = cv2.cvtColor(grab_client(window), cv2.COLOR_RGB2GRAY)
    if gray.shape != (720, 1280) or find(gray[95:125, 310:555], header)[0] < 0.9:
        raise RuntimeError("The calibrated Resource Transfer Station panel is not open.")
    return gray


def tap(window, virtual_key, scan_code):
    if foxhole_window() != window:
        raise RuntimeError("Foxhole lost focus.")
    user32 = ctypes.windll.user32
    user32.keybd_event(virtual_key, scan_code, 0, 0)
    try:
        time.sleep(0.06)
    finally:
        user32.keybd_event(virtual_key, scan_code, 2, 0)
    time.sleep(0.30)


def open_station(window):
    header = template("salvage_station_header.png")
    try:
        station_screen(window, header)
        return
    except RuntimeError:
        if foxhole_window() != window:
            raise
    prompt = template("salvage_station_prompt.png")
    screen = cv2.cvtColor(grab_client(window), cv2.COLOR_RGB2GRAY)
    if find(screen[-95:, :390], prompt)[0] < 0.85:
        raise RuntimeError("Move into range of the Resource Transfer Station first.")
    tap(window, 0x45, 0x12)  # E
    station_screen(window, header)


def approach_station(window, *, require_apron=False, deadline=None, field_direction=None):
    center_cursor(window)
    prompt = template("salvage_station_prompt.png")
    landmark = template("salvage_station_landmark.png")
    last_distance = None
    last_duration = None
    speed = 55
    stalled_pulses = 0
    apron_offsets = ((0.5, 0.5), (0.15, 0.8), (0.85, 0.8),
                     (0.5, 0.95), (0.5, 0.08))
    edge_points = (0.5, 0.22, 0.78, 0.08, 0.92)
    approach_index = 0
    if deadline is None:
        deadline = time.monotonic() + 45
    missing_frames = 0
    last_apron = None
    last_heading = None
    while time.monotonic() < deadline:
        if foxhole_window() != window:
            raise RuntimeError("Foxhole lost focus.")
        frame = grab_client(window)
        screen = cv2.cvtColor(frame, cv2.COLOR_RGB2GRAY)
        on_apron = on_station_apron(frame)
        if find(screen[-95:, :390], prompt)[0] >= 0.85 and not on_apron:
            return
        height, width = screen.shape
        apron = station_apron(frame)
        if apron is not None and last_apron is not None and last_heading is not None:
            x, y, w, h = apron
            px, py, pw, ph = last_apron
            shift_x, shift_y = x + w / 2 - px - pw / 2, y + h / 2 - py - ph / 2
            vx, vy = last_heading
            if shift_x * vx + shift_y * vy > 32 or math.hypot(shift_x, shift_y) > 210:
                apron = None
        if apron is not None:
            missing_frames = 0
            x, y, w, h = apron
            xf, yf = apron_offsets[approach_index]
            edge = edge_points[approach_index]
            target_x, target_y = {
                "left": (x - 16, y + h * edge),
                "right": (x + w + 16, y + h * edge),
                "up": (x + w * edge, y - 16),
                "down": (x + w * edge, y + h + 16),
            }.get(field_direction, (x + w * xf, y + h * yf))
            dx = target_x - width * 0.5
            dy = target_y - height * 0.58
        else:
            if require_apron or last_apron is not None:
                raise RuntimeError("Lost the magenta apron during the final approach.")
            score, (x, y) = find(screen, landmark)
            if score < 0.75:
                missing_frames += 1
                if missing_frames >= 4:
                    raise RuntimeError("Neither the magenta apron nor the station landmark is visible.")
                time.sleep(0.25)
                continue
            missing_frames = 0
            dx = x + landmark.shape[1] / 2 - 110 - width * 0.51
            dy = y + landmark.shape[0] / 2 + 90 - height * 0.55
        distance = math.hypot(dx, dy)
        if last_duration:
            measured = (last_distance - distance) / last_duration
            if 5 <= measured <= 220:
                speed = 0.6 * speed + 0.4 * measured
        stalled_pulses = (
            stalled_pulses + 1
            if last_distance is not None and distance >= last_distance - 2
            else 0
        )
        if distance < 8 or stalled_pulses >= 2:
            if apron is None:
                raise RuntimeError("Could not reach the station interaction prompt.")
            approach_index = (approach_index + 1) % len(apron_offsets)
            last_distance = None
            last_duration = None
            stalled_pulses = 0
            print("No station prompt yet; trying a different point on the apron.", flush=True)
            continue
        print(f"Approaching the station: {distance:.0f}px to the selected point.", flush=True)
        pulse_distance = max(34, distance * 0.8)
        last_apron = apron
        vx = math.copysign(1, dx) if abs(dx) >= distance * 0.38 else 0
        vy = math.copysign(1, dy) if abs(dy) >= distance * 0.38 else 0
        heading_length = math.hypot(vx, vy)
        last_heading = vx / heading_length, vy / heading_length
        remaining = deadline - time.monotonic()
        if remaining <= 0:
            break
        last_duration = move(dx * pulse_distance / distance, dy * pulse_distance / distance,
                             speed, window, max_seconds=min(remaining, 1.5 if distance >= 55 else 0.9))
        time.sleep(0.28)
        last_distance = distance
    raise RuntimeError("The station interaction prompt did not appear within the travel limit.")


def backpack_slots(screen):
    for row, count in enumerate((5, 3)):
        for column in range(count):
            x, y = 313 + column * 48, 293 + row * 48
            slot = screen[y:y + 46, x:x + 46]
            occupied = cv2.countNonZero(cv2.inRange(slot[3:31, 4:37], 120, 255)) >= 18
            yield x + 22, y + 22, occupied


def deposit(window):
    header = template("salvage_station_header.png")
    icon = template("salvage_inventory_icon.png")
    submit = template("salvage_station_submit.png")
    screen = station_screen(window, header)
    stockpile_before = screen[103:116, 607:638].copy()
    initial_salvage = sum(
        find(screen[y - 22:y + 24, x - 22:x + 24], icon)[0] >= 0.78
        for x, y, _ in backpack_slots(screen)
    )
    for index in range(2):
        x, y, occupied = list(backpack_slots(screen))[index]
        if not occupied:
            continue
        click(window, x, y, right=True)
        screen = station_screen(window, header)
        menu_score, (menu_x, menu_y) = find(screen[y:y + 130, x - 3:x + 300], submit)
        if menu_score >= 0.9:
            click(window, x - 3 + menu_x + 85, y + menu_y + 6)
        else:
            # Dismiss unsupported-item context menus using the blank backpack footer.
            click(window, 535, 424)
        screen = station_screen(window, header)
    for index in range(8):
        x, y, occupied = list(backpack_slots(screen))[index]
        if occupied:
            click(window, x, y, shift=True)
            screen = station_screen(window, header)
    for _ in range(12):
        screen = station_screen(window, header)
        remaining = find(screen[293:387, 313:554], icon)[0]
        change = cv2.absdiff(stockpile_before, screen[103:116, 607:638]).mean()
        if remaining < 0.78 and (not initial_salvage or change >= 0.35):
            if initial_salvage:
                print("Deposit verified: the salvage left the backpack and the stockpile count changed.",
                      flush=True)
            occupied = sum(slot[2] for slot in backpack_slots(screen))
            print(f"Station unload finished with {occupied}/8 backpack slots still occupied.",
                  flush=True)
            return initial_salvage
        time.sleep(0.25)
    raise RuntimeError("Deposit could not be verified from the backpack and stockpile.")


def main():
    ctypes.windll.user32.SetProcessDPIAware()
    print("Focus Foxhole near the Resource Transfer Station within 4 seconds.", flush=True)
    time.sleep(4)
    window = foxhole_window()
    if not window:
        return "Foxhole is not in focus."
    try:
        header = template("salvage_station_header.png")
        try:
            station_screen(window, header)
        except RuntimeError:
            approach_station(window)
        open_station(window)
        deposit(window)
    except RuntimeError as error:
        return str(error)


if __name__ == "__main__":
    sys.exit(main())
