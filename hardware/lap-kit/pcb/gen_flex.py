#!/usr/bin/env python3
"""開閉検出のフレキ基板 (電池の + 極に挟む電極 → 基板の FPC コネクタ) を作る。

    python3 gen_flex.py

出力: lapkit_flex.kicad_pcb、out/lapkit_flex/ (ガーバー、原寸の型紙 lapkit_flex_template.html / .pdf)

寸法はケース・電池カバーの 3D データと、電池ボックス (COMF BH-311-1P24) の写真から読んだ値。
2026-12-03 に紙の型紙を現物に当てて確認済み (フレキ自体はまだ作っていない)。

通り道 (右。左は同じフレキを裏返して使う):
  電極 (電池の + 極と、電池ボックスの + 接点の間に挟む。表と裏が別の極)
  → 腕 (電池ボックスの側面の低い壁の上を、外へ出る)
  → 縦の帯 (電池ボックスの側面と電池カバーの壁の間を下り、ケースの床の辺の外、ウェッジの長穴を通る)
  → 端 (ウェッジの底の溝を当たり面の方へ進み、基板の FPC コネクタへ)

座標: 縦の帯を広げた面で、X = ケースの内側の辺に沿った向き (奥が +、腕の折り目が 0)、
Y = 高さ (ケースの底 = ウェッジの上面が 0)。見ている面 = 表 (F.Cu) = 右で電池ボックスの方を向く面。
端はウェッジのハの字 (8°) の分だけ帯に対して斜めに出るので、KiCad と型紙は全体を 8° 回して端をまっすぐにしてある。
"""
import math
import shutil
import subprocess

from gen_pcb import HERE, KICAD_CLI, Board, f, uid

SPLAY = 8.0            # ハの字 (片側)。../lap_kit.scad の splay
# --- 現物から決まる寸法 (ケースの底 = 0) ---
Z_AXIS = 9.95          # 電池の軸の高さ (床の上面 1.5 + 電池ボックスの底 1.2 + 電池の半径 7.25)
X_AXIS = 8.5           # 電池の軸 (ケースの内側の辺から)
Z_ARM0 = 10.6          # 腕の下の辺 (電池ボックスの低い側壁の上 9.5 より上)
Z_TOP = 13.6           # 腕・帯の上の辺 (カバーの段 15.5 より下)
Z_FOLD = -2.7          # 下の折り目 (ウェッジの底から 2.7 = 基板の上 1.1)
GAP = 0.2              # 帯の面 (ケースの内側の辺より外)
RISER_W = 5.7          # 帯の幅
TAIL_X = 3.13          # 端の中心 (ウェッジの長穴の中心) の X
TAIL_W = 5.0           # 端の幅 (AFA07 の FPC 幅)
TAIL_L = 8.6           # 下の折り目から端の先まで
PAD_D = 6.4            # 電極の径 (電池の + 極は Ø5.5 以下)
FIN_W, FIN_P, FIN_L, FIN_END = 0.7, 1.0, 3.5, 0.3   # 接点: 幅・ピッチ・長さ・先からの引き
STIFF_L = 6.0          # 補強板 (裏。PI 0.2 mm。接点部の合計の厚さを 0.3 にする。誘電体 50 μm で発注)

FLAG_X1 = -(GAP + X_AXIS) + PAD_D / 2 + 0.5     # 電極の旗の右
FLAG_X0 = -(GAP + X_AXIS) - PAD_D / 2 - 0.5     # 左
FLAG_Y0 = Z_AXIS - PAD_D / 2 - 0.5              # 下
PAD_C = (-(GAP + X_AXIS), Z_AXIS)

_s, _c = math.sin(math.radians(SPLAY)), math.cos(math.radians(SPLAY))
C0 = (TAIL_X, Z_FOLD)          # 端の中心線が下の折り目を横切る点
D = (_s, -_c)                  # 端の向き
N = (_c, _s)                   # 端の幅の向き


def tail(t, w):
    """端の座標 (t = 折り目から先へ、w = 幅方向) → (X, Y)"""
    return (C0[0] + t * D[0] + w * N[0], C0[1] + t * D[1] + w * N[1])


def edge_at(w, y):
    """端の辺 (幅方向 w) が高さ y を横切る点"""
    t = (y - C0[1] - w * N[1]) / D[1]
    return tail(t, w)


def rot(p):
    """全体を -8° 回して端をまっすぐ下向きにする (C0 が中心)"""
    x, y = p[0] - C0[0], p[1] - C0[1]
    return (x * _c + y * _s, -x * _s + y * _c)


