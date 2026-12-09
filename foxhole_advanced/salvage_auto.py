"""Approach visible Foxhole salvage using a calibrated screenshot and WASD."""

import argparse
import ctypes
from ctypes import wintypes
import math
from pathlib import Path
import sys
import time

import cv2
import numpy as np
from PIL import ImageGrab

from salvage_move import center_cursor, foxhole_window, move


# Coordinates in the supplied 1282 x 752 reference screenshot.
PLAYER_BOX = (604, 468, 635, 516)
PLAYER_SHAPE = [(9, 3), (21, 1), (25, 12), (25, 22), (29, 29),
                (24, 34), (22, 45), (13, 47), (10, 39), (7, 27),
                (2, 20), (2, 12)]
TIRE_BOXES = [(216, 203, 254, 243), (625, 539, 674, 584),
              (704, 443, 760, 470), (796, 296, 852, 346),
              (726, 525, 779, 565), (779, 452, 821, 497)]
CALIBRATIONS = ("salvage_samples.png", "salvage_night_samples.png")
STATION_LANDMARK = Path(__file__).with_name("salvage_station_landmark.png")
# Storage bay corners relative to the center of the calibrated apron crop.
STATION_BAY = np.array([[-185, -150], [48, -218], [120, -68], [-110, 2]],
                       dtype=np.int32)
FIELD_WRECK_BOX = (333, 301, 578, 535)
FIELD_WRECK_OUTLINE = np.array(
    [[18, 39], [56, 12], [104, 0], [153, 10], [153, 65], [193, 80],
     [243, 125], [237, 168], [172, 212], [116, 233], [47, 221],
     [5, 192], [0, 134], [22, 96]],
    dtype=np.int32,
)
ARRIVAL_RADIUS = 42
APPROACH_DISTANCE = 25
MAX_PULSE_SECONDS = 0.9
CALIBRATION_SECONDS = 0.24
NO_PILE = "No eligible salvage pile in the current view."
ON_APRON = "Character appears to be standing on the magenta station apron."
DIRECTIONS = {"up": (0, -1), "right": (1, 0), "down": (0, 1), "left": (-1, 0)}


def grab_client(window):
    user32 = ctypes.windll.user32
    user32.GetClientRect.argtypes = (wintypes.HWND, ctypes.POINTER(wintypes.RECT))
    user32.ClientToScreen.argtypes = (wintypes.HWND, ctypes.POINTER(wintypes.POINT))
    rect, origin = wintypes.RECT(), wintypes.POINT()
    if not (user32.GetClientRect(window, ctypes.byref(rect))
            and user32.ClientToScreen(window, ctypes.byref(origin))):
        raise RuntimeError("Unable to locate the game client area.")
    return np.asarray(ImageGrab.grab(
        bbox=(origin.x, origin.y, origin.x + rect.right, origin.y + rect.bottom)
    ))


def crop(image, box):
    left, top, right, bottom = box
    return image[top:bottom, left:right].copy()


