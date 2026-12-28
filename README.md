# Build Your Tray

Parametric storage trays in OpenSCAD. Three scripts, each for a different use case. Edit values at the top of the file, no sliders.

All three load `tray_common.scad`, so keep that file in the same folder.

![Tray variants](output/example_tray.png)

## Scripts

### `tray.scad` — free-size tray

Set any width and length in mm. No Gridfinity dependency.

- Outer dimensions via `tray_width` / `tray_length`
- Gridfinity sizes as commented presets (42mm–252mm)
- Ribbed external wall texture (toggle with `rib_enable`)
- Diagonal hatch texture on the outside bottom face (toggle with `hatch_enable`)
- Internal columns and rows with golden-ratio width support
- Per-column sinusoidal fin surface

### `tray_gridfinity.scad` — Gridfinity base, always on

Stands on standard Gridfinity feet, one per cell, and seats in any standard baseplate. The feet cannot be disabled.

- Size from `gf_cells_x` × `gf_cells_y` (each cell = 42mm), no free width/length
- Outer size is cells × 42mm minus 0.5mm, so trays fit side by side when ribs are off
- Optional magnet pockets at every cell corner (6.5mm × 2.4mm)
- Optional center screw hole per cell
- Same partition, rib, and fin options as `tray.scad`
- No bottom hatch (the feet occupy that face)

### `tray_stack.scad` — stackable tray with optional Gridfinity base

Size in Gridfinity grid cells. Stack only trays with the same `gf_base` setting.

- `gf_base = true`: standard Gridfinity feet, plus a lip in the top rim that holds the tray above
- `gf_base = false`: one flat foot, `stack_depth` high, that drops inside the walls of the tray below
- `stack_tolerance` is the gap per side between foot and lower tray (0.20 tight, 0.50 loose)
- Internal walls must leave room for the tray above; the script reports the maximum height if they do not
- Ribbed external wall texture (toggle with `rib_enable`)
- Same partition, column, and fin layout as `tray.scad`
- No bottom hatch (foot occupies that face)

---

## Parameters

### Shared across all three scripts

| Parameter | Default | Description |
|-----------|---------|-------------|
| `wall_height` | 40 | Outer wall height in mm. Includes the feet in `tray_gridfinity.scad`, not in `tray_stack.scad` |
| `wall_thick` | 3 | Outer wall thickness |
| `corner_r` | 8 / 3.75 | Corner radius. 3.75 is the default and the maximum with a Gridfinity base |
| `floor_thick` | 2 | Floor slab thickness |
| `int_wall_height` | 30 | Internal wall height above floor |
| `int_wall_thick` | 2 / 1.75 | Internal wall thickness |
| `col_count` | 3 | Number of vertical columns |
| `col_widths` | `[1, 1.618, 1]` | Relative clear width of each column; 0 removes the column |
| `col_rows` | `[2, 3, 1]` | Horizontal subdivisions per column |
| `col_fins` | `[false, false, true]` | Per-column fin toggle |
| `fins_enable` | true | Master fin toggle |
| `fin_orient` | `"width"` | Wave direction: `"width"` or `"length"` |
| `fin_wave_amp` | 3.0 | Wave amplitude in mm (3–7 recommended); peak height is twice this |
| `fin_period` | 14 | Target wave period in mm, adjusted to fit whole waves |
| `fin_z_offset` | 0 | mm above floor where wave trough starts |
| `fin_steps` | 32 | Wave resolution (reduce for faster preview) |
| `rib_enable` | true / false | External ribs on/off; on by default only in `tray.scad` |
| `rib_width` | 1.5 | How far each rib sticks out from the wall in mm |
| `rib_spacing` | 3.0 | Footprint of each rib along the wall in mm |
| `rib_gap` | 1.5 | Gap between ribs |
| `rib_taper` | 1.0 | Rib top/bottom width ratio (1 = uniform) |

### `tray.scad` only

| Parameter | Default | Description |
|-----------|---------|-------------|
| `tray_width` / `tray_length` | 200 | Outer dimensions in mm |
| `hatch_enable` | true | Bottom hatch texture on/off |
| `hatch_width` | 0.8 | Hatch groove width |
| `hatch_depth` | 0.5 | Hatch groove depth |
| `hatch_gap` | 3.5 | Spacing between grooves |

### `tray_gridfinity.scad` and `tray_stack.scad`

| Parameter | Default | Description |
|-----------|---------|-------------|
| `gf_cells_x` | 3–4 | Grid cells in X — width = cells × 42mm − 0.5mm |
| `gf_cells_y` | 3–4 | Grid cells in Y — length = cells × 42mm − 0.5mm |
| `gf_magnets` | false | Magnet pockets per cell corner |
| `gf_magnet_od` | 6.5 | Magnet hole diameter |
| `gf_magnet_depth` | 2.4 | Magnet hole depth |
| `gf_center_screw` | false | Center screw hole per cell |
| `gf_center_screw_od` | 3.0 | Screw hole diameter |
| `gf_center_screw_depth` | 6.0 | Screw hole depth |

### `tray_stack.scad` only

| Parameter | Default | Description |
|-----------|---------|-------------|
| `gf_base` | true | Gridfinity feet and stacking lip |
| `stack_depth` | 4 | Foot height when `gf_base = false` |
| `stack_tolerance` | 0.30 | Gap per side between foot and lower tray |

---

## Usage

Open the script in OpenSCAD and edit parameters at the top. To render all example variants:

```bash
bash render.sh
```

Output STL and PNG files go to `output/`.

## Requirements

[OpenSCAD](https://openscad.org/) 2021.01 or later.

## Published models

- [MakerWorld](https://makerworld.com/en/models/2513598-parametric-girfinity-tray-openscad#profileId-2764757)
- [Printables](https://www.printables.com/model/1635246-parametric-girfinity-tray-openscad)
- [Thingiverse](https://www.thingiverse.com/thing:7312710)

## License

[CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/) — see [LICENSE](LICENSE)