def outline():
    """外形 (X, Y, 角の丸み)"""
    hw = TAIL_W / 2
    return [
        (FLAG_X0, Z_TOP, 1.0), (FLAG_X0, FLAG_Y0, 1.0), (FLAG_X1, FLAG_Y0, 1.0),
        (FLAG_X1, Z_ARM0, 0.8), (0.0, Z_ARM0, 0.8),
        (0.0, Z_FOLD + 1.7, 0.5), (*edge_at(-hw, Z_FOLD + 0.5), 0.5),
        (*tail(TAIL_L, -hw), 0.3), (*tail(TAIL_L, hw), 0.3),
        (*edge_at(hw, Z_FOLD + 0.5), 0.5), (RISER_W, Z_FOLD + 1.7, 0.5), (RISER_W, Z_TOP, 1.0),
    ]


def fillet(pts, n=6):
    """角を丸めた折れ線にする"""
    out = []
    for i, (x, y, r) in enumerate(pts):
        ax, ay, _ = pts[i - 1]
        bx, by, _ = pts[(i + 1) % len(pts)]
        ua, ub = (ax - x, ay - y), (bx - x, by - y)
        la, lb = math.hypot(*ua), math.hypot(*ub)
        ua, ub = (ua[0] / la, ua[1] / la), (ub[0] / lb, ub[1] / lb)
        ang = math.acos(max(-1, min(1, ua[0] * ub[0] + ua[1] * ub[1])))
        if r <= 0 or ang > math.pi - 1e-3:
            out.append((x, y))
            continue
        d = min(r / math.tan(ang / 2), la / 2, lb / 2)
        rr = d * math.tan(ang / 2)
        bis = (ua[0] + ub[0], ua[1] + ub[1])
        bl = math.hypot(*bis)
        cx, cy = x + bis[0] / bl * rr / math.sin(ang / 2), y + bis[1] / bl * rr / math.sin(ang / 2)
        a0 = math.atan2(y + ua[1] * d - cy, x + ua[0] * d - cx)
        a1 = math.atan2(y + ub[1] * d - cy, x + ub[0] * d - cx)
        da = (a1 - a0 + math.pi) % (2 * math.pi) - math.pi
        out += [(cx + rr * math.cos(a0 + da * k / n), cy + rr * math.sin(a0 + da * k / n)) for k in range(n + 1)]
    return out


def tracks():
    """(層, 幅, 点の列, ネット)。表の電極 = CELL、裏の電極 = HOLDER"""
    yf, yb = Z_TOP - 0.7, Z_ARM0 + 0.7          # 腕の中は表と裏の線を上下にずらす (曲げやすさ)
    xf, xb = RISER_W - 1.5, 1.5
    via = (xb, 1.0)                              # 裏の線を表へ (床の辺の横。曲げない場所)
    bar = TAIL_L - FIN_END - FIN_L               # 接点の根元
    return via, [
        ("F.Cu", 0.8, [(PAD_C[0] + 1.5, yf), (xf - 0.6, yf), (xf, yf - 0.6), (xf, Z_FOLD + 1.9), tail(0.9, 1.0), tail(bar, 1.0)], "CELL"),
        ("B.Cu", 0.8, [(PAD_C[0] + 1.5, yb), (xb - 0.6, yb), (xb, yb - 0.6), via], "HOLDER"),
        ("F.Cu", 0.8, [via, (xb, Z_FOLD + 1.9), tail(0.9, -1.0), tail(bar, -1.0)], "HOLDER"),
        ("F.Cu", 0.6, [tail(bar, 0.5), tail(bar, 1.5)], "CELL"),
        ("F.Cu", 0.6, [tail(bar, -1.5), tail(bar, -0.5)], "HOLDER"),
    ]


