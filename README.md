# Build Your Tray

A parametric storage tray designed in OpenSCAD. Customize size, partitions, and textures to build the perfect organizer for small parts, tools, or hardware.

![Tray variants](demo/large_display_BUILD_TRAY_1.jpg)

## Features

- Configurable width × length (includes Gridfinity standard sizes: 1×1=42mm up to 6×6=252mm)
- Outer wall height and thickness with rounded corners (uniform wall thickness)
- Internal partitions: N vertical columns, each with M horizontal row subdivisions
- Golden ratio column width support via `col_widths` array
- Per-column sinusoidal corrugated surface (`col_fins`) — wave sits at the floor by default, use `fin_z_offset` to lift it
- Vertical ribbed texture on external walls, continuous around all corners
  - `rib_angle`: lean from vertical (degrees)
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
| `col_fins` | `[false, false, true]` | Per-column sine wave surface toggle |
| `fin_orient` | `"width"` | Wave direction: `"width"` or `"length"` |
| `fin_wave_amp` | 3.0 | Wave amplitude in mm (3–7) |
| `fin_period` | 14 | Wave period in mm |
| `fin_z_offset` | 0 | mm above floor where wave trough starts; 0 = touches floor |
| `fin_steps` | 32 | Wave resolution (reduce for faster preview) |
| `rib_width` | 3.0 | External rib width in mm |
| `rib_depth` | 1.5 | External rib protrusion in mm |
| `rib_gap` | 1.5 | Gap between ribs in mm |
| `rib_angle` | 0 | Rib lean from vertical in degrees |
| `rib_taper` | 1.0 | Rib top/bottom width ratio |
| `hatch_enable` | true | Enable bottom hatch texture |
| `hatch_width` | 0.8 | Hatch groove width in mm |
| `hatch_depth` | 0.5 | Hatch groove depth in mm |
| `hatch_gap` | 3.5 | Spacing between hatch grooves in mm |

## Usage

Open `tray.scad` in OpenSCAD and edit the parameters at the top of the file. No sliders — all values are set directly in the code.

To render all 10 example variants:

```bash
bash render.sh
```

Output STL and PNG files are written to `output/`.

## Requirements

- [OpenSCAD](https://openscad.org/) 2021.01 or later

## Versioning

Follows [Semantic Versioning 2.0.0](https://semver.org/). Current version is tracked in the header comment of `tray.scad`.

## License

MIT — see [LICENSE](LICENSE)
