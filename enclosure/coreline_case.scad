/*
 * Coreline enclosure, parametric OpenSCAD source.
 * Units: mm. The LCD/Pico/expander stack sits above the AA holder; GPS and DHT22 sit beside it.
 * Verify the actual DHT22 breakout size and all component clearances before printing.
 *
 * Set part to "print" for both printable pieces, "base", "lid", or "preview".
 */

part = "print";

// The LCD/Pico/expander stack sits above the AA holder. The GPS and DHT22 sit beside it.
case_x = 140;
case_y = 66;
base_h = 40;
wall = 2.4;
floor = 2.4;
lid_t = 3;
skirt_depth = 5;
fit_clearance = 0.35;

// Waveshare Pico-LCD-1.8: board 52 x 34.5 mm, active display 35.04 x 28.03 mm.
// This opening gives about 1 mm clearance around the active display area.
lcd_window_x = 37;
lcd_window_y = 30;
// LCD/Pico/pin row is rotated 90 degrees clockwise on the expander PCB.
// The LCD's right edge extends about 1 mm past the expander board.
lcd_pos_x = 58.5;
lcd_pos_y = 6.4;
lcd_board_x = 52;
lcd_board_y = 34.5;
lcd_mount_x = lcd_board_y;
lcd_mount_y = lcd_board_x;
lcd_window_rot_x = lcd_window_y;
lcd_window_rot_y = lcd_window_x;
lcd_window_pos_x = lcd_pos_x + (lcd_mount_x - lcd_window_rot_x) / 2;
lcd_window_pos_y = lcd_pos_y + (lcd_mount_y - lcd_window_rot_y) / 2;
// Waveshare Pico-To-HAT outline is 85 x 60 mm. After the 90-degree turn,
// the connector area, Pico, and LCD sit side by side across the board.
expander_board_x = 85;
expander_board_y = 60;
expander_board_pos_x = 7;
expander_board_pos_y = 2.4;
// After the 90-degree turn, the header, Pico, and LCD run left to right.
// Raise only the small lid area above the extension-pin connector row.
connector_raise_x = 26.5;
connector_raise_y = 6.4;
connector_raise_width = 11;
connector_raise_length = 52;
connector_raise_height = 5;
connector_raise_wall = 2.4;
connector_raise_roof = 2.4;
// BerryBase NEO-6M: PCB 36 x 26 x 5 mm, ceramic antenna 25 x 25 x 9 mm.
// Center a 27 mm aperture on the antenna, leaving 1 mm clearance per side.
gps_board_x = 36;
gps_board_y = 26;
gps_board_pos_x = 96;
gps_board_pos_y = 19;
gps_window_x = 27;
gps_window_y = 27;
gps_pos_x = gps_board_pos_x + (gps_board_x - gps_window_x) / 2;
gps_pos_y = gps_board_pos_y + (gps_board_y - gps_window_y) / 2;

// COMF BH-331-3A three-AA holder, approx. 58 x 48 x 17 mm per manufacturer
// drawing. Leave a little clearance around the holder and cable exit.
battery_holder_x = 58;
battery_holder_y = 48;
battery_holder_pos_x = 12;
battery_holder_pos_y = 8;

// The BerryBase DHT22 breakout has no published PCB dimensions. These are
// adjustable placeholder dimensions for the vertical wall mount; measure the
// actual board and adjust before printing.
dht_board_length = 27; // along the right wall
dht_board_height = 19; // vertical above the floor
dht_board_thickness = 5;
dht_board_pos_y = 20;
dht_board_pos_z = 12;

// Side ventilation for the BerryBase DHT22 breakout. Face its sensor grille
// toward the slots; the adjustable wall mount dimensions below are provisional.
dht_vent_length = 24;
dht_vent_height = 1.5;
dht_vent_count = 6;
dht_vent_y = dht_board_pos_y + 1.5;
dht_vent_z = dht_board_pos_z + 2;
dht_vent_spacing = 2.2;

// Lid screws and matching pilot holes in the base bosses.
screw_clearance = 3.2;
screw_pilot = 2.6; // suitable for M3 self-tapping screws in printed plastic
boss_radius = 4.2;
screw_inset = 6;
tie_slot_length = 6;
tie_slot_width = 2.2;

// Battery snap features: PETG recommended for the flexible arms.
battery_clip_thickness = 1.2;
battery_clip_width = 9;
battery_clip_height = 17;
battery_clip_hook = 2.5;

