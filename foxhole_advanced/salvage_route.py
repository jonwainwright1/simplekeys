"""Navigate between a salvage field and a transfer station using color and direction."""

import time

import cv2
import math

from salvage_auto import DIRECTIONS, grab_client, high_vis_piles, on_station_apron, station_apron
from salvage_move import center_cursor, foxhole_window, move
from salvage_transfer import approach_station, find, template


OPPOSITE = {"up": "down", "right": "left", "down": "up", "left": "right"}


class FieldTravel:
    def __init__(self, window, station_direction, travel_seconds):
        self.window = window
        self.station_direction = station_direction
        self.field_direction = OPPOSITE[station_direction]
        self.travel_seconds = travel_seconds
        self.prompt = template("salvage_station_prompt.png")

    def capture(self):
        if foxhole_window() != self.window:
            raise RuntimeError("Foxhole lost focus.")
        return grab_client(self.window)

    def at_station(self, frame):
        prompt_area = cv2.cvtColor(frame[-95:, :390], cv2.COLOR_RGB2GRAY)
        return find(prompt_area, self.prompt)[0] >= 0.85

    def verify_start(self):
        center_cursor(self.window)
        if not self.at_station(self.capture()):
            raise RuntimeError("Start where the Resource Transfer Station interaction prompt is visible.")
        print(f"Station is {self.station_direction} of the field; "
              f"travel is limited to {self.travel_seconds:g}s per trip.", flush=True)

    def walk(self, direction, deadline):
        seconds = min(1.25, deadline - time.monotonic())
        if seconds > 0:
            dx, dy = DIRECTIONS[direction]
            move(dx * seconds * 100, dy * seconds * 100, 100, self.window,
                 max_seconds=seconds)
            time.sleep(0.20)

    def find_piles(self, should_return, *, skip_adjacent=False, avoid=()):
        center_cursor(self.window)
        deadline = time.monotonic() + self.travel_seconds
        dx, dy = DIRECTIONS[self.field_direction]
        print(f"Searching {self.field_direction} for green salvage.", flush=True)
        while not should_return():
            frame = self.capture()
            height, width = frame.shape[:2]
            anchor = (width * 0.5, height * 0.58)
            markers, _ = high_vis_piles(frame)
            minimum = 67 if skip_adjacent else 0
            if not on_station_apron(frame) and any(minimum <= math.dist(anchor, (x, y)) <= 360
                   and (x - anchor[0]) * dx + (y - anchor[1]) * dy >= 20
                   and all(math.dist((x, y), point) > 38 for point in avoid)
                   for x, y in markers):
                print("Found green salvage toward the field.", flush=True)
                return True
            if time.monotonic() >= deadline:
                print("Field search reached its travel limit.", flush=True)
                return False
            self.walk(self.field_direction, deadline)
        return False

    def return_to_station(self):
        center_cursor(self.window)
        deadline = time.monotonic() + self.travel_seconds
        print(f"Walking {self.station_direction} toward the drop station.", flush=True)
        while True:
            frame = self.capture()
            if self.at_station(frame) and not on_station_apron(frame):
                print("Return verified by the station interaction prompt.", flush=True)
                return
            if time.monotonic() >= deadline:
                raise RuntimeError("Return reached the travel limit before the station prompt appeared.")
            if station_apron(frame) is not None:
                try:
                    approach_station(self.window, require_apron=True, deadline=deadline,
                                     field_direction=self.field_direction)
                    return
                except RuntimeError as error:
                    if foxhole_window() != self.window or time.monotonic() >= deadline:
                        raise
                    print(f"{error} Continuing {self.station_direction} to reacquire the apron.",
                          flush=True)
            self.walk(self.field_direction if on_station_apron(frame) else self.station_direction,
                      deadline)
