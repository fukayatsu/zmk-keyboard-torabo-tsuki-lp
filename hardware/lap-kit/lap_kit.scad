// torabo-tsuki LP (L) simple-case lap kit
//   - wedge (L/R): 公式シンプルケースの下に既存M2ネジ穴で共締めする一様な厚さの板 (ハの字に配置)。
//                  手前にパームレスト置き場のプレートを一体で持つ (上面を下にして 1 部品で印刷)
//   - hinge: スガツネ HG-TS03 (トルクヒンジ) 1 個で左右のウェッジの底を直接つなぐ。背中合わせにたたむ
//
// part = "assembly" | "wedge_L" | "wedge_R" | "coupon_L" | "coupon_R" | "coupon_pcb" | "pcb_cover"
part = "assembly";

// 公式リポジトリ (sekigon-gonnoc/torabo-tsuki-lp) を ./official に clone して使う
STL_DIR = "official/3d-models/STL/option/L-size/";
STL_L = str(STL_DIR, "torabo-tsuki-lp-L-simple-case-left-key.stl");
STL_R = str(STL_DIR, "torabo-tsuki-lp-L-simple-case-right-tb.stl");

/* ---------- 調整パラメータ ---------- */
tent   = 0;    // ウェッジの厚みで付けるテンティング角 [deg] (使わない。テンティングはヒンジの角度 use_th で付ける)
pitch  = 0;    // 前後の傾斜 [deg] (奥が上がる)
splay  = 8;    // ハの字 片側あたり [deg] (奥が近く手前が開く)

pl_t     = 5.4;   // 板の厚さ (ウェッジ・置き場で共通)
// ヒンジ: スガツネ HG-TS03 (トルク 0.35 N·m、フリーストップ) 1 個を、左右のウェッジの底に羽根を埋めてねじ止め。
// 平らなとき羽根の取付面が上 (ウェッジ側)、軸筒は下に出る。軸は中心線上、取付面から hn_off 下 (底面より下)
// なので、背中合わせにたたむ間ずっと左右の半身は中心線の自分の側にいる (ぶつからない)。
// 羽根は M4 皿小ねじ (六角穴付き) を上から通し、底の羽根側を薄型ナットで留める (2026-11-13 に下からのボルト + 上面の
// 袋ナットから変更。袋ナットが電池カバーに近すぎ、いちばん奥のナットを外さないとカバーを外せなかったため)。
// 皿の座ぐりで頭は上面と面一になり、上には何も出ない。ネジはケースの外 (左右の間) に来るので、
// 左右の間隔を広げ (x_off)、ウェッジの内側にヒンジ用の張り出し (hn_tab) を足す。
// 寸法はメーカー図 (2026-11-12 確認): 全長 32・開いた幅 36・穴ピッチ 18 × 21・M4 穴 Ø4.3・板厚 1.2・軸筒 Ø7.5・取付面から軸 4.25
// JLC3DP に出す版 (-D jlc3dp=true)。JLC3DP の設計ガイドライン (穴の公差 ±0.3 mm で小さくなる側に寄る、
// 組み合わせる部品のすきまは 0.2 mm 以上) に合わせて、M2 の通し穴・皿の座ぐり・M4 ナットの穴を 0.3 mm 広げ、
// 基板のまわりのすきまを 0.25 mm にする。自分で印刷する版 (false) の寸法は変えない
jlc3dp = false;
fit_h  = jlc3dp ? 0.3 : 0;
hn_len   = 32;    // 全長 (軸方向)
hn_w     = 18;    // 軸の中心から羽根の端まで (開いた幅 36 の半分)
hn_t     = 1.2;   // 羽根の板厚
hn_d     = 7.5;   // 軸筒の直径
hn_off   = 4.25;  // 羽根の取付面から軸の中心まで
hn_holes = [[10.5, -9], [10.5, 9]];   // 片側の羽根の穴 [軸からの距離 (ピッチ 21 の半分), 丁番の中心からの y (ピッチ 18)]
hn_hole  = 4.3;
hn_ycs   = [-26, -76];  // 丁番の中心 (world y)。2 個を同じ軸 (中心線) に前後に離して並べ、使用時の剛性を上げる
                        // (2026-11-12: 1 個 (-25 -> -50) から 2 個 (-35, -85) に。2026-11-15: 上面のネジが面一になったので
                        //  奥へ寄せて張り出し (奥の縁は中心で y 約 1.6、手前の端は hn_ty0) の中で前後対称に。
                        //  丁番どうしの間は 18 mm、奥・手前の余白は約 12 mm。いちばん奥の皿の座ぐり Ø9 と
                        //  ケースのすきまは約 0.4 mm で、これ以上奥へは寄せられない)
hn_bolt  = 4.5;   // M4 ボルトの通し穴
hn_csk_d = 9.0 + fit_h;   // 皿の座ぐりの上面での直径 (六角穴付き皿ボルト M4 の頭 Ø8.96 以下。90° の円錐、深さ 2.25)。
                  // 上面を下にして印刷するので 45° の円錐はブリッジなしで出る
