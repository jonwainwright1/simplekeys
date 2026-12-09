"""Run bounded gather and deposit cycles at a calibrated Foxhole field."""

import argparse
import ctypes
from dataclasses import dataclass
import math
from pathlib import Path
import sys
import time

import cv2

import salvage_auto
from salvage_audio import HammerAudio
from salvage_move import foxhole_window
from salvage_route import DIRECTIONS, FieldTravel
from salvage_transfer import click, deposit, find, open_station, tap, template

HITS_PER_BACKPACK_CHECK = 16
MAX_SECONDS_BETWEEN_BACKPACK_CHECKS = 25


class BackpackUnavailable(RuntimeError):
    """The game retained focus, but the backpack panel could not be read."""


@dataclass
class RunTotals:
    deposits: int = 0
    stacks: int = 0

    def add_deposit(self, stacks):
        if stacks:
            self.deposits += 1
            self.stacks += stacks

    def report(self):
        print(f"Run summary: {self.deposits} verified deposits, {self.stacks} salvage stacks, "
              f"approximately {self.stacks * 100:,} salvage (100 per stack; stacks may be partial).",
              flush=True)


def backpack(window, header, icon):
    def read_panel():
        if foxhole_window() != window:
            raise RuntimeError("Foxhole lost focus.")
        gray = cv2.cvtColor(salvage_auto.grab_client(window), cv2.COLOR_RGB2GRAY)
        if gray.shape != (720, 1280):
            raise RuntimeError(f"Backpack calibration expects a 1280×720 game client; got "
                               f"{gray.shape[1]}×{gray.shape[0]}.")
        return gray if find(gray[265:289, 515:605], header)[0] >= 0.88 else None

    gray = read_panel()
    for attempt in range(2):
        if gray is not None:
            break
        if attempt:
            print("Backpack panel did not appear; retrying Tab once.", flush=True)
        tap(window, 0x09, 0x0F)
        for _ in range(7):
            gray = read_panel()
            if gray is not None:
                break
            time.sleep(0.12)
    if gray is None:
        raise BackpackUnavailable("Could not verify the backpack panel after two Tab attempts.")
    slots = []
    occupied = 0
    for row, count in enumerate((5, 3)):
        for column in range(count):
            x, y = 519 + column * 48, 291 + row * 48
            slot = gray[y:y + 46, x:x + 46]
            if cv2.countNonZero(cv2.inRange(slot[3:31, 4:37], 120, 255)) >= 18:
                occupied += 1
            if find(slot, icon)[0] >= 0.78:
                slots.append(slot[29:45, 21:45].copy())
    for _ in range(2):
        tap(window, 0x09, 0x0F)
        for _ in range(5):
            if read_panel() is None:
                return slots, occupied
            time.sleep(0.12)
    raise RuntimeError("The backpack panel was verified open and could not be closed after two attempts.")


