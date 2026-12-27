class_name ImageContainer
extends PanelContainer

const KEY_WIDTH                 : StringName = "width"
const KEY_HEIGHT                : StringName = "height"
# const KEY_FORMAT                : StringName = "format"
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
var re_sort_button: Button
var start_processing_button: Button
var img_select_button: Button
var file_dialog: FileDialog

var color_dict: Dictionary[Color, int]
var colors_vector: Array[Color]
var key_colors: Array[Color]

var input_image: Image = null
var output_image: Image = null
var image_info: Dictionary[StringName, String]

var settings: ConfigFile


func _ready() -> void:
    var root = get_tree().root
    img_select_button = root.get_node("Main/ScrollContainer/VBoxContainer/HBoxContainer/ImgSelectionButton")
    start_processing_button = root.get_node("Main/ScrollContainer/VBoxContainer/HBoxContainer/StartProcessing")
    re_sort_button = root.get_node("Main/ScrollContainer/VBoxContainer/HBoxContainer/ReSort")
    file_dialog = img_select_button.get_node("FileDialog")


func process_image():
    colors_vector.clear()
    color_dict.clear()
    key_colors.clear()
    var wid = input_image.get_width()
    var hei = input_image.get_height()

    #
    # GET COLORS
    for y in hei:
        for x in wid:
            var c: Color = input_image.get_pixel(x, y)
            if settings.get_value(SettingsWindow.KEY_SECTION, SettingsWindow.KEY_ROUND_VALUES):
                c.r8 = snappedi(c.r8, 5)
                c.g8 = snappedi(c.g8, 5)
                c.b8 = snappedi(c.b8, 5)
            colors_vector.append(c)

    #
    # GET DATA
    var color_count = colors_vector.size()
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

    key_colors = color_dict.keys()
    sort_colors()
    display_output_image()

    var unique_count = key_colors.size()
    var ratio = (unique_count as float * 100.0) / color_count as float

    var quantities = color_dict.values()
    quantities.sort()

    var median_color: Color
    if color_count % 2 == 0:
        var c1 = colors_vector[(color_count / 2) - 2]
        var c2 = colors_vector[(color_count / 2) - 1]
        median_color = Color((c1+c2)/2)
    else:
        median_color = colors_vector[(color_count - 1) / 2]

    var t_c: Color = Color.BLACK
    for c in color_dict:
        t_c += c

    var unique_mean_color: Color = Color(t_c/unique_count)
    var mean_color: Color = Color8(t_r/color_count, t_g/color_count, t_b/color_count)

    #
    # SET DATA
    image_info[KEY_WIDTH]  = str(wid)
    image_info[KEY_HEIGHT] = str(hei)

    image_info[KEY_TOTAL_COLOR_QUANTITY] = str(color_count)
    image_info[KEY_UNIQUE_COLOR_QUANTITY] = str(unique_count)
    image_info[KEY_UNIQUE_TO_TOTAL_PCT] = "%.2f%%" % ratio

    image_info[KEY_TOP_1_COLOR] = str(color_dict.find_key(quantities[-1]).to_html())
    image_info[KEY_TOP_2_COLOR] = str(color_dict.find_key(quantities[-2]).to_html())
    image_info[KEY_TOP_3_COLOR] = str(color_dict.find_key(quantities[-3]).to_html())

    image_info[KEY_BOTTOM_1_COLOR] = str(color_dict.find_key(quantities[0]).to_html())
    image_info[KEY_BOTTOM_2_COLOR] = str(color_dict.find_key(quantities[1]).to_html())
    image_info[KEY_BOTTOM_3_COLOR] = str(color_dict.find_key(quantities[2]).to_html())

    image_info[KEY_UNIQUE_MEAN_COLOR] = str(unique_mean_color.to_html())
    image_info[KEY_MEDIAN_COLOR] = str(median_color.to_html())
    image_info[KEY_MEAN_COLOR] = str(mean_color.to_html())

    image_process_finished.emit(image_info)
    if settings.get_value(SettingsWindow.KEY_SECTION, SettingsWindow.KEY_SORT_OPTION) == SettingsWindow.SortOption.RANDOM:
        re_sort_button.show()


