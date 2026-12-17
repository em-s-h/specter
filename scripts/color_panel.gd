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
        color_rect.size_flags_vertical = Control.SIZE_EXPAND_FILL
        color_rect.tooltip_text = "#" + c.to_html()
        $VBoxContainer/Colors.add_child(color_rect)
