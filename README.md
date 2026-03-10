# Build Your Tray

A parametric storage tray designed in OpenSCAD. Customize size, partitions, and textures to build the perfect organizer for small parts, tools, or hardware.

## Features

- Configurable width × length (includes Gridfinity standard sizes)
- Outer wall height and thickness
- Internal partitions: X vertical columns, each with Y horizontal subdivisions
- Golden ratio column widths
- Vertical ribbed texture on external walls, continuous around rounded corners
- Rib angle and taper parameters
- Diagonal hatch texture on the floor
- Optional sinusoidal corrugated surface per column (orientation, amplitude, period, z-offset)
- Rounded corners with uniform wall thickness

## Usage

Open `tray.scad` in OpenSCAD and edit the parameters at the top of the file. No sliders — all values are set directly in the code.

To render all variants:

```bash
bash render.sh
```

## Versioning

This project follows [Semantic Versioning 2.0.0](https://semver.org/). The current version is tracked in the header of `tray.scad`.

## Requirements

- [OpenSCAD](https://openscad.org/) 2021.01 or later

## License

MIT — see [LICENSE](LICENSE)
