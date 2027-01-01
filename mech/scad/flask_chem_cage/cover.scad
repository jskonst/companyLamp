include <common.scad>
module cover_plan(){
    // Fine honeycomb bonded into the edge around its entire perimeter.
    union(){
        supports();
        honeycomb(frame_w-frame_rail,frame_w-frame_rail,cell_r,mesh_bond);
        circle(d=hole_d+10);
    }
}
module cover(){
    difference(){
        linear_extrude(top_t) intersection(){cover_plan();rounded_square(frame_w,3);}
        translate([0,0,-.1]) cylinder(h=top_t+.2,d=hole_d);
        fastener_locations(){
            translate([0,0,-.1]) cylinder(h=top_t+.2,d=bolt_d,$fn=40);
            translate([0,0,top_t-lid_head_depth]) cylinder(h=lid_head_depth+.1,d=head_d,$fn=40);
        }
        tab_recess(tab_h+.2,-.1);
    }
}
if(is_undef(assembly_mode)||!assembly_mode) cover();
