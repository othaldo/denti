"""Make looping Web samples loop like the stream they come from.

Godot's Web sample player (GodotAudio.SampleNode in the exported index.js)
does not loop natively: when a looping sample ends it starts a new source at
the offset its play() call began from. Music resumed mid-track therefore
repeats the stretch from the resume point to the end over and over, and the
track's loop offset is ignored. The engine only passes that offset on as whole
seconds, so the game registers the exact loop start per stream object in
globalThis.dentiSampleLoopStarts; the patched node loops on the browser's
audio thread from there (from 0 when none is registered) to the end.

Usage: python3 tools/patch_web_audio.py build/web/index.js
"""

from pathlib import Path
import sys

MARKER = "dentiSampleLoopStarts"
BUFFER = "this._source.buffer=this.getSample().getAudioBuffer();"
METHOD_ANCHOR = "getPlaybackRate(){return this._playbackRate}"
APPLY_LOOP = (
    "_applyDentiLoop(){if(this.getSample().loopMode!==\"forward\"){return}"
    "const starts=globalThis.dentiSampleLoopStarts;"
    "const begin=starts!=null&&starts[this.streamObjectId]!=null?starts[this.streamObjectId]:0;"
    "const end=this._source.buffer.duration;"
    "this._source.loop=true;this._source.loopStart=begin<end?begin:0;this._source.loopEnd=end}"
)


class PatchError(RuntimeError):
    pass


def patch(source: str) -> str:
    if MARKER in source:
        return source
    # One in the constructor, one in _restart (unpause / loop restart).
    if source.count(BUFFER) != 2:
        raise PatchError("expected 2 SampleNode buffer assignments, found %d" % source.count(BUFFER))
    if source.count(METHOD_ANCHOR) != 1:
        raise PatchError("SampleNode.getPlaybackRate not found exactly once")
    source = source.replace(BUFFER, BUFFER + "this._applyDentiLoop();")
    return source.replace(METHOD_ANCHOR, APPLY_LOOP + METHOD_ANCHOR)


def main(argv: list[str]) -> int:
    if len(argv) != 2:
        print(__doc__.strip().splitlines()[-1], file=sys.stderr)
        return 2
    path = Path(argv[1])
    original = path.read_text(encoding="utf-8")
    try:
        patched = patch(original)
    except PatchError as error:
        print("patch_web_audio: %s (Godot's Web audio code changed?)" % error, file=sys.stderr)
        return 1
    if patched != original:
        path.write_text(patched, encoding="utf-8")
        print("patch_web_audio: looping samples patched in %s" % path)
    else:
        print("patch_web_audio: %s already patched" % path)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
