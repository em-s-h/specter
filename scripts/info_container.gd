class_name InfoContainer
extends HBoxContainer

const TOP_3_LABEL: String = "top_3_colors"
const BOTTOM_3_LABEL: String = "bottom_3_colors"
const MEDIAN_MEAN_LABEL: String = "median_mean"

@export var TextInfoScene: PackedScene
@export var ColorPanelScene: PackedScene

# TextContainer is there just for the Panel StyleBox, VBoxContainer is what matters.
@onready var text_container: VBoxContainer = $TextContainer/VBoxContainer
@onready var color_container: VBoxContainer = $ColorContainer


func add_text_info(label_name: String, content: String):
    var t: TextInfo = TextInfoScene.instantiate()
    t.label_name = label_name
    t.content = content
    text_container.add_child(t)


func add_color_rects(panel_label: String, colors: Array[Color]):
    var col_p: ColorPanel = ColorPanelScene.instantiate()
    col_p.panel_name = panel_label
    col_p.color_array = colors
    color_container.add_child(col_p)


func _on_img_container_image_process_finished(img_info: Dictionary[StringName, String]) -> void:
    for c in text_container.get_children():
        c.queue_free()

    for c in color_container.get_children():
        c.queue_free()

    var col_ar: Array[Color]

    col_ar.append(Color.html(img_info[ImageContainer.KEY_TOP_1_COLOR]))
    col_ar.append(Color.html(img_info[ImageContainer.KEY_TOP_2_COLOR]))
    col_ar.append(Color.html(img_info[ImageContainer.KEY_TOP_3_COLOR]))
    add_color_rects(TOP_3_LABEL, col_ar)

    col_ar.clear()
    col_ar.append(Color.html(img_info[ImageContainer.KEY_BOTTOM_1_COLOR]))
    col_ar.append(Color.html(img_info[ImageContainer.KEY_BOTTOM_2_COLOR]))
    col_ar.append(Color.html(img_info[ImageContainer.KEY_BOTTOM_3_COLOR]))
    add_color_rects(BOTTOM_3_LABEL, col_ar)

    col_ar.clear()
    col_ar.append(Color.html(img_info[ImageContainer.KEY_MEDIAN_COLOR]))
    col_ar.append(Color.html(img_info[ImageContainer.KEY_MEAN_COLOR]))
    col_ar.append(Color.html(img_info[ImageContainer.KEY_UNIQUE_MEAN_COLOR]))
    add_color_rects(MEDIAN_MEAN_LABEL, col_ar)

    for k: StringName in img_info.keys():
        if k.ends_with("_color"):
            continue

        var val: String = img_info[k]
        add_text_info(k, val)

    show()


func _on_file_dialog_file_selected(_path: String) -> void:
    hide()
