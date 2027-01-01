// Four independent panels. Print flat. Use -D 'motif="naphthalene"' etc.
include <common.scad>
motif = "benzene"; // [benzene,naphthalene,anthracene,hex_network]
function hp(c,r,i)=c+[r*cos(30+60*i),r*sin(30+60*i)];
module ring(c,r,double_bonds=false){
    for(i=[0:5]) capsule(hp(c,r,i),hp(c,r,(i+1)%6),bond);
    // Inner parallel bonds inspired by a Kekule drawing. Short end webs
    // connect each interior bar to the main ring for a single printed mesh.
    if(double_bonds) for(i=[0,2,4]){
        a=hp(c,r,i); b=hp(c,r,(i+1)%6);
        p=(a*0.72+b*0.28)*0.82+c*0.18;
        q=(a*0.28+b*0.72)*0.82+c*0.18;
        capsule(p,q,bond*.72);
        capsule(p,a*0.72+b*0.28,bond*.65);
        capsule(q,a*0.28+b*0.72,bond*.65);
    }
}
module frame(){
    difference(){
        square([panel_w,panel_h],center=true);
        square([panel_w-2*rail,panel_h-2*rail],center=true);
    }
}
module row_pattern(n,r,with_double=false){
    step=sqrt(3)*r;
    for(i=[0:n-1]){
        c=[(i-(n-1)/2)*step,0];
        ring(c,r,with_double);
        capsule(hp(c,r,1),[c.x,panel_h/2-rail/2],bond);
        capsule(hp(c,r,4),[c.x,-panel_h/2+rail/2],bond);
    }
    // Side supports on the outermost ring; leave the central motif visible.
    cL=[-(n-1)/2*step,0];
    cR=[(n-1)/2*step,0];
    for(s=[-1,1]){
        capsule(cL+[-sqrt(3)*r/2,s*r/2],[-panel_w/2+rail/2,s*panel_h*.22],bond);
        capsule(cR+[sqrt(3)*r/2,s*r/2],[panel_w/2-rail/2,s*panel_h*.22],bond);
    }
}
module network_pattern(){
    r=min(panel_w*.20,panel_h*.20);
    a=[-sqrt(3)*r/2,-r*.75]; b=[sqrt(3)*r/2,-r*.75]; c=[0,r*.75];
    for(p=[a,b,c]) ring(p,r);
    capsule(hp(c,r,1),[0,panel_h/2-rail/2],bond);
    capsule(hp(a,r,4),[a.x,-panel_h/2+rail/2],bond);
    capsule(hp(b,r,4),[b.x,-panel_h/2+rail/2],bond);
    capsule(hp(a,r,2),[-panel_w/2+rail/2,-panel_h*.08],bond);
    capsule(hp(b,r,0),[panel_w/2-rail/2,-panel_h*.08],bond);
    capsule(hp(c,r,2),[-panel_w/2+rail/2,panel_h*.34],bond);
    capsule(hp(c,r,0),[panel_w/2-rail/2,panel_h*.34],bond);
}
// Flat panel with two edge bosses on one end and two locator tabs
// on the other. The thickened bosses are printed on the same flat face.
module wall(pattern="benzene"){
    difference(){
        union(){
            linear_extrude(panel_t,center=true)
                union(){
                    frame();
                    if(pattern=="benzene") row_pattern(1,min(panel_h*.29,panel_w*.29),true);
                    else if(pattern=="naphthalene") row_pattern(2,min(panel_h*.25,panel_w*.215));
                    else if(pattern=="anthracene") row_pattern(3,min(panel_h*.21,panel_w*.142));
                    else if(pattern=="hex_network") network_pattern();
                    else assert(false,"Unknown motif");
                    for(s=[-1,1]) translate([tab_x,s*(panel_h/2+tab_h/2-.05)])
                        square([tab_w,tab_h+.1],center=true);
                    if(pattern=="benzene" && logo_text!="")
                        translate([0,-panel_h/2+rail+4]) square([logo_size*5,9],center=true);
                }
            for(s=[-1,1]) translate([boss_x-boss_w/2,s==1?panel_h/2-boss_h:-panel_h/2,-panel_t/2])
                cube([boss_w,boss_h,boss_t]);
            if(pattern=="benzene" && logo_text!="")
                translate([0,-panel_h/2+rail+4,panel_t/2-.05])
                    linear_extrude(.65) text(logo_text,size=logo_size,halign="center",valign="center",
                    font="DejaVu Sans:style=Bold");
        }
        // Horizontal blind insert pilot holes; use local heat-set inserts
        // through the upper/lower panel edge, never into glass.
        for(s=[-1,1]) translate([boss_x,s*(panel_h/2+.1),boss_out])
            rotate([s*90,0,0]) cylinder(h=insert_depth+.1,d=insert_d,$fn=40);
    }
}
if(is_undef(assembly_mode) || !assembly_mode)
    translate([0,0,panel_t/2]) wall(motif);
