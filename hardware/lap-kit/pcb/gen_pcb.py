#!/usr/bin/env python3
"""開閉検出の基板 (KiCad) を作る。
  ポゴピン版:   lapkit_R.kicad_pcb (ポゴピン側) と lapkit_L.kicad_pcb (受け側)
  スイッチ版:   lapkit_sw_R.kicad_pcb と lapkit_sw_L.kicad_pcb (どちらも検出スイッチ 1 個。違いは FPC コネクタの接点の向きだけ)

    python3 gen_pcb.py

寸法は ../lap_kit.scad の pb_* と合わせてある (基板 16.0 x 15.6、ネジ u = 8.0 / v = ±5.8)。
座標: u = 基板の前の端 (当たり面側) からの距離、v = 幅方向 (中心が 0)。KiCad では x = OX + u、y = OY + v。
部品は F.Cu (部品面。ウェッジに付けると上 = ウェッジの中を向く)。
"""
import csv
import json
import pathlib
import shutil
import subprocess
import uuid

HERE = pathlib.Path(__file__).resolve().parent
OX, OY = 100.0, 100.0
BL, BW = 16.0, 15.6          # 基板の長さ (u)・幅 (v)
SU, SV = 8.0, 5.8            # 取付ネジ
OVH = 0.2                    # 部品の前が基板の端から出る量
FPC_U0 = 9.6                 # FPC コネクタの信号パッドの前の端
_n = [0]


def uid():
    _n[0] += 1
    return str(uuid.uuid5(uuid.NAMESPACE_DNS, f"lapkit-{_n[0]}"))


def f(v):
    return f"{v:.4f}".rstrip("0").rstrip(".")


def xy(u, v):
    return f"{f(OX + u)} {f(OY + v)}"


