// companyLamp / корпус настольной лампы, мм, OpenSCAD без библиотек.
// Экспорт base, cover и keeper ориентирован для печати. Посадка настольная.
PART = "assembly"; // assembly | exploded | base | cover (lid) | keeper (print 3)
$fn = 120;

SHADE_OD = 101;         // [EST] наружный диаметр именно нижней кромки
SHADE_ID = 97;          // [EST] внутренний диаметр той же кромки
SHADE_FIT = 0.30;      // радиальный зазор на каждой стороне кромки
SEAT_DEPTH = 4;
BODY_OD = 116;
BODY_H = 38;           // от дна корпуса до дна паза
WALL = 2.8;
DECK_T = 3;
COVER_T = 3;
BOSS_D = 8.5;
PILOT_D = 2.6;         // стартовое значение, проверить на своём винте и материале
PILOT_DEPTH = 7;
COVER_HOLE_D = 3.4;    // пример для самонарезающего винта номиналом около 3 мм
LED_OD = 86;
LED_ID = 72;
LED_PCB_T = 1.6;
LED_RADIAL_FIT = 0.30;   // зазор по каждой радиальной стороне платы
LED_DEPTH_EXTRA = 0.15;  // глубина паза сверх толщины платы; измерить реальную плату

KEEPER_T = 2.8;
KEEPER_W = 8;
KEEPER_TAIL = 4;
KEEPER_TRAVEL = 0.8;     // ход прорези в каждую сторону от номинала
KEEPER_OVERHANG = 0.45;  // перекрытие нижней кромки, только номинал по оценке
KEEPER_PILOT_DEPTH = 6;
PASS_D = 6;            // необязательный центральный проход: 0 отключает

EPS = 0.02;
JOIN = 0.8;
SEAT_OD = SHADE_OD + 2 * SHADE_FIT;
SEAT_ID = SHADE_ID - 2 * SHADE_FIT;
BODY_HOLLOW_D = BODY_OD - 2 * WALL;
BOSS_RADIUS = BODY_HOLLOW_D / 2 - BOSS_D / 2 + JOIN;
DECK_Z = BODY_H - DECK_T;
TOP_Z = BODY_H + SEAT_DEPTH;
LED_SEAT_OD = LED_OD + 2 * LED_RADIAL_FIT;
LED_SEAT_ID = LED_ID - 2 * LED_RADIAL_FIT;
LED_SEAT_DEPTH = LED_PCB_T + LED_DEPTH_EXTRA;
KEEPER_SCREW_R = BODY_OD / 2 - 3.3;
KEEPER_REACH = KEEPER_SCREW_R - SHADE_OD / 2 + KEEPER_OVERHANG;

assert(SHADE_FIT >= 0 && SHADE_OD > SHADE_ID, "Check shade rim OD/ID and fit.");
assert(SEAT_ID > max(PASS_D, 0) + 2 * WALL && BODY_OD - SEAT_OD >= 2 * WALL,
       "Not enough material on at least one side of the groove.");
assert(BODY_H > DECK_T + PILOT_DEPTH && COVER_T > 0 && SEAT_DEPTH > 0,
       "Check deck, blind pilot depth and lid dimensions.");
assert(BOSS_D > max(PILOT_D, COVER_HOLE_D) + 2 * JOIN && PILOT_D > 0 && COVER_HOLE_D >= PILOT_D &&
       BOSS_RADIUS > 0 && WALL > JOIN, "Check screw boss and holes.");
assert(LED_RADIAL_FIT >= 0 && LED_DEPTH_EXTRA >= 0 && LED_PCB_T > 0 &&
       LED_OD > LED_ID && LED_SEAT_ID > PASS_D + 2 * WALL &&
       SEAT_ID - LED_SEAT_OD >= 2 * WALL && LED_SEAT_DEPTH <= SEAT_DEPTH,
       "Check ring seat dimensions and separation from shade seat.");
