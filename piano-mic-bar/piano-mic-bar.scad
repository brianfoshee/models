// Microphone bar across an upright piano (Yamaha U1), on a wooden closet rod.
// End bracket: a rubber-lined U hooks over the top edge of a side panel, and a cup below it holds
// the end of the rod. Both ends use the same part, turned 180 degrees.
// Mic collar: slides along the rod and locks with a thumbscrew; a printed 5/8"-27 bolt sticks out
// for an AKG H85 shock mount, in a direction set by stud_angle.
// Bracket origin: the side panel's inside face at its top edge, Y centred on the bracket. +X points
// into the piano along the rod, -Y to the front, +Z up. The assembly puts the left panel's inside
// face at X = -inner_w / 2 and the front of the side panels at Y = 0.
// The bracket prints lying on its side (its -Y face down), so the U's profile is in the bed plane;
// its round bore needs supports along its top. The collar prints with the rod's axis vertical,
// the bolt and thumbscrew head down, so their threads print round.
// Assembly: drop the mic bolt's head and the thumbscrew's nut into their pockets inside each
// collar and slide the collars onto the rod. Screw a bracket onto each end of the rod, then lower
// the bar in so the U's hook over both panels. The lid closes on top of the U's.

/* [View] */
// section cuts the assembly through the middle of the bracket, looking from the front
view = "assembly"; // [assembly, exploded, section, print]
// Which part the print view lays out
part = "bracket"; // [bracket, collar]
explode_gap = 30; // [0:1:100]
// Piano side panels, lid and rod in the assembly view, for illustration
show_piano = true;
// Draw the lid closed on the brackets
show_lid = true;
// Brackets or collar sets on the print plate: 1 for a test fit, 2 for the bar
copies = 1; // [1:1:2]
// Draw the room below the edge as a red plane at the top of the action
show_action = true;

/* [Piano (measured)] */
// Side panel thickness at its top edge, measured by Brian
panel_t = 23; // [10:0.1:50]
// Between the inside faces of the side panels, 1 in below the top edge, measured by Brian
inner_w = 1430; // [500:1:1600]
// How far the closed lid reaches past the outside of each side panel, measured by Brian
lid_overhang = 12.7; // [0:0.1:50]
// Room inside the piano below the top edge, measured by Brian
depth_below = 100; // [30:1:200]

/* [Rubber lining] */
// Everbilt 1/16 in rubber packaging sheet, glued on top of the U and inside it
rubber_t = 1.6; // [0.5:0.1:5]
// Clearance per side between the lined U and the panel
fit = 0.1; // [0:0.05:1]

/* [Rod] */
// Everbilt oak closet rod, sold as 1.3 in; MEASURE before printing
rod_d = 33.0; // [20:0.1:60]
// Clearance per side between the rod and the cup
rod_clearance = 0.3; // [0:0.05:1]
// Top of the rod below the panel's top edge; leaves room for the mics in their shock mounts beside it
rod_drop = 25.4; // [5:0.1:60]
// How far the rod goes into the cup
socket_depth = 25; // [10:1:60]

/* [Bracket] */
// The U's top, under the lid; the lid rises by this plus two rubber layers
web_t = 2; // [1.2:0.1:5]
outer_leg_t = 2; // [1.2:0.1:5]
// How far the outer leg reaches down the outside of the panel
outer_leg_l = 15; // [5:1:40]
// The inner leg is also the cup's end wall, so it has to hold the screw's countersunk head
inner_leg_t = 4; // [3:0.1:8]
cup_wall = 2.4; // [1.2:0.1:5]
// 45 degree chamfer on the cup's long edges
cup_chamfer = 3; // [0:0.5:6]
// Radius on the U's outside corners
corner_r = 2; // [0:0.5:4]
// 45 degree chamfer on the bed-side edges of the U's opening, for elephant's foot
bed_chamfer = 0.4; // [0:0.1:1]

