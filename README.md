## Specter

<img src="assets/specter_preview.png" alt="Specter preview" />

Specter allows you to view an image's color spectrum, that is all the colors of the image arranjed in a specific order, as well as some additional info regarding the image.


## Building specter

1. Clone the repo: `git clone https://github.com/em-s-h/specter.git`;
2. Open `project.godot` with Godot;
3. From here you can follow Godot's official [guide on exporting projects](https://docs.godotengine.org/en/stable/tutorials/export/exporting_projects.html).


## Contributing

### Needed

Currently specter has no desktop icon, if you are even remotely skilled in making icons your contribution would be appreciated!

### Translations

Adding a new translation is a very easy process!
1. Clone the repo: `git clone https://github.com/em-s-h/specter.git`;
2. Open `translations/specter.csv` in a spreadsheet app that supports exporting `.csv` in UTF-8 format;
3. Add your translation to the spreadsheet then export it as `.csv`;
4. Open `project.godot` with Godot, then go to `Project > Project Settings > Localization > Translations` and add your translation;
5. In `scripts/settings_window.gd` add the language's key to the `Language` enum;
6. Create a pull request for your translation.

If you notice an error in any of the translations feel free to open an issue or make a pull request.

### Features

For feature requests and suggestions first open a issue for discussion, then if I approve the proposal I or someone else will add it to the app.  

Making pull requests for features before discussing them is allowed, but it's not recommended since I'm not guaranteed to approve the proposal and may refuse all the work you put into making this feature.

## Credits

<a href="https://www.flaticon.com/free-icons/settings" title="settings icons">Settings icons created by Magnific - Flaticon</a>
