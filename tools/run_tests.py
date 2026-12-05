"""Run Godot tests with isolated user data, bounded parallelism and timing reports."""

from __future__ import annotations

import argparse
import concurrent.futures
import fnmatch
import json
import os
from pathlib import Path
import shutil
import signal
import subprocess
import sys
import time
import uuid

ROOT = Path(__file__).resolve().parents[1]


def select_tests(root: Path, patterns: list[str], suite: str = "core") -> list[Path]:
    if suite not in {"core", "extended", "all"}:
        raise ValueError(f"Unknown test suite: {suite}")
    directory = root / "tests"
    tests = list(directory.glob("*.gd")) if suite != "extended" else []
    if suite != "core":
        tests.extend((directory / "extended").glob("*.gd"))
    tests.sort()
    if patterns:
        tests = [test for test in tests if any(
            fnmatch.fnmatchcase(test.stem, pattern) or fnmatch.fnmatchcase(test.name, pattern)
            for pattern in patterns
        )]
    if not tests:
        raise ValueError(f"No tests matched in suite '{suite}'; use --suite all to include "
                         "debug/art/exhaustive checks. Refusing to pass an empty suite.")
    # Logs and user-data directories are keyed by stem across both suites.
    if len({test.stem for test in tests}) != len(tests):
        raise ValueError("Test names must be unique across suites.")
    return tests


def parse_shard(value: str) -> tuple[int, int]:
    """Parse "index/count" (1-based), e.g. "2/3"."""
    try:
        index_text, count_text = value.split("/")
        index, count = int(index_text), int(count_text)
    except ValueError:
        raise argparse.ArgumentTypeError("use INDEX/COUNT, e.g. 2/3") from None
    if count < 1 or not 1 <= index <= count:
        raise argparse.ArgumentTypeError("INDEX must be between 1 and COUNT")
    return index, count


