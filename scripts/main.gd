class_name Main
extends PanelContainer


@onready var image_container = $ScrollContainer/VBoxContainer/ImgContainer
@onready var settings_window = $SettingsWindow

func _ready():
    image_container.settings = settings_window.settings
