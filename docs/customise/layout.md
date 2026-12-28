# Columns and rows

The inside of a tray is divided into columns, and each column into its own number of rows. The settings are the same in all three scripts.

| Parameter | Default | Meaning |
| --- | --- | --- |
| `col_count` | 3 | Number of columns |
| `col_widths` | `[1, 1.618, 1]` | Relative width of each column |
| `col_rows` | `[2, 3, 1]` | Number of rows in each column |
| `col_fins` | `[false, false, true]` | Fill the column with [fins](textures.md#fins) instead of rows |

Columns run from left to right. Each list needs one entry per column, so change all three lists when you change `col_count`.

## Column widths

The numbers in `col_widths` are proportions. OpenSCAD takes the wall thicknesses off the tray width, then shares what is left. The default 200 mm tray has 190 mm to share, and its columns are 52.5, 85 and 52.5 mm wide inside.

To aim for sizes in mm, enter them as the proportions. `[40, 90, 60]` gives exactly those widths in the default tray, because they add up to 190. In another tray they scale to fit.

## Rows

Rows in a column all have the same length. For one long compartment, use 1.

## Examples

Four equal columns with one to four rows:

```openscad
col_count  = 4;
col_widths = [1, 1, 1, 1];
col_rows   = [1, 2, 3, 4];
col_fins   = [false, false, false, false];
```

![Four equal columns with one, two, three and four rows](../assets/images/layout-equal.png)

A width of 0 removes a column and its divider. This gives two columns, the second twice as wide as the first:

```openscad
col_count  = 3;
col_widths = [1, 2, 0];
col_rows   = [4, 2, 1];
col_fins   = [false, false, false];
```

![Two columns, the second twice as wide as the first](../assets/images/layout-removed.png)

## Internal walls

`int_wall_height` is measured from the floor surface and `int_wall_thick` sets the thickness of the dividers. In the [stackable tray](../trays/stackable.md#height), the internal walls have a maximum height.
