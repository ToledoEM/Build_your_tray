# Troubleshooting

OpenSCAD prints messages in the console, below the preview. An error stops the render. A warning or note does not.

## The script does not load

`Can't open include file 'tray_common.scad'`
:   The shared file is missing. Put `tray_common.scad` in the same folder as the tray script.

`This file is not a model. Open tray.scad, tray_gridfinity.scad or tray_stack.scad instead`
:   You opened `tray_common.scad`. Open one of the tray scripts.

## Errors

### Walls and floor

`wall_thick, floor_thick and int_wall_thick must be above 0`
:   Set all three to a positive value.

`corner_r must be above 0 and at most half the shortest tray side`
:   Reduce `corner_r`. For square corners, use a small value such as 0.1.

`wall_thick leaves no room inside the tray`
:   Reduce `wall_thick` or make the tray larger.

`wall_height is too low for the floor`
:   Increase `wall_height`. In `tray_gridfinity.scad` it includes the 4.75 mm feet, so it must be more than 4.75 plus `floor_thick`.

### Columns and rows

`at least one column needs a width above 0`
:   All the values in `col_widths` are 0 or negative. Give at least one a positive value.

`too many columns: the dividers fill the tray width`
:   Use fewer columns, a smaller `int_wall_thick` or a wider tray.

`too many rows: the dividers fill the tray length`
:   Reduce the numbers in `col_rows`.

### Fins and hatch

`fin_period must be above 0, fin_steps at least 4, fin_wave_amp and fin_z_offset not negative`
:   Correct the value that is out of range.

`hatch_depth goes through the floor`
:   Keep `hatch_depth` below `floor_thick`.

### Gridfinity

`gf_cells_x and gf_cells_y must be whole numbers, 1 or more`
:   Half cells are not supported. For other sizes, use [`tray.scad`](trays/free-size.md).

`corner_r must be 3.75 or less with a Gridfinity base, or the feet stick out of the body`
:   Set `corner_r` to 3.75 or less.

`gf_magnet_depth goes through the floor`
:   Keep the depth below 4.75 mm plus `floor_thick`.

`gf_center_screw_depth goes through the floor`
:   Keep the depth below 4.75 mm plus `floor_thick`.

### Stacking

`stack_tolerance must be between 0 and 1`
:   Start with 0.30.

`stack_depth must be above 0`
:   The flat foot needs a height. The default is 4.

`int_wall_height leaves no room for the tray above, maximum is …`
:   Set `int_wall_height` to the maximum in the message, or increase `wall_height`.

## Warnings and notes

`col_widths does not have col_count entries, using equal widths`
:   Give `col_widths` exactly one number per column.

`col_rows is shorter than col_count, missing columns get 1 row`
:   Add a number for each missing column.

`col_fins is shorter than col_count, missing columns get no fins`
:   Add `true` or `false` for each missing column.

`internal walls are taller than the outer wall`
:   Reduce `int_wall_height` or increase `wall_height`.

`wall_thick is too thin for a full stacking lip, the tray above will sit slightly lower`
:   Increase `wall_thick`. See [Fit](trays/stackable.md#fit).

`ribs stick out past the grid cell, so trays cannot sit side by side`
:   Set `rib_enable = false` if the trays will be next to each other.

## The preview is empty or slow

`Normalized tree is growing past 100000 elements`
:   The preview (++f5++) has too many parts, usually because of the hatch. Press ++f6++ for a full render, or set `hatch_enable = false` while you work.

To speed up the preview, reduce `resolution` and `fin_steps`.

## Fins do not follow the Customizer

`col_fins` can only be changed in the file. In the Customizer you can turn all fins off with `fins_enable`.

## Trays from before 20261228

The date in the first lines of each script is its version. Version 20261228 changed the Gridfinity base:

- Earlier Gridfinity trays do not seat in standard baseplates, and new ones do not stack with them.
- Trays now measure 0.5 mm less than their cells.
- `corner_r` is limited to 3.75 on Gridfinity feet.

Some parameters also changed, so check any values you saved:

- In `tray_stack.scad`, `rib_width` is now `rib_spacing`, and `rib_depth` is now `rib_width`.
- `fin_count`, `fin_height` and `foot_thick` no longer exist.

The [changelog](https://github.com/ToledoEM/Build_your_tray/blob/main/CHANGELOG.md) has the full list.
