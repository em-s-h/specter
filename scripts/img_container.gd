extends PanelContainer

signal image_process_finished(img_info: Dictionary[StringName, String])

@onready var input_texture = $HBoxContainer/InputImage
@onready var output_texture = $HBoxContainer/SpectrumImage
@onready var start_processing_button = $HBoxContainer/StartProcessing
var img_select_button: Button
var file_dialog: FileDialog

var input_image: Image
var colors_vector: Array[Color]
var output_image: Image
var image_info: Dictionary[StringName, String]


func _ready() -> void:
    var root = get_tree().root
    img_select_button = root.get_node("Main/VBoxContainer/ImgSelectionButton")
    file_dialog = root.get_node("Main/VBoxContainer/ImgSelectionButton/FileDialog")


func process_image():
    var wid = input_image.get_width()
    var hei = input_image.get_height()

    image_info["width"]  = str(wid)
    image_info["height"] = str(hei)
    image_info["format"] = str(input_image.get_format())

    # Could use roundi()
    prints("Getting colors")
    for y in hei:
        for x in wid:
            colors_vector.append(input_image.get_pixel(x, y))

    prints("Sorting colors", Time.get_time_string_from_system())
    colors_vector.sort_custom(sort_desc)
    display_output_image()

    var color_count = colors_vector.size()
    image_info["total_color_quantity"] = str(color_count)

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

    image_info["unique_color_quantity"] = str(color_dict.keys().size())

    var quantities = color_dict.values()
    quantities.sort()
    image_info["top_color_1"] = str(color_dict.find_key(quantities[-1]).to_html())
    image_info["top_color_2"] = str(color_dict.find_key(quantities[-2]).to_html())
    image_info["top_color_3"] = str(color_dict.find_key(quantities[-3]).to_html())

    image_info["bottom_color_1"] = str(color_dict.find_key(quantities[0]).to_html())
    image_info["bottom_color_2"] = str(color_dict.find_key(quantities[1]).to_html())
    image_info["bottom_color_3"] = str(color_dict.find_key(quantities[2]).to_html())

    var median_color: Color
    if color_count % 2 == 0:
        var c1 = colors_vector[(color_count / 2) - 2]
        var c2 = colors_vector[(color_count / 2) - 1]
        median_color = Color((c1+c2)/2)
    else:
        median_color = colors_vector[(color_count - 1) / 2]

    image_info["median_color"] = str(median_color.to_html())
    image_info["mean_color"] = str(Color8(t_r/color_count, t_g/color_count, t_b/color_count).to_html())

    var t_c: Color
    for c in color_dict:
        t_c += c

    image_info["unique_mean_color"] = str(Color(t_c/color_dict.keys().size()).to_html())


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



func _on_img_selection_button_pressed() -> void:
    img_select_button.disabled = true
    file_dialog.popup_file_dialog()


func _on_file_dialog_file_selected(path: String) -> void:
    image_info["type"] = path.get_extension()
    input_image = Image.load_from_file(path)

    var texture = ImageTexture.create_from_image(input_image)
    input_texture.texture = texture
    img_select_button.disabled = false
    start_processing_button.disabled = false
    start_processing_button.show()


func _on_start_processing_pressed() -> void:
    start_processing_button.disabled = true
    start_processing_button.hide()
    process_image()


func sort_desc(a: Color, b: Color):
    return a.get_luminance() > b.get_luminance()
