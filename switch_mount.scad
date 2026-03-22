// ============================================================
//  Pedestal Nintendo Switch Mount — 3D Print Replica
//  Fits: Pedestal Bendy TV Stand + Nintendo Switch Dock HAC-007
//  NOT compatible with Switch OLED or Switch 2
//
//  Print settings:
//    Material  : PETG or PLA+
//    Layer     : 0.2 mm
//    Infill    : 40% gyroid, wall loops: 4
//    Orientation: print upright (clips at top, tray at bottom)
//    Supports  : none required
// ============================================================

$fn = 60;

// ── Bar (Pedestal Bendy back cross-bar) ───────────────────────────────────
// Measure your bar before printing — these are the defaults.
// For a round tube set bar_d = bar_h = outer diameter.
bar_d          = 20;   // bar depth front-to-back (mm)
bar_h          = 20;   // bar height up-down (mm)
clip_tol       = 0.5;  // clearance so clip slides on bar smoothly
clip_front_lip = 8;    // front wall extends this far below bar bottom (anti-tip)

// ── Nintendo Switch dock (HAC-007) ────────────────────────────────────────
dock_w         = 173;  // dock width  (mm)
dock_h         = 104;  // dock height (mm)
dock_d         = 54;   // dock depth  (mm)
dock_tol       = 1.0;  // clearance in tray so dock slides in freely

// ── Geometry ──────────────────────────────────────────────────────────────
wall           = 2;    // plate/wall thickness — thin, like original steel
clip_w         = 18;   // X-width of each end clip block
lip_h          = 6;    // front retaining lip height

// ── Tray cutout grid ──────────────────────────────────────────────────────
// The tray face has a grid of rounded-rectangle perforations (aesthetic +
// weight reduction), matching the original product's appearance.
cut_cols       = 4;    // number of columns (X direction)
cut_rows       = 3;    // number of rows    (Y direction)
cut_r          = 4;    // corner radius of each rounded-rect cutout
cut_margin_x   = 12;   // left/right margin from tray edge to cutout area
cut_margin_y   = 5;    // front/back margin from tray edge to cutout area
cut_gap_x      = 10;   // gap between cutouts in X
cut_gap_y      = 6;    // gap between cutouts in Y

// ── Derived ───────────────────────────────────────────────────────────────
total_w      = dock_w + dock_tol;   // total bracket width (inner = dock width)

clip_inner_d = bar_d + clip_tol;    // inner channel: front-to-back
clip_inner_h = bar_h + clip_tol;    // inner channel: up-down
clip_total_d = wall + clip_inner_d + wall;   // clip outer depth (Y)
clip_total_h = clip_front_lip + clip_inner_h + wall; // clip outer height (Z)

// Cutout dimensions (auto-computed from available area)
cut_w = (total_w - 2*cut_margin_x - (cut_cols-1)*cut_gap_x) / cut_cols;
cut_h = (dock_d  - 2*cut_margin_y - (cut_rows-1)*cut_gap_y) / cut_rows;

// ============================================================
//  Module: rounded_rect_2d
//  2-D rounded rectangle (stadium) used for tray perforations.
// ============================================================
module rounded_rect_2d(w, h, r) {
    safe_r = min(r, min(w, h) / 2);
    hull() {
        translate([safe_r,     safe_r    ]) circle(r=safe_r);
        translate([w - safe_r, safe_r    ]) circle(r=safe_r);
        translate([safe_r,     h - safe_r]) circle(r=safe_r);
        translate([w - safe_r, h - safe_r]) circle(r=safe_r);
    }
}

