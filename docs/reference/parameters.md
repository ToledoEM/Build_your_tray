# Parameters

Defaults for `tray.scad` (free-size), `tray_gridfinity.scad` and `tray_stack.scad` (stackable), in mm unless noted. A dash means that the script does not have the parameter.

## Size

| Parameter | Free-size | Gridfinity | Stackable | Meaning |
| --- | --- | --- | --- | --- |
| `tray_width` | 200 | – | – | Outer size in X, without ribs |
| `tray_length` | 200 | – | – | Outer size in Y, without ribs |
| `gf_cells_x` | – | 4 | 3 | Number of 42 mm cells in X |
| `gf_cells_y` | – | 4 | 3 | Number of 42 mm cells in Y |

## Walls and floor

| Parameter | Free-size | Gridfinity | Stackable | Meaning |
| --- | --- | --- | --- | --- |
| `wall_height` | 40 | 40 | 40 | Outer wall height. Includes the feet in the Gridfinity tray, but not in the stackable one |
| `wall_thick` | 3 | 3 | 3 | Outer wall thickness |
| `corner_r` | 8 | 3.75 | 3.75 | Outer corner radius, at most 3.75 on Gridfinity feet |
| `floor_thick` | 2 | 2 | 2 | Floor thickness |
| `int_wall_height` | 30 | 30 | 30 | Internal wall height above the floor |
| `int_wall_thick` | 2 | 2 | 1.75 | Internal wall thickness |

## Columns and rows

See [Columns and rows](../customise/layout.md).

| Parameter | Free-size | Gridfinity | Stackable | Meaning |
| --- | --- | --- | --- | --- |
| `col_count` | 3 | 3 | 3 | Number of columns |
| `col_widths` | `[1, 1.618, 1]` | `[1, 1.618, 1]` | `[1, 1.618, 1]` | Relative width of each column; 0 removes it |
| `col_rows` | `[2, 3, 1]` | `[2, 3, 1]` | `[2, 3, 1]` | Rows in each column |
| `col_fins` | `[false, false, true]` | `[false, false, true]` | `[false, false, true]` | Fins instead of rows, per column |

## Fins

See [Fins](../customise/textures.md#fins).

| Parameter | Free-size | Gridfinity | Stackable | Meaning |
| --- | --- | --- | --- | --- |
| `fins_enable` | true | true | true | Main switch for all fins |
| `fin_orient` | `"width"` | `"width"` | `"width"` | Wave direction, `"width"` or `"length"` |
| `fin_wave_amp` | 3 | 3 | 3 | Wave amplitude; peaks are twice this height |
| `fin_period` | 14 | 14 | 14 | Target distance between peaks |
| `fin_z_offset` | 0 | 0 | 0 | Height of the lowest point above the floor |
| `fin_steps` | 32 | 32 | 32 | Points per wave |

## Ribs

See [Ribs](../customise/textures.md#ribs).

| Parameter | Free-size | Gridfinity | Stackable | Meaning |
| --- | --- | --- | --- | --- |
| `rib_enable` | true | false | false | Ribs on or off |
| `rib_width` | 1.5 | 1.5 | 1.5 | How far a rib sticks out from the wall |
| `rib_spacing` | 3 | 3 | 3 | Size of a rib along the wall |
| `rib_gap` | 1.5 | 1.5 | 1.5 | Gap between ribs |
| `rib_taper` | 1 | 1 | 1 | Ratio of top size to bottom size, no unit |

## Hatch

See [Hatch](../customise/textures.md#hatch).

| Parameter | Free-size | Gridfinity | Stackable | Meaning |
| --- | --- | --- | --- | --- |
| `hatch_enable` | true | – | – | Hatch on or off |
| `hatch_width` | 0.8 | – | – | Groove width |
| `hatch_depth` | 0.5 | – | – | Groove depth |
| `hatch_gap` | 3.5 | – | – | Space between grooves |

## Stacking

See [Stackable tray](../trays/stackable.md).

| Parameter | Free-size | Gridfinity | Stackable | Meaning |
| --- | --- | --- | --- | --- |
| `gf_base` | – | – | true | Gridfinity feet and lip, or a flat foot |
| `stack_depth` | – | – | 4 | Height of the flat foot |
| `stack_tolerance` | – | – | 0.3 | Gap per side between stacked trays, from 0 to 1 |

## Magnets and screws

See [Magnets and screws](../trays/gridfinity.md#magnets-and-screws).

| Parameter | Free-size | Gridfinity | Stackable | Meaning |
| --- | --- | --- | --- | --- |
| `gf_magnets` | – | false | false | Four magnet pockets per cell |
| `gf_magnet_od` | – | 6.5 | 6.5 | Pocket diameter |
| `gf_magnet_depth` | – | 2.4 | 2.4 | Pocket depth |
| `gf_center_screw` | – | false | false | Screw hole in the centre of each cell |
| `gf_center_screw_od` | – | 3 | 3 | Hole diameter |
| `gf_center_screw_depth` | – | 6 | 6 | Hole depth |

## Quality

| Parameter | Free-size | Gridfinity | Stackable | Meaning |
| --- | --- | --- | --- | --- |
| `resolution` | 32 | 32 | 32 | Segments per full circle. 16 for preview, 64 for the final render |
