// Base: print flat, bottom face down. One piece.
include <common.scad>
module base_plan(){
    union(){
        difference(){
            rounded_square(frame_w,3);
            rounded_square(frame_w-2*frame_rail,2);
        }
        circle(r=seat_outer+1.4);
        for(x=[-post_c,post_c],y=[-post_c,post_c]){
            capsule([0,0],[x,y],brace);
            translate([x,y]) rounded_square(post_end+2,2);
        }
    }
}
module base(){
    difference(){
        union(){
            linear_extrude(base_t) base_plan();
            translate([0,0,base_t-0.1])
                cylinder(h=seat_h-base_t+0.1,r1=seat_outer+1,r2=seat_outer);
        }
        translate([0,0,glass_cz]) sphere(r=R+seat_pad);
        corner_locations(){
            translate([0,0,-0.1]) cylinder(h=base_t+0.2,d=bolt_d,$fn=40);
            translate([0,0,-0.1]) cylinder(h=base_head_depth+0.1,d=head_d,$fn=40);
        }
    }
    if(logo_text!=""){
        translate([0,-frame_w/2+frame_rail/2,base_t-0.05])
            linear_extrude(0.65)
                text(logo_text,size=logo_size,halign="center",valign="center",
                     font="DejaVu Sans:style=Bold");
    }
}
if(is_undef(assembly_mode) || !assembly_mode) base();
