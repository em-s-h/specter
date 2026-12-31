class_name SettingsWindow
extends Window

const PATH_TO_CONF: String = "user://conf.cfg"

const KEY_ROUND_VALUES: StringName  = "round_values"
const KEY_SORT_OPTION: StringName   = "sort_option"
const KEY_SORT_ORDER: StringName    = "sort_order"
const KEY_LANGUAGE: StringName      = "language"
const KEY_THEME: StringName         = "theme"
const KEY_SECTION: StringName       = "Config"

const DEF_ROUND_VALUES: bool        = true
const DEF_SORT_OPTION: SortOption   = SortOption.LUMINANCE
const DEF_SORT_ORDER: SortOrder     = SortOrder.DESCENDING
const DEF_LANGUAGE: Language        = Language.EN_US
const DEF_THEME: AppTheme           = AppTheme.LIGHT


enum AppTheme {
    LIGHT,
    DARK,
}

enum Language {
    SYSTEM,
    PT_BR,
    EN_US,
}

enum SortOrder {
    DESCENDING,
    ASCENDING,
}

enum SortOption {
    ALPHA,
    RED,
    GREEN,
    BLUE,
    RGB,
    HSV_HUE,
    HSV_SATURATION,
    HSV_VALUE,
    HSV,
    HSL_HUE,
    HSL_SATURATION,
    HSL_LIGHTNESS,
    HSL,
    LUMINANCE,
    HEX,
    HEX64,
    RANDOM,
}


signal settings_changed(setting: StringName, new_value)


@onready var round_values_toggle    : CheckButton  = $PanelContainer/HBoxContainer/VBoxContainer2/RoundColorValues
@onready var sort_order_options     : OptionButton = $PanelContainer/HBoxContainer/VBoxContainer2/SortingOrderOptions
@onready var color_sorting_options  : OptionButton = $PanelContainer/HBoxContainer/VBoxContainer2/SortingOptions
@onready var language_options       : OptionButton = $PanelContainer/HBoxContainer/VBoxContainer2/LanguageOptions
@onready var theme_options          : OptionButton = $PanelContainer/HBoxContainer/VBoxContainer2/ThemeOptions

var settings: ConfigFile = ConfigFile.new()


func _ready():
    for k in SortOrder.keys():
        sort_order_options.add_item(str(k), SortOrder.get(k))

    var i := 0
    for k in SortOption.keys():
        color_sorting_options.add_item(str(k), SortOption.get(k))
        color_sorting_options.set_item_tooltip(i, "DESCRIPTION_" + str(k))
        i += 1

    for k in Language.keys():
        language_options.add_item(str(k), Language.get(k))

    for k in AppTheme.keys():
        theme_options.add_item(str(k), AppTheme.get(k))

    load_settings()
    apply_settings_to_ui()
    apply_lang_settings()


func save_settings():
    var result = settings.save(PATH_TO_CONF)
    if result != OK:
        printerr("Error: '", result, "'")


func load_settings():
    var result = settings.load(PATH_TO_CONF)
    if result != OK:
        printerr("Error: '", result, "'")
        printerr("Using default settings.")
        default_settings()


func default_settings():
    settings.set_value(KEY_SECTION, KEY_ROUND_VALUES, DEF_ROUND_VALUES)
    settings.set_value(KEY_SECTION, KEY_SORT_OPTION , DEF_SORT_OPTION)
    settings.set_value(KEY_SECTION, KEY_SORT_ORDER  , DEF_SORT_ORDER)
    settings.set_value(KEY_SECTION, KEY_LANGUAGE    , DEF_LANGUAGE)
    settings.set_value(KEY_SECTION, KEY_THEME       , DEF_THEME)


func apply_settings_to_ui():
    round_values_toggle.button_pressed  = settings.get_value(KEY_SECTION, KEY_ROUND_VALUES)
    sort_order_options.selected         = settings.get_value(KEY_SECTION, KEY_SORT_ORDER) as int
    color_sorting_options.selected      = settings.get_value(KEY_SECTION, KEY_SORT_OPTION) as int
    language_options.selected           = settings.get_value(KEY_SECTION, KEY_LANGUAGE) as int
    theme_options.selected              = settings.get_value(KEY_SECTION, KEY_THEME) as int


func apply_lang_settings():
    var language = settings.get_value(KEY_SECTION, KEY_LANGUAGE)
    var pref = OS.get_preferred_locales()[0]
    if language == Language.SYSTEM:
        for k in Language.keys():
            if pref in str(k).to_lower():
                language = k
                break

    if language == Language.SYSTEM:
        prints("Language '%s' not available, switching to default." % pref)
        language = Language.EN_US

    var lang = str(Language.find_key(language))
    TranslationServer.set_locale(lang)



func _on_settings_button_pressed() -> void:
    visible = !visible
    if not visible:
        save_settings()


func _on_round_color_values_toggled(toggled_on: bool) -> void:
    settings.set_value(KEY_SECTION, KEY_ROUND_VALUES  , toggled_on)
    settings_changed.emit(KEY_ROUND_VALUES, toggled_on)


func _on_sorting_order_options_item_selected(index: int) -> void:
    settings.set_value(KEY_SECTION, KEY_SORT_ORDER, index)
    settings_changed.emit(KEY_SORT_ORDER, index)


func _on_sorting_options_item_selected(index: int) -> void:
    settings.set_value(KEY_SECTION, KEY_SORT_OPTION, index)
    settings_changed.emit(KEY_SORT_OPTION, index)


func _on_language_options_item_selected(index: int) -> void:
    settings.set_value(KEY_SECTION, KEY_LANGUAGE, index)
    settings_changed.emit(KEY_LANGUAGE, index)
    apply_lang_settings()


func _on_theme_options_item_selected(index: int) -> void:
    settings.set_value(KEY_SECTION, KEY_THEME, index)
    settings_changed.emit(KEY_THEME, index)


func _on_window_input(ev: InputEvent) -> void:
    if not (ev is InputEventKey):
        return

    var event: InputEventKey = ev
    if not event.is_released() or not event.is_action("ui_close_dialog"):
        return

    hide()