class Board:
    def __init__(self, name, nets):
        self.name = name
        self.nets = ["", *nets]
        self.items = []

    def net(self, n):
        return f'(net {self.nets.index(n)} "{n}")'

    def add(self, s):
        self.items.append(s)

    def line(self, a, b, layer, w=0.1):
        self.add(f'(gr_line (start {xy(*a)}) (end {xy(*b)}) (stroke (width {f(w)}) (type default)) (layer "{layer}") (uuid "{uid()}"))')

    def rect(self, a, b, layer, w=0.1):
        self.add(f'(gr_rect (start {xy(*a)}) (end {xy(*b)}) (stroke (width {f(w)}) (type default)) (fill none) (layer "{layer}") (uuid "{uid()}"))')

    def text(self, s, at, layer, size=0.8, mirror=False):
        j = " (justify mirror)" if mirror else ""
        self.add(f'(gr_text "{s}" (at {xy(*at)} 0) (layer "{layer}") (uuid "{uid()}") (effects (font (size {f(size)} {f(size)}) (thickness {f(size * 0.15)})){j}))')

    def track(self, pts, net, w=0.5, layer="F.Cu"):
        for a, b in zip(pts, pts[1:]):
            self.add(f'(segment (start {xy(*a)}) (end {xy(*b)}) (width {f(w)}) (layer "{layer}") (net {self.nets.index(net)}) (uuid "{uid()}"))')

    def footprint(self, lib, ref, value, at, pads, graphics=(), attr="smd", props=()):
        """pads / graphics は footprint の原点 (at) からの相対座標 (u, v)"""
        u0, v0 = at
        out = [f'(footprint "{lib}" (layer "F.Cu") (uuid "{uid()}") (at {xy(u0, v0)})']
        for key, val, layer, hide in [("Reference", ref, "F.Fab", False), ("Value", value, "F.Fab", False), *[(k, v, "F.Fab", True) for k, v in props]]:
            h = " (hide yes)" if hide else ""
            out.append(f'  (property "{key}" "{val}" (at 0 0 0) (layer "{layer}"){h} (uuid "{uid()}") (effects (font (size 0.6 0.6) (thickness 0.09))))')
        out.append(f"  (attr {attr})")
        for g in graphics:
            kind, a, b, layer = g
            if kind == "rect":
                out.append(f'  (fp_rect (start {f(a[0])} {f(a[1])}) (end {f(b[0])} {f(b[1])}) (stroke (width 0.1) (type default)) (fill none) (layer "{layer}") (uuid "{uid()}"))')
            elif kind == "circle":
                out.append(f'  (fp_circle (center {f(a[0])} {f(a[1])}) (end {f(a[0] + b)} {f(a[1])}) (stroke (width 0.1) (type default)) (fill none) (layer "{layer}") (uuid "{uid()}"))')
        for p in pads:
            num, kind, (pu, pv), size, extra = p
            if kind == "smd":
                out.append(f'  (pad "{num}" smd rect (at {f(pu)} {f(pv)}) (size {f(size[0])} {f(size[1])}) (layers "F.Cu" "F.Paste" "F.Mask") {self.net(extra) if extra else ""} (uuid "{uid()}"))')
            elif kind == "th":
                d, drill = size
                out.append(f'  (pad "{num}" thru_hole circle (at {f(pu)} {f(pv)}) (size {f(d)} {f(d)}) (drill {f(drill)}) (layers "*.Cu" "*.Mask") {self.net(extra) if extra else ""} (uuid "{uid()}"))')
            elif kind == "npth":
                out.append(f'  (pad "" np_thru_hole circle (at {f(pu)} {f(pv)}) (size {f(size)} {f(size)}) (drill {f(size)}) (layers "*.Cu" "*.Mask") (uuid "{uid()}"))')
        out.append(")")
        self.add("\n".join(out))

    def write(self):
        layers = """  (layers
    (0 "F.Cu" signal) (2 "B.Cu" signal)
    (9 "F.Adhes" user "F.Adhesive") (11 "B.Adhes" user "B.Adhesive")
    (13 "F.Paste" user) (15 "B.Paste" user)
    (5 "F.SilkS" user "F.Silkscreen") (7 "B.SilkS" user "B.Silkscreen")
    (1 "F.Mask" user) (3 "B.Mask" user)
    (17 "Dwgs.User" user "User.Drawings") (19 "Cmts.User" user "User.Comments")
    (25 "Edge.Cuts" user) (27 "Margin" user)
    (31 "F.CrtYd" user "F.Courtyard") (29 "B.CrtYd" user "B.Courtyard")
    (35 "F.Fab" user) (33 "B.Fab" user)
  )"""
        nets = "\n".join(f'  (net {i} "{n}")' for i, n in enumerate(self.nets))
        body = "\n".join("  " + s.replace("\n", "\n  ") for s in self.items)
        txt = f"""(kicad_pcb (version 20241229) (generator "gen_pcb.py") (generator_version "9.0")
  (general (thickness 1.6))
  (paper "A4")
{layers}
  (setup (pad_to_mask_clearance 0.05))
{nets}
{body}
)
"""
        (HERE / f"{self.name}.kicad_pcb").write_text(txt)
        # 設計ルール (JLCPCB の 2 層基板に合わせた下限)
        pro = {"board": {"design_settings": {"rules": {
            "min_clearance": 0.15, "min_track_width": 0.15, "min_copper_edge_clearance": 0.3,
            "min_hole_clearance": 0.25, "min_hole_to_hole": 0.5, "min_through_hole_diameter": 0.3,
            "min_text_height": 0.6, "min_text_thickness": 0.08, "min_silk_clearance": 0.0}}},
            "meta": {"filename": f"{self.name}.kicad_pro", "version": 3}}
        (HERE / f"{self.name}.kicad_pro").write_text(json.dumps(pro, indent=2) + "\n")
        print("  ", f"{self.name}.kicad_pcb")