func sort_colors():
    var sort_method: Callable
    match settings.get_value(SettingsWindow.KEY_SECTION, SettingsWindow.KEY_SORT_OPTION):
        SettingsWindow.SortOption.ALPHA             : sort_method = sort_alpha
        SettingsWindow.SortOption.RED               : sort_method = sort_red
        SettingsWindow.SortOption.GREEN             : sort_method = sort_green
        SettingsWindow.SortOption.RGB               : sort_method = sort_rgb
        SettingsWindow.SortOption.BLUE              : sort_method = sort_blue
        SettingsWindow.SortOption.HSV_HUE           : sort_method = sort_hsv_hue
        SettingsWindow.SortOption.HSV_SATURATION    : sort_method = sort_hsv_saturation
        SettingsWindow.SortOption.HSV_VALUE         : sort_method = sort_hsv_value
        SettingsWindow.SortOption.HSV               : sort_method = sort_hsv
        SettingsWindow.SortOption.HSL_HUE           : sort_method = sort_hsl_hue
        SettingsWindow.SortOption.HSL_SATURATION    : sort_method = sort_hsl_saturation
        SettingsWindow.SortOption.HSL_LIGHTNESS     : sort_method = sort_hsl_lightness
        SettingsWindow.SortOption.HSL               : sort_method = sort_hsl
        SettingsWindow.SortOption.LUMINANCE         : sort_method = sort_luminance
        SettingsWindow.SortOption.HEX               : sort_method = sort_hex
        SettingsWindow.SortOption.HEX64             : sort_method = sort_hex64
        SettingsWindow.SortOption.RANDOM            : sort_method = sort_random

    assert(sort_method != null)
    if settings.get_value(SettingsWindow.KEY_SECTION, SettingsWindow.KEY_SORT_OPTION) == SettingsWindow.SortOption.RANDOM:
        colors_vector.sort_custom(sort_random)
    else:
        key_colors.sort_custom(sort_method)


func display_output_image():
    # prints("Placing sorted colors", Time.get_time_string_from_system())
    var wid = input_image.get_width()
    var hei = input_image.get_height()
    output_image = Image.create_empty(wid, hei, false, input_image.get_format())

    # If it's random then the colors won't be orderly.
    if settings.get_value(SettingsWindow.KEY_SECTION, SettingsWindow.KEY_SORT_OPTION) == SettingsWindow.SortOption.RANDOM:
        _set_pixels_using_colors_vector(wid, hei)
    else:
        _set_pixels_using_color_dict(wid, hei)

    var txtr = ImageTexture.create_from_image(output_image)
    output_texture.texture = txtr

    var order = settings.get_value(SettingsWindow.KEY_SECTION, SettingsWindow.KEY_SORT_ORDER)
    output_texture.flip_v = bool(order)



func _set_pixels_using_colors_vector(wid: int, hei: int):
    for y in hei as int:
        for x in wid as int:
            output_image.set_pixel(x, y, colors_vector.get((wid * y) + x))

func _set_pixels_using_color_dict(wid: int, hei: int):
    var color_id := 0
    var counter := 0
    var quantity: int = color_dict.get(key_colors[color_id])

    for y in hei as int:
        for x in wid as int:
            if counter == quantity:
                color_id += 1
                counter = 0
                quantity = color_dict.get(key_colors[color_id])

            output_image.set_pixel(x, y, key_colors[color_id])
            counter += 1


func _on_settings_window_settings_changed(setting: StringName, new_value: Variant) -> void:
    if output_image == null:
        return

    match setting:
        SettingsWindow.KEY_ROUND_VALUES:
            start_processing_button.disabled = false
            start_processing_button.text = "REPROCESS"

        SettingsWindow.KEY_SORT_ORDER:
            output_texture.flip_v = bool(new_value)

        SettingsWindow.KEY_SORT_OPTION:
            sort_colors()
            display_output_image()
            if new_value == SettingsWindow.SortOption.RANDOM:
                re_sort_button.show()
            else:
                re_sort_button.hide()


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
    re_sort_button.hide()


func _on_file_dialog_canceled() -> void:
    img_select_button.disabled = false


func _on_start_processing_pressed() -> void:
    start_processing_button.disabled = true
    start_processing_button.text = "PROCESS"
    process_image()


func _on_re_sort_pressed() -> void:
    sort_colors()
    display_output_image()


func sort_luminance(a: Color, b: Color):
    return a.get_luminance() > b.get_luminance()

func sort_alpha(a: Color, b: Color):
    return a.a > b.a

func sort_red(a: Color, b: Color):
    return a.r > b.r

func sort_green(a: Color, b: Color):
    return a.g > b.g

func sort_rgb(a: Color, b: Color):
    return a.r > b.r && a.g > b.g && a.b > b.b

func sort_blue(a: Color, b: Color):
    return a.b > b.b

func sort_hsv_hue(a: Color, b: Color):
    return a.h > b.h

func sort_hsv_saturation(a: Color, b: Color):
    return a.s > b.s

func sort_hsv(a: Color, b: Color):
    return a.h > b.h && a.s > b.s && a.v > b.v

func sort_hsv_value(a: Color, b: Color):
    return a.v > b.v

func sort_hsl_hue(a: Color, b: Color):
    return a.ok_hsl_h > b.ok_hsl_h

func sort_hsl_saturation(a: Color, b: Color):
    return a.ok_hsl_s > b.ok_hsl_s

func sort_hsl_lightness(a: Color, b: Color):
    return a.ok_hsl_l > b.ok_hsl_l

func sort_hsl(a: Color, b: Color):
    return a.ok_hsl_h > b.ok_hsl_h && a.ok_hsl_s > b.ok_hsl_s && a.ok_hsl_l > b.ok_hsl_l

func sort_hex(a: Color, b: Color):
    return a.to_rgba32() > b.to_rgba32()

func sort_hex64(a: Color, b: Color):
    return a.to_rgba64() > b.to_rgba64()

func sort_random(_a: Color, _b: Color):
    return randi() % 2 > 0
