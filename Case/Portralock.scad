// =====================================================================
//  E-ink keychain — U-frame + flat acrylic cap + RP2040-Zero  (V4)
//  [file: eink_u_frame_v4_rp2040zero.scad]
//  V4 vs V3: front_space 3.2 (connector + folded screen), back_space 4.6 (RP2040-Zero 4.0 tall), notch in the bottom rib
//  for the Zero, USB-C hole through the bottom of the U, PCB cutout 13x21.
//  OpenSCAD, parametric. Units: mm.
//
//  FRAME (3D print): soft-U, three slots around the inside, open at the top:
//          front acrylic | PCB | back acrylic. Parts slide in from the top.
//  CAP   (3 mm acrylic, laser cut): flat plate on top of the frame with a
//          slot for the PCB keyring loop. 2x M2x8 self-tapping screws go
//          through the cap DOWN into the frame legs.
//          - the cap stops both acrylic covers from sliding out
//          - the PCB's full-width top edge (37 mm) hooks under the cap
//            (the loop through the cap is only loop_w wide)
//          Keyring load: loop -> PCB top edge -> cap -> screws -> frame.
//
//  Coordinates: front view in XY (y = 0 = PCB bottom edge, +Y = up),
//  Z = thickness (0 = back face, +Z = front face).
//
//  Export:  part = "frame_print"                       -> STL
//           part = "cap_outline"                       -> DXF (laser, 3 mm)
//           part = "acrylic_outline"                   -> DXF (laser, 2x 3 mm)
//           part = "pcb_outline"                       -> DXF (KiCad Edge.Cuts)
// =====================================================================

/* [Render] */
part = "assembly"; // [assembly, exploded, section, frame, frame_print, cap_outline, acrylic_outline, pcb_outline]
$fn  = 96;

/* [PCB / acrylic U body (shared outline)] */
pcb_w      = 37;     // width
pcb_h      = 45;     // U body height = frame top
pcb_r      = 7.2;    // bottom corner radius
pcb_t      = 1.6;

/* [Keyring loop (PCB above the cap)] */
loop_w     = 28;     // width where it passes through the cap
loop_hole  = 10;     // keyring hole diameter
loop_ring  = 4;      // material above the hole
loop_gap   = 2;      // hole bottom above the cap top

/* [Acrylic] */
acrylic_t  = 3.0;    // MEASURE your sheet (often 2.7–3.3)
acrylic_slot_clear = 0.3;

/* [Slots] */
engage     = 2.2;
edge_clear = 0.3;
pcb_slot_clear = 0.2;
leadin     = 0.4;

/* [Stack-up] */
lip         = 0.8;
front_space = 3.2;   // FPC connector (2.0) + screen w/ folded ribbon (1.0) + 0.2 margin
back_space  = 4.6;   // RP2040-Zero 4.0 mm (incl. its board) + solder + margin

/* [Frame] */
side_wall  = 1.5;
face_edge  = 0.6;
open_edge  = 0.4;

/* [Acrylic cap] */
cap_t          = 3.0;  // cap sheet thickness (measure)
cap_corner_r   = 1.0;
cap_slot_clear = 0.3;  // around the PCB loop in the cap slot (each side)

/* [Screws (M2 self-tapping)] */
screw_len     = 8;
screw_x       = 17.6;  // axis distance from centre
screw_clear_d = 2.4;   // hole in the acrylic cap
screw_pilot_d = 1.7;   // into the frame
screw_pilot_extra = 1.5;

/* [RP2040-Zero (on the PCB back, USB-C facing down)] */
zero_w        = 18;    // module width
zero_l        = 23.5;  // module length
zero_h        = 4.0;   // total height incl. its own board (measured)
zero_x        = 0;     // module centre x
zero_y0       = 0;     // module bottom edge (USB end) above PCB bottom edge
zero_notch_w  = 13;    // cutout in the main PCB (open at the bottom edge)
zero_notch_h  = 21;
rib_notch_clear = 0.5; // frame rib notch clearance around the module (each side)

