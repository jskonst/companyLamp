// companyLamp / простой корпус VL0079. Все размеры в мм.
// Модель настольной низковольтной LED-лампы; плафон и электроника в превью условны.
PART = "assembly"; // assembly | exploded | section | base | cover | bottom | fit | latch-base | latch-cover
$fn = 96;
SHADE_OD=101;       // [EST] нижняя наружная кромка по старому эскизу
SHADE_ID=97;        // [EST] нижняя внутренняя кромка
SHADE_TOP_OD=62;    // [EST] по прежнему CAD
SHADE_TOP_H=125;    // [EST] высота конуса
SHADE_TOP_HOLE=29;  // [EST] отверстие кнопки/плафона
SHADE_FIT=.30;      // радиальный зазор в гнезде
SHADE_DEPTH=3;      // новая мелкая посадка
RING_FIT=.15;       // радиальный зазор конусного прижима, не натяг
BODY_OD=116;
BODY_H=38;          // высота отсека до палубы, как предыдущая модель
WALL=2.8;
DECK_T=6;
COVER_T=3;
BOTTOM_T=3;
PILOT_D=2.6;
// Поднятый бортик и скрытые пружинные язычки верхнего кольца.
RIM_H=7;
RIM_W=2.8;
GROOVE_DEPTH=1.2;
SNAP_LIFT=.35;
SNAP_LEN=5.8;
SNAP_HOOK=.85;
SNAP_WIDTH=5;
SNAP_CLEAR=.20;
SPRING_W=1.4;
SPRING_ANGLE=23;
SNAP_RELEASE=1.65;   // смещение свободного конца в условной кинематической пробе
BOTTOM_PILOT_DEPTH=7;
SCREW_D=3.4;
BOSS_D=8.5;
LED_OD=86; LED_ID=72; LED_PCB_T=1.6;
LED_FIT=.30; LED_EXTRA=.15;
WIRE_D=6;           // центральный канал проводов к верхней кнопке
LED_WIRE_W=5;      // отдельный сквозной карман к контактам платы
MODULE_D=29;       // [EST] центральный модуль/вставка, не патрон и не крепление E14
MODULE_DEPTH=1.5;
POWER_OPEN_W=10;   // [EST] кабель питания: окно в боковой стенке
POWER_OPEN_H=5; POWER_OPEN_Z=8;

EPS=.02;
TOP=BODY_H;
SEAT_Z=TOP-SHADE_DEPTH;
SEAT_OD=SHADE_OD+2*SHADE_FIT;
// Плафон чуть сужается вверх. Внутреннюю стенку паза рассчитываем
// по меньшему диаметру на верхней плоскости, иначе край упрётся в неё.
function shade_od(z)=SHADE_OD-(SHADE_OD-SHADE_TOP_OD)*z/SHADE_TOP_H;
SEAT_ID=SHADE_ID-(SHADE_OD-SHADE_TOP_OD)*SHADE_DEPTH/SHADE_TOP_H-2*SHADE_FIT;
RING_D1=shade_od(SHADE_DEPTH+RIM_H)+2*RING_FIT;
RING_D2=shade_od(SHADE_DEPTH+RIM_H+COVER_T)+2*RING_FIT;
LED_SEAT_OD=LED_OD+2*LED_FIT;
LED_SEAT_ID=LED_ID-2*LED_FIT;
LED_DEPTH=LED_PCB_T+LED_EXTRA;
BODY_R=BODY_OD/2;
RIM_R=BODY_R-RIM_W;
RIM_TOP=TOP+RIM_H;
SPRING_OUT=RIM_R-SNAP_CLEAR;
SPRING_IN=SPRING_OUT-SPRING_W;
CUT_IN=RIM_R-3.6;
CUT_OUT=RIM_R+1.35;
HOOK_A=20;
HOOK_Z=-3.3;
GROOVE_TOP=HOOK_Z+SNAP_LIFT;
GROOVE_FLOOR=RIM_R+GROOVE_DEPTH;
GROOVE_BOTTOM=-SNAP_LEN+.45;
function motion(a,d)=d*pow(max(0,a)/SPRING_ANGLE,2);
BOSS_R=BODY_OD/2-WALL-BOSS_D/2+.8;
HOLLOW_D=BODY_OD-2*WALL;
LIFT_LIMIT=2*RING_FIT*SHADE_TOP_H/(SHADE_OD-SHADE_TOP_OD);