/* [Screw] */
// #8 x 1-1/2 in flat-head (82 degree) wood screw along the rod's axis, into a 1/8 in pilot hole
// Clearance hole for #8 (0.164 in major diameter)
screw_d = 4.6; // [3:0.1:6]
// Countersink diameter at the face: #8 flat head is 0.332 in max (ASME B18.6.1), plus 0.4 mm
screw_head_d = 8.8; // [6:0.1:12]
screw_l = 38.1; // [20:0.1:60]

/* [Mic collar] */
// Centre-to-centre spacing of the two collars in the assembly views; they slide, so illustration only
mic_spacing = 600; // [100:10:1300]
// Directions around the rod, in degrees from straight down, positive toward the front of the piano.
// The mic bolt; the H85's swivel then tilts the mic toward the front, where there's most room
stud_angle = 0; // [-180:5:180]
// The thumbscrew; at least 90 degrees from the bolt so their lugs don't overlap
thumb_angle = -90; // [-180:5:180]
// Clearance per side between the rod and the collar's bore, so it slides by hand
collar_clearance = 0.5; // [0.1:0.05:1.5]
collar_wall = 3; // [2:0.2:6]
// Solid plastic outside the bolt head's and nut's pockets
boss_wall = 3; // [2:0.2:6]
// 45 degree chamfer on the bore's mouths, for sliding onto the rod and for elephant's foot
collar_chamfer = 0.8; // [0:0.1:2]
// Clearance per side around the bolt head and nut in their pockets
pocket_clearance = 0.2; // [0:0.05:0.5]

/* [Mic bolt] */
// 5/8"-27 UNS, the US mic stand thread that the H85 screws onto
stud_d = 15.875; // [10:0.005:20]
stud_tpi = 27; // [10:1:40]
// Thread past the collar's face: 0.50 in, as on AtlasIED's AD-12 flange stud (drawing AD-12)
stud_l = 12.7; // [5:0.1:30]
bolt_head_af = 19; // [16:0.5:30]
bolt_head_h = 5; // [3:0.5:10]

/* [Thumbscrew] */
// M8 x 1.25 thread
thumb_d = 8; // [5:0.5:12]
thumb_pitch = 1.25; // [0.5:0.05:2]
// Thread length under the knob
thumb_l = 14; // [8:0.5:30]
knob_d = 22; // [12:0.5:40]
knob_h = 8; // [4:0.5:20]
// Printed nut, ISO 4032 M8 size
nut_af = 13; // [8:0.5:20]
nut_h = 6.5; // [3:0.5:12]

/* [Threads] */
// Radial clearance: printed external threads are this much under size, internal ones over
thread_clearance = 0.15; // [0:0.05:0.5]
// Clearance per side for a bolt through a plain hole
hole_clearance = 0.3; // [0:0.05:1]
// Facets per turn
thread_fn = 72; // [24:12:144]

/* [Context (not measured)] */
// Depth of the side panels' top edge, front to back; illustration only
case_depth = 300; // [100:1:700]
// Where the bar sits along the panels, from the front; illustration only
bar_y = 150; // [0:1:700]
// Lid thickness; illustration only
lid_t = 18; // [5:1:40]
// How much of the side panels to draw below the top edge
panel_shown = 200; // [50:1:1200]

/* [Hidden] */
$fn = 96;
eps = 0.01;

s = rubber_t + fit; // lined clearance on each face of the panel
xi_in = s; // inner leg's panel-side face
xi = xi_in + inner_leg_t; // inner leg's rod-side face (the cup's end wall)
xo_in = -panel_t - s; // outer leg's panel-side face
xo = xo_in - outer_leg_t; // outer leg's outside face
z_web = rubber_t; // underside of the web, resting on the rubber on the panel's top edge
z_top = z_web + web_t;

