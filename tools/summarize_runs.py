"""Condense Denti run reports into compact text for balance analysis.

Reads single reports (run_*.json), export bundles (denti_run_reports.json) and
directory trees fetched from the report server (reports/<player>/<run>.json).

    python tools/summarize_runs.py .godot/fetched_reports
    python tools/summarize_runs.py reports/ --difficulty hell --runs 3
    python tools/summarize_runs.py reports/ --run 868c368d005fe2a3

The output is meant to be read by a person or an agent: one overview per
difficulty, then for each selected run one line per wave (pressure, damage
sources, closest call, movement) followed by the decisions made after it.
"""

from __future__ import annotations

import argparse
import json
from collections import Counter, defaultdict
from pathlib import Path
from statistics import median


def load_reports(paths: list[Path]) -> list[dict]:
    reports: dict[str, dict] = {}
    files: list[Path] = []
    for path in paths:
        files.extend(sorted(path.rglob("*.json")) if path.is_dir() else [path])
    for file in files:
        try:
            data = json.loads(file.read_text(encoding="utf-8"))
        except (OSError, ValueError):
            continue
        entries = data.get("reports", []) if isinstance(data, dict) and "reports" in data else data if isinstance(data, list) else [data]
        for report in entries:
            if not isinstance(report, dict) or "wave_reached" not in report:
                continue
            report["_player"] = report.get("player_id", "")
            key = report.get("run_id") or f"{file}:{report.get('ended_at')}"
            reports[key] = report
    return sorted(reports.values(), key=lambda r: str(r.get("ended_at", "")))


def pct(value: float | None) -> str:
    return "-" if value is None else f"{round(value * 100)}%"


def med(values: list[float]) -> float | None:
    return median(values) if values else None


def won(report: dict) -> bool:
    return report.get("outcome") == "victory"


def events(report: dict) -> list[dict]:
    return (report.get("journal") or {}).get("events", [])


def run_lowest(report: dict) -> float | None:
    values = [w["min_health"] for w in report.get("waves", []) if "min_health" in w]
    return min(values) if values else None


def overview(reports: list[dict]) -> list[str]:
    lines: list[str] = []
    groups: dict[tuple, list[dict]] = defaultdict(list)
    for report in reports:
        groups[(report.get("difficulty_id", "?"), report.get("game_version", "?"))].append(report)
    for (difficulty, version), group in sorted(groups.items()):
        wins = sum(won(r) for r in group)
        deaths = [r["wave_reached"] for r in group if not won(r)]
        killers = Counter(e.get("killer", "?") for r in group for e in events(r) if e.get("k") == "death")
        players = len({r.get("_player") for r in group if r.get("_player")})
        lines.append(f"## {difficulty} · v{version}: {len(group)} runs"
                     + (f" from {players} players" if players else "")
                     + f", {wins} wins ({pct(wins / len(group))})"
                     + (f", median death wave {med(deaths)}" if deaths else ""))
        lows = [v for v in (run_lowest(r) for r in group) if v is not None]
        lines.append(f"closest call per run: median {pct(med(lows))}, min {pct(min(lows) if lows else None)}"
                     + (f" · killed by: {', '.join(f'{k} {n}' for k, n in killers.most_common())}" if killers else ""))
        buckets: dict[str, list[float]] = defaultdict(list)
        sources: Counter = Counter()
        for report in group:
            for wave in report.get("waves", []):
                n = int(wave.get("wave", 0))
                bucket = f"W{(n - 1) // 5 * 5 + 1}-{(n - 1) // 5 * 5 + 5}" if n <= 20 else "W21+"
                if "min_health" in wave:
                    buckets[bucket].append(wave["min_health"])
                for source, (_, damage) in (wave.get("hits_by_source") or {}).items():
                    sources[source] += damage
        if buckets:
            lines.append("median lowest HP per wave: " + ", ".join(f"{b} {pct(med(v))}" for b, v in sorted(buckets.items(), key=lambda i: (i[0] == "W21+", int(i[0][1:].split("-")[0])))))
        total = sum(sources.values())
        if total:
            lines.append("damage taken by source: " + ", ".join(f"{k} {pct(v / total)}" for k, v in sources.most_common(8)))
        lines.append("")
    return lines


def offer_name(offer: dict) -> str:
    name = offer.get("weapon") or offer.get("id", "?")
    return f"{name}{' T' + str(int(offer['tier'])) if offer.get('weapon') and offer.get('tier') else ''}"


def describe(event: dict) -> str | None:
    kind = event.get("k")
    if kind == "buy":
        return f"buy {offer_name(event)} R{int(event.get('rarity', 0))} {int(event.get('price', 0))}c"
    if kind == "reroll":
        return f"reroll {int(event.get('price', 0))}c (dropped {', '.join(offer_name(o) for o in event.get('rejected', []))})"
    if kind == "shop_leave":
        left = ", ".join(f"{offer_name(o)} {int(o.get('price', 0))}c" for o in event.get("left", []))
        return f"left shop with {int(event.get('coins', 0))}c" + (f" (skipped {left})" if left else "")
    if kind == "sell":
        return f"sell {event.get('id')} T{int(event.get('tier', 0))} +{int(event.get('refund', 0))}c"
    if kind == "merge":
        return f"merge {event.get('weapon') or (event.get('result') or {}).get('id', '')}"
    if kind == "evolve":
        return f"evolve {event.get('recipe')} -> {(event.get('result') or {}).get('id')}"
    if kind == "enchant":
        return "enchant " + ", ".join(f"{a.get('weapon')}+{a.get('id')}" for a in event.get("actions", []))
    if kind == "talents":
        return "talents " + ", ".join(p.get("id", "?") + (f"/{p['stat']}" if p.get("stat") else "") for p in event.get("picks", []))
    if kind == "level_pick":
        return f"level {event.get('stat')} (of {', '.join(event.get('offered', []))})"
    if kind == "level_reroll":
        return f"level reroll {int(event.get('price', 0))}c"
    if kind == "chest":
        return f"chest {event.get('item')} {'kept' if event.get('keep') else 'scrapped'}"
    if kind == "affix_chest":
        return f"affix {event.get('affix')} on {event.get('weapon')}" if event.get("keep") else "affix chest scrapped"
    if kind == "relic":
        return f"relic {event.get('id')} (of {', '.join(event.get('offered', []))})"
    if kind == "endless":
        return "continued into endless"
    return None


