// ============================================================
// BUILD TRAY — Stackable Parametric Tray
// v0.5.0
// ============================================================
//
//
//  The foot skirt is INSIDE the tray body perimeter.
//  foot_outer_w = tray_width - 2*(wall_thick + stack_tolerance)
//               = inner_w    - 2*stack_tolerance
//  foot_outer_h = stack_depth
//  foot_wall    = foot_thick (controls skirt wall thickness)
//
//  Seating plane: the TOP edge of the lower tray's outer wall
//  acts as a shoulder — the floor slab underside of the upper
//  tray rests on it when the foot is fully seated.
//  This means: body_z0_upper = wall_height_lower - stack_depth
//  (upper tray sits stack_depth below the lower tray's top rim)
//
//  GF base: optional per tray. Sits below body_z0. The foot
//  is entirely within the tray body zone — GF slab is separate.
//
// ============================================================
// All dimensions in mm.

// --- Gridfinity grid size ---
gf_cells_x = 3;   // cells in X → tray_width  = gf_cells_x * 42
gf_cells_y = 3;   // cells in Y → tray_length = gf_cells_y * 42

// --- Gridfinity base (optional per tray) ---
gf_base             = true;
gf_magnets          = false;
gf_magnet_od        = 6.5;
gf_magnet_depth     = 2.4;
gf_center_screw     = false;
gf_center_screw_od  = 3.0;
gf_center_screw_depth = 6.0;

// --- Outer wall ---
wall_height = 40;   // total tray body height (mm, above body_z0)
wall_thick  = 3.0;    // outer wall thickness
corner_r    = 8.0;    // outer corner radius

// --- Floor ---
floor_thick = 2.00;    // floor slab thickness

// --- Internal walls ---
int_wall_height = 30;
int_wall_thick  = 1.75;

// --- Stacking ---
stack_depth     = 4;    // mm — height of the foot skirt / seating depth
stack_tolerance = 0.30; // mm — radial clearance per side (0.20 tight, 0.50 loose)
foot_thick      = 2;    // mm — wall thickness of the foot skirt itself
// foot_outer_w = inner_w - 2*stack_tolerance  (fits in tray below with gap)
// foot_inner_w = foot_outer_w - 2*foot_thick

// --- External rib texture ---
rib_enable = false;
rib_width  = 3.00;
rib_depth  = 1.50;
rib_gap    = 1.50;
rib_taper  = 1.00;


// --- Partition layout ---
col_count  = 3;
col_widths = [1, 1.618, 1];
col_rows   = [2, 3, 1];
col_fins   = [false, false, true];

// --- Fin parameters ---
fins_enable  = true;
fin_orient   = "width";
fin_wave_amp = 3.0;
fin_period   = 14;
fin_count    = 4;
fin_height   = 0;
fin_z_offset = 0;
fin_steps    = 32;

// ============================================================
// GRIDFINITY SPEC CONSTANTS
// ============================================================
gf_pitch         = 42;
gf_corner_r      = 3.75;
gf_clearance     = 0.25;
gf_bevel1_top    = 0.8;
gf_bevel2_bottom = 2.6;
gf_bevel2_top    = 5.0;
gf_bonus_ht      = 0.2;
gf_radialgap     = 0.25;
gf_pad_corner    = gf_pitch/2 - gf_corner_r - gf_clearance/2;
gf_d_bottom      = 1.6 + 2*gf_radialgap;
gf_d_mid         = (gf_corner_r - 2.15 + gf_radialgap) * 2;
gf_d_top         = (gf_corner_r + 0.25 + gf_radialgap + gf_bonus_ht) * 2;
gf_cavity_h      = gf_bevel2_top + gf_bonus_ht;
gf_slab_floor    = 1.2;
gf_base_h        = gf_slab_floor + gf_cavity_h;   // 6.4mm

// ============================================================
// DERIVED DIMENSIONS
// ============================================================
tray_width  = gf_cells_x * gf_pitch;
tray_length = gf_cells_y * gf_pitch;
inner_w     = tray_width  - 2 * wall_thick;
inner_l     = tray_length - 2 * wall_thick;

// foot_h = how far the foot skirt hangs below body_z0
// When GF is on: foot_h = gf_base_h so GF cavities fit in the foot bottom face.
// When GF is off: foot_h = stack_depth.
foot_h   = gf_base ? gf_base_h : stack_depth;

// Z where tray body starts (= outer wall bottom rim)
body_z0  = foot_h;

// Floor slab sits just above the outer wall bottom rim
floor_z  = body_z0 + floor_thick;

