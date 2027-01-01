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
// The tongue grows from the wall, printed on its flat face. No live hinge
// across layers. Press in -X to release. Two opposite walls have clips.
module clip_plan(){
    root=panel_h/2-snap_length;
    top=panel_h/2+top_t+snap_clear;
    union(){
        // reinforcement at fixed end, and brace into outer vertical rail
        translate([snap_x,root-snap_root_h/2]) square([snap_gap+3,snap_root_h],center=true);
        capsule([-panel_w/2+rail/2,root-2],[snap_x,root-2],snap_root_h);
        // continuous upright leaf and upward tapered insertion ramp
        translate([snap_x,0]) polygon([for(v=[
            [-snap_w/2,root-1],[snap_w/2,root-1],
            [snap_w/2,top],[snap_w/2+snap_hook,top],
            [snap_w/2+snap_hook,top+.65],
            [snap_w/2,top+snap_tip],
            [-snap_w/2,top+snap_tip]
        ]) [v.x-snap_deflect*min(1,max(0,(v.y-root)/snap_length)),v.y]]);
    }
}
module ordinary_panel_plan(pattern,active){
    difference(){
        union(){
            frame();
            decorated_network(pattern);
            for(s=[-1,1]) translate([tab_x,s*(panel_h/2+tab_h/2-.05)]) square([tab_w,tab_h+.1],center=true);
            // Independent rigid locator on every wall, clear of active clip.
            if(upper_attachment=="snap")
                translate([active?snap_locator_x:snap_x,panel_h/2+tab_h/2-.05]) square([tab_w,tab_h+.1],center=true);
        }
        // Free the cantilever from the surrounding lattice.
        if(upper_attachment=="snap" && active)
            translate([snap_x,panel_h/2-snap_length/2+.1]) square([snap_gap,snap_length+.2],center=true);
    }
    if(upper_attachment=="snap" && active) clip_plan();
}
module wall(pattern="benzene"){
    active=uses_snap(pattern);
    difference(){
        union(){
            linear_extrude(panel_t,center=true) ordinary_panel_plan(pattern,active);
            // Lower M3 boss retained on all walls; upper only in legacy mode.
            for(s=[-1:2:1])
                if(s==-1 || upper_attachment=="m3")
                    translate([boss_x-boss_w/2,s==1?panel_h/2-boss_h:-panel_h/2,-panel_t/2])
                        cube([boss_w,boss_h,boss_t]);
        }
        for(s=[-1:2:1]) if(s==-1 || upper_attachment=="m3")
            translate([boss_x,s*(panel_h/2+.1),boss_out])
                rotate([s*90,0,0]) cylinder(h=insert_depth+.1,d=insert_d,$fn=40);
        engraving(pattern);
    }
}
if(is_undef(assembly_mode)||!assembly_mode) translate([0,0,panel_t/2]) wall(motif);
