class_name Main
extends PanelContainer


@onready var image_container = $ScrollContainer/VBoxContainer/ImgContainer
@onready var settings_window = $SettingsWindow


func _ready():
    image_container.settings = settings_window.settings


func _on_img_container_image_process_finished(img_info: Dictionary[StringName, String]) -> void:
    for k in img_info.keys():
        prints("%s: %s" % [k, img_info.get(k)])
