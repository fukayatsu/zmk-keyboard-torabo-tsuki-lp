// 電池カバー (thin 版) の内側に、フレキ基板が通る浅い溝を掘る。
//   openscad -D 'side="R"' -o stl/cover_thin_R_flex.stl cover_flex.scad
// 元のカバー: https://github.com/ngsyst/bmp_boost_extender_mini (3d-models/torabo-tsuki-cover/torabo-tsuki-lp/STL、MIT)
// 座標は元の STL のまま (右: x = -27.55 が壁の内側の面、y = -61.0 が電池の場所の手前の端、z = -5.1 が下の縁)。
// 左の STL は右を z で裏返した形 (z' = -15 - z)。
side = "R";
gr_d  = 0.5;            // 溝の深さ (壁 2.0 → 1.5)
gr_y0 = -60.9;          // 手前の端 (電池の場所の端の壁のすぐ内側)
gr_y1 = -51.5;          // 奥の端 (フレキの帯 5.7 + 前後の余裕)
gr_z1 = 8.0;            // 上の端 (カバーの段 8.9 の下。フレキの帯の上の辺は 7.0)
module groove() translate([-27.55 - gr_d, gr_y0, -5.2]) cube([gr_d + 0.6, gr_y1 - gr_y0, gr_z1 + 5.2]);
if (side == "R") difference() {
    import("ext/controller-cover-aa_thin-Right.stl");
    groove();
} else difference() {
    import("ext/controller-cover-aa_thin-Left.stl");
    translate([0, 0, -15]) mirror([0, 0, 1]) groove();
}
