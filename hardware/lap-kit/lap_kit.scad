// torabo-tsuki LP (L) simple-case lap kit
//   - wedge (L/R): 公式シンプルケースの下に既存M2ネジ穴で共締めする一様な厚さの板 (ハの字に配置)。
//                  手前にパームレスト置き場のプレートを一体で持つ (上面を下にして 1 部品で印刷)
//   - hinge: スガツネ HG-TS03 (トルクヒンジ) 1 個で左右のウェッジの底を直接つなぐ。背中合わせにたたむ
//
// part = "assembly" | "wedge_L" | "wedge_R" | "mod_L" | "mod_R" | "coupon_L" | "coupon_R" | "coupon_mod"
part = "assembly";
// 開閉検出の方式: "switch" = マイクロスイッチ D2F-01L-D3 / "pogo" = 4 連のポゴピン (Mill-Max 825、R 側) と 4 連の受け (319、L 側)
//   / "pcb" = JLCPCB で作る FR4 基板 (R: 横向きポゴピン、L: 横向きの受け) + フレキ基板の電極 (はんだ付け不要)
// (mod_L/R・assembly の形が変わる。ウェッジは同じ)
sw_type = "switch";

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
// 開閉検出スイッチ: オムロン D2F-01L-D3 (ヒンジレバー形、微小負荷用・金合金接点、はんだづけ端子) を左右に 1 個ずつ、
// どちらも 2 個の丁番の間に置く (2026-11-24 にピン押しボタン形 D2F-01 から変更。ピン形は動作後の動きが 0.25 しかなく
// 調整が厳しいため。レバー形は 0.55 以上)。
// それぞれのキーボードの電池 + 線に直列に入れ (COM と NO)、使用時の角度まで開くと電源が入る。たたむと切れる。
// 左右の回路は独立でヒンジをまたぐ配線は無い。
// レバーは本体の全長にかぶさるので、左右を同じ位置で向かい合わせるとレバーどうしが当たる。そこで L は R を
// スイッチの中心まわりに 180° 回した配置にし (R のレバーの先は奥、L は手前)、さらに左右とも sw_dy だけレバーの先の
// 側へずらす。レバーの先 (本体の端から約 1.15 出る) は、相手のポケットと丁番の掘り込みの間に残る壁 (幅約 2.9) の
// 当たり面を押す。レバーの幅 3 の下半分はウェッジの底より下に出るので、壁の下に小さな突起 (sw_pad_*) を足して
// 幅いっぱいで受ける。
// 本体は使用時の姿勢で水平 (ウェッジに対して use_th 傾く。レバーの押される向きが当たり面に垂直) に置く。
// 以下の sw_* の x・z は「使用時の座標」(半身を use_th たたんだ world。当たり面が x = 0 の鉛直面) で書き、
// fold(side, -use_th) で半身の座標へ戻す。
// 横倒し (厚さ 5.8 が上下) で底から掘ったポケットに入れる。上面側は閉じた床 (sw_floor 以上) で、上には何も出ない。
// たたんだとき、レバーの先は当たり面から最大 3.5 mm 出る (自由位置 10 以下、sw_x0 = 1.5 のとき)。
// レバーを押す面は当たり面から sw_pad_out だけ相手側へ出る (相手のレバーの先の逃げに入る)。
// 固定 (2026-11-26 に、底のふた + 長穴で前後に調整する方式から変更。ふたの印刷と組み立てが面倒なため):
// ポケットの天井から出る 2 本のピン (sw_pin_d) をスイッチの取付穴 Ø2 に差して位置を決め、接着で留める。
// ふた・ネジ・ナットは無い。押される力はピンと、端子の間で本体の背に当たる 2 本のリブ (sw_rib_*) で受ける。
// (取付穴に底からタッピングネジを通す案は、ねじ込める相手が天井の約 1 mm しかなく、M2×6 で噛むのは 0.15 mm 程度
//  なのでやめた)
// 位置は調整できないので、スイッチの現物の動作位置を測って sw_x0 (左右別) を決める。動作位置の公差は ±1.5 と
// 大きいが、動作後に押し込める余裕は 0.55 しかない。sw_x0 − sw_pad_out = (取付穴からレバーの先までの動作位置) − 5.0 − 0.3
// (0.3 は開ききったときの押し込み)。カタログの中央値 6.8 なら 1.5 (sw_pad_out = 0 のとき)。
// スイッチは 8° 傾くが、高さ (z) は sw_x0 によらず一定にしてある (天井は sw_x0 が最大 3.3 のときの上面の床で決める)。
// 配線は底の溝を通り、電池カバーの壁の真下で上面へ抜ける。
// 寸法はメーカーのカタログ (B036-E1-12、2026-11-24 に図を再確認): 本体 12.8 × 5.8 × 6.5、取付穴 Ø2 ピッチ 6.5
// (レバー側の面から 5.0、本体の端から 3.15)、レバー 幅 3 × 厚さ 0.3 (ステンレス)、支点は本体の端、先 (A 点) は支点側の
// 取付穴から 10.8 (= 本体の反対の端から約 1.15 外)。取付穴からレバーの先まで 自由位置 10 以下・動作位置 6.8±1.5、
// 動作後の動き 0.55 以上、応差 0.5 以下、動作に必要な力 0.78 N 以下。はんだづけ端子 (-D3) は長さ 3.5 × 幅 2.2、
// 並びは支点側から COM・NO・NC (ピッチ 5.08)
sw_len   = 12.8;  // 本体の長さ (y)
sw_h     = 6.5;   // 本体の高さ (押しボタン側の面から端子側の面まで。横倒しなので x)
sw_th    = 5.8;   // 本体の厚さ (横倒しなので z)
sw_pitch = 6.5;   // 取付穴のピッチ
sw_hole_x = 5.0;  // 押しボタン側の面から取付穴まで
sw_lv_tip = 7.55; // レバーの先の位置 (本体の中心から。本体の端 6.4 + 1.15)
sw_lv_w  = 3;     // レバーの幅 (横倒しなので z。本体の厚さの中央)
sw_lv_fp = 5.0;   // レバーの先の自由位置 (レバー側の面から。最大)
sw_dy    = 0.75;  // 左右のスイッチを中心からレバーの先の側へずらす量 (R は奥、L は手前)
sw_gap   = (hn_ycs[0] - hn_ycs[1]) / 2 - hn_len / 2 - hn_clr;  // 中心から丁番の掘り込みまで (8.7)
sw_pad_x = 2.2;   // レバーを受ける突起の奥行き (当たり面から)
sw_pad_out = 1.0; // レバーを押す面を当たり面から相手側へ出す量 (0〜1.5)。相手のスイッチを sw_x0 で前へ出すのと同じ効き目
                  // (2026-11-27: 試し印刷で入るのが 1 mm 足りなかった。スイッチを 1 mm 前へ出すと、向かい合う
                  //  左右のレバーどうしが当たり面のところで重なるので、押す側を出す)
