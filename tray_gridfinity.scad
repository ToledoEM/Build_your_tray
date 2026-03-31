// ============================================================
// BUILD TRAY — Parametric Storage Tray with Gridfinity Base
// v0.3.3-gf
// ============================================================
// This file is tray.scad + a Gridfinity-compatible base.
// Tray size is determined by the gridfinity grid (gf_cells_x × gf_cells_y).
// Each cell = 42×42mm. The tray is raised by the GF base profile height.
//
// Gridfinity spec: https://gridfinity.xyz/specification/
// ============================================================
// All dimensions in mm. No sliders — edit values directly.

// --- Gridfinity grid size (determines tray footprint) ---
gf_cells_x = 4;   // number of gridfinity cells in X → tray width  = gf_cells_x * 42
gf_cells_y = 4;   // number of gridfinity cells in Y → tray length = gf_cells_y * 42

// --- Magnet holes ---
gf_magnets      = false;  // set true to add magnet pockets at each cell corner
gf_magnet_od    = 6.5;    // magnet diameter (mm) — Zack's original
gf_magnet_depth = 2.4;    // magnet hole depth (mm) — Zack's original

// --- Center screw hole per cell ---
gf_center_screw       = false;
gf_center_screw_od    = 3.0;
gf_center_screw_depth = 6.0;

// --- Outer wall ---
wall_height = 40.0;  // outer wall height (total Z, including GF base height)
wall_thick  = 3.0;   // outer wall thickness
corner_r    = 8.0;   // outer corner radius

// --- Floor ---
floor_thick = 2.0;   // floor slab thickness (above GF base)

// --- Internal walls ---
int_wall_height = 30.0;
int_wall_thick  = 2.0;

// --- Partition layout ---
col_count  = 3;
col_widths = [1, 1.618, 1];
col_rows   = [2, 3, 1];
col_fins   = [false, false, true];

// --- Fin / wave parameters ---
fin_orient   = "width";
fin_wave_amp = 3.0;
fin_period   = 14.0;
fin_count    = 4;
fin_height   = 0.0;
fin_z_offset = 0.0;
fin_steps    = 32;

// --- External rib texture ---
rib_enable = false;   // set false to remove all outer wall ribs
rib_width   = 1.50;  // how far each rib protrudes from the wall face (mm); 0 = flush/flat
rib_spacing = 3.00;  // footprint of each rib along the perimeter (mm)
rib_gap     = 1.50;
rib_taper   = 1.00;

// ============================================================
// GRIDFINITY SPEC CONSTANTS
// From: gridfinity_extended_openscad/combined/gridfinity_baseplate.scad
// pad_oversize() module — the female cavity cut per cell corner
// ============================================================
gf_pitch      = 42;    // grid cell XY pitch (mm)
gf_corner_r   = 3.75;  // cell corner radius (mm)
gf_clearance  = 0.25;  // radial clearance (margins=1 → radialgap=0.25)

// pad_oversize geometry (z=0 is bottom of cavity / top of slab floor):
//   bevel1_top   = 0.8  — top of first (bottom) bevel
//   bevel2_bottom= 2.6  — bottom of second bevel
//   bevel2_top   = 5.0  — top of second bevel
//   bonus_ht     = 0.2  — extra on top
// Corner cylinder position from cell centre:
//   pad_corner = pitch/2 - corner_r - clearance/2 = 21 - 3.75 - 0.125 = 17.125
// Cylinder diameters:
//   d_bottom = 1.6 + 2*radialgap = 2.1  (tiny base)
//   d_mid    = (corner_r - 2.15 + radialgap)*2 = (3.75-2.15+0.25)*2 = 3.7
//   d_top    = (corner_r + 0.25 + radialgap + bonus_ht)*2 = (3.75+0.25+0.25+0.2)*2 = 9.0

gf_bevel1_top    = 0.8;
gf_bevel2_bottom = 2.6;
gf_bevel2_top    = 5.0;
gf_bonus_ht      = 0.2;
gf_radialgap     = 0.25;  // clearance for female fit
gf_pad_corner    = gf_pitch/2 - gf_corner_r - gf_clearance/2; // 17.125mm from cell centre

gf_d_bottom = 1.6 + 2*gf_radialgap;   // 2.1mm
gf_d_mid    = (gf_corner_r - 2.15 + gf_radialgap) * 2;  // 3.7mm
gf_d_top    = (gf_corner_r + 0.25 + gf_radialgap + gf_bonus_ht) * 2;  // 9.0mm

