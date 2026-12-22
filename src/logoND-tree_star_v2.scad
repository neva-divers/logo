// OpenSCAD model
// Клубная ажурная звезда Neva-Divers на новогоднюю елку
// Lattice Christmas tree star with the logo inside
// version 2.2.4
// Author: msp
// Date: 2026-12-21
// =============================================
use <../../logo/src/logoND.scad>      // отсюда берем функцию < build_logo (logoForm, thickness_line); >

// === ПАРАМЕТРЫ ===

logo_scale       = 1.0;

star_outer_r     = 158;     // внешний радиус лучей, мм
star_inner_ratio = 0.46;    // внутренний радиус / внешний
star_points      = 5;

hub_w            = 116;     // ширина центральной площадки под логотип
hub_k            = 0.72;    // сжатие площадки
hub_t            = 7.6;       // толщина площадки, мм

yarn_d           = 7.6;     // диаметр прутка решётки, мм
spine_d          = 7.6;     // диаметр центрального ребра луча
border_d         = 7.6;     // диаметр внешнего контура
lattice_steps    = 5;       // число ячеек вдоль луча
inset_ratio      = 0.74;    // внутренний контур / внешний
tip_d            = 7.6;     // скругление концов лучей

logo_thickness   = 0.41;    // высота рельефа логотипа
logo_line        = 2.0;     // толщина линий логотипа

cone_h           = 54;      // высота конуса, мм
cone_r_bottom    = 7;      // внутренний радиус снизу: посадка на макушку
cone_r_top       = 7;       // внутренний радиус сверху
cone_wall        = 2.6;     // толщина стенки конуса

tenon_w          = 12;      // ширина шипа звезды
tenon_h          = 22;      // длина шипа вниз от впадины
tenon_t          = spine_d; // высота шипа = диаметр центрального ребра
cone_drop        = 12;      // опустить конус ниже нижних прутьев решётки
mortise_floor    = 3;       // стенка под пазом, мм
joint_clearance  = 0.30;    // зазор шип-паз под печать и клей
joint_glue_gap   = 0.40;    // запас глубины паза под клей

assembled        = false;   // true = сборка, false = обе детали для печати
preview_mode     = false;   // true = быстрый рендер


function qfn() = preview_mode ? 8 : 50;

function star_vertex(i, outer_r, inner_r) =
    let (
        a = 90 + i * 180 / star_points,
        r = (i % 2 == 0) ? outer_r : inner_r
    )
    [r * cos(a), r * sin(a), hub_t / 2];

function lerp3(a, b, t) = a + (b - a) * t;


module ellipse_2d(w, k=0.72) {
    scale([w / 2, w * k / 2])
        circle(r = 1, $fn = 100);
}


// округлый пруток между двумя точками
module yarn(p1, p2, d) {
    hull() {
        translate(p1) sphere(d = d, $fn = qfn());
        translate(p2) sphere(d = d, $fn = qfn());
    }
}


module star_border(outer_r, inner_r, d) {
    for (i = [0 : star_points * 2 - 1])
        yarn(
            star_vertex(i, outer_r, inner_r),
            star_vertex((i + 1) % (star_points * 2), outer_r, inner_r),
            d
        );
}


// решётка одного луча: ребро, края и диагонали
module arm_lattice(tip, left, right, steps) {
    yarn([0, 0, hub_t / 2], tip, spine_d);

    for (j = [0 : steps - 1]) {
        t0 = j / steps;
        t1 = (j + 1) / steps;
        s0 = lerp3([0, 0, hub_t / 2], tip, t0);
        s1 = lerp3([0, 0, hub_t / 2], tip, t1);
        l0 = lerp3(left, tip, t0);
        l1 = lerp3(left, tip, t1);
        r0 = lerp3(right, tip, t0);
        r1 = lerp3(right, tip, t1);

        yarn(l0, l1, border_d);
        yarn(r0, r1, border_d);
        yarn(s0, l1, yarn_d);
        yarn(s0, r1, yarn_d);
        yarn(l0, s1, yarn_d);
        yarn(r0, s1, yarn_d);
    }
}


