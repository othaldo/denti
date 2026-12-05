"""Exercise the runner's failure handling and per-process data isolation."""

import concurrent.futures
import importlib.util
import io
import json
import os
from pathlib import Path
import sys
import tempfile
import unittest
from unittest.mock import patch

spec = importlib.util.spec_from_file_location("run_tests", Path(__file__).resolve().parents[1] / "run_tests.py")
runner = importlib.util.module_from_spec(spec)
spec.loader.exec_module(runner)


class RunnerTests(unittest.TestCase):
    def setUp(self):
        self.temporary = tempfile.TemporaryDirectory()
        self.root = Path(self.temporary.name)
        self.run_dir = self.root / "run"
        self.run_dir.mkdir()
        self.stub = self.root / "fake_godot.py"
        self.stub.write_text('''import json, os, pathlib, sys, time
name = sys.argv[1]
if name == "timeout":
    time.sleep(10)
if name == "script_error":
    print("SCRIPT ERROR: deliberately simulated", flush=True)
elif name == "engine_error":
    print("ERROR: deliberately simulated", flush=True)
elif name == "leak_warning":
    print("WARNING: 2 ObjectDB instances were leaked at exit", flush=True)
elif name == "exit_failure":
    sys.exit(1)
else:
    directory = os.environ.get("APPDATA") if sys.platform == "win32" else os.environ["XDG_DATA_HOME"]
    pathlib.Path(directory, "same_save.json").write_text(name)
    print(json.dumps({"directory": directory, "name": name}), flush=True)
''', encoding="utf-8")
        self.root_patch = patch.object(runner, "ROOT", self.root)
        self.command_patch = patch.object(runner, "godot_command",
                                          side_effect=lambda executable, test, log: [sys.executable, str(self.stub), test.stem])
        self.root_patch.start()
        self.original_command = runner.godot_command
        self.command_patch.start()

    def tearDown(self):
        self.command_patch.stop()
        self.root_patch.stop()
        self.temporary.cleanup()

    def run_test(self, name, timeout=5):
        return runner.run_one("fake", Path(name + ".gd"), self.run_dir, timeout)

    def test_parallel_processes_have_separate_data_without_changing_parent_environment(self):
        before = os.environ.copy()
        with concurrent.futures.ThreadPoolExecutor(max_workers=2) as pool:
            results = list(pool.map(self.run_test, ["first", "second"]))
        self.assertEqual(before, dict(os.environ))
        directories = []
        for result in results:
            self.assertTrue(result["passed"])
            output = json.loads(Path(result["log"]).read_text(encoding="utf-8"))
            directories.append(output["directory"])
            self.assertEqual(Path(output["directory"], "same_save.json").read_text(), result["test"])
        self.assertNotEqual(*directories)

    def test_exit_code_and_zero_exit_script_errors_both_fail(self):
        error = self.run_test("script_error")
        self.assertEqual(error["exit_code"], 0)
        self.assertTrue(error["script_error"])
        self.assertFalse(error["passed"])
        self.assertFalse(self.run_test("exit_failure")["passed"])

    def test_timeout_fails_and_stops_the_process(self):
        result = self.run_test("timeout", timeout=0.2)
        self.assertTrue(result["timed_out"])
        self.assertFalse(result["passed"])
        self.assertLess(result["seconds"], 5)

    def test_zero_exit_engine_errors_fail(self):
        result = self.run_test("engine_error")
        self.assertEqual(result["exit_code"], 0)
        self.assertEqual(result["engine_errors"], ["ERROR: deliberately simulated"])
        self.assertFalse(result["passed"])

    def test_zero_exit_leak_warnings_fail(self):
        result = self.run_test("leak_warning")
        self.assertEqual(result["exit_code"], 0)
        self.assertEqual(len(result["leak_warnings"]), 1)
        self.assertFalse(result["passed"])

    def test_filter_keeps_all_matches_and_rejects_empty_suite(self):
        tests = self.root / "tests"
        tests.mkdir()
        for name in ["weapon_motion", "weapon_layout", "smoke"]:
            (tests / (name + ".gd")).touch()
        selected = runner.select_tests(self.root, ["weapon_*"])
        self.assertEqual([test.stem for test in selected], ["weapon_layout", "weapon_motion"])
        self.assertEqual(len(runner.select_tests(self.root, [])), 3)
        with self.assertRaises(ValueError):
            runner.select_tests(self.root, ["missing_test"])

    def test_suites_partition_tests_without_discovering_support_scripts(self):
        directory = self.root / "tests"
        (directory / "extended").mkdir(parents=True)
        (directory / "support").mkdir()
        (directory / "smoke.gd").touch()
        (directory / "extended" / "boss_routes.gd").touch()
        (directory / "support" / "test_runtime.gd").touch()
        self.assertEqual([t.stem for t in runner.select_tests(self.root, [])], ["smoke"])
        self.assertEqual([t.stem for t in runner.select_tests(self.root, [], "extended")], ["boss_routes"])
        self.assertEqual({t.stem for t in runner.select_tests(self.root, [], "all")}, {"smoke", "boss_routes"})
        self.assertEqual(len(runner.select_tests(self.root, ["boss_*"], "all")), 1)
        with self.assertRaisesRegex(ValueError, "--suite all"):
            runner.select_tests(self.root, ["boss_routes"])
        with self.assertRaises(ValueError):
            runner.select_tests(self.root, [], "typo")

    def test_duplicate_suite_names_cannot_share_logs_or_user_data(self):
        directory = self.root / "tests"
        (directory / "extended").mkdir(parents=True)
        (directory / "same.gd").touch()
        (directory / "extended" / "same.gd").touch()
        with self.assertRaisesRegex(ValueError, "unique"):
            runner.select_tests(self.root, [], "all")

    def test_shards_cover_every_test_once_with_balanced_durations(self):
        tests = [Path(f"tests/t{index}.gd") for index in range(10)]
        durations = {f"t{index}": float(index + 1) for index in range(9)}  # t9 has no baseline
        shards = [runner.shard_tests(tests, durations, index, 3) for index in (1, 2, 3)]
        self.assertEqual(sorted(t.stem for shard in shards for t in shard), sorted(t.stem for t in tests))
        loads = [sum(durations.get(t.stem, 5.0) for t in shard) for shard in shards]
        self.assertLessEqual(max(loads) - min(loads), 2.0)
        self.assertEqual(shards, [runner.shard_tests(list(reversed(tests)), durations, index, 3) for index in (1, 2, 3)])
        self.assertEqual(runner.shard_tests(tests, durations, 1, 1), tests)

    def test_shard_argument_is_one_based_and_bounded(self):
        self.assertEqual(runner.parse_shard("2/3"), (2, 3))
        for value in ["0/3", "4/3", "1/0", "2", "a/b"]:
            with self.assertRaises(runner.argparse.ArgumentTypeError):
                runner.parse_shard(value)

    def test_godot_receives_the_nested_resource_path(self):
        test = self.root / "tests" / "extended" / "boss_routes.gd"
        command = self.original_command("godot", test, self.run_dir / "engine.log")
        self.assertEqual(command[command.index("--script") + 1], "res://tests/extended/boss_routes.gd")

    def test_extended_cli_runs_and_reports_only_the_requested_suite(self):
        directory = self.root / "tests"
        (directory / "extended").mkdir(parents=True)
        (directory / "smoke.gd").touch()
        (directory / "extended" / "art_check.gd").touch()
        (self.root / ".godot").mkdir()
        (self.root / ".godot" / "global_script_class_cache.cfg").touch()
        with patch.object(sys, "argv", ["run_tests.py", "--suite", "extended"]), \
                patch.object(runner.shutil, "which", return_value="fake"), \
                patch.object(sys, "stdout", io.StringIO()), \
                patch.dict(os.environ, {"GITHUB_STEP_SUMMARY": str(self.root / "summary.md")}):
            self.assertEqual(runner.main(), 0)
        report = json.loads((self.root / ".godot" / "test_results.json").read_text())
        self.assertEqual(report["suite"], "extended")
        self.assertEqual([r["test"] for r in report["results"]], ["art_check"])
        self.assertIn("(extended)", (self.root / "summary.md").read_text())

    def run_chain(self, names, timeout=5):
        """Chain stub: each name passes, fails, crashes or hangs in turn."""
        chain = self.root / "fake_chain.py"
        chain.write_text('''import sys, time
for index, name in enumerate(sys.argv[1:]):
    if index:
        print("DENTI_TEST_BEGIN res://tests/" + name + ".gd", flush=True)
    if name == "crash":
        sys.exit(3)
    if name == "hang":
        time.sleep(10)
    print("output of " + name, flush=True)
    if name == "chain_only_failure":
        print("ERROR: depends on the previous test", flush=True)
    print("DENTI_TEST_END %d %d" % (1 if name == "chain_only_failure" else 0, (index + 1) * 1000), flush=True)
if "shutdown_leak" in sys.argv:
    print("WARNING: 1 RID allocations were leaked at exit", flush=True)
''', encoding="utf-8")
        tests = [Path(name + ".gd") for name in names]
        command = lambda executable, test, log, chain_tests=None: (
            [sys.executable, str(chain), test.stem] + [t.stem for t in chain_tests] if chain_tests
            else [sys.executable, str(self.stub), test.stem])
        with patch.object(runner, "godot_command", side_effect=command):
            return {result["test"]: result for result in runner.run_batch("fake", tests, self.run_dir, timeout)}

    def test_chain_splits_output_and_timing_per_test(self):
        results = self.run_chain(["first", "second", "third"])
        self.assertTrue(all(result["passed"] and not result.get("rerun_alone") for result in results.values()))
        self.assertEqual(Path(results["second"]["log"]).read_text(encoding="utf-8").strip(), "output of second")
        self.assertEqual([results[name]["seconds"] for name in ["first", "second", "third"]], [1.0, 1.0, 1.0])

    def test_chain_failure_is_decided_by_a_run_of_its_own(self):
        results = self.run_chain(["first", "chain_only_failure", "third"])
        alone = results["chain_only_failure"]
        self.assertTrue(alone["rerun_alone"] and alone["failed_in_chain"] and alone["passed"])
        self.assertFalse(results["third"].get("rerun_alone"))

    def test_crash_or_hang_reruns_the_current_and_remaining_tests_alone(self):
        for broken in ["crash", "hang"]:
            results = self.run_chain(["first", broken, "third"], timeout=0.5)
            self.assertFalse(results["first"].get("rerun_alone"))
            self.assertTrue(results[broken]["rerun_alone"] and results["third"]["rerun_alone"])
            self.assertTrue(results["third"]["passed"])

    def test_shutdown_leaks_rerun_the_whole_chain_alone(self):
        results = self.run_chain(["first", "shutdown_leak"])
        self.assertTrue(all(result["rerun_alone"] and result["passed"] for result in results.values()))

    def test_batches_cover_every_test_once_and_balance_durations(self):
        tests = [Path(name + ".gd") for name in "abcdefg"]
        durations = {"a": 30, "b": 20, "c": 10, "d": 5, "e": 5, "f": 1, "g": 1}
        batches = runner.make_batches(tests, durations, 3)
        self.assertEqual(sorted(test.stem for batch in batches for test in batch), list("abcdefg"))
        self.assertTrue(all(len(batch) <= 3 for batch in batches))
        self.assertEqual(len(batches), 3)
        self.assertEqual([[test] for test in tests], runner.make_batches(tests, durations, 1))

    def test_chain_arguments_follow_the_first_script(self):
        test = self.root / "tests" / "a.gd"
        command = self.original_command("godot", test, self.run_dir / "e.log", [self.root / "tests" / "b.gd"])
        self.assertEqual(command[-2:], ["--", "--chain=res://tests/b.gd"])
        self.assertIn("DENTI_TEST_USERDATA", runner.isolated_environment(self.root / "data"))


if __name__ == "__main__":
    unittest.main()