/* [USB-C opening (bottom of the U)] */
usb_w         = 9.6;   // receptacle 8.94 x 3.26 + clearance
usb_h         = 3.8;
usb_r         = 1.6;
usb_z_from_pcb = 2.5;  // hole centre behind the PCB back face
usb_chamfer   = 0.5;   // outside lead-in

/* [Display (fit check + dummy)] */
display_w     = 32;
display_h     = 38;
display_t     = 1.2;
display_clear = 0.2;

/* [Hidden] */
eps = 0.01;

// ------------------------------------------------------------- derived
as   = acrylic_t + acrylic_slot_clear;
ps   = pcb_t + pcb_slot_clear;
z_bl = lip;  z_bs = z_bl + as;  z_ps = z_bs + back_space;
z_fs = z_ps + ps;  z_fa = z_fs + front_space;  T = z_fa + as + lip;
z_pcb = z_ps + pcb_slot_clear/2;

r_open    = pcb_r - engage;
outer_off = edge_clear + side_wall;
outer_w   = pcb_w + 2*outer_off;
slot_w    = pcb_w + 2*edge_clear;
cap_top   = pcb_h + cap_t;

col_x0 = pcb_w/2 - engage;               // inner face of the leg rib
col_z  = (z_bs + z_ps) / 2;              // screw axis z (solid back-space band)
screw_in_frame = screw_len - cap_t;

usb_zc  = z_pcb - usb_z_from_pcb;           // USB hole centre (z)
hole_cy = cap_top + loop_gap + loop_hole/2;
loop_top = hole_cy + loop_hole/2 + loop_ring;
arch_cy  = loop_top - loop_w/2;

fit_cx = pcb_w/2 - engage - r_open;  fit_cy = engage + r_open;
fit_dx = display_w/2 - fit_cx;       fit_R  = r_open - display_clear;
disp_y0 = fit_dx <= 0 ? engage + display_clear
        : fit_cy - sqrt(max(fit_R*fit_R - fit_dx*fit_dx, 0));
disp_top = disp_y0 + display_h;

echo(str("FRAME ", outer_w, " x ", pcb_h + outer_off, " x ", T, " mm; with cap: ",
         pcb_h + outer_off + cap_t, " mm; with loop: ", loop_top + outer_off, " mm"));
echo(str("CAP (acrylic) ", outer_w, " x ", T, " x ", cap_t, ", end bridges ",
         outer_w/2 - loop_w/2 - cap_slot_clear, " mm"));
echo(str("Display bottom >= ", disp_y0, ", top ", disp_top, " (frame top ", pcb_h, ")"));
echo(str("Screw: M2x", screw_len, ", ", screw_in_frame, " mm into the frame"));
echo(str("RP2040-Zero clearance to back acrylic: ", z_pcb - zero_h - (z_bl + acrylic_slot_clear/2 + acrylic_t), " mm"));
echo(str("USB-C hole ", usb_w, " x ", usb_h, " centred x=", zero_x, ", z=", usb_zc, " mm from back face; face->outside ", edge_clear + side_wall + zero_y0, " mm"));
assert(display_w/2 + display_clear <= pcb_w/2 - engage + 1e-6, "Display too wide");
assert(fit_R >= fit_dx, "Display corners hit the U corners");
assert(disp_top <= pcb_h + 1e-6, "Display taller than the U body");
assert(loop_w/2 + cap_slot_clear + 1.5 <= screw_x - screw_clear_d/2, "Loop slot runs into the screw holes");
assert(screw_x - screw_pilot_d/2 >= col_x0 + 0.4 && screw_x + screw_pilot_d/2 <= outer_w/2 - 0.8, "Screw outside frame column");
assert(loop_w < pcb_w, "Loop must be narrower than the PCB body (that's what hooks under the cap)");
assert(z_pcb - zero_h >= z_bs + 0.2, "RP2040-Zero hits the back acrylic: raise back_space");
assert(usb_zc - usb_h/2 >= z_bs && usb_zc + usb_h/2 <= z_ps, "USB-C hole leaves the back-space band");