assert(SHADE_OD>SHADE_ID && SHADE_OD>SHADE_TOP_OD && SHADE_TOP_OD>SHADE_TOP_HOLE &&
       SHADE_TOP_H>SHADE_DEPTH+RIM_H+COVER_T && SHADE_DEPTH>0);
assert(RING_FIT>=0 && LIFT_LIMIT+SNAP_LIFT<SHADE_DEPTH && RING_D2>SHADE_TOP_OD,
       "Ring must capture the cone before the lower edge leaves its seat.");
assert(BODY_OD>SEAT_OD+2*WALL && SEAT_ID>LED_SEAT_OD+2*WALL &&
       LED_SEAT_ID>MODULE_D+2*WALL && MODULE_D>WIRE_D+2*WALL);
assert(DECK_T>max(SHADE_DEPTH,LED_DEPTH,MODULE_DEPTH)+2 &&
       BODY_H>DECK_T+BOTTOM_PILOT_DEPTH);
assert(RIM_H>SNAP_LEN && RIM_W-GROOVE_DEPTH>=1.5 &&
       SNAP_HOOK<GROOVE_DEPTH && GROOVE_TOP>GROOVE_BOTTOM);
assert(CUT_IN<RIM_R && CUT_OUT<BODY_R-1 &&
       SPRING_IN-SNAP_RELEASE>CUT_IN && CUT_IN>RING_D1/2+.5,
       "Spring travel must fit in release opening and clear shade.");
assert(HOOK_Z<0 && SNAP_HOOK>0 && SPRING_ANGLE>HOOK_A+2);
echo(spring_length=SPRING_ANGLE*PI/180*(SPRING_IN+SPRING_OUT)/2,
     spring_strain_est=1.5*SPRING_W*SNAP_RELEASE/pow(SPRING_ANGLE*PI/180*(SPRING_IN+SPRING_OUT)/2,2));
assert(LED_WIRE_W>0 && LED_WIRE_W<LED_ID/4);

