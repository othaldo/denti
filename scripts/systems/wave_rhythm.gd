class_name WaveRhythm
extends RefCounted
## Tension curve of an ordinary wave: the stream builds up, drops into a short
## breather after the middle, then swells into a final rush. The curve is
## normalized to a mean of 1, so a wave keeps its total stream size.

## (wave progress, relative stream rate) pairs, linearly interpolated.
const POINTS: Array[Vector2] = [
	Vector2(0.0, 0.70),
	Vector2(0.16, 1.0),
	Vector2(0.44, 1.18),
	Vector2(0.48, 0.38),
	Vector2(0.57, 0.38),
	Vector2(0.62, 1.08),
	Vector2(0.85, 1.20),
	Vector2(0.88, 1.55),
	Vector2(1.0, 1.55),
]
const BREATHER := Vector2(0.48, 0.57)
const FINALE_START := 0.88

static var _mean: float = 0.0


static func raw(progress: float) -> float:
	progress = clampf(progress, 0.0, 1.0)
	for index in range(1, POINTS.size()):
		var right := POINTS[index]
		if progress <= right.x:
			var left := POINTS[index - 1]
			var span := maxf(right.x - left.x, 0.0001)
			return lerpf(left.y, right.y, (progress - left.x) / span)
	return POINTS[-1].y


static func mean() -> float:
	if _mean <= 0.0:
		var total := 0.0
		for index in range(1, POINTS.size()):
			var left := POINTS[index - 1]
			var right := POINTS[index]
			total += (right.x - left.x) * (left.y + right.y) * 0.5
		_mean = total
	return _mean


## Stream rate multiplier at a wave progress in [0, 1].
static func factor(progress: float) -> float:
	return raw(progress) / mean()


static func in_breather(progress: float) -> bool:
	return progress >= BREATHER.x and progress <= BREATHER.y


static func in_finale(progress: float) -> bool:
	return progress >= FINALE_START
