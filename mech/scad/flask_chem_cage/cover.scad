include <common.scad>
// Mesh: perimeter + concentric hexagonal web and central neck collar.
function hexp(r,i)=[r*cos(30+60*i),r*sin(30+60*i)];
module hex_web(r,w){for(i=[0:5]) capsule(hexp(r,i),hexp(r,(i+1)%6),w);}
module cover_plan(){
    union(){
        supports();
        circle(d=hole_d+12);
        hex_web(frame_w*.34,bond+1);
        hex_web(frame_w*.46,bond+1);
        for(i=[0:5]) {
            capsule(hexp(hole_d*.3,i),hexp(frame_w*.46,i),bond+1);
            capsule(hexp(frame_w*.46,i),[sign(hexp(frame_w*.46,i).x)*(frame_w/2-frame_rail/2),hexp(frame_w*.46,i).y],bond+1);
        }
        for(a=[0,90,180,270]) rotate(a) capsule([0,0],[post_c,post_c],brace);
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
