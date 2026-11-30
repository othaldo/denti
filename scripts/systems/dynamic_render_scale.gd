class_name DynamicRenderScale
extends RefCounted
## Web only: lowers the rendering resolution in steps while combat stays below
## LOW_FPS. Godot's web canvas takes its pixel size from window.devicePixelRatio;
## scaling that value shrinks the drawing buffer and the browser stretches it
## back to the window, so layout, UI and input stay untouched.
## Below MIN_HEIGHT nothing is gained over economy mode, which takes over.

const LOW_FPS := 50.0
const SAMPLE_SECONDS := 1.0
const LOW_FPS_WINDOWS := 2
## Time to settle after a run start or a step before measuring again.
const WARMUP_SECONDS := 2.0
## Each step keeps this share of the rendered height (about 64 % of the pixels).
const STEP := 0.8
## The logical layout height; lower would only blur what economy mode renders.
const MIN_HEIGHT := 720

const INSTALL_JS := """
(function () {
	if (!window.__dentiRender) {
		const own = Object.getOwnPropertyDescriptor(window, 'devicePixelRatio');
		const proto = Object.getOwnPropertyDescriptor(Window.prototype, 'devicePixelRatio');
		const getter = (own && own.get) || (proto && proto.get);
		const fixed = window.devicePixelRatio || 1;
		const native = getter ? function () { return getter.call(window) || 1; } : function () { return fixed; };
		window.__dentiRender = { native: native, scale: 1 };
		Object.defineProperty(window, 'devicePixelRatio', {
			configurable: true,
			get: function () { return window.__dentiRender.native() * window.__dentiRender.scale; },
		});
	}
	window.__dentiRender.scale = %s;
	return window.innerHeight * window.__dentiRender.native();
})()
"""

var warmup_elapsed: float = 0.0
var sample_elapsed: float = 0.0
var sample_frames: int = 0
var low_fps_windows: int = 0


func suspend() -> void:
	warmup_elapsed = 0.0
	sample_elapsed = 0.0
	sample_frames = 0
	low_fps_windows = 0


## True when the frame rate stayed low long enough for the next step.
func observe_frame(frame_seconds: float) -> bool:
	if frame_seconds <= 0.0:
		return false
	if warmup_elapsed < WARMUP_SECONDS:
		warmup_elapsed += frame_seconds
		return false
	sample_elapsed += frame_seconds
	sample_frames += 1
	if sample_elapsed < SAMPLE_SECONDS:
		return false
	var fps := float(sample_frames) / sample_elapsed
	low_fps_windows = low_fps_windows + 1 if fps < LOW_FPS else 0
	sample_elapsed = 0.0
	sample_frames = 0
	if low_fps_windows < LOW_FPS_WINDOWS:
		return false
	suspend()
	return true


## Rendered height for a native height and a stored cap (0 = no cap).
static func render_height(native_height: float, cap: int) -> int:
	if cap <= 0 or native_height <= cap:
		return roundi(native_height)
	return cap


## The next lower cap, never below MIN_HEIGHT; 0 once MIN_HEIGHT is reached.
static func next_cap(current_height: int) -> int:
	if current_height <= MIN_HEIGHT:
		return 0
	return maxi(floori(current_height * STEP), MIN_HEIGHT)


static func scale_for(native_height: float, cap: int) -> float:
	if native_height <= 0.0:
		return 1.0
	return clampf(float(render_height(native_height, cap)) / native_height, 0.05, 1.0)


## Applies `scale` to the web canvas and returns the native height in device
## pixels; 0 outside the browser.
static func apply(scale: float) -> float:
	if not OS.has_feature("web"):
		return 0.0
	var result: Variant = JavaScriptBridge.eval(INSTALL_JS % String.num(scale, 4), true)
	return float(result) if result != null else 0.0
