extends Control
## Main menu background: a dark blue sky with layered waves rising from the
## bottom left to the top right, in the same colours as the Knative website.
## Everything is drawn in code, so it scales with the window and needs no image.

const SKY_TOP := Color("#14365a")
const SKY_BOTTOM := Color("#1d4f7c")

# Back to front. "left"/"right" are the wave height at each edge as a fraction
# of the screen height, "amp" the wave size in pixels, "len" the wavelength in
# pixels and "speed" how fast it drifts.
const BANDS := [
	{"color": Color("#1f5f9e"), "left": 0.80, "right": 0.10, "amp": 18.0, "len": 900.0, "speed": 0.15},
	{"color": Color("#2a74b8"), "left": 0.92, "right": 0.30, "amp": 14.0, "len": 700.0, "speed": 0.22},
	{"color": Color("#3b8fca"), "left": 1.12, "right": 0.53, "amp": 12.0, "len": 600.0, "speed": 0.30},
	{"color": Color("#56acd3"), "left": 1.20, "right": 0.70, "amp": 10.0, "len": 520.0, "speed": 0.38},
]

# Thin light stripe that runs between the second and third band.
const STRIPE_COLOR := Color("#bfe0f2")
const STRIPE := {"left": 1.08, "right": 0.42, "amp": 13.0, "len": 650.0, "speed": 0.26}
const STRIPE_WIDTH := 10.0

const STEP := 16.0  # pixels between points on a wave

# Columns of short hand-drawn looking dashes over the lower right waves, like
# the knative.dev hero. They don't move, only the waves under them do.
const HATCH_COLOR := Color(0.07, 0.25, 0.42, 0.4)
const HATCH_WIDTH := 3.0
const HATCH_FROM := 0.42  # starts at this fraction of the width
const HATCH_COLUMN_GAP := 76.0
const HATCH_ROW_GAP := 14.0

var _time := 0.0
var _hatch := PackedVector2Array()
var _hatch_size := Vector2.ZERO


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	var w := size.x
	var h := size.y
	draw_polygon(
		PackedVector2Array([Vector2(0, 0), Vector2(w, 0), Vector2(w, h), Vector2(0, h)]),
		PackedColorArray([SKY_TOP, SKY_TOP, SKY_BOTTOM, SKY_BOTTOM])
	)
	for i in BANDS.size():
		draw_colored_polygon(_band(BANDS[i], w, h), BANDS[i].color)
		if i == 1:
			draw_polyline(_curve(STRIPE, w, h), STRIPE_COLOR, STRIPE_WIDTH, true)
	if _hatch_size != size:
		_build_hatch(w, h)
	draw_multiline(_hatch, HATCH_COLOR, HATCH_WIDTH)


# Dashes start a bit under the light stripe and go to the bottom. Lengths and
# tilt vary a little per dash (from a fixed seed) so it looks drawn by hand.
func _build_hatch(w: float, h: float) -> void:
	_hatch_size = size
	_hatch = PackedVector2Array()
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var x := w * HATCH_FROM
	while x < w:
		var top: float = lerpf(STRIPE.left, STRIPE.right, x / w) * h + 40.0
		var tilt := rng.randf_range(0.1, 0.25)
		var y := top
		while y < h:
			var length := rng.randf_range(26.0, 42.0)
			var start := Vector2(x + rng.randf_range(-3.0, 3.0), y)
			_hatch.append(start)
			_hatch.append(start + Vector2(length, -length * tilt))
			y += HATCH_ROW_GAP
		x += HATCH_COLUMN_GAP


func _wave_y(band: Dictionary, x: float, w: float, h: float) -> float:
	var base: float = lerpf(band.left, band.right, x / w) * h
	return base + band.amp * sin(TAU * x / band.len + _time * band.speed)


func _curve(band: Dictionary, w: float, h: float) -> PackedVector2Array:
	var points := PackedVector2Array()
	var x := 0.0
	while x < w + STEP:
		points.append(Vector2(x, _wave_y(band, x, w, h)))
		x += STEP
	return points


func _band(band: Dictionary, w: float, h: float) -> PackedVector2Array:
	var points := _curve(band, w, h)
	# Close the shape well below the screen, some waves start below the bottom edge.
	var bottom := h * 2.0
	points.append(Vector2(points[-1].x, bottom))
	points.append(Vector2(0, bottom))
	return points
