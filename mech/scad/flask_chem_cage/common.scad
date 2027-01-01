include <params.scad>
module rounded_square(w,r=2) {
    hull() for(x=[-w/2+r,w/2-r],y=[-w/2+r,w/2-r])
        translate([x,y]) circle(r=r,$fn=24);
}
module capsule(p,q,w) { hull() for(v=[p,q]) translate(v) circle(d=w,$fn=16); }
module rim(){difference(){rounded_square(frame_w,3);rounded_square(frame_w-2*frame_rail,2);}}
module fastener_locations(){
    for(a=[0,90,180,270]) rotate([0,0,a]) translate([panel_center+boss_x,-post_c-boss_out,0]) children();
}
module tab_locations(){
    for(a=[0,90,180,270]) rotate([0,0,a]) translate([panel_center+tab_x,-post_c,0]) children();
}
module supports(){
    rim();
    fastener_locations() rounded_square(boss_w+4,2);
    tab_locations() square([tab_w+4,panel_t+4],center=true);
}
module tab_recess(h,z){
    tab_locations() translate([0,0,z]) linear_extrude(h)
        square([tab_w+2*panel_fit,panel_t+2*panel_fit],center=true);
}
