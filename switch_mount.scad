// ============================================================
//  Pedestal Nintendo Switch Mount — 3D Print Replica
//  Fits: Pedestal Bendy TV Stand + Nintendo Switch Dock HAC-007
//  NOT compatible with Switch OLED or Switch 2
//
//  Print settings:
//    Material  : PETG or PLA+ (rigidity + slight flex for clip)
//    Layer     : 0.2 mm
//    Infill    : 40% gyroid
//    Wall loops: 4
//    Orientation: print upright (clip at top, cradle at bottom)
//    Supports  : none required
// ============================================================

$fn = 40;

// ── Bar clip — measure your Pedestal Bendy back bar ──────────────────────────
// The back bar of the Pedestal Bendy stand runs horizontally (X axis).
// This clip hooks over it from above.  Adjust bar_d and bar_h to your bar.
// For a round tube, set bar_d = bar_h = outer diameter.
bar_d          = 20;   // bar depth  (front-to-back, mm) — default 20 mm square
bar_h          = 20;   // bar height (up-down, mm)       — default 20 mm square
clip_tol       = 0.5;  // clearance so clip slides onto bar smoothly
clip_front_lip = 8;    // how far the front wall extends below the bar bottom edge;
                       // acts as a lever stop that resists forward tipping under load

// ── Nintendo Switch dock (HAC-007) ───────────────────────────────────────────
dock_w         = 173;  // dock width  (mm)
dock_h         = 104;  // dock height (mm)
dock_d         = 54;   // dock depth  (mm)
dock_tol       = 1.0;  // clearance in dock pocket so dock drops in easily

// ── Structural ───────────────────────────────────────────────────────────────
wall           = 3;    // general wall/shell thickness (mm)
rail_h         = 25;   // side-rail height — kept below the ~45 mm left USB-A port
lip_h          = 5;    // front retaining lip height — stops dock sliding forward

// ── Rear cable-access cutout ─────────────────────────────────────────────────
// Exposes the HDMI OUT + AC ADAPTER door area on the back of the dock.
back_cutout_w  = 90;   // cutout width  (centred horizontally)
back_cutout_h  = 40;   // cutout height (measured from bottom of back plate)

// ── Derived ──────────────────────────────────────────────────────────────────
total_w     = dock_w + dock_tol + 2*wall;  // overall bracket width
                                           // inner pocket = dock_w + dock_tol

clip_inner_d = bar_d + clip_tol;           // inner channel depth (Y, front-to-back)
clip_inner_h = bar_h + clip_tol;           // inner channel height (Z, up-down)
clip_total_d = wall + clip_inner_d + wall; // clip outer depth
clip_total_h = clip_front_lip + clip_inner_h + wall; // clip outer height:
                                           //   front_lip + bar + top_wall

plate_h = dock_h;  // back plate spans the full dock height

// ============================================================
//  Module: bar_clip
//
//  C-shaped hook that hangs over the Pedestal Bendy back bar.
//  Open at the bottom (bar enters from below as mount is lowered).
//  Open on left and right (bar passes all the way through).
//
//  Side-view cross-section (Y = depth, Z = height):
//
//    Z↑
//       ┌──────────────────────┐  ← top wall (wall thick)
//       │                      │
//       │   bar rests here     │  ← inner channel (clip_inner_d × clip_inner_h)
//       │                      │     bar is pressed against the top wall by gravity
//  ─────┼──────────────────────┼─────  ← bar bottom face
//       │                      │
//       │  front retaining lip │
//       │  (clip_front_lip tall)│   ← front wall continues below the bar
//       │                      │     preventing the bracket from tipping forward
//       └──────────────────────┘
//       Y=0                  Y=clip_total_d
//      (back)                (front)
//
//  Installation: lower the bracket onto the bar from above.
// ============================================================
module bar_clip() {
    union() {
        // Top wall — spans full width and depth
        translate([0, 0, clip_front_lip + clip_inner_h])
            cube([total_w, clip_total_d, wall]);

        // Back wall — full height
        cube([total_w, wall, clip_total_h]);

        // Front wall — full height; the lower portion (0..clip_front_lip)
        // forms the retaining lip that stops the bracket from tipping forward
        translate([0, clip_total_d - wall, 0])
            cube([total_w, wall, clip_total_h]);
    }
    // Note: no left/right caps — the bar passes through both sides freely
}

// ============================================================
//  Module: back_plate
//
//  Vertical flat plate that forms the spine of the bracket.
//  Connects the bar clip (top) to the dock cradle (bottom).
//  A rectangular cutout provides access to the dock's rear cable ports.
//
//  The cutout is centred horizontally and positioned at the lower
//  portion of the plate, covering the HDMI OUT + AC ADAPTER door area.
// ============================================================
module back_plate() {
    difference() {
        cube([total_w, wall, plate_h]);

        // Cable-access cutout (HDMI + USB-C power ports on dock rear face)
        translate([(total_w - back_cutout_w) / 2, -0.01, wall])
            cube([back_cutout_w, wall + 0.02, back_cutout_h]);
    }
}

// ============================================================
//  Module: dock_cradle
//
//  Pocket that the dock drops into from the top.
//  Open at the top (dock inserts from above) and at the front (Switch
//  console inserts from the front of the dock unobstructed).
//
//  Components:
//    • Bottom shelf  — bears the dock's weight
//    • Left rail     — guides dock, stays below the ~45 mm USB-A port
//    • Right rail    — guides dock
//    • Front lip     — small lip that stops dock sliding forward during
//                      Switch insertion/removal
//
//  Inner pocket dimensions:
//    Width (X) : dock_w + dock_tol  (rails define left/right bounds)
//    Depth (Y) : dock_d + dock_tol  (back plate front face to front lip)
//    Height (Z): open (dock drops in from top; rails provide lateral guidance)
//
//  Coordinate origin: back-bottom-left corner of bottom shelf.
// ============================================================
module dock_cradle() {
    // Total depth: back-plate join + dock pocket + front lip
    cradle_d = wall + dock_d + dock_tol + wall;

    union() {
        // Bottom shelf — full width × full depth
        cube([total_w, cradle_d, wall]);

        // Left side rail
        translate([0, 0, wall])
            cube([wall, cradle_d, rail_h]);

        // Right side rail
        translate([total_w - wall, 0, wall])
            cube([wall, cradle_d, rail_h]);

        // Front retaining lip (bottom front edge only)
        translate([0, cradle_d - wall, wall])
            cube([total_w, wall, lip_h]);
    }
}

// ============================================================
//  Assembly
//
//  Coordinate convention:
//    X: left → right  (0 … total_w)
//    Y: back → front  (0 = back face of assembly)
//    Z: bottom → top  (0 = dock resting surface / top of bottom shelf)
//
//  Z layout:
//    -wall       bottom of shelf
//     0          dock bottom resting surface (top of shelf)
//     0..104     dock occupies this range inside cradle
//     0..104     back plate spans this range (dock_h = plate_h)
//     104..top   bar clip (above back plate)
// ============================================================

// Back plate (spine)
back_plate();

// Dock cradle — shelf below Z=0; dock rests at Z=0
translate([0, 0, -wall])
    dock_cradle();

// Bar clip — sits on top of the back plate
translate([0, 0, plate_h])
    bar_clip();
