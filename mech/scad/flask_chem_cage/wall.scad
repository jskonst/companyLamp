// No standalone posts. Local Z-positive is the interior in assembly,
// but prints boss-up on the bed; lettering recessed into exterior face.
include <common.scad>
motif="benzene"; // [benzene,caffeine,aspirin,hex_network]
include <molecules.scad>
module frame(){
    difference(){square([panel_w,panel_h],center=true);square([panel_w-2*rail,panel_h-2*rail],center=true);}
}
module plaque(){
    // Central rounded plaque with plenty of contact to the honeycomb.
    hull() for(x=[-min(panel_w*.34,35)+2,min(panel_w*.34,35)-2],y=[-plaque_h/2+2,plaque_h/2-2]) translate([x,y]) circle(r=2,$fn=24);
}
module engraving(p){
    // Exterior is local negative Z.
    translate([0,0,-panel_t/2-.05])
        linear_extrude(.8){
            if(p=="hex_network"){
                if(logo_text!="") text(logo_text,size=logo_size,halign="center",valign="center",font="DejaVu Sans:style=Bold");
            } else scale([mscale(p),mscale(p)]) molecule_letters(p);
        }
}
module decorated_network(p){
    if(p=="hex_network"){
        honeycomb(panel_w-rail,panel_h-rail,cell_r,mesh_bond);
        plaque();
    } else {
        f=mscale(p);
        difference(){
            honeycomb(panel_w-rail,panel_h-rail,cell_r,mesh_bond);
            square((ws(p)-[mesh_bond,mesh_bond])*f,center=true);
        }
        scale([f,f]) {window_rim(p);molecule_shape(p);}
    }
}
module wall(pattern="benzene"){
    difference(){
        union(){
            linear_extrude(panel_t,center=true)
                union(){
                    frame();
                    decorated_network(pattern);
                    for(s=[-1,1]) translate([tab_x,s*(panel_h/2+tab_h/2-.05)]) square([tab_w,tab_h+.1],center=true);
                }
            // Small bosses built into wall, oriented towards glass-free corners.
            for(s=[-1,1]) translate([boss_x-boss_w/2,s==1?panel_h/2-boss_h:-panel_h/2,-panel_t/2])
                cube([boss_w,boss_h,boss_t]);
        }
        for(s=[-1,1]) translate([boss_x,s*(panel_h/2+.1),boss_out])
            rotate([s*90,0,0]) cylinder(h=insert_depth+.1,d=insert_d,$fn=40);
        engraving(pattern);
    }
}
if(is_undef(assembly_mode)||!assembly_mode) translate([0,0,panel_t/2]) wall(motif);
