#!/usr/bin/env bash
# Render all variants from variants.json using -D CLI overrides.
# Each variant gets a PNG preview and STL export.

SCAD="openscad"
FILE="$(dirname "$0")/tray.scad"
OUT="$(dirname "$0")/output"

render_variant() {
    local name="$1"
    shift
    echo "Rendering $name..."
    $SCAD --render "$@" --camera=100,100,15,65,0,30,550 --imgsize=1200,900 -o "$OUT/${name}.png" "$FILE"
    $SCAD --render "$@" -o "$OUT/${name}.stl" "$FILE"
    echo "  → $name done"
}

render_variant variant1 \
  -D "tray_width=168"   -D "tray_length=126"  -D "wall_height=38"  -D "wall_thick=3" \
  -D "corner_r=7"       -D "floor_thick=2"    -D "int_wall_height=28" -D "int_wall_thick=2" \
  -D "col_count=3"      -D 'col_widths=[1,1.618,1]' -D 'col_rows=[2,1,3]' -D 'col_fins=[false,false,true]' \
  -D 'fin_orient="width"' -D "fin_wave_amp=3.0" -D "fin_period=14" -D "fin_z_offset=8" \
  -D "rib_width=3"      -D "rib_depth=1.5"    -D "rib_gap=2"       -D "rib_angle=0"   -D "rib_taper=1.0" \
  -D "hatch_width=0.8"  -D "hatch_depth=0.5"  -D "hatch_gap=3.5"

render_variant variant2 \
  -D "tray_width=210"   -D "tray_length=84"   -D "wall_height=45"  -D "wall_thick=3.5" \
  -D "corner_r=10"      -D "floor_thick=2.5"  -D "int_wall_height=35" -D "int_wall_thick=2" \
  -D "col_count=4"      -D 'col_widths=[0.618,1,1.618,1]' -D 'col_rows=[1,2,1,2]' -D 'col_fins=[false,false,false,false]' \
  -D 'fin_orient="width"' -D "fin_wave_amp=3.0" -D "fin_period=14" -D "fin_z_offset=5" \
  -D "rib_width=2.5"    -D "rib_depth=1.2"    -D "rib_gap=1.5"     -D "rib_angle=5"   -D "rib_taper=0.8" \
  -D "hatch_width=0.7"  -D "hatch_depth=0.4"  -D "hatch_gap=4"

render_variant variant3 \
  -D "tray_width=252"   -D "tray_length=168"  -D "wall_height=50"  -D "wall_thick=4" \
  -D "corner_r=12"      -D "floor_thick=2.5"  -D "int_wall_height=40" -D "int_wall_thick=2.5" \
  -D "col_count=5"      -D 'col_widths=[1,1.618,2.618,1.618,1]' -D 'col_rows=[3,2,1,2,3]' -D 'col_fins=[false,false,true,false,false]' \
  -D 'fin_orient="width"' -D "fin_wave_amp=3.0" -D "fin_period=14" -D "fin_z_offset=12" \
  -D "rib_width=4"      -D "rib_depth=2"      -D "rib_gap=1"       -D "rib_angle=0"   -D "rib_taper=1.0" \
  -D "hatch_width=1"    -D "hatch_depth=0.6"  -D "hatch_gap=3"

render_variant variant4 \
  -D "tray_width=84"    -D "tray_length=84"   -D "wall_height=30"  -D "wall_thick=2.5" \
  -D "corner_r=6"       -D "floor_thick=2"    -D "int_wall_height=22" -D "int_wall_thick=1.5" \
  -D "col_count=2"      -D 'col_widths=[1,1.618]' -D 'col_rows=[3,2]' -D 'col_fins=[false,false]' \
  -D 'fin_orient="width"' -D "fin_wave_amp=3.0" -D "fin_period=14" -D "fin_z_offset=5" \
  -D "rib_width=2"      -D "rib_depth=1"      -D "rib_gap=2"       -D "rib_angle=3"   -D "rib_taper=0.9" \
  -D "hatch_width=0.6"  -D "hatch_depth=0.4"  -D "hatch_gap=4.5"

render_variant variant5 \
  -D "tray_width=168"   -D "tray_length=210"  -D "wall_height=42"  -D "wall_thick=3" \
  -D "corner_r=9"       -D "floor_thick=2"    -D "int_wall_height=32" -D "int_wall_thick=2" \
  -D "col_count=3"      -D 'col_widths=[1.618,1,0.618]' -D 'col_rows=[1,4,2]' -D 'col_fins=[true,false,false]' \
  -D 'fin_orient="width"' -D "fin_wave_amp=3.0" -D "fin_period=14" -D "fin_z_offset=15" \
  -D "rib_width=3.5"    -D "rib_depth=1.8"    -D "rib_gap=1.2"     -D "rib_angle=0"   -D "rib_taper=1.0" \
  -D "hatch_width=0.9"  -D "hatch_depth=0.5"  -D "hatch_gap=3.2"