bore_r = rod_d / 2 + rod_clearance;
cup_h = bore_r + cup_wall; // half-size of the cup's square section
width = 2 * cup_h; // bracket width along the panel (Y)
zc = -rod_drop - rod_d / 2; // rod axis
z_bottom = zc - cup_h;

countersink_h = (screw_head_d - screw_d) / 2 / tan(41);
rod_l = inner_w - 2 * xi;

// Collar, in its own frame: the rod's axis on Z, Z = 0 at its bottom face. Its +X is straight down
// in the assembly and -Y the front, so a direction at angle a around the rod is rotate(-a) from +X
c_bore_r = rod_d / 2 + collar_clearance;
c_ring_r = c_bore_r + collar_wall;
head_pocket = c_bore_r + pocket_clearance + bolt_head_h; // outer end of the head's pocket
nut_pocket = c_bore_r + pocket_clearance + nut_h; // outer end of the nut's pocket
bolt_lug_r = head_pocket + boss_wall; // bolt lug's face
thumb_lug_r = nut_pocket + boss_wall; // thumbscrew lug's face
// Along the rod: the head's pocket across its corners, plus walls
collar_w = (bolt_head_af + 2 * pocket_clearance) / cos(30) + 2 * collar_wall;
stud_pitch = 25.4 / stud_tpi;
bolt_l = boss_wall + pocket_clearance + stud_l; // bolt's thread, from under its head
knob_r = rod_d / 2 + thumb_l + knob_h; // knob's outer face, with the tip on the rod

// Height of a point at distance r from the rod's axis, in direction a
function height(r, a) = zc - r * cos(a);
bolt_tip_z = height(bolt_lug_r + stud_l, stud_angle);

assert(-z_bottom <= depth_below, "the cup reaches below the room inside the piano");
assert(rod_d / 2 + thumb_l > thumb_lug_r + 1, "thumb_l is too short to reach the rod");
assert(abs((stud_angle - thumb_angle + 540) % 360 - 180) >= 90, "the bolt's and thumbscrew's lugs overlap");
assert(bolt_tip_z >= -depth_below, "the mic bolt reaches below the room inside the piano");
assert(height(knob_r, thumb_angle) + knob_d / 2 * abs(sin(thumb_angle)) <= 0, "the thumbscrew's knob sticks up past the edge, into the lid");
assert(rod_d / 2 + thumb_l < nut_pocket + boss_wall + knob_h, "thumb_l: the knob doesn't clear the boss");
assert(countersink_h < inner_leg_t - 1, "inner_leg_t is too thin for the countersink");

echo(str("Rod length: ", rod_l, " mm (", rod_l / 25.4, " in)"));
echo(str("Lid rises: ", web_t + 2 * rubber_t, " mm"));
echo(str("Bracket: ", xi + socket_depth - xo, " x ", width, " x ", z_top - z_bottom, " mm"));
echo(str("Mic bolt's tip: ", -bolt_tip_z, " mm below the edge"));

// The U and inner leg, in the XZ plane as [x, z]
// The outside corners are rounded by clipping to a rounded box
module profile() {
  intersection() {
    translate([xo + corner_r, z_bottom + corner_r])
      offset(r=corner_r) square([xi - xo - 2 * corner_r, z_top - z_bottom - 2 * corner_r]);
    polygon([
      [xo, -outer_leg_l],
      [xo, z_top],
      [xi, z_top],
      [xi, z_bottom],
      [xi_in, z_bottom],
      [xi_in, z_web],
      [xo_in, z_web],
      [xo_in, -outer_leg_l],
    ]);
  }
}

// Extrudes a shape in the XZ plane through Y = -h/2..h/2
module extrude_y(h) {
  rotate([90, 0, 0]) linear_extrude(h, center=true, convexity=4) children();
}

// Square with 45 degree chamfered corners, centred
module chamfered_square(size, c) {
  offset(delta=c, chamfer=true) square([size.x - 2 * c, size.y - 2 * c], center=true);
}

