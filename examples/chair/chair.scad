// ==================================================================
// MACHINE DESIGN INTELLIGENCE ENGINE (MDIE) - PARAMETRIC FRAME CAD
// Model: MDIE Frame Design
// Material: AISI 1018 Steel Tubing (Sy = 370.0 MPa)
// ==================================================================
$fn = 36;

// Global Dimensions (mm)
seat_h      = 450.0;
seat_w      = 480.0;
seat_d      = 460.0;
seat_thick  = 22.0;

leg_d       = 28.0;
leg_splay   = 3.5;
stretcher_h = 150.0;
stretcher_d = 19.0;

arm_h       = 210.0;
arm_len     = 320.0;
arm_w       = 45.0;
arm_thick   = 18.0;
arm_tube_d  = 22.0;
arm_over    = 60.0;
arm_brk_t   = 12.0;
arm_brk_h   = 11.0;
arm_post_yf = 110.0;
arm_post_yr = -153.3;
arm_pad_cy  = 10.0;
arm_brace   = true;

back_h      = 420.0;
back_angle  = 98.0;

// Assembly & Exploded View Controls
explode_distance = 0.0; // Change to e.g. 50.0 for exploded assembly view
show_legs        = true;
show_glides      = true;
show_stretchers  = true;
show_frame       = true;
show_seat_pan    = true;
show_armrests    = true;
show_backrest    = true;

// Colors
metal_color = [0.22, 0.26, 0.32, 1.0];
wood_color  = [0.72, 0.48, 0.28, 1.0];
cap_color   = [0.10, 0.10, 0.12, 1.0];

// Main Assembly Call
chair_assembly();

module chair_assembly() {
    // 1. Support Legs
    if (show_legs) {
        translate([0, 0, -explode_distance * 0.5])
        color(metal_color) {
            if (4 == 3) {
                tripod_r = min(seat_w, seat_d) / 2;
                leg(0, tripod_r, 0, 1);
                leg(-tripod_r * 0.866, -tripod_r * 0.5, -0.866, -0.5);
                leg( tripod_r * 0.866, -tripod_r * 0.5,  0.866, -0.5);
            } else {
                leg(-seat_w/2,  seat_d/2, -1,  1); // Front-Left
                leg( seat_w/2,  seat_d/2,  1,  1); // Front-Right
                leg( seat_w/2, -seat_d/2,  1, -1); // Rear-Right
                leg(-seat_w/2, -seat_d/2, -1, -1); // Rear-Left
            }
        }
    }

    // 2. Leg Floor Glides / Caps
    if (show_glides) {
        translate([0, 0, -explode_distance * 0.8])
        color(cap_color) {
            if (4 == 3) {
                tripod_r = min(seat_w, seat_d) / 2;
                foot_glide(0, tripod_r, 0, 1);
                foot_glide(-tripod_r * 0.866, -tripod_r * 0.5, -0.866, -0.5);
                foot_glide( tripod_r * 0.866, -tripod_r * 0.5,  0.866, -0.5);
            } else {
                foot_glide(-seat_w/2,  seat_d/2, -1,  1);
                foot_glide( seat_w/2,  seat_d/2,  1,  1);
                foot_glide( seat_w/2, -seat_d/2,  1, -1);
                foot_glide(-seat_w/2, -seat_d/2, -1, -1);
            }
        }
    }

    // 3. Lower Perimeter Stretchers / Braces
    if (show_stretchers && true) {
        translate([0, 0, -explode_distance * 0.25])
        color(metal_color) lower_stretchers();
    }

    // 4. Seat Frame Perimeter Sub-structure
    if (show_frame) {
        color(metal_color) seat_frame();
    }

    // 5. Ergonomic Deck
    if (show_seat_pan && true) {
        translate([0, 0, explode_distance * 0.6])
        color(wood_color) seat_pan();
    }

    // 6. Armrests
    if (show_armrests && true) {
        translate([-explode_distance * 0.5, 0, explode_distance * 0.3])
            armrest_assembly(-1);
        translate([ explode_distance * 0.5, 0, explode_distance * 0.3])
            armrest_assembly( 1);
    }

    // 7. Backrest Assembly
    if (show_backrest && true) {
        translate([0, -explode_distance * 0.7, explode_distance * 0.4])
            backrest_assembly();
    }
}

module leg(top_x, top_y, dir_x, dir_y) {
    delta_splay = seat_h * tan(leg_splay);
    bot_x = top_x + dir_x * delta_splay;
    bot_y = top_y + dir_y * delta_splay;
    hull() {
        translate([top_x, top_y, seat_h - 2])
            sphere(r = leg_d/2);
        translate([bot_x, bot_y, 0])
            cylinder(r = leg_d/2, h = 1);
    }
}

