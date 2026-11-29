/*
 Nespresso Vertuo capsule storage system — dimensions in mm.

 Select the desired layout directly in the Customizer.
 x_tracks=4, y_tracks=2 means 4 tracks on EACH X-running face and
 2 on EACH Y-running face: 12 tracks, not 8. Defaults give 4 total.
 Freestanding layouts: freestanding (original four-sided box),
 freestanding_single_row (front only), or freestanding_opposing_rows
 (front and back).
 For the four-sided freestanding layout only, freestanding_box_width (X)
 and freestanding_box_length (Y) override the automatic box dimensions.
 Zero keeps automatic sizing for that axis. Tracks stay centered at their
 original size and spacing; these settings change only the support footprint.
 Row layouts use x_tracks per face; y_tracks is ignored. row_stand_depth
 sets their base depth; row_top_depth sets the narrower top depth.
 Tracks lean inward with the tapered faces, preserving their slot dimensions.
 row_foot_outset extends feet front and back.
 Check stability with a full load and during dispensing after printing.

 Tracks are upright (slightly inclined on row stands), with the capsule
 dome facing OUTWARD. Slide the
 rim into the flared mouth. At the bottom, pull the bottom of the pod
 outward, tilt it over the stop, then lower it out of the shortened lips.
 The next pod remains behind the full-height lips until it drops onto
 the stop. This is a passive dispenser, not a one-pod escapement.

 Print test_track first (two pods), and test actual pods before printing
 a full assembly. Rim tolerances, friction and dome shape affect release.
 Pod pitch is an allowance for capacity, not a set of individual shelves:
 touching pods naturally stack at approximately one rim diameter.

 For wall parts, a flat-back-down print is usually convenient; inspect
 slicer bridging under retaining lips. The standing assembly is modeled
 upright as one part; inspect base/feet support and printer build volume.
 Preview capsules are illustrative, excluded from STL exports.
 No external libraries required.
*/

/* [Layout] */
layout = "wall"; // [wall,freestanding,freestanding_single_row,freestanding_opposing_rows,test_track]
pods_per_track = 5; // [1:1:15]
wall_tracks = 1; // [1:1:10]
x_tracks = 1; // [1:1:10]
y_tracks = 1; // [1:1:10]
track_spacing = 6; // [2:1:30]

/* [Capsule and track fit] */
rim_diameter = 58;
rim_inner_diameter = 48.5;
rim_thickness = 2;
pod_pitch_buffer = 1;
// Total diametral clearances, not allowances per side.
diameter_clearance = 4.5;
inner_diameter_clearance = 4.5;
// 11 mm nominal gap from the inside back wall to the retaining lip.
thickness_clearance = 9;
rail_wall = 3;
back_thickness = 3;
lip_thickness = 2;
bottom_stop_height = 3;
// Extra forward projection of the lower retaining lip.
bottom_lip_extension = 0.5;
// Rectangular groove relief behind each front retaining lip.
groove_cutout_depth = 4;
groove_cutout_start_height = 4;

/* [Bottom release and top feed] */
// Fraction of rim diameter with no front lip, measured above the stop.
// Larger values release more easily but retain the lowest pod less firmly.
release_fraction = 0.58; // [0.5:0.01:0.6]
feed_height = 12;
feed_flare_each_side = 3;
feed_extra_slot_depth = 1;

/* [Wall mounting] */
// Continuous top header with two outer mounting holes for the whole wall array.
wall_mounts = true;
mount_hole_diameter = 4.5;
mount_tab_width = 16;
mount_tab_height = 22;
// Corner radius in the wall plane; 0 restores square mounting tabs.
mount_corner_radius = 4;
// Hole center ABOVE the track mouth; tabs are also outside its width.
mount_hole_above_top = 10;