// Runs a shape in the YZ plane along +X from x, centred on the rod axis; its +Y stays +Y
module along_rod(x, l) {
  translate([x, 0, zc]) rotate([0, 90, 0]) linear_extrude(l) children();
}

module cup() {
  along_rod(xi_in, xi - xi_in + socket_depth) chamfered_square([2 * cup_h, 2 * cup_h], cup_chamfer);
}

// The U's opening, chamfered where it meets each Y face
module opening() {
  module open2d(d) translate([xo_in - d, -outer_leg_l - 1]) square([xi_in - xo_in + 2 * d, z_web + outer_leg_l + 1 + d]);
  for (m = [0, 1]) mirror([0, m, 0])
    hull() {
      translate([0, width / 2 - bed_chamfer, 0]) extrude_y(eps) open2d(0);
      translate([0, width / 2 + eps, 0]) extrude_y(eps) open2d(bed_chamfer + eps);
    }
}

// Round: small enough to print horizontally without supports; any sag at the top is in the
// screw's clearance
module screw_hole() {
  along_rod(xi_in - 1, inner_leg_t + 2) circle(d=screw_d);
  // countersink, widest at the panel-side face
  translate([xi_in - 1, 0, zc]) rotate([0, 90, 0]) {
    cylinder(d=screw_head_d, h=1 + eps);
    translate([0, 0, 1]) cylinder(d1=screw_head_d, d2=screw_d, h=countersink_h);
  }
}

module bracket() {
  difference() {
    union() {
      extrude_y(width) profile();
      cup();
    }
    opening();
    along_rod(xi, socket_depth + 1) circle(bore_r);
    screw_hole();
  }
}

// ---------------------------------------------------------------- threads

// ISO 60 degree thread: radius at fraction t of a pitch, with a crest flat of 1/8 pitch and a
// root flat of 1/4 pitch; h is the thread's depth
function thread_r(t, r_maj, h) =
  t < 1 / 8 ? r_maj
  : t < 7 / 16 ? r_maj - h * (t - 1 / 8) * 16 / 5
  : t < 11 / 16 ? r_maj - h
  : r_maj - h * (1 - t) * 16 / 5;

// Right-hand thread along +Z from 0 to l, nominal major diameter d grown radially by offset.
// Twisting the cross-section as it extrudes sweeps it along the helix.
module thread(d, pitch, l, offset=0) {
  h = 5 / 8 * sqrt(3) / 2 * pitch;
  turns = l / pitch;
  linear_extrude(l, twist=-360 * turns, slices=ceil(turns * thread_fn / 2), convexity=4, $fn=thread_fn)
    polygon([for (i = [0:thread_fn - 1]) let(a = 360 * i / thread_fn) thread_r((1 - i / thread_fn) % 1, d / 2 + offset, h) * [cos(a), sin(a)]]);
}

// External thread with a 45 degree chamfer at its tip
module bolt_thread(d, pitch, l) {
  c = pitch;
  intersection() {
    thread(d, pitch, l, -thread_clearance);
    union() {
      cylinder(d=d + 1, h=l - c);
      translate([0, 0, l - c - eps]) cylinder(d1=d, d2=d - 2 * c, h=c + eps);
    }
  }
}

// Hexagon with flats toward +-Y; af across flats
module hex(af) {
  circle(r=af / sqrt(3), $fn=6);
}

// Hex prism from Z = 0 with its bed-side edge chamfered for elephant's foot
module hex_prism(af, h) {
  hull() {
    linear_extrude(eps) hex(af - 2 * bed_chamfer);
    translate([0, 0, bed_chamfer]) linear_extrude(h - bed_chamfer) hex(af);
  }
}

// ---------------------------------------------------------------- mic collar

module collar2d() {
  offset(r=1) offset(delta=-1) union() {
    circle(c_ring_r);
    rotate(-stud_angle) translate([0, -collar_w / 2]) square([bolt_lug_r, collar_w]);
    rotate(-thumb_angle) translate([0, -collar_w / 2]) square([thumb_lug_r, collar_w]);
  }
}