// Total cavity height (what gets subtracted from slab top)
gf_cavity_h = gf_bevel2_top + gf_bonus_ht; // 5.2mm

// Slab floor thickness below the cavity
gf_slab_floor = 1.2;

// Total GF base height = slab floor + cavity depth
gf_base_h = gf_slab_floor + gf_cavity_h; // 6.4mm

// ============================================================
// DERIVED TRAY DIMENSIONS (from grid, not free parameters)
// ============================================================
tray_width  = gf_cells_x * gf_pitch;   // e.g. 4×42 = 168mm
tray_length = gf_cells_y * gf_pitch;
inner_w     = tray_width  - 2 * wall_thick;
inner_l     = tray_length - 2 * wall_thick;

PHI = 1.6180339887;

resolution = 32;
$fn = resolution;

// ============================================================
// HELPERS
// ============================================================
module rounded_box(w, l, h, r) {
    hull() {
        translate([r,   r,   0]) cylinder(r=r, h=h);
        translate([w-r, r,   0]) cylinder(r=r, h=h);
        translate([r,   l-r, 0]) cylinder(r=r, h=h);
        translate([w-r, l-r, 0]) cylinder(r=r, h=h);
    }
}

function sum_list(v, i=0) = i >= len(v) ? 0 : v[i] + sum_list(v, i+1);

function safe_weights() =
    (len(col_widths) == col_count) ? col_widths : [for (i=[0:col_count-1]) 1];

function col_x_pos(col) =
    let(w = safe_weights(), total = sum_list(w), scale = inner_w / total)
    sum_list([for (j=[0:col-1]) w[j]]) * scale;

function col_w(col) =
    let(w = safe_weights(), total = sum_list(w))
    w[col] * inner_w / total;

function safe_rows(col) =
    (col < len(col_rows)) ? col_rows[col] : 1;

function safe_fins(col) =
    (col < len(col_fins)) ? col_fins[col] : false;

// ============================================================
// GRIDFINITY BASE — always rendered
// Solid slab with the female cavity cut at each cell corner.
// Geometry mirrors pad_oversize(margins=1) from the reference repo:
// 4 corner cylinders per cell, hulled together, subtracted from slab.
// Cup bases snap into these cavities from above.
// ============================================================

// One cell's worth of corner cavities, centred at (cx, cy) bottom-left.
// Cavity opens from the bottom face (z=0) upward into the slab.
// Wide entry at bottom, narrows toward top — baseplate stubs enter from below.
module gf_cell_cavity(cx, cy) {
    cp = gf_pad_corner;  // 17.125 — corner offset from cell centre

    cell_cx = cx + gf_pitch/2;
    cell_cy = cy + gf_pitch/2;

    translate([cell_cx, cell_cy, -0.01]) {
        hull()
        for (sx = [-1, 1], sy = [-1, 1])
        translate([sx * cp, sy * cp, 0]) {
            // Bottom entry: wide → narrows at bevel1_top (flipped vs cup base)
            cylinder(
                d1 = gf_d_top,
                d2 = gf_d_mid,
                h  = gf_bevel2_top - gf_bevel2_bottom + gf_bonus_ht + 0.01);
            // Mid section: constant mid diameter
            translate([0, 0, gf_bevel2_top - gf_bevel2_bottom + gf_bonus_ht])
                cylinder(
                    d = gf_d_mid,
                    h = gf_bevel2_bottom - gf_bevel1_top);
            // Top: mid → tiny (deepest point of cavity)
            translate([0, 0, gf_bevel2_top - gf_bevel1_top + gf_bonus_ht])
                cylinder(
                    d1 = gf_d_mid,
                    d2 = gf_d_bottom,
                    h  = gf_bevel1_top);
        }
    }
}

module gridfinity_base() {
    difference() {
        // Solid slab — uses tray corner_r for flush junction with outer shell
        rounded_box(tray_width, tray_length, gf_base_h, corner_r);

        // Cut per-cell cavities into the top face
        for (xi = [0 : gf_cells_x-1])
            for (yi = [0 : gf_cells_y-1])
                gf_cell_cavity(xi * gf_pitch, yi * gf_pitch);

        // Magnet pockets from the bottom face
        if (gf_magnets) {
            mp = 4.8;
            for (xi = [0 : gf_cells_x-1])
                for (yi = [0 : gf_cells_y-1])
                    for (mx = [xi*gf_pitch + mp, xi*gf_pitch + gf_pitch - mp])
                        for (my = [yi*gf_pitch + mp, yi*gf_pitch + gf_pitch - mp])
                            translate([mx, my, -0.01])
                                cylinder(d=gf_magnet_od, h=gf_magnet_depth + 0.01);
        }

        // Optional center screw per cell
        if (gf_center_screw)
            for (xi = [0 : gf_cells_x-1])
                for (yi = [0 : gf_cells_y-1])
                    translate([xi*gf_pitch + gf_pitch/2, yi*gf_pitch + gf_pitch/2, -0.01])
                        cylinder(d=gf_center_screw_od, h=gf_center_screw_depth + 0.01);
    }
}

