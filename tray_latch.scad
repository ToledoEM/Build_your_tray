// ============================================================
// TRAY LATCH STRIP — Over-center snap latch for stackable trays
// v0.1.0
// ============================================================
//
// Two parts printed separately, snap together at the pivot:
//
//   Part A (left):  J-hook + strip half + bail arm + pivot lugs
//   Part B (right): J-hook + strip half + pivot socket
//
// Assembly: press Part B pivot socket onto Part A pivot lugs.
//           Stand the bail upright, set hooks over tray rims,
//           push bail down — goes over-center, pulls ~lock_travel mm tight.
//
//  ┌──┐                                              ┌──┐
//  │  │ ← J-hook          bail arm ↕                │  │ ← J-hook
//  └──┴─────────────────[pivot]─────────────────────┴──┘
//         strip half A              strip half B
//
// ============================================================
// All dimensions in mm. Edit values directly.

// --- Overall geometry ---
total_length   = 160;   // tip-to-tip outer length of the latch (hooks included)
strip_width    =  12;   // width of the flat strip (Y)
strip_thick    =   2.5; // thickness of the strip (Z)

// --- J-hooks ---
hook_h_left    =   8;   // depth of left hook curl (how far it reaches over the rim)
hook_h_right   =   8;   // depth of right hook curl
hook_thick     =   2.5; // hook wall thickness
hook_lip       =   3;   // length of horizontal hook lip (grips underside of rim)
hook_r         =   1.5; // inner corner radius of hook bend

// --- Over-center bail ---
bail_width     =  strip_width;  // bail arm width matches strip
bail_thick     =   3;   // bail arm thickness
bail_arm_len   =  18;   // length of bail arm above pivot
lock_travel    =   2;   // mm the latch shortens when bail goes over-center
                        // (eccentric offset on pivot)

// --- Pivot pin ---
pivot_od       =   4;   // pivot cylinder outer diameter
pivot_gap      =   0.3; // clearance between lug and socket (per side)
pivot_len      =  strip_width + 2; // lug spans full strip width + ears

// --- Print clearance ---
snap_gap       =   0.25; // gap for snap fit on pivot socket opening

// ============================================================
// DERIVED
// ============================================================
// Each strip half length = (total_length - hook extents) / 2
// Hook contributes hook_thick to total length on each side.
half_inner = (total_length - 2*hook_thick - pivot_od) / 2 - lock_travel/2;

pivot_r    = pivot_od / 2;
// Eccentric: pivot axis is offset from strip centreline by lock_travel/2
// so rotating bail 180° moves the connection point by lock_travel
ecc        = lock_travel / 2;

resolution = 48;
$fn        = resolution;

// ============================================================
// HELPERS
// ============================================================
module fillet_cube(w, d, h, r) {
    hull() {
        translate([r,   r,   0]) cylinder(r=r, h=h);
        translate([w-r, r,   0]) cylinder(r=r, h=h);
        translate([r,   d-r, 0]) cylinder(r=r, h=h);
        translate([w-r, d-r, 0]) cylinder(r=r, h=h);
    }
}

// ============================================================
// J-HOOK
// Coordinate origin: base of hook where it meets the strip end.
// Hook extends in +X (away from strip), curls in +Z.
// ============================================================
module j_hook(hook_h) {
    r = hook_r;
    wt = hook_thick;
    sw = strip_width;
    lip = hook_lip;

    union() {
        // Vertical shank (rises from strip end)
        translate([0, 0, 0])
            cube([wt, sw, hook_h]);
        // Horizontal lip (grips under tray rim)
        translate([-lip, 0, hook_h - wt])
            cube([wt + lip, sw, wt]);
        // Inner fillet at bend
        translate([wt, 0, hook_h - wt])
        rotate([-90, 0, 0])
            cylinder(r=r, h=sw);
    }
}

// ============================================================
// PIVOT LUGS — two cylindrical stubs that the socket snaps onto.
// Origin at centre of pivot cylinder, strip runs along X.
// The lug pair sits at Y = -1 and Y = strip_width+1 (outside strip faces).
// ============================================================
module pivot_lugs() {
    lug_len = 1.8;   // how far each lug protrudes outward
    for (side = [-1, 1]) {
        translate([0, side * (strip_width/2 + lug_len/2 + 0.1), 0])
        rotate([90, 0, 0])
            cylinder(d=pivot_od - 2*pivot_gap, h=lug_len, center=true);
    }
}