def shard_tests(tests: list[Path], durations: dict[str, float], index: int, count: int) -> list[Path]:
    """Deterministically split tests into `count` groups of similar total duration.

    Every shard computes the same assignment from the same baseline, so the
    shards together run each selected test exactly once.
    """
    if count == 1:
        return list(tests)
    known = sorted(seconds for seconds in durations.values() if seconds > 0)
    fallback = known[len(known) // 2] if known else 1.0
    loads = [0.0] * count
    assigned: list[list[Path]] = [[] for _ in range(count)]
    # Longest first onto the lightest shard; names break ties reproducibly.
    for test in sorted(tests, key=lambda test: (-durations.get(test.stem, fallback), test.stem)):
        target = min(range(count), key=lambda shard: (loads[shard], shard))
        assigned[target].append(test)
        loads[target] += durations.get(test.stem, fallback)
    return assigned[index - 1]


def isolated_environment(directory: Path) -> dict[str, str]:
    environment = os.environ.copy()
    directory.mkdir(parents=True, exist_ok=True)
    # Chained tests clear user:// between scripts; only inside this folder.
    environment["DENTI_TEST_USERDATA"] = str(directory.resolve())
    if sys.platform == "win32":
        environment["APPDATA"] = str(directory)
    elif sys.platform.startswith("linux"):
        environment["XDG_DATA_HOME"] = str(directory)
    else:
        raise ValueError("User-data isolation currently supports Windows and Linux only.")
    return environment


def resource_path(test: Path) -> str:
    return "res://" + test.relative_to(ROOT).as_posix()


def godot_command(godot: str, test: Path, engine_log: Path, chain: list[Path] | None = None) -> list[str]:
    command = [godot, "--headless", "--fixed-fps", "60", "--path", str(ROOT),
               "--log-file", str(engine_log), "--script", resource_path(test)]
    if chain:
        # tests/support/test_chain.gd runs these after the first, in the same process.
        command += ["--", "--chain=" + ",".join(resource_path(test) for test in chain)]
    return command


def stop_process(process: subprocess.Popen) -> None:
    if process.poll() is not None:
        return
    if sys.platform == "win32":
        # The console executable can launch a child Godot process.
        subprocess.run(["taskkill", "/PID", str(process.pid), "/T", "/F"],
                       stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, check=False)
        if process.poll() is None:
            process.kill()
    else:
        try:
            os.killpg(process.pid, signal.SIGKILL)
        except ProcessLookupError:
            pass
    process.wait()


def run_one(godot: str, test: Path, run_dir: Path, timeout: float) -> dict:
    log_path = run_dir / (test.stem + ".log")
    engine_log = run_dir / (test.stem + ".engine.log")
    environment = isolated_environment(run_dir / "userdata" / test.stem)
    started = time.perf_counter()
    timed_out = False
    process = None
    with log_path.open("w", encoding="utf-8") as output:
        try:
            process = subprocess.Popen(godot_command(godot, test, engine_log), cwd=ROOT,
                                       env=environment, stdout=output, stderr=subprocess.STDOUT,
                                       start_new_session=sys.platform != "win32")
            process.wait(timeout=timeout)
        except subprocess.TimeoutExpired:
            timed_out = True
            stop_process(process)
        except BaseException:
            if process is not None:
                stop_process(process)
            raise
    text = log_path.read_text(encoding="utf-8", errors="replace")
    return result_for(test.stem, text, process.returncode, timed_out,
                      time.perf_counter() - started, log_path)


def result_for(name: str, text: str, exit_code: int | None, timed_out: bool,
               seconds: float, log_path: Path) -> dict:
    # Godot can emit script errors and still return exit code zero.
    script_error = "SCRIPT ERROR:" in text
    engine_errors = [line for line in text.splitlines() if line.startswith("ERROR:")]
    leak_warnings = [line for line in text.splitlines()
                     if line.startswith("WARNING:") and "leaked" in line]
    return {"test": name, "seconds": round(seconds, 3),
            "passed": exit_code == 0 and not timed_out and not script_error
                      and not engine_errors and not leak_warnings,
            "exit_code": exit_code, "timed_out": timed_out,
            "script_error": script_error, "engine_errors": engine_errors,
            "leak_warnings": leak_warnings, "log": str(log_path)}


END_MARKER = "DENTI_TEST_END "
BEGIN_MARKER = "DENTI_TEST_BEGIN "


def split_chain_output(text: str) -> tuple[list[tuple[str, int, int]], str]:
    """Per finished test: (its own output, exit code, engine msec at its end).

    Returns the segments in run order and the output after the last test
    (process shutdown), which belongs to no single test.
    """
    segments: list[tuple[str, int, int]] = []
    current: list[str] = []
    for line in text.splitlines(keepends=True):
        if line.startswith(END_MARKER):
            code, msec = line[len(END_MARKER):].split()
            segments.append(("".join(current), int(code), int(msec)))
            current = []
        elif not line.startswith(BEGIN_MARKER):
            current.append(line)
    return segments, "".join(current)


def make_batches(tests: list[Path], durations: dict[str, float], size: int) -> list[list[Path]]:
    """Group tests into chained processes of at most `size`, balanced by duration."""
    if size <= 1:
        return [[test] for test in tests]
    count = -(-len(tests) // size)
    loads = [0.0] * count
    batches: list[list[Path]] = [[] for _ in range(count)]
    for test in sorted(tests, key=lambda test: (-durations.get(test.stem, 0), test.stem)):
        open_batches = [index for index in range(count) if len(batches[index]) < size]
        target = min(open_batches, key=lambda index: (loads[index], index))
        batches[target].append(test)
        loads[target] += durations.get(test.stem, 0)
    batches.sort(key=lambda batch: -sum(durations.get(test.stem, 0) for test in batch))
    return batches


def run_batch(godot: str, tests: list[Path], run_dir: Path, timeout: float) -> list[dict]:
    """Run tests chained in one process; anything it cannot vouch for runs alone.

    A test that fails in the chain, the test that was running when the process
    died or hung, the ones after it, and every test of a process whose
    shutdown reported errors or leaks are repeated in their own process.
    """
    if len(tests) == 1:
        return [run_one(godot, tests[0], run_dir, timeout)]
    name = tests[0].stem + "+%d" % (len(tests) - 1)
    log_path = run_dir / (name + ".chain.log")
    engine_log = run_dir / (name + ".chain.engine.log")
    environment = isolated_environment(run_dir / "userdata" / name)
    process = None
    hung = False
    with log_path.open("w", encoding="utf-8") as output:
        try:
            process = subprocess.Popen(godot_command(godot, tests[0], engine_log, tests[1:]), cwd=ROOT,
                                       env=environment, stdout=output, stderr=subprocess.STDOUT,
                                       start_new_session=sys.platform != "win32")
            finished, deadline = 0, time.perf_counter() + timeout
            while process.poll() is None:
                time.sleep(0.25)
                done = log_path.read_text(encoding="utf-8", errors="replace").count("\n" + END_MARKER)
                if done > finished:
                    finished, deadline = done, time.perf_counter() + timeout
                elif time.perf_counter() > deadline:
                    hung = True
                    stop_process(process)
        except BaseException:
            if process is not None:
                stop_process(process)
            raise
    segments, shutdown = split_chain_output(log_path.read_text(encoding="utf-8", errors="replace"))
    # After a crash or hang the trailing output belongs to the interrupted test,
    # which runs again alone. After a complete chain it is process shutdown:
    # errors or leaks there cannot be pinned on one test, so all run alone.
    complete = len(segments) == len(tests) and not hung
    shutdown_ok = not complete or (result_for("", shutdown, 0, False, 0, log_path)["passed"]
                                   and process.returncode == segments[-1][1])
    results, solo = [], []
    failed_in_chain: set[str] = set()
    previous_msec = 0
    for index, test in enumerate(tests):
        if index >= len(segments) or not shutdown_ok:
            solo.append(test)
            continue
        text, code, msec = segments[index]
        test_log = run_dir / (test.stem + ".log")
        test_log.write_text(text, encoding="utf-8")
        result = result_for(test.stem, text, code, False, (msec - previous_msec) / 1000, test_log)
        previous_msec = msec
        result["chain"] = name
        if result["passed"]:
            results.append(result)
        else:
            failed_in_chain.add(test.stem)
            solo.append(test)
    for test in solo:
        result = run_one(godot, test, run_dir, timeout)
        result["chain"] = name
        result["rerun_alone"] = True
        result["failed_in_chain"] = test.stem in failed_in_chain
        results.append(result)
    return results


def positive_int(value: str) -> int:
    number = int(value)
    if number < 1:
        raise argparse.ArgumentTypeError("must be at least 1")
    return number


def positive_float(value: str) -> float:
    number = float(value)
    if not 0 < number < float("inf"):
        raise argparse.ArgumentTypeError("must be a finite positive number")
    return number


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--godot", default=os.environ.get("GODOT_BIN", "godot"))
    parser.add_argument("--jobs", type=positive_int, default=min(4, os.cpu_count() or 1))
    parser.add_argument("--timeout", type=positive_float, default=180.0, help="seconds per test")
    parser.add_argument("--suite", choices=["core", "extended", "all"], default="core",
                        help="core gameplay/UI (default), extended checks only, or all tests")
    parser.add_argument("--filter", action="append", default=[], help="test name/glob, repeatable")
    parser.add_argument("--batch", type=positive_int, default=8,
                        help="tests chained per Godot process (1 = every test alone)")
    parser.add_argument("--shard", type=parse_shard, default=(1, 1), metavar="INDEX/COUNT",
                        help="run only one of COUNT duration-balanced groups, e.g. 2/3 (for CI)")
    args = parser.parse_args()
    godot = shutil.which(args.godot)
    if godot is None:
        parser.error("Godot executable not found; set --godot or GODOT_BIN.")
    try:
        tests = select_tests(ROOT, args.filter, args.suite)
        isolated_environment(ROOT / ".godot" / "test_runs")
    except ValueError as error:
        parser.error(str(error))
    if not (ROOT / ".godot" / "global_script_class_cache.cfg").exists():
        parser.error("Import assets first: python tools/import_project.py --godot <godot>")
    report_path = ROOT / ".godot" / "test_results.json"
    durations = {}
    baselines = [ROOT / "docs" / "test_runtime_serial.json", ROOT / "docs" / "test_runtime_core.json",
                 ROOT / "docs" / "test_runtime_extended.json"]
    shard_index, shard_count = args.shard
    # Shards must agree on one split, so they use only the committed baseline.
    # Unsharded runs let local timings override it for the start order.
    for timing_path in baselines + ([report_path] if shard_count == 1 else []):
        try:
            previous = json.loads(timing_path.read_text(encoding="utf-8"))
            durations.update({result["test"]: result["seconds"] for result in previous["results"]})
        except (OSError, ValueError, KeyError, TypeError):
            pass
    tests = shard_tests(tests, durations, shard_index, shard_count)
    shard_label = f" shard {shard_index}/{shard_count}" if shard_count > 1 else ""
    # Start previously slow tests first to avoid a long tail with idle workers.
    tests.sort(key=lambda test: -durations.get(test.stem, 0))
    run_dir = ROOT / ".godot" / "test_runs" / (time.strftime("%Y%m%d-%H%M%S-") + uuid.uuid4().hex[:8])
    run_dir.mkdir(parents=True)
    started = time.perf_counter()
    results = []
    print(f"Running {len(tests)} {args.suite}{shard_label} tests with {args.jobs} workers, "
          f"up to {args.batch} per process (fixed delta 1/60 s).", flush=True)
    batches = make_batches(tests, durations, args.batch)
    with concurrent.futures.ThreadPoolExecutor(max_workers=args.jobs) as executor:
        futures = [executor.submit(run_batch, godot, batch, run_dir, args.timeout) for batch in batches]
        for future in concurrent.futures.as_completed(futures):
            for result in future.result():
                results.append(result)
                status = "PASS" if result["passed"] else "FAIL"
                note = " (alone after failing in its chain)" if result.get("failed_in_chain") else ""
                print(f"{status} {result['test']} ({result['seconds']:.2f}s){note}", flush=True)
                if not result["passed"]:
                    print(Path(result["log"]).read_text(encoding="utf-8", errors="replace"), flush=True)
                    if result["timed_out"]:
                        print(f"Timed out after {args.timeout:g}s.", flush=True)
    elapsed = round(time.perf_counter() - started, 3)
    results.sort(key=lambda result: result["test"])
    failed = sum(not result["passed"] for result in results)
    report = {"seconds": elapsed, "jobs": args.jobs, "suite": args.suite,
              "shard": f"{shard_index}/{shard_count}",
              "count": len(results), "failed": failed,
              "godot": godot, "results": results}
    encoded = json.dumps(report, indent=2) + "\n"
    (run_dir / "results.json").write_text(encoded, encoding="utf-8")
    report_path.write_text(encoded, encoding="utf-8")
    print(f"\n{len(results) - failed}/{len(results)} passed in {elapsed:.2f}s. Logs: {run_dir}")
    print("Slowest tests:")
    for result in sorted(results, key=lambda result: result["seconds"], reverse=True)[:10]:
        print(f"  {result['seconds']:6.2f}s  {result['test']}")
    summary_path = os.environ.get("GITHUB_STEP_SUMMARY")
    if summary_path:
        with open(summary_path, "a", encoding="utf-8") as summary:
            summary.write(f"### Godot tests ({args.suite}{shard_label})\n\n{len(results) - failed}/{len(results)} passed "
                          f"in {elapsed:.2f}s with {args.jobs} workers.\n\n"
                          "| Test | Seconds |\n| --- | ---: |\n")
            for result in sorted(results, key=lambda result: result["seconds"], reverse=True)[:10]:
                summary.write(f"| {result['test']} | {result['seconds']:.2f} |\n")
    return 1 if failed else 0


if __name__ == "__main__":
    raise SystemExit(main())
