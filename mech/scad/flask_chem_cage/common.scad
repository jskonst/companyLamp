include <params.scad>
module rounded_square(w,r=2) {
    hull() for(x=[-w/2+r,w/2-r],y=[-w/2+r,w/2-r])
        translate([x,y]) circle(r=r,$fn=24);
}
module capsule(p,q,w) { hull() for(v=[p,q]) translate(v) circle(d=w,$fn=16); }
module rim(){difference(){rounded_square(frame_w,3);rounded_square(frame_w-2*frame_rail,2);}}
module fastener_locations(){
    for(a=[0,90,180,270]) rotate([0,0,a]) translate([panel_center+boss_x,-post_c+boss_out,0]) children();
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
// Flat-top hexagonal lattice. Adjacent cells share complete edges.
function cell_point(c,r,i)=c+[r*cos(60*i),r*sin(60*i)];
module honeycomb(w,h,r,line){
    intersection(){
        square([w,h],center=true);
        union(){
            for(i=[-ceil(w/(3*r))-1:ceil(w/(3*r))+1])
                for(j=[-ceil(h/(sqrt(3)*r))-1:ceil(h/(sqrt(3)*r))+1])
                    let(c=[i*1.5*r,(j+(abs(i)%2)/2)*sqrt(3)*r])
                        for(k=[0:5]) capsule(cell_point(c,r,k),cell_point(c,r,(k+1)%6),line);
        }
    }
}
function uses_snap(p)=p=="hex_network"||p=="aspirin";
module snap_locations(active=true){
    for(a=[0,90,180,270])
        if((a%180==0)==active)
            rotate([0,0,a]) translate([panel_center+snap_x,-post_c,0]) children();
}
module snap_cutout(){
    // Asymmetric slot permits travel to the left without binding.
    translate([-snap_travel/2,0]) square([snap_w+snap_travel+2*snap_clear,panel_t+2*snap_clear],center=true);
}
