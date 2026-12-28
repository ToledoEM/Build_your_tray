// ============================================================
// BUILD TRAY — Stackable Parametric Tray
// 20261228
// ============================================================
// Two ways to stack, chosen with gf_base:
//
//  gf_base = true   Standard Gridfinity feet. The top rim has a
//                   matching lip that holds the feet of the tray
//                   above. Also seats in a standard baseplate.
//
//  gf_base = false  One solid foot, stack_depth high, that drops
//                   inside the walls of the tray below. The body of
//                   the upper tray rests on the rim of the lower one.
//
// Stack only trays with the same gf_base setting.
// ============================================================
// All dimensions in mm. No sliders.
// Needs tray_common.scad in the same folder.

/* [Grid size] */
// 42 mm cells in X
gf_cells_x = 3;
// 42 mm cells in Y
gf_cells_y = 3;

/* [Stacking] */
// true = Gridfinity feet and lip, false = flat foot
gf_base         = true;
// Height of the flat foot (gf_base = false only)
stack_depth     = 4;
// Clearance per side: 0.20 tight, 0.50 loose
stack_tolerance = 0.30;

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
// Height of the tray body, without the feet
wall_height = 40;
wall_thick  = 3.0;
// Outer corner radius, at most 3.75 when gf_base = true
corner_r    = 3.75;
floor_thick = 2.00;

/* [Internal walls] */
// Height above the floor surface
int_wall_height = 30;
int_wall_thick  = 1.75;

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
body_z0     = gf_base ? gf_foot_h : stack_depth;
body_h      = wall_height;

// Gridfinity lip: as deep as possible while the rim stays lip_rim wide
lip_rim   = 0.8;
lip_depth = gf_foot_h - lip_rim - stack_tolerance;

// Flat foot
draft_angle  = 2;   // foot narrows towards the bottom so it releases easily
foot_offset  = wall_thick + stack_tolerance;
foot_chamfer = min(2*stack_tolerance, 1.5, stack_depth/2);

// How far the tray above reaches below the rim
seat_depth = gf_base ? lip_depth : stack_depth;

include <tray_common.scad>

if (gf_base) gf_checks();
assert(stack_tolerance >= 0 && stack_tolerance <= 1, "stack_tolerance must be between 0 and 1");
assert(gf_base || stack_depth > 0, "stack_depth must be above 0");
assert(floor_thick + int_wall_height <= wall_height - seat_depth,
       str("int_wall_height leaves no room for the tray above, maximum is ",
           wall_height - seat_depth - floor_thick));
if (gf_base && wall_thick < gf_profile[0][1] - stack_tolerance)
    echo("WARNING: wall_thick is too thin for a full stacking lip, the tray above will sit slightly lower");

// ============================================================
// GRIDFINITY LIP — foot profile plus clearance, cut into the rim
// ============================================================
module gf_lip_cut() {
    // [height above the lip bottom, inset], ending just above the rim
    levels = concat(
        [for (p = gf_profile) if (p[0] < lip_depth) p],
        [[lip_depth, gf_foot_h - lip_depth]]
    );
    module slice(p)
        translate([0, 0, p[0]])
            outline_slice(p[1] - stack_tolerance, gf_top_r - p[1] + stack_tolerance);

    translate([0, 0, body_z0 + wall_height - lip_depth])
    for (i = [0 : len(levels)-2])
        hull() {
            slice(levels[i]);
            slice(levels[i+1]);
        }
}

// ============================================================
// FLAT FOOT — chamfered at the bottom to guide it into place
// ============================================================
module flat_foot() {
    function inset(z) = foot_offset + (stack_depth - z) * tan(draft_angle);
    module slice(i, z) translate([0, 0, z]) outline_slice(i, corner_r - i);

    hull() {
        slice(inset(0) + foot_chamfer, 0);
        slice(inset(foot_chamfer), foot_chamfer);
        slice(foot_offset, stack_depth);
    }
}

// ============================================================
// ASSEMBLE
// ============================================================
difference() {
    union() {
        if (gf_base) gf_feet(); else flat_foot();
        outer_shell();
        if (rib_enable) external_ribs();
    }
    if (gf_base) {
        gf_lip_cut();
        gf_holes();
    }
}
internal_partitions();

echo(tray_width=tray_width, tray_length=tray_length,
     gf_base=gf_base, body_z0=body_z0, floor_z=floor_z,
     wall_height=wall_height, wall_thick=wall_thick,
     stack_tolerance=stack_tolerance, seat_depth=seat_depth,
     stacked_height_per_tray=body_z0 + wall_height - seat_depth);
