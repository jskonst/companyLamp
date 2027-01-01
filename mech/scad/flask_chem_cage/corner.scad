// Print four identical corner columns upright, with brim as needed.
// Install M3 heat-set inserts from both ends of each column.
include <common.scad>
module post_section(z,w,h=0.1){
    translate([0,0,z]) linear_extrude(h) rounded_square(w,1.8);
}
module corner(){
    difference(){
        union(){
            post_section(0,post_end,post_boss_h);
            hull(){
                post_section(post_boss_h-0.1,post_end);
                post_section(post_boss_h+post_taper_h,post_core);
            }
            post_section(post_boss_h+post_taper_h-0.1,post_core,
                         post_h-2*(post_boss_h+post_taper_h)+0.2);
            hull(){
                post_section(post_h-post_boss_h-post_taper_h,post_core);
                post_section(post_h-post_boss_h,post_end);
            }
            post_section(post_h-post_boss_h,post_end,post_boss_h);
        }
        // Open slots point toward the centre of the cage in assembly.
        translate([-post_end/2-0.2,-slot_w/2,-0.1])
            cube([post_end/2-post_core/2+slot_depth+0.2,slot_w,post_h+0.2]);
        translate([-slot_w/2,-post_end/2-0.2,-0.1])
            cube([slot_w,post_end/2-post_core/2+slot_depth+0.2,post_h+0.2]);
        // Blind insert bores separated from the wall slots.
        translate([0,0,-0.1]) cylinder(h=insert_depth+0.1,d=insert_d,$fn=40);
        translate([0,0,post_h-insert_depth]) cylinder(h=insert_depth+0.1,d=insert_d,$fn=40);
    }
}
if(is_undef(assembly_mode) || !assembly_mode) corner();
