// ============================================================
// BUILD TRAY — Parametric Storage Tray
// v0.3.3
// ============================================================
// All dimensions in mm. No sliders.
// MIT license

// --- Outer dimensions ---
tray_width  = 200;   // X (outer)
tray_length = 200;   // Y (outer)
wall_height = 40;    // outer wall height (total, from bottom of tray)
wall_thick  = 3;     // outer wall thickness (uniform on all sides)
corner_r    = 8;     // outer corner radius

// --- Gridfinity presets (uncomment to use) ---
// 1x1=42, 2x2=84, 3x3=126, 4x4=168, 5x5=210, 6x6=252
// tray_width = 168; tray_length = 168;

// --- Floor ---
floor_thick = 2;     // floor slab thickness

// --- Internal walls ---
int_wall_height = 30;  // height of internal walls above the floor surface
int_wall_thick  = 2;   // internal wall thickness

// --- Partition layout ---
// col_count  : number of vertical columns
// col_widths : relative width of each column (golden-ratio inspired)
//              must match col_count entries, or leave as [] for equal widths
// col_rows   : number of horizontal subdivisions per column
//              must match col_count entries
// col_wave_col : which column (0-indexed) gets the sine wave surface; -1 = none
col_count  = 3;

// Column widths (relative, up to 6 columns)
col_w1 = 1; col_w2 = 1.618; col_w3 = 1;
col_w4 = 1; col_w5 = 1;     col_w6 = 1;

// Row subdivisions per column (up to 6 columns)
col_r1 = 2; col_r2 = 3; col_r3 = 1;
col_r4 = 1; col_r5 = 1; col_r6 = 1;

// Sine wave surface: set to 1 for the column that gets it, 0 = none (up to 6 columns)
col_wave1 = 0; col_wave2 = 0; col_wave3 = 0;
col_wave4 = 0; col_wave5 = 0; col_wave6 = 0;

// Built from scalars above — do not edit these
col_widths = [col_w1, col_w2, col_w3, col_w4, col_w5, col_w6];
col_rows   = [col_r1, col_r2, col_r3, col_r4, col_r5, col_r6];
col_wave   = [col_wave1, col_wave2, col_wave3, col_wave4, col_wave5, col_wave6];

// --- Sine wave surface parameters (for wave columns) ---
wave_orient   = "width";  // "width" = wave runs across column width (X), "length" = across column length (Y)
wave_amp      = 3.0;      // sine wave amplitude in mm (3–7 recommended)
wave_period   = 14;       // sine wave period in mm
wave_height   = 0;        // surface height in mm; 0 = use int_wall_height
wave_z_offset = 0;        // mm above floor where wave trough starts; 0 = trough touches floor
wave_steps    = 32;       // points per sine cycle (resolution); reduce for faster preview

// --- External rib texture ---
rib_width   = 3.00;  // width of each rib protrusion (mm, 2 decimals)
rib_depth   = 1.50;  // how far ribs protrude from wall face (mm, 2 decimals)
rib_gap     = 1.50;  // gap between ribs (mm, 2 decimals)
rib_angle   = 0.00;  // lean angle from vertical in degrees (0 = straight; positive = lean outward at top)
rib_taper   = 1.00;  // top-width / bottom-width ratio; clamped internally to [0.05, 0.95] when not 1.0

// --- Bottom hatch texture (outside face of floor) ---
hatch_enable = true;  // set to false to disable bottom hatch texture
hatch_width = 0.80;  // groove width (mm, 2 decimals)
hatch_depth = 0.50;  // groove depth (mm, 2 decimals)
hatch_gap   = 3.50;  // spacing between grooves (mm, 2 decimals)

// ============================================================
// DERIVED VALUES
// ============================================================
inner_w     = tray_width  - 2 * wall_thick;
inner_l     = tray_length - 2 * wall_thick;

PHI = 1.6180339887;

// --- Resolution ---
// Lower = faster preview, higher = smoother print
resolution = 32;  // try 16 for fast preview, 64 for final render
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

function safe_wave(col) =
    (col < len(col_wave)) ? col_wave[col] : false;

// ============================================================
// OUTER SHELL — rounded walls, uniform thickness
// ============================================================
module outer_shell() {
    difference() {
        rounded_box(tray_width, tray_length, wall_height, corner_r);
        translate([wall_thick, wall_thick, floor_thick])
            cube([inner_w, inner_l, wall_height]);
    }
}