sw_floor = 0.6;   // ポケットの床 (上面側に残す厚さの最小)
sw_clr   = 0.2;   // 本体のまわりのすきま
sw_x0    = [1.5, 1.5];  // レバー側の面の位置 (当たり面から) [R, L]。現物の動作位置から決める (上の説明)。0〜2.5 (モジュールに収まる範囲)
sw_x0max = 3.3;   // sw_x0 の上限 (動作位置 6.8 + 1.5 のとき)。天井の高さと端子の場所の天井はこの値で決める
sw_back  = 0.1;   // 本体の背 (端子側の面) とリブのすきま
sw_term  = 4.5;   // 端子と配線の場所 (端子側の面より外側へ)
sw_yc    = (hn_ycs[0] + hn_ycs[1]) / 2;   // スイッチの中心 (world y)。2 個の丁番の間の中央
// 使用時の座標での上面・底面の高さ (x の位置で)
function sw_ztop(x) = hn_za + (pl_t - hn_za) / cos(use_th) - x * tan(use_th);
function sw_zbot(x) = hn_za - hn_za / cos(use_th) - x * tan(use_th);
function sw_xb(x0) = x0 + sw_h + sw_back;            // 本体の場所の外側の端 (リブの面)
function sw_xt(x0) = sw_xb(x0) + sw_term;            // 端子の場所の外側の端
sw_zc    = sw_ztop(sw_xb(sw_x0max)) - sw_floor / cos(use_th);  // 本体の場所の天井
sw_zb    = sw_zc - 0.1 - sw_th - 0.05;               // 本体の底
sw_pin_d = 1.8;    // 天井のピン (スイッチの取付穴 Ø2 に入る)
sw_pin_h = 2.4;
sw_rib_y = [1.7, 3.4];  // リブの場所 (中心から ±。端子 (0, ±5.08、幅 2.2) の間)
sw_rib_l = 2.0;    // リブの長さ (x)
// 配線: ポケットの外側の端から底の溝 (sw_wire_w) を通り、ケースの内側の辺の手前 (電池カバーの壁の真下あたり) で
// 上面へ抜ける長穴へ。長穴はケースの内側の辺から内側へ sw_wire_in、ケースの下へ sw_wire_out
sw_wire_w = 2.5;
sw_wire_in = 2.5;
sw_wire_out = 1;
function sw_xe() = x_off - sw_yc * tan(splay);

// ---------- 開閉検出のモジュール (2026-11-30) ----------
// スイッチ / ポゴピンのポケットをウェッジから切り離し、別部品 (モジュール) にしてウェッジにネジ止めする。
// 位置を直したいとき・方式を替えたいときに、ウェッジ全体ではなく小さなモジュールだけ刷り直せばよい。
// ウェッジは sw_type・sw_x0 などによらず同じ形になる。
// モジュールは 2 個の丁番の間 (幅 2 * sw_gap) に入る。当たり面から md_xa までは板の厚さいっぱい (本体)、その後ろ
// md_xb までは上側 (z >= md_z) だけの舌で、ウェッジ側は下側 (z < md_z) を段として残す。舌を段に重ね、底から
// M2×5 皿小ねじ 2 本 (頭は底と面一)、舌の上面の六角の掘り込みにナット。上面を下にして印刷すると、モジュールは
// 舌が台に付くのでブリッジ無し。ウェッジの段は 3 辺でつながった奥行き約 4.5 mm のブリッジになる。
// 前後 (x) の位置は、本体の背 (z < md_z) がウェッジの段の前の面に当たって決まる (押される力もここで受ける)。
// モジュールの当たり面は md_stop だけ引っ込める (左右のウェッジどうしが当たるのをじゃましない)。
// スイッチ版の sw_x0 は、端子の場所が本体に収まる 2.5 まで (sw_x0 + 11.1 <= md_xa - 0.2)。
// 2026-12-05: 基板版 (基板 16.0 x 15.6) も同じ場所に入るよう、本体を 13.8 -> 15.9 に延ばした。舌はケースの下まで延ばし
// (18.3 -> 27.0)、ネジは長穴の後ろ (ケースの下) で底から M2×5 皿小ねじ、ナットは舌の上面の掘り込み (ケースが上をふさぐ)。
// 上からのネジにしないのは、長穴の横は幅が足りず、長穴の後ろはケースの下になってドライバーが入らないため。
md_xa   = 15.9;   // 本体の後ろの端 (当たり面の下の縁 = 半身の x = 0 から)
md_xb   = 27.0;   // 舌の後ろの端
md_z    = 2.6;    // 舌の下の面の高さ (ウェッジの段の厚さ)。ナットの下に 1.1 残す
md_cy   = 0.15;   // 左右 (y) のすきま (片側)
md_cz   = 0.1;    // 舌と段のすきま (段はブリッジで少し垂れるので)
md_stop = 0.1;    // モジュールの当たり面を引っ込める量
md_sx   = 24.2;   // ネジの位置 (x)。長穴の後ろ
md_wx0  = 11.8;   // スイッチ版・ポゴピン版のモジュールの中の配線の溝の前の端
md_sy   = 5.6;    // ネジの位置 (中心から ±y)。間に配線の溝が通る
md_bolt = 2.3 + fit_h;    // M2 の通し穴
md_csk_d = 4.2 + fit_h;   // 皿の座ぐりの上面での直径 (M2 皿小ねじの頭 Ø3.8〜4)
md_nut  = 4.0;    // M2 ナットの二面幅
md_rl_z  = 3.5;   // スライドレール (2026-12-02): モジュールの左右の側面の山形 (45°) の突条の中心の高さ
md_rl_p  = 1.0;   // 突条の出 (高さ方向の幅は 2 倍)。ウェッジ側は同じ形の溝で、当たり面に開く。モジュールは当たり面側から
                  // 後ろへ水平に差し込み、背が段に当たったところでネジ止めする。上下 (z) は前の端までレールで押さえる。
                  // 45° の山形なので、どちらの部品も上面を下にしてサポート無しで印刷できる
