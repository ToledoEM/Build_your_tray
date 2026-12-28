// ============================================================
// BUILD TRAY — Parametric Storage Tray
// 20261228
// ============================================================
// All dimensions in mm. No sliders.
// Needs tray_common.scad in the same folder.

/* [Outer dimensions] */
// Outer size in X, without ribs
tray_width  = 200.0;
// Outer size in Y, without ribs
tray_length = 200.0;
// Total height of the outer wall
wall_height = 40.0;
wall_thick  = 3.0;
// Outer corner radius
corner_r    = 8.0;
floor_thick = 2.0;

/* [Internal walls] */
// Height above the floor surface
int_wall_height = 30.0;
int_wall_thick  = 2.0;

/* [Partition layout] */
// Number of columns; the three lists below need one entry per column
col_count  = 3;
// Relative clear width of each column; 0 removes the column
col_widths = [1, 1.618, 1];
// Number of cells in each column
col_rows   = [2, 3, 1];
// true = fill the column with a wavy fin surface instead of rows
col_fins   = [false, false, true];

/* [Fins] */
// Master switch for col_fins
fins_enable  = true;
// Direction the wave runs: across the column or along it
fin_orient   = "width";  // [width, length]
// Wave amplitude; peak height is twice this (3-7 recommended)
fin_wave_amp = 3.0;
// Target wave period, adjusted to fit whole waves
fin_period   = 14.0;
// Height of the wave trough above the floor
fin_z_offset = 0.0;
// Points per wave; reduce for faster preview
fin_steps    = 32;

/* [External ribs] */
rib_enable  = true;
// How far each rib sticks out from the wall
rib_width   = 1.50;
// Footprint of each rib along the wall
rib_spacing = 3.00;
// Gap between ribs
rib_gap     = 1.50;
// Top/bottom footprint ratio: 1 = uniform, otherwise limited to 0.05-0.95
rib_taper   = 1.00;

/* [Bottom hatch] */
// Diagonal grooves in the outside bottom face
hatch_enable = true;
// Groove width
hatch_width = 0.80;
// Groove depth
hatch_depth = 0.50;
// Spacing between grooves
hatch_gap   = 3.50;

/* [Quality] */
// 16 for fast preview, 64 for final render
resolution = 32;

/* [Hidden] */
body_z0 = 0;
body_h  = wall_height;

include <tray_common.scad>

assert(!hatch_enable || hatch_depth < floor_thick, "hatch_depth goes through the floor");

// ============================================================
// BOTTOM HATCH TEXTURE — grooves cut into outside bottom face
// Uses a single extruded comb profile per direction to keep the
// CSG tree small and avoid the "100000 elements" preview warning.
// ============================================================
module bottom_hatch() {
    pitch = hatch_gap + hatch_width;
    diag  = sqrt(tray_width*tray_width + tray_length*tray_length);
    cx    = tray_width  / 2;
    cy    = tray_length / 2;
    n     = ceil(diag / pitch) + 1;
    total = 2 * n + 1;

    // Build a comb profile: alternating raised teeth (hatch_depth tall) and gaps (0)
    // Profile runs along X for total*pitch width, extruded along Y (diag*2)
    // One linear_extrude = one CSG leaf instead of 2*n cubes
    module comb_extrude(rot) {
        translate([cx, cy, -0.01])
        rotate([0, 0, rot])
        translate([-total * pitch / 2, -diag, 0])
        linear_extrude(hatch_depth + 0.02, convexity = 4)
            polygon([
                for (i = [0 : total - 1])
                    each [
                        [i * pitch,                  0],
                        [i * pitch,                  diag * 2],
                        [i * pitch + hatch_width,    diag * 2],
                        [i * pitch + hatch_width,    0]
                    ]
                ,
                [total * pitch, 0],   // close right
                [0,             0]    // close left
            ]);
    }

    intersection() {
        cube([tray_width, tray_length, hatch_depth + 0.01]);
        union() {
            comb_extrude(45);
            comb_extrude(-45);
        }
    }
}

// ============================================================
// ASSEMBLE
// ============================================================
// The hatch creates many faces and can trigger the CSG normalization
// warning in preview. Use --render on the CLI or disable hatch_enable.
difference() {
    union() {
        outer_shell();
        if (rib_enable) external_ribs();
    }
    if (hatch_enable) bottom_hatch();
}
internal_partitions();

// ============================================================
// ECHO SETTINGS (captured by --export-format echo CLI flag)
// ============================================================
echo(tray_width=tray_width, tray_length=tray_length,
     wall_height=wall_height, wall_thick=wall_thick, corner_r=corner_r,
     floor_thick=floor_thick, int_wall_height=int_wall_height, int_wall_thick=int_wall_thick,
     col_count=col_count, col_widths=col_widths, col_rows=col_rows, col_fins=col_fins,
     fins_enable=fins_enable, fin_orient=fin_orient, fin_wave_amp=fin_wave_amp,
     fin_period=fin_period, fin_z_offset=fin_z_offset, fin_steps=fin_steps,
     rib_enable=rib_enable, rib_width=rib_width, rib_spacing=rib_spacing,
     rib_gap=rib_gap, rib_taper=rib_taper,
     hatch_enable=hatch_enable, hatch_width=hatch_width, hatch_depth=hatch_depth, hatch_gap=hatch_gap);