// ============================================================
// EXTERNAL RIB TEXTURE
// rib_angle : lean from vertical (degrees); 0 = straight up
// rib_taper : top-width / bottom-width ratio; 1 = uniform
// ============================================================
module single_rib(rib_w, rib_d, h) {
    safe_taper = (rib_taper == 1.0) ? 1.0 : max(0.05, min(0.95, rib_taper));
    top_w  = rib_w * safe_taper;
    dx     = (rib_w - top_w) / 2;
    lean   = max(-rib_d + 0.1, tan(rib_angle) * h);
    polyhedron(
        points = [
            [0,       0,     0],
            [rib_w,   0,     0],
            [rib_w,   rib_d, 0],
            [0,       rib_d, 0],
            [dx,          lean,         h],
            [rib_w - dx,  lean,         h],
            [rib_w - dx,  rib_d + lean, h],
            [dx,          rib_d + lean, h],
        ],
        faces = [
            [0,1,2,3],
            [7,6,5,4],
            [0,4,5,1],
            [1,5,6,2],
            [2,6,7,3],
            [3,7,4,0],
        ],
        convexity = 2
    );
}

module _rib_at(wx, wy, normal_ang) {
    translate([wx, wy, 0])
    rotate([0, 0, normal_ang])
    translate([-rib_width/2, 0, 0])
        single_rib(rib_width, rib_depth, wall_height);
}

module external_ribs() {
    pitch = rib_width + rib_gap;
    straight_x = tray_width  - 2*corner_r;
    straight_y = tray_length - 2*corner_r;
    arc_len    = (PI / 2) * corner_r;
    perimeter  = 2*(straight_x + straight_y) + 4*arc_len;
    n_total    = floor(perimeter / pitch);
    offset     = (perimeter - n_total * pitch) / 2;

    for (k = [0 : n_total - 1]) {
        s = offset + k * pitch + rib_width/2;
        s0 = 0; s1 = s0 + straight_x;
        s2 = s1 + arc_len;
        s3 = s2 + straight_y;
        s4 = s3 + arc_len;
        s5 = s4 + straight_x;
        s6 = s5 + arc_len;
        s7 = s6 + straight_y;

        if (s >= s0 && s < s1) {
            t = s - s0;
            _rib_at(corner_r + t, -rib_depth, 270);
        } else if (s >= s1 && s < s2) {
            ang = 270 + (s - s1) / arc_len * 90;
            cx = tray_width - corner_r; cy = corner_r;
            _rib_at(cx + corner_r*cos(ang), cy + corner_r*sin(ang), ang);
        } else if (s >= s2 && s < s3) {
            t = s - s2;
            _rib_at(tray_width, corner_r + t, 0);
        } else if (s >= s3 && s < s4) {
            ang = 0 + (s - s3) / arc_len * 90;
            cx = tray_width - corner_r; cy = tray_length - corner_r;
            _rib_at(cx + corner_r*cos(ang), cy + corner_r*sin(ang), ang);
        } else if (s >= s4 && s < s5) {
            t = s - s4;
            _rib_at(tray_width - corner_r - t, tray_length, 90);
        } else if (s >= s5 && s < s6) {
            ang = 90 + (s - s5) / arc_len * 90;
            cx = corner_r; cy = tray_length - corner_r;
            _rib_at(cx + corner_r*cos(ang), cy + corner_r*sin(ang), ang);
        } else if (s >= s6 && s < s7) {
            t = s - s6;
            _rib_at(-rib_depth, tray_length - corner_r - t, 180);
        } else {
            ang = 180 + (s - s7) / arc_len * 90;
            cx = corner_r; cy = corner_r;
            _rib_at(cx + corner_r*cos(ang), cy + corner_r*sin(ang), ang);
        }
    }
}