hn_nut   = 7 + fit_h;     // M4 薄型ナット (3 種) の二面幅
hn_nut_h = 2.4;   // 薄型ナットの厚さ
hn_tip   = 0.2;   // ナットから出るネジ先の目安 (M4x8: 板 5.4 + ナット 2.4 = 7.8)
hn_er    = 5;     // 張り出しの内側の縁 (当たり面) の前後の角の R (たたんだとき上に来る角)
hn_fr2   = 15;    // 張り出しの手前の付け根の R (置き場へ向かう斜めの縁との鈍角)
hn_tab_m = 3;     // 張り出しの羽根の掘り込みからの余白 (y 方向)
use_th   = 8;     // 使用時の片側テンティング角 [deg] (ヒンジの角度)。左右の内側の面がこの角度でぴったり当たり、平らな側へは戻らない
hn_clr   = 0.3;   // 羽根・軸筒のまわりのすきま
// 張り出し (2 個をまたぐ 1 枚) の前後の端
hn_ty0   = -104.3;  // 手前の端は固定 (丁番を -85 に置いていたときの位置 = ケース手前の内側の角のあたり。丁番を動かしても形を変えない)
hn_ty1   = max(hn_ycs) + hn_len / 2 + hn_clr + hn_tab_m;
hn_za    = hn_t - hn_off;  // 軸の高さ (底面 z=0 より下)
// 開閉検出の基板は、2 個の丁番の間 (中心 sw_yc、掘り込みの間の幅 2 * sw_gap) に置く
sw_gap   = (hn_ycs[0] - hn_ycs[1]) / 2 - hn_len / 2 - hn_clr;  // 中心から丁番の掘り込みまで (8.7)
sw_yc    = (hn_ycs[0] + hn_ycs[1]) / 2;   // 基板の中心 (world y)
function sw_xe() = x_off - sw_yc * tan(splay);   // ケースの内側の辺の x (半身の座標、y = sw_yc のところ)

// M2 のネジ (基板と底のふたの共締め)
md_bolt = 2.3 + fit_h;    // M2 の通し穴
md_csk_d = 4.2 + fit_h;   // 皿の座ぐりの上面での直径 (M2 皿小ねじの頭 Ø3.8〜4)
md_nut  = 4.0;    // M2 ナットの二面幅
md_nut_p = md_nut + 0.2;  // ナットの掘り込みの二面幅。ナットの対角 (規格の最小 4.32) より小さくして回り止めにする。
                          // 2026-12-21: JLC3DP 版は fit_h を足して 4.5 にしていたが、SLA の実物でナットが空回りしたのでやめた

// ---------- 開閉検出 (基板、2026-12-03) ----------
// はんだ付けなしで組めるよう、JLCPCB で作る FR4 基板 (実装込み) とフレキ基板にする。基板はウェッジの底のくぼみに
// 直接はめ、上からの M2 皿小ねじ 2 本と底のふた・ナットで留める。設計データは pcb/ (KiCad)。
// (2026-12-05〜12-21 は、基板を別部品のホルダ (モジュール) に付けてウェッジに差し込む形だった。実物で動いたので、
//  2026-12-21 にホルダをウェッジと一体にした。マイクロスイッチ版・ポゴピン版も同じときに廃止。git の履歴 94d536a 以前)
// R の基板: 横向き 4 極ポゴピン Xinyangze YZ165615055F-04025-02 (LCSC C54799748。2.50 ピッチ、ハウジング 11 x 3.5 x 2.5、
//   ピンの軸は基板面から 1.3、ハウジングの前から自由長 2.0・作動位置 0.5 (押し込み 1.5)、1 本 120 g)
// L の基板: 横向き 4 極の受け KERUI KZF04P03UFT1-R (LCSC C55342482。JLCPCB の在庫品。2.50 ピッチ、ハウジング 11 x 3.5 x 2.5、
//   接点はすり鉢形 Ø1.27・120° (深さ約 0.37)、中心は基板面から 1.30、表面実装で基板の裏には何も出ない)。
//   2026-12-05 に Mill-Max 399-10-104-10-008000 (取り寄せ品、足が基板の裏へ 1.6 出る) から変更
// どちらも FPC コネクタ JUSHUO AFA07 (1.0 ピッチ 4 極、高さ 2.5。R は下接点 -S04FCA、L は上接点 -S04ECA) で
// フレキ基板 (電池の + 極に挟む電極) とつなぐ。フレキは左右同じもの (L は裏返して使うので接点の向きが逆)。
// 基板 (16.0 x 15.6 x 厚さ 1.6) は部品面を上 (ウェッジの中) に向け、底から掘ったくぼみにはめる。基板の下の面は
// ウェッジの底と面一。部品はその上の空洞 (天井 pb_cz) に入り、基板がふたになる。
// ピンの軸は半身の z = 2.9。ハウジングの前・受けの面は、軸の高さで当たり面から pb_rec 後ろ (開いたときのすきま
// 2 * pb_rec = 0.47、押し込み約 1.5)。たたんだとき、ピンの先は当たり面から約 1.8 出る。
pb_w    = 15.6;   // 基板の幅 (y)
pb_l    = 16.0;   // 基板の長さ (x)
pb_t    = 1.6;    // 基板の厚さ
pb_clr  = jlc3dp ? 0.25 : 0.15;   // 基板のまわりのすきま
pb_ax   = 1.3;    // ピンの軸・受けの面の中心の高さ (基板の部品面から)
pb_rec  = 0.236;  // ハウジングの前 / 受けの面を、軸の高さで当たり面から引っ込める量
pb_ovh  = 0.2;    // ハウジングの前 / 受けの面が基板の前の端から出る量
pb_cz   = 4.25;   // 部品の空洞の天井 (ハウジング 2.5 + 基板 1.6 + すきま)
pb_seat = 0.75;   // 基板を受ける段の幅 (左右)
pb_su   = 8.0;    // ネジの位置 (基板の前の端から)
pb_sy   = 5.8;    // ネジの位置 (中心から ±y)
pb_boss = 4.0;    // ネジのまわりの柱 (天井から基板まで。締める力を受ける)
pb_fw   = 7.2;    // フレキの通り道の幅 (フレキの端は幅 5.0)
pb_fz   = 3.0;    // フレキの通り道の天井
// フレキの長穴 (上面へ抜ける)。ケースの座標 (local。x = 0 がケースの内側の辺、内側 = ヒンジ側が −) で、電池ケースと平行。
// フレキの縦の帯 (面は x = −0.2〜−0.4、y = −54.6〜−48.9) が通る。電池カバーの壁 (厚さ 2.0、外側の面は x = 約 −2.0) の
// 真下に入れて、上から見えにくくする (2026-12-21。それまではヒンジの向きの 3.5 × 7.2 の穴で、x = −3.0 まで届き、
// カバーの壁の外に少し見えていた)。x > 0 はケースの床の下
fs_x0   = -1.5;   // 内側 (ヒンジ側) の端
fs_x1   = 1.0;    // ケースの下へ入る端
fs_y0   = -54.6 - 0.75;   // 手前の端 (帯の手前の辺 −54.6 から 0.75)
fs_len  = 10.0;   // 長さ。2026-12-21 に 7.2 から。奥へ伸ばした (帯の奥の辺 −48.9 から 3.55。電極の側を通しやすく)。
                  // 手前は電池カバーの手前の角が近いので伸ばさない