def common(b, a, c):
    """外形・取付穴・FPC コネクタ (a, c = コネクタの 1・2 番 / 3・4 番のネット)"""
    b.rect((0, -BW / 2), (BL, BW / 2), "Edge.Cuts")
    # 取付穴 M2 (Ø2.2。ホルダ版は基板の位置がネジで決まるので 2.4 から詰めた。裏はナット、表は印刷の柱 Ø4.0 が当たるので銅を置かない)
    for i, sv in enumerate([-SV, SV]):
        b.footprint("lapkit:MountingHole_M2", f"H{i + 1}", "M2", (SU, sv), [("", "npth", (0, 0), 2.2, None)],
                    [("circle", (0, 0), 2.0, "F.CrtYd"), ("circle", (0, 0), 2.5, "B.CrtYd")], attr="exclude_from_pos_files exclude_from_bom")
    # FPC コネクタ JUSHUO AFA07 (1.0 ピッチ 4 極)。信号パッド 0.6 x 1.8、固定パッド 2.6 x 3.0 (データシートの推奨パターン)。
    # FPC は +u 側 (基板の後ろ) から差す
    nets4 = [a, a, c, c]
    pads = [(str(i + 1), "smd", (0.9, -1.5 + i), (1.8, 0.6), nets4[i]) for i in range(4)]
    pads += [("MP", "smd", (3.07, sv * 3.85), (3.0, 2.6), None) for sv in (-1, 1)]
    return pads


def board_r():
    b = Board("lapkit_R", ["BAT_A", "BAT_B", "LOOP"])
    fpc = common(b, "BAT_A", "BAT_B")
    b.footprint("lapkit:FPC_AFA07-S04", "J2", "AFA07-S04FCA-00", (FPC_U0, 0), fpc,
                [("rect", (0.7, -5.5), (6.0, 5.5), "F.Fab"), ("rect", (0.5, -5.5), (7.6, 5.5), "F.CrtYd")],
                props=[("LCSC", "C262710")])
    # ポゴピン Xinyangze YZ165615055F-04025-02: ハウジング 11 x 3.5 (前が基板の端から OVH 出る)、パッド 1.6 x 2.3 は
    # ハウジングの後ろの端にそろう。位置決めの足 Ø0.5 用の穴 Ø0.7 は後ろの端から 1.5、間隔 10.5
    back = 3.5 - OVH
    nets = ["LOOP", "BAT_A", "BAT_B", "LOOP"]
    pads = [(str(i + 1), "smd", (back - 1.15, -3.75 + 2.5 * i), (2.3, 1.6), nets[i]) for i in range(4)]
    pads += [("", "npth", (back - 1.5, sv * 5.25), 0.7, None) for sv in (-1, 1)]
    b.footprint("lapkit:Pogo_YZ165615055F-04025", "J1", "YZ165615055F-04025-02", (0, 0), pads,
                [("rect", (-OVH, -5.5), (back, 5.5), "F.Fab"), ("rect", (-OVH - 2.0, -5.7), (back + 0.2, 5.7), "F.CrtYd")],
                props=[("LCSC", "C54799748")])
    pu = back - 1.15
    # 2 番 -> FPC 1・2、3 番 -> FPC 3・4
    for s, net in ((-1, "BAT_A"), (1, "BAT_B")):
        b.track([(pu, s * 1.25), (FPC_U0 - 0.6, s * 1.25), (FPC_U0 + 0.9, s * 1.5)], net)
        b.track([(FPC_U0 + 0.9, s * 1.5), (FPC_U0 + 0.9, s * 0.5)], net, w=0.4)
    # 1 番と 4 番の短絡 (ハウジングの下、パッドの前を回す)
    b.track([(pu, -3.75), (0.5, -3.75), (0.5, 3.75), (pu, 3.75)], "LOOP", w=0.3)
    b.text("LAPKIT R", (8.0, 0), "B.SilkS", mirror=True)
    b.text("R", (6.6, 0), "F.SilkS", size=1.2)
    b.write()