// ============================================================
//  Module: bottom_tray
//
//  Thin horizontal plate on which the dock rests (Z = -wall..0).
//  A grid of rounded-rectangle cutouts runs across the face.
//  These match the distinctive perforated look of the original.
// ============================================================
module bottom_tray() {
    difference() {
        // Solid tray plate
        translate([0, 0, -wall])
            cube([total_w, dock_d, wall]);

        // Cutout grid — linear_extrude through the full plate thickness
        for (col = [0 : cut_cols - 1]) {
            for (row = [0 : cut_rows - 1]) {
                x0 = cut_margin_x + col * (cut_w + cut_gap_x);
                y0 = cut_margin_y + row * (cut_h + cut_gap_y);
                translate([x0, y0, -wall - 0.01])
                    linear_extrude(wall + 0.02)
                        rounded_rect_2d(cut_w, cut_h, cut_r);
            }
        }
    }
}

// ============================================================
//  Module: back_wall
//
//  Thin vertical plate (Y = 0..wall) spanning the full width
//  and dock height. The dock's back face rests against this.
// ============================================================
module back_wall() {
    cube([total_w, wall, dock_h]);
}

// ============================================================
//  Module: front_lip
//
//  Short raised edge along the front-bottom of the tray.
//  Prevents the dock from sliding forward during console use.
// ============================================================
module front_lip() {
    translate([0, dock_d - wall, 0])
        cube([total_w, wall, lip_h]);
}

// ============================================================
//  Module: end_clip
//
//  C-shaped bracket at each end of the mount that hooks over
//  the Pedestal Bendy back bar. Looks like the photo: a solid
//  outer face with an open inner side and open bottom.
//
//  Geometry (local coords, placed at top of back wall):
//    X: 0..clip_w   (inner side at X=clip_w is open, bar passes through)
//    Y: 0..clip_total_d
//    Z: 0..clip_total_h
//
//  Cross-section (Y-Z plane, front-to-back / up-down view):
//
//    clip_total_h ┌──────────────────────┐  ← top wall (wall thick)
//                 │                      │
//                 │   bar sits in here   │  ← inner channel
//                 │   (clip_inner_d ×    │     bar is gravity-held against top wall
//  clip_front_lip │    clip_inner_h)     │
//    ─────────────┼──────────────────────┼─ ← bar bottom face
//                 │  retaining lip (front│
//               0 └──────────────────────┘
//                 Y=0                 Y=clip_total_d
//                (back)              (front)
//
//  Outer face at X=0 is a solid cap (visible in product photos).
//  Inner side at X=clip_w is open (bar passes through both clips).
//  Bottom is open (mount is lowered over bar from above).
// ============================================================
module end_clip() {
    union() {
        // Outer side cap (solid wall at X=0 — the visible "block" end)
        cube([wall, clip_total_d, clip_total_h]);

        // Top wall — spans full clip width and depth, above bar channel
        translate([0, 0, clip_front_lip + clip_inner_h])
            cube([clip_w, clip_total_d, wall]);

        // Back wall of clip (Y=0, continuous with main back wall)
        cube([clip_w, wall, clip_total_h]);

        // Front wall of clip — full height; lower portion (0..clip_front_lip)
        // is the retaining lip that prevents forward tipping under dock weight
        translate([0, clip_total_d - wall, 0])
            cube([clip_w, wall, clip_total_h]);
    }
}

// ============================================================
//  Assembly
//
//  Coordinate convention:
//    X: left → right  (0 … total_w)
//    Y: back → front  (Y=0 = back face, against TV stand bar)
//    Z: bottom → top  (Z=0 = dock resting surface)
//
//  Z layout:
//    -wall  …  0       bottom tray (dock rests at Z=0)
//     0     …  104     back wall + dock occupies this range
//     104   …  top     end clips (hook over bar above dock)
//
//  Bar is at Z ≈ 104 + clip_front_lip … 104 + clip_front_lip + bar_h
// ============================================================
module switch_mount() {
    // Vertical back wall
    back_wall();

    // Horizontal perforated tray (below Z=0)
    bottom_tray();

    // Front retaining lip
    front_lip();

    // Left end clip — outer cap faces X=0 (left side)
    translate([0, 0, dock_h])
        end_clip();

    // Right end clip — mirrored so outer cap faces X=total_w (right side)
    translate([total_w, 0, dock_h])
        mirror([1, 0, 0])
            end_clip();
}

switch_mount();