def unload(window, route, totals):
    route.return_to_station()
    open_station(window)
    totals.add_deposit(deposit(window))
    tap(window, 0x1B, 0x01)  # Escape


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--reference", type=Path,
                        default=Path(__file__).with_name("salvage_reference.png"))
    parser.add_argument("--minutes", type=float, default=15,
                        help="gathering time before returning; 0 runs without a timer")
    parser.add_argument("--deposit-slots", type=int, choices=(6, 7), default=6,
                        help="deposit when this many of the eight backpack slots are occupied")
    parser.add_argument("--max-failures", type=int, default=3,
                        help="return after this many consecutive failed attempts; 0 keeps retrying")
    parser.add_argument("--station-direction", choices=DIRECTIONS, default="right")
    parser.add_argument("--travel-seconds", type=float, default=15)
    args = parser.parse_args()
    if not math.isfinite(args.minutes) or not 0 <= args.minutes <= 240:
        parser.error("minutes must be between 0 and 240")
    if args.max_failures < 0:
        parser.error("max-failures must be zero or greater")
    if not math.isfinite(args.travel_seconds) or not 1 <= args.travel_seconds <= 120:
        parser.error("travel-seconds must be between 1 and 120")
    print(f"Unload threshold: {args.deposit_slots}/8 occupied slots.", flush=True)
    limit = args.max_failures or "unlimited"
    print(f"Consecutive failure limit: {limit}.", flush=True)
    ctypes.windll.user32.SetProcessDPIAware()
    header = template("salvage_backpack_header.png")
    icon = template("salvage_inventory_icon.png")
    print("Focus Foxhole at the transfer station prompt within 4 seconds. Press F8 in game to return early.",
          flush=True)
    time.sleep(4)
    totals = RunTotals()
    try:
        window = foxhole_window()
        if not window:
            raise RuntimeError("Foxhole is not in focus.")
        route = FieldTravel(window, args.station_direction, args.travel_seconds)
        route.verify_start()
        with HammerAudio() as hammer:
            gather(window, args, header, icon, hammer, route, totals)
    except (RuntimeError, OSError, ValueError) as error:
        print(f"Cycle stopped: {error}", flush=True)
        return 1
    finally:
        totals.report()