// ============================================================
// OUTER SHELL — starts at gf_base_h
// ============================================================
module outer_shell() {
    translate([0, 0, gf_base_h])
    difference() {
        rounded_box(tray_width, tray_length, wall_height - gf_base_h, corner_r);
        translate([wall_thick, wall_thick, floor_thick])
            cube([inner_w, inner_l, wall_height]);
    }
}

// ============================================================
// EXTERNAL RIB TEXTURE
// ============================================================
// rib_sp = footprint along perimeter (X), rib_w = protrusion outward (Y), h = height (Z).
// y=0 is the wall face; y=rib_w is the outer tip.
module single_rib(rib_sp, rib_w, h) {
    safe_taper = (rib_taper == 1.0) ? 1.0 : max(0.05, min(0.95, rib_taper));
    top_sp = rib_sp * safe_taper;
    dx     = (rib_sp - top_sp) / 2;
    polyhedron(
        points = [
            [0,       0,     0], [rib_sp,    0,     0],
            [rib_sp,  rib_w, 0], [0,         rib_w, 0],
            [dx,      0,     h], [rib_sp-dx, 0,     h],
            [rib_sp-dx, rib_w, h], [dx,      rib_w, h],
        ],
        faces = [
            [0,1,2,3], [7,6,5,4],
            [0,4,5,1], [1,5,6,2],
            [2,6,7,3], [3,7,4,0],
        ],
        convexity = 2
    );
}

// normal_ang: standard math angle of outward normal (0=+X, 90=+Y, 180=-X, 270=-Y)
// OpenSCAD rotate([0,0,ang]) maps local +Y to world [-sin(ang), cos(ang)].
// To align local +Y with outward normal [cos(n), sin(n)], solve:
//   -sin(ang) = cos(n), cos(ang) = sin(n)  =>  ang = n - 90
module _rib_at(wx, wy, normal_ang) {
    rib_h = wall_height - gf_base_h;
    if (rib_h > 0.1 && rib_width > 0 && rib_spacing > 0.1)
    translate([wx, wy, gf_base_h])
    rotate([0, 0, normal_ang - 90])
    translate([-rib_spacing/2, -0.01, 0])
        single_rib(rib_spacing, rib_width + 0.01, rib_h);
}

module external_ribs() {
    pitch      = rib_spacing + rib_gap;
    straight_x = tray_width  - 2*corner_r;
    straight_y = tray_length - 2*corner_r;
    arc_len    = (PI / 2) * corner_r;
    perimeter  = 2*(straight_x + straight_y) + 4*arc_len;
    n_total    = floor(perimeter / pitch);
    offset     = (perimeter - n_total * pitch) / 2;

    for (k = [0 : n_total-1]) {
        s  = offset + k*pitch + rib_spacing/2;
        s0=0; s1=s0+straight_x;
        s2=s1+arc_len; s3=s2+straight_y;
        s4=s3+arc_len; s5=s4+straight_x;
        s6=s5+arc_len; s7=s6+straight_y;

        if      (s>=s0 && s<s1) { t=s-s0; _rib_at(corner_r+t, 0, 270); }
        else if (s>=s1 && s<s2) { ang=270+(s-s1)/arc_len*90; cx=tray_width-corner_r; cy=corner_r; _rib_at(cx+corner_r*cos(ang), cy+corner_r*sin(ang), ang); }
        else if (s>=s2 && s<s3) { t=s-s2; _rib_at(tray_width, corner_r+t, 0); }
        else if (s>=s3 && s<s4) { ang=(s-s3)/arc_len*90; cx=tray_width-corner_r; cy=tray_length-corner_r; _rib_at(cx+corner_r*cos(ang), cy+corner_r*sin(ang), ang); }
        else if (s>=s4 && s<s5) { t=s-s4; _rib_at(tray_width-corner_r-t, tray_length, 90); }
        else if (s>=s5 && s<s6) { ang=90+(s-s5)/arc_len*90; cx=corner_r; cy=tray_length-corner_r; _rib_at(cx+corner_r*cos(ang), cy+corner_r*sin(ang), ang); }
        else if (s>=s6 && s<s7) { t=s-s6; _rib_at(0, tray_length-corner_r-t, 180); }
        else                    { ang=180+(s-s7)/arc_len*90; cx=corner_r; cy=corner_r; _rib_at(cx+corner_r*cos(ang), cy+corner_r*sin(ang), ang); }
    }
}


