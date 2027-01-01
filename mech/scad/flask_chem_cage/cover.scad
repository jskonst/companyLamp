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
        if(upper_attachment=="m3") fastener_locations(){
            translate([0,0,-.1]) cylinder(h=top_t+.2,d=bolt_d,$fn=40);
            translate([0,0,top_t-lid_head_depth]) cylinder(h=lid_head_depth+.1,d=head_d,$fn=40);
        }
        tab_recess(tab_h+.2,-.1);
        if(upper_attachment=="snap"){
            snap_locations(true) translate([0,0,-.1]) linear_extrude(top_t+.2) snap_cutout();
            snap_locations(true) translate([snap_locator_x-snap_x,0,-.1]) linear_extrude(tab_h+.2)
                square([tab_w+2*panel_fit,panel_t+2*panel_fit],center=true);
            snap_locations(false) translate([0,0,-.1]) linear_extrude(tab_h+.2)
                square([tab_w+2*panel_fit,panel_t+2*panel_fit],center=true);
        }
    }
}
if(is_undef(assembly_mode)||!assembly_mode) cover();