def gather(window, args, header, icon, hammer, route, totals):
    skip_adjacent = False
    failed_attempts = 0
    previous, occupied = [], 0
    pending_hits = 0
    last_check = time.monotonic()
    try:
        previous, occupied = backpack(window, header, icon)
        load_known = True
        print(f"Starting backpack: {occupied}/8 slots occupied, {len(previous)} salvage stacks.",
              flush=True)
    except BackpackUnavailable as error:
        print(f"Starting backpack count unavailable; gathering will continue. {error}", flush=True)
        load_known = False
        last_check -= MAX_SECONDS_BETWEEN_BACKPACK_CHECKS - 5
    deadline = time.monotonic() + args.minutes * 60 if args.minutes else math.inf
    finish_reason = None
    leaving_station = True
    departing = True
    search_exhausted = False
    avoid = []

    def should_return():
        nonlocal finish_reason
        if finish_reason is None:
            if ctypes.windll.user32.GetAsyncKeyState(0x77) & 0x8001:  # F8
                finish_reason = "Early return requested"
            elif time.monotonic() >= deadline:
                finish_reason = "Gathering time elapsed"
        return finish_reason is not None

    def check_load(reason):
        nonlocal previous, occupied, pending_hits, last_check, load_known
        try:
            current, occupied = backpack(window, header, icon)
        except BackpackUnavailable as error:
            pending_hits = 0
            last_check = time.monotonic() - (MAX_SECONDS_BETWEEN_BACKPACK_CHECKS - 5)
            load_known = False
            print(f"Backpack check ({reason}) unavailable; continuing. {error}", flush=True)
            return None
        changed = len(current) > len(previous) or (
            len(current) == len(previous) and any(
                cv2.absdiff(old, new).mean() > 1 for old, new in zip(previous, current)
            )
        )
        print(f"Backpack check ({reason}): {occupied}/8 slots occupied, {len(current)} salvage stacks; "
              f"{'stack changed' if changed else 'no gain detected'}.", flush=True)
        previous, pending_hits = current, 0
        load_known = True
        last_check = time.monotonic()
        return changed

    index = 0
    while not should_return():
        if time.monotonic() - last_check >= MAX_SECONDS_BETWEEN_BACKPACK_CHECKS:
            check_load("periodic fallback")
        if args.max_failures and failed_attempts >= args.max_failures:
            check_load("consecutive failed approaches")
            if load_known and occupied < args.deposit_slots:
                finish_reason = (f"No usable pile after {failed_attempts} consecutive attempts; "
                                 "field depletion is unverified")
                break
            failed_attempts = 0
        if load_known and occupied >= args.deposit_slots:
            unload(window, route, totals)
            if should_return():
                break
            check_load("after station unload")
            skip_adjacent = False
            leaving_station = True
            departing = True
            search_exhausted = False
            avoid.clear()
        if load_known and occupied >= args.deposit_slots:
            finish_reason = "The station unload left the backpack at the unload threshold"
            break
        index += 1
        if leaving_station:
            leaving_station = False
            search_exhausted = not route.find_piles(should_return)
            if should_return():
                break
        print(f"Approach {index}.", flush=True)
        arrival = []
        blocked = []
        options = ["--reference", str(args.reference), "--steps", "8", "--high-vis"]
        if departing:
            options.extend(("--field-direction", route.field_direction))
        if skip_adjacent:
            options.append("--next")
        error = salvage_auto.main(options, window=window, on_arrival=arrival.append,
                                  should_stop=should_return, avoid=tuple(avoid),
                                  on_blocked=blocked.append)
        if should_return():
            break
        if error or not arrival:
            if blocked:
                avoid[:] = [*avoid[-2:], blocked[-1]]
                print(f"Skipping blocked green match near {blocked[-1]} on the next approach.",
                      flush=True)
            if error in (salvage_auto.NO_PILE, salvage_auto.ON_APRON) and not search_exhausted:
                if route.find_piles(should_return, skip_adjacent=skip_adjacent, avoid=tuple(avoid)):
                    avoid.clear()
                    continue
                search_exhausted = True
            failed_attempts += 1
            print(error or "The approach did not verify arrival.", flush=True)
            skip_adjacent = True
            time.sleep(0.3)
            continue
        aim = arrival[0]
        departing = False
        search_exhausted = False
        adjustments = iter(((0, -18), (-18, 0), (18, 0)))
        gained_here = False
        locked_aim = False
        locked_misses = 0
        while not should_return():
            hits, quiet = hammer.swing(
                click, window, aim, batch_size=HITS_PER_BACKPACK_CHECK - pending_hits,
                should_stop=should_return,
            )
            print(f"Audio confirmed {hits} hammer impacts.", flush=True)
            if quiet and not hits:
                if locked_aim:
                    locked_misses += 1
                    if locked_misses >= 2:
                        if pending_hits or time.monotonic() - last_check >= 8:
                            check_load("confirmed aim went quiet")
                            if load_known and occupied >= args.deposit_slots:
                                print("Backpack is at the unload threshold; returning to the station.",
                                      flush=True)
                                break
                        print("No impacts on two swings at the locked aim; moving on.", flush=True)
                        break
                    print("Retrying the confirmed aim without moving the cursor.", flush=True)
                    continue
                offset = next(adjustments, None)
                if offset is None:
                    break
                aim = arrival[0][0] + offset[0], arrival[0][1] + offset[1]
                print(f"Missed swing; readjusting aim to {aim}.", flush=True)
                continue
            if not hits:
                break
            gained_here = True
            locked_aim = True
            locked_misses = 0
            pending_hits += hits
            if pending_hits >= HITS_PER_BACKPACK_CHECK:
                changed = check_load("16 detected impacts")
                if load_known and occupied >= args.deposit_slots:
                    print(f"Unload threshold reached at {occupied}/8 occupied slots.", flush=True)
                    break
                if changed is False:
                    gained_here = False
                    break
            print("Continuing at the same aim point.", flush=True)
        failed_attempts = 0 if gained_here else failed_attempts + 1
        if gained_here:
            avoid.clear()
        else:
            avoid[:] = [*avoid[-2:], arrival[0]]
            print(f"Skipping missed green match near {arrival[0]} on the next approach.",
                  flush=True)
        skip_adjacent = not load_known or occupied < args.deposit_slots
    print(f"{finish_reason}. Returning to the station.", flush=True)
    check_load("final return")
    if not load_known or occupied:
        unload(window, route, totals)
    else:
        route.return_to_station()
    print("Run finished at the Resource Transfer Station.", flush=True)


if __name__ == "__main__":
    sys.exit(main())