/* [Four-sided freestanding box dimensions] */
// Only layout="freestanding". Outer X dimension in mm; 0 = automatic.
freestanding_box_width = 0;
// Only layout="freestanding". Outer Y dimension in mm; 0 = automatic.
freestanding_box_length = 0;

/* [Freestanding box and feet] */
// Used only for freestanding_single_row and freestanding_opposing_rows.
row_stand_depth = 50;
// Set equal to row_stand_depth for vertical sides and tracks.
row_top_depth = 20;
row_end_margin = 8;
// Front/back extension beyond the box for row layouts.
row_foot_outset = 45;
box_wall = 3;
// Space at corners keeps neighboring, perpendicular capsule domes apart.
corner_margin = 22;
leg_height = 18;
leg_size = 16;
foot_outset = 12;
foot_thickness = 4;
// Plan-view corner radius for all freestanding feet; 0 gives square corners.
foot_corner_radius = 6;

/* [Preview only] */
show_capsules = false;
// Illustration only; check clearance using your deepest actual capsule.
capsule_body_depth = 42;

/* [Hidden] */
$fn = 64;
eps = 0.02;
standing_layout = layout == "freestanding_single_row" ? "single_row"
    : layout == "freestanding_opposing_rows" ? "opposing_rows" : "four_sided";
// Derive lip overlap from both fit diameters: defaults give 4.75 mm per side.
lip_overlap = (rim_diameter + diameter_clearance
               - rim_inner_diameter - inner_diameter_clearance) / 2;

// Height uses the measured rim diameter plus buffer: default pitch is 59 mm.
function vertuo_pitch(d = rim_diameter, buffer = pod_pitch_buffer) = d + buffer;
function vertuo_track_height(n = pods_per_track) =
    bottom_stop_height + n * vertuo_pitch() + feed_height;
function slot_width() = rim_diameter + diameter_clearance;
function slot_depth() = rim_thickness + thickness_clearance;
function track_width() = slot_width() + 2 * rail_wall;
function release_height() = bottom_stop_height + rim_diameter * release_fraction;
function array_span(n) = n * track_width() + (n - 1) * track_spacing;
function box_x() = layout == "freestanding" && freestanding_box_width > 0
    ? freestanding_box_width
    : array_span(x_tracks)
      + 2 * (standing_layout == "four_sided" ? corner_margin : row_end_margin);
function box_y() = layout == "freestanding" && freestanding_box_length > 0
    ? freestanding_box_length
    : standing_layout == "four_sided"
      ? array_span(y_tracks) + 2 * corner_margin : row_stand_depth;
function standing_track_count() = standing_layout == "four_sided"
    ? 2 * (x_tracks + y_tracks)
    : x_tracks * (standing_layout == "single_row" ? 1 : 2);
function track_center(i, n) = (i - (n - 1) / 2) * (track_width() + track_spacing);
function positive_integer(n) = n >= 1 && n == floor(n);
function is_freestanding() = layout == "freestanding"
    || layout == "freestanding_single_row" || layout == "freestanding_opposing_rows";
function row_inset() = standing_layout == "four_sided" ? 0
    : (row_stand_depth - row_top_depth) / 2;
function standing_lean() = asin(row_inset() / vertuo_track_height());
function standing_height() = vertuo_track_height() * cos(standing_lean());

assert(layout == "wall" || is_freestanding() || layout == "test_track",
       "Select a valid layout from the Customizer.");
assert(layout != "freestanding" ||
       (freestanding_box_width >= 0 && freestanding_box_length >= 0),
       "Box dimensions must be positive, or zero for automatic sizing.");
assert(layout != "freestanding" || freestanding_box_width == 0 ||
       box_x() >= array_span(x_tracks)+2*feed_flare_each_side,
       str("Box width must fit the unchanged tracks and feed flares: at least ",
           array_span(x_tracks)+2*feed_flare_each_side," mm."));
