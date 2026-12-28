// ============================================================
// BUILD TRAY — shared geometry
// ============================================================
// Not a model: included by tray.scad, tray_gridfinity.scad and
// tray_stack.scad. Keep it in the same folder as those files.
//
// The including file must define its parameters plus:
//   tray_width, tray_length : outer body size (without ribs)
//   body_z0                 : Z where the tray body starts
//   body_h                  : body height from body_z0 to the rim
// ============================================================

$fn = resolution;

eps = 0.01;   // overlap between joined solids

inner_w  = tray_width  - 2 * wall_thick;
inner_l  = tray_length - 2 * wall_thick;
cavity_r = max(corner_r - wall_thick, eps);   // concentric with the outer corner
floor_z  = body_z0 + floor_thick;

// --- Gridfinity bin foot (https://gridfinity.xyz/specification/) ---
// gf_pitch, gf_gap and gf_foot_h are set by the Gridfinity tray files
gf_top_r  = 3.75;   // corner radius at the top of the foot
gf_magnet_pos = 13; // magnet centre, from cell centre
// [height above foot bottom, inset from the 41.5 mm top outline]
gf_profile = [[0, 2.95], [0.8, 2.15], [2.6, 2.15], [4.75, 0]];

// ============================================================
// CHECKS
// ============================================================
assert(!is_undef(wall_thick),
       "This file is not a model. Open tray.scad, tray_gridfinity.scad or tray_stack.scad instead");
assert(wall_thick > 0 && floor_thick > 0 && int_wall_thick > 0,
       "wall_thick, floor_thick and int_wall_thick must be above 0");
assert(corner_r > 0 && 2*corner_r <= min(tray_width, tray_length),
       "corner_r must be above 0 and at most half the shortest tray side");
assert(inner_w > 0 && inner_l > 0, "wall_thick leaves no room inside the tray");
assert(body_h > floor_thick, "wall_height is too low for the floor");
assert(fin_period > 0 && fin_steps >= 4 && fin_wave_amp >= 0 && fin_z_offset >= 0,
       "fin_period must be above 0, fin_steps at least 4, fin_wave_amp and fin_z_offset not negative");
assert(sum_list(col_weights) > 0, "at least one column needs a width above 0");
assert(clear_w > 0, "too many columns: the dividers fill the tray width");

if (len(col_widths) != col_count)
    echo("WARNING: col_widths does not have col_count entries, using equal widths");
if (len(col_rows) < col_count)
    echo("WARNING: col_rows is shorter than col_count, missing columns get 1 row");
if (len(col_fins) < col_count)
    echo("WARNING: col_fins is shorter than col_count, missing columns get no fins");
if (floor_thick + int_wall_height > body_h)
    echo("WARNING: internal walls are taller than the outer wall");

// ============================================================
// HELPERS
// ============================================================
module rounded_rect(w, l, r) {
    hull()
        for (x = [r, w-r], y = [r, l-r])
            translate([x, y]) circle(r=r);
}

module rounded_box(w, l, h, r) {
    linear_extrude(h) rounded_rect(w, l, r);
}

// Tray outline moved inwards by `inset`, as a thin slice for hull()
module outline_slice(inset, r) {
    translate([inset, inset, 0])
        rounded_box(tray_width - 2*inset, tray_length - 2*inset, eps, max(r, eps));
}

// Inside outline of the walls, optionally grown into the wall
module cavity_outline(grow=0) {
    translate([wall_thick - grow, wall_thick - grow])
        rounded_rect(inner_w + 2*grow, inner_l + 2*grow, cavity_r + grow);
}

function sum_list(v, i=0) = i >= len(v) ? 0 : v[i] + sum_list(v, i+1);

// ============================================================
// COLUMN LAYOUT
// Widths are shared out after removing the dividers, so equal
// weights give equal clear widths. A weight of 0 or less removes
// the column together with its divider.
// ============================================================
col_weights = [for (i = [0:1:col_count-1])
    (len(col_widths) == col_count) ? max(0, col_widths[i]) : 1];
active_cols = [for (i = [0:1:col_count-1]) if (col_weights[i] > 0) i];
clear_w     = inner_w - (len(active_cols) - 1) * int_wall_thick;

function col_w(col) = col_weights[col] * clear_w / sum_list(col_weights);

function col_x_pos(col) =
    sum_list([for (j = active_cols) if (j < col) col_w(j) + int_wall_thick]);

function safe_rows(col) = (col < len(col_rows)) ? max(1, floor(col_rows[col])) : 1;

