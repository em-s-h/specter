extends PanelContainer

@onready var selected_img = $HBoxContainer/InputImage
@onready var color_spectrum = $HBoxContainer/SpectrumImage
@onready var start_processing_button = $HBoxContainer/StartProcessing
var img_select_button: Button
var file_dialog: FileDialog


func _ready() -> void:
    var root = get_tree().root
    img_select_button = root.get_node("Main/VBoxContainer/ImgSelectionButton")
    file_dialog = root.get_node("Main/VBoxContainer/ImgSelectionButton/FileDialog")

func _on_img_selection_button_pressed() -> void:
    img_select_button.disabled = true
    file_dialog.popup_file_dialog()


func _on_file_dialog_file_selected(path: String) -> void:
    var img = Image.load_from_file(path)
    var texture = ImageTexture.create_from_image(img)
    selected_img.texture = texture
    img_select_button.disabled = false
    start_processing_button.disabled = false
    start_processing_button.show()


func _on_start_processing_pressed() -> void:
    start_processing_button.disabled = true
    start_processing_button.hide()