// =============================================================== 2D
module u2d(w, h, r, ext = 0) {
    hull() {
        translate([-w/2 + r, r]) circle(r = r);
        translate([ w/2 - r, r]) circle(r = r);
        translate([-w/2, h + ext - eps]) square([w, eps]);
    }
}
module P(ext = 0)         { u2d(pcb_w, pcb_h, pcb_r, ext); }
module grow(d, ext = 0)   { offset(r = d) P(ext); }
module shrink(d, ext = 0) { offset(r = -d) P(ext); }

module acrylic_outline_2d() { intersection() { P(); translate([-50, -1]) square([100, pcb_h + 1]); } }

module pcb_outline_2d() {
    difference() {
        union() {
            acrylic_outline_2d();
            hull() {                                           // keyring loop
                translate([-loop_w/2, pcb_h - 1]) square([loop_w, 1 + eps]);
                translate([-loop_w/2, cap_top]) square([loop_w, max(arch_cy - cap_top, eps)]);
                translate([0, arch_cy]) circle(d = loop_w);
            }
        }
        translate([0, hole_cy]) circle(d = loop_hole);
        if (zero_notch_w > 0)                                  // RP2040-Zero cutout
            translate([zero_x - zero_notch_w/2, -1]) square([zero_notch_w, zero_notch_h + 1]);
    }
}

// top view of the cap: x = X, y = Z (0 = back face)
module cap_outline_2d() {
    difference() {
        translate([-outer_w/2 + cap_corner_r, cap_corner_r])
            offset(r = cap_corner_r) square([outer_w - 2*cap_corner_r, T - 2*cap_corner_r]);
        translate([-loop_w/2 - cap_slot_clear, z_pcb - cap_slot_clear])
            square([loop_w + 2*cap_slot_clear, pcb_t + 2*cap_slot_clear]);
        for (s = [-1, 1]) translate([s * screw_x, col_z]) circle(d = screw_clear_d, $fn = 32);
    }
}

// convex 2D child -> slab of depth T with soft front/back edges
module soft_extrude(e) {
    n = 6;
    hull() for (i = [0:n]) {
        a = 90 * i / n;
        ins = e * (1 - sin(a));
        dz  = e * (1 - cos(a));
        for (z = [dz, T - dz - eps])
            translate([0, 0, z]) linear_extrude(eps) offset(r = -ins) children();
    }
}

// =============================================================== frame
module slot(z0, w) {
    translate([0, 0, z0]) linear_extrude(w) grow(edge_clear, 20);
    hull() {
        translate([-slot_w/2, pcb_h - leadin - 0.6, z0])  cube([slot_w, eps, w]);
        translate([-slot_w/2, pcb_h, z0 - leadin])         cube([slot_w, 1, w + 2*leadin]);
    }
}

module opening_cut() {
    translate([0, 0, -1]) linear_extrude(T + 2) shrink(engage, 20);
    for (s = [0, 1]) hull() {
        translate([0, 0, s ? T - open_edge : open_edge]) linear_extrude(eps) shrink(engage, 20);
        translate([0, 0, s ? T + eps : -eps])            linear_extrude(eps) shrink(engage - open_edge, 20);
    }
}

module frame() {
    intersection() {
        difference() {
            soft_extrude(face_edge) grow(outer_off, 20);
            opening_cut();
            slot(z_bl, as);
            slot(z_ps, ps);
            slot(z_fa, as);
            zero_cuts();
            for (s = [-1, 1])                                   // screw pilot holes
                translate([s * screw_x, pcb_h - screw_in_frame - screw_pilot_extra, col_z])
                    rotate([-90, 0, 0])
                        cylinder(d = screw_pilot_d, h = screw_in_frame + screw_pilot_extra + 1, $fn = 32);
        }
        translate([-50, -50, -50]) cube([100, 50 + pcb_h, 100]);
    }
}

