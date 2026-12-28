# Getting started

## Requirements

You need [OpenSCAD](https://openscad.org/) 2021.01 or later. The scripts use no other libraries.

## Download

Download the [repository as a ZIP file](https://github.com/ToledoEM/Build_your_tray/archive/refs/heads/main.zip) and extract it, or clone it:

```bash
git clone https://github.com/ToledoEM/Build_your_tray.git
```

If you only want one tray script, download `tray_common.scad` as well and put both files in the same folder. The tray scripts load their shared geometry from it.

## Make a tray

1. Open `tray.scad`, `tray_gridfinity.scad` or `tray_stack.scad` in OpenSCAD.
2. Change the values at the top of the file. All dimensions are in mm.
3. Press ++f5++ for a preview.
4. Press ++f6++ to render the final geometry.
5. Export the STL with **File > Export > Export as STL**.

If the tray does not appear, read the console. Impossible dimensions stop the render with a message that names the parameter. [Troubleshooting](troubleshooting.md) lists them all.

For a faster preview, set `resolution` to 16. Use 64 for the final render.

## Use the Customizer

The OpenSCAD Customizer panel shows the same parameters, grouped by section. If you do not see it, untick **Window > Hide Customizer**.

`col_fins` is missing from the panel because OpenSCAD does not offer lists of true/false values there. Edit it in the file.

## Load a preset

Presets are stored in a `.json` file with the same name as the script. Keep it next to the script, and the presets appear in the drop-down list of the Customizer. `tray_stack.scad` has [six presets](trays/stackable.md#presets). `tray_gridfinity.scad` has one, which matches the defaults.

## Use the command line

Set any parameter with `-D`:

```bash
openscad -D tray_width=120 -D tray_length=80 -o tray.stl tray.scad
```

Put lists and text in single quotes:

```bash
openscad -D 'col_widths=[1, 2, 1]' -D 'fin_orient="length"' -o tray.stl tray.scad
```

To export a preset:

```bash
openscad -p tray_stack.json -P "flat base 3 columns 3-3-3 rows" -o tray.stl tray_stack.scad
```

On macOS, `openscad` may not be on your path. The full path is `/Applications/OpenSCAD.app/Contents/MacOS/openscad`.

## Render the examples

`render.sh` makes ten variants of `tray.scad` and writes a PNG and an STL of each to `output/`:

```bash
bash render.sh
```
