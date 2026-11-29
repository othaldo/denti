"""Mirror run reports from the Denti report server into a local folder.

Needs the server URL and the read token, either as arguments or in
`.godot/report_server.json` ({"url": "...", "token": "..."}; .godot is not
committed). Already downloaded reports are skipped.

    python tools/fetch_reports.py
    python tools/summarize_runs.py .godot/fetched_reports --difficulty hell
"""

from __future__ import annotations

import argparse
import json
from pathlib import Path
import urllib.parse
import urllib.request

ROOT = Path(__file__).resolve().parents[1]
CONFIG = ROOT / ".godot" / "report_server.json"


def get(url: str, token: str) -> bytes:
    request = urllib.request.Request(url, headers={"Authorization": f"Bearer {token}", "User-Agent": "denti-report-fetch"})
    with urllib.request.urlopen(request, timeout=30) as response:
        return response.read()


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--url", help="worker URL, e.g. https://denti-reports.NAME.workers.dev")
    parser.add_argument("--token", help="READ_TOKEN of the worker")
    parser.add_argument("--out", type=Path, default=ROOT / ".godot" / "fetched_reports")
    args = parser.parse_args()
    config = json.loads(CONFIG.read_text(encoding="utf-8-sig")) if CONFIG.exists() else {}
    base = (args.url or config.get("url", "")).rstrip("/")
    token = args.token or config.get("token", "")
    if not base or not token:
        raise SystemExit(f"Missing URL/token: pass --url/--token or create {CONFIG}")
    cursor, fetched, known = None, 0, 0
    while True:
        page = json.loads(get(f"{base}/reports" + (f"?cursor={urllib.parse.quote(cursor)}" if cursor else ""), token))
        for entry in page["keys"]:
            target = args.out / entry["key"].removeprefix("reports/")
            if target.exists():
                known += 1
                continue
            target.parent.mkdir(parents=True, exist_ok=True)
            target.write_bytes(get(f"{base}/{urllib.parse.quote(entry['key'])}", token))
            fetched += 1
        cursor = page.get("cursor")
        if not cursor:
            break
    print(f"{fetched} new, {known} already present -> {args.out}")


if __name__ == "__main__":
    main()