assert(KEEPER_PILOT_DEPTH > 0 && KEEPER_PILOT_DEPTH <= SEAT_DEPTH + DECK_T - JOIN &&
       KEEPER_SCREW_R - PILOT_D / 2 >= SEAT_OD / 2 + JOIN &&
       KEEPER_SCREW_R + PILOT_D / 2 <= BODY_OD / 2 - JOIN,
       "Keeper pilot must remain in the solid outer shoulder.");
assert(KEEPER_TRAVEL >= 0 && KEEPER_OVERHANG > 0 && KEEPER_T > 0 &&
       min(KEEPER_REACH, KEEPER_TAIL) > COVER_HOLE_D / 2 + KEEPER_TRAVEL + JOIN &&
       KEEPER_W >= COVER_HOLE_D + 2 * JOIN,
       "Check keeper slot walls.");

module mounts() {
    for (a = [0 : 120 : 240])
        rotate([0, 0, a]) translate([BOSS_RADIUS, 0, 0]) children();
}

module keeper_mounts() {
    for (a = [0 : 120 : 240])
        rotate([0, 0, a]) translate([KEEPER_SCREW_R, 0, TOP_Z]) children();
}

module annular_cutter(od, id, d) {
    difference() {
        cylinder(h=d+EPS, d=od);
        translate([0, 0, -EPS]) cylinder(h=d+3*EPS, d=id);
    }
}

module body() {
    difference() {
        union() {
            difference() {
                cylinder(h=TOP_Z, d=BODY_OD);
                translate([0, 0, -EPS]) cylinder(h=DECK_Z+EPS, d=BODY_HOLLOW_D);
            }
            // Each column overlaps the cylindrical wall and the upper deck.
            mounts() cylinder(h=DECK_Z+JOIN, d=BOSS_D);
        }
        // Open annular groove; the center of the upper deck remains solid.
        translate([0, 0, BODY_H]) annular_cutter(SEAT_OD, SEAT_ID, SEAT_DEPTH);
        // Плата LED отдельно от паза плафона, чтобы наружная кромка не мешала.
        translate([0, 0, TOP_Z-LED_SEAT_DEPTH])
            annular_cutter(LED_SEAT_OD, LED_SEAT_ID, LED_SEAT_DEPTH);
        keeper_mounts() translate([0, 0, -KEEPER_PILOT_DEPTH])
            cylinder(h=KEEPER_PILOT_DEPTH+EPS, d=PILOT_D);
        // Bottom blind pilots: choose fasteners for your plastic/print.
        mounts() translate([0, 0, -EPS]) cylinder(h=PILOT_DEPTH+EPS, d=PILOT_D);
        if (PASS_D > 0)
            translate([0, 0, -EPS]) cylinder(h=TOP_Z+2*EPS, d=PASS_D);
    }
}

module cover() {
    difference() {
        cylinder(h=COVER_T, d=BODY_OD);
        mounts() translate([0, 0, -EPS]) cylinder(h=COVER_T+2*EPS, d=COVER_HOLE_D);
    }
}

module keeper() {
    // Печатная лапка. Прорезь позволяет отвести её для установки плафона
    // и подвести под измеренный конус/буртик; затягивать без деформации плафона.
    difference() {
        translate([-KEEPER_REACH, -KEEPER_W/2, 0])
            cube([KEEPER_REACH+KEEPER_TAIL, KEEPER_W, KEEPER_T]);
        translate([0, 0, -EPS]) hull()
            for (dx = [-KEEPER_TRAVEL, KEEPER_TRAVEL])
                translate([dx, 0, 0]) cylinder(h=KEEPER_T+2*EPS, d=COVER_HOLE_D);
    }
}

module assembly(gap=0) {
    color("ivory") body();
    color("orange") keeper_mounts() translate([0, 0, gap/2]) keeper();
    color("gainsboro") translate([0, 0, -COVER_T-gap]) cover();
}

if (PART == "base")
    // Groove face against bed. Inspect both annular bridges in the slicer.
    translate([0, 0, TOP_Z]) rotate([180, 0, 0]) body();
else if (PART == "cover" || PART == "lid") cover();
else if (PART == "keeper") keeper();
else if (PART == "assembly") assembly();
else if (PART == "exploded") assembly(18);
else assert(false, str("Unknown PART: ", PART));
