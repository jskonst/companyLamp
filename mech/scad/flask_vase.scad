// Round-bottom flask vase / ИГХТУ. Dimensions in mm.
// Original parametric interpretation of Sean Liang's Round Bottom Flask Vase Stand:
// https://www.starryodyssey.com/design/round-bottom-flask-vase-stand
// https://www.thingiverse.com/thing:7393564
// No imported geometry. Defaults are illustrative, not measurements of the actual flask.
// Measure bulb OD, neck OD at ring height, bottom-to-straight-neck height and
// straight neck length. Collar is a loose retainer, NOT a glass clamp.
// Print PETG, body upright with removable tree supports as necessary;
// cap is exported upside down for printing. Use 4-5 walls and generous
// perimeter overlap. Check the insert coupon before fitting two M2.5 inserts.
// Put a thin silicone/TPU pad in cradle, do not tighten against glass.
// Test on a level surface with clean, undamaged glass and cold water.
// No strength, fit or tip-over test on the actual flask has been performed.
// F6 -> Export STL for each part. Only this SCAD is needed.
/* [Part] */
part = "assembly"; // [assembly,body,cap,insert_test,solid_ring_body]
/* [Flask dimensions] */
bulb_d = 100;
neck_d = 25;
neck_start = 95;
neck_length = 40;
/* [Stand] */
base_ratio = 0.90;
base_t = 6;
bottom_clear = 6;
seat_h = 11;
seat_pad = 1.2;
base_edge = 1.6;
underside_recess = 2.2;
arm_d = 8.5;
arm_clearance = 2;
sweep = 148;
arm_steps = 44;
/* [Upper retainer] */
collar_offset = 7;
neck_clearance = 2;
collar_wall = 6.5;
collar_t = 8.5;
lap_h = 3.5;
lap_x = 6;
joint_gap = 0.25;
insert_d = 3.5; // M2.5 insert, measure actual
insert_depth = 4;
screw_clearance = 2.8;
screw_head_d = 5;
head_recess = 1;
/* [Logo] */
logo_text = "ИГХТУ";
logo_size = 5.5;
logo_relief = 0.65;
badge_width = 33;
badge_depth = 9;
badge_height = 0.85;
badge_tilt = 38; // tilted toward viewer for legibility
/* [Hidden] */
$fn=96;
R=bulb_d/2;
A=arm_d/2;
B=R*base_ratio;
C=bottom_clear+R;
nr=neck_d/2+neck_clearance;
cr=nr+collar_wall;
cz=bottom_clear+neck_start+collar_offset;
arm_z0=base_t-0.8;
arm_z1=cz+collar_t/2;
seat_inner=sqrt(max(0,pow(R+seat_pad,2)-pow(C-seat_h,2)));
seat_outer=seat_inner+3.8;
badge_y=-B+badge_depth/2+5;
screw_x=lap_x/2;
screw_y=sqrt(pow(nr+collar_wall/2,2)-pow(screw_x,2));
assert(bulb_d>=60 && neck_d>=8 && neck_d<bulb_d*.65,"Check measured flask dimensions");
assert(neck_start>=bulb_d*.74 && neck_start<=bulb_d*1.1 && neck_length>collar_offset+collar_t,"Check straight neck");
assert(B>seat_outer+7 && base_ratio>=.82,"Base must remain stable and contain cradle");
assert(base_t>underside_recess+3 && bottom_clear-seat_pad>underside_recess+2,"Base floor too thin");
assert(seat_h>bottom_clear+2 && seat_h>base_t,"Check cradle height");
assert(arm_d>=8 && arm_steps>=24 && sweep>=90 && sweep<=165,"Check spiral");
assert(collar_t-lap_h>insert_depth+.6 && lap_h>head_recess+2,"Insert and cap thickness");
assert(collar_wall>max(insert_d,screw_head_d)+1.2 && lap_x/2>insert_d/2+0.9,"Not enough collar material");
assert(sqrt(pow(badge_width/2,2)+pow(abs(badge_y)+badge_depth/2,2))<=B-base_edge && abs(badge_y)-badge_depth/2>seat_outer,"Logo does not fit: reduce badge or enlarge base");
module rounded_rect(w,d,r) {
  hull() for(x=[-w/2+r,w/2-r],y=[-d/2+r,d/2-r])translate([x,y])circle(r=r);
}
module deck(){
  rotate_extrude() polygon([[0,0],[B-base_edge,0],[B,.8],[B,base_t-base_edge],
    [B-base_edge,base_t],[0,base_t]]);
}
module base(){
  difference(){
    union(){
      deck();
      translate([0,0,base_t-.1])cylinder(h=seat_h-base_t+.1,r1=seat_outer+2,r2=seat_outer);
    }
    translate([0,0,C])sphere(r=R+seat_pad);
    // Lighten underside without changing exterior silhouette; 4 radial ribs,
    // a continuous rim and a solid centre under the glass.
    translate([0,0,-.1])linear_extrude(underside_recess+.1)
      difference(){
        circle(r=B-5);
        circle(r=seat_outer+1.5);
        for(a=[0,90,180,270])rotate(a)translate([0,-3])square([B,6]);
      }
  }
}
module logo(){
  if(logo_text!=""){
    face_z=base_t+badge_height+badge_depth/2*sin(badge_tilt);
    hull(){
      translate([0,badge_y,base_t-.08])linear_extrude(.15)
        rounded_rect(badge_width,badge_depth,1.8);
      translate([0,badge_y,face_z])rotate([badge_tilt,0,0])
        translate([0,0,-.35])linear_extrude(.35)
          rounded_rect(badge_width,badge_depth,1.8);
    }
    translate([0,badge_y,face_z])rotate([badge_tilt,0,0])
      translate([0,0,-.04])linear_extrude(logo_relief+.04)
        text(logo_text,size=logo_size,halign="center",valign="center",
          font="DejaVu Sans:style=Bold");
  }
}
function arm_pt(t)=let(
  z=arm_z0+(arm_z1-arm_z0)*t,
  r_safe=sqrt(max(0,pow(R+A+arm_clearance,2)-pow(z-C,2))),
  r=max(r_safe,cr-A*.45),
  a=-sweep*(1-t))
  [r*cos(a),r*sin(a),z];
