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
        color_rect.tooltip_text = "CLICK_TO_COPY"

        $VBoxContainer/Colors.add_child(color_rect)
        color_rect.resized.connect(make_square.bind(color_rect))
        color_rect.gui_input.connect(copy_to_clipboard.bind(color_rect))
        color_rect.mouse_exited.connect(reset_tooltip.bind(color_rect))

    for c: Color in color_array:
        var hex_label = Label.new()
        hex_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        hex_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER + Control.SIZE_EXPAND
        hex_label.text = "#" + c.to_html()
        hex_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        $VBoxContainer/Colors.add_child(hex_label)



func copy_to_clipboard(ev: InputEvent, rect: ColorRect):
    if not (ev is InputEventMouseButton):
        return

    var event: InputEventMouseButton = ev
    if event.button_index != MouseButton.MOUSE_BUTTON_LEFT or event.pressed:
        return

    var hex = "#" + rect.color.to_html()
    DisplayServer.clipboard_set(hex)
    rect.tooltip_text = "COPIED"


func reset_tooltip(rect: ColorRect):
    rect.tooltip_text = "CLICK_TO_COPY"


func make_square(rect: ColorRect):
    var wid = rect.size.x
    rect.custom_minimum_size = Vector2(wid, wid)