pb_pin_out = 0.4; // 確認用の形で、ピンの先がハウジングの前から出る量 (押された位置。たたむ確認では 2.0)
function pb_xs(z) = -(z - hn_za) * tan(use_th);              // 当たり面の x (半身の座標、R 向き)
function pb_xf() = pb_xs(pb_t + pb_ax) + pb_rec;             // ハウジングの前 / 受けの面
function pb_xb() = pb_xf() + pb_ovh;                         // 基板の前の端

// ---------- 開閉検出のスイッチ版 (2026-12-28。ポゴピン版と並べて試す) ----------
// sw_type = "switch" で、ポゴピン・受けの代わりに、左右それぞれの基板に横押しの検出スイッチ HRO K5-1617SA-01 (LCSC C145829、
// 表面実装、高さ 1.8、0.1 A 30 V、5 万回、20 gf、押すと ON) を 1 個ずつ置く。当たり面に金属の接点が出ない。
// 基板の外形・ネジ・FPC コネクタ・底のふた・フレキ・くぼみはポゴピン版と同じ。基板は pcb/lapkit_sw_R・lapkit_sw_L
// (違いは FPC コネクタの接点の向きだけ。スイッチの位置は pcb/gen_pcb.py の SW_BU・SW_V と合わせる)。
// スイッチ (図面から): 本体 5.7 x 4.4。レバー (厚さ 0.6、基板の面から 1.05〜1.65) は本体の前から 2.2 出て、押されると
//   片側へ回りながら沈む。残り 1.9 で ON、0 (本体の前と面一) まで沈む。
// スイッチは当たり面から引っ込め、相手のウェッジの突起 (sw_boss) がレバーを押す。たたんだとき、レバーの先は当たり面より
// 内側にあり (約 0.1)、外に出るのは樹脂の突起だけ。開いたとき、突起の先は本体の前から約 0.8 (ON まで 1.1、底まで 0.8 の余裕)。
// 左右の基板は同じ向きで付くので、互いに 180° 回した関係になる (L 側は y も反転: ymir)。レバーの通り道と突起は y が重ならない。
// 空洞の前は、突起とレバーの通るところ以外を壁でふさぐ (突起はこの壁から出る)。
// 自分で印刷するとき、突起は横に 1.5 張り出すのでサポートが要る (JLC3DP の SLA では不要)
sw_type  = "pogo";   // "pogo" | "switch"
sw_bu    = 1.88;     // スイッチの本体の前 (基板の前の端から)
sw_cy    = 0.8;      // スイッチの中心 (基板の中心から。R 向きの半身の y。基板の v とは符号が逆)
sw_lz    = 1.35;     // レバーの中心の高さ (基板の部品面から)
sw_boss  = 1.5;      // 突起が当たり面から出る量
sw_by    = [-3.5, -0.4];   // 突起の y の範囲 (相手のレバーの通り道 0.7〜3.2 を反転した −3.2〜−0.7 を覆う)
sw_bh    = 1.6;      // 突起の高さ (レバーの厚さ 0.6 の上下に 0.5 ずつ)
sw_wu    = 1.45;     // 前の壁の後ろの端 (基板の前の端から。スイッチの本体の前の 0.43 手前)
sw_wy    = [-0.1, 4.0];    // 壁の無い範囲 (自分のレバーの通り道)。相手の突起はこの中の sw_by を反転した 0.4〜3.5 に入る
sw_lev_out = 0.7;    // 確認用の形で、レバーの先が本体の前から出る量 (押された位置。出た位置は 2.2)
function sw_xbd() = pb_xb() + sw_bu;                         // スイッチの本体の前の x
// 開いたとき、相手の突起の先からスイッチの本体の前までの距離 (0〜1.9 で ON。狙いは 0.8)
function sw_gap_on() = (sw_xbd() - pb_xs(pb_t + sw_lz)) * cos(use_th) - sw_boss;
module ymir(side) mirror([0, (sw_type == "switch" && side == "L") ? 1 : 0, 0]) children();

// ウェッジの厚さ: 置き場部分と同じ (2026-11-11 に 8.65 から変更。ポケット・磁石が無くなったため)
wedge_t  = pl_t;