md_rl_c  = 0.15;  // レールのすきま (面に垂直)
md_rl_x0 = 2.5;   // 突条の前の端 (スイッチ版のレバーの先の逃げが側面を抜けるので、その後ろから)
md_nut_h = 1.7;   // ナットの掘り込みの深さ (舌の上面から。ナット 1.6 が沈む。M2×5 のネジ先は上面の 0.4 下)

// ---------- 開閉検出 (基板版、sw_type = "pcb"、2026-12-03) ----------
// はんだ付けなしで組めるよう、JLCPCB で作る FR4 基板 (実装込み) とフレキ基板にする。基板は印刷のホルダ (モジュール。
// スイッチ版・ポゴピン版と同じウェッジに入る) に、上からの M2 皿小ねじ 2 本と底のふた・ナットで留める (2026-12-05)。
// pb_direct = true は、モジュールを使わず基板をウェッジに直接留める版 (2026-12-03 の形)。設計データは pcb/ (KiCad)。
// R の基板: 横向き 4 極ポゴピン Xinyangze YZ165615055F-04025-02 (LCSC C54799748。2.50 ピッチ、ハウジング 11 x 3.5 x 2.5、
//   ピンの軸は基板面から 1.3、ハウジングの前から自由長 2.0・作動位置 0.5 (押し込み 1.5)、1 本 120 g)
// L の基板: 横向き 4 極の受け Mill-Max 399-10-104-10-008000 (平らな面 Ø1.78、2.54 ピッチ、絶縁体 10.16 x 2.79 x 2.54、
//   面の中心は基板面から 1.27、足の列は面から 5.59 後ろ・Ø0.46、基板の裏へ約 1.6 出る)
// どちらも FPC コネクタ JUSHUO AFA07 (1.0 ピッチ 4 極、高さ 2.5。R は下接点 -S04FCA、L は上接点 -S04ECA) で
// フレキ基板 (電池の + 極に挟む電極) とつなぐ。フレキは左右同じもの (L は裏返して使うので接点の向きが逆)。
// 基板 (16.0 x 15.6 x 厚さ 1.6) は部品面を上 (ウェッジの中) に向け、底から掘ったくぼみにはめる。基板の下の面は
// ウェッジの底と面一。部品はその上の空洞 (天井 pb_cz) に入り、基板がふたになる。受けの足とナットは底から約 1.6 出る。
// ピンの軸は半身の z = 2.9。ハウジングの前・受けの面は、軸の高さで当たり面から pb_rec 後ろ (開いたときのすきま
// 2 * pb_rec = 0.47、押し込み約 1.5)。たたんだとき、ピンの先は当たり面から約 1.8 出る。
pb_direct = false;   // true: 基板をウェッジに直付けする版 (2026-12-03 の形。ウェッジが基板版専用になる)。false: 基板ホルダ (モジュール)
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
pb_pin_out = 0.4; // 確認用の形で、ピンの先がハウジングの前から出る量 (押された位置。たたむ確認では 2.0)
function pb_xs(z) = -(z - hn_za) * tan(use_th);              // 当たり面の x (半身の座標、R 向き)
function pb_xf() = pb_xs(pb_t + pb_ax) + pb_rec;             // ハウジングの前 / 受けの面
function pb_xb() = pb_xf() + pb_ovh;                         // 基板の前の端

