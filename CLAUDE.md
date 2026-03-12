# Purpose of this repo

Builds a parametric design in OpenSCAD to build a tray to store small things.
Images for inspiration are in demo/

DO not be a fuckign condesending piece of shit with phrases like: you are right.

The design constrains parameters:

- Width x length (make also Gridfinity standard sizes)
- Height of outside wall
- Thickness of outside wall
- Internal partitions, any OpenSCAD library that can help
- Design of internal partition method: propose a methodology in which X number of vertical partitions are done and then select which of those have Y number of internal partitions of uniform or not size
- Height of internal wall
- Thickness of internal wall
- Use the golden ratio when designing partition sizes
- All parameters can be continuous but not using sliders in the GUI
- Add texture to the external wall and bottom like the inspiration in the demo

## Demo image analysis

- **large_display_BUILD_TRAY_1.jpg**: Perspective view of a filled tray. External walls have prominent vertical fluted/ribbed grooves running the full height. Rounded corners. Inside cells have a diagonal hatched texture on the bottom. One column on the right has diagonal fin inserts (for holding screws/small parts upright). Cells vary in size across columns and rows.
- **large_display_BUILD_TRAY_2.jpg**: Top-down view. Shows 3 vertical columns: left column = 1 tall cell + 1 cell; middle column = 1 wide cell on top + 2 cells below; right column = 1 tall cell with diagonal fins. Diagonal hatched bottom texture visible in all cells. Outer edge has a small knurled/beaded border.
- **large_display_BUILD_TRAY_4.jpg**: Angled side view. Shows the vertical ribbed external wall texture clearly — evenly spaced rectangular ribs around the full perimeter. Rounded corners. Smooth top lip. Internal walls are smooth and shorter than outer walls. Bottom interior has a brushed diagonal texture.

## Iteration 1

- Corners design is broken — detached from internal corner. Increasing the radius will break the wall. The wall MUST be continuous thickness.
- col/rows width are not working with more columns or rows: `(undefined > number) in file tray.scad, line 172 WARNING: undefined operation (undefined > number)`
- Texture is an OUTSIDE feature. By default: ribs on the outside bottom and outside external wall. Right now they render on the internal wall of the bottom and are not ribs but dots.
- Internal wall height does not change the wall height but raises the bottom layer making it thicker, when it should reduce the height of the wall.

## Iteration 2

- Outside texture is not continuous in the corners, and minskosky round edges are broken still becouse I guess the txture is reductive and not additive
- Outside texture must have parameters, angle (default 90 degreee to XY plane, so paramether is 90 + angle), ratio of top length versus bottom lenght (default 1) 
- textured surface of partition must have a paramether of distance to the bottom (with default minimum distance)

## Iteration 3

- Bottom hatch texture must be able to be dissable
- paramether that are continuous must be able to accept 2 decimal places 
- ribs in outside wall fails when angle is applied (output/Screenshot 2026-03-10 at 13.31.58.png, check values used)
- investigate why this error happends: "Compiling design (CSG Products normalization)... WARNING: Normalized tree is growing past 100000 elements. Aborting normalization. WARNING: CSG normalization resulted in an empty tree"
- outside wall texture must have as paramether ratio of top and bottom size so it can be modelled as one (limit it to avoid 0 or total colapse into a flat surface 0.05 to 0.95).

## tray_gridfinity.scad — Gridfinity base variant

A separate file `tray_gridfinity.scad` exists alongside `tray.scad`. It is the same tray with a permanent Gridfinity-compatible base underneath.

**Key rules for this file:**
- The GF base is ALWAYS rendered — there is no toggle to disable it.
- Tray footprint is determined ONLY by `gf_cells_x` and `gf_cells_y` (number of 42mm grid cells). Free `tray_width`/`tray_length` parameters do NOT exist here — they are derived: `tray_width = gf_cells_x * 42`.
- Magnets are ON by default (`gf_magnet_od = 6.5`, `gf_magnet_depth = 2.4` — Zack's original spec).
- The hatch texture (when enabled) is cut into the INSIDE floor face, not the bottom — the bottom is the GF socket profile.
- The tray body is raised by `gf_base_h` (≈5.45mm) to accommodate the GF socket profile.

## FAILED FEATURE — rib_angle REMOVED

`rib_angle` was attempted multiple times and failed every time. DO NOT implement it again.

**Why it fails:** Ribs are placed on a curved perimeter (rounded corners). Each rib is a polyhedron placed tangentially via `rotate([0,0,normal_ang])`. A lean (shifting the top face outward) works fine on flat wall sections. On corners, the lean is applied in local Y (radially outward), which causes the top of the rib to protrude far beyond the wall surface — at 45° with 38mm wall height, the lean = 38mm, producing spike-like artifacts that stick way out from the corners. There is no simple fix: clipping the lean to `rib_depth` destroys the angle intent; skipping corner ribs leaves bare rounded corners; applying lean in world space instead of local space requires non-trivial coordinate transforms per rib. The feature was removed. `rib_taper` (top/bottom width ratio) is kept as the only rib shape parameter.