# --- Variants 6–10: explore rib_angle and fin_z_offset together ---

# v6: steep lean outward (rib_angle=12), moderate taper, fins with z_offset=10
render_variant variant6 \
  -D "tray_width=168"   -D "tray_length=168"  -D "wall_height=40"  -D "wall_thick=3" \
  -D "corner_r=8"       -D "floor_thick=2"    -D "int_wall_height=30" -D "int_wall_thick=2" \
  -D "col_count=3"      -D 'col_widths=[1,1.618,1]' -D 'col_rows=[2,3,1]' -D 'col_fins=[false,false,true]' \
  -D 'fin_orient="width"' -D "fin_wave_amp=4.0" -D "fin_period=14" -D "fin_z_offset=10" \
  -D "rib_width=3"      -D "rib_depth=1.5"    -D "rib_gap=1.5"     -D "rib_angle=12"  -D "rib_taper=0.75" \
  -D "hatch_width=0.8"  -D "hatch_depth=0.5"  -D "hatch_gap=3.5"

# v7: lean inward (rib_angle=-8), uniform taper, fins z_offset=6
render_variant variant7 \
  -D "tray_width=210"   -D "tray_length=126"  -D "wall_height=45"  -D "wall_thick=3.5" \
  -D "corner_r=10"      -D "floor_thick=2"    -D "int_wall_height=35" -D "int_wall_thick=2" \
  -D "col_count=4"      -D 'col_widths=[1,1.618,1,0.618]' -D 'col_rows=[1,2,3,1]' -D 'col_fins=[false,true,false,false]' \
  -D 'fin_orient="width"' -D "fin_wave_amp=5.0" -D "fin_period=16" -D "fin_z_offset=6" \
  -D "rib_width=3.5"    -D "rib_depth=1.8"    -D "rib_gap=1.2"     -D "rib_angle=-8"  -D "rib_taper=1.0" \
  -D "hatch_width=0.9"  -D "hatch_depth=0.5"  -D "hatch_gap=3.0"

# v8: strong taper (0.3), small angle, large fin z_offset=18
render_variant variant8 \
  -D "tray_width=168"   -D "tray_length=210"  -D "wall_height=50"  -D "wall_thick=3" \
  -D "corner_r=9"       -D "floor_thick=2.5"  -D "int_wall_height=38" -D "int_wall_thick=2" \
  -D "col_count=3"      -D 'col_widths=[1.618,1,1]' -D 'col_rows=[2,1,3]' -D 'col_fins=[true,false,true]' \
  -D 'fin_orient="width"' -D "fin_wave_amp=6.0" -D "fin_period=18" -D "fin_z_offset=18" \
  -D "rib_width=2.5"    -D "rib_depth=1.2"    -D "rib_gap=2.0"     -D "rib_angle=4"   -D "rib_taper=0.30" \
  -D "hatch_width=0.7"  -D "hatch_depth=0.4"  -D "hatch_gap=4.0"

# v9: very narrow ribs, strong lean (rib_angle=15), no fins, z_offset irrelevant
render_variant variant9 \
  -D "tray_width=126"   -D "tray_length=126"  -D "wall_height=35"  -D "wall_thick=2.5" \
  -D "corner_r=6"       -D "floor_thick=2"    -D "int_wall_height=26" -D "int_wall_thick=1.5" \
  -D "col_count=3"      -D 'col_widths=[1,1,1]' -D 'col_rows=[2,2,2]' -D 'col_fins=[false,false,false]' \
  -D 'fin_orient="width"' -D "fin_wave_amp=3.0" -D "fin_period=14" -D "fin_z_offset=5" \
  -D "rib_width=2"      -D "rib_depth=1.2"    -D "rib_gap=1.0"     -D "rib_angle=15"  -D "rib_taper=0.50" \
  -D "hatch_width=0.6"  -D "hatch_depth=0.4"  -D "hatch_gap=4.5"

# v10: wide ribs, no taper, negative lean, fins z_offset=20
render_variant variant10 \
  -D "tray_width=252"   -D "tray_length=210"  -D "wall_height=55"  -D "wall_thick=4" \
  -D "corner_r=12"      -D "floor_thick=2.5"  -D "int_wall_height=44" -D "int_wall_thick=2.5" \
  -D "col_count=4"      -D 'col_widths=[1,1.618,1.618,1]' -D 'col_rows=[3,1,2,3]' -D 'col_fins=[false,true,false,false]' \
  -D 'fin_orient="width"' -D "fin_wave_amp=7.0" -D "fin_period=20" -D "fin_z_offset=20" \
  -D "rib_width=5"      -D "rib_depth=2.5"    -D "rib_gap=0.8"     -D "rib_angle=-10" -D "rib_taper=1.0" \
  -D "hatch_width=1.0"  -D "hatch_depth=0.6"  -D "hatch_gap=2.8"

echo "All variants rendered."