// Foot skirt outer dims — MUST fit inside inner_w of tray below
// gap = stack_tolerance per side between foot outer and tray inner wall
foot_outer_w  = inner_w  - 2 * stack_tolerance;   // = tray_width - 2*wall_thick - 2*stack_tolerance
foot_outer_l  = inner_l  - 2 * stack_tolerance;
// Foot skirt offset from tray corner (0,0): = wall_thick + stack_tolerance
foot_offset   = wall_thick + stack_tolerance;
foot_outer_r  = max(0.5, corner_r - foot_offset);
foot_inner_r  = max(0.5, foot_outer_r - foot_thick);

// Draft taper: foot inner face widens toward bottom by draft_angle
// so the foot releases immediately on lift (no vacuum/wedging)
draft_angle     = 2;   // degrees
foot_draft_delta = foot_h * tan(draft_angle);  // extra inset at top vs bottom

// Self-centering chamfer on the bottom outer edge of the foot skirt
foot_chamfer = min(stack_tolerance * 2, 1.5);

PHI        = 1.6180339887;
resolution = 32;
$fn        = resolution;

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
    (!fins_enable) ? false :
    (col < len(col_fins)) ? col_fins[col] : false;

// ============================================================
// GRIDFINITY BASE
// ============================================================
module gf_cell_cavity(cx, cy) {
    cp = gf_pad_corner;
    cell_cx = cx + gf_pitch/2;
    cell_cy = cy + gf_pitch/2;
    translate([cell_cx, cell_cy, -0.01]) {
        hull()
        for (sx = [-1, 1], sy = [-1, 1])
        translate([sx * cp, sy * cp, 0]) {
            cylinder(d1=gf_d_top, d2=gf_d_mid,
                     h=gf_bevel2_top - gf_bevel2_bottom + gf_bonus_ht + 0.01);
            translate([0, 0, gf_bevel2_top - gf_bevel2_bottom + gf_bonus_ht])
                cylinder(d=gf_d_mid, h=gf_bevel2_bottom - gf_bevel1_top);
            translate([0, 0, gf_bevel2_top - gf_bevel1_top + gf_bonus_ht])
                cylinder(d1=gf_d_mid, d2=gf_d_bottom, h=gf_bevel1_top);
        }
    }
}

module gridfinity_base() {
    difference() {
        rounded_box(tray_width, tray_length, gf_base_h, corner_r);
        for (xi = [0:gf_cells_x-1])
            for (yi = [0:gf_cells_y-1])
                gf_cell_cavity(xi * gf_pitch, yi * gf_pitch);
        if (gf_magnets) {
            mp = 4.8;
            for (xi = [0:gf_cells_x-1])
                for (yi = [0:gf_cells_y-1])
                    for (mx = [xi*gf_pitch + mp, xi*gf_pitch + gf_pitch - mp])
                        for (my = [yi*gf_pitch + mp, yi*gf_pitch + gf_pitch - mp])
                            translate([mx, my, -0.01])
                                cylinder(d=gf_magnet_od, h=gf_magnet_depth + 0.01);
        }
        if (gf_center_screw)
            for (xi = [0:gf_cells_x-1])
                for (yi = [0:gf_cells_y-1])
                    translate([xi*gf_pitch + gf_pitch/2, yi*gf_pitch + gf_pitch/2, -0.01])
                        cylinder(d=gf_center_screw_od, h=gf_center_screw_depth + 0.01);
    }
}

// ============================================================
// OUTER SHELL
//
// Cross-section of one wall (Z axis up):
//
//  body_z0+wall_height ─┐              ┌─ top
//                        │ inner cavity │
//  floor_z (body_z0+ft) ─┼──────────────┼─ floor slab
//  body_z0              ─┴──────────────┴─ outer wall bottom rim (rests on lower tray top)
//                           ┌────────┐     foot skirt hangs below (see foot_skirt module)
//                    body_z0-stack_d ┘
//
// Outer wall: body_z0 to body_z0+wall_height, hollowed by inner cavity above floor slab.
// Foot skirt: separate additive ring below body_z0 (see foot_skirt module).
// ============================================================
module outer_shell() {
    translate([0, 0, body_z0])
    difference() {
        // Full solid outer box
        rounded_box(tray_width, tray_length, wall_height, corner_r);

        // Inner cavity — above floor slab
        translate([wall_thick, wall_thick, floor_thick])
            cube([inner_w, inner_l, wall_height]);
    }
}