def board_l():
    b = Board("lapkit_L", ["BAT_A", "BAT_B", "LOOP"])
    fpc = common(b, "BAT_A", "BAT_B")
    b.footprint("lapkit:FPC_AFA07-S04", "J2", "AFA07-S04ECA-00", (FPC_U0, 0), fpc,
                [("rect", (0.7, -5.5), (6.0, 5.5), "F.Fab"), ("rect", (0.5, -5.5), (7.6, 5.5), "F.CrtYd")],
                props=[("LCSC", "C262731")])
    # 受け KERUI KZF04P03UFT1-R (LCSC C55342482。JLCPCB の在庫品。2026-12-05 に Mill-Max 399 から変更): ハウジング 11 x 3.5 x 2.5、
    # 2.50 ピッチ、接点はすり鉢形 (Ø1.27・120°) で中心は基板面から 1.30。表面実装でパッド 1.6 x 2.3 はハウジングの後ろの端に
    # そろう (右のポゴピンと同じ並び)。位置決めの足 Ø0.5 用の穴 Ø0.7 は後ろの端から 1.75、間隔 10.5
    back = 3.5 - OVH
    nets = ["BAT_A", "LOOP", "LOOP", "BAT_B"]
    pads = [(str(i + 1), "smd", (back - 1.15, -3.75 + 2.5 * i), (2.3, 1.6), nets[i]) for i in range(4)]
    pads += [("", "npth", (back - 1.75, sv * 5.25), 0.7, None) for sv in (-1, 1)]
    b.footprint("lapkit:Target_KZF04P03UFT1", "J1", "KZF04P03UFT1-R", (0, 0), pads,
                [("rect", (-OVH, -5.5), (back, 5.5), "F.Fab"), ("rect", (-OVH - 0.2, -5.7), (back + 0.2, 5.7), "F.CrtYd")],
                props=[("LCSC", "C55342482")])
    pu = back - 1.15
    # 1 番 -> FPC 1・2、4 番 -> FPC 3・4 (ネジの柱 Ø4.0 をよけて内側を通す)
    for s, net in ((-1, "BAT_A"), (1, "BAT_B")):
        b.track([(pu, s * 3.75), (4.2, s * 3.75), (5.05, s * 2.9), (FPC_U0 - 0.5, s * 2.9), (FPC_U0 + 0.9, s * 1.5)], net)
        b.track([(FPC_U0 + 0.9, s * 1.5), (FPC_U0 + 0.9, s * 0.5)], net, w=0.4)
    # 2 番と 3 番の短絡
    b.track([(pu, -1.25), (pu, 1.25)], "LOOP")
    b.text("LAPKIT L", (8.0, 0), "B.SilkS", mirror=True)
    b.text("L", (8.0, 0), "F.SilkS", size=1.2)
    b.write()


# ---------- スイッチ版 (2026-12-28) ----------
# 検出スイッチ HRO K5-1617SA-01 (LCSC C145829。横押し、表面実装、高さ 1.8、0.1 A 30 V、5 万回、20 gf、押すと ON)。
# 寸法はメーカーの図面から: 本体 5.7 (幅) x 4.4 (奥行き)。位置決めの足 Ø1.0 が中心線上に 2 本 (間隔 2.5) あり、前の足は本体の前から 1.0。
# レバーは本体の前から 2.2 出て、押されると片側 (基板では -v) へ回りながら沈む。残り 1.9 で ON、0 (本体の前と面一) まで沈む。
# 端子 a・b は本体の後ろ (前の足から 3.4〜5.2、中心線から ±1.75)。左右の金具 (前の足から 1.25、中心線から ±3.45) もはんだ付けする。
# 置き方: レバーを前 (-u) へ向け、中心を v = SW_V にずらす。左右のウェッジに同じ向きで付けると互いに 180° 回した関係になり、
# レバーの通り道 (v = -3.2〜-0.7) と、相手のウェッジの突起が入ってくる場所 (v = +0.4〜+3.5) が重ならない。
# 寸法は ../lap_kit.scad の sw_bu・sw_cy と合わせてある (scad の y は -v)
SW_BU = 1.88                 # スイッチの本体の前 (基板の前の端から)
SW_H = SW_BU + 1.0           # 前の足 (フットプリントの原点)
SW_V = -0.8                  # スイッチの中心