def kicad():
    b = Board("lapkit_flex", ["CELL", "HOLDER"])
    k = lambda p: (rot(p)[0], -rot(p)[1])       # KiCad は y が下向き
    pts = [k(p) for p in fillet(outline())]
    for a, c in zip(pts, pts[1:] + pts[:1]):
        b.line(a, c, "Edge.Cuts")
    via, trs = tracks()
    for layer, w, line, net in trs:
        b.track([k(p) for p in line], net, w, layer)
    from gen_pcb import xy
    b.add(f'(via (at {xy(*k(via))}) (size 0.8) (drill 0.4) (layers "F.Cu" "B.Cu") (net {b.nets.index("HOLDER")}) (uuid "{uid()}"))')
    # 電極 (表と裏で別の極。穴は開けない)
    cx, cy = k(PAD_C)
    pad = lambda num, layer, net: (f'  (pad "{num}" smd circle (at 0 0) (size {f(PAD_D)} {f(PAD_D)}) '
                                   f'(layers "{layer}.Cu" "{layer}.Mask") {b.net(net)} (uuid "{uid()}"))')
    prop = lambda key, val: f'  (property "{key}" "{val}" (at 0 0 0) (layer "F.Fab") (hide yes) (uuid "{uid()}") (effects (font (size 0.6 0.6) (thickness 0.09))))'
    b.add("\n".join([f'(footprint "lapkit:Electrode_D{f(PAD_D)}" (layer "F.Cu") (uuid "{uid()}") (at {xy(cx, cy)})',
                     prop("Reference", "E1"), prop("Value", "ELECTRODE"), "  (attr exclude_from_pos_files exclude_from_bom)",
                     pad("1", "F", "CELL"), pad("2", "B", "HOLDER"), ")"]))
    # 接点 (表。AFA07 の 1・2 番と 3・4 番がそれぞれ同じ極)
    tc = TAIL_L - FIN_END - FIN_L / 2
    fins = []
    for i in range(4):
        w = (i - 1.5) * FIN_P
        px, py = k(tail(tc, w))
        fx, fy = k(tail(tc, 0))
        net = "HOLDER" if i < 2 else "CELL"
        fins.append(f'  (pad "{i + 1}" smd rect (at {f(px - fx)} {f(py - fy)}) (size {f(FIN_W)} {f(FIN_L)}) (layers "F.Cu" "F.Mask") {b.net(net)} (uuid "{uid()}"))')
    fx, fy = k(tail(tc, 0))
    b.add("\n".join([f'(footprint "lapkit:FPC_Fingers_4P_1.0" (layer "F.Cu") (uuid "{uid()}") (at {xy(fx, fy)})',
                     prop("Reference", "J1"), prop("Value", "FPC 1.0mm 4P"), "  (attr exclude_from_pos_files exclude_from_bom)", *fins, ")"]))
    # 補強板 (裏) と折り目は図面の層に
    hw = TAIL_W / 2
    st = [k(tail(TAIL_L - STIFF_L, -hw)), k(tail(TAIL_L, hw))]
    b.rect(st[0], st[1], "Dwgs.User")
    b.text("PI STIFFENER 0.2 BACK", (st[1][0] + 7.5, (st[0][1] + st[1][1]) / 2), "Dwgs.User", 0.7)
    b.line(k((0, Z_ARM0)), k((0, Z_TOP)), "Cmts.User")
    b.line(k((0, Z_FOLD)), k((RISER_W, Z_FOLD)), "Cmts.User")
    b.write()


