# Gridfinity tray

`tray_gridfinity.scad` makes a tray on [Gridfinity](https://gridfinity.xyz/specification/) feet, sized to seat in a standard baseplate.

![Gridfinity tray seen from above](../assets/images/tray-gridfinity.png)

## Size

Set the size in cells with `gf_cells_x` and `gf_cells_y`. Both must be whole numbers. Each cell is 42 mm, and the tray is 0.5 mm smaller than its cells so that neighbouring trays fit side by side.

| Cells | Outer size |
| --- | --- |
| 1 | 41.5 mm |
| 2 | 83.5 mm |
| 3 | 125.5 mm |
| 4 (default) | 167.5 mm |
| 5 | 209.5 mm |
| 6 | 251.5 mm |

`wall_height` is the total height, including the 4.75 mm feet.

`corner_r` can be at most 3.75, which is also the default. With a larger radius the feet would stick out of the body.

Ribs are off by default. They stick out into the next cell, so trays with ribs cannot sit side by side.

## Feet

Each cell has one foot. You cannot turn the feet off in this script. Use [`tray.scad`](free-size.md) for a flat underside.

![Feet on the underside of a tray with four by four cells](../assets/images/underside-gridfinity.png)

## Magnets and screws

Both kinds of hole are off by default.

| Parameter | Default | Meaning |
| --- | --- | --- |
| `gf_magnets` | false | Four magnet pockets per cell |
| `gf_magnet_od` | 6.5 | Pocket diameter |
| `gf_magnet_depth` | 2.4 | Pocket depth |
| `gf_center_screw` | false | One screw hole in the centre of each cell |
| `gf_center_screw_od` | 3 | Hole diameter |
| `gf_center_screw_depth` | 6 | Hole depth |

The magnet pockets are 13 mm from the centre of the cell in X and Y. Neither hole may go through the floor, so both depths must stay below 4.75 mm plus `floor_thick`.

![Magnet pockets and screw holes in a tray with two by two cells](../assets/images/underside-holes.png)

!!! warning "Trays from before 20261228"

    Earlier versions had a different base that did not seat in standard baseplates. The [published models](../index.md#published-models) may still have it.