assert(layout != "freestanding" || freestanding_box_length == 0 ||
       box_y() >= array_span(y_tracks)+2*feed_flare_each_side,
       str("Box length must fit the unchanged tracks and feed flares: at least ",
           array_span(y_tracks)+2*feed_flare_each_side," mm."));
assert(!is_freestanding() ||
       (box_x() > 2*box_wall && box_y() > 2*box_wall
        && box_x() >= 2*leg_size && box_y() >= 2*leg_size
        && row_end_margin >= 0 && row_foot_outset >= 0),
       "Stand must fit the hollow box and legs; row margins must be nonnegative.");
assert(!is_freestanding() || standing_layout == "four_sided" ||
       (row_top_depth > 2*max(box_wall,back_thickness)
        && row_top_depth <= row_stand_depth
        && row_inset() < vertuo_track_height()*sin(20)),
       "Top must clear the opposing walls, be no deeper than the base, and keep lean below 20 degrees.");
assert(positive_integer(pods_per_track) && positive_integer(wall_tracks)
       && positive_integer(x_tracks) && positive_integer(y_tracks),
       "Pod and track counts must be positive integers.");
assert(rim_diameter > rim_inner_diameter && rim_inner_diameter > 0
       && rim_thickness > 0 && diameter_clearance > 0
       && inner_diameter_clearance > 0 && thickness_clearance > 0);
assert(lip_overlap > diameter_clearance / 2
       && lip_overlap < (rim_diameter - rim_inner_diameter + diameter_clearance) / 2,
       "Lip must capture the outer rim while clearing the inner rim/body.");
assert(rail_wall > 0 && back_thickness > 0 && lip_thickness > 0
       && bottom_stop_height > 0 && bottom_lip_extension >= 0 && pod_pitch_buffer >= 0 && track_spacing >= 0);
assert(release_fraction >= 0.5 && release_fraction <= 0.6,
       "Keep release close to the bottom pod center, leaving upper rim capture.");
// A circular rim only touches the lips near its widest part. Merely ending
// the opening below the rim's top would NOT ensure that the pod is retained.
assert(release_height() < bottom_stop_height + rim_diameter/2
       + sqrt(pow(rim_diameter/2,2)-pow((slot_width()-2*lip_overlap)/2,2)) - 0.5,
       "Release opening is too tall to retain the lowest circular rim.");
assert(groove_cutout_depth > 0 && groove_cutout_depth <= slot_depth()
       && groove_cutout_start_height >= bottom_stop_height
       && groove_cutout_start_height < vertuo_track_height(2),
       "Groove relief must fit the slot and preserve the bottom stop.");
assert(feed_height > 0 && feed_height < rim_diameter
       && feed_flare_each_side >= 0 && feed_extra_slot_depth >= 0);
assert(!wall_mounts || (mount_tab_width > mount_hole_diameter + 4
       && mount_corner_radius >= 0
       && mount_hole_above_top > mount_hole_diameter / 2 + 2
       && mount_tab_height > mount_hole_above_top + mount_hole_diameter / 2 + 2));
assert(box_wall > 0 && leg_height >= foot_thickness
       && foot_thickness > 0 && foot_corner_radius >= 0
       && leg_size > 0 && foot_outset >= 0 && corner_margin >= 0);

// Local axes: rim plane X/Z; back at Y=0; capsule dome points toward -Y.
// Rail profiles are solid L sections, leaving the rim groove unobstructed.
module rail_profile(side, flare = 0, extra_depth = 0, with_lip = true) {
    mirror([side < 0 ? 1 : 0, 0, 0]) {
        translate([slot_width()/2 + flare, -slot_depth() - extra_depth, 0])
            cube([rail_wall, slot_depth() + extra_depth + back_thickness, eps]);
        if (with_lip)
            translate([slot_width()/2 + flare - lip_overlap,
                       -slot_depth() - extra_depth - lip_thickness, 0])
                cube([rail_wall + lip_overlap, lip_thickness + eps, eps]);
    }
}

