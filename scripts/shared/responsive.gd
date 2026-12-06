class_name Responsive
extends BoxContainer
## Rearranges for wide screens: the box turns, and a grid inside can change its columns.

## The smallest wide screen, in interface pixels.
const WIDE := Vector2i(640, 360)

## Stacked in a column on wide screens only, or the other way round.
@export var vertical_when_wide := false
@export var hide_when_wide := false
@export var grid: GridContainer
@export var columns_when_wide := 2

var _tall_columns := 0


static func is_wide(canvas: Vector2) -> bool:
	return canvas.x >= WIDE.x and canvas.x * 3.0 >= canvas.y * 4.0


func _ready() -> void:
	if grid:
		_tall_columns = grid.columns
	owner.resized.connect(_fit)
	_fit()


func _fit() -> void:
	var wide := is_wide(owner.size)
	vertical = wide == vertical_when_wide
	if grid:
		grid.columns = columns_when_wide if wide else _tall_columns
	if hide_when_wide:
		visible = not wide