// ============================================================
// FINS
// ============================================================
module col_fins_fill(cw, fh) {
    amp = max(3, min(7, fin_wave_amp));
    translate([0, 0, fin_z_offset]) {
        if (fin_orient == "width") {
            n_pts = ceil(cw / fin_period * fin_steps);
            step  = cw / n_pts;
            N     = n_pts + 1;
            pts = concat(
                [for (i=[0:n_pts]) [i*step, 0,       0]],
                [for (i=[0:n_pts]) [i*step, 0,       amp*(1-cos(i*step*360/fin_period))]],
                [for (i=[0:n_pts]) [i*step, inner_l, 0]],
                [for (i=[0:n_pts]) [i*step, inner_l, amp*(1-cos(i*step*360/fin_period))]]
            );
            faces = concat(
                [for (i=[0:n_pts-1]) [i,       N+i,       N+i+1,   i+1    ]],
                [for (i=[0:n_pts-1]) [2*N+i+1, 3*N+i+1,   3*N+i,   2*N+i  ]],
                [for (i=[0:n_pts-1]) [i+1,     2*N+i+1,   2*N+i,   i      ]],
                [for (i=[0:n_pts-1]) [N+i,     3*N+i,     3*N+i+1, N+i+1  ]],
                [[0,   2*N,     3*N,     N      ]],
                [[N-1, N+N-1,   3*N+N-1, 2*N+N-1]]
            );
            polyhedron(points=pts, faces=faces, convexity=10);
        } else {
            n_pts = ceil(inner_l / fin_period * fin_steps);
            step  = inner_l / n_pts;
            N     = n_pts + 1;
            pts = concat(
                [for (i=[0:n_pts]) [0,  i*step, 0]],
                [for (i=[0:n_pts]) [0,  i*step, amp*(1-cos(i*step*360/fin_period))]],
                [for (i=[0:n_pts]) [cw, i*step, 0]],
                [for (i=[0:n_pts]) [cw, i*step, amp*(1-cos(i*step*360/fin_period))]]
            );
            faces = concat(
                [for (i=[0:n_pts-1]) [i+1,   N+i+1,   N+i,     i      ]],
                [for (i=[0:n_pts-1]) [2*N+i, 3*N+i,   3*N+i+1, 2*N+i+1]],
                [for (i=[0:n_pts-1]) [i,     2*N+i,   2*N+i+1, i+1    ]],
                [for (i=[0:n_pts-1]) [N+i+1, 3*N+i+1, 3*N+i,   N+i    ]],
                [[0,   N,       3*N,     2*N    ]],
                [[N-1, 2*N+N-1, 3*N+N-1, N+N-1 ]]
            );
            polyhedron(points=pts, faces=faces, convexity=10);
        }
    }
}

// ============================================================
// INTERNAL PARTITIONS
// ============================================================
module internal_partitions() {
    z0 = gf_base_h + floor_thick;
    fh = (fin_height > 0) ? fin_height : int_wall_height;

    for (i = [1 : col_count-1]) {
        x = wall_thick + col_x_pos(i) - int_wall_thick/2;
        translate([x, wall_thick, z0])
            cube([int_wall_thick, inner_l, int_wall_height]);
    }

    for (col = [0 : col_count-1]) {
        cw = col_w(col);
        cx = col_x_pos(col);
        if (safe_fins(col)) {
            translate([wall_thick + cx, wall_thick, z0])
                col_fins_fill(cw, fh);
        } else {
            rows = safe_rows(col);
            if (rows > 1) {
                row_h = inner_l / rows;
                for (r = [1 : rows-1]) {
                    translate([wall_thick + cx,
                               wall_thick + r*row_h - int_wall_thick/2,
                               z0])
                        cube([cw, int_wall_thick, int_wall_height]);
                }
            }
        }
    }
}

// ============================================================
// ASSEMBLE
// ============================================================
union() {
    gridfinity_base();
    outer_shell();
    if (rib_enable) external_ribs();
}
internal_partitions();

echo(tray_width=tray_width, tray_length=tray_length,
     gf_cells_x=gf_cells_x, gf_cells_y=gf_cells_y, gf_base_h=gf_base_h,
     wall_height=wall_height);