// Places children along the direction at angle a around the rod, at mid-height, with their +Z
// pointing outward and their +-X along the collar's Z (so a hex's flats face up and down when printed)
module radial(a) {
  translate([0, 0, collar_w / 2]) rotate(-a) rotate([0, 90, 0]) children();
}

module collar() {
  difference() {
    linear_extrude(collar_w, convexity=4) collar2d();
    translate([0, 0, -1]) cylinder(r=c_bore_r, h=collar_w + 2);
    for (z = [0, collar_w]) translate([0, 0, z]) mirror([0, 0, z > 0 ? 1 : 0])
      translate([0, 0, -eps]) cylinder(r1=c_bore_r + collar_chamfer, r2=c_bore_r, h=collar_chamfer + eps);
    // bolt head's pocket opens into the bore, so the rod keeps the head in and the hex keeps it from turning
    radial(stud_angle) {
      linear_extrude(head_pocket) rotate(90) hex(bolt_head_af + 2 * pocket_clearance);
      linear_extrude(bolt_lug_r + 1) circle(d=stud_d + 2 * hole_clearance);
    }
    // the nut is held the same way
    radial(thumb_angle) {
      linear_extrude(nut_pocket) rotate(90) hex(nut_af + 2 * pocket_clearance);
      linear_extrude(thumb_lug_r + 1) circle(d=thumb_d + 2 * hole_clearance);
    }
  }
}

// Head down at Z = 0, thread up
module mic_bolt() {
  hex_prism(bolt_head_af, bolt_head_h);
  translate([0, 0, bolt_head_h - eps]) bolt_thread(stud_d, stud_pitch, bolt_l + eps);
}

// Knurled knob down at Z = 0, thread up; its flat tip presses on the rod
module thumbscrew() {
  difference() {
    hull() {
      cylinder(d=knob_d - 2 * bed_chamfer, h=eps);
      translate([0, 0, bed_chamfer]) cylinder(d=knob_d, h=knob_h - bed_chamfer);
    }
    for (a = [0:30:359]) rotate(a) translate([knob_d / 2 + 0.5, 0, -1]) cylinder(d=4, h=knob_h + 2, $fn=24);
  }
  translate([0, 0, knob_h - eps]) bolt_thread(thumb_d, thumb_pitch, thumb_l + eps);
}

module nut() {
  difference() {
    hex_prism(nut_af, nut_h);
    translate([0, 0, -1]) thread(thumb_d, thumb_pitch, nut_h + 2, thread_clearance);
    // lead-in at both mouths, which also clears elephant's foot
    for (z = [0, nut_h]) translate([0, 0, z]) mirror([0, 0, z > 0 ? 1 : 0])
      translate([0, 0, -eps]) cylinder(d1=thumb_d + 1, d2=thumb_d - 1, h=1);
  }
}

// One collar with its bolt, nut and thumbscrew, in the collar's frame; g pulls them out along
// their axes
module collar_set(g=0) {
  color("#4a6378") collar();
  color("#e8b83a") {
    radial(stud_angle) translate([0, 0, c_bore_r + pocket_clearance + g]) rotate(90) mic_bolt();
    radial(thumb_angle) {
      translate([0, 0, knob_r + 2 * g]) rotate([180, 0, 0]) thumbscrew();
      translate([0, 0, c_bore_r + pocket_clearance + g]) rotate(90) nut();
    }
  }
}

// ---------------------------------------------------------------- assembly

// The rubber pieces for one bracket: on top of the web, on the panel's top edge, and on each face;
// g lifts the top piece
module rubber(g=0) {
  translate([xo, -width / 2, z_top + g]) cube([xi - xo, width, rubber_t]);
  translate([xo_in, -width / 2, 0]) cube([xi_in - xo_in, width, rubber_t]);
  translate([-panel_t - rubber_t, -width / 2, -outer_leg_l]) cube([rubber_t, width, outer_leg_l]);
  translate([0, -width / 2, z_bottom]) cube([rubber_t, width, -z_bottom]);
}

