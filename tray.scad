// ============================================================
// BUILD TRAY — Parametric Storage Tray
// v0.3.0
// ============================================================
// All dimensions in mm. No sliders — edit values directly.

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
// col_count   : number of vertical columns
// col_widths  : relative width of each column (golden-ratio inspired)
//               must match col_count entries, or leave as [] for equal widths
// col_rows    : number of horizontal subdivisions per column
//               must match col_count entries
// col_fins    : per-column bool — true = fill column with vertical fins instead of rows
//               e.g. [false, false, true] = third column gets fins
col_count  = 3;
col_widths = [1, 1.618, 1];
col_rows   = [2, 3, 1];
col_fins   = [false, false, true];

// --- Fin parameters (for fin columns) ---
fin_orient   = "width";   // "width" = waves fit across column width (matches demo), "length" = across length
fin_wave_amp = 3.0;   // sine wave amplitude in mm (3–7 recommended)
fin_period   = 14;    // sine wave period in mm — same regardless of column size
fin_count    = 4;     // number of sine walls placed across the opposite dimension
fin_height   = 0;     // wall height in mm; 0 = use int_wall_height
fin_z_offset = 5;     // distance from floor before corrugations start (mm); 0 = start at floor
fin_steps    = 32;    // points per sine cycle (resolution); reduce for faster preview

// --- External rib texture ---
rib_width   = 3.0;   // width of each rib protrusion
rib_depth   = 1.5;   // how far ribs protrude from wall face
rib_gap     = 1.5;   // gap between ribs
rib_angle   = 0;     // lean angle from vertical in degrees (0 = straight; positive = lean outward at top)
rib_taper   = 1.0;   // top-width / bottom-width ratio (1 = uniform; <1 = narrower at top)

// --- Bottom hatch texture (outside face of floor) ---
hatch_width = 0.8;   // groove width
hatch_depth = 0.5;   // groove depth
hatch_gap   = 3.5;   // spacing between grooves

// ============================================================
// DERIVED VALUES
// ============================================================
inner_w     = tray_width  - 2 * wall_thick;
inner_l     = tray_length - 2 * wall_thick;

PHI = 1.6180339887;

// --- Resolution ---
// Lower = faster preview, higher = smoother print
// Affects cylinders (corners, ribs) and sine fins
resolution = 32;  // try 16 for fast preview, 64 for final render
$fn = resolution;

// ============================================================
// HELPERS
// ============================================================

// Rounded rectangular prism — hull of 4 corner cylinders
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
// OUTER SHELL — rounded walls, uniform thickness
// ============================================================
module outer_shell() {
    difference() {
        // Outer solid with rounded corners
        rounded_box(tray_width, tray_length, wall_height, corner_r);
        // Hollow out the interior — leave floor_thick at bottom
        translate([wall_thick, wall_thick, floor_thick])
            cube([inner_w, inner_l, wall_height]);
    }
}

// ============================================================
// EXTERNAL RIB TEXTURE — added to outside of walls, continuous at corners
// rib_angle : lean from vertical (degrees); 0 = straight up
// rib_taper : top-width / bottom-width ratio; 1 = uniform
// ============================================================

// Single rib as a linear_extrude trapezoid profile, leaning by rib_angle.
// Profile lies in the XZ plane; extrude direction is Y.
// rib_w  = base width (X), rib_d = depth (Y protrusion), h = full height (Z).
// The lean offset at the top = tan(rib_angle) * h (in Y depth direction).
module single_rib(rib_w, rib_d, h) {
    top_w  = rib_w * rib_taper;
    lean   = tan(rib_angle) * h;   // lateral Y lean at top relative to base
    // Profile in XY (then extruded along Z via rotate trick):
    // bottom: [0,0] to [rib_w, 0]
    // top:    [-(rib_w-top_w)/2 + lean, h] to [rib_w+(rib_w-top_w)/2 + lean, h]  — centred + leaned
    bx0 = 0;
    bx1 = rib_w;
    tx0 = (rib_w - top_w)/2 + lean;
    tx1 = tx0 + top_w;
    // Build as polyhedron: base rect + tapered/leaning top
    // Simpler: use linear_extrude with twist=0 and scale for taper, plus shear via multmatrix for lean
    multmatrix([
        [1, 0, lean/h, 0],
        [0, 1, 0,      0],
        [0, 0, 1,      0],
        [0, 0, 0,      1]
    ])
    linear_extrude(h, scale=[rib_taper, 1], convexity=4)
        square([rib_w, rib_d]);
}

