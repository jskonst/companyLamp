// Small matching test coupon. Export part="wall" and part="lid" separately.
assembly_mode=true;
include <wall.scad>
include <cover.scad>
part="wall"; // [wall,lid]
if(part=="wall")
    translate([-snap_x,-panel_h/2+snap_receiver_h+4,panel_t/2])
        intersection(){
            // Reinforced sample with exactly the real matching recess.
            difference(){
                union(){
                    translate([snap_x-12,panel_h/2-snap_receiver_h-4,-panel_t/2])
                        cube([24,snap_receiver_h+4,panel_t]);
                    receiver_boss();
                }
                receiver_pocket();
            }
            translate([snap_x-12,panel_h/2-snap_receiver_h-4,-panel_t/2-.1])
                cube([24,snap_receiver_h+4.1,snap_receiver_t+.2]);
        }
else if(part=="lid")
    translate([snap_length/2,0,top_t]) rotate([180,0,0])
        difference(){
            union(){
                linear_extrude(top_t) union(){
                    difference(){
                        translate([-snap_length-5,-8]) square([snap_length+14,18]);
                        spring_clearance();
                    }
                    spring_plan();
                }
                hidden_hook();
            }
            for(x=[-2,0,2]) translate([x-.25,snap_deflect-1.8,top_t-.65]) cube([.5,3.6,.8]);
        }
