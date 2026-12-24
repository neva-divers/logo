// OpenSCAD model
// Логотип дайв клуба Neva Divers
// Version 3.2.0
// Author: msp
// Date: 2026-12-23
// ---------------------------------------------


// === ПАРАМЕТРЫ ===

logoFullForm        = true;         // форма логотипа: true - полная, false - малая

logoSimpleFont      = false;         // использовать простой шрифт для печати на 3D-принтере: true - простой, false - правильный

thickness_line      = 2.0;            //локальная переменная чтоб не ломать  модель, значение должно передаваться глобально  


shortTxtFont        = "Noto Serif:style=Bold";
shortTxtFontSimple  = "Noto Sans:style=Bold";
longTxtFont         = "Noto Sans:style=ExtraCondensed Bold";

txtUpperSpacing = 6;            // растояние между буквами
txtUpperSize    = 9;
txtUpperOffset  = -25;
txtUpperRadius  = 54;

txtLowerSpacing = 4.2;            
txtLowerSize    = 6;
txtLowerOffset  = 23;
txtLowerRadius  = 53;


// Волна
step            = 0.5;      
length          = 70;    
amplitude       = 2;   

module ellipse(w, k=0.6) {
    scale([w/2, w*k/2]) circle(r=1, $fn = 100);
}

module oval_ring(w, t, k=0.6) {
    difference() {
        ellipse(w, k);
        ellipse(w - 2*t, k);
    }
}

// --- ВОЛНА ---
module wave(thickness_line) {
    // Смещение для центрирования волны внутри овала
    translate([-25, -12, 0])
    for (i = [-20 : step : length]) {
        translate([i, amplitude * sin(i * 8), 0])
            circle(r = thickness_line, $fn = 50);
    }
}

// Маска, которая закрывает всё пространство НИЖЕ линии волны
module wave_bottom_mask() {
    translate([-25, -12, 0])
    polygon(concat(
        [for (i = [-20 : step : length]) [i, amplitude * sin(i * 8)]],
        [[length, -80], [-20, -80]]
    ));
}

// --- КОРОТКАЯ ФОРМА (ND) ---
module txt_short_form (font) {   
    translate([-4.6, 1, 0])
        text("N", font = font, size = 16, halign = "center", valign = "center");
    translate([4.6, 1, 0])
        text("D", font = font, size = 16, halign = "center", valign = "center");
}

// --- Текст по дуге ---
module arc_bottom_text(text_str, start_angle, txt_radius, txt_size, txt_spacing, txt_rotate) {
    chars = [for(i=[0:len(text_str)-1]) text_str[i]];
    
    char_angle = txt_spacing / txt_radius * 180 / PI;  // угол на символ 
    
    if (txt_rotate) {
        for(i = [0:len(chars)-1]) {
            char_angle_pos = start_angle + i * char_angle - (len(chars)-1) * char_angle / 2;
            rotate([0, 0, char_angle_pos])
            translate([0, txt_radius, 0])
            rotate([180, 0, 0])  // Дополнительный поворот на 180° по X
            mirror([1,0,0])
            text(chars[i], size=txt_size, font=longTxtFont, 
                 halign="center", valign="center", $fn=50);
        }
     } else { 
        for(i = [0:len(chars)-1]) {
            char_angle_pos = start_angle + i * char_angle - (len(chars)-1) * char_angle / 2;
            rotate([0, 0, -char_angle_pos + start_angle])
            translate([0, txt_radius, 0])
            text(chars[i], size=txt_size, font=longTxtFont, 
                 halign="center", valign="center", $fn=50);
        }
    }
}

// --- Текст по дуге ОВАЛА ---
// w_oval - ширина овала (горизонтальная ось)
// k_oval - коэффициент сжатия (вертикальная ось = w_oval * k_oval)
module arc_oval_text1(text_str, start_angle, w_oval, k_oval, txt_size, txt_spacing, txt_rotate) {
    chars = [for(i=[0:len(text_str)-1]) text_str[i]];
    
    a = w_oval / 2;
    b = (w_oval * k_oval) / 2;
    
    r_approx = (a + b) / 2; 
    char_angle_step = (txt_spacing / r_approx) * (180 / PI);
    total_angle = char_angle_step * (len(chars) - 1);
    
