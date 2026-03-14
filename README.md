# Build Your Tray

A parametric storage tray designed in OpenSCAD. Customize size, partitions, and textures to build the perfect organizer for small parts, tools, or hardware.

![Tray variants](output/example_tray.png)

## Features

- Configurable width × length (includes Gridfinity standard sizes: 1×1=42mm up to 6×6=252mm)
- Outer wall height and thickness with rounded corners (uniform wall thickness)
- Internal partitions: N vertical columns, each with M horizontal row subdivisions
- Golden ratio column width support via `col_widths` array
- Per-column sinusoidal corrugated surface — set `col_wave_col` to the 0-indexed column number, or `-1` for none
- Vertical ribbed texture on external walls, continuous around all corners
  - `rib_taper`: top-to-bottom width ratio (0.05–0.95)
- Diagonal hatch texture on the outside bottom face (disable with `hatch_enable = false`)
- All parameters accept 2 decimal places; no sliders required

## Parameters

| Parameter | Default | Description |
|-----------|---------|-------------|
| `tray_width` / `tray_length` | 200 | Outer dimensions in mm |
| `wall_height` | 40 | Total outer wall height |
| `wall_thick` | 3 | Outer wall thickness |
| `corner_r` | 8 | Corner radius |
| `floor_thick` | 2 | Floor slab thickness |
| `int_wall_height` | 30 | Internal wall height above floor |
| `int_wall_thick` | 2 | Internal wall thickness |
| `col_count` | 3 | Number of vertical columns |
| `col_widths` | `[1, 1.618, 1]` | Relative column widths (golden ratio) |
| `col_rows` | `[2, 3, 1]` | Horizontal subdivisions per column |
| `col_wave_col` | `2` | Column index (0-based) that gets the sine wave surface. `-1` = none. Example: `0` = first column, `1` = second. |
| `wave_orient` | `"width"` | Wave direction: `"width"` = across column width, `"length"` = along column depth |
| `wave_amp` | 3.0 | Wave amplitude in mm (3–7) |
| `wave_period` | 14 | Wave period in mm |
| `wave_z_offset` | 0 | mm above floor where wave trough starts; 0 = trough touches floor |
| `wave_steps` | 32 | Wave resolution — reduce for faster preview |
| `rib_width` | 3.0 | External rib width in mm |
| `rib_depth` | 1.5 | External rib protrusion in mm |
| `rib_gap` | 1.5 | Gap between ribs in mm |
| `rib_taper` | 1.0 | Rib top/bottom width ratio |
| `hatch_enable` | true | Enable bottom hatch texture |
| `hatch_width` | 0.8 | Hatch groove width in mm |
| `hatch_depth` | 0.5 | Hatch groove depth in mm |
| `hatch_gap` | 3.5 | Spacing between hatch grooves in mm |

## Gridfinity variant — `tray_gridfinity.scad`

`tray_gridfinity.scad` is the same tray with a built-in Gridfinity-compatible base that snaps onto any standard Gridfinity baseplate.

**How it differs from `tray.scad`:**
- Tray size is set by `gf_cells_x` × `gf_cells_y` (number of 42mm grid cells) — there are no free `tray_width`/`tray_length` parameters
- The Gridfinity socket base is always present — not optional
- Magnet pockets (6.5mm × 2.4mm) are included at every cell corner by default
- The tray body is raised by ~5.45mm to fit the GF socket profile
- The hatch texture (when enabled) is on the inside floor face — the bottom is the GF profile

| Parameter | Default | Description |
|-----------|---------|-------------|
| `gf_cells_x` | 4 | Grid cells in X — tray width = `gf_cells_x × 42mm` |
| `gf_cells_y` | 4 | Grid cells in Y — tray length = `gf_cells_y × 42mm` |
| `gf_magnet_od` | 6.5 | Magnet hole diameter (mm) |
| `gf_magnet_depth` | 2.4 | Magnet hole depth (mm) |
| `gf_center_screw` | false | Add center screw hole per cell |

All other parameters (`wall_height`, `col_count`, `col_widths`, `rib_*`, `hatch_*`, etc.) work identically to `tray.scad`.

## Usage

Open `tray.scad` (or `tray_gridfinity.scad` for the Gridfinity variant) in OpenSCAD and edit the parameters at the top of the file. No sliders — all values are set directly in the code.

To render all 10 example variants:

```bash
bash render.sh
```

Output STL and PNG files are written to `output/`.

## Requirements

- [OpenSCAD](https://openscad.org/) 2021.01 or later

## Versioning

Follows [Semantic Versioning 2.0.0](https://semver.org/). Current version is tracked in the header comment of `tray.scad`.

## Published Models

- [MakerWorld](https://makerworld.com/en/models/2513598-parametric-girfinity-tray-openscad#profileId-2764757) — customize parameters directly on the website without OpenSCAD
- [Printables](https://www.printables.com/model/1635246-parametric-girfinity-tray-openscad)
- [Thingiverse](https://www.thingiverse.com/thing:7312710)

## License

[CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/) — see [LICENSE](LICENSE)