// ---------- 開閉検出 (ポゴピン版、sw_type = "pogo") ----------
// R 側に 4 連のポゴピン (Mill-Max 825-22-004-10-001101)、L 側に 4 連の受け (ターゲット、319-10-104-30-008000)。
// ピンは使用時に水平 (当たり面に垂直)、1 列を前後 (y) に並べ、中心はスイッチ版と同じ (2 個の丁番の間の中央)。
// 配線: R はピン 2・3 番に R のキーボードの電池の線、1・4 番を裏で短絡。L は受けの 1・4 番に L の線、2・3 番を短絡。
// 開くと 4 極が触れて左右とも線がつながる。ヒンジをまたぐ配線は無い。
// どちらも底に開いたポケットへ底から落とし込み (電線は先にはんだ付け)、接着で留める。押される力は後ろの壁で受ける
// (ピンは外側 2 本の足の付け根の段、受けは絶縁体の背の両端)。壁は外側の足より外の両端だけで、足と足のあいだには無い
// (2026-11-27 に、足ごとの溝のあいだの柱をやめた。はんだ付けした足と電線のじゃまになるため)。
// ふた・ネジは無く、上面に出るのは配線の長穴だけ。
// 825-22-0XX-10-001101 (メーカーの図。同じ系列でいちばん短い型。…-004101 は先端まで 9.96 で、ほかは同じ): ピッチ 2.54、絶縁体 幅 2.54 × 厚さ 2.79 (4 極で長さ 10.16)、足の付け根の段から
//   先端まで 7.67 (自由長)、絶縁体の底は段から 1.12、最大ストローク 2.29、押しピン Ø1.07、筒 Ø1.5、つば Ø1.83、段 Ø1.4、
//   足 Ø0.64 × 2.92
// 319-10-1XX-30-008000 (カタログ 20.1 の FIG. 2。表面実装用): 絶縁体 幅 2.54 × 厚さ 2.79、全高 4.29 (背に Ø1.12 の足が
//   1.5 出る)。当たる面は平らな金めっき Ø1.78
//   (すり鉢形の面・まっすぐな足の 319-10-1XX-00-006000 は面から 4.19 まで胴 Ø1.35、足 Ø0.51 で全長 7.37、すり鉢の深さ約 0.36。
//    使う場合は pg_t_body = 4.19, pg_t_all = 7.37, pg_cone = 0.36, pg_out = 1.4, pg_rec = 0.2, pg_slot[1] = 1.6, pg_room[1] = 5)
pg_pitch = 2.54;
pg_n     = 4;
pg_len   = pg_pitch * pg_n;   // 絶縁体の長さ (y)
pg_w     = 2.54;   // 絶縁体の幅 (z)
pg_clr   = 0.1;    // 絶縁体のまわりのすきま
pg_z     = 1.3;    // ピンの軸の高さ (使用時の座標)。絶縁体の下の面が当たり面の底の縁とほぼそろう
pg_out   = 1.7;    // ピンの先端が当たり面から出る量 (自由長)。2026-11-27 に 1.2 から (試し印刷の結果)
pg_rec   = 0.1;    // 受けの面を当たり面から沈める量 (平らな金属が触れにくいように)。2026-11-27 に 0.3 から
pg_cone  = 0;      // 受けのすり鉢の深さ (平らな面は 0)。押し込み = pg_out - pg_rec - pg_cone = 1.6 (最大 2.29)
pg_h_tip = 7.67;   // ピン: 足の付け根の段から先端まで
pg_h_ins = [1.12, 3.91];   // ピン: 絶縁体の範囲 (段から)
pg_h_tail = 2.92;  // ピン: 足の長さ
pg_t_ins = 2.79;   // 受け: 絶縁体の厚さ
pg_t_body = 4.29;  // 受け: 面から太い足 (Ø1.12) の端まで
pg_t_all = 4.29;   // 受け: 全長 (細い足があればその先まで)
pg_wall  = [1.0, 0.8];     // 後ろの壁 (両端だけ) の厚さ [ピン側, 受け側]
pg_slot  = [1.0, 1.5];     // 壁の切れ目を外側の足の中心から外へ広げる量の 2 倍 (もとの足ごとの溝の幅) [ピンの足 Ø0.64, 受けの足 Ø1.12]
pg_room  = [4.0, 3.0];     // 壁の後ろの配線の場所の長さ (x)
pg_dummy_out = 0.08;  // 確認用の形でピンの先端を当たり面から出す量 (相手の受けの面のすぐ手前 = 押された位置。たたむ確認では pg_out)
function pg_ys() = [for (i = [0 : pg_n - 1]) (i - (pg_n - 1) / 2) * pg_pitch];
function pg_xs() = pg_h_tip - pg_out;   // ピン: 足の付け根の段の位置 (x)
// ウェッジの厚さ: 置き場部分と同じ (2026-11-11 に 8.65 から変更。ポケット・磁石が無くなったため)
wedge_t  = pl_t;

// パームレスト (W80 x D60 x H18, 角 R3 の角丸長方形)
pr_w     = 80;
pr_d     = 60;
pr_h     = 18;
pr_r     = 3;     // パームレストの角 R
pr_rot   = 0;     // ウェッジに対する追加のハの字 [deg] (手前が外へ開く)。2026-11-23 に 5 から 0 へ (外側の辺をケースからまっすぐに)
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
// (2026-11-23 に 5 から 0 へ。ケースの外側の辺と置き場の外側の辺が 1 本の直線になる)
pr_out   = 0;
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

/* ---------- 開閉検出スイッチ (オムロン D2F-01L-D3) ---------- */

