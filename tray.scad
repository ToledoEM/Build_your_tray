// ============================================================
// BUILD TRAY — Parametric Storage Tray
// v0.3.3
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
fin_z_offset = 0;     // mm above floor where wave trough starts; 0 = trough touches floor
fin_steps    = 32;    // points per sine cycle (resolution); reduce for faster preview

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
    // Rib footprint: X in [0, rib_w], Y in [0, rib_d], Z in [0, h]
    // rib_taper: top face narrows symmetrically; rib_angle: top face leans outward (+Y) at top
    // rib_taper clamped to [0.05, 0.95] (unless exactly 1.0) to prevent degenerate geometry
    safe_taper = (rib_taper == 1.0) ? 1.0 : max(0.05, min(0.95, rib_taper));
    top_w  = rib_w * safe_taper;
    dx     = (rib_w - top_w) / 2;          // inset each top-width side
    lean   = max(-rib_d + 0.1, tan(rib_angle) * h);  // clamp so top never goes behind wall face
    // 8 vertices: bottom face (z=0) then top face (z=h, leaned in Y, tapered in X)
    polyhedron(
        points = [
            // bottom (z=0): full width, flush (y=0..rib_d)
            [0,       0,     0],  // 0 front-left-bot
            [rib_w,   0,     0],  // 1 front-right-bot
            [rib_w,   rib_d, 0],  // 2 back-right-bot
            [0,       rib_d, 0],  // 3 back-left-bot
            // top (z=h): tapered width, leaned outward
            [dx,          lean,         h],  // 4 front-left-top
            [rib_w - dx,  lean,         h],  // 5 front-right-top
            [rib_w - dx,  rib_d + lean, h],  // 6 back-right-top
            [dx,          rib_d + lean, h],  // 7 back-left-top
        ],
        faces = [
            [0,1,2,3],    // bottom
            [7,6,5,4],    // top
            [0,4,5,1],    // front
            [1,5,6,2],    // right
            [2,6,7,3],    // back
            [3,7,4,0],    // left
        ],
        convexity = 2
    );
}

// Place one rib at a given perimeter position.
// pos_angle: the outward normal angle (degrees, CCW from +X)
// cx, cy: centre of the corner cylinder (or midpoint of face for flat sides)
// For flat faces, cx/cy is the point on the outer wall surface directly behind the rib.
module _rib_at(wx, wy, normal_ang) {
    translate([wx, wy, 0])
    rotate([0, 0, normal_ang])
    translate([-rib_width/2, 0, 0])
        single_rib(rib_width, rib_depth, wall_height);
}

module external_ribs() {
    pitch = rib_width + rib_gap;

    // Total perimeter split into segments:
    // Perimeter = 2*(straight_x + straight_y) + 4*(pi/2*corner_r)
    // We walk around the perimeter placing ribs at equal pitch,
    // starting at the midpoint of the front face.

    straight_x = tray_width  - 2*corner_r;   // front/back flat span
    straight_y = tray_length - 2*corner_r;   // left/right flat span
    arc_len    = (PI / 2) * corner_r;        // one corner arc length
    perimeter  = 2*(straight_x + straight_y) + 4*arc_len;
    n_total    = floor(perimeter / pitch);
    offset     = (perimeter - n_total * pitch) / 2; // centre ribs on perimeter