// パームレスト (W80 x D60 x H18, 角 R3 の角丸長方形)
pr_w     = 80;
pr_d     = 60;
pr_h     = 18;
pr_r     = 3;     // パームレストの角 R
pr_rot   = 5;     // ウェッジに対する追加のハの字 [deg] (手前が外へ開く)。2026-11-23 に 0 にしたが、2026-12-09 に 5 へ戻した
// 置き場は上から見てパームレストと同じ外形の平らな板 (くぼみ・縁なし。両面テープで貼る)
fill_band = 5;    // 置き場とつなぐときに使うウェッジ手前の帯の幅 (手前面 FE から奥へ)

// クッションゴム (3M CS-01、丸形 Ø7.9 × 2.2) を貼る底のくぼみ。使用時 (テンティング) に机に届く外側の縁に沿って片側 3 個
ft_d     = 8.5;   // くぼみの直径 (Ø7.9 + すきま)
ft_dep   = 0.5;   // くぼみの深さ (ゴムは底から 1.7 出る)
// 位置 (local, R 向き): 奥の外側の角 / 外側の縁のケース手前寄り / 置き場の手前外側の角 (角から 9 mm 内側)。
// 外側の縁の M2 ネジ (x 149.2, y -20.2 / -77.2) の座ぐりは避ける
function ft_pos() = [[144, -10], [144, -90],
    [pr_cx, pr_cy] + rot2(pr_rot, [pr_w / 2 - 9, -pr_d / 2 + 9])];

screw_d   = 2.4 + fit_h;  // M2 通し穴
head_d    = 4.6;  // なべ頭用ザグリ
skin      = 1.5;  // ザグリ天井 (=ケース底面からの肉厚) -> M2x6 想定 (ケース側に Ø5x0.7 座ぐりあり)

/* ---------- ケース実測値 (公式STL座標) ---------- */
// ピボット = 内側直線辺の奥端, ケース底面
P_L = [-59.2, 134.0, -6.6];
P_R = [-27.5, 134.0, -6.6];
HOLES_L = [[-208.4,113.6],[-208.4,56.6],[-115.2,121.6],[-70.5,38.9]];
HOLES_R = [[121.7,113.8],[121.7,56.8],[28.5,121.8],[-16.2,39.1]];
W_CASE = 154;
Y_FRONT = -107.6;  // ケース手前端 (親指部分, ピボット基準 local y)
FE      = -98.2;   // 手前の直線辺 (local x 42〜151) の y
BK      = [[7.0, 4.08], [36.4, 5.26]];  // 奥の直線辺 (内側の段より外側) の 2 点 (local)

// 置き場の中心 (local)。x: 回転前のパームレストの外側の辺がウェッジの外側の辺 (x = W_CASE) から pr_out はみ出す位置
// (2026-11-23 に 0 にしたが、2026-12-09 に 5 へ戻した。0 ならケースの外側の辺と置き場の外側の辺が 1 本の直線になる)
pr_out   = 5;
pr_cx    = W_CASE + pr_out - pr_w / 2;
pr_back  = 25;    // 2026-11-11 に一体印刷 (ベッド 220) のため置き場を 25 mm 奥へ
pr_cy    = FE - 0.5 - 2.4 - 41 - 50 + pr_back;  // 2.4: 旧縁幅 (中心位置を保つ)

// 左右の並進。ヒンジのネジ (穴 x=10.5 のまわり、皿の座ぐり Ø9) がケースの外に出るよう求めた値
// (2026-11-11 に 1.1 から変更、2026-11-12 にヒンジ穴が軸から 10.5 と分かり 12.5 -> 13。奥側の最接近 2.25 -> 約 26 mm)
x_off = 13;

z_lift = wedge_t + W_CASE * sin(tent) - Y_FRONT * sin(pitch);
$fn = 48;

function sgn(side) = side == "L" ? -1 : 1;
// local(ピボット原点, ケース底面 z=0) -> world の 2D 写像 (z=0 平面上の点)
function rot2(a, p) = [p[0]*cos(a) - p[1]*sin(a), p[0]*sin(a) + p[1]*cos(a)];
function to_world2(side, p) =
    [sgn(side) * x_off, 0] + rot2(sgn(side) * splay, [p[0] * cos(tent), p[1] * cos(pitch)]);

module place(side) {
    s = sgn(side);
    translate([s * x_off, 0, z_lift])
        rotate([0, 0, s * splay])
            rotate([pitch, 0, 0])
                rotate([0, s * tent, 0])
                    children();
}

// local 座標 (R 向き = +x で書く) を world の床面 (z=0 基準) へ。to_world2 と同じ写像。L は x 反転
module local3(side) {
    s = sgn(side);
    translate([s * x_off, 0, 0]) rotate([0, 0, s * splay])
        scale([cos(tent), cos(pitch), 1]) mirror([side == "L" ? 1 : 0, 0, 0]) children();
}

module case_stl(side) {
    P = side == "L" ? P_L : P_R;
    translate(-P) import(side == "L" ? STL_L : STL_R);
}

// ケース底面の外形 (ネジ穴・小さな切欠きを埋める)
module outline(side) {
    offset(r = -3) offset(r = 3)
        projection(cut = true) translate([0, 0, -0.2]) case_stl(side);
}

// local 矩形 [x0,x1]x[y0,y1] を world 2D 多角形に
module lrect(side, x0, x1, y0, y1)
    polygon([for (p = [[x0, y0], [x1, y0], [x1, y1], [x0, y1]]) to_world2(side, p)]);

/* ---------- ヒンジ (スガツネ HG-TS03) ---------- */

