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

    output_image = Image.create_empty(wid, hei, false, input_image.get_format())
    prints("Getting colors")
    for y in hei as int:
        for x in wid as int:
            colors_vector.append(input_image.get_pixel(x, y))

    prints("Sorting colors", Time.get_time_string_from_system())
    colors_vector.sort_custom(sort_desc)

    prints("Placing sorted colors", Time.get_time_string_from_system())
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
