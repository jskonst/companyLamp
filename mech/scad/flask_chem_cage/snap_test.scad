// Print these two small cutouts to tune snap_clear on your printer.
// Export part="wall" and part="lid" separately. Use the same PETG and settings.
assembly_mode=true;
include <wall.scad>
include <cover.scad>
part="wall"; // [wall,lid]
if(part=="wall"){
    root=panel_h/2-snap_length;
    translate([-snap_x,-root+8,0]) linear_extrude(panel_t)
        union(){
            // Representative solid periphery with exact production cutout.
            difference(){
                translate([snap_x,root+(snap_length-8)/2])
                    square([snap_gap+12,snap_length+8],center=true);
                translate([snap_x,panel_h/2-snap_length/2+.1])
                    square([snap_gap,snap_length+.2],center=true);
            }
            clip_plan();
        }
}
else if(part=="lid")
    translate([-panel_center-snap_x,post_c,0])
    intersection(){
        cover();
        translate([panel_center+snap_x-14,-post_c-7,-.1]) cube([28,14,top_t+.2]);
    }
