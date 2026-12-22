// OpenSCAD model
// Клубное украшение Neva-Divers на новогоднюю елку
// Club decoration for the Christmas tree
// vеrsion 1.0.1
// Author: msp
// Date: 2026-12-21
// =============================================
use <../../logo/src/logoND.scad>      // отсюда берем функцию < build_logo (logoForm, thickness_line); >

// === ПАРАМЕТРЫ ===

logo_scale  =   1.0;

// Переключатель качества для ускорения предпросмотра
preview_mode = false;  // true = быстрый рендер ($fn=8), false = нормальное качество ($fn=30)


module ellipse(w, k=0.6) {
    scale([w/2, w*k/2]) circle(r=1, $fn = 100);
}

module toy() {
    //scale(logo_scale)
        //основа
        color ("red")
        linear_extrude(2.0, convexity=3)
            ellipse(108, 0.7);
        
        // наносим лого - сторона1
        color ("white")
            translate([0, 0, 2])
                linear_extrude(3.0, convexity=3)
                    build_logo(true, 2.0); 
        
        // наносим лого - сторона2
        color ("white")
            rotate([180, 0, 180])  // Поворот на 180°
                linear_extrude(3.0, convexity=3)
                    build_logo(true, 2.0); 
    
}
    
// крепление на елку
module fastener() {
    
    difference() {
        color ("red")
        cylinder(h = 100, r1 = 9, r2 = 3.8, $fn = 50);
        color ("green")
            translate([0, 0, -30])
                cylinder(h = 100, r1 = 9, r2 = 4, $fn = 50);
    }
}


module body_tree_toy() {
    union() {
        
        //color ("red")
            scale(logo_scale) toy();
        
        color ("red")
            rotate([90, 0, 180])  // Поворот на 180°
                translate([0, 1, -136])
                   fastener(); 
        
    }
}


body_tree_toy();