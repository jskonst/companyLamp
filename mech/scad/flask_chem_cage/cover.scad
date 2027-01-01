// Cover with central opening: print flat, bottom face down.
include <common.scad>
module cover_plan(){
    if(!lid_vented) rounded_square(frame_w,3);
    else union(){
        difference(){rounded_square(frame_w,3);rounded_square(frame_w-2*frame_rail,2);}
        circle(d=hole_d+16);
        for(x=[-post_c,post_c],y=[-post_c,post_c]){
            capsule([0,0],[x,y],brace+1);
            translate([x,y]) rounded_square(post_end+2,2);
        }
    }
}
module cover(){
    difference(){
        linear_extrude(top_t) cover_plan();
        translate([0,0,-0.1]) cylinder(h=top_t+0.2,d=hole_d);
        corner_locations(){
            translate([0,0,-0.1]) cylinder(h=top_t+0.2,d=bolt_d,$fn=40);
            translate([0,0,top_t-lid_head_depth]) cylinder(h=lid_head_depth+0.1,d=head_d,$fn=40);
        }
    }
}
if(is_undef(assembly_mode) || !assembly_mode) cover();
