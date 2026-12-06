extends Panel

@onready var file_dialog = $ImgSelectionButton/FileDialog
@onready var img_selction = $ImgSelectionButton
@onready var selected_img = $HBoxContainer/TextureRect
@onready var color_spectrum = $HBoxContainer/TextureRect2


func _on_img_selection_button_pressed() -> void:
    file_dialog.popup_file_dialog()