    for (k = [0 : n_total - 1]) {
        s = offset + k * pitch + rib_width/2;  // arc-length position of rib centre

        // Walk the perimeter CCW starting at front-left corner tangent (x=corner_r, y=0)
        // Segment order: front, front-right corner, right, back-right corner,
        //                back, back-left corner, left, front-left corner

        // s0..s1: front face (y=0, x from corner_r to tray_width-corner_r), normal = 270°
        s0 = 0; s1 = s0 + straight_x;
        // s1..s2: front-right corner (centre tray_width-corner_r, corner_r), arcs 270→360
        s2 = s1 + arc_len;
        // s2..s3: right face (x=tray_width, y from corner_r to tray_length-corner_r), normal=0°
        s3 = s2 + straight_y;
        // s3..s4: back-right corner (centre tray_width-corner_r, tray_length-corner_r), arcs 0→90
        s4 = s3 + arc_len;
        // s4..s5: back face (y=tray_length, x from tray_width-corner_r to corner_r), normal=90°
        s5 = s4 + straight_x;
        // s5..s6: back-left corner (centre corner_r, tray_length-corner_r), arcs 90→180
        s6 = s5 + arc_len;
        // s6..s7: left face (x=0, y from tray_length-corner_r to corner_r), normal=180°
        s7 = s6 + straight_y;
        // s7..end: front-left corner (centre corner_r, corner_r), arcs 180→270

        if (s >= s0 && s < s1) {
            // Front face
            t = s - s0;
            _rib_at(corner_r + t, -rib_depth, 270);
        } else if (s >= s1 && s < s2) {
            // Front-right corner
            ang = 270 + (s - s1) / arc_len * 90;
            cx = tray_width - corner_r; cy = corner_r;
            _rib_at(cx + corner_r*cos(ang), cy + corner_r*sin(ang), ang);
        } else if (s >= s2 && s < s3) {
            // Right face
            t = s - s2;
            _rib_at(tray_width, corner_r + t, 0);
        } else if (s >= s3 && s < s4) {
            // Back-right corner
            ang = 0 + (s - s3) / arc_len * 90;
            cx = tray_width - corner_r; cy = tray_length - corner_r;
            _rib_at(cx + corner_r*cos(ang), cy + corner_r*sin(ang), ang);
        } else if (s >= s4 && s < s5) {
            // Back face
            t = s - s4;
            _rib_at(tray_width - corner_r - t, tray_length, 90);
        } else if (s >= s5 && s < s6) {
            // Back-left corner
            ang = 90 + (s - s5) / arc_len * 90;
            cx = corner_r; cy = tray_length - corner_r;
            _rib_at(cx + corner_r*cos(ang), cy + corner_r*sin(ang), ang);
        } else if (s >= s6 && s < s7) {
            // Left face
            t = s - s6;
            _rib_at(-rib_depth, tray_length - corner_r - t, 180);
        } else {
            // Front-left corner
            ang = 180 + (s - s7) / arc_len * 90;
            cx = corner_r; cy = corner_r;
            _rib_at(cx + corner_r*cos(ang), cy + corner_r*sin(ang), ang);
        }
    }
}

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
    // Corrugated sheet with wave profile:
    // - Trough touches z=0 (floor surface) — wave rises upward from there
    // - Peak height = 2*amp
    // - fin_z_offset lifts the whole sheet up from the floor (0 = trough touches floor)
    amp  = max(3, min(7, fin_wave_amp));

    // Wave height: z = amp*(1 - cos(angle))
    // At trough (cos=1): z = 0  — touches floor
    // At peak   (cos=-1): z = 2*amp

    translate([0, 0, fin_z_offset]) {
        if (fin_orient == "width") {
            // Wave across X (0..cw), sheet extrudes along Y (0..inner_l)
            // Vertices: A=front-bottom, B=front-top(wavy), C=back-bottom, D=back-top(wavy)
            // Index offsets: A=0, B=N, C=2N, D=3N  (N = n_pts+1)
            n_pts = ceil(cw / fin_period * fin_steps);
            step  = cw / n_pts;
            N     = n_pts + 1;

            pts = concat(
                [for (i=[0:n_pts]) [i*step, 0,       0]],                                             // A
                [for (i=[0:n_pts]) [i*step, 0,       amp*(1-cos(i*step*360/fin_period))]],     // B
                [for (i=[0:n_pts]) [i*step, inner_l, 0]],                                             // C
                [for (i=[0:n_pts]) [i*step, inner_l, amp*(1-cos(i*step*360/fin_period))]]      // D
            );

            // Quad strips — CCW winding viewed from outside
            faces = concat(
                [for (i=[0:n_pts-1]) [i,     N+i,   N+i+1, i+1  ]],  // front (y=0,   -Y normal)
                [for (i=[0:n_pts-1]) [2*N+i+1, 3*N+i+1, 3*N+i, 2*N+i]],  // back  (y=il, +Y normal)
                [for (i=[0:n_pts-1]) [i+1,   2*N+i+1, 2*N+i, i  ]],  // bottom (z=0,  -Z normal)
                [for (i=[0:n_pts-1]) [N+i,   3*N+i, 3*N+i+1, N+i+1]],// top wavy (+Z normal)
                [[0,   2*N,   3*N,   N  ]],   // left cap  (x=0,  -X normal)
                [[N-1, N+N-1, 3*N+N-1, 2*N+N-1]]  // right cap (x=cw, +X normal)
            );
            polyhedron(points=pts, faces=faces, convexity=10);

        } else {
            // Wave across Y (0..inner_l), sheet extrudes along X (0..cw)
            // Vertices: A=left-bottom, B=left-top(wavy), C=right-bottom, D=right-top(wavy)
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
                [for (i=[0:n_pts-1]) [i+1,   N+i+1, N+i,   i    ]],  // left  (x=0,  -X normal)
                [for (i=[0:n_pts-1]) [2*N+i, 3*N+i, 3*N+i+1, 2*N+i+1]],  // right (x=cw, +X normal)
                [for (i=[0:n_pts-1]) [i,     2*N+i, 2*N+i+1, i+1 ]],  // bottom (z=0, -Z normal)
                [for (i=[0:n_pts-1]) [N+i+1, 3*N+i+1, 3*N+i, N+i]],  // top wavy (+Z normal)
                [[0,   N,     3*N,   2*N  ]],  // front cap (y=0,  -Y normal)
                [[N-1, 2*N+N-1, 3*N+N-1, N+N-1]]  // back cap (y=il, +Y normal)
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
// The hatch is a large difference() that creates many faces and can trigger
// the CSG normalization warning in preview mode. Use --render on the CLI.
// Disable hatch_enable to skip it entirely and speed up preview.
difference() {
    union() {
        outer_shell();
        external_ribs();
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
     fin_orient=fin_orient, fin_wave_amp=fin_wave_amp, fin_period=fin_period,
     fin_count=fin_count, fin_height=fin_height, fin_z_offset=fin_z_offset, fin_steps=fin_steps,
     rib_width=rib_width, rib_depth=rib_depth, rib_gap=rib_gap, rib_angle=rib_angle, rib_taper=rib_taper,
     hatch_enable=hatch_enable, hatch_width=hatch_width, hatch_depth=hatch_depth, hatch_gap=hatch_gap);