// ============================================================
// BOTTOM HATCH TEXTURE — grooves cut into outside bottom face
// ============================================================
module bottom_hatch() {
    pitch = hatch_gap + hatch_width;
    diag  = sqrt(tray_width*tray_width + tray_length*tray_length);
    cx    = tray_width  / 2;
    cy    = tray_length / 2;
    n     = ceil(diag / pitch) + 1;
    total = 2 * n + 1;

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
                [total * pitch, 0],
                [0,             0]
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
// SINE WAVE SURFACE — corrugated sheet sitting at the column floor
//
// wave_orient "width"  : wave runs across column width (X axis)
// wave_orient "length" : wave runs along column length (Y axis)
// Trough at z=0 (touches floor), peak at z=2*amp.
// wave_z_offset lifts the whole surface up from the floor.
// ============================================================
module col_wave_fill(cw, fh) {
    amp = max(3, min(7, wave_amp));

    translate([0, 0, wave_z_offset]) {
        if (wave_orient == "width") {
            n_pts = ceil(cw / wave_period * wave_steps);
            step  = cw / n_pts;
            N     = n_pts + 1;

            pts = concat(
                [for (i=[0:n_pts]) [i*step, 0,       0]],
                [for (i=[0:n_pts]) [i*step, 0,       amp*(1-cos(i*step*360/wave_period))]],
                [for (i=[0:n_pts]) [i*step, inner_l, 0]],
                [for (i=[0:n_pts]) [i*step, inner_l, amp*(1-cos(i*step*360/wave_period))]]
            );

            faces = concat(
                [for (i=[0:n_pts-1]) [i,       N+i,     N+i+1,   i+1    ]],
                [for (i=[0:n_pts-1]) [2*N+i+1, 3*N+i+1, 3*N+i,   2*N+i  ]],
                [for (i=[0:n_pts-1]) [i+1,     2*N+i+1, 2*N+i,   i      ]],
                [for (i=[0:n_pts-1]) [N+i,     3*N+i,   3*N+i+1, N+i+1  ]],
                [[0,   2*N,     3*N,     N      ]],
                [[N-1, N+N-1,   3*N+N-1, 2*N+N-1]]
            );
            polyhedron(points=pts, faces=faces, convexity=10);

        } else {
            n_pts = ceil(inner_l / wave_period * wave_steps);
            step  = inner_l / n_pts;
            N     = n_pts + 1;

            pts = concat(
                [for (i=[0:n_pts]) [0,  i*step, 0]],
                [for (i=[0:n_pts]) [0,  i*step, amp*(1-cos(i*step*360/wave_period))]],
                [for (i=[0:n_pts]) [cw, i*step, 0]],
                [for (i=[0:n_pts]) [cw, i*step, amp*(1-cos(i*step*360/wave_period))]]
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
    z0 = floor_thick;
    wh = (wave_height > 0) ? wave_height : int_wall_height;

    for (i = [1 : col_count - 1]) {
        x = wall_thick + col_x_pos(i) - int_wall_thick/2;
        translate([x, wall_thick, z0])
            cube([int_wall_thick, inner_l, int_wall_height]);
    }

    for (col = [0 : col_count - 1]) {
        cw = col_w(col);
        cx = col_x_pos(col);

        if (safe_wave(col)) {
            translate([wall_thick + cx, wall_thick, z0])
                col_wave_fill(cw, wh);
        } else {
            rows = safe_rows(col);
            if (rows > 1) {
                row_h = inner_l / rows;
                for (r = [1 : rows - 1]) {
                    translate([wall_thick + cx,
                               wall_thick + r * row_h - int_wall_thick/2,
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
difference() {
    union() {
        outer_shell();
        external_ribs();
    }
    if (hatch_enable) bottom_hatch();
}
internal_partitions();

// ============================================================
// ECHO SETTINGS
// ============================================================
echo(tray_width=tray_width, tray_length=tray_length,
     wall_height=wall_height, wall_thick=wall_thick, corner_r=corner_r,
     floor_thick=floor_thick, int_wall_height=int_wall_height, int_wall_thick=int_wall_thick,
     col_count=col_count, col_widths=col_widths, col_rows=col_rows, col_wave=col_wave,
     wave_orient=wave_orient, wave_amp=wave_amp, wave_period=wave_period,
     wave_height=wave_height, wave_z_offset=wave_z_offset, wave_steps=wave_steps,
     rib_width=rib_width, rib_depth=rib_depth, rib_gap=rib_gap, rib_angle=rib_angle, rib_taper=rib_taper,
     hatch_enable=hatch_enable, hatch_width=hatch_width, hatch_depth=hatch_depth, hatch_gap=hatch_gap);