// 半身の座標 (R 向き、y はスイッチの中心から) で書いたものを置く
module sw_frame(side) mirror([side == "L" ? 1 : 0, 0, 0]) translate([0, sw_yc, 0]) children();
// 使用時の座標で書いたものを半身の座標へ戻す
module sw_use() fold("R", -use_th) children();
// ウェッジから除く部分 (R 向き、y はスイッチの中心から)
function sw_lv_z() = sw_zb + 0.05 + sw_th / 2;   // レバーの幅の中心の高さ
module sw_cut0(x0) let(hl = sw_len / 2 + sw_clr, zt = sw_ztop(sw_xt(sw_x0max)) - sw_floor / cos(use_th)) {
    sw_use() difference() {
        union() {
            // 本体の場所 (当たり面を抜ける。レバーもここを通る)
            translate([-5, -hl, -20]) cube([5 + sw_xb(x0), 2 * hl, 20 + sw_zc]);
            // レバーの先 (本体の端から出る部分) の逃げ。丁番の掘り込みまで。深さは本体の場所の天井まで
            // (レバーの幅 + 0.5 までの浅い逃げだと、残った段にレバーが当たった)
            translate([-5, hl - 0.01, -20]) cube([5 + x0 + 0.3, sw_gap - sw_dy - hl + 0.01, 20 + sw_zc]);
            // 端子・配線の場所 (上面が下がるぶん天井を下げる)
            translate([sw_xb(x0) - 0.01, -hl, -20]) cube([sw_term + 0.01, 2 * hl, 20 + zt]);
        }
        // 残す部分: 取付穴に入るピン (先を細く) と、本体の背に当たるリブ
        for (dy = [-1, 1] * sw_pitch / 2) translate([x0 + sw_hole_x, dy, sw_zc - sw_pin_h]) {
            translate([0, 0, 0.5]) cylinder(d = sw_pin_d, h = sw_pin_h, $fn = 24);
            cylinder(d1 = sw_pin_d - 0.7, d2 = sw_pin_d, h = 0.51, $fn = 24);
        }
        for (sy = [-1, 1]) translate([sw_xb(x0), sy > 0 ? sw_rib_y[0] : -sw_rib_y[1], sw_zb + 0.5])
            cube([sw_rib_l, sw_rib_y[1] - sw_rib_y[0], 20]);
    }
    sw_use() {
        // 配線の溝 (底) と、上面へ抜ける長穴
        translate([sw_xt(x0) - 0.5, -sw_wire_w / 2, -20]) cube([sw_xe() - sw_xt(x0), sw_wire_w, 20 + sw_zb + 1.6]);
        translate([sw_xe() - sw_wire_in, -sw_wire_w / 2, -20]) cube([sw_wire_in + sw_wire_out, sw_wire_w, 40]);
    }
}
// スイッチ版の左右の向き: L は R をスイッチの中心まわりに 180° 回した配置 (sw_frame の左右反転 + ここの前後反転)
module sw_flip(side) mirror([0, side == "L" ? 1 : 0, 0]) translate([0, sw_dy, 0]) children();
module sw_cuts(side) sw_frame(side) { if (sw_type == "pogo") pg_cut0(side == "R"); else sw_flip(side) sw_cut0(sw_x0[side == "R" ? 0 : 1]); }
// ウェッジに足す部分 (スイッチ版): 相手のレバーの先を受ける突起。レバーの幅のうち底より下に出るぶんを受ける
module sw_adds(side) if (sw_type != "pogo") sw_frame(side) sw_flip(side) let(hl = sw_len / 2 + sw_clr, z0 = sw_lv_z() - sw_lv_w / 2 - 0.3, z1 = sw_lv_z() + sw_lv_w / 2 + 0.3)
    sw_use() {
        translate([0, -(sw_gap + sw_dy), z0]) cube([sw_pad_x, sw_gap + sw_dy - hl, 0.3 - z0]);
        // レバーを押す面 (当たり面から sw_pad_out 出る)。上の端は 45° (上面を下にして印刷するので、宙に浮かせない)
        if (sw_pad_out > 0) translate([0, -(sw_gap + sw_dy) + 0.2, 0]) hull() {
            translate([-sw_pad_out, 0, z0]) cube([sw_pad_out + 0.5, sw_gap + sw_dy - hl - 0.2, z1 - z0]);
            translate([0, 0, z0]) cube([0.5, sw_gap + sw_dy - hl - 0.2, z1 - z0 + sw_pad_out]);
        }
    }