module battery_snap_x(x, y, side) {
    beam_x = side < 0 ? x - battery_clip_thickness - 0.8 : x + battery_holder_x - 0.4;
    hook_x = side < 0 ? beam_x : beam_x - battery_clip_hook + battery_clip_thickness;
    union() {
        translate([beam_x, y, floor])
            cube([battery_clip_thickness, battery_clip_width, battery_clip_height]);
        // Angled lead-in followed by an inward ledge that clicks over the rim.
        hull() {
            translate([hook_x, y, floor + 14.5])
                cube([battery_clip_hook, battery_clip_width, 0.5]);
            translate([beam_x, y, floor + 16.5])
                cube([battery_clip_thickness, battery_clip_width, 0.5]);
        }
    }
}

module battery_snap_y(x, y, side) {
    beam_y = side < 0 ? y - battery_clip_thickness - 0.8 : y + battery_holder_y - 0.4;
    hook_y = side < 0 ? beam_y : beam_y - battery_clip_hook + battery_clip_thickness;
    union() {
        translate([x, beam_y, floor])
            cube([battery_clip_width, battery_clip_thickness, battery_clip_height]);
        hull() {
            translate([x, hook_y, floor + 14.5])
                cube([battery_clip_width, battery_clip_hook, 0.5]);
            translate([x, beam_y, floor + 16.5])
                cube([battery_clip_width, battery_clip_thickness, 0.5]);
        }
    }
}

module expander_supports() {
    support_z = 20.4;
    support_height = support_z - floor;
    // Four corner pads carry the full 85 x 60 mm expander PCB above the AA
    // holder. Small corner clips retain it while keeping most GPIO edges open.
    for (x = [expander_board_pos_x, expander_board_pos_x + expander_board_x - 2]) {
        for (y = [expander_board_pos_y, expander_board_pos_y + expander_board_y - 2.5]) {
            translate([x, y, floor]) cube([2, 2.5, support_height]);
        }
    }
}

module expander_board_clips() {
    // Four low clips retain the 85 x 60 mm Pico-To-HAT PCB at its corners.
    // Board outline dimensions are published by Waveshare distributors.
    support_z = 20.4;
    clip_t = 1.2;
    clip_w = 6;
    clip_h = 2.8;
    hook_overlap = 1.2;
    for (x = [expander_board_pos_x - clip_t,
              expander_board_pos_x + expander_board_x - 0.2]) {
        for (y = [expander_board_pos_y + 4,
                  expander_board_pos_y + expander_board_y - clip_w - 4]) {
            translate([x, y, support_z])
                cube([clip_t, clip_w, clip_h]);
            translate([x < lcd_pos_x ? x + clip_t - 0.1 : x - hook_overlap + 0.1,
                       y,
                       support_z + clip_h - clip_t])
                cube([hook_overlap, clip_w, clip_t]);
        }
    }
}

module dht22_mount() {
    // Adjustable shelf and two end retainers for the board against the vented
    // right wall. The sensor grille faces the wall slots.
    mount_x = case_x - wall - dht_board_thickness;
    translate([mount_x, dht_board_pos_y - 1, dht_board_pos_z - 2])
        cube([dht_board_thickness, dht_board_length + 2, 2]);
    for (y = [dht_board_pos_y - 1, dht_board_pos_y + dht_board_length - 1]) {
        translate([mount_x, y, dht_board_pos_z - 2])
            cube([dht_board_thickness, 2, dht_board_height + 3]);
        translate([mount_x, y, dht_board_pos_z + dht_board_height])
            cube([dht_board_thickness, 3, 1.5]);
    }
}

module tie_slot(x, y) {
    translate([x, y, -0.1]) cube([tie_slot_length, tie_slot_width, floor + 0.2]);
}

module screw_positions() {
    for (x = [screw_inset, case_x - screw_inset]) {
        for (y = [screw_inset, case_y - screw_inset]) {
            translate([x, y, 0]) children();
        }
    }
}