def drawing(scale, notes):
    """展開図の SVG。scale = 倍率、notes = 説明の文字を入れるか"""
    pts = [rot(p) for p in fillet(outline())]
    xs, ys = [p[0] for p in pts], [p[1] for p in pts]
    m = 4 if notes else 2
    x0, y1 = min(xs) - m, max(ys) + m + (2 if notes else 0)
    W, H = max(xs) - min(xs) + 2 * m + (30 if notes else 0), max(ys) - min(ys) + 2 * m + (2 if notes else 0)
    P = lambda p: f"{p[0] - x0:.3f},{y1 - p[1]:.3f}"
    R = lambda p: P(rot(p))
    o = [f'<svg xmlns="http://www.w3.org/2000/svg" width="{W * scale:.2f}mm" height="{H * scale:.2f}mm" viewBox="0 0 {W:.2f} {H:.2f}" font-family="sans-serif">']
    o.append(f'<polygon points="{" ".join(P(p) for p in pts)}" fill="#fff6d8" stroke="#000" stroke-width="{0.2 / scale:.3f}"/>')
    cx, cy = rot(PAD_C)
    o.append(f'<circle cx="{cx - x0:.3f}" cy="{y1 - cy:.3f}" r="{PAD_D / 2}" fill="#e2b93b" stroke="#000" stroke-width="{0.1 / scale:.3f}"/>')
    o.append(f'<circle cx="{cx - x0:.3f}" cy="{y1 - cy:.3f}" r="0.25" fill="#000"/>')
    via, trs = tracks()
    for layer, w, line, net in trs:
        col, dash = ("#b5651d", "") if layer == "F.Cu" else ("#3b6fb5", ' stroke-dasharray="0.8 0.5"')
        o.append(f'<polyline points="{" ".join(R(p) for p in line)}" fill="none" stroke="{col}" stroke-width="{w}" stroke-linecap="round" stroke-linejoin="round" opacity="0.55"{dash}/>')
    tc = TAIL_L - FIN_END - FIN_L / 2
    for i in range(4):
        a, c = rot(tail(tc - FIN_L / 2, (i - 1.5) * FIN_P - FIN_W / 2)), rot(tail(tc + FIN_L / 2, (i - 1.5) * FIN_P + FIN_W / 2))
        o.append(f'<rect x="{min(a[0], c[0]) - x0:.3f}" y="{y1 - max(a[1], c[1]):.3f}" width="{abs(a[0] - c[0]):.3f}" height="{abs(a[1] - c[1]):.3f}" fill="#e2b93b"/>')
    hw = TAIL_W / 2
    a, c = rot(tail(TAIL_L - STIFF_L, -hw)), rot(tail(TAIL_L, hw))
    o.append(f'<rect x="{a[0] - x0:.3f}" y="{y1 - a[1]:.3f}" width="{c[0] - a[0]:.3f}" height="{a[1] - c[1]:.3f}" fill="none" stroke="#3b6fb5" stroke-width="{0.15 / scale:.3f}" stroke-dasharray="0.6 0.4"/>')

    def fold(p, q):
        (ax, ay), (bx, by) = rot(p), rot(q)
        o.append(f'<line x1="{ax - x0:.3f}" y1="{y1 - ay:.3f}" x2="{bx - x0:.3f}" y2="{y1 - by:.3f}" stroke="#d00" stroke-width="{0.25 / scale:.3f}" stroke-dasharray="1 0.6"/>')

    fold((0, Z_ARM0 - 1.0), (0, Z_TOP + 1.0))
    fold((-1.0, Z_FOLD), (RISER_W + 1.0, Z_FOLD))
    if notes:
        fs = 2.6 / scale
        xr = max(xs) - x0 + 1.5        # 説明は右に並べ、細い線で結ぶ

        def note(p, s, col="#000"):
            q = rot(p)
            o.append(f'<line x1="{q[0] - x0:.2f}" y1="{y1 - q[1]:.2f}" x2="{xr - 0.3:.2f}" y2="{y1 - q[1]:.2f}" stroke="{col}" stroke-width="{0.12 / scale:.3f}"/>')
            o.append(f'<text x="{xr:.2f}" y="{y1 - q[1] + fs * 0.35:.2f}" font-size="{fs:.2f}" fill="{col}">{s}</text>')

        note((0, Z_TOP + 0.9), "折り目 1（谷折り 90°）", "#d00")
        note((PAD_C[0] + 2.0, Z_AXIS + 1.0), "電極（表: 電池の + 極、裏: + 接点）")
        note((RISER_W, Z_AXIS - 2.2), "電池の軸の高さは電極の中心")
        note((RISER_W, 5.0), "縦の帯（電池ボックスとカバーの間）")
        note((RISER_W, 0.0), "ここがケースの底 = ウェッジの上面")
        note((RISER_W + 0.9, Z_FOLD), "折り目 2（山折り 90°）", "#d00")
        note(tail(TAIL_L - STIFF_L + 0.6, hw), "点線の枠: 補強板（裏）", "#3b6fb5")
        note(tail(TAIL_L - 1.6, hw), "接点（表）→ 基板のコネクタ")
    o.append("</svg>")
    return "\n".join(o)