module ycyl(x, z, y0, y1, d) translate([x, y1, z]) rotate([90, 0, 0]) cylinder(d = d, h = y1 - y0, $fn = 48);
// R 側のウェッジから除く部分 (world): 羽根の掘り込み (底面と面一)・軸筒の逃げ・下穴
module hn_cut_R() for (yc = hn_ycs) {
    y0 = yc - hn_len / 2 - hn_clr; y1 = yc + hn_len / 2 + hn_clr;
    translate([-1, y0, -1]) cube([hn_w + hn_clr + 1, y1 - y0, 1 + hn_t]);
    ycyl(0, hn_za, y0, y1, hn_d + 2 * hn_clr);
    for (h = hn_holes) translate([h[0], yc + h[1], 0]) {
        translate([0, 0, -1]) cylinder(d = hn_bolt, h = wedge_t + 2, $fn = 24);
        // 皿の座ぐり (上面に開く 90° の円錐)
        translate([0, 0, wedge_t - (hn_csk_d - hn_bolt) / 2])
            cylinder(d1 = hn_bolt, d2 = hn_csk_d + 0.02, h = (hn_csk_d - hn_bolt) / 2 + 0.01, $fn = 48);
    }
}
function nut_cd(s) = s * 2 / sqrt(3);   // 二面幅 -> 外接円の直径
// ウェッジ内側のヒンジ用の張り出し (world 2D, R)。中心線近くからケースの中まで
module hn_tab_R() let(y0 = hn_ty0, y1 = hn_ty1, r = 2)
    translate([-3, y0]) offset(r = r) offset(delta = -r) square([60, y1 - y0]);  // 内側は stop_cut で切る
module hn_tab(side) if (side == "R") hn_tab_R(); else mirror([1, 0]) hn_tab_R();
// 張り出しの奥: 張り出しからケースの奥の辺まで、左右のケースの間のへこみと奥の内側の角の段を埋める。
// 奥の縁はケースの奥の直線辺 (BK) をそのまま中心線まで延ばした直線 (ケースの辺とは同じ直線でつながる)
module hn_back_fill_R() let(a = to_world2("R", BK[0]), b = to_world2("R", BK[1]),
                            yl = a[1] + (b[1] - a[1]) / (b[0] - a[0]) * (-3 - a[0]))
    polygon([[-3, hn_ty1 - 3], [-3, yl], a, [a[0], hn_ty1 - 3]]);
// 張り出しの手前: 置き場へ向かう斜めの縁とのへこんだ角 (鈍角) を半径 hn_fr2 で埋める。丸め処理 (offset 往復) は
// 張り出しのまわりの箱の中だけに掛け、元の外形と union する (全体に掛けると丸め誤差で段差が出るため)
module hn_tab_fill(side) {
    if (side == "R") hn_back_fill_R(); else mirror([1, 0]) hn_back_fill_R();
    hn_round(side, hn_fr2, hn_ty0 - 3 * hn_fr2, hn_ty0 + hn_fr2);
}
module hn_round(side, r, y0, y1) intersection() {
    offset(r = -r) offset(r = r) union() { base2d(side); hn_tab(side); }
    mirror([side == "L" ? 1 : 0, 0]) translate([-3, y0]) square([60, y1 - y0]);
}
// 張り出しの内側の縁 (当たり面) の前後の角を半径 hn_er で丸める切り取り (R)。当たり面は傾いているので、
// 当たり面の位置 (2D の x = 0) で丸めた形を当たり面に沿って斜めに押し出す (y 方向は変わらない)
module hn_corner_cut_R() let(yb = to_world2("R", BK[0])[1], r = hn_er,
                             t = tan(use_th))
    multmatrix([[1, 0, -t, hn_za * t], [0, 1, 0, 0], [0, 0, 1, 0]]) translate([0, 0, -1])
        linear_extrude(wedge_t + 2) for (b = [[hn_ty0 - 5, hn_ty0 + r + 1], [yb - 3 * r, yb + 5]])
            difference() {
                translate([-5, b[0]]) square([r + 6, b[1] - b[0]]);
                offset(r = r) offset(delta = -r) intersection() {
                    top2d("R");
                    translate([0, -500]) square(1000);
                }
            }
module hn_corner_cut(side) if (side == "R") hn_corner_cut_R(); else mirror([1, 0, 0]) hn_corner_cut_R();
module hn_cut(side) if (side == "R") hn_cut_R(); else mirror([1, 0, 0]) hn_cut_R();