function safe_fins(col) = fins_enable && col < len(col_fins) && col_fins[col];

// ============================================================
// OUTER SHELL — uniform wall thickness, corners included
// ============================================================
module outer_shell() {
    translate([0, 0, body_z0])
    difference() {
        rounded_box(tray_width, tray_length, body_h, corner_r);
        translate([0, 0, floor_thick])
            linear_extrude(body_h) cavity_outline();
    }
}

// ============================================================
// EXTERNAL RIBS — added to the outside, continuous at corners
// rib_spacing : footprint along the perimeter
// rib_width   : protrusion from the wall face
// rib_taper   : top/bottom footprint ratio; 1 = uniform
// ============================================================

// y=0 is the inner end, y=depth the outer tip
module single_rib(rib_sp, depth, h) {
    // clamped (unless exactly 1) to prevent degenerate geometry
    safe_taper = (rib_taper == 1) ? 1 : max(0.05, min(0.95, rib_taper));
    dx = rib_sp * (1 - safe_taper) / 2;
    polyhedron(
        points = [
            [0,         0,     0], [rib_sp,    0,     0],
            [rib_sp,    depth, 0], [0,         depth, 0],
            [dx,        0,     h], [rib_sp-dx, 0,     h],
            [rib_sp-dx, depth, h], [dx,        depth, h],
        ],
        faces = [
            [0,1,2,3], [7,6,5,4],
            [0,4,5,1], [1,5,6,2],
            [2,6,7,3], [3,7,4,0],
        ],
        convexity = 2
    );
}

// wx, wy: point on the wall face. normal_ang: outward normal (0=+X, 90=+Y).
// rotate(a) maps local +Y to [-sin(a), cos(a)], so a = normal_ang - 90.
module _rib_at(wx, wy, normal_ang) {
    // Reach past the flat facets of the rounded corner, or the rib floats
    embed = corner_r * (1 - cos(180 / $fn)) + eps;
    translate([wx, wy, body_z0])
    rotate([0, 0, normal_ang - 90])
    translate([-rib_spacing/2, -embed, 0])
        single_rib(rib_spacing, rib_width + embed, body_h);
}

// cx, cy: centre of a rounded corner
module _corner_rib_at(cx, cy, ang) {
    _rib_at(cx + corner_r*cos(ang), cy + corner_r*sin(ang), ang);
}

module external_ribs() {
    if (rib_width > 0 && rib_spacing > 0.1) {
        // Walk the perimeter counter-clockwise from the front-left corner tangent
        pitch      = rib_spacing + rib_gap;
        straight_x = tray_width  - 2*corner_r;
        straight_y = tray_length - 2*corner_r;
        arc_len    = (PI / 2) * corner_r;
        perimeter  = 2*(straight_x + straight_y) + 4*arc_len;
        n_total    = floor(perimeter / pitch);
        offset     = (perimeter - n_total * pitch) / 2;

        s1 = straight_x;       // end of front face
        s2 = s1 + arc_len;     // front-right corner
        s3 = s2 + straight_y;  // right face
        s4 = s3 + arc_len;     // back-right corner
        s5 = s4 + straight_x;  // back face
        s6 = s5 + arc_len;     // back-left corner
        s7 = s6 + straight_y;  // left face, then front-left corner

        for (k = [0 : 1 : n_total-1]) {
            s = offset + k*pitch + rib_spacing/2;
            if      (s < s1) _rib_at(corner_r + s, 0, 270);
            else if (s < s2) _corner_rib_at(tray_width - corner_r, corner_r, 270 + (s-s1)/arc_len*90);
            else if (s < s3) _rib_at(tray_width, corner_r + s - s2, 0);
            else if (s < s4) _corner_rib_at(tray_width - corner_r, tray_length - corner_r, (s-s3)/arc_len*90);
            else if (s < s5) _rib_at(tray_width - corner_r - (s-s4), tray_length, 90);
            else if (s < s6) _corner_rib_at(corner_r, tray_length - corner_r, 90 + (s-s5)/arc_len*90);
            else if (s < s7) _rib_at(0, tray_length - corner_r - (s-s6), 180);
            else             _corner_rib_at(corner_r, corner_r, 180 + (s-s7)/arc_len*90);
        }
    }
}

