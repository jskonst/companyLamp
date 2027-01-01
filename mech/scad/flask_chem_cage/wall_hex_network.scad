// Independently printable hex_network panel. Shared dimensions in params.scad.
assembly_mode = true;
include <wall.scad>
translate([0,0,panel_t/2]) wall("hex_network");