// 丁番の形 (確認用)。羽根は side ごと (R 側に軸筒を含める)。hn_ycs の全部
module hinge_leaf(side, barrel = true) for (yc = hn_ycs) hinge_leaf1(side, yc, barrel);
module hinge_leaf1(side, hn_yc, barrel) let(sx = sgn(side), y0 = hn_yc - hn_len / 2) {
    difference() {
        translate([sx > 0 ? 0 : -hn_w, y0, 0]) cube([hn_w, hn_len, hn_t]);
        for (h = hn_holes) translate([sx * h[0], hn_yc + h[1], -1]) cylinder(d = hn_hole, h = 5, $fn = 16);
    }
    // 羽根から軸筒へ下りる部分
    translate([sx > 0 ? 0 : -hn_d / 2, y0, hn_za]) cube([hn_d / 2, hn_len, -hn_za]);
    if (side == "R" && barrel) difference() {
        ycyl(0, hn_za, y0 + 1.5, y0 + hn_len - 1.5, hn_d);
        ycyl(0, hn_za, y0, y0 + hn_len, 2);
    }
    // 底の薄型ナットとネジ先、上面と面一の皿頭 (座ぐりより少し小さく描く)
    for (h = hn_holes) translate([sx * h[0], hn_yc + h[1], 0]) {
        translate([0, 0, -hn_nut_h]) rotate(30) cylinder(d = nut_cd(hn_nut), h = hn_nut_h, $fn = 6);
        translate([0, 0, -hn_nut_h - hn_tip]) cylinder(d = 4, h = hn_tip + 0.01, $fn = 24);
        translate([0, 0, wedge_t - 2.2]) cylinder(d1 = 4, d2 = 8.4, h = 2.2, $fn = 32);
    }
}
// たたむ: 半身を軸 (中心線、z = hn_za) まわりに th 度回す (+ で外側が下がる = 背中合わせ。th = use_th が使用時)
module fold(side, th) translate([0, 0, hn_za]) rotate([0, sgn(side) * th, 0]) translate([0, 0, -hn_za]) children();
// 左右の内側の面 (当たり面): 軸を通り、use_th だけたたんだときに鉛直 (中心面) になる面。
// 半身の座標 (th = 0) では上ほど中心線を越えて反対側へ出る (use_th 8 で上面で約 1.2 mm)
module stop_cut(side) mirror([side == "L" ? 1 : 0, 0, 0])
    translate([0, 0, hn_za]) rotate([0, -use_th, 0]) translate([-1000, -500, -500]) cube(1000);

/* ---------- 開閉検出 (基板) ---------- */

// 半身の座標 (R 向き、y は基板の中心から) で書いたものを置く
module sw_frame(side) mirror([side == "L" ? 1 : 0, 0, 0]) translate([0, sw_yc, 0]) children();
// フレキ基板の形 (確認用、基板版)。寸法は pcb/gen_flex.py と合わせる。電極 → 腕 → 縦の帯 → 端
fx_t = 0.2;
module fx_dummy(side) {
    // 端: 底の溝をまっすぐ進み、基板の FPC コネクタへ (基板の上 1.0)
    sw_frame(side) translate([pb_xb() + 12.1, -2.5, pb_t + 1.0]) cube([sw_xe() - pb_xb() - 12.1 - 0.1, 5.0, fx_t]);
    local3(side) translate([0, 0, wedge_t]) {
        // 縦の帯: ケースの内側の辺の外 0.2。電池ボックスの側面とカバーの間
        translate([-0.2 - fx_t, -54.6, -2.7]) cube([fx_t, 5.7, 16.3]);
        // 腕: 電池ボックスの低い側壁の上
        translate([-0.2 - fx_t, -54.6 - fx_t, 10.6]) cube([5.0 + fx_t, fx_t, 3.0]);
        // 電極: 電池の + 極の前 (中心は辺から 8.5、高さ 9.95)
        translate([4.8, -54.6 - fx_t, 6.25]) cube([7.4, fx_t, 7.35]);
        translate([8.5, -54.6 - fx_t / 2, 9.95]) rotate([90, 0, 0]) cylinder(d = 6.4, h = fx_t + 0.3, center = true, $fn = 32);
    }
}
module pb_dummy(side) sw_frame(side) ymir(side) pb_dummy0(side == "R");
// フレキの長穴 (上面へ抜ける)。ケースの向き (local) の細長い穴で、電池カバーの壁の真下に入る
module fx_slot(side) local3(side) translate([fs_x0, fs_y0, -1]) cube([fs_x1 - fs_x0, fs_len, wedge_t + 2]);

// 以下は sw_frame の中 (R 向き) の半身の座標。ウェッジから除く部分
module pb_cut(side = "R") let(hw = pb_w / 2 + pb_clr, xe = pb_xb() + pb_l + 0.2) {
    difference() {
        union() {
            // 基板のくぼみ (底と面一)
            translate([-5, -hw, -5]) cube([5 + xe, 2 * hw, 5 + pb_t + 0.05]);
            // 部品の空洞
            translate([-5, -(hw - pb_seat), -5]) cube([5 + xe, 2 * (hw - pb_seat), 5 + pb_cz]);
        }
        // ネジのまわりの柱 (基板の上の面まで)
        for (sy = [-1, 1]) translate([pb_xb() + pb_su, sy * pb_sy, pb_t + 0.05]) cylinder(d = pb_boss, h = 10, $fn = 32);
        // スイッチ版: 空洞の前の壁 (基板の上 0.2 から天井まで。自分のレバーの通り道 sw_wy だけ開ける)
        if (sw_type == "switch") ymir(side) for (r = [[-hw, sw_wy[0]], [sw_wy[1], hw]])
            translate([-5, r[0], pb_t + 0.2]) cube([5 + pb_xb() + sw_wu, r[1] - r[0], 10]);
    }
    // フレキの通り道 (底に開く)。上面へ抜ける長穴は fx_slot (ケースの向き) で別に切る
    translate([xe - 0.01, -pb_fw / 2, -5]) cube([sw_xe() - xe + 0.01, pb_fw, 5 + pb_fz]);
    pb_screw_cut();
}
// 基板を留めるネジ (上面に皿)
module pb_screw_cut() for (sy = [-1, 1]) translate([pb_xb() + pb_su, sy * pb_sy, 0]) {
    translate([0, 0, -1]) cylinder(d = md_bolt, h = wedge_t + 2, $fn = 24);
    translate([0, 0, wedge_t - (md_csk_d - md_bolt) / 2]) cylinder(d1 = md_bolt, d2 = md_csk_d + 0.02, h = (md_csk_d - md_bolt) / 2 + 0.01, $fn = 32);
}
// スイッチ版: 相手のレバーを押す突起。当たり面に垂直に sw_boss 出る (根元は前の壁の中)
module sw_boss0() translate([0, 0, hn_za]) rotate([0, -use_th, 0])
    translate([-sw_boss, sw_by[0], (pb_t + sw_lz - hn_za) / cos(use_th) - sw_bh / 2]) cube([sw_boss + 0.6, sw_by[1] - sw_by[0], sw_bh]);