// Foot skirt — hollow ring that hangs below body_z0 by foot_h.
// When gf_base=true: foot_h = gf_base_h so GF socket cavities are cut into the bottom face.
// When gf_base=false: foot_h = stack_depth.
// Outer dims fit inside the inner cavity of the lower tray (gap = stack_tolerance/side).
module foot_skirt() {
    translate([0, 0, body_z0 - foot_h])
    difference() {
        // Foot outer solid: tapered — wider at bottom, narrower at top
        hull() {
            bot_off = foot_offset + foot_draft_delta;
            translate([bot_off, bot_off, 0])
                rounded_box(tray_width - 2*bot_off, tray_length - 2*bot_off,
                            0.01, max(0.5, corner_r - bot_off));
            translate([foot_offset, foot_offset, foot_h])
                rounded_box(foot_outer_w, foot_outer_l, 0.01, foot_outer_r);
        }
        // Hollow interior of foot — only when GF is off (hollow ring for stacking only).
        // When GF is on: keep as solid slab so GF cavities have material to cut into.
        if (!gf_base)
            translate([foot_offset + foot_thick, foot_offset + foot_thick, -0.01])
                rounded_box(foot_outer_w - 2*foot_thick, foot_outer_l - 2*foot_thick,
                            foot_h + 0.02, max(0.5, foot_inner_r));
        // GF socket cavities cut into the bottom face of the foot
        if (gf_base) {
            for (xi = [0:gf_cells_x-1])
                for (yi = [0:gf_cells_y-1])
                    gf_cell_cavity(xi * gf_pitch, yi * gf_pitch);
            if (gf_magnets) {
                mp = 4.8;
                for (xi = [0:gf_cells_x-1])
                    for (yi = [0:gf_cells_y-1])
                        for (mx = [xi*gf_pitch + mp, xi*gf_pitch + gf_pitch - mp])
                            for (my = [yi*gf_pitch + mp, yi*gf_pitch + gf_pitch - mp])
                                translate([mx, my, -0.01])
                                    cylinder(d=gf_magnet_od, h=gf_magnet_depth + 0.01);
            }
            if (gf_center_screw)
                for (xi = [0:gf_cells_x-1])
                    for (yi = [0:gf_cells_y-1])
                        translate([xi*gf_pitch + gf_pitch/2, yi*gf_pitch + gf_pitch/2, -0.01])
                            cylinder(d=gf_center_screw_od, h=gf_center_screw_depth + 0.01);
        }
    }
}

// Bottom entry chamfer on foot outer edge — self-centering guide.
// Cuts a 45° bevel on the outermost-bottom edge of the foot ring
// so the upper tray self-centers as it drops into the lower tray.
module foot_entry_chamfer() {
    if (foot_chamfer > 0) {
        // Chamfer on bottom outer edge of foot — self-centering guide when dropping into lower tray.
        // translate to foot bottom (body_z0 - stack_depth).
        translate([0, 0, body_z0 - foot_h])
        difference() {
            hull() {
                // At z=0 (foot bottom): slightly wider than foot outer
                translate([foot_offset - foot_chamfer, foot_offset - foot_chamfer, 0])
                    rounded_box(foot_outer_w + 2*foot_chamfer, foot_outer_l + 2*foot_chamfer,
                                0.01, max(0.5, foot_outer_r + foot_chamfer));
                // At z=foot_chamfer: flush with foot outer
                translate([foot_offset, foot_offset, foot_chamfer])
                    rounded_box(foot_outer_w, foot_outer_l, 0.01, foot_outer_r);
            }
            // Keep only the outer chamfer bevel strip — don't fill foot interior
            translate([foot_offset + foot_thick, foot_offset + foot_thick, -0.01])
                rounded_box(foot_outer_w - 2*foot_thick, foot_outer_l - 2*foot_thick,
                            foot_chamfer + 0.02, max(0.5, foot_inner_r));
        }
    }
}

// ============================================================
// EXTERNAL RIB TEXTURE
// ============================================================
module single_rib(rib_w, rib_d, h) {
    safe_taper = (rib_taper == 1.0) ? 1.0 : max(0.05, min(0.95, rib_taper));
    top_w = rib_w * safe_taper;
    dx    = (rib_w - top_w) / 2;
    polyhedron(
        points = [
            [0,       0,     0], [rib_w,    0,     0],
            [rib_w,   rib_d, 0], [0,        rib_d, 0],
            [dx,      0,     h], [rib_w-dx, 0,     h],
            [rib_w-dx,rib_d, h], [dx,       rib_d, h],
        ],
        faces = [
            [0,1,2,3],[7,6,5,4],
            [0,4,5,1],[1,5,6,2],
            [2,6,7,3],[3,7,4,0],
        ],
        convexity = 2
    );
}

module _rib_at(wx, wy, normal_ang) {
    translate([wx, wy, body_z0])
    rotate([0, 0, normal_ang])
    translate([-rib_width/2, 0, 0])
        single_rib(rib_width, rib_depth, wall_height);
}

module external_ribs() {
    pitch      = rib_width + rib_gap;
    straight_x = tray_width  - 2*corner_r;
    straight_y = tray_length - 2*corner_r;
    arc_len    = (PI / 2) * corner_r;
    perimeter  = 2*(straight_x + straight_y) + 4*arc_len;
    n_total    = floor(perimeter / pitch);
    offset     = (perimeter - n_total * pitch) / 2;

