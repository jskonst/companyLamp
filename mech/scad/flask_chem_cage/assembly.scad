// Assembly view. No old flask files modified. Export individual parts separately.
assembly_mode = true;
include <base.scad>
include <corner.scad>
include <cover.scad>
include <wall.scad>
show_glass = true;
show_hardware = true;
explode = 0;
patterns=["benzene","naphthalene","anthracene","hex_network"];
module glass(){
    union(){
        intersection(){
            translate([0,0,glass_cz]) sphere(r=R,$fn=96);
            translate([-R-1,-R-1,bottom_clear])
                cube([2*R+2,2*R+2,neck_start]);
        }
        translate([0,0,bottom_clear+neck_start-0.5])
            cylinder(h=neck_length+0.5,d=neck_d,$fn=96);
        translate([0,0,bottom_clear+neck_start+neck_length-2])
            cylinder(h=2,d=neck_lip_d,$fn=96);
    }
}
module hardware(){
    color([0.72,0.73,0.74])
    corner_locations(){
        translate([0,0,0.1]) cylinder(d=head_d-0.4,h=base_head_depth-0.3,$fn=24);
        translate([0,0,lid_z+top_t-lid_head_depth+explode])
            cylinder(d=head_d-0.4,h=lid_head_depth+0.3,$fn=24);
    }
}
color("#373b3a") base();
for(a=[0,90,180,270]){
    color("#373b3a") rotate([0,0,a]) translate([post_c+explode/2,post_c+explode/2,base_t]) corner();
    color("#727d70") rotate([0,0,a])
        translate([0,-post_c-explode/2,base_t+post_h/2])
        rotate([90,0,0]) wall(patterns[a/90]);
}
color("#373b3a") translate([0,0,lid_z+explode]) cover();
if(show_hardware) hardware();
if(show_glass) %glass();
echo("Nominal mm",footprint=frame_w,stand_top=lid_z+top_t,panel=[panel_w,panel_h,panel_t],
     lid_opening=hole_d,glass_neck_top=bottom_clear+neck_start+neck_length);