// 基板と部品の形 (確認用)。pin = true で R (ポゴピン)、false で L (受け)。スイッチ版は左右とも同じ基板 (L は ymir で反転)
module pb_dummy0(pin) {
    difference() {
        translate([pb_xb(), -pb_w / 2, 0]) cube([pb_l, pb_w, pb_t]);
        for (sy = [-1, 1]) translate([pb_xb() + pb_su, sy * pb_sy, -1]) cylinder(d = 2.2, h = 5, $fn = 16);
    }
    if (sw_type == "switch") {
        translate([sw_xbd(), sw_cy - 2.85, pb_t]) cube([4.4, 5.7, 1.8]);
        // レバー (押されると +y へ回りながら沈む)
        translate([sw_xbd() - sw_lev_out, sw_cy - 0.1 + (2.2 - sw_lev_out) * 0.85, pb_t + sw_lz - 0.3]) cube([sw_lev_out + 0.01, 0.7, 0.6]);
    } else if (pin) {
        translate([pb_xf(), -5.5, pb_t]) cube([3.5, 11, 2.5]);
        for (i = [-1.5 : 1.5]) translate([pb_xf() + 0.01, i * 2.5, pb_t + pb_ax]) rotate([0, -90, 0]) cylinder(d = 1.0, h = pb_pin_out, $fn = 16);
    } else {
        translate([pb_xf(), -5.5, pb_t]) cube([3.5, 11, 2.5]);
    }
    // FPC コネクタ (AFA07、11 x 5.3 x 2.5)
    translate([pb_xb() + 10.4, -5.5, pb_t]) cube([5.3, 11, 2.5]);
    // M2x8 皿小ねじとナット (ナットは底のふたのくぼみの中。ネジ先はふたの下の面の 0.4 手前: 板 5.4 + ふた 3.0 = 8.4)
    for (sy = [-1, 1]) translate([pb_xb() + pb_su, sy * pb_sy, 0]) {
        translate([0, 0, -pc_t]) cylinder(d = nut_cd(md_nut), h = 1.6, $fn = 6);
        translate([0, 0, wedge_t - 8]) cylinder(d = 2, h = 8 - 0.9, $fn = 16);
        translate([0, 0, wedge_t - 0.9]) cylinder(d1 = 2, d2 = 3.8, h = 0.9, $fn = 24);
    }
}

// 基板版の底のふた (左右共通)。基板の裏と、フレキの通る溝・長穴の下を覆う。
// 基板と同じ M2 ネジ 2 本で共締めし、ナットはふたの下の面のくぼみに沈める。底から pc_t 出る (ヒンジの軸筒は 6.8 出る)
pc_t    = 3.0;    // ふたの厚さ (ナット 1.6 + その上 1.4。M2×8 のネジ先は下の面の 0.4 手前)
pc_w    = 17.0;   // 幅 (y)。2 個のヒンジの掘り込みの間 (17.4) に収める
pc_x0   = 0.5;    // 前の端 (当たり面より内側)
function pc_x1() = sw_xe() + 1.8;   // 後ろの端 (長穴の先まで)
// 下の面 (外側) の 4 辺の面取り (45°)。左右はナットのくぼみが側面まで抜けていて、ナットの端 (側面から 0.6) より
// 深く取るので、ナットの外側の角が面取りの面から最大 0.9 出る (元の外形の中には収まる。2026-12-21 に了承)
pc_cx   = 1.5;    // 前後の辺 (x の両端)
pc_cy   = 1.5;    // 左右の辺 (y の両端)
module pb_cover0() difference() {
    hull() {
        translate([pc_x0, -pc_w / 2, -0.01]) cube([pc_x1() - pc_x0, pc_w, 0.01]);
        translate([pc_x0, -pc_w / 2, -pc_t + pc_cx]) cube([pc_x1() - pc_x0, pc_w, 0.01]);
        translate([pc_x0, -pc_w / 2 + pc_cy, -pc_t + pc_cy]) cube([pc_x1() - pc_x0, pc_w - 2 * pc_cy, 0.01]);
        translate([pc_x0 + pc_cx, -pc_w / 2 + pc_cy, -pc_t]) cube([pc_x1() - pc_x0 - 2 * pc_cx, pc_w - 2 * pc_cy, 0.01]);
    }
    for (sy = [-1, 1]) translate([pb_xb() + pb_su, sy * pb_sy, 0]) {
        translate([0, 0, -pc_t - 1]) cylinder(d = md_bolt, h = pc_t + 2, $fn = 24);
        // ナットのくぼみ。側面との間に薄い壁が残らないよう、外側の側面まで抜く (ナットは横から入れてもよい)
        translate([0, 0, -pc_t - 0.01]) hull() {
            cylinder(d = nut_cd(md_nut_p), h = 1.6 + 0.01, $fn = 6);
            translate([-(md_nut_p) / 2, sy * 4, 0]) cube([md_nut_p, 0.1, 1.6 + 0.01]);
        }
    }
}

// 組立表示用: 底のふた
module pb_cover(side) sw_frame(side) pb_cover0();

