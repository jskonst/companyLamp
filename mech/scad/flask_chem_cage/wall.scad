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
                if(logo_text!="") translate([0,faculty_text!=""?4:0]) text(logo_text,size=logo_size,halign="center",valign="center",font="DejaVu Sans:style=Bold");
                if(faculty_text!="") translate([0,-4.5]) text(faculty_text,size=logo_size*.85,halign="center",valign="center",font="DejaVu Sans:style=Bold");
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
// The lid hook engages a blind internal recess in a short rigid wall boss.
module receiver_boss(){
    translate([snap_x-snap_receiver_w/2,panel_h/2-snap_receiver_h,-panel_t/2])
        cube([snap_receiver_w,snap_receiver_h,snap_receiver_t]);
    // Local planar reinforcement ties boss to the top rail.
}
module receiver_pocket(){
    translate([snap_x-snap_hook_w/2-snap_clear,panel_h/2-snap_depth+.25,
        snap_receiver_t-panel_t/2-snap_hook-.2])
        cube([snap_hook_w+2*snap_clear,snap_depth-snap_shoulder,
            snap_hook+.4]);
}
module ordinary_panel_plan(pattern){
    union(){
        frame();
        decorated_network(pattern);
        for(s=[-1,1]) translate([tab_x,s*(panel_h/2+tab_h/2-.05)])
            square([tab_w,tab_h+.1],center=true);
        if(upper_attachment=="snap")
            translate([snap_locator_x,panel_h/2+tab_h/2-.05]) square([tab_w,tab_h+.1],center=true);
    }
}
module wall(pattern="benzene"){
    active=uses_snap(pattern);
    difference(){
        union(){
            linear_extrude(panel_t,center=true) ordinary_panel_plan(pattern);
            if(upper_attachment=="snap" && active) receiver_boss();
            for(s=[-1:2:1])
                if(s==-1 || upper_attachment=="m3")
                    translate([boss_x-boss_w/2,s==1?panel_h/2-boss_h:-panel_h/2,-panel_t/2])
                        cube([boss_w,boss_h,boss_t]);
        }
        if(upper_attachment=="snap" && active) receiver_pocket();
        for(s=[-1:2:1]) if(s==-1 || upper_attachment=="m3")
            translate([boss_x,s*(panel_h/2+.1),boss_out])
                rotate([s*90,0,0]) cylinder(h=insert_depth+.1,d=insert_d,$fn=40);
        engraving(pattern);
    }
}
if(is_undef(assembly_mode)||!assembly_mode) translate([0,0,panel_t/2]) wall(motif);