// ============================================================
// FINS — one wavy surface filling a column
// fin_orient "width"  : wave runs across the column (X)
// fin_orient "length" : wave runs along the column (Y)
// The period is adjusted to fit whole waves, so every column
// starts and ends in a trough. Solid down to the floor.
// ============================================================
module wave_profile(span) {
    period = span / max(1, round(span / fin_period));
    n      = ceil(span / period * fin_steps);
    polygon(concat(
        [[span + eps, -eps], [-eps, -eps], [-eps, fin_z_offset]],
        [for (i = [0:n]) [i*span/n, fin_z_offset + fin_wave_amp*(1 - cos(i*span/n*360/period))]],
        [[span + eps, fin_z_offset]]
    ));
}

module col_fins_fill(cw) {
    if (fin_orient == "width")
        translate([0, inner_l + eps, 0]) rotate([90, 0, 0])
            linear_extrude(inner_l + 2*eps, convexity=10) wave_profile(cw);
    else
        translate([-eps, 0, 0]) rotate([90, 0, 90])
            linear_extrude(cw + 2*eps, convexity=10) wave_profile(inner_l);
}

// ============================================================
// INTERNAL PARTITIONS — trimmed to the rounded cavity
// ============================================================
module internal_partitions() {
    last = active_cols[len(active_cols) - 1];

    intersection() {
        translate([0, 0, floor_z - 2*eps])
            linear_extrude(max(int_wall_height, fin_z_offset + 2*fin_wave_amp) + 1)
                cavity_outline(eps);

        translate([wall_thick, wall_thick, floor_z])
        for (col = active_cols) {
            cw = col_w(col);
            translate([col_x_pos(col), 0, 0]) {
                // Divider to the next column
                if (col != last)
                    translate([cw, -eps, -eps])
                        cube([int_wall_thick, inner_l + 2*eps, int_wall_height + eps]);

                if (safe_fins(col)) {
                    col_fins_fill(cw);
                } else {
                    rows  = safe_rows(col);
                    row_l = (inner_l - (rows-1)*int_wall_thick) / rows;
                    assert(row_l > 0, "too many rows: the dividers fill the tray length");
                    for (r = [1 : 1 : rows-1])
                        translate([-eps, r*row_l + (r-1)*int_wall_thick, -eps])
                            cube([cw + 2*eps, int_wall_thick, int_wall_height + eps]);
                }
            }
        }
    }
}

// ============================================================
// GRIDFINITY FEET — one per cell, bottom at z=0
// ============================================================
module gf_foot() {
    size = gf_pitch - gf_gap;
    module slice(p, z)
        translate([p[1] - size/2, p[1] - size/2, z])
            rounded_box(size - 2*p[1], size - 2*p[1], eps, gf_top_r - p[1]);

    for (i = [0 : len(gf_profile)-2])
        hull() {
            slice(gf_profile[i], gf_profile[i][0]);
            // the last slice reaches into the body, the others stop at their height
            slice(gf_profile[i+1], gf_profile[i+1][0] - (i < len(gf_profile)-2 ? eps : 0));
        }
}

module gf_feet() {
    half = (gf_pitch - gf_gap) / 2;
    for (xi = [0 : gf_cells_x-1], yi = [0 : gf_cells_y-1])
        translate([half + xi*gf_pitch, half + yi*gf_pitch, 0])
            gf_foot();
}

// Magnet and screw holes; subtract from the finished body
module gf_holes() {
    half = (gf_pitch - gf_gap) / 2;
    for (xi = [0 : gf_cells_x-1], yi = [0 : gf_cells_y-1])
        translate([half + xi*gf_pitch, half + yi*gf_pitch, -eps]) {
            if (gf_magnets)
                for (mx = [-1, 1], my = [-1, 1])
                    translate([mx*gf_magnet_pos, my*gf_magnet_pos, 0])
                        cylinder(d=gf_magnet_od, h=gf_magnet_depth + eps);
            if (gf_center_screw)
                cylinder(d=gf_center_screw_od, h=gf_center_screw_depth + eps);
        }
}

module gf_checks() {
    assert(gf_cells_x >= 1 && gf_cells_y >= 1
           && gf_cells_x == floor(gf_cells_x) && gf_cells_y == floor(gf_cells_y),
           "gf_cells_x and gf_cells_y must be whole numbers, 1 or more");
    assert(corner_r <= gf_top_r,
           "corner_r must be 3.75 or less with a Gridfinity base, or the feet stick out of the body");
    assert(!gf_magnets || gf_magnet_depth < gf_foot_h + floor_thick,
           "gf_magnet_depth goes through the floor");
    assert(!gf_center_screw || gf_center_screw_depth < gf_foot_h + floor_thick,
           "gf_center_screw_depth goes through the floor");
    if (rib_enable && rib_width > gf_gap/2)
        echo("NOTE: ribs stick out past the grid cell, so trays cannot sit side by side");
}