module annulus(od,id,h) {
    difference() {
        cylinder(d=od,h=h);
        translate([0,0,-EPS]) cylinder(d=id,h=h+2*EPS);
    }
}
module at_radius(r) {
    for(a=[0,120,240]) rotate([0,0,a]) translate([r,0,0]) children();
}
// Арочный язычок гнётся в плоскости кольца, а не вдоль слоёв вертикальной лапки.
// Три прорези сверху дают доступ к свободным концам для снятия.
function polar(r,a)=[r*cos(a),r*sin(a)];
module sector(r0,r1,a0,a1,d=0,h=1,z=0){
    steps=ceil((a1-a0)*2);
    points=concat(
        [for(i=[0:steps]) let(a=a0+(a1-a0)*i/steps) polar(r1-motion(a,d),a)],
        [for(i=[steps:-1:0]) let(a=a0+(a1-a0)*i/steps) polar(r0-motion(a,d),a)]);
    translate([0,0,z]) linear_extrude(height=h) polygon(points);
}
module xz_prism(points,width){
    rotate([90,0,0]) linear_extrude(height=width,center=true) polygon(points);
}
module snap_positions(){for(a=[0,120,240]) rotate([0,0,a]) children();}
module raised_rim(){
    // Паз по всей внутренней окружности, с пологим низом для печати.
    translate([0,0,TOP-EPS])
    rotate_extrude()
    polygon([[RIM_R,0],[BODY_R,0],[BODY_R,RIM_H+EPS],
             [RIM_R,RIM_H+EPS],[RIM_R,RIM_H+GROOVE_TOP+EPS],
             [GROOVE_FLOOR,RIM_H+GROOVE_TOP+EPS],
             [GROOVE_FLOOR,RIM_H+GROOVE_BOTTOM+EPS],
             [RIM_R,RIM_H+GROOVE_BOTTOM-GROOVE_DEPTH+EPS]]);
}
module snap_hook(d=0){
    // Почти горизонтальный верхний упор, нижний скос для захода в паз.
    rotate([0,0,HOOK_A]) translate([-motion(HOOK_A,d),0,0])
    xz_prism([[SPRING_IN+.02,.8],[SPRING_OUT-.05,.8],
              [SPRING_OUT-.05,HOOK_Z+.2],[RIM_R+.10,HOOK_Z],[RIM_R+SNAP_HOOK,HOOK_Z],
              [RIM_R+SNAP_HOOK,HOOK_Z-.7],
              [SPRING_OUT-.05,-SNAP_LEN],[SPRING_IN+.02,-SNAP_LEN]],SNAP_WIDTH);
}
module body() {
    difference() {
        union(){
            difference(){
                cylinder(d=BODY_OD,h=TOP);
                translate([0,0,-EPS]) cylinder(d=HOLLOW_D,h=TOP-DECK_T+EPS);
            }
            at_radius(BOSS_R) cylinder(d=BOSS_D,h=TOP-DECK_T+.8);
            raised_rim();
        }
        // Три независимые мелкие посадки на открытой верхней стороне.
        translate([0,0,SEAT_Z]) annulus(SEAT_OD,SEAT_ID,SHADE_DEPTH+EPS);
        translate([0,0,TOP-LED_DEPTH]) annulus(LED_SEAT_OD,LED_SEAT_ID,LED_DEPTH+EPS);
        translate([0,0,TOP-MODULE_DEPTH]) cylinder(d=MODULE_D,h=MODULE_DEPTH+EPS);
        translate([0,0,-EPS]) cylinder(d=WIRE_D,h=TOP+2*EPS);
        // Провод LED в отсек, с заходом на внутреннюю сторону паза.
        translate([-LED_OD/2+1,-LED_WIRE_W/2,TOP-DECK_T-1])
            cube([(LED_OD-LED_ID)/2+5,LED_WIRE_W,DECK_T+2]);

        at_radius(BOSS_R) translate([0,0,-EPS])
            cylinder(d=PILOT_D,h=BOTTOM_PILOT_DEPTH+EPS);
        translate([-POWER_OPEN_W/2,BODY_OD/2-WALL-1,POWER_OPEN_Z-POWER_OPEN_H/2])
            cube([POWER_OPEN_W,WALL+3,POWER_OPEN_H]);
    }
}
// Верхнее кольцо надевается через узкий верх свободного плафона.
// Наружный край заподлицо с основным корпусом. Крюки скрыты в бортике.
module cover(d=0){
    union(){
        difference(){
            cylinder(d=BODY_OD,h=COVER_T);
            translate([0,0,-EPS]) cylinder(d1=RING_D1+EPS,d2=RING_D2-EPS,h=COVER_T+2*EPS);
            snap_positions() sector(CUT_IN,CUT_OUT,0,25,h=COVER_T+2*EPS,z=-EPS);
        }
        snap_positions(){
            sector(SPRING_IN,SPRING_OUT,-2,SPRING_ANGLE,d,h=COVER_T);
            snap_hook(d);
        }
    }
}
module bottom(){
    difference(){
        cylinder(d=BODY_OD,h=BOTTOM_T);
        at_radius(BOSS_R) translate([0,0,-EPS]) cylinder(d=SCREW_D,h=BOTTOM_T+2*EPS);
    }
}
module shade(){
    union(){
        difference(){
            cylinder(d1=SHADE_OD,d2=SHADE_TOP_OD,h=SHADE_TOP_H);
            translate([0,0,-EPS]) cylinder(d1=SHADE_ID,d2=SHADE_TOP_OD-(SHADE_OD-SHADE_ID),h=SHADE_TOP_H+2*EPS);
        }
        // Условный верхний фланец, оставляет оценочное отверстие Ø29.
        translate([0,0,SHADE_TOP_H-2]) annulus(SHADE_TOP_OD+EPS,SHADE_TOP_HOLE,2);
    }
}
// Preview only: no shade, button or ring model is exported as a printable part.
module hardware(){
    color([1,.78,.2]) translate([0,0,TOP-LED_DEPTH]) annulus(LED_OD,LED_ID,LED_PCB_T);
    color("white") for(a=[0:15:345]) rotate([0,0,a])
        translate([(LED_OD+LED_ID)/4,0,TOP-LED_DEPTH+LED_PCB_T])
            translate([-2,-2,0]) cube([4,4,1.5]);
    color([.6,.6,.6,.4]) translate([0,0,TOP-MODULE_DEPTH]) annulus(MODULE_D-.6,WIRE_D,1.2);
    color([.2,.35,.8]) translate([0,0,TOP-DECK_T-2]) cylinder(d=2,h=SHADE_TOP_H+DECK_T);
    color("dimgray") translate([0,0,SEAT_Z+SHADE_TOP_H]) cylinder(d=7,h=4);
}
module half(){difference(){children();translate([-BODY_OD,-EPS,-100]) cube([2*BODY_OD,BODY_OD,400]);}}
module assembly(gap=0,section=false){
    color("ivory") if(section) half() body(); else body();
    color("gold") translate([0,0,RIM_TOP+gap]) if(section) half() cover(); else cover();
    color("silver") translate([0,0,-BOTTOM_T-gap]) if(section) half() bottom(); else bottom();
    color([.88,.94,1,.4]) translate([0,0,SEAT_Z+gap/2]) if(section) half() shade(); else shade();
    if(gap==0) hardware();
}
module latch_preview(gap=8){
    color("ivory") intersection(){body();sector(RIM_R-5,BODY_R+EPS,-5,30,h=RIM_H+DECK_T,z=TOP-DECK_T);}
    color("gold") translate([0,0,RIM_TOP+gap]) intersection(){cover();sector(RING_D2/2-1,BODY_R+EPS,-5,30,h=COVER_T+SNAP_LEN,z=-SNAP_LEN);}
}
if(PART=="base") translate([0,0,RIM_TOP]) rotate([180,0,0]) body();
else if(PART=="cover") translate([0,0,COVER_T]) rotate([180,0,0]) cover();
else if(PART=="bottom") bottom();
else if(PART=="assembly") assembly();
else if(PART=="section") assembly(0,true);
else if(PART=="exploded") assembly(20);
else if(PART=="check-body-shade") intersection(){body();translate([0,0,SEAT_Z+.01]) shade();}
else if(PART=="check-cover-shade") intersection(){translate([0,0,RIM_TOP]) cover();translate([0,0,SEAT_Z+.01]) shade();}
else if(PART=="check-capture") intersection(){translate([0,0,RIM_TOP+SNAP_LIFT]) cover();translate([0,0,SEAT_Z+2]) shade();}
else if(PART=="check-body-cover") intersection(){body();translate([0,0,RIM_TOP+.01]) cover();}
else if(PART=="check-latch-capture") intersection(){body();translate([0,0,RIM_TOP+SNAP_LIFT+.45]) cover();}
else if(PART=="check-latch-release") intersection(){body();translate([0,0,RIM_TOP+SNAP_LIFT+.45]) cover(SNAP_RELEASE);}
else if(PART=="check-latch-insert") intersection(){body();translate([0,0,RIM_TOP+SNAP_LEN/2]) cover(SNAP_RELEASE);}
else if(PART=="check-shade-release") intersection(){translate([0,0,SEAT_Z+.01]) shade();translate([0,0,RIM_TOP+SNAP_LIFT+.45]) cover(SNAP_RELEASE);}
else if(PART=="latch-preview") latch_preview();
else if(PART=="latch-base") translate([0,0,RIM_TOP]) rotate([180,0,0]) intersection(){body();sector(RIM_R-5,BODY_R+EPS,-5,30,h=RIM_H+DECK_T,z=TOP-DECK_T);}
else if(PART=="latch-cover") translate([0,0,COVER_T]) rotate([180,0,0]) intersection(){cover();sector(RING_D2/2-1,BODY_R+EPS,-5,30,h=COVER_T+SNAP_LEN,z=-SNAP_LEN);}
else if(PART=="fit") intersection(){body(); translate([-BODY_OD/2,-7,TOP-DECK_T]) cube([BODY_OD,14,DECK_T]);}
else assert(false,str("Unknown PART: ",PART));