/* ---------- パームレスト置き場 ---------- */

module rest_place() translate([pr_cx, pr_cy]) rotate(pr_rot) children();
// パームレストの外形 (local, R 向き)。置き場の外形もこれと同じ
module rest2d() rest_place() offset(r = pr_r) square([pr_w - 2 * pr_r, pr_d - 2 * pr_r], center = true);

// ケース外形 (world 2D)
module case2d(side) translate([sgn(side) * x_off, 0]) rotate(sgn(side) * splay) outline(side);
// 上から見たウェッジ全体の外形 (world 2D): ケース外形 + (ケース手前の帯とパームレストの凸包)。
// 内側はケース手前の内側の角からパームレスト手前の内側の角へ、外側はケース手前の外側の角から
// パームレスト奥の外側の角へ、まっすぐつながる
module base2d(side) union() {
    case2d(side);
    hull() {
        intersection() { case2d(side); lrect(side, -1000, 1000, -1000, FE + fill_band); }
        local3(side) rest2d();
    }
}
module top2d(side) union() {
    base2d(side);
    hn_tab(side);
    hn_tab_fill(side);
}

/* ---------- ウェッジ ---------- */

module wedge_world(side) {
    P = side == "L" ? P_L : P_R;
    H = side == "L" ? HOLES_L : HOLES_R;
    s = sgn(side);
    if (sw_type == "switch") sw_frame(side) ymir(side) sw_boss0();
    difference() {
        linear_extrude(wedge_t) top2d(side);
        // ネジ: ケース底面に垂直
        place(side) for (h = H) translate([h[0] - P[0], h[1] - P[1], 0]) {
            translate([0, 0, -skin - 1]) cylinder(d = screw_d, h = skin + 5);
            translate([0, 0, -80 - skin]) cylinder(d = head_d, h = 80);
        }
        hn_cut(side);
        stop_cut(side);
        hn_corner_cut(side);
        sw_frame(side) pb_cut(side);
        fx_slot(side);
        local3(side) for (f = ft_pos()) translate([f[0], f[1], -1]) cylinder(d = ft_d, h = 1 + ft_dep);
    }
}

// テスト片: ヒンジの取付部だけ切り出し (掘り込み・下穴の確認)
module coupon_world(side) {
    s = sgn(side);
    intersection() {
        wedge_world(side);
        translate([s > 0 ? -2 : -(hn_w + 8), hn_ycs[0] - hn_len / 2 - 6, -1]) cube([hn_w + 10, hn_len + 12, 100]);  // 奥のヒンジ 1 個分
    }
}

// テスト片: 基板の入る場所だけ切り出し (基板のはまり具合・ネジ・フレキの溝と長穴を確認)。R 側の形
module coupon_pcb_world() intersection() {
    wedge_world("R");
    translate([-3, sw_yc - sw_gap - 4, -3]) cube([sw_xe() + 9, 2 * sw_gap + 8, 100]);
}

// 印刷用: 上面 (ケースが載る面) を下にして置く (x 軸まわりに 180° 返す。198.4 x 211.7 に収まる)。
// ヒンジの掘り込み・軸筒の逃げ・ネジの座ぐりは上向きに開き、ブリッジは無い
module print_pose(side) translate([-sgn(side) * x_off, 0, wedge_t]) rotate([180, 0, 0]) children();

module world_side(side) { place(side) case_stl(side); wedge_world(side); pb_cover(side); }
module case_simple(side) {
    difference() {
        linear_extrude(8.5) outline(side);
        translate([0, 0, 1.5]) linear_extrude(10) offset(delta = -1.2) outline(side);
    }
}
module rest_dummy() translate([0, 0, pl_t]) linear_extrude(pr_h) rest2d();

if (part == "w_hinge_L") { hinge_leaf("L"); pb_dummy("L"); }
else if (part == "w_hinge_R") { hinge_leaf("R"); pb_dummy("R"); }
else if (part == "w_case_L") place("L") case_simple("L");
else if (part == "w_case_R") place("R") case_simple("R");
else if (part == "w_wedge_L") { wedge_world("L"); pb_cover("L"); }
else if (part == "w_wedge_R") { wedge_world("R"); pb_cover("R"); }
else if (part == "w_flex_L") fx_dummy("L");
else if (part == "w_flex_R") fx_dummy("R");
else if (part == "w_rest_L") local3("L") rest_dummy();
else if (part == "w_rest_R") local3("R") rest_dummy();
else if (part == "projL") projection() world_side("L");
else if (part == "projR") projection() world_side("R");
else if (part == "assembly") {
    // 使用時の姿勢 (片側 use_th のテンティング)
    for (side = ["L", "R"]) fold(side, use_th) {
        color("dimgray") place(side) case_stl(side);
        color("orange") wedge_world(side);
        color("gold") pb_cover(side);
        color("silver") hinge_leaf(side);
        color("crimson") pb_dummy(side);
        color("green") fx_dummy(side);
        color("#333", 0.5) local3(side) rest_dummy();
    }
} else if (part == "wedge_L") {
    print_pose("L") wedge_world("L");
} else if (part == "wedge_R") {
    print_pose("R") wedge_world("R");
} else if (part == "coupon_L") {
    print_pose("L") coupon_world("L");
} else if (part == "coupon_R") {
    print_pose("R") coupon_world("R");
} else if (part == "pcb_cover") {
    translate([0, 0, pc_t]) pb_cover0();   // 外側の面を下にして印刷 (ブリッジ無し)
} else if (part == "coupon_pcb") {
    print_pose("R") coupon_pcb_world();
}
