class_name TextInfo
extends HBoxContainer

var label_name: String = ""
var content: String = ""


func _ready():
    $InfoName.text = label_name.to_upper()
    $InfoContent.text = content