module base() {
    difference() {
        union() {
            // Open-top shell.
            difference() {
                cube([case_x, case_y, base_h]);
                translate([wall, wall, floor])
                    cube([case_x - 2 * wall, case_y - 2 * wall, base_h]);
            }

            // Screw bosses sit in the four inside corners.
            screw_positions()
                translate([0, 0, floor]) cylinder(h = base_h - floor, r = boss_radius, $fn = 32);

            // Retaining clips for the AA holder and rails for the removable
            // LCD/Pico stack above it.
            battery_snap_x(battery_holder_pos_x, battery_holder_pos_y + (battery_holder_y - battery_clip_width) / 2, -1);
            battery_snap_x(battery_holder_pos_x, battery_holder_pos_y + (battery_holder_y - battery_clip_width) / 2, 1);
            battery_snap_y(battery_holder_pos_x + (battery_holder_x - battery_clip_width) / 2, battery_holder_pos_y, -1);
            battery_snap_y(battery_holder_pos_x + (battery_holder_x - battery_clip_width) / 2, battery_holder_pos_y, 1);
            expander_supports();
            expander_board_clips();
            dht22_mount();
        }

        // Pilot holes through the bosses.
        screw_positions()
            translate([0, 0, -0.1]) cylinder(h = base_h + 0.2, d = screw_pilot, $fn = 24);

        // Flexible cable-tie slots retain the GPS board. The LCD/Pico stack
        // rests on the raised rails above the battery holder.
        // Two cable ties retain the BerryBase NEO-6M PCB (36 x 26 mm).
        tie_slot(gps_board_pos_x - 1, gps_board_pos_y - 2);
        tie_slot(gps_board_pos_x + gps_board_x - tie_slot_length + 1,
                 gps_board_pos_y - 2);
        tie_slot(gps_board_pos_x - 1, gps_board_pos_y + gps_board_y + 1);
        tie_slot(gps_board_pos_x + gps_board_x - tie_slot_length + 1,
                 gps_board_pos_y + gps_board_y + 1);

        // Vent slots through the right-hand side wall for the DHT22.
        for (i = [0 : dht_vent_count - 1]) {
            translate([case_x - wall - 0.1,
                       dht_vent_y,
                       dht_vent_z + i * dht_vent_spacing])
                cube([wall + 0.2, dht_vent_length, dht_vent_height]);
        }
    }
}

module lid() {
    difference() {
        union() {
            cube([case_x, case_y, lid_t]);

            // Low raised strip over the Pico-To-HAT extension-pin connectors.
            // Its top is 5 mm above the regular lid surface.
            translate([connector_raise_x, connector_raise_y, lid_t])
                cube([connector_raise_width, connector_raise_length, connector_raise_height]);

            // Short locating lips fit just inside the base rim. They stop short of
            // the corner bosses so the lid screws remain accessible.
            translate([wall + fit_clearance, wall + fit_clearance, -skirt_depth])
                cube([case_x - 2 * (wall + fit_clearance), 1.6, skirt_depth]);
            translate([wall + fit_clearance, case_y - wall - fit_clearance - 1.6, -skirt_depth])
                cube([case_x - 2 * (wall + fit_clearance), 1.6, skirt_depth]);
            translate([wall + fit_clearance, wall + 10, -skirt_depth])
                cube([1.6, case_y - 2 * (wall + 10), skirt_depth]);
            translate([case_x - wall - fit_clearance - 1.6, wall + 10, -skirt_depth])
                cube([1.6, case_y - 2 * (wall + 10), skirt_depth]);
        }

        // Open the underside of the raised section for the connector bodies.
        translate([connector_raise_x + connector_raise_wall,
                   connector_raise_y + connector_raise_wall,
                   -0.1])
            cube([connector_raise_width - 2 * connector_raise_wall,
                  connector_raise_length - 2 * connector_raise_wall,
                  lid_t + connector_raise_height - connector_raise_roof + 0.1]);

        // Rotated LCD aperture and GPS antenna aperture.
        translate([lcd_window_pos_x, lcd_window_pos_y, -0.1])
            cube([lcd_window_rot_x, lcd_window_rot_y, lid_t + 0.2]);
        translate([gps_pos_x, gps_pos_y, -0.1])
            cube([gps_window_x, gps_window_y, lid_t + 0.2]);

        // M3 clearance holes aligned with the base bosses.
        screw_positions()
            translate([0, 0, -0.1]) cylinder(h = lid_t + 0.2, d = screw_clearance, $fn = 24);
    }

}

if (part == "base") {
    base();
} else if (part == "lid") {
    lid();
} else if (part == "preview") {
    color("dimgray") base();
    translate([0, 0, base_h]) color("silver") lid();
} else {
    // Both pieces share a flat z=0 contact plane and have a small gap. The
    // 140 x 137 mm layout fits a Bambu Lab A1 mini's nominal 180 x 180 mm bed.
    base();
    // Keep the lid upright so its raised connector strip stays above the plate.
    // Its locating lips reach z=0 and place it beside the base.
    translate([0, case_y + 5, skirt_depth]) lid();
}