def template():
    """原寸の型紙 (SVG を入れた HTML。ブラウザで 100% で印刷する)"""
    ruler = ['<svg xmlns="http://www.w3.org/2000/svg" width="62mm" height="9mm" viewBox="0 0 62 9" font-family="sans-serif">',
             '<line x1="1" y1="4" x2="51" y2="4" stroke="#000" stroke-width="0.25"/>']
    ruler += [f'<line x1="{1 + i}" y1="4" x2="{1 + i}" y2="{1.5 if i % 10 == 0 else 2.5}" stroke="#000" stroke-width="0.2"/>' for i in range(0, 51, 5)]
    ruler += ['<text x="1" y="8" font-size="2.6">0</text><text x="48" y="8" font-size="2.6">50 mm</text></svg>']
    html = f"""<!DOCTYPE html>
<html lang="ja"><head><meta charset="utf-8"><title>ラップキット フレキ基板の型紙</title>
<style>@page {{ size: A4; margin: 12mm; }} body {{ font-family: sans-serif; font-size: 10pt; line-height: 1.55; margin: 0; }}
h1 {{ font-size: 14pt; margin: 0 0 3mm; }} h2 {{ font-size: 11pt; margin: 4mm 0 1mm; }} ol {{ margin: 1mm 0 3mm; padding-left: 6mm; }}
.row {{ display: flex; gap: 6mm; align-items: flex-start; flex-wrap: wrap; }} .cut {{ display: flex; gap: 3mm; }} svg {{ display: block; }}</style></head><body>
<h1>ラップキット フレキ基板の型紙</h1>
<p>倍率 100%（「実際のサイズ」）で印刷する。下の物差しを定規で確かめてから、原寸の型紙を黒い線で切り抜く。</p>
{"".join(ruler)}
<div class="row">
<div><h2>原寸（切り抜く。予備を含めて 4 枚）</h2><div class="cut">{drawing(1, False) * 4}</div></div>
<div><h2>2.5 倍の図（説明）</h2>{drawing(2.5, True)}</div>
</div>
<h2>当て方</h2>
<ol>
<li>描いてある面が「表」。<b>右手側</b>は表を電池ボックスの方へ向ける。<b>左手側</b>は裏返して、表を外（ヒンジの方）へ向ける。</li>
<li>折り目 1 を谷折り、折り目 2 を山折りにする（左手側は裏から見るので、見た目は逆になる）。</li>
<li>電池カバーを外し、縦の帯を、電池ボックスの + 極側（手前）の側面に、ケースの内側の辺に沿って当てる。</li>
<li>腕が電池ボックスの低い側壁の上を越えて中に入り、電極の丸が + 接点の正面に来る。</li>
<li>帯の下はケースの床の辺の外を通ってウェッジの長穴に入り、折り目 2 から先（端）が底の溝を当たり面の方へ進む。</li>
</ol>
<h2>見てほしい点</h2>
<ol type="a">
<li>電極の丸の中心と、+ 接点の中心のずれ（上下・左右にそれぞれ何 mm か）。</li>
<li>腕が側壁や電池に当たらないか。当たるなら、腕をどれだけ上げれば（下げれば）よいか。</li>
<li>縦の帯の位置が長穴と合うか（前後に何 mm ずれるか）。</li>
<li>電池カバーを付けたとき、帯のところでカバーが浮かないか（紙 2 枚重ね ≒ フレキの厚さ 0.2 mm）。</li>
</ol>
</body></html>
"""
    out = HERE / "out" / "lapkit_flex"
    out.mkdir(parents=True, exist_ok=True)
    (out / "lapkit_flex_template.html").write_text(html)
    chrome = "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
    if shutil.os.path.exists(chrome):
        subprocess.run([chrome, "--headless", "--disable-gpu", "--no-pdf-header-footer", f"--print-to-pdf={out / 'lapkit_flex_template.pdf'}",
                        str(out / "lapkit_flex_template.html")], check=True, capture_output=True)
    print("  ", "out/lapkit_flex/lapkit_flex_template.html / .pdf")


def export():
    if not KICAD_CLI:
        print("   kicad-cli が無いので、検査とガーバーの書き出しは省いた")
        return
    out = HERE / "out" / "lapkit_flex"
    pcb = str(HERE / "lapkit_flex.kicad_pcb")
    run = lambda *a: subprocess.run([KICAD_CLI, *a], check=True, capture_output=True, text=True)
    r = run("pcb", "drc", "--severity-error", "--format", "report", "-o", str(out / "drc.rpt"), pcb)
    print("   DRC:", r.stdout.strip().splitlines()[0] if r.stdout.strip() else "ok")
    g = out / "gerber"
    g.mkdir(exist_ok=True)
    run("pcb", "export", "gerbers", "-o", str(g) + "/", "-l", "F.Cu,B.Cu,F.Mask,B.Mask,Edge.Cuts,Dwgs.User,Cmts.User", "--subtract-soldermask", pcb)
    run("pcb", "export", "drill", "-o", str(g) + "/", "--format", "excellon", "--excellon-separate-th", pcb)
    shutil.make_archive(str(out / "lapkit_flex_gerber"), "zip", g)
    for side in ("top", "bottom"):
        run("pcb", "render", "--side", side, "--width", "900", "--height", "900", "--zoom", "0.9", "--background", "opaque",
            "-o", str(out / f"lapkit_flex_{side}.png"), pcb)


if __name__ == "__main__":
    kicad()
    template()
    export()