// A smooth circular swept tube, constructed as one manifold mesh.
function unit(v)=v/norm(v);
function tangent(i)=unit(arm_pt(min(1,(i+1)/arm_steps))-arm_pt(max(0,(i-1)/arm_steps)));
function uvec(i)=unit(cross(tangent(i),[0,0,1]));
function vvec(i)=cross(tangent(i),uvec(i));
module spiral(){
  n=28;
  points=[for(i=[0:arm_steps],j=[0:n-1])
    arm_pt(i/arm_steps)+A*(cos(j*360/n)*uvec(i)+sin(j*360/n)*vvec(i))];
  sides=[for(i=[0:arm_steps-1],j=[0:n-1]) each
    let(a=i*n+j,b=i*n+(j+1)%n,c=(i+1)*n+(j+1)%n,d=(i+1)*n+j)
    [[a,d,c],[a,c,b]]];
  polyhedron(points=points,faces=concat(sides,
    [for(j=[1:n-2])[0,j,j+1]],
    [for(j=[1:n-2])[arm_steps*n,arm_steps*n+j+1,arm_steps*n+j]]),convexity=10);
}
module ring(){
  difference(){cylinder(h=collar_t,r=cr);translate([0,0,-.1])cylinder(h=collar_t+.2,r=nr);}
}
module x_positive(x,z,h){
  translate([x,-cr-1,z])cube([cr+1-x,2*cr+2,h]);
}
module x_negative(x,z,h){
  translate([-cr-1,-cr-1,z])cube([cr+1+x,2*cr+2,h]);
}
module holes(){
  for(s=[-1,1])translate([screw_x,s*screw_y,0])children();
}
module fixed_ring(){
  difference(){
    intersection(){
      ring();
      union(){
        x_positive(0,-.1,collar_t-lap_h+.1);
        x_positive(lap_x,collar_t-lap_h-.02,lap_h+.12);
      }
    }
    holes()translate([0,0,collar_t-lap_h-insert_depth])
        cylinder(h=insert_depth+.1,d=insert_d);
  }
}
module cap(){
  difference(){
    intersection(){
      ring();
      union(){
        x_negative(-joint_gap,-.1,collar_t+.2);
        x_negative(lap_x-joint_gap,collar_t-lap_h+joint_gap,lap_h+.1);
      }
    }
    holes(){
      translate([0,0,collar_t-lap_h-.1])cylinder(h=lap_h+.2,d=screw_clearance);
      translate([0,0,collar_t-head_recess])cylinder(h=head_recess+.1,d=screw_head_d);
    }
  }
}
module body(solid_ring=false){
  difference(){
    union(){
      base();logo();spiral();
      translate([0,0,cz])if(solid_ring)ring();else fixed_ring();
    }
    // Preserve neck opening and exact lap joint after merging with spiral.
    translate([0,0,cz-.15])cylinder(h=collar_t+A+.3,r=nr);
    if(!solid_ring){
      translate([0,0,cz])holes()translate([0,0,collar_t-lap_h-insert_depth])
        cylinder(h=insert_depth+.1,d=insert_d);
      translate([0,0,cz])intersection(){
        ring();
        union(){
          x_negative(-joint_gap,-.1,collar_t+.2);
          x_negative(lap_x-joint_gap,collar_t-lap_h+joint_gap,lap_h+.1);
        }
      }
    }
    translate([-2*R,-2*R,-R])cube([4*R,4*R,R]);
  }
}
module dummy_glass(){
  union(){
    intersection(){
      translate([0,0,C])sphere(r=R);
      translate([-R-1,-R-1,bottom_clear])cube([2*R+2,2*R+2,neck_start]);
    }
    translate([0,0,bottom_clear+neck_start-.3])cylinder(h=neck_length+.3,d=neck_d);
  }
}
module assembly(){
  color("#252725")body();
  color("#252725")translate([0,0,cz])cap();
  %dummy_glass();
}
if(part=="assembly")assembly();
else if(part=="body")body();
else if(part=="cap")translate([0,0,collar_t])rotate([180,0,0])cap();
else if(part=="solid_ring_body")body(true); // only if insertion path and rim size verified
else if(part=="insert_test")difference(){
  cylinder(h=collar_t-lap_h,d=12);
  translate([0,0,collar_t-lap_h-insert_depth])cylinder(h=insert_depth+.1,d=insert_d);
}
echo("Nominal dimensions",base_d=2*B,neck_id=2*nr,retainer_z=cz,glass_bottom=bottom_clear);
