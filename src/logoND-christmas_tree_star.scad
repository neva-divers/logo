// OpenSCAD model
// Клубная звезда Neva-Divers на новогоднюю елку
// Club Christmas tree star with the logo inside
// version 1.2.0
// Author: msp
// Date: 2026-12-21
// =============================================
use <../../logo/src/logoND.scad>      // отсюда берем функцию < build_logo (logoForm, thickness_line); >

// === ПАРАМЕТРЫ ===

logo_scale       = 1.0;

rose_long_r      = 168;     // длинные лучи С/В/Ю/З, мм
rose_short_ratio = 0.70;    // короткие лучи / длинные

hub_w            = 116;     // ширина центральной площадки под логотип
hub_k            = 0.72;    // сжатие площадки
hub_t            = 12;      // толщина площадки, мм

ray_base_w_long  = 44;      // ширина длинного луча у центра
ray_base_w_short = 34;      // ширина короткого луча у центра
ray_base_t       = 12;      // толщина луча у центра
ray_tip_w        = 2.0;     // ширина на конце луча
ray_tip_t        = 2.0;     // толщина на конце луча
ray_root_r       = 10;      // лучи начинаются внутри площадки, чтобы стык был цельным

logo_thickness   = 0.45;     // высота рельефа логотипа
logo_line        = 2.0;     // толщина линий логотипа

cone_h           = 80;      // высота конуса, мм
cone_r_bottom    = 15;      // внутренний радиус снизу: посадка на макушку
cone_r_top       = 5;       // внутренний радиус сверху
cone_wall        = 2.5;     // толщина стенки конуса
cone_join        = 1.6;     // заход южного луча в крышку конуса, без полости

south_tip_w      = 12;      // ширина южного луча на стыке с конусом
south_tip_t      = 8;       // толщина южного луча на стыке с конусом

// Переключатель качества для ускорения предпросмотра
preview_mode = false;  // true = быстрый рендер ($fn=8), false = нормальное качество ($fn=30)


module ellipse_2d(w, k=0.72) {
    scale([w / 2, w * k / 2])
        circle(r = 1, $fn = 100);
}


// ромб сечения луча: ширина по X, толщина по Y
module ray_section(w, t) {
    polygon([
        [ w / 2, 0],
        [ 0,  t / 2],
        [-w / 2, 0],
        [ 0, -t / 2]
    ]);
}


// луч вдоль +X, сужается к концу
module tapered_ray(len, w0, t0, w1, t1) {
    hull() {
        rotate([90, 0, 90])
            linear_extrude(0.4, center = true)
                ray_section(w0, t0);
        translate([len, 0, 0])
            rotate([90, 0, 90])
                linear_extrude(0.4, center = true)
                    ray_section(w1, t1);
    }
}


module compass_rose_3d() {
    short_r = rose_long_r * rose_short_ratio;
    cone_top_z = -rose_long_r + 38;
    south_ray_end = -cone_top_z + cone_join;   // южный луч заканчивается в крышке конуса

    color("red") {
        // центральная площадка
        linear_extrude(hub_t, convexity = 3)
            ellipse_2d(hub_w, hub_k);

        // 8 объёмных лучей
        for (i = [0 : 7]) {
            long = (i % 2 == 0);
            south = (i == 4);
            rotate([0, 0, 90 + i * 45])
                translate([ray_root_r, 0, hub_t / 2])
                    tapered_ray(
                        (south ? south_ray_end : (long ? rose_long_r : short_r)) - ray_root_r,
                        long ? ray_base_w_long : ray_base_w_short,
                        ray_base_t,
                        south ? south_tip_w : ray_tip_w,
                        south ? south_tip_t : ray_tip_t
                    );
        }
    }
}


module star() {
    compass_rose_3d();

    // логотип — сторона 1
    color("white")
        translate([0, 0, hub_t - 0.4])
            linear_extrude(logo_thickness, convexity = 3)
                build_logo(true, logo_line);

    // логотип — сторона 2
    color("white")
        rotate([180, 0, 180])
            translate([0, 0, -0.4])
            linear_extrude(logo_thickness, convexity = 3)
                build_logo(true, logo_line);
}


// полый конус под макушку ёлки, отверстие снизу
module fastener() {
    color("red")
        difference() {
            cylinder(
                h = cone_h,
                r1 = cone_r_bottom + cone_wall,
                r2 = cone_r_top + cone_wall,
                $fn = 50
            );
            translate([0, 0, -0.1])
                cylinder(
                    h = cone_h - cone_wall,
                    r1 = cone_r_bottom,
                    r2 = cone_r_top,
                    $fn = 50
                );
        }
}


module body_tree_star() {
    // после rotate([90,0,0]) лицевая сторона смотрит в -Y, тыльная — в +Y
    cone_y = -hub_t / 2;                   // конус по центру толщины луча
    cone_top_z = -rose_long_r + 38;        // конус на нижнем луче

    union() {
        scale(logo_scale) {
            rotate([90, 0, 0])
                star();

            translate([0, cone_y, cone_top_z - cone_h])
                fastener();
        }
    }
}


body_tree_star();
