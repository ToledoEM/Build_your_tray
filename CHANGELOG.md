# Changelog

## 20261228

### Breaking

- `tray_gridfinity.scad` and `tray_stack.scad` now stand on standard Gridfinity feet and seat in standard baseplates. The previous base did not. New Gridfinity trays do not stack with ones printed from earlier versions.
- All three scripts need `tray_common.scad` in the same folder.
- Gridfinity trays measure cells × 42mm minus 0.5mm, and `corner_r` is limited to 3.75 (new default).
- Rib parameters in `tray_stack.scad` now match the other scripts: `rib_width` is now `rib_spacing`, and `rib_depth` is now `rib_width`.
- Removed `fin_count` and `fin_height`, which had no effect, and `foot_thick`.

### Added

- `tray_common.scad`, with the geometry shared by the three scripts.
- Stacking lip in the top rim of `tray_stack.scad` when `gf_base = true`.
- `rib_enable` in `tray.scad`, and `fins_enable` in `tray.scad` and `tray_gridfinity.scad`.
- A column width of 0 removes the column and its divider.
- Error messages for impossible dimensions, and warnings when the column lists do not match `col_count`.
- Customizer sections. Internal values are hidden.

### Changed

- Column widths and rows are shared out after subtracting the dividers, so equal values give equal clear space.
- Fins fit a whole number of waves, use `fin_wave_amp` as entered instead of limiting it to 3–7, and are solid down to the floor.
- Magnet pockets sit 13mm from the cell centre, inside the feet.

### Fixed

- Outer walls keep their full thickness at the corners for any `corner_r`.
- Ribs in `tray_stack.scad` stick out evenly on all sides.
- Corner ribs no longer detach from the wall.
- The flat foot in `tray_stack.scad` has its full `stack_depth` and a chamfered edge.
- `render.sh` uses the current parameter names, so its 10 variants are different again.
- Presets and README match the current parameters and defaults.

## 20260401

### Changed

- The foot in `tray_stack.scad` is solid when `gf_base = false`. It was a hollow ring.
- Updated the stacking presets and example STL files.

## 20260331

### Added

- `tray_stack.scad`, a stackable tray with an optional Gridfinity base (first numbered v0.5.0).
- Stacking presets in `tray_stack.json`, and example files in `output/`.

### Changed

- Rib parameters in `tray.scad` and `tray_gridfinity.scad`: `rib_width` is now how far a rib sticks out, and `rib_spacing` is its footprint along the wall. `rib_depth` is gone.
- Removed the rendered variants from `output/`.

### Fixed

- Rib placement and rotation in `tray.scad` and `tray_gridfinity.scad`, so ribs no longer float off the wall.

## 20260314

### Changed

- License changed from MIT to CC BY-NC-SA 4.0.

## 20260313

### Added

- README links to the models on MakerWorld, Printables and Thingiverse.

## 20260312

### Added

- `tray_gridfinity.scad`, a tray sized in 42mm cells with a Gridfinity base, and its presets (first numbered v0.3.3-gf).

## 20260310

First release, covering v0.3.0 to v0.3.4.

### Added

- `tray.scad`, a parametric tray with columns, rows, wavy fin columns, external ribs and a bottom hatch.
- `render.sh`, which renders 10 example variants.
- `hatch_enable`, to turn the bottom hatch off.

### Changed

- `fin_z_offset` is measured from the wave trough, so 0 touches the floor. The default changed from 5 to 0.

### Fixed

- Fin surfaces are built as clean, closed geometry.

### Removed

- `rib_angle`, which produced spikes at the rounded corners.
