class_name ImageContainer
extends PanelContainer

const KEY_WIDTH                 : StringName = "width"
const KEY_HEIGHT                : StringName = "height"
const KEY_FORMAT                : StringName = "format"
const KEY_TOTAL_COLOR_QUANTITY  : StringName = "total_color_quantity"
const KEY_UNIQUE_COLOR_QUANTITY : StringName = "unique_color_quantity"
const KEY_UNIQUE_TO_TOTAL_PCT   : StringName = "unique_color_percentage"
const KEY_TOP_1_COLOR           : StringName = "top_1_color"
const KEY_TOP_2_COLOR           : StringName = "top_2_color"
const KEY_TOP_3_COLOR           : StringName = "top_3_color"
const KEY_BOTTOM_1_COLOR        : StringName = "bottom_1_color"
const KEY_BOTTOM_2_COLOR        : StringName = "bottom_2_color"
const KEY_BOTTOM_3_COLOR        : StringName = "bottom_3_color"
const KEY_MEDIAN_COLOR          : StringName = "median_color"
const KEY_MEAN_COLOR            : StringName = "mean_color"
const KEY_UNIQUE_MEAN_COLOR     : StringName = "unique_mean_color"


signal image_process_finished(img_info: Dictionary[StringName, String])

@onready var input_texture = $HBoxContainer/InputImage
@onready var output_texture = $HBoxContainer/SpectrumImage
var start_processing_button: Button
var img_select_button: Button
var file_dialog: FileDialog

var input_image: Image = null
var colors_vector: Array[Color]
var output_image: Image = null
var image_info: Dictionary[StringName, String]

var settings: ConfigFile


func _ready() -> void:
    var root = get_tree().root
    img_select_button = root.get_node("Main/ScrollContainer/VBoxContainer/HBoxContainer/ImgSelectionButton")
    start_processing_button = root.get_node("Main/ScrollContainer/VBoxContainer/HBoxContainer/StartProcessing")
    file_dialog = img_select_button.get_node("FileDialog")


func process_image():
    colors_vector.clear()

    var wid = input_image.get_width()
    var hei = input_image.get_height()

    image_info[KEY_WIDTH]  = str(wid)
    image_info[KEY_HEIGHT] = str(hei)
    image_info[KEY_FORMAT] = str(input_image.get_format())

    prints("Getting colors")
    if settings.get_value("Config", SettingsWindow.KEY_ROUND_VALUES):
        prints("Also rounding values")

    for y in hei:
        for x in wid:
            var c: Color = input_image.get_pixel(x, y)
            if settings.get_value("Config", SettingsWindow.KEY_ROUND_VALUES):
                c.r8 = snappedi(c.r8, 5)
                c.g8 = snappedi(c.g8, 5)
                c.b8 = snappedi(c.b8, 5)
            colors_vector.append(c)

    prints("Sorting colors", Time.get_time_string_from_system())
    colors_vector.sort_custom(sort_desc)
    display_output_image()

    var color_count = colors_vector.size()
    image_info[KEY_TOTAL_COLOR_QUANTITY] = str(color_count)

    var color_dict: Dictionary[Color, int]
    var t_r: int = 0
    var t_g: int = 0
    var t_b: int = 0

    for c in colors_vector:
        t_r += c.r8
        t_g += c.g8
        t_b += c.b8

        if c in color_dict:
            color_dict[c] += 1
            continue
        color_dict[c] = 1

    var unique_count = color_dict.keys().size()
    var ratio = (unique_count*100) / color_count
    image_info[KEY_UNIQUE_COLOR_QUANTITY] = str(unique_count)
    image_info[KEY_UNIQUE_TO_TOTAL_PCT] = str(ratio, "%")

    var quantities = color_dict.values()
    quantities.sort()
    image_info[KEY_TOP_1_COLOR] = str(color_dict.find_key(quantities[-1]).to_html())
    image_info[KEY_TOP_2_COLOR] = str(color_dict.find_key(quantities[-2]).to_html())
    image_info[KEY_TOP_3_COLOR] = str(color_dict.find_key(quantities[-3]).to_html())

    image_info[KEY_BOTTOM_1_COLOR] = str(color_dict.find_key(quantities[0]).to_html())
    image_info[KEY_BOTTOM_2_COLOR] = str(color_dict.find_key(quantities[1]).to_html())
    image_info[KEY_BOTTOM_3_COLOR] = str(color_dict.find_key(quantities[2]).to_html())

    var median_color: Color
    if color_count % 2 == 0:
        var c1 = colors_vector[(color_count / 2) - 2]
        var c2 = colors_vector[(color_count / 2) - 1]
        median_color = Color((c1+c2)/2)
    else:
        median_color = colors_vector[(color_count - 1) / 2]

    image_info[KEY_MEDIAN_COLOR] = str(median_color.to_html())
    image_info[KEY_MEAN_COLOR] = str(Color8(t_r/color_count, t_g/color_count, t_b/color_count).to_html())

    var t_c: Color = Color.BLACK
    for c in color_dict:
        t_c += c

    image_info[KEY_UNIQUE_MEAN_COLOR] = str(Color(t_c/color_dict.keys().size()).to_html())
    image_process_finished.emit(image_info)


func display_output_image():
    prints("Placing sorted colors", Time.get_time_string_from_system())
    var wid = input_image.get_width()
    var hei = input_image.get_height()
    output_image = Image.create_empty(wid, hei, false, input_image.get_format())

    for y in hei as int:
        for x in wid as int:
            output_image.set_pixel(x, y, colors_vector.get((wid * y) + x))

    var txtr = ImageTexture.create_from_image(output_image)
    output_texture.texture = txtr

    var order = settings.get_value("Config", SettingsWindow.KEY_SORT_ORDER)
    output_texture.flip_v = bool(order)



func _on_img_selection_button_pressed() -> void:
    img_select_button.disabled = true
    file_dialog.popup_file_dialog()


func _on_file_dialog_file_selected(path: String) -> void:
    image_info["type"] = path.get_extension()
    input_image = Image.load_from_file(path)

    var texture = ImageTexture.create_from_image(input_image)
    output_texture.texture = null
    input_texture.texture = texture
    img_select_button.disabled = false
    start_processing_button.disabled = false


func _on_file_dialog_canceled() -> void:
    img_select_button.disabled = false


func _on_start_processing_pressed() -> void:
    start_processing_button.disabled = true
    start_processing_button.text = "PROCESS"
    process_image()


func sort_desc(a: Color, b: Color):
    return a.get_luminance() > b.get_luminance()


func _on_settings_window_settings_changed(setting: StringName, new_value: Variant) -> void:
    if output_image == null:
        return

    match setting:
        SettingsWindow.KEY_ROUND_VALUES:
            start_processing_button.disabled = false
            start_processing_button.text = "REPROCESS"

        SettingsWindow.KEY_SORT_ORDER:
            output_texture.flip_v = bool(new_value)
