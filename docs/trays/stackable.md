# Stackable tray

`tray_stack.scad` makes trays that stack. The size is set in 42 mm cells, as in the [Gridfinity tray](gridfinity.md#size), and the default is 3 × 3.

![Stackable tray with a lip in the rim](../assets/images/tray-stack.png)

## Choose a base

`gf_base` sets how the trays stack. Use the same setting for every tray in a stack.

=== "Gridfinity feet"

    With `gf_base = true`, the default, the tray stands on Gridfinity feet. A lip cut into the rim holds the feet of the tray above. The bottom tray also seats in a standard baseplate.

    ![Section through two stacked trays with Gridfinity feet](../assets/images/stacked-gridfinity.png)

=== "Flat foot"

    With `gf_base = false`, the tray has one solid foot that drops inside the walls of the tray below. The body of the upper tray rests on the rim of the lower one. `stack_depth` sets the height of the foot.

    The body extends past the foot by `wall_thick` plus `stack_tolerance`, 3.3 mm with the defaults. Check this overhang in your slicer, as it may need support.

    ![Flat foot on the underside](../assets/images/underside-flat.png)

    ![Section through two stacked trays with a flat foot](../assets/images/stacked-flat.png)

This is the lip that holds the feet when `gf_base = true`:

![Corner of the rim with the stacking lip](../assets/images/lip.png)

## Fit

`stack_tolerance` is the gap on each side between a tray and the one below. The default is 0.30 mm. Use 0.20 for a tight fit or 0.50 for a loose one. Printers differ, so test the fit with a small tray before printing a full set.

With `gf_base = true`, a `wall_thick` below 2.7 mm (at the default tolerance) leaves too little material for a full lip. The tray above then sits slightly lower, and the script shows a warning.

## Height

`wall_height` is the height of the body without the feet. With the default values:

| | Gridfinity feet | Flat foot |
| --- | --- | --- |
| Height of one tray | 44.75 mm | 44 mm |
| Added by each extra tray | 41.1 mm | 40 mm |
| Maximum `int_wall_height` | 34.35 mm | 34 mm |

Internal walls have to leave room for the tray above. If they are too tall, the script stops and reports the maximum. It also prints `stacked_height_per_tray` in the console for your own values.

## Magnets and screws

With `gf_base = true`, the [magnet and screw options](gridfinity.md#magnets-and-screws) work as in the Gridfinity tray. The flat foot ignores them.

## Presets

`tray_stack.json` has six presets, all with 3 × 3 cells and no fins. The names give the number of rows in each column.

| Preset | Base | Ribs |
| --- | --- | --- |
| `New set 1` (3, 1 and 3 rows) | Gridfinity | No |
| `grid base 3 columns 3 rows` | Gridfinity | No |
| `grid base 3 columns 2-3-2 rows` | Gridfinity | Yes |
| `flat base 3 columns 3-3-3 rows` | Flat | Yes |
| `flat base 3 columns 3-4-0 rows` | Flat | Yes |
| `flat base 3 columns 4-3-1 rows` | Flat | Yes |

The last two have only two columns, because the third has no width.

!!! warning "Trays from before 20261228"

    New trays with Gridfinity feet do not stack with ones printed from earlier versions. The [published models](../index.md#published-models) may still have the older base.
