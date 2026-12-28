# Free-size tray

`tray.scad` makes a tray of any width and length, with ribs on the outer wall and a hatch pattern under the floor.

![Free-size tray seen from above](../assets/images/tray-free-size.png)

## Size

| Parameter | Default | Meaning |
| --- | --- | --- |
| `tray_width` | 200 | Outer size in X |
| `tray_length` | 200 | Outer size in Y |
| `wall_height` | 40 | Total height |
| `wall_thick` | 3 | Outer wall thickness |
| `corner_r` | 8 | Outer corner radius |
| `floor_thick` | 2 | Floor thickness |

`tray_width` and `tray_length` do not include the ribs. Ribs add `rib_width` to each side, so the default tray measures 203 mm across. To fit a drawer, take twice `rib_width` off each dimension or set `rib_enable = false`.

`corner_r` can be at most half of the shortest side.

## Bottom hatch

Diagonal grooves cover the underside. They must be shallower than the floor: keep `hatch_depth` below `floor_thick`. Turn the pattern off with `hatch_enable = false`.

![Hatch pattern on the underside](../assets/images/underside-hatch.png)

## Next steps

- [Divide the tray into columns and rows](../customise/layout.md)
- [Adjust the fins, ribs and hatch](../customise/textures.md)