// ============================================================
// PIVOT SOCKET — slot in Part B that accepts the lugs.
// Snap-fit opening on one face.
// ============================================================
module pivot_socket() {
    lug_len = 1.8;
    sock_d  = pivot_od + 2*pivot_gap;   // inner socket diameter
    sock_w  = strip_width + 2*(lug_len + 0.5); // socket total width

    difference() {
        // Socket body block
        translate([-pivot_od, -sock_w/2, -pivot_od])
            cube([pivot_od*2, sock_w, pivot_od*2]);
        // Cylinder bore
        rotate([90, 0, 0])
            cylinder(d=sock_d, h=sock_w + 0.02, center=true);
        // Snap-fit opening slot (bottom face, -Z direction)
        translate([-(sock_d/2 - snap_gap), -sock_w/2 - 0.01, -pivot_od - 0.01])
            cube([sock_d - 2*snap_gap, sock_w + 0.02, pivot_od + snap_gap*2]);
    }
}

// ============================================================
// BAIL ARM
// Flat arm extending in +Z from pivot centre when upright.
// Eccentric mount: arm base is offset by ecc from pivot axis,
// so rotating 180° to flat moves attachment by 2*ecc = lock_travel.
// ============================================================
module bail_arm() {
    bt = bail_thick;
    bw = bail_width;
    // Arm body — upright position (+Z)
    translate([-bt/2, -bw/2, ecc])
        fillet_cube(bt, bw, bail_arm_len - ecc, 1);
    // Base disc at pivot (fills gap between eccentric and bore)
    cylinder(d=pivot_od*1.6, h=ecc + bt/2);
}

// ============================================================
// STRIP HALF — flat rectangular bar
// ============================================================
module strip_half(len) {
    translate([0, -strip_width/2, -strip_thick/2])
        cube([len, strip_width, strip_thick]);
}

// ============================================================
// PART A — left hook + strip + bail + pivot lugs
// Origin at hook base (leftmost point, strip runs in +X).
// ============================================================
module part_a() {
    union() {
        // Left J-hook (hook opens in +Z, faces -X)
        translate([0, -strip_width/2, -strip_thick/2])
            j_hook(hook_h_left);

        // Strip half A (runs from hook to pivot)
        translate([hook_thick, 0, 0])
            strip_half(half_inner);

        // Pivot hub and bail arm at end of strip half A
        translate([hook_thick + half_inner, 0, 0]) {
            // Hub cylinder (part of strip thickness)
            rotate([90, 0, 0])
                cylinder(d=pivot_od*1.4, h=strip_width, center=true);
            // Bail arm (upright when unlocked)
            bail_arm();
            // Pivot lugs
            pivot_lugs();
        }
    }
}

// ============================================================
// PART B — right hook + strip + pivot socket
// Origin at pivot centre, strip runs in +X toward right hook.
// ============================================================
module part_b() {
    union() {
        // Pivot socket (centred at origin)
        pivot_socket();

        // Strip half B (runs from pivot to right hook)
        translate([0, 0, 0])
            strip_half(half_inner);

        // Right J-hook at end of strip half B
        translate([half_inner + hook_thick, -strip_width/2, -strip_thick/2])
        // Mirror: hook opens same way (curls up in +Z)
        mirror([1, 0, 0])
            j_hook(hook_h_right);
    }
}

// ============================================================
// RENDER — parts laid flat for printing, separated by gap
// ============================================================
// Part A — laid flat on XY plane
translate([0, 0, strip_thick/2])
    part_a();

// Part B — laid flat, offset in Y for printing side-by-side
translate([0, strip_width * 2, strip_thick/2])
    part_b();

// ============================================================
// ECHO
// ============================================================
echo("=== TRAY LATCH ===");
echo("total_length=", total_length, "mm tip-to-tip");
echo("strip half inner length=", half_inner, "mm each");
echo("lock_travel=", lock_travel, "mm");
echo("pivot_od=", pivot_od, "mm");
echo("hook_h left=", hook_h_left, " right=", hook_h_right);