    for(i = [0:len(chars)-1]) {
        if (txt_rotate) {
            // НИЖНИЙ ТЕКСТ: инвертируем индекс (i), чтобы строка читалась слева направо
            angle = start_angle - (total_angle / 2) + (i * char_angle_step);
            
            x = a * cos(angle);
            y = b * sin(angle);
            
            // Угол наклона перпендикуляра к овалу
            normal_angle = atan2(a * sin(angle), b * cos(angle));
            
            translate([x, y, 0])
                rotate([0, 0, normal_angle + 90]) 
                    text(chars[i], size=txt_size, font=longTxtFont, halign="center", valign="center", $fn=50);
                    
        } else {
            // ВЕРХНИЙ ТЕКСТ: инвертируем индекс (i), чтобы строка читалась слева направо
            angle = start_angle + (total_angle / 2) - (i * char_angle_step);
            
            x = a * cos(angle);
            y = b * sin(angle);
            
            // Угол наклона перпендикуляра к овалу
            normal_angle = atan2(a * sin(angle), b * cos(angle));
            
            translate([x, y, 0])
                rotate([0, 0, normal_angle - 90]) 
                    text(chars[i], size=txt_size, font=longTxtFont, halign="center", valign="center", $fn=50);
        }
    }
}
// --- Текст по дуге ОВАЛА с точным шагом ---
module arc_oval_text(text_str, start_angle, w_oval, k_oval, txt_size, txt_spacing, txt_rotate) {
    chars = [for(i=[0:len(text_str)-1]) text_str[i]];
    num_chars = len(chars);
    
    a = w_oval / 2;
    b = (w_oval * k_oval) / 2;
    
    // Точное приближение Рамануджана для периметра эллипса
    h = pow(a - b, 2) / pow(a + b, 2);
    perimeter = PI * (a + b) * (1 + (3 * h) / (10 + sqrt(4 - 3 * h)));
    
    // Вычисляем средний радиус эллипса на основе его реального периметра
    r_exact = perimeter / (2 * PI);
    
    // Переводим шаг из миллиметров в точный угловой градус
    char_angle_step = (txt_spacing / r_exact) * (180 / PI);
    total_angle = char_angle_step * (num_chars - 1);
    
    for(i = [0:num_chars-1]) {
        if (txt_rotate) {
            // НИЖНИЙ ТЕКСТ (Ваш рабочий шаг)
            angle = start_angle - (total_angle / 2) + (i * char_angle_step);
            
            x = a * cos(angle);
            y = b * sin(angle);
            
            normal_angle = atan2(a * sin(angle), b * cos(angle));
            
            translate([x, y, 0])
                rotate([0, 0, normal_angle + 90]) 
                    text(chars[i], size=txt_size, font=longTxtFont, halign="center", valign="center", $fn=50);
                    
        } else {
            // ВЕРХНИЙ ТЕКСТ (Ваш рабочий шаг)
            angle = start_angle + (total_angle / 2) - (i * char_angle_step);
            
            x = a * cos(angle);
            y = b * sin(angle);
            
            normal_angle = atan2(a * sin(angle), b * cos(angle));
            
            translate([x, y, 0])
                rotate([0, 0, normal_angle - 90]) 
                    text(chars[i], size=txt_size, font=longTxtFont, halign="center", valign="center", $fn=50);
        }
    }
}



// --- СБОРКА  ---
module build_logo (logoFullForm, thickness_line, logoSimpleFont) {
    shortFont = logoSimpleFont ? shortTxtFontSimple : shortTxtFont;
    
    union() {
        
        // 1. Внутренняя рамка
        oval_ring(66, thickness_line*2, 0.66);

        // 2. Меридианы, обрезанные волной
        difference() {
            intersection() {
                oval_ring(49, thickness_line*2, 0.87); // Вертикальный эллипс (меридиан)
                ellipse(63, 0.68);      // Ограничение внутренним пространством
            }
            wave_bottom_mask();        // Удаляем всё, что ниже волны
        }

        // 3. Линия волны
        intersection() {
            wave(thickness_line);
            ellipse(66, 0.66); // Чтобы концы волны не вылезали за рамку
        }

        // 4. Линии
        intersection() { // правая
            translate([25, 0, 0]) square([20, thickness_line*2], center=true);
            ellipse(66, 0.6);
        }
        intersection() { // левая
            translate([-25, 0, 0]) square([20, thickness_line*2], center=true);
            ellipse(66, 0.6);
        }
        intersection() { // вертикальная
            translate([0, 16, 0]) square([thickness_line*2, 10], center=true);
            ellipse(66, 0.6);
        }
               
        // 5. Текст
        txt_short_form(shortFont);
        
        // 6. Полная форма      
        if (logoFullForm) {
            // Верхний текст (направление вверх, центр на 90 градусах)
            arc_oval_text("NEVA DIVERS", 90, 86, 0.65, txtUpperSize, txtUpperSpacing, false);
    
            // Нижний текст (перевернутый, центр на -90 градусах)
            arc_oval_text("ADVANCED TRAINING FACILITY", -90, 85, 0.69, txtLowerSize, txtLowerSpacing, true);

            // 6. Точки
            translate([-40, 8])circle (2.6, $fn = 100);
            translate([40, 8])circle (2.6, $fn = 100);
            
            // 7. Внешняя рамка
            oval_ring(108, thickness_line*2, 0.7);
        }
    }
}

// Рендер
build_logo(logoFullForm, thickness_line, logoSimpleFont);