module straight_rail(side, z0, z1, with_lip = true) {
    hull() {
        translate([0,0,z0]) rail_profile(side, with_lip=with_lip);
        translate([0,0,z1-eps]) rail_profile(side, with_lip=with_lip);
    }
}

// Continuous mounting header in the backing plane; feed channels remain open.
module wall_header(h, n = 1) {
    tab_start = array_span(n)/2 + feed_flare_each_side - 2;
    half_width = tab_start + mount_tab_width;
    r = min(mount_corner_radius,mount_tab_width/2,(mount_tab_height+6)/2);
    difference() {
        if (r == 0)
            translate([-half_width,0,h-6])
                cube([2*half_width,back_thickness,mount_tab_height+6]);
        else
            hull()
                for (x=[-half_width+r,half_width-r],
                     z=[h-6+r,h+mount_tab_height-r])
                    translate([x,0,z]) rotate([-90,0,0])
                        cylinder(r=r,h=back_thickness);
        for (side=[-1,1])
            translate([side*(tab_start+mount_tab_width/2),-eps,h+mount_hole_above_top])
                rotate([-90,0,0])
                    cylinder(d=mount_hole_diameter,h=back_thickness+2*eps);
    }
}
// Reusable track module. Height is computed by vertuo_track_height(n).
module vertuo_track(n = pods_per_track, mounts = false) {
    h = vertuo_track_height(n);
    flare_start = h - feed_height;
    difference() {
    union() {
        translate([-track_width()/2,0,0])
            cube([track_width(),back_thickness,flare_start+eps]);
        hull() {
            translate([-track_width()/2,0,flare_start])
                cube([track_width(),back_thickness,eps]);
            translate([-track_width()/2-feed_flare_each_side,0,h-eps])
                cube([track_width()+2*feed_flare_each_side,back_thickness,eps]);
        }
        for (side = [-1,1]) {
            straight_rail(side,0,release_height(),false);
            straight_rail(side,release_height(),flare_start);
            hull() {
                translate([0,0,flare_start]) rail_profile(side);
                translate([0,0,h-eps])
                    rail_profile(side,feed_flare_each_side,feed_extra_slot_depth);
            }
        }
        // A ledge stops the bottom rim; the front above it is open for tilt-out.
        translate([-track_width()/2,-slot_depth()-lip_thickness-bottom_lip_extension,0])
            cube([track_width(),slot_depth()+lip_thickness+back_thickness+bottom_lip_extension,
                  bottom_stop_height]);
        if (mounts)
            wall_header(h);
    }
        // Square grooves behind both retaining lips, above the bottom stop.
        // Rails extend forward to preserve lip thickness with the deeper slot.
        union() {
            for (side = [-1,1])
                mirror([side < 0 ? 1 : 0,0,0])
                    translate([slot_width()/2-lip_overlap-eps,-slot_depth(),groove_cutout_start_height])
                        cube([lip_overlap+eps,groove_cutout_depth,h-groove_cutout_start_height+eps]);
        }
    }
    if (show_capsules && $preview)
        for (i = [0:n-1])
            translate([0,-thickness_clearance/2,
                       bottom_stop_height+rim_diameter/2+i*rim_diameter])
                preview_capsule();
}

module preview_capsule() {
    // Ghost geometry, never part of exported manufacturing geometry.
    %color("gold",0.45) rotate([90,0,0]) {
        cylinder(d=rim_diameter,h=rim_thickness);
        translate([0,0,rim_thickness])
            cylinder(d1=rim_inner_diameter,d2=22,h=capsule_body_depth);
    }
}

module wall_array() {
    h = vertuo_track_height();
    union() {
        for (i=[0:wall_tracks-1])
            translate([track_center(i,wall_tracks),0,0])
                vertuo_track();
        if (wall_mounts)
            wall_header(h, wall_tracks);
        // Shared backing connects multiple tracks into one printable part.
        if (wall_tracks > 1)
            translate([-array_span(wall_tracks)/2,0,0])
                cube([array_span(wall_tracks),back_thickness,h-feed_height]);
    }
}