module foot_glide(top_x, top_y, dir_x, dir_y) {
    delta_splay = seat_h * tan(leg_splay);
    bot_x = top_x + dir_x * delta_splay;
    bot_y = top_y + dir_y * delta_splay;
    translate([bot_x, bot_y, -5])
        cylinder(r = leg_d/2 + 2, h = 6);
}

module lower_stretchers() {
    delta_s = (seat_h - stretcher_h) * tan(leg_splay);
    x_l = -seat_w/2 - delta_s;
    x_r =  seat_w/2 + delta_s;
    y_f =  seat_d/2 + delta_s;
    y_r = -seat_d/2 - delta_s;

    // Front & Rear stretchers
    translate([0, y_f, stretcher_h])
        rotate([0, 90, 0])
            cylinder(r = stretcher_d/2, h = x_r - x_l, center = true);
    translate([0, y_r, stretcher_h])
        rotate([0, 90, 0])
            cylinder(r = stretcher_d/2, h = x_r - x_l, center = true);

    // Left & Right stretchers
    translate([x_l, 0, stretcher_h])
        rotate([90, 0, 0])
            cylinder(r = stretcher_d/2, h = y_f - y_r, center = true);
    translate([x_r, 0, stretcher_h])
        rotate([90, 0, 0])
            cylinder(r = stretcher_d/2, h = y_f - y_r, center = true);
}

module seat_frame() {
    f_d = 25.0;
    translate([0, 0, seat_h - f_d/2]) {
        translate([0,  seat_d/2 - f_d/2, 0]) cube([seat_w, f_d, f_d], center=true);
        translate([0, -seat_d/2 + f_d/2, 0]) cube([seat_w, f_d, f_d], center=true);
        translate([-seat_w/2 + f_d/2, 0, 0]) cube([f_d, seat_d, f_d], center=true);
        translate([ seat_w/2 - f_d/2, 0, 0]) cube([f_d, seat_d, f_d], center=true);
    }
}

module seat_pan() {
    translate([0, 0, seat_h + seat_thick/2])
        cube([seat_w, seat_d, seat_thick], center=true);
}

module armrest_assembly(side) {
    arm_x = side * (seat_w/2 + 25);
    // Bracket span: from seat-frame rail outer face to arm post axis
    bracket_len = abs(arm_x) - seat_w/2;
    bracket_x = side * (seat_w/2 + bracket_len/2);
    color(metal_color) {
        // Mounting brackets tying each post to the seat frame rail
        for (post_y = [arm_post_yf, arm_post_yr]) {
            translate([bracket_x, post_y, seat_h - arm_brk_h/2])
                cube([bracket_len, arm_brk_t, arm_brk_h], center=true);
        }
        translate([arm_x, arm_post_yf, seat_h])
            cylinder(r = arm_tube_d/2, h = arm_h);
        translate([arm_x, arm_post_yr, seat_h])
            cylinder(r = arm_tube_d/2, h = arm_h);
        // Top spreader tying the post heads just under the pad
        translate([arm_x, (arm_post_yf + arm_post_yr)/2, seat_h + arm_h])
            rotate([-90, 0, 0])
                cylinder(r = arm_tube_d*0.35, h = arm_post_yf - arm_post_yr, center=true);
        // Diagonal brace: closes the racking parallelogram between the posts
        if (arm_brace) {
            brace_dy = arm_post_yf - arm_post_yr;
            brace_dz = arm_h;
            brace_len = sqrt(brace_dy*brace_dy + brace_dz*brace_dz);
            translate([arm_x, (arm_post_yf + arm_post_yr)/2, seat_h + arm_h/2])
                // rotate() maps +Z onto (0, dy, dz) for this angle
                rotate([-atan2(brace_dy, brace_dz), 0, 0])
                    cylinder(r = arm_tube_d*0.4, h = brace_len, center=true);
        }
    }
    color(wood_color) {
        translate([arm_x, arm_pad_cy, seat_h + arm_h + arm_thick/2])
            cube([arm_w, arm_len, arm_thick], center=true);
    }
}

module backrest_assembly() {
    r_back = leg_d/2;
    rad_b = (back_angle - 90) * 3.14159 / 180;
    dy = back_h * sin(rad_b);
    dz = back_h * cos(rad_b);

    color(metal_color) {
        for (sx = [-1, 1]) {
            hull() {
                translate([sx * (seat_w/2 - r_back), -seat_d/2 + r_back, seat_h])
                    sphere(r = r_back);
                translate([sx * (seat_w/2 - r_back), -seat_d/2 + r_back - dy, seat_h + dz])
                    sphere(r = r_back);
            }
        }
    }
    color(wood_color) {
        translate([0, -seat_d/2 + r_back - dy*0.7, seat_h + dz*0.7])
            cube([seat_w - 30, 16, back_h * 0.45], center=true);
    }
}