module lattice_star() {
    inner_r = star_outer_r * star_inner_ratio;
    inset_outer = star_outer_r * inset_ratio;
    inset_inner = inner_r * inset_ratio;

    color("red") {
        star_border(star_outer_r, inner_r, border_d);
        star_border(inset_outer, inset_inner, yarn_d);

        for (i = [0 : star_points - 1]) {
            tip   = star_vertex(i * 2, star_outer_r, inner_r);
            left  = star_vertex((i * 2 + star_points * 2 - 1) % (star_points * 2), star_outer_r, inner_r);
            right = star_vertex(i * 2 + 1, star_outer_r, inner_r);
            arm_lattice(tip, left, right, lattice_steps);
            translate(tip) sphere(d = tip_d, $fn = qfn());
        }

        // центральная площадка под логотип
        linear_extrude(hub_t, convexity = 3)
            ellipse_2d(hub_w, hub_k);

        star_tenon();
    }
}


// шип звезды; clearance > 0 даёт увеличенный контур для паза
module star_tenon(clearance = 0) {
    inner_r = star_outer_r * star_inner_ratio;
    extra_h = (clearance > 0) ? joint_glue_gap : 0;

    color("red")
        translate([
            -(tenon_w / 2 + clearance),
            -inner_r - tenon_h - extra_h,
            (hub_t - tenon_t) / 2 - clearance
        ])
            cube([
                tenon_w + 2 * clearance,
                tenon_h + extra_h + 10,
                tenon_t + 2 * clearance
            ]);
}


module star() {
    lattice_star();

    color("white")
        translate([0, 0, hub_t - 0.4])
            linear_extrude(logo_thickness, convexity = 3)
                build_logo(true, logo_line);

    color("white")
        rotate([180, 0, 180])
            translate([0, 0, -0.4])
                linear_extrude(logo_thickness, convexity = 3)
                    build_logo(true, logo_line);
}


module fastener() {
    mortise_depth = tenon_h - cone_drop + joint_glue_gap;
    solid_top = mortise_depth + mortise_floor;
    hollow_h = cone_h - solid_top;
    hollow_r_top = cone_r_bottom + (cone_r_top - cone_r_bottom) * hollow_h / cone_h;
  
    color("red")
        difference() {
            cylinder(
                h = cone_h,
                r1 = cone_r_bottom + cone_wall,
                r2 = cone_r_top + cone_wall,
                $fn = 50
            );
            
           translate([0,25,10]) 
                rotate([90,0,0])
                    cylinder( h = 50, r = 2.5,$fn = 30);
            
            translate([0, 0, -0.1])
                cylinder(
                    h = hollow_h + 0.1,
                    r1 = cone_r_bottom,
                    r2 = hollow_r_top,
                    $fn = 50
                );
        }
}


module body_tree_star() {
    union() {
        scale(logo_scale) {
            rotate([90, 0, 0])
                star();
        }
    }
}


module build_fasteners() {
    inner_r = star_outer_r * star_inner_ratio;
    cone_y = -hub_t / 2;
    cone_top_z = -inner_r - cone_drop;         // верх конуса ниже нижней впадины

    difference() {
        translate([0, cone_y, cone_top_z - cone_h])
            fastener();

        // паз по форме шипа звезды, с зазором под печать и клей
        scale(logo_scale)
            rotate([90, 0, 0])
                star_tenon(joint_clearance);
    }
}


if (assembled) {
    body_tree_star();
    build_fasteners();
} else {
    // звезда плашмя, конус стоймя рядом
    inner_r = star_outer_r * star_inner_ratio;

    star();
    translate([star_outer_r + 50, hub_t / 2, inner_r + cone_drop + cone_h])
        build_fasteners();
}