// ポゴピン版: ウェッジから除く部分 (R 向き)。pin = true でピン側 (R)、false で受け側 (L)
module pg_cut0(pin) let(hl = pg_len / 2 + pg_clr, k = pin ? 0 : 1,
                        x0 = pin ? pg_xs() - pg_h_ins[1] - pg_clr : -1,       // 絶縁体の場所の内側の端
                        x1 = pin ? pg_xs() + pg_clr : pg_rec + pg_t_ins + pg_clr,   // 壁の内側の面 (押される力を受ける)
                        x2 = x1 + pg_wall[k], x3 = x2 + pg_room[k]) {
    sw_use() {
        // 絶縁体 (ピン側はつば・段まで) の場所。底に開く
        translate([x0, -hl, -20]) cube([x1 - x0, 2 * hl, 20 + pg_z + pg_w / 2 + pg_clr]);
        // ピン側: 筒と押しピンが当たり面へ抜ける溝
        if (pin) translate([-1, -(pg_ys()[pg_n - 1] + 0.95), -20]) cube([x0 + 1.01, 2 * (pg_ys()[pg_n - 1] + 0.95), 20 + pg_z + 0.9]);
        // 壁の切れ目 (外側の足から足まで 1 つにつなげる。足のあいだに柱は無い)
        let(w = pg_ys()[pg_n - 1] + pg_slot[k] / 2) translate([x1 - 0.01, -w, -20]) cube([pg_wall[k] + 0.02, 2 * w, 20 + pg_z + 1.0]);
        // 壁の後ろの配線の場所
        translate([x2, -hl, -20]) cube([x3 - x2, 2 * hl, 20 + pg_z + 1.0]);
        // 上面へ抜ける長穴 (スイッチ版と同じ位置)
        translate([sw_xe() - sw_wire_in, -sw_wire_w / 2, -20]) cube([sw_wire_in + sw_wire_out, sw_wire_w, 40]);
    }
    // 配線の溝 (底面に沿う。半身の座標)
    translate([x3 - 1.5, -sw_wire_w / 2, -1]) cube([sw_xe() - x3 + 1, sw_wire_w, 1 + 1.6]);
}
// ポゴピンと受けの形 (確認用)
module pg_dummy0(pin) sw_use() {
    if (pin) {
        translate([pg_xs() - pg_h_ins[1], -pg_len / 2, pg_z - pg_w / 2]) cube([pg_h_ins[1] - pg_h_ins[0], pg_len, pg_w]);
        for (y = pg_ys()) translate([0, y, pg_z]) rotate([0, 90, 0]) {
            translate([0, 0, -pg_dummy_out]) cylinder(d = 1.07, h = pg_xs() + pg_dummy_out, $fn = 16);
            translate([0, 0, pg_xs() - pg_h_tip + 2.29]) cylinder(d = 1.5, h = pg_h_tip - 2.29, $fn = 16);
            translate([0, 0, pg_xs() - pg_h_ins[0]]) cylinder(d = 1.83, h = 0.41, $fn = 16);
            translate([0, 0, pg_xs()]) cylinder(d = 0.64, h = pg_h_tail, $fn = 12);
        }
    } else {
        translate([pg_rec, -pg_len / 2, pg_z - pg_w / 2]) cube([pg_t_ins, pg_len, pg_w]);
        for (y = pg_ys()) translate([pg_rec, y, pg_z]) rotate([0, 90, 0]) { cylinder(d = 1.12, h = pg_t_body, $fn = 12); cylinder(d = 0.51, h = pg_t_all, $fn = 12); }
    }
}
// スイッチの形 (確認用)。レバーは使用時の位置 (先が当たり面)
module sw_dummy0(x0) sw_use() {
    translate([x0, -sw_len / 2, sw_zb + 0.05]) cube([sw_h, sw_len, sw_th]);
    hull() {
        translate([x0 - 0.9, -sw_len / 2 + 0.6, sw_lv_z() - sw_lv_w / 2]) cube([0.3, 0.1, sw_lv_w]);
        translate([sw_pad_out + 0.02, sw_lv_tip - 0.1, sw_lv_z() - sw_lv_w / 2]) cube([0.3, 0.1, sw_lv_w]);
    }
    for (dy = [-5.08, 0, 5.08]) translate([x0 + sw_h, dy - 1.1, sw_zb + sw_th / 2 - 0.15]) cube([3.5, 2.2, 0.4]);
}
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
module sw_dummy(side) sw_frame(side) {
    if (sw_type == "pcb") pb_dummy0(side == "R");
    else if (sw_type == "pogo") pg_dummy0(side == "R");
    else sw_flip(side) sw_dummy0(sw_x0[side == "R" ? 0 : 1]);
    // モジュールを留める M2×5 皿小ねじ (底から) とナット (舌の上面の掘り込み)
    if (!(sw_type == "pcb" && pb_direct)) for (sy = [-1, 1]) translate([md_sx, sy * md_sy, 0]) {
        translate([0, 0, wedge_t - md_nut_h]) cylinder(d = nut_cd(md_nut), h = 1.6, $fn = 6);
        translate([0, 0, 0.9]) cylinder(d = 2, h = 5 - 0.9, $fn = 16);
        cylinder(d1 = 3.8, d2 = 2, h = 0.9, $fn = 24);
    }
}