// A depth-tapered prism with unchanged left-to-right width.
module depth_prism(width, base_depth, top_depth, height) {
    hull() {
        translate([-width/2,-base_depth/2,0]) cube([width,base_depth,eps]);
        translate([-width/2,-top_depth/2,height-eps]) cube([width,top_depth,eps]);
    }
}

// Rounded rectangle with unchanged overall dimensions and a flat underside.
module rounded_foot(width, depth) {
    r = min(foot_corner_radius, width/2, depth/2);
    if (r == 0)
        cube([width,depth,foot_thickness],center=true);
    else
        hull()
            for (sx=[-1,1],sy=[-1,1])
                translate([sx*(width/2-r),sy*(depth/2-r),0])
                    cylinder(r=r,h=foot_thickness,center=true);
}

module standing_array() {
    bx = box_x();
    by = box_y();
    h = standing_height();
    lean = standing_lean();
    top_depth = by - 2*row_inset();
    zbase = leg_height;
    foot_y = standing_layout == "four_sided" ? foot_outset : row_foot_outset;
    union() {
        // Support walls only: open at BOTH top and bottom for every stand.
        // At zero lean this produces the original rectangular side walls.
        translate([0,0,zbase])
            difference() {
                depth_prism(bx,by,top_depth,h);
                // Extend the cavity through both ends along the same taper.
                translate([0,0,-eps])
                    depth_prism(bx-2*box_wall,by-2*box_wall+2*eps*tan(lean),
                                top_depth-2*box_wall-2*eps*tan(lean),h+2*eps);
            }
        for (side=[-1,1]) {
            if (standing_layout != "single_row" || side == -1)
                for (i=[0:x_tracks-1])
                    translate([track_center(i,x_tracks),side*by/2,zbase])
                        rotate([0,0,side==-1 ? 0 : 180])
                            rotate([-lean,0,0]) vertuo_track();
            if (standing_layout == "four_sided")
                for (i=[0:y_tracks-1])
                    translate([side*bx/2,track_center(i,y_tracks),zbase])
                        rotate([0,0,side==1 ? 90 : -90]) vertuo_track();
        }
        for (sx=[-1,1],sy=[-1,1]) {
            // Start legs on the feet so their square corners do not fill
            // the rounded footprint at countertop level.
            translate([sx*(bx/2-leg_size/2),sy*(by/2-leg_size/2),foot_thickness-eps])
                translate([-leg_size/2,-leg_size/2,0])
                    cube([leg_size,leg_size,leg_height-foot_thickness+2*eps]);
            // Broad feet extend outward; all four contact the same Z=0 plane.
            translate([sx*(bx/2-leg_size/2+foot_outset/2),
                       sy*(by/2-leg_size/2+foot_y/2),foot_thickness/2])
                rounded_foot(leg_size+foot_outset,leg_size+foot_y);
        }
    }
}

echo(layout=layout, track_height_mm=vertuo_track_height(layout=="test_track" ? 2 : pods_per_track),
     rim_channel_width_mm=slot_width(),
     rim_slot_mm=slot_depth(), front_opening_mm=slot_width()-2*lip_overlap,
     total_tracks=is_freestanding() ? standing_track_count() : layout=="wall" ? wall_tracks : 1);
if (is_freestanding()) {
    echo(standing_layout=standing_layout,box_width_mm=box_x(),box_depth_mm=box_y(),
         box_top_depth_mm=box_y()-2*row_inset(),track_lean_degrees=standing_lean(),
         overall_height_mm=leg_height+standing_height());
    standing_array();
} else if (layout=="test_track") {
    vertuo_track(2,false);
} else {
    wall_array();
}
