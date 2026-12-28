// ============================================================
// BUILD TRAY — Parametric Storage Tray with Gridfinity Base
// 20261228
// ============================================================
// The tray stands on standard Gridfinity feet, one per cell, and
// seats in any standard baseplate. Size is set in 42 mm cells.
//
// Gridfinity spec: https://gridfinity.xyz/specification/
// ============================================================
// All dimensions in mm. No sliders.
// Needs tray_common.scad in the same folder.

/* [Gridfinity grid size] */
// Cells in X
gf_cells_x = 4;
// Cells in Y
gf_cells_y = 4;

/* [Gridfinity holes] */
// Magnet pockets at the four corners of each cell
gf_magnets      = false;
gf_magnet_od    = 6.5;
gf_magnet_depth = 2.4;
// Screw hole in the centre of each cell
gf_center_screw       = false;
gf_center_screw_od    = 3.0;
gf_center_screw_depth = 6.0;

/* [Outer wall] */
// Total height, including the Gridfinity feet
wall_height = 40.0;
wall_thick  = 3.0;
// Outer corner radius, at most 3.75
corner_r    = 3.75;
// Floor above the feet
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
rib_enable  = false;
// How far each rib sticks out from the wall
rib_width   = 1.50;
// Footprint of each rib along the wall
rib_spacing = 3.00;
// Gap between ribs
rib_gap     = 1.50;
// Top/bottom footprint ratio: 1 = uniform, otherwise limited to 0.05-0.95
rib_taper   = 1.00;

/* [Quality] */
// 16 for fast preview, 64 for final render
resolution = 32;

/* [Hidden] */
// Gridfinity grid, needed here before the shared file is loaded
gf_pitch    = 42;
gf_gap      = 0.5;    // total gap between neighbouring trays
gf_foot_h   = 4.75;
tray_width  = gf_cells_x * gf_pitch - gf_gap;
tray_length = gf_cells_y * gf_pitch - gf_gap;
body_z0     = gf_foot_h;
body_h      = wall_height - gf_foot_h;

include <tray_common.scad>

gf_checks();

// ============================================================
// ASSEMBLE
// ============================================================
difference() {
    union() {
        gf_feet();
        outer_shell();
        if (rib_enable) external_ribs();
    }
    gf_holes();
}
internal_partitions();

echo(tray_width=tray_width, tray_length=tray_length,
     gf_cells_x=gf_cells_x, gf_cells_y=gf_cells_y, gf_foot_h=gf_foot_h,
     wall_height=wall_height);
