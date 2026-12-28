# Fins, ribs and hatch

## Fins

Fins are a wavy surface that fills a column, useful for keeping small parts from rolling around. Set the column to `true` in `col_fins`. Its `col_rows` value is then ignored. To turn all fins off, set `fins_enable = false`.

`fin_orient` sets the direction of the wave:

=== "width"

    The wave runs across the column, so the ridges run from front to back.

    ![Fins with ridges from front to back](../assets/images/fins-width.png)

=== "length"

    The wave runs along the column, so the ridges run from side to side.

    ![Fins with ridges from side to side](../assets/images/fins-length.png)

| Parameter | Default | Meaning |
| --- | --- | --- |
| `fin_wave_amp` | 3 | Wave amplitude. The peaks are twice this height; 3 to 7 works well |
| `fin_period` | 14 | Distance between peaks |
| `fin_z_offset` | 0 | Height of the lowest point above the floor |
| `fin_steps` | 32 | Points per wave. Reduce it for a faster preview |

The script adjusts `fin_period` to fit a whole number of waves. In the default tray, the 52.5 mm column gets four waves of 13.1 mm.

## Ribs

Ribs are vertical bars on the outside of the wall. They are on by default in `tray.scad` and off in the other two scripts. Turn them on or off with `rib_enable`.

| Parameter | Default | Meaning |
| --- | --- | --- |
| `rib_width` | 1.5 | How far a rib sticks out from the wall |
| `rib_spacing` | 3 | Size of a rib along the wall |
| `rib_gap` | 1.5 | Gap between ribs |
| `rib_taper` | 1 | Size at the top divided by size at the bottom |

With `rib_taper = 1`, ribs have the same size from bottom to top. Lower values make them narrower at the top. Any value other than 1 is limited to between 0.05 and 0.95.

=== "rib_taper = 1"

    ![Ribs of constant width](../assets/images/rib-taper-1.png)

=== "rib_taper = 0.5"

    ![Ribs that get narrower towards the top](../assets/images/rib-taper-05.png)

Ribs add to the outer size of the tray. On a Gridfinity base, trays with ribs [cannot sit side by side](../trays/gridfinity.md#size).

## Hatch

Only `tray.scad` has the hatch, a pattern of crossed grooves on the underside.

| Parameter | Default | Meaning |
| --- | --- | --- |
| `hatch_enable` | true | Turns the pattern on or off |
| `hatch_width` | 0.8 | Groove width |
| `hatch_depth` | 0.5 | Groove depth, which must be less than `floor_thick` |
| `hatch_gap` | 3.5 | Space between grooves |