module external_ribs() {
    pitch = rib_width + rib_gap;
    n_front_back = floor((tray_width  - 2*corner_r) / pitch);
    n_left_right = floor((tray_length - 2*corner_r) / pitch);

    // --- Straight face ribs ---

    // Front (y=0) and back (y=tray_length) faces
    for (side = [0:1]) {
        mirror_y = side == 0 ? 0 : 1;
        for (i = [0 : n_front_back - 1]) {
            x = corner_r + i * pitch + (tray_width - 2*corner_r - n_front_back*pitch) / 2;
            translate([x, side == 0 ? -rib_depth : tray_length, 0])
            mirror([0, mirror_y, 0])
                single_rib(rib_width, rib_depth, wall_height);
        }
    }

    // Left (x=0) and right (x=tray_width) faces
    for (side = [0:1]) {
        for (i = [0 : n_left_right - 1]) {
            y = corner_r + i * pitch + (tray_length - 2*corner_r - n_left_right*pitch) / 2;
            translate([side == 0 ? -rib_depth : tray_width, y, 0])
            rotate([0, 0, side == 0 ? 90 : -90])
            translate([0, -rib_depth, 0])
                single_rib(rib_width, rib_depth, wall_height);
        }
    }

    // --- Corner arc ribs (wrap around each rounded corner cylinder) ---
    // Arc length of one corner = pi/2 * corner_r
    // We place ribs evenly spaced along each 90° arc.
    arc_len   = (PI / 2) * corner_r;
    n_corner  = floor(arc_len / pitch);
    // Corner cylinder centres (same as rounded_box)
    corners = [
        [corner_r,              corner_r,              0],   // front-left,  arc 180..270
        [tray_width - corner_r, corner_r,              90],  // front-right, arc 270..360
        [corner_r,              tray_length - corner_r, 90], // back-left,   arc 90..180
        [tray_width - corner_r, tray_length - corner_r, 0],  // back-right,  arc 0..90
    ];
    arc_starts = [180, 270, 90, 0];