def wave_line(wave: dict) -> str:
    hits = wave.get("hits_by_source") or {}
    total_taken = wave.get("damage_taken", 0)
    sources = ", ".join(f"{k} {round(v[1])}/{int(v[0])}h" for k, v in sorted(hits.items(), key=lambda i: -i[1][1])[:4])
    behaviour = wave.get("behaviour") or {}
    parts = [
        f"W{int(wave.get('wave', 0))} {wave.get('profile_id', '')} {round(wave.get('combat_seconds', 0))}s",
        f"kills {int(wave.get('kills', 0))}, peak {int(wave.get('peak_enemies_alive', 0))} enemies/{int(wave.get('peak_enemy_projectiles', 0))} proj, elites {int(wave.get('elites_killed', 0))}/{int(wave.get('elites_spawned', 0))}",
        f"dps avg {round(wave.get('average_dps', 0))} peak {round(wave.get('peak_dps', 0))}",
        f"taken {round(total_taken)}" + (f" ({sources})" if sources else "") + f", healed {round(wave.get('healing', 0))}",
        f"lowest HP {pct(wave.get('min_health'))}" + (f" ({int(wave['close_calls'])} close calls)" if wave.get("close_calls") else ""),
    ]
    if behaviour:
        parts.append(f"moving {pct(behaviour.get('moving_share'))}, edge {pct(behaviour.get('edge_share'))}, crowded {pct(behaviour.get('crowded_share'))}, nearest enemy avg {behaviour.get('avg_enemy_distance')}")
    parts.append(f"dodges {int(wave.get('dodges', 0))}, dashes {int(wave.get('dashes', 0))}")
    if wave.get("boss_ttk"):
        parts.append(f"boss TTK {wave['boss_ttk']:.1f}s")
    parts.append(f"+{int(wave.get('coins_collected', 0))}c")
    return " | ".join(parts)


def run_detail(report: dict) -> list[str]:
    start = next((e for e in events(report) if e.get("k") == "run_start"), {})
    lines = [f"### run {report.get('run_id', '?')} · {report.get('ended_at', '')} · {report.get('class_id')} · {report.get('difficulty_id')}"
             f" · start {start.get('starter', '?')} · {'WIN' if won(report) else 'DEATH'} at wave {report.get('wave_reached')}"
             + (" · endless" if report.get("endless_enabled") else "") + (" · debug build" if report.get("debug_build") else "")]
    decisions: dict[int, list[str]] = defaultdict(list)
    for event in events(report):
        text = describe(event)
        if text:
            decisions[int(event.get("w", 0))].append(text)
    for wave in report.get("waves", []):
        lines.append(wave_line(wave))
        after = decisions.get(int(wave.get("wave", 0)))
        if after:
            lines.append("  -> " + "; ".join(after))
    death = next((e for e in events(report) if e.get("k") == "death"), None)
    if death:
        lines.append(f"death: by {death.get('killer', '?')} after {death.get('wave_time')}s, {death.get('enemies')} enemies, "
                     f"{death.get('enemy_projectiles')} projectiles, boss alive {death.get('boss')}, {death.get('recent_taken_per_min')} dmg/min")
    weapons = ", ".join(f"{w.get('id')} T{w.get('tier')}" for w in report.get("weapons", []))
    damage = report.get("telemetry", {}).get("weapon_damage", {})
    total = sum(damage.values()) or 1
    lines.append(f"final: weapons {weapons}; items {json.dumps(report.get('items', {}))}; relics {report.get('relics', [])}")
    if damage:
        lines.append("damage share: " + ", ".join(f"{k} {pct(v / total)}" for k, v in sorted(damage.items(), key=lambda i: -i[1])))
    lines.append("")
    return lines


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("paths", nargs="+", type=Path)
    parser.add_argument("--difficulty", help="only this difficulty id (easy, normal, hard, hell)")
    parser.add_argument("--version", help="only this game version")
    parser.add_argument("--include-debug", action="store_true", help="keep reports from debug builds")
    parser.add_argument("--runs", type=int, default=5, help="detail the latest N runs (0: none, -1: all)")
    parser.add_argument("--run", help="detail only this run id")
    args = parser.parse_args()
    reports = [r for r in load_reports(args.paths)
               if (args.include_debug or not r.get("debug_build"))
               and (not args.difficulty or r.get("difficulty_id") == args.difficulty)
               and (not args.version or r.get("game_version") == args.version)]
    if not reports:
        print("no matching reports")
        return
    lines = [f"# {len(reports)} Denti runs", ""] + overview(reports)
    if args.run:
        selected = [r for r in reports if r.get("run_id") == args.run]
    else:
        selected = reports if args.runs < 0 else reports[-args.runs:] if args.runs else []
    for report in selected:
        lines.extend(run_detail(report))
    print("\n".join(lines))


if __name__ == "__main__":
    main()
