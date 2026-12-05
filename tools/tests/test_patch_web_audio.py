"""Looping Web samples must loop natively from the registered loop start."""

import importlib.util
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest

TOOLS = Path(__file__).resolve().parents[1]
spec = importlib.util.spec_from_file_location("patch_web_audio", TOOLS / "patch_web_audio.py")
patcher = importlib.util.module_from_spec(spec)
spec.loader.exec_module(patcher)

# The SampleNode pieces the patch touches, as Godot 4.7 exports them.
SAMPLE_NODE = (
    "class SampleNode{constructor(params,options={}){this.streamObjectId=params.streamObjectId;"
    "this._source=GodotAudio.ctx.createBufferSource();"
    "this._source.buffer=this.getSample().getAudioBuffer();this._addEndedListener()}"
    "getPlaybackRate(){return this._playbackRate}"
    "getSample(){return GodotAudio.Sample.getSample(this.streamObjectId)}"
    "_restart(){this._source=GodotAudio.ctx.createBufferSource();"
    "this._source.buffer=this.getSample().getAudioBuffer();this._addEndedListener()}"
    "_addEndedListener(){}}"
)

HARNESS = """
const GodotAudio = {
  ctx: {createBufferSource: () => ({loop: false, loopStart: 0, loopEnd: 0, buffer: null})},
  Sample: {getSample: id => ({loopMode: id === "sfx" ? "disabled" : "forward",
                              getAudioBuffer: () => ({duration: 120})})},
};
%s
globalThis.dentiSampleLoopStarts = {"42": 10.5};
const music = new SampleNode({streamObjectId: "42"});
const unknown = new SampleNode({streamObjectId: "7"});
const sfx = new SampleNode({streamObjectId: "sfx"});
music._restart();
console.log(JSON.stringify([music._source, unknown._source, sfx._source]));
"""


class PatchWebAudioTests(unittest.TestCase):
    def test_patch_hooks_both_sources_and_is_idempotent(self):
        patched = patcher.patch(SAMPLE_NODE)
        self.assertEqual(patched.count("this._applyDentiLoop();"), 2)
        self.assertEqual(patcher.patch(patched), patched)

    def test_unknown_godot_code_fails_loudly(self):
        with self.assertRaises(patcher.PatchError):
            patcher.patch(SAMPLE_NODE.replace("_restart()", "_reload()", 1).replace(patcher.BUFFER, "", 1))

    @unittest.skipUnless(shutil.which("node"), "node not installed")
    def test_patched_sources_loop_from_registered_start(self):
        with tempfile.TemporaryDirectory() as directory:
            script = Path(directory) / "harness.js"
            script.write_text(HARNESS % patcher.patch(SAMPLE_NODE), encoding="utf-8")
            output = subprocess.run(["node", str(script)], capture_output=True, text=True, check=True).stdout
        music, unknown, sfx = __import__("json").loads(output)
        self.assertEqual(music, {"loop": True, "loopStart": 10.5, "loopEnd": 120, "buffer": {"duration": 120}})
        self.assertEqual((unknown["loop"], unknown["loopStart"]), (True, 0))
        self.assertFalse(sfx["loop"])


if __name__ == "__main__":
    unittest.main()
