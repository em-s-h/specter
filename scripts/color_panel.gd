class_name ColorPanel
extends PanelContainer


var panel_name: String
var color_array: Array[Color]


func _ready():
    $VBoxContainer/Name.text = panel_name.to_upper()
    assert(not color_array.is_empty())

    for c: Color in color_array:
        var color_rect = ColorRect.new()
        color_rect.color = c
        color_rect.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        color_rect.size_flags_vertical = Control.SIZE_SHRINK_CENTER + Control.SIZE_EXPAND
        color_rect.tooltip_text = "#" + c.to_html()
        $VBoxContainer/Colors.add_child(color_rect)
        color_rect.resized.connect(make_square.bind(color_rect))

func make_square(rect: ColorRect):
    var wid = rect.size.x
    rect.custom_minimum_size = Vector2(wid, wid)
