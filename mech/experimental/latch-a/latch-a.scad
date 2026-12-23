// Experimental coupon A only. Production lamp.scad and STL files are unchanged.
// Import existing modules without emitting the original top-level assembly.
use <../../scad/lamp.scad>
PART="cover-a"; // cover-a | base | preview | check-clear | check-capture | check-release | check-shade | check-slot
DEFLECTION=1.65;
LIFT=0.80;
$fn=96;

// Dimensions match the current lamp.scad. Keep the existing hook shoulder,
// tip, rim groove and spring geometry; change only the free-end root and opening.
BODY_R=58;
RIM_R=55.2;
CUT_IN=51.6;
CUT_OUT=56.55;
SPRING_IN=53.6;
HOOK_A=20;
SPRING_ANGLE=23;
COVER_T=3;
RIM_TOP=45;
TOP=38;
SNAP_LEN=5.8;
EPS=.02;
ROOT_EXTRA=1.0;
ROOT_DEPTH=2.6;
ROOT_INNER=SPRING_IN-ROOT_EXTRA;
CUT_IN_A=50.55;
RING_D1=101-(101-62)*10/125+2*.15;
function ease(t)=t*t*(3-2*t);
function tip_motion(d)=d*pow(HOOK_A/SPRING_ANGLE,2);
assert(ROOT_INNER-tip_motion(DEFLECTION)>CUT_IN_A+.25);
assert(CUT_IN_A>RING_D1/2+.5);

// Approximate a filleted / tapered inner root using a smoothstep profile.
// The maximum slope is <45 degrees from vertical in print orientation.
// Root pad lies in the same initial layers as the planar spring; no abrupt
// unsupported extra ledge. Existing flat catching shoulder is not modified.
module root_gusset(d=0){
    points=concat(
      [for(i=[0:16]) let(t=i/16,z=-ROOT_DEPTH+t*ROOT_DEPTH)
        [SPRING_IN+.02-(ROOT_EXTRA+.02)*ease(t),z]],
      [[ROOT_INNER,COVER_T],[SPRING_IN+.40,COVER_T],
       [SPRING_IN+.40,-ROOT_DEPTH]]);
    rotate([0,0,HOOK_A]) translate([-tip_motion(d),0,0])
        xz_prism(points,5);
}
module extended_slot(){
    // Only the last section of the release slot is relieved inward;
    // a short angled transition keeps the rigid edge smooth.
    points=concat(
      [for(i=[0:24]) let(a=13+i*.5) polar(
        i<6 ? CUT_IN_A+(CUT_IN-CUT_IN_A)*(1-i/6) : CUT_IN_A,a)],
      [for(i=[24:-1:0]) polar(CUT_IN+.08,13+i*.5)]);
    translate([0,0,-EPS]) linear_extrude(COVER_T+2*EPS) polygon(points);
}
module cover_a(d=0){
    union(){
        difference(){
            cover(d);
            // Only first hook is revised; the other two are outside the coupon.
            extended_slot();
        }
        root_gusset(d);
    }
}
module base_coupon(){
    intersection(){
        body();
        sector(RIM_R-5,BODY_R+EPS,-5,30,h=13,z=32);
    }
}
module cover_coupon(d=0){
    intersection(){
        cover_a(d);
        sector(RING_D1/2-1,BODY_R+EPS,-5,30,h=COVER_T+SNAP_LEN,z=-SNAP_LEN);
    }
}
module placed(d=0,lift=0){translate([0,0,RIM_TOP+lift])cover_coupon(d);}
module shade_local(){
    intersection(){translate([0,0,35])shade();sector(46,53,-5,30,h=20,z=35);}
}
if(PART=="cover-a") translate([0,0,COVER_T])rotate([180,0,0])cover_coupon();
else if(PART=="base") translate([0,0,RIM_TOP])rotate([180,0,0])base_coupon();
else if(PART=="preview"){
    color("ivory")base_coupon();
    color("gold")placed();
}
else if(PART=="check-clear") intersection(){base_coupon();placed(0,.01);}
else if(PART=="check-capture") intersection(){base_coupon();placed(0,LIFT);}
else if(PART=="check-release") intersection(){base_coupon();placed(DEFLECTION,LIFT);}
else if(PART=="check-shade") intersection(){shade_local();placed(DEFLECTION,LIFT);}
else if(PART=="check-slot") intersection(){root_gusset(DEFLECTION);difference(){cover();extended_slot();sector(SPRING_IN,55,-2,23,h=COVER_T);snap_hook();}}
else assert(false,str("Unknown PART: ",PART));