// RP2040-Zero: notch in the bottom rib (back-space band) + USB-C hole
module zero_cuts() {
    nw = zero_w + 2*rib_notch_clear;
    translate([zero_x - nw/2, -edge_clear - eps, z_bs])
        cube([nw, engage + edge_clear + 1, z_ps - z_bs]);
    translate([zero_x, 0, usb_zc]) rotate([90, 0, 0]) {
        translate([0, 0, -1]) linear_extrude(edge_clear + side_wall + 3) rrect2(usb_w, usb_h, usb_r);
        translate([0, 0, edge_clear + side_wall - usb_chamfer])        // outside chamfer
            hull() {
                linear_extrude(eps) rrect2(usb_w, usb_h, usb_r);
                translate([0, 0, usb_chamfer + 0.5])
                    linear_extrude(eps) rrect2(usb_w + 2*(usb_chamfer + 0.5), usb_h + 2*(usb_chamfer + 0.5), usb_r + usb_chamfer + 0.5);
            }
    }
}
module rrect2(w, h, r) { offset(r = r) square([w - 2*r, h - 2*r], center = true); }

// =============================================================== cap 3D
module cap3d() {   // 2D top view (x, z) -> plate from y = pcb_h to cap_top
    translate([0, cap_top, 0]) rotate([90, 0, 0]) linear_extrude(cap_t) cap_outline_2d();
}

// =============================================================== dummies
module pcb_dummy() {
    color("green", 0.9) translate([0, 0, z_pcb]) linear_extrude(pcb_t) pcb_outline_2d();
    color("white") translate([-display_w/2, disp_y0, z_fs]) cube([display_w, display_h, display_t]);
    color("black") translate([-13.8, disp_y0 + (display_h - 27.6)/2 - 1.5, z_fs + display_t]) cube([27.6, 27.6, 0.02]);
    color("dimgray") translate([zero_x - zero_w/2, zero_y0, z_pcb - zero_h + 3.2]) cube([zero_w, zero_l, zero_h - 3.2]);  // RP2040-Zero board
    color("silver")  translate([zero_x - 4.47, zero_y0, z_pcb - zero_h]) cube([8.94, 7.3, 3.2]);                          // its USB-C
}
module acrylic_dummy(z0) {
    color("lightblue", 0.35) translate([0, 0, z0 + acrylic_slot_clear/2])
        linear_extrude(acrylic_t) acrylic_outline_2d();
}
module screws_dummy() {
    color("silver") for (s = [-1, 1]) translate([s * screw_x, 0, col_z]) {
        translate([0, cap_top - screw_len, 0]) rotate([-90, 0, 0]) cylinder(d = 2, h = screw_len, $fn = 24);
        translate([0, cap_top, 0]) rotate([-90, 0, 0]) cylinder(d = 3.8, h = 1.3, $fn = 24);
    }
}

module assembly(ex = 0) {
    color("#2f2f33") frame();
    translate([0, ex, 0]) { acrylic_dummy(z_bl); pcb_dummy(); acrylic_dummy(z_fa); }
    translate([0, 2.2 * ex, 0]) { color("lightblue", 0.5) cap3d(); screws_dummy(); }
}

// =============================================================== output
if      (part == "assembly")        assembly(0);
else if (part == "exploded")        assembly(25);
else if (part == "section")         difference() { assembly(0); translate([-50, -10, col_z]) cube([100, 100, 50]); }
else if (part == "frame")           frame();
else if (part == "frame_print")     translate([0, 0, outer_off]) rotate([90, 0, 0]) frame();
else if (part == "cap_outline")     cap_outline_2d();
else if (part == "acrylic_outline") acrylic_outline_2d();
else if (part == "pcb_outline")     pcb_outline_2d();
