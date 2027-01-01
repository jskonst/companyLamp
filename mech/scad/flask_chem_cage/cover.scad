include <common.scad>
module cover_plan(){
    union(){
        supports();
        honeycomb(frame_w-frame_rail,frame_w-frame_rail,cell_r,mesh_bond);
        circle(d=hole_d+10);
    }
}
// Local x is parallel to edge; +y is release towards centre.
module spring_clearance(){
    // Clear the arm, flush finger pad and its entire inward stroke.
    translate([-snap_length+1.5,-snap_pad_y/2-1.3])
        square([snap_length+snap_pad_x/2+.5,snap_pad_y+snap_travel+2.6]);
}
module spring_plan(){
    union(){
        capsule([-snap_length,0],[0,snap_deflect],snap_w);
        // Wide fixed root rooted to solid rim outside the relief.
        translate([-snap_length,-1.7]) square([5,6],center=true);
        translate([0,snap_deflect]) square([snap_pad_x,snap_pad_y],center=true);
    }
}
module hidden_hook(){
    // Cross section is Y,Z. Remains beneath flush pad. Invert lid to print.
    translate([0,snap_deflect,0])
        multmatrix([[0,0,1,0],[1,0,0,0],[0,1,0,0],[0,0,0,1]])
            linear_extrude(snap_hook_w,center=true)
                polygon([[-snap_w/2,.12],[-snap_w/2,-snap_shoulder],
                    [-snap_w/2-snap_hook,-snap_shoulder],
                    [-snap_w/2-snap_hook,-snap_shoulder-.7],
                    [-snap_w/2,-snap_depth],[snap_w/2,-snap_depth],[snap_w/2,.12]]);
}
module cover(){
    difference(){
        union(){
            linear_extrude(top_t) intersection(){
                difference(){
                    cover_plan();
                    if(upper_attachment=="snap") snap_clip_locations() spring_clearance();
                }
                rounded_square(frame_w,3);
            }
            if(upper_attachment=="snap") snap_clip_locations(){
                linear_extrude(top_t) spring_plan();
                hidden_hook();
            }
        }
        translate([0,0,-.1]) cylinder(h=top_t+.2,d=hole_d);
        if(upper_attachment=="m3") fastener_locations(){
            translate([0,0,-.1]) cylinder(h=top_t+.2,d=bolt_d,$fn=40);
            translate([0,0,top_t-lid_head_depth]) cylinder(h=lid_head_depth+.1,d=head_d,$fn=40);
        }
        tab_recess(tab_h+.2,-.1);
        if(upper_attachment=="snap"){
            upper_locator_locations() translate([0,0,-.1]) linear_extrude(tab_h+.2)
                square([tab_w+2*panel_fit,panel_t+2*panel_fit],center=true);
            // Flush thumb grip on top (recessed grooves, no raised catch).
            snap_clip_locations() for(x=[-2,0,2]) translate([x-.25,snap_deflect-1.8,top_t-.65])
                cube([.5,3.6,.8]);
        }
    }
}
module printable_cover(){
    if(upper_attachment=="snap") translate([0,0,top_t]) rotate([180,0,0]) cover();
    else cover();
}
if(is_undef(assembly_mode)||!assembly_mode) printable_cover();