def board_sw(side):
    name = f"lapkit_sw_{side}"
    b = Board(name, ["BAT_A", "BAT_B"])
    fpc = common(b, "BAT_A", "BAT_B")
    part, lcsc = FPC_PART[side]
    b.footprint("lapkit:FPC_AFA07-S04", "J2", part, (FPC_U0, 0), fpc,
                [("rect", (0.7, -5.5), (6.0, 5.5), "F.Fab"), ("rect", (0.5, -5.5), (7.6, 5.5), "F.CrtYd")],
                props=[("LCSC", lcsc)])
    pads = [("1", "smd", (4.65, -1.75), (2.5, 2.0), "BAT_A"), ("2", "smd", (4.65, 1.75), (2.5, 2.0), "BAT_B")]
    pads += [("MP", "smd", (1.25, sv * 3.45), (1.6, 1.4), None) for sv in (-1, 1)]
    pads += [("", "npth", (du, 0), 1.2, None) for du in (0, 2.5)]
    b.footprint("lapkit:SW_K5-1617SA-01", "SW1", "K5-1617SA-01", (SW_H, SW_V), pads,
                [("rect", (-1.0, -2.85), (3.4, 2.85), "F.Fab"), ("rect", (-3.2, -0.55), (-1.0, 0.05), "F.Fab"),
                 # 部品の領域は本体と左右の金具まで。後ろの端子のパッドは、ネジの柱 Ø4.0 (取付穴の領域) の 0.25 内側まで来る
                 ("rect", (-3.4, -4.25), (3.2, 4.25), "F.CrtYd")],
                props=[("LCSC", "C145829")])
    pu = SW_H + 4.65
    # 端子 a -> FPC 1・2、端子 b -> FPC 3・4 (ネジの柱 Ø4.0 の内側を通す)
    b.track([(pu, SW_V - 1.75), (8.9, SW_V - 1.75), (9.95, -1.5), (FPC_U0 + 0.9, -1.5)], "BAT_A")
    b.track([(pu, SW_V + 1.75), (9.0, SW_V + 1.75), (9.55, 1.5), (FPC_U0 + 0.9, 1.5)], "BAT_B")
    for s, net in ((-1, "BAT_A"), (1, "BAT_B")):
        b.track([(FPC_U0 + 0.9, s * 1.5), (FPC_U0 + 0.9, s * 0.5)], net, w=0.4)
    b.text(f"LAPKIT SW {side}", (8.0, 0), "B.SilkS", mirror=True)
    b.text(side, (2.6, 5.7), "F.SilkS", size=1.2)
    b.write()


FPC_PART = {"R": ("AFA07-S04FCA-00", "C262710"), "L": ("AFA07-S04ECA-00", "C262731")}

KICAD_CLI = shutil.which("kicad-cli") or next((p for p in (
    "/Applications/KiCad/KiCad.app/Contents/MacOS/kicad-cli",
    "/Volumes/KiCad/KiCad/KiCad.app/Contents/MacOS/kicad-cli") if pathlib.Path(p).exists()), None)

