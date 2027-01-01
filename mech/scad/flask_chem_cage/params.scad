// Nominal dimensions in mm; measure actual glass before printing.
// Shared by every separately printable part and assembly.
/* [Flask] */
bulb_d = 100;
neck_d = 25;
neck_lip_d = 30; // maximum outer diameter of any rolled rim
neck_start = 95; // from bottom of glass to straight neck
neck_length = 40;
/* [Stand] */
bottom_clear = 6;
wall_clear = 3.5;
panel_t = 3.0;
panel_fit = 0.25;
rail = 4.5;
bond = 3.2;
base_t = 6;
seat_h = 13;
seat_pad = 1.2;
top_t = 4.5;
lid_offset = 4;  // lower face of lid above straight neck start
neck_clear = 1.5; // radial clearance from widest rim
post_core = 14;
post_end = 18;
post_boss_h = 7;
post_taper_h = 4;
slot_depth = 3.5;
frame_rail = 7;
brace = 7;
/* [Hardware: measure actual inserts] */
bolt_d = 3.4; // M3 clearance bore
head_d = 6.5;
base_head_depth = 2.5;
lid_head_depth = 2;
insert_d = 4.2;
insert_depth = 5.7;
/* [Details] */
lid_vented = false; // false: solid cover with one central crucible/neck opening
logo_text = "ИГХТУ";
logo_size = 3.8;
/* [Hidden] */
$fn=64;
R=bulb_d/2;
glass_cz=bottom_clear+R;
lid_z=bottom_clear+neck_start+lid_offset;
post_h=lid_z-base_t;
post_c=R+wall_clear+panel_t/2;
frame_w=2*(post_c+post_end/2+1.5);
panel_w=2*(post_c-post_core/2+slot_depth-panel_fit);
panel_h=post_h-2*panel_fit;
slot_w=panel_t+2*panel_fit;
hole_d=max(neck_lip_d,neck_d)+2*neck_clear;
seat_inner=sqrt(max(0,pow(R+seat_pad,2)-pow(glass_cz-seat_h,2)));
seat_outer=seat_inner+4.0;

assert(bulb_d>=60 && neck_d>=8 && neck_lip_d>=neck_d && neck_lip_d<bulb_d*.65,"Measure glass");
assert(neck_start>=bulb_d*.74 && neck_start<=bulb_d*1.1 && neck_length>lid_offset+top_t+5,"Measure straight neck");
assert(post_end>=post_core && post_core/2-slot_depth>0,"Corner slots require enough wall");
assert(post_end/2>insert_d/2+2 && post_core/2-slot_depth>=insert_d/2+1.2,"Groove too close to insert");
assert(post_boss_h>=insert_depth+.6 && post_h>2*(post_boss_h+post_taper_h),"Corner too short");
assert(base_t>base_head_depth+2 && top_t>lid_head_depth+2,"Bolt shoulder too thin");
assert(slot_w<post_core-3 && panel_t>=2.6 && rail>=bond && panel_fit>=0.15,"Panel dimensions");
assert(base_t<seat_h && seat_h<glass_cz && seat_outer<post_c-6,"Seat dimensions");
assert(hole_d<frame_w-2*frame_rail-15,"Opening too large");