    for (k = [0:n_total-1]) {
        s  = offset + k*pitch + rib_width/2;
        s0=0; s1=s0+straight_x;
        s2=s1+arc_len; s3=s2+straight_y;
        s4=s3+arc_len; s5=s4+straight_x;
        s6=s5+arc_len; s7=s6+straight_y;

        if      (s>=s0 && s<s1) { t=s-s0; _rib_at(corner_r+t, -rib_depth, 270); }
        else if (s>=s1 && s<s2) { ang=270+(s-s1)/arc_len*90; cx=tray_width-corner_r; cy=corner_r; _rib_at(cx+corner_r*cos(ang), cy+corner_r*sin(ang), ang); }
        else if (s>=s2 && s<s3) { t=s-s2; _rib_at(tray_width, corner_r+t, 0); }
        else if (s>=s3 && s<s4) { ang=(s-s3)/arc_len*90; cx=tray_width-corner_r; cy=tray_length-corner_r; _rib_at(cx+corner_r*cos(ang), cy+corner_r*sin(ang), ang); }
        else if (s>=s4 && s<s5) { t=s-s4; _rib_at(tray_width-corner_r-t, tray_length, 90); }
        else if (s>=s5 && s<s6) { ang=90+(s-s5)/arc_len*90; cx=corner_r; cy=tray_length-corner_r; _rib_at(cx+corner_r*cos(ang), cy+corner_r*sin(ang), ang); }
        else if (s>=s6 && s<s7) { t=s-s6; _rib_at(-rib_depth, tray_length-corner_r-t, 180); }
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
                [for (i=[0:n_pts-1]) [2*N+i+1, 3*N+i+1,  3*N+i,   2*N+i  ]],
                [for (i=[0:n_pts-1]) [i+1,     2*N+i+1,  2*N+i,   i      ]],
                [for (i=[0:n_pts-1]) [N+i,     3*N+i,    3*N+i+1, N+i+1  ]],
                [[0,   2*N,   3*N,   N  ]],
                [[N-1, N+N-1, 3*N+N-1, 2*N+N-1]]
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
                [[0,   N,       3*N,     2*N  ]],
                [[N-1, 2*N+N-1, 3*N+N-1, N+N-1]]
            );
            polyhedron(points=pts, faces=faces, convexity=10);
        }
    }
}

// ============================================================
// INTERNAL PARTITIONS
// ============================================================
module internal_partitions() {
    fh = (fin_height > 0) ? fin_height : int_wall_height;

    for (i = [1:col_count-1]) {
        x = wall_thick + col_x_pos(i) - int_wall_thick/2;
        translate([x, wall_thick, floor_z])
            cube([int_wall_thick, inner_l, int_wall_height]);
    }

    for (col = [0:col_count-1]) {
        cw = col_w(col);
        cx = col_x_pos(col);
        if (safe_fins(col)) {
            translate([wall_thick + cx, wall_thick, floor_z])
                col_fins_fill(cw, fh);
        } else {
            rows = safe_rows(col);
            if (rows > 1) {
                row_h = inner_l / rows;
                for (r = [1:rows-1]) {
                    translate([wall_thick + cx,
                               wall_thick + r*row_h - int_wall_thick/2,
                               floor_z])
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
    difference() {
        union() {
            outer_shell();
            foot_skirt();
            if (rib_enable) external_ribs();
        }
        foot_entry_chamfer();
    }
}

internal_partitions();

// ============================================================
// ECHO — key mating dimensions for verification
// ============================================================
echo("=== STACKING MATE CHECK ===");
echo("  tray inner (receives foot):", inner_w, "x", inner_l);
echo("  foot outer (enters tray):  ", foot_outer_w, "x", foot_outer_l);
echo("  gap per side:", (inner_w - foot_outer_w)/2, "mm (should =", stack_tolerance, ")");
echo("  foot height (foot_h):", foot_h, "mm  (stack_depth=", stack_depth, "gf_base_h=", gf_base_h, ")");
echo("  foot wall thick:", foot_thick, "mm");
echo("  foot_offset from tray corner:", foot_offset, "mm");
echo("  seating: upper floor slab underside rests on lower tray top rim");
echo(tray_width=tray_width, tray_length=tray_length,
     gf_base=gf_base, body_z0=body_z0, floor_z=floor_z,
     wall_height=wall_height, wall_thick=wall_thick,
     stack_depth=stack_depth, stack_tolerance=stack_tolerance,
     foot_thick=foot_thick, foot_outer_w=foot_outer_w, foot_outer_l=foot_outer_l);