// Flat-head screw with the top of its head at x = xi_in, pointing +X along the rod
module screw() {
  translate([xi_in, 0, zc]) rotate([0, 90, 0]) {
    cylinder(d1=screw_head_d - 0.4, d2=screw_d - 0.4, h=countersink_h);
    cylinder(d=screw_d - 0.4, h=screw_l);
  }
}

// In the section view, keeps only what is behind y (in the frame it's called from)
module clip(y) {
  if (view == "section")
    intersection() {
      children();
      translate([-2 * inner_w, y, -2 * depth_below]) cube([4 * inner_w, 2 * case_depth, 4 * depth_below]);
    }
  else children();
}

// One end of the bar in its own frame: bracket, rubber and screw. g lifts the bracket off the
// rubber, the top rubber higher, and draws the screw out the panel side
module end(g=0) {
  color("#4a6378") clip(0) translate([0, 0, g]) bracket();
  color("#7a3b2e") clip(0) rubber(2 * g);
  color("#b8bec4") clip(0) translate([-g, 0, g]) screw();
}

module assembly(g=0) {
  for (side = [-1, 1])
    translate([side * inner_w / 2, bar_y, 0]) rotate(side < 0 ? 0 : 180) end(g);
  for (side = [-1, 1])
    translate([side * mic_spacing / 2, bar_y, zc]) rotate([0, 90, 0]) translate([0, 0, -collar_w / 2])
      clip(0) collar_set(g);
  if (show_piano) {
    color("#c8a26a") clip(bar_y) translate([-rod_l / 2, bar_y, zc]) rotate([0, 90, 0]) cylinder(d=rod_d, h=rod_l);
    color("#1a1a1a") clip(bar_y) for (side = [-1, 1])
      translate([side * (inner_w / 2 + panel_t / 2), case_depth / 2, -panel_shown / 2])
        cube([panel_t, case_depth, panel_shown], center=true);
    // top of the action: the room below the edge ends here
    if (show_action) color("#d04040", 0.25) translate([-inner_w / 2, 0, -depth_below - 2]) cube([inner_w, case_depth, 2]);
    if (show_lid) {
      lid_w = inner_w + 2 * (panel_t + lid_overhang);
      color("#1a1a1a", 0.35) clip(bar_y) translate([-lid_w / 2, 0, z_top + rubber_t + 3 * g]) cube([lid_w, case_depth, lid_t]);
    }
  }
}

if (view == "assembly" || view == "section") assembly();
else if (view == "exploded") assembly(explode_gap);
// at top level so --enable=lazy-union exports each part as its own 3MF object
else if (view == "print" && part == "bracket")
  for (i = [0:copies - 1])
    translate([i * (xi + socket_depth - xo + 5), 0, cup_h]) rotate([90, 0, 0]) color("#4a6378") bracket();
else if (view == "print" && part == "collar")
  // a row of collar, bolt, thumbscrew and nut for each set; one part per loop step, so each is
  // its own 3MF object
  for (i = [0:copies - 1], k = [0:3]) {
    bolt_x = max(bolt_lug_r, thumb_lug_r) + 5 + bolt_head_af / sqrt(3);
    knob_x = bolt_x + bolt_head_af / sqrt(3) + 5 + knob_d / 2;
    nut_x = knob_x + knob_d / 2 + 5 + nut_af / sqrt(3);
    translate([[0, bolt_x, knob_x, nut_x][k], i * (2 * max(bolt_lug_r, thumb_lug_r) + 5), 0])
      if (k == 0) color("#4a6378") collar();
      else color("#e8b83a") {
        if (k == 1) mic_bolt();
        else if (k == 2) thumbscrew();
        else nut();
      }
  }
