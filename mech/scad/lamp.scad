// companyLamp / корпус настольной лампы, мм, OpenSCAD без библиотек.
// Экспорт base и cover ориентирован для печати. Плафон держится только своим весом.
PART = "assembly"; // assembly | exploded | base | cover (lid)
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
PASS_D = 6;            // необязательный центральный проход: 0 отключает

EPS = 0.02;
JOIN = 0.8;
SEAT_OD = SHADE_OD + 2 * SHADE_FIT;
SEAT_ID = SHADE_ID - 2 * SHADE_FIT;
BODY_HOLLOW_D = BODY_OD - 2 * WALL;
BOSS_RADIUS = BODY_HOLLOW_D / 2 - BOSS_D / 2 + JOIN;
DECK_Z = BODY_H - DECK_T;
TOP_Z = BODY_H + SEAT_DEPTH;

assert(SHADE_FIT >= 0 && SHADE_OD > SHADE_ID, "Check shade rim OD/ID and fit.");
assert(SEAT_ID > max(PASS_D, 0) + 2 * WALL && BODY_OD - SEAT_OD >= 2 * WALL,
       "Not enough material on at least one side of the groove.");
assert(BODY_H > DECK_T + PILOT_DEPTH && COVER_T > 0 && SEAT_DEPTH > 0,
       "Check deck, blind pilot depth and lid dimensions.");
assert(BOSS_D > max(PILOT_D, COVER_HOLE_D) + 2 * JOIN && PILOT_D > 0 && COVER_HOLE_D >= PILOT_D &&
       BOSS_RADIUS > 0 && WALL > JOIN, "Check screw boss and holes.");

module mounts() {
    for (a = [0 : 120 : 240])
        rotate([0, 0, a]) translate([BOSS_RADIUS, 0, 0]) children();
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
        translate([0, 0, BODY_H]) difference() {
            cylinder(h=SEAT_DEPTH+EPS, d=SEAT_OD);
            translate([0, 0, -EPS]) cylinder(h=SEAT_DEPTH+3*EPS, d=SEAT_ID);
        }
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

module assembly(gap=0) {
    color("ivory") body();
    color("gainsboro") translate([0, 0, -COVER_T-gap]) cover();
}

if (PART == "base")
    // Groove face against bed: only the narrow annular channel bridges.
    translate([0, 0, TOP_Z]) rotate([180, 0, 0]) body();
else if (PART == "cover" || PART == "lid") cover();
else if (PART == "assembly") assembly();
else if (PART == "exploded") assembly(18);
else assert(false, str("Unknown PART: ", PART));
