include <common.scad>
module base_plan(){
    union(){
        supports();
        circle(r=seat_outer+1.4);
        for(a=[0,90,180,270]) rotate(a)
            capsule([0,0],[post_c,post_c],brace);
    }
}
module base(){
    difference(){
        union(){
            linear_extrude(base_t) intersection(){base_plan();rounded_square(frame_w,3);}
            translate([0,0,base_t-.1]) cylinder(h=seat_h-base_t+.1,r1=seat_outer+1,r2=seat_outer);
        }
        translate([0,0,glass_cz]) sphere(r=R+seat_pad);
        fastener_locations(){
            translate([0,0,-.1]) cylinder(h=base_t+.2,d=bolt_d,$fn=40);
            translate([0,0,-.1]) cylinder(h=base_head_depth+.1,d=head_d,$fn=40);
        }
        tab_recess(tab_h+.2,base_t-tab_h-.1);
    }
}
if(is_undef(assembly_mode)||!assembly_mode) base();