/* ---------- 開閉検出 (基板版) ---------- */
// 以下は sw_frame の中 (R 向き) の半身の座標。ウェッジから除く部分
module pb_cut() let(hw = pb_w / 2 + pb_clr, xe = pb_xb() + pb_l + 0.2) {
    difference() {
        union() {
            // 基板のくぼみ (底と面一)
            translate([-5, -hw, -5]) cube([5 + xe, 2 * hw, 5 + pb_t + 0.05]);
            // 部品の空洞
            translate([-5, -(hw - pb_seat), -5]) cube([5 + xe, 2 * (hw - pb_seat), 5 + pb_cz]);
        }
        // ネジのまわりの柱 (基板の上の面まで)
        for (sy = [-1, 1]) translate([pb_xb() + pb_su, sy * pb_sy, pb_t + 0.05]) cylinder(d = pb_boss, h = 10, $fn = 32);
    }
    // フレキの通り道 (底に開く) と、上面へ抜ける長穴
    translate([xe - 0.01, -pb_fw / 2, -5]) cube([sw_xe() - xe + 0.01, pb_fw, 5 + pb_fz]);
    translate([sw_xe() - sw_wire_in, -pb_fw / 2, -20]) cube([sw_wire_in + sw_wire_out, pb_fw, 40]);
    pb_screw_cut();
}
// 基板を留めるネジ (上面に皿)
module pb_screw_cut() for (sy = [-1, 1]) translate([pb_xb() + pb_su, sy * pb_sy, 0]) {
    translate([0, 0, -1]) cylinder(d = md_bolt, h = wedge_t + 2, $fn = 24);
    translate([0, 0, wedge_t - (md_csk_d - md_bolt) / 2]) cylinder(d1 = md_bolt, d2 = md_csk_d + 0.02, h = (md_csk_d - md_bolt) / 2 + 0.01, $fn = 32);
}
// 基板ホルダ (モジュール) から除く部分。基板の上にかぶさる蓋の形で、基板より下 (z < pb_t) には何も無い
// (丁番の掘り込みまで 0.6 しかなく、基板の横に壁を残せない)。基板の左右は側壁の下の面 (幅 0.6) と柱で受け、
// 位置はネジで決まる (皿の頭がホルダの座ぐりで芯が出る。基板の穴は Ø2.2)
module pb_mod_cut() let(hw = pb_w / 2 + pb_clr) {
    translate([-5, -20, -5]) cube([5 + md_xa + 0.1, 40, 5 + pb_t + 0.05]);
    difference() {
        translate([-5, -(hw - pb_seat), -5]) cube([5 + md_xa + 0.1, 2 * (hw - pb_seat), 5 + pb_cz]);
        for (sy = [-1, 1]) translate([pb_xb() + pb_su, sy * pb_sy, pb_t + 0.05]) cylinder(d = pb_boss, h = 10, $fn = 32);
    }
    // フレキの通り道 (舌の下の面を pb_fz まで掘る) と、上面へ抜ける長穴
    translate([md_xa - 0.01, -pb_fw / 2, -5]) cube([sw_xe() - md_xa + 0.01, pb_fw, 5 + pb_fz]);
    translate([sw_xe() - sw_wire_in, -pb_fw / 2, -20]) cube([sw_wire_in + sw_wire_out, pb_fw, 40]);
    pb_screw_cut();
}
// 基板と部品の形 (確認用)。pin = true で R (ポゴピン)、false で L (受け)
module pb_dummy0(pin) {
    difference() {
        translate([pb_xb(), -pb_w / 2, 0]) cube([pb_l, pb_w, pb_t]);
        for (sy = [-1, 1]) translate([pb_xb() + pb_su, sy * pb_sy, -1]) cylinder(d = 2.2, h = 5, $fn = 16);
    }
    if (pin) {
        translate([pb_xf(), -5.5, pb_t]) cube([3.5, 11, 2.5]);
        for (i = [-1.5 : 1.5]) translate([pb_xf() + 0.01, i * 2.5, pb_t + pb_ax]) rotate([0, -90, 0]) cylinder(d = 1.0, h = pb_pin_out, $fn = 16);
    } else {
        translate([pb_xf(), -5.08, pb_t]) cube([2.79, 10.16, 2.54]);
        for (i = [-1.5 : 1.5]) translate([pb_xf() + 5.59, i * 2.54, -1.6]) cylinder(d = 0.46, h = pb_t + 1.6 + 1.27, $fn = 12);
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

// 基板版の底のふた (左右共通)。基板の裏 (左は受けの足のはんだ付け部が出る) と、フレキの通る溝・長穴の下を覆う。
// 基板と同じ M2 ネジ 2 本で共締めし、ナットはふたの下の面のくぼみに沈める。底から pc_t 出る (ヒンジの軸筒は 6.8 出る)
pc_t    = 3.0;    // ふたの厚さ (受けの足 1.6 + すきま 0.3 + 底の皮 1.1。JLC3DP の最小の壁厚 0.8〜1.0 以上にする)
pc_w    = 17.0;   // 幅 (y)。2 個のヒンジの掘り込みの間 (17.4) に収める
pc_x0   = 0.5;    // 前の端 (当たり面より内側)
pc_lead = 1.9;    // 受けの足の逃げの深さ
pc_lc   = 0.35;   // 足の逃げの面取りと、いちばん外の足とのすきま
function pc_x1() = sw_xe() + sw_wire_out + 0.8;   // 後ろの端 (長穴の先まで)
module pb_cover0() difference() {
    translate([pc_x0, -pc_w / 2, -pc_t]) cube([pc_x1() - pc_x0, pc_w, pc_t]);
    // 受けの足の逃げ (右では使わないが、左右で同じ部品にする)
    // 足の逃げ。ネジ側の角は、ナットのくぼみの面と平行 (30°) に落とす (落とさないと角がくぼみに突き抜ける)
    let(lx = pb_xf() + 5.59, ly = 3.81, d = 0.23 + pc_lc,
        ya = ly + (d - cos(30) * 1.0) / sin(30), xa = lx + (d - sin(30) * (4.6 - ly)) / cos(30))
        translate([0, 0, -pc_lead]) linear_extrude(pc_lead + 1)
            polygon([[lx - 1.0, -4.6], [xa, -4.6], [lx + 1.0, -ya], [lx + 1.0, ya], [xa, 4.6], [lx - 1.0, 4.6]]);
    for (sy = [-1, 1]) translate([pb_xb() + pb_su, sy * pb_sy, 0]) {
        translate([0, 0, -pc_t - 1]) cylinder(d = md_bolt, h = pc_t + 2, $fn = 24);
        // ナットのくぼみ。側面との間に薄い壁が残らないよう、外側の側面まで抜く (ナットは横から入れてもよい)
        translate([0, 0, -pc_t - 0.01]) hull() {
            cylinder(d = nut_cd(md_nut + 0.2 + fit_h), h = 1.6 + 0.01, $fn = 6);
            translate([-(md_nut + 0.2 + fit_h) / 2, sy * 4, 0]) cube([md_nut + 0.2 + fit_h, 0.1, 1.6 + 0.01]);
        }
    }
}

/* ---------- 開閉検出のモジュール ---------- */
// 以下は sw_frame の中 (R 向き、y はスイッチの中心から) の半身の座標
// モジュールの外形 (板の厚さの中)
module md_env() let(w = sw_gap - md_cy) {
    translate([-5, -w, 0]) cube([5 + md_xa - 0.05, 2 * w, wedge_t]);
    translate([md_xa - 0.06, -w, md_z]) cube([md_xb - md_xa + 0.06, 2 * w, wedge_t - md_z]);
    // スライドレールの突条
    for (sy = [-1, 1]) scale([1, sy, 1]) translate([md_rl_x0, 0, 0]) rotate([90, 0, 90]) linear_extrude(md_xa - 0.05 - md_rl_x0)
        polygon([[w - 0.01, md_rl_z - md_rl_p], [w + md_rl_p, md_rl_z], [w - 0.01, md_rl_z + md_rl_p]]);
}
// ウェッジから除く部分 (モジュールの入る場所)
module md_wedge_cut() {
    translate([-5, -sw_gap, -5]) cube([5 + md_xa, 2 * sw_gap, 20]);
    translate([md_xa - 0.01, -sw_gap, md_z - md_cz]) cube([md_xb - md_xa + 0.3, 2 * sw_gap, 20]);
    // スライドレールの溝 (当たり面から本体の後ろの端の少し先まで)
    let(t = sw_gap - md_cy + md_rl_p + md_rl_c * sqrt(2), h = t - sw_gap + 0.01)
        for (sy = [-1, 1]) scale([1, sy, 1]) translate([-5, 0, 0]) rotate([90, 0, 90]) linear_extrude(5 + md_xa + 0.5)
            polygon([[sw_gap - 0.01, md_rl_z - h], [t, md_rl_z], [sw_gap - 0.01, md_rl_z + h]]);
}
// 配線: 底の溝 (ウェッジの段を通る) と、上面へ抜ける長穴。ウェッジ側は 3 方式で共通にするため、フレキの幅 (pb_fw) で
// 段の厚さいっぱいに掘る (段は長穴の後ろで左右がつながる)。スイッチ版・ポゴピン版のモジュール側は電線の幅
module md_wire_cut(wedge) let(w = wedge ? pb_fw : sw_wire_w) {
    if (wedge) translate([md_xa - 0.5, -w / 2, -1]) cube([sw_xe() - md_xa + 0.5, w, 1 + md_z + 1]);
    else translate([md_wx0, -w / 2, -1]) cube([sw_xe() - md_wx0, w, 1 + 1.8]);
    translate([sw_xe() - sw_wire_in, -w / 2, -20]) cube([sw_wire_in + sw_wire_out, w, 40]);
}
// ネジの穴: 通し穴と、底の皿の座ぐり (ウェッジの段、wedge = true) か上面のナットの掘り込み (モジュールの舌、wedge = false)
module md_holes(wedge) for (sy = [-1, 1]) translate([md_sx, sy * md_sy, 0]) {
    translate([0, 0, -1]) cylinder(d = md_bolt, h = wedge_t + 2, $fn = 24);
    if (wedge) translate([0, 0, -0.01]) cylinder(d1 = md_csk_d + 0.02, d2 = md_bolt, h = (md_csk_d - md_bolt) / 2 + 0.01, $fn = 32);
    if (!wedge) translate([0, 0, wedge_t - md_nut_h]) cylinder(d = nut_cd(md_nut + 0.2 + fit_h), h = md_nut_h + 1, $fn = 6);
}
// モジュール (world)。基板版は基板ホルダ
module md_part(side) difference() {
    union() {
        difference() {
            sw_frame(side) md_env();
            translate([sgn(side) * md_stop, 0, 0]) stop_cut(side);
        }
        if (sw_type != "pcb") intersection() {
            sw_adds(side);
            sw_frame(side) translate([-10, -(sw_gap - md_cy), -10]) cube([50, 2 * (sw_gap - md_cy), 30]);
        }
    }
    if (sw_type == "pcb") sw_frame(side) pb_mod_cut();
    else { sw_cuts(side); sw_frame(side) md_wire_cut(false); }
    sw_frame(side) md_holes(false);
}
// 組立表示用: モジュール + (基板版は) 底のふた
module md_world(side) {
    if (sw_type == "pcb") sw_frame(side) pb_cover0();
    if (!(sw_type == "pcb" && pb_direct)) md_part(side);
}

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
        sw_frame(side) { if (sw_type == "pcb" && pb_direct) pb_cut(); else { md_wedge_cut(); md_wire_cut(true); md_holes(true); } }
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

// テスト片: モジュールの入る場所だけ切り出し (モジュールのはまり具合・ネジ・配線の穴を確認)。R 側の形
module coupon_mod_world() intersection() {
    wedge_world("R");
    translate([-3, sw_yc - sw_gap - 4, -3]) cube([md_xb + 6, 2 * sw_gap + 8, 100]);
}

// 印刷用: 上面 (ケースが載る面) を下にして置く (x 軸まわりに 180° 返す。198.4 x 211.7 に収まる)。
// ヒンジの掘り込み・軸筒の逃げ・ネジの座ぐりは上向きに開き、ブリッジは無い
module print_pose(side) translate([-sgn(side) * x_off, 0, wedge_t]) rotate([180, 0, 0]) children();

module world_side(side) { place(side) case_stl(side); wedge_world(side); md_world(side); }
module case_simple(side) {
    difference() {
        linear_extrude(8.5) outline(side);
        translate([0, 0, 1.5]) linear_extrude(10) offset(delta = -1.2) outline(side);
    }
}
module rest_dummy() translate([0, 0, pl_t]) linear_extrude(pr_h) rest2d();

if (part == "w_hinge_L") { hinge_leaf("L"); sw_dummy("L"); }
else if (part == "w_hinge_R") { hinge_leaf("R"); sw_dummy("R"); }
else if (part == "w_case_L") place("L") case_simple("L");
else if (part == "w_case_R") place("R") case_simple("R");
else if (part == "w_wedge_L") { wedge_world("L"); md_world("L"); }
else if (part == "w_wedge_R") { wedge_world("R"); md_world("R"); }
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
        color("gold") md_world(side);
        color("silver") hinge_leaf(side);
        color("crimson") sw_dummy(side);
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
} else if (part == "coupon_mod") {
    print_pose("R") coupon_mod_world();
} else if (part == "mod_R") {
    print_pose("R") md_part("R");
} else if (part == "mod_L") {
    print_pose("L") md_part("L");
} else if (part == "coupon_sw_L") {
    // L 側の形 (ポゴピン版の受け側の確認用)
    print_pose("L") coupon_sw_world("L");

}
