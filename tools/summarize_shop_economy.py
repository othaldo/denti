"""Shop-economy check over Denti run reports.

Answers "can I buy too much too early?" from the run journal: the wave of the
first Mk IV weapon, purchases and rerolls per shop visit and coins spent, split
into early (W1-6), mid (W7-12) and late (W13-19) phases, against target ranges.

    python tools/summarize_shop_economy.py "%APPDATA%/Godot/app_userdata/Denti- Divine Dentistry/run_reports"
    python tools/summarize_shop_economy.py .godot/fetched_reports --version 0.16.0 --min-waves 10

Accepts the same inputs as summarize_runs.py (single reports, export bundles,
fetched report trees). Targets are design intents, not tested invariants.
"""

from __future__ import annotations

import argparse
from collections import defaultdict
from pathlib import Path
from statistics import median

from summarize_runs import load_reports

PHASES = (("W1-6", 1, 6), ("W7-12", 7, 12), ("W13-19", 13, 19))
# Design targets: first Mk IV around W10-13, 2-4 purchases and 1-3 rerolls per mid-run shop.
TARGET_FIRST_MK4 = (10, 13)
TARGET_MID_BUYS = (2.0, 4.0)
TARGET_MID_REROLLS = (1.0, 3.0)


def analyse(report: dict) -> dict | None:
    events = report.get("journal", {}).get("events", [])
    shops: dict[int, dict] = defaultdict(lambda: {"buys": 0, "rerolls": 0, "spent": 0.0, "visited": False})
    first_mk4 = None
    for event in events:
        wave = int(event.get("w", 0))
        kind = event.get("k")
        if kind == "buy":
            shops[wave]["buys"] += 1
            shops[wave]["spent"] += float(event.get("price", 0))
        elif kind == "reroll":
            shops[wave]["rerolls"] += 1
            shops[wave]["spent"] += float(event.get("price", 0))
        elif kind == "shop_leave":
            shops[wave]["visited"] = True
            if first_mk4 is None and any(int(weapon.get("tier", 0)) >= 4 for weapon in event.get("weapons", [])):
                first_mk4 = wave
    visited = {wave: shop for wave, shop in shops.items() if shop["visited"]}
    if not visited:
        return None
    phases = {}
    for name, first, last in PHASES:
        inside = [visited[wave] for wave in range(first, last + 1) if wave in visited]
        if inside:
            phases[name] = {
                "shops": len(inside),
                "buys": sum(shop["buys"] for shop in inside) / len(inside),
                "rerolls": sum(shop["rerolls"] for shop in inside) / len(inside),
                "spent": sum(shop["spent"] for shop in inside) / len(inside),
            }
    return {"first_mk4": first_mk4, "phases": phases, "last_shop": max(visited)}


def mark(value: float | None, bounds: tuple[float, float]) -> str:
    if value is None:
        return "  "
    return "ok" if bounds[0] <= value <= bounds[1] else ("<<" if value < bounds[0] else ">>")


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("paths", nargs="+", type=Path)
    parser.add_argument("--version", help="only reports of this game_version")
    parser.add_argument("--difficulty", help="only reports of this difficulty id")
    parser.add_argument("--min-waves", type=int, default=7, help="skip runs with fewer shop visits (default 7)")
    parser.add_argument("--runs", type=int, default=20, help="newest runs to list individually (default 20)")
    args = parser.parse_args()

    rows = []
    for report in load_reports(args.paths):
        if args.version and report.get("game_version") != args.version:
            continue
        if args.difficulty and report.get("difficulty_id") != args.difficulty:
            continue
        result = analyse(report)
        if result is None or result["last_shop"] < args.min_waves:
            continue
        rows.append((report, result))
    rows.sort(key=lambda row: str(row[0].get("ended_at", "")), reverse=True)
    if not rows:
        print("No matching runs with a shop journal.")
        return

    print(f"Targets: first Mk IV W{TARGET_FIRST_MK4[0]}-{TARGET_FIRST_MK4[1]}, "
          f"mid-run {TARGET_MID_BUYS[0]:g}-{TARGET_MID_BUYS[1]:g} buys and {TARGET_MID_REROLLS[0]:g}-{TARGET_MID_REROLLS[1]:g} rerolls per shop")
    print("Per shop visit: buys / rerolls / coins spent.  ok = in target, << below, >> above;")
    print("W7-12 carries two flags (buys, rerolls): o = in target, < below, > above\n")
    header = f"{'ended':16} {'ver':7} {'class':15} {'diff':8} {'Mk IV':>6}  " + "  ".join(f"{name:>17}" for name, _, _ in PHASES)
    print(header)
    for report, result in rows[: args.runs]:
        mk4 = result["first_mk4"]
        cells = []
        for name, _, _ in PHASES:
            phase = result["phases"].get(name)
            cells.append(f"{phase['buys']:4.1f}/{phase['rerolls']:3.1f}/{phase['spent']:5.0f}" if phase else f"{'-':>15}")
            if name == "W7-12" and phase:
                cells[-1] += mark(phase["buys"], TARGET_MID_BUYS)[0] + mark(phase["rerolls"], TARGET_MID_REROLLS)[0]
            else:
                cells[-1] += "  "
        print(f"{str(report.get('ended_at', ''))[:16]:16} {str(report.get('game_version', '')):7} {str(report.get('class_id', ''))[:15]:15} "
              f"{str(report.get('difficulty_id', '')):8} {('W' + str(mk4)) if mk4 else '-':>4} {mark(mk4, TARGET_FIRST_MK4)}  " + "  ".join(cells))

    mk4_waves = [result["first_mk4"] for _, result in rows if result["first_mk4"]]
    mid = [result["phases"]["W7-12"] for _, result in rows if "W7-12" in result["phases"]]
    print(f"\n{len(rows)} runs. Median first Mk IV: " + (f"W{median(mk4_waves):g} ({len(mk4_waves)} runs reached it)" if mk4_waves else "never"))
    if mid:
        print(f"Median mid-run shop: {median(p['buys'] for p in mid):.1f} buys, {median(p['rerolls'] for p in mid):.1f} rerolls, {median(p['spent'] for p in mid):.0f} coins")


if __name__ == "__main__":
    main()