    if (n_corner > 0) {
        for (c = [0:3]) {
            cx  = corners[c][0];
            cy  = corners[c][1];
            a0  = arc_starts[c];
            for (i = [0 : n_corner - 1]) {
                // Centre rib i angularly on the arc
                ang = a0 + (90 / n_corner) * (i + 0.5);
                // Rib sits flush on outer surface of corner cylinder
                r_out = corner_r + rib_depth;
                translate([cx + r_out * cos(ang), cy + r_out * sin(ang), 0])
                rotate([0, 0, ang + 90])          // face rib outward
                translate([-rib_width/2, -rib_depth, 0])
                    single_rib(rib_width, rib_depth, wall_height);
            }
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

    // Cut grooves into bottom face (z=0 to hatch_depth)
    intersection() {
        // Clip to tray footprint
        cube([tray_width, tray_length, hatch_depth + 0.01]);

        union() {
            // 45 degree grooves
            translate([cx, cy, -0.01])
            rotate([0, 0, 45])
            for (i = [-n : n]) {
                translate([i * pitch - hatch_width/2, -diag, 0])
                    cube([hatch_width, diag*2, hatch_depth + 0.02]);
            }
            // -45 degree grooves
            translate([cx, cy, -0.01])
            rotate([0, 0, -45])
            for (i = [-n : n]) {
                translate([i * pitch - hatch_width/2, -diag, 0])
                    cube([hatch_width, diag*2, hatch_depth + 0.02]);
            }
        }
    }
}

// ============================================================
// FINS — single sinusoidal surface filling a column
//
// The surface is one continuous sheet:
//   - It spans the full column LENGTH (Y axis)
//   - The wave oscillates across the column WIDTH (X axis)
//   - fin_orient "length" : wave period fits column length (Y), sheet is one ridge per col
//   - fin_orient "width"  : wave period fits column width  (X) — matches demo image
//
// The profile is: X = amp + amp*sin(i * 360 / fin_n_waves)  for i in [0..total_pts]
// extruded to height fh along Z
// ============================================================
module col_fins_fill(cw, fh) {
    // Corrugated sheet — cos-based so wave starts and ends at zero (clean seam)
    // Profile in XY: X=position along wave, Y=height (0=trough, 2*amp=peak)
    // Back face at Y=-1 (thin backing)
    // rotate([90,0,0]) + translate lifts sheet to sit flat at z=0
    // fin_z_offset: raise the sheet above the floor by this amount
    amp  = max(3, min(7, fin_wave_amp));
    eff_fh = fh - fin_z_offset;
    back = 1.0;  // backing thickness (mm)

    translate([0, 0, fin_z_offset]) {
        if (fin_orient == "width") {
            // Wave across X (column width=cw), sheet spans Y (inner_l)
            n_pts   = ceil(cw / fin_period * fin_steps);
            step    = cw / n_pts;
            pts_top = [for (i=[0:n_pts]) [i*step, amp*(1 - cos(i*step*360/fin_period))]];
            pts_bot = [[cw, -back], [0, -back]];
            translate([0, 0, 2*amp + back])
            rotate([90, 0, 0])
            translate([0, 0, -inner_l])
            linear_extrude(inner_l, convexity=10)
                polygon(concat(pts_top, pts_bot));
        } else {
            // Wave across Y (column length=inner_l), sheet spans X (cw)
            n_pts   = ceil(inner_l / fin_period * fin_steps);
            step    = inner_l / n_pts;
            pts_top = [for (i=[0:n_pts]) [i*step, amp*(1 - cos(i*step*360/fin_period))]];
            pts_bot = [[inner_l, -back], [0, -back]];
            translate([cw, 0, 0])
            rotate([0, 0, 90])
            translate([0, 0, 2*amp + back])
            rotate([90, 0, 0])
            translate([0, 0, -cw])
            linear_extrude(cw, convexity=10)
                polygon(concat(pts_top, pts_bot));
        }
    }
}

// ============================================================
// INTERNAL PARTITIONS
// ============================================================
module internal_partitions() {
    z0 = floor_thick;
    fh = (fin_height > 0) ? fin_height : int_wall_height;

    // Vertical dividers between columns
    for (i = [1 : col_count - 1]) {
        x = wall_thick + col_x_pos(i) - int_wall_thick/2;
        translate([x, wall_thick, z0])
            cube([int_wall_thick, inner_l, int_wall_height]);
    }

    // Per-column: fins or horizontal rows
    for (col = [0 : col_count - 1]) {
        cw = col_w(col);
        cx = col_x_pos(col);

        if (safe_fins(col)) {
            // Fill column with vertical fins
            translate([wall_thick + cx, wall_thick, z0])
                col_fins_fill(cw, fh);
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
    // Cut hatch into outside bottom face
    bottom_hatch();
}
internal_partitions();

// ============================================================
// ECHO SETTINGS (captured by --export-format echo CLI flag)
// ============================================================
echo(tray_width=tray_width, tray_length=tray_length,
     wall_height=wall_height, wall_thick=wall_thick, corner_r=corner_r,
     floor_thick=floor_thick, int_wall_height=int_wall_height, int_wall_thick=int_wall_thick,
     col_count=col_count, col_widths=col_widths, col_rows=col_rows, col_fins=col_fins,
     fin_orient=fin_orient, fin_wave_amp=fin_wave_amp, fin_period=fin_period,
     fin_count=fin_count, fin_height=fin_height, fin_z_offset=fin_z_offset, fin_steps=fin_steps,
     rib_width=rib_width, rib_depth=rib_depth, rib_gap=rib_gap, rib_angle=rib_angle, rib_taper=rib_taper,
     hatch_width=hatch_width, hatch_depth=hatch_depth, hatch_gap=hatch_gap);
