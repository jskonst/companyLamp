// Planar skeletal formula data; C vertices implicit, heteroatom pads labeled.
// Benzene: Kekule ring. Aspirin: ortho acetoxybenzoic acid.
// Caffeine: 1,3,7-trimethylpurine-2,6-dione (one Kekule assignment).
function bv(i)=18*[cos(60*i),sin(60*i)];
function av(i)=[-14,-8]+14*[cos(60*i),sin(60*i)];
function mp(p) =
    p=="benzene" ? [for(i=[0:5])bv(i)] :
    p=="aspirin" ? concat([for(i=[0:5])av(i)],[[13,-8],[13,-21],[26,-8],[-1,17],[12,17],[12,30],[25,10]]) :
    [[-9,18],[6.6,9],[6.6,-9],[-9,-18],[-24.6,-9],[-24.6,9],
     [20,15],[31,0],[20,-15],[-9,31],[-36,-15],[-37,16],[-9,-31],[30,29]];
function mb(p) =
    p=="benzene" ? [[0,1,2],[1,2,1],[2,3,2],[3,4,1],[4,5,2],[5,0,1]] :
    p=="aspirin" ? [[0,1,2],[1,2,1],[2,3,2],[3,4,1],[4,5,2],[5,0,1],
        [0,6,1],[6,7,2],[6,8,1],[1,9,1],[9,10,1],[10,11,2],[10,12,1]] :
        [[0,1,1],[1,2,2],[2,3,1],[3,4,1],[4,5,1],[5,0,1],
        [1,6,1],[6,7,1],[7,8,2],[8,2,1],
        [0,9,2],[4,10,2],[5,11,1],[3,12,1],[6,13,1]];
// Label position is specified on its connected atomic pad.
function ml(p) =
    p=="benzene" ? [] :
    p=="aspirin" ? [[7,"O",8],[8,"OH",11],[9,"O",8],[11,"O",8]] :
    [[3,"N",8],[5,"N",8],[6,"N",8],[8,"N",8],[9,"O",8],[10,"O",8]];
function ws(p)=p=="benzene"?[56,56]:[86,78];
function mscale(p)=min(1,(panel_w-2*rail-3)/ws(p).x,(panel_h-2*rail-3)/ws(p).y)*formula_scale;
module chemical_bond(a,b,order){
    if(order==1) capsule(a,b,molecule_bond);
    else {
        d=b-a; n=[-d.y,d.x]/norm(d)*double_separation/2;
        for(s=[-1,1]){
            capsule(a+s*n,b+s*n,molecule_bond*.82);
            capsule(a,a+s*n,molecule_bond*.82);
            capsule(b,b+s*n,molecule_bond*.82);
        }
    }
}
module curved_tie(a,b,signum=1){
    // Wavy narrow support ribs are NOT chemical bonds.
    d=b-a; n=[-d.y,d.x]/norm(d);
    p=a+d*.32+n*2.7*signum;
    q=a+d*.68-n*2.7*signum;
    capsule(a,p,formula_tie);
    capsule(p,q,formula_tie);
    capsule(q,b,formula_tie);
}
module molecule_shape(p){
    pts=mp(p);
    for(b=mb(p)) chemical_bond(pts[b[0]],pts[b[1]],b[2]);
    for(a=ml(p)) translate(pts[a[0]]) circle(d=a[2],$fn=40);
    // Each curved brace anchors to the inner window frame.
    if(p=="benzene"){
        curved_tie(pts[1],[18,28],1);
        curved_tie(pts[2],[-18,28],-1);
        curved_tie(pts[4],[-18,-28],1);
        curved_tie(pts[5],[18,-28],-1);
    } else if(p=="aspirin"){
        curved_tie(pts[3],[-43,-10],1);
        curved_tie(pts[4],[-23,-39],-1);
        curved_tie(pts[8],[43,-8],1);
        curved_tie(pts[11],[12,39],-1);
    } else {
        curved_tie(pts[11],[-43,22],-1);
        curved_tie(pts[10],[-43,-22],1);
        curved_tie(pts[12],[-9,-39],1);
        curved_tie(pts[13],[36,39],-1);
        curved_tie(pts[7],[43,0],-1);
    }
}
module molecule_letters(p){
    pts=mp(p);
    for(a=ml(p)) translate(pts[a[0]])
        text(a[1],size=4.8,halign="center",valign="center",font="DejaVu Sans:style=Bold");
}
module window_rim(p){
    dims=ws(p);
    difference(){
        square(dims+[mesh_bond,mesh_bond],center=true);
        square(dims-[mesh_bond,mesh_bond],center=true);
    }
}