def station_bay(gray):
    if not STATION_LANDMARK.exists():
        return None
    landmark = cv2.imread(str(STATION_LANDMARK), cv2.IMREAD_GRAYSCALE)
    if landmark is None:
        return None
    matches = cv2.matchTemplate(gray, landmark, cv2.TM_CCOEFF_NORMED)
    _, score, _, (x, y) = cv2.minMaxLoc(matches)
    if score < 0.75:
        return None
    return STATION_BAY + np.array(
        [x + landmark.shape[1] // 2, y + landmark.shape[0] // 2], dtype=np.int32
    )


def field_wreck(gray, reference):
    wreck = cv2.cvtColor(crop(reference, FIELD_WRECK_BOX), cv2.COLOR_RGB2GRAY)
    if gray.shape[0] < wreck.shape[0] or gray.shape[1] < wreck.shape[1]:
        return None
    matches = cv2.matchTemplate(gray, wreck, cv2.TM_CCOEFF_NORMED)
    _, score, _, (x, y) = cv2.minMaxLoc(matches)
    if score < 0.72:
        return None
    return FIELD_WRECK_OUTLINE + np.array([x, y], dtype=np.int32)


def magenta_mask(frame):
    hue, saturation, brightness = cv2.split(cv2.cvtColor(frame, cv2.COLOR_RGB2HSV))
    red, green_channel, blue = cv2.split(frame.astype(np.uint16))
    return (255 * (
        (hue >= 138) & (hue <= 176) & (saturation >= 55) & (brightness >= 12)
        & (100 * green_channel <= 80 * cv2.min(red, blue))
    )).astype(np.uint8)


def station_apron(frame):
    pink = magenta_mask(frame)
    pink = cv2.morphologyEx(pink, cv2.MORPH_OPEN, np.ones((13, 13), dtype=np.uint8))
    contours, _ = cv2.findContours(pink, cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_SIMPLE)
    apron = max(contours, key=cv2.contourArea, default=None)
    if apron is None or cv2.contourArea(apron) < 750:
        return None
    return cv2.boundingRect(apron)


def on_station_apron(frame, feet=None):
    height, width = frame.shape[:2]
    x, y = feet if feet is not None else (round(width * 0.5), round(height * 0.58))
    sample = frame[max(0, y - 16):y + 17, max(0, x - 16):x + 17]
    return bool(sample.size and cv2.countNonZero(magenta_mask(sample)) >= 350)


def high_vis_piles(frame):
    hue, saturation, brightness = cv2.split(cv2.cvtColor(frame, cv2.COLOR_RGB2HSV))
    red, green_channel, blue = cv2.split(frame.astype(np.uint16))
    green = (255 * (
        (hue >= 36) & (hue <= 85) & (saturation >= 38) & (brightness >= 12)
        & (100 * cv2.max(red, blue) <= 87 * green_channel)
    )).astype(np.uint8)
    height, width = green.shape
    green[:int(height * 0.08)] = 0
    green[int(height * 0.64):, int(width * 0.71):] = 0
    green[:, int(width * 0.875):] = 0
    apron = station_apron(frame)
    if apron is not None:
        x, y, w, h = apron
        # The cargo bay sits along the far edge of the apron.
        padding = max(20, w // 8)
        green[max(0, y - round(w * 0.78) - padding):y + h + padding,
              max(0, x - padding):x + w + padding] = 0
    green = cv2.morphologyEx(
        green, cv2.MORPH_OPEN, cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (5, 5))
    )
    # Thick green regions give a usable aim even when several piles touch.
    thickness = cv2.distanceTransform(green, cv2.DIST_L2, 5)
    peaks = (thickness >= 5) & (
        thickness == cv2.dilate(thickness, np.ones((31, 31), dtype=np.uint8))
    )
    count, _, stats, _ = cv2.connectedComponentsWithStats(peaks.astype(np.uint8))
    points = [(int(stats[i, cv2.CC_STAT_LEFT]), int(stats[i, cv2.CC_STAT_TOP]))
              for i in range(1, count)]
    return points, apron is not None


def detect(frame, reference, *, skip_adjacent=False, markers=None, field_heading=None,
           avoid=()):
    height, width = frame.shape[:2]
    # Keep HUD, chat and distant players outside the search.
    left, right = int(width * 0.45), int(width * 0.55)
    top, bottom = int(height * 0.46), int(height * 0.72)
    avatar = crop(reference, PLAYER_BOX)
    mask = np.zeros(avatar.shape[:2], dtype=np.uint8)
    cv2.fillPoly(mask, [np.array(PLAYER_SHAPE, dtype=np.int32)], 255)
    scores = cv2.matchTemplate(frame[top:bottom, left:right], avatar,
                               cv2.TM_SQDIFF_NORMED, mask=mask)
    # Favor the camera's usual player position when clutter has similar colors.
    ys, xs = np.indices(scores.shape)
    anchor_x = width * 0.5 - left - avatar.shape[1] / 2
    anchor_y = height * 0.58 - top - avatar.shape[0]
    weighted = scores + ((xs - anchor_x) ** 2 + (ys - anchor_y) ** 2) / 16000
    _, _, (x, y), _ = cv2.minMaxLoc(weighted)
    score = float(scores[y, x])
    extra_templates = []
    for name in CALIBRATIONS:
        path = Path(__file__).with_name(name)
        if not path.exists():
            continue
        samples = cv2.imread(str(path))
        if samples is None:
            continue
        samples = cv2.cvtColor(samples, cv2.COLOR_BGR2RGB)
        extra_templates.extend([samples[:32, 32:82], samples[:44, 82:126]])
        pose = samples[:48, :32]
        pose_scores = cv2.matchTemplate(frame[top:bottom, left:right], pose,
                                        cv2.TM_SQDIFF_NORMED)
        pose_error, _, (pose_x, pose_y), _ = cv2.minMaxLoc(pose_scores)
        if pose_error < min(0.045, score):
            avatar, x, y, score = pose, pose_x, pose_y, pose_error
    if not math.isfinite(score) or score > 0.26:
        return None, None, score
    feet = (left + x + avatar.shape[1] // 2, top + y + avatar.shape[0] - 2)

    if markers is not None:
        minimum = ARRIVAL_RADIUS + 25 if skip_adjacent else 0
        nearby = [point for point in markers if minimum <= math.dist(feet, point) <= 380]
        nearby = [point for point in nearby if all(math.dist(point, old) > 38 for old in avoid)]
        if field_heading is not None:
            dx, dy = field_heading
            nearby = [point for point in nearby
                      if (point[0] - feet[0]) * dx + (point[1] - feet[1]) * dy >= -15]
        return feet, min(nearby, key=lambda point: math.dist(feet, point), default=None), score

    gray = cv2.cvtColor(frame, cv2.COLOR_RGB2GRAY)
    exclusions = [area for area in (station_bay(gray), field_wreck(gray, reference))
                  if area is not None]
    arena = gray[int(height * 0.1):int(height * 0.82), :int(width * 0.87)]
    candidates = []
    templates = [crop(reference, box) for box in TIRE_BOXES]
    templates.extend(extra_templates)
    for template in templates:
        tire = cv2.cvtColor(template, cv2.COLOR_RGB2GRAY)
        scores = cv2.matchTemplate(arena, tire, cv2.TM_CCOEFF_NORMED)
        # Keep local matches, including repeated piles of the same type.
        peaks = (scores >= 0.66) & (scores == cv2.dilate(scores, np.ones((31, 31), np.uint8)))
        for y, x in np.argwhere(peaks):
            center = (int(x) + tire.shape[1] // 2,
                      int(y) + int(height * 0.1) + tire.shape[0] // 2)
            if any(cv2.pointPolygonTest(area, center, True) >= -12 for area in exclusions):
                continue
            candidates.append(center)
    minimum = ARRIVAL_RADIUS + 25 if skip_adjacent else 20
    nearby = [point for point in candidates if minimum <= math.dist(feet, point) <= 380]
    target = min(nearby, key=lambda point: math.dist(feet, point), default=None)
    return feet, target, score


def main(argv=None, *, window=None, on_arrival=None, should_stop=None, avoid=(), on_blocked=None):
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--reference", required=True, type=Path)
    parser.add_argument("--steps", type=int, choices=range(1, 9), default=4)
    parser.add_argument("--speed", type=float, default=200,
                        help="initial estimated screen pixels per second")
    parser.add_argument("--inspect", action="store_true", help="detect without moving")
    parser.add_argument("--high-vis", action="store_true", help="only approach green salvage markers")
    parser.add_argument("--field-direction", choices=DIRECTIONS,
                        help="exclude piles on the station side while leaving the drop")
    selection = parser.add_mutually_exclusive_group()
    selection.add_argument("--target", nargs=2, type=int, metavar=("X", "Y"),
                           help="track a specific pile at these initial game-client pixels")
    selection.add_argument("--next", action="store_true",
                           help="exclude matches immediately beside the character")
    args = parser.parse_args(argv)
    if not math.isfinite(args.speed) or args.speed <= 0:
        parser.error("--speed must be a positive finite number")
    reference = cv2.imread(str(args.reference))
    if reference is None or reference.shape[:2] != (752, 1282):
        return "Use the original 1282 x 752 reference screenshot."
    reference = cv2.cvtColor(reference, cv2.COLOR_BGR2RGB)

    ctypes.windll.user32.SetProcessDPIAware()
    if window is None:
        print("Focus Foxhole within 4 seconds.", flush=True)
        time.sleep(4)
        window = foxhole_window()
    if not window:
        return "Foxhole is not in focus."
    if not args.inspect and args.target is None:
        center_cursor(window)
    prior_distance = None
    prior_duration = None
    calibrated = False
    weak_progress = 0
    speed = args.speed
    target_patch = None
    last_target = None
    prior_heading = None
    previous_match = None
    camera_anchor = None
    use_markers = args.high_vis
    for step in range(args.steps + 1):
        if should_stop is not None and should_stop():
            return "Return requested."
        if foxhole_window() != window:
            return "Foxhole lost focus."
        frame = grab_client(window)
        markers, station_visible = high_vis_piles(frame)
        if not use_markers and (station_visible or len(markers) >= 2):
            use_markers = True
            print("Using high-visibility salvage markers.", flush=True)
        feet, target, score = detect(frame, reference, skip_adjacent=args.next and step == 0,
                                    markers=markers if use_markers else None,
                                    field_heading=DIRECTIONS.get(args.field_direction),
                                    avoid=avoid if step < 3 else ())
        if feet is not None and score <= 0.12 and (
            camera_anchor is None or math.dist(feet, camera_anchor) <= 18
        ):
            camera_anchor = feet
        anchored = camera_anchor is not None and (
            feet is None or score > 0.12 or math.dist(feet, camera_anchor) > 18
        )
        if anchored:
            feet = camera_anchor
        gray = cv2.cvtColor(frame, cv2.COLOR_RGB2GRAY)
        height, width = gray.shape
        if target_patch is None and args.target:
            x, y = args.target
            if not (24 <= x < width - 24 and 24 <= y < height - 24):
                return "The target is too close to the edge of the game view."
            target_patch = gray[y - 24:y + 24, x - 24:x + 24].copy()
            last_target = x, y
        if target_patch is not None:
            x, y = last_target
            radius = min(230, round(42 + 290 * (prior_duration or 0)))
            left, top = max(0, x - radius), max(0, y - radius)
            search = gray[top:min(height, y + radius), left:min(width, x + radius)]
            matches = cv2.matchTemplate(search, target_patch, cv2.TM_CCOEFF_NORMED)
            if prior_heading is not None:
                # The view follows the character, so a fixed pile scrolls opposite the input.
                ys, xs = np.ogrid[:matches.shape[0], :matches.shape[1]]
                dx, dy = xs + left + 24 - x, ys + top + 24 - y
                vx, vy = prior_heading
                along = dx * vx + dy * vy
                across = dx * vy - dy * vx
                matches[(along > 24) | (np.abs(across) > 42)] = -1
            _, confidence, _, (x, y) = cv2.minMaxLoc(matches)
            if confidence < 0.70:
                return f"Stopped: lost the selected pile (match {confidence:.2f})."
            target = last_target = x + left + 24, y + top + 24
        if feet is None:
            return f"Stopped: no confident character match (character error {score:.3f})."
        if args.high_vis and on_station_apron(frame, feet):
            return ON_APRON
        if target is None:
            return NO_PILE
        distance = math.dist(feet, target)
        print(f"Frame {step}: character {feet}, nearest matched pile {target}, "
              f"distance {distance:.0f}px (character error {score:.3f}).", flush=True)
        if anchored:
            print("Using the last reliable character position while the camera follows.", flush=True)
        if prior_duration is not None:
            progress = prior_distance - distance
            dx, dy = target[0] - previous_match[0], target[1] - previous_match[1]
            vx, vy = prior_heading
            plausible_pair = args.target is not None or (
                -prior_duration * 320 - 20 <= dx * vx + dy * vy <= 20
                and abs(dx * vy - dy * vx) <= 30
            )
            if plausible_pair:
                weak_progress = weak_progress + 1 if progress < 2 else 0
                if weak_progress >= 2 and distance > ARRIVAL_RADIUS:
                    if on_blocked is not None:
                        on_blocked(target)
                    return "Stopped: two pulses produced no reliable progress."
                observed_speed = progress / prior_duration
                if 4 <= observed_speed <= 360:
                    speed = 0.65 * speed + 0.35 * observed_speed if calibrated else observed_speed
                    calibrated = True
                    print(f"Measured approach speed {observed_speed:.0f}px/s; "
                          f"using {speed:.0f}px/s for pulse timing.", flush=True)
            else:
                weak_progress = 0
                print("Nearest pile changed on the fresh scan; keeping the prior speed estimate.",
                      flush=True)
        if distance <= ARRIVAL_RADIUS:
            print("Beside a matched salvage pile by screen distance.", flush=True)
            if on_arrival is not None and not args.inspect:
                on_arrival(target)
            return
        if args.inspect:
            return
        if step < args.steps:
            # Move partway toward the desired stand-off point and recheck.
            travel = 0.8 * (distance - APPROACH_DISTANCE)
            fraction = travel / distance
            dx, dy = target[0] - feet[0], target[1] - feet[1]
            input_x = math.copysign(1, dx) if abs(dx) / distance >= 0.38 else 0
            input_y = math.copysign(1, dy) if abs(dy) / distance >= 0.38 else 0
            length = math.hypot(input_x, input_y)
            prior_heading = input_x / length, input_y / length
            prior_duration = move(
                dx * fraction,
                dy * fraction,
                speed, window,
                max_seconds=MAX_PULSE_SECONDS if calibrated and not anchored
                else 0.42 if weak_progress else CALIBRATION_SECONDS,
            )
            if prior_duration is None:
                return "Stopped: no movement pulse was sent."
            print(f"Pulse {step + 1}: {prior_duration:.2f}s at an estimated "
                  f"{speed:.0f}px/s.", flush=True)
            time.sleep(0.30)
            prior_distance = distance
            previous_match = target
    return "Stopped: reached the movement limit before visual arrival."


if __name__ == "__main__":
    sys.exit(main())
