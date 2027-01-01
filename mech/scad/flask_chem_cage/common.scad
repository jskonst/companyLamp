// Shared geometry helpers. All parts import the same parameter file.
include <params.scad>
module rounded_square(w,r=2) {
    hull() for(x=[-w/2+r,w/2-r],y=[-w/2+r,w/2-r])
        translate([x,y]) circle(r=r,$fn=24);
}
module capsule(p,q,w) {
    hull() for(v=[p,q]) translate(v) circle(d=w,$fn=16);
}
module corner_locations() {
    for(x=[-post_c,post_c],y=[-post_c,post_c]) translate([x,y,0]) children();
}
module corner_bore() {
    translate([0,0,-0.1]) cylinder(h=base_t+top_t+0.2,d=bolt_d,$fn=40);
}