# JLCPCB の実装 (PCBA) 用の部品表。足のある部品は Designator ごとに 1 行
BOM = {
    "lapkit_R": [("YZ165615055F-04025-02", "J1", "Pogo_YZ165615055F-04025", "C54799748"),
                 ("AFA07-S04FCA-00", "J2", "FPC_AFA07-S04", "C262710")],
    "lapkit_L": [("KZF04P03UFT1-R", "J1", "Target_KZF04P03UFT1", "C55342482"),
                 ("AFA07-S04ECA-00", "J2", "FPC_AFA07-S04", "C262731")],
    **{f"lapkit_sw_{sd}": [("K5-1617SA-01", "SW1", "SW_K5-1617SA-01", "C145829"),
                           (FPC_PART[sd][0], "J2", "FPC_AFA07-S04", FPC_PART[sd][1])] for sd in "RL"},
}
# 部品の位置 (u, v) と向き。JLCPCB の CPL 用。位置と向きの基準は JLCPCB (EasyEDA) 側のフットプリントで、2026-12-05 に
# 4 部品のフットプリントを EasyEDA から取って合わせた (それまでは本体の中心・0° で出していて、発注画面のプレビューで 90° ずれた):
#  - ポゴピン C54799748・受け C55342482: 原点はパッドの列の中心。0° でパッドが横に並び、ピン / 接点は上 (+Y) を向く
#    -> 基板では前 (-u) を向けるので 90° (反時計回り)
#  - FPC C262710 (下接点): 原点は信号パッドと固定パッドの中間。0° で差し込み口 (固定パッド側) が上 -> 後ろ (+u) へ向けるので 270°
#  - FPC C262731 (上接点): 0° で差し込み口が下 -> 90°
# 1 番ピンの位置は基板のパッド番号と逆になるが、どの部品も左右対称で配線も対称なので実装には影響しない
PJ1 = 3.5 - OVH - 1.15      # ポゴピン / 受けのパッドの列の中心
PJ2 = FPC_U0 + (0.9 + 3.07) / 2   # FPC の信号パッド (0.9) と固定パッド (3.07) の中間
POS = {
    "lapkit_R": [("J1", PJ1, 0, 90), ("J2", PJ2, 0, 270)],
    "lapkit_L": [("J1", PJ1, 0, 90), ("J2", PJ2, 0, 90)],
    # 検出スイッチ C145829: EasyEDA のフットプリント (2026-12-28 に取って確認) は、原点が 2 本の足の中間、0° でレバーが右 (+X)
    # -> 前 (-u) へ向けるので 180°
    "lapkit_sw_R": [("SW1", SW_H + 1.25, SW_V, 180), ("J2", PJ2, 0, 270)],
    "lapkit_sw_L": [("SW1", SW_H + 1.25, SW_V, 180), ("J2", PJ2, 0, 90)],
}


def export(name):
    out = HERE / "out" / name
    out.mkdir(parents=True, exist_ok=True)
    with (out / f"{name}_bom.csv").open("w", newline="") as fh:
        w = csv.writer(fh)
        w.writerow(["Comment", "Designator", "Footprint", "LCSC Part #"])
        w.writerows(BOM[name])
    with (out / f"{name}_cpl.csv").open("w", newline="") as fh:
        w = csv.writer(fh)
        w.writerow(["Designator", "Mid X", "Mid Y", "Layer", "Rotation"])
        for ref, u, v, rot in POS[name]:
            w.writerow([ref, f"{OX + u:.3f}mm", f"{-(OY + v):.3f}mm", "Top", rot])
    if not KICAD_CLI:
        print("   kicad-cli が無いので、検査とガーバーの書き出しは省いた")
        return
    pcb = str(HERE / f"{name}.kicad_pcb")
    run = lambda *a: subprocess.run([KICAD_CLI, *a], check=True, capture_output=True, text=True)
    r = run("pcb", "drc", "--severity-error", "--format", "report", "-o", str(out / "drc.rpt"), pcb)
    print("   DRC:", r.stdout.strip().splitlines()[0] if r.stdout.strip() else "ok")
    g = out / "gerber"
    g.mkdir(exist_ok=True)
    run("pcb", "export", "gerbers", "-o", str(g) + "/", "-l", "F.Cu,B.Cu,F.Paste,F.SilkS,B.SilkS,F.Mask,B.Mask,Edge.Cuts", "--subtract-soldermask", pcb)
    run("pcb", "export", "drill", "-o", str(g) + "/", "--format", "excellon", "--excellon-separate-th", pcb)
    shutil.make_archive(str(out / f"{name}_gerber"), "zip", g)
    run("pcb", "export", "svg", "-o", str(out / f"{name}.svg"), "-l", "F.Cu,F.Mask,F.Fab,B.SilkS,Edge.Cuts", "--page-size-mode", "2", "--exclude-drawing-sheet", pcb)
    for side in ("top", "bottom"):
        run("pcb", "render", "--side", side, "--width", "640", "--height", "640", "--zoom", "0.9", "--background", "opaque",
            "-o", str(out / f"{name}_{side}.png"), pcb)
    print("  ", f"out/{name}/")


if __name__ == "__main__":
    board_r()
    board_l()
    board_sw("R")
    board_sw("L")
    for n in ("lapkit_R", "lapkit_L", "lapkit_sw_R", "lapkit_sw_L"):
        export(n)
