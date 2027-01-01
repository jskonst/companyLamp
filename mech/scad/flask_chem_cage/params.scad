// Nominal dimensions in mm; measure actual glass before printing.
bulb_d=100;
neck_d=25;
neck_lip_d=30;
neck_start=95;
neck_length=40;
bottom_clear=6;
wall_clear=3.5;
panel_t=3;
panel_fit=.25;
rail=4.5;
cell_r=8.5;
mesh_bond=2.5;
plaque_h=21;
formula_scale=1;
molecule_bond=2.7;
double_separation=4.9;
formula_tie=1.8;
base_t=6;
seat_h=13;
seat_pad=1.2;
top_t=4.5;
lid_offset=4;
neck_clear=1.5;
frame_rail=8;
brace=6;
bolt_d=3.4;
head_d=6.5;
base_head_depth=2.5;
lid_head_depth=2;
insert_d=4.2;
insert_depth=5.7;
boss_w=11;
boss_t=8;
boss_h=10;
tab_w=8;
tab_h=2;
logo_text="ИГХТУ";
faculty_text="ОХиТ";
logo_size=7.7;
$fn=64;
R=bulb_d/2;
glass_cz=bottom_clear+R;
lid_z=bottom_clear+neck_start+lid_offset;
panel_h=lid_z-base_t;
post_c=R+wall_clear+panel_t/2;
panel_w=2*post_c-panel_fit;
panel_center=-(panel_t+panel_fit)/2;
boss_x=-panel_w/2+boss_w/2+panel_t+panel_fit;
boss_out=(boss_t-panel_t)/2;
tab_x=panel_w/2-9;
frame_w=2*(post_c+panel_t/2+2);
hole_d=max(neck_lip_d,neck_d)+2*neck_clear;
seat_inner=sqrt(max(0,pow(R+seat_pad,2)-pow(glass_cz-seat_h,2)));
seat_outer=seat_inner+4;
assert(bulb_d>=60 && neck_d>=8 && neck_lip_d>=neck_d && neck_lip_d<bulb_d*.65,"Measure glass");
assert(neck_start>=bulb_d*.74 && neck_start<=bulb_d*1.1 && neck_length>lid_offset+top_t+5,"Measure straight neck");
assert(panel_t>=2.6 && rail>=mesh_bond && panel_fit>=.15 && boss_w>=insert_d+4 && boss_t>=insert_d+3 && boss_h>=insert_depth+2,"Panel / insert dimensions");
assert(base_t>base_head_depth+2 && top_t>lid_head_depth+2,"Bolt shoulder too thin");
assert(base_t>tab_h && top_t>tab_h && base_t<seat_h && seat_h<glass_cz,"Seat/tab dimensions");
assert(hole_d<frame_w-2*frame_rail-15,"Opening too large");

assert(mesh_bond>=1.8 && mesh_bond<cell_r && cell_r<panel_w/5,"Honeycomb dimensions");
assert(logo_size<=plaque_h-2,"Plaque text height");
assert(formula_scale>=.7 && formula_scale<=1 && double_separation>molecule_bond && formula_tie>=1.6,"Formula motif dimensions");

// Two cover-mounted hidden catches, or legacy upper M3.
upper_attachment="snap"; // [snap,m3]
snap_w=3.0;           // lid in-plane spring width
snap_length=24;       // compliant beam length, parallel to edge
snap_hook=1.45;       // outward barb projection
snap_clear=.25;
snap_travel=snap_hook+.25;
snap_pad_x=8;
snap_pad_y=5.5;
snap_hook_w=6;
snap_receiver_t=6;
snap_receiver_h=12;
snap_receiver_w=12;
snap_shoulder=4.5;
snap_depth=8.8;
snap_x=-panel_w/2+30;  // wall-local pocket midpoint
snap_y=-post_c+snap_receiver_t-panel_t/2+snap_clear+snap_w/2;
snap_locator_x=boss_x; // rigid position independent of latch
snap_deflect=0; // preview only: 0...snap_travel, nominal print at 0
assert(upper_attachment=="snap"||upper_attachment=="m3","Upper attachment");
assert(snap_length>=20 && snap_w>=2.6 && snap_hook>snap_clear && snap_clear>=.15,"Snap dimensions");
assert(snap_deflect>=0 && snap_deflect<=snap_travel,"Snap preview deflection");
assert(panel_h>snap_receiver_h+12 && snap_receiver_t>panel_t && snap_receiver_w>snap_hook_w+2*snap_clear,"Catch receiver dimensions");
assert(panel_center+snap_x-snap_length>-frame_w/2+3,"Catch anchor inside rim");
