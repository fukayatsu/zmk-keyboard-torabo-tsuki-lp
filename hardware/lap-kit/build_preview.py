#!/usr/bin/env python3
"""lap_kit.scad から STL を書き出し、3D プレビュー HTML (build/lap-kit-preview.html) を作る。

使い方 (このディレクトリで):
    python3 build_preview.py            # プレビューだけ
    python3 build_preview.py --stl      # stl/ の印刷用 STL も書き出し直す
"""
import base64
import json
import pathlib
import subprocess
import sys

HERE = pathlib.Path(__file__).resolve().parent
BUILD = HERE / "build"
PRINT_PARTS = ["wedge_L", "wedge_R", "coupon_L", "coupon_R", "coupon_mod"]
# 開閉検出のモジュール (スイッチ版): 出力名 -> 元の part
SW_PARTS = {"mod_sw_R": "mod_R", "mod_sw_L": "mod_L"}
# ポゴピン版 (sw_type="pogo"): 出力名 -> 元の part
POGO_WORLD = ["w_hinge_L", "w_hinge_R", "w_wedge_L", "w_wedge_R"]  # 組立表示のポゴピン版 (build/*_pogo.stl)
POGO_PARTS = {"mod_pogo_R": "mod_R", "mod_pogo_L": "mod_L"}
# 基板版 (sw_type="pcb"): 基板ホルダ (モジュール) と底のふた。ウェッジは共通
PCB_PARTS = {"mod_pcb_R": "mod_R", "mod_pcb_L": "mod_L", "pcb_cover": "pcb_cover"}
# 基板 直付け版 (pb_direct=true): ウェッジに基板のくぼみがある (モジュールは無い)
PCB_DIRECT_PARTS = {"wedge_L_pcb": "wedge_L", "wedge_R_pcb": "wedge_R", "coupon_pcb": "coupon_mod"}
JLC_PARTS = ["wedge_L", "wedge_R", "coupon_mod"]  # 共通のウェッジの JLC3DP 用
FLEX_WORLD = ["w_flex_L", "w_flex_R"]  # 基板版のフレキ基板 (組立表示)
WORLD_PARTS = ["w_hinge_L", "w_hinge_R", "w_case_L", "w_case_R", "w_wedge_L", "w_wedge_R", "w_rest_L", "w_rest_R"]


def export(part: str, out: pathlib.Path, sw_type: str = "switch", jlc3dp: bool = False, direct: bool = False) -> None:
    subprocess.run(
        ["openscad", "-D", f'part="{part}"', "-D", f'sw_type="{sw_type}"', "-D", f"jlc3dp={'true' if jlc3dp else 'false'}", "-D", f"pb_direct={'true' if direct else 'false'}", "--export-format", "binstl",
         "-o", str(out), "lap_kit.scad"],
        cwd=HERE, check=True, capture_output=True)
    print("  ", out.relative_to(HERE))


def main() -> None:
    BUILD.mkdir(exist_ok=True)
    if "--stl" in sys.argv:
        for p in PRINT_PARTS:
            export(p, HERE / "stl" / f"{p}.stl")
        for name, p in SW_PARTS.items():
            export(p, HERE / "stl" / f"{name}.stl")
        for name, p in POGO_PARTS.items():
            export(p, HERE / "stl" / f"{name}.stl", "pogo")
        for name, p in PCB_PARTS.items():
            export(p, HERE / "stl" / f"{name}.stl", "pcb")
            export(p, HERE / "stl" / f"{name}_jlc3dp.stl", "pcb", True)   # JLC3DP に出す版 (穴とすきまを広げる)
        for name, p in PCB_DIRECT_PARTS.items():
            export(p, HERE / "stl" / f"{name}.stl", "pcb", False, True)
            export(p, HERE / "stl" / f"{name}_jlc3dp.stl", "pcb", True, True)
        for p in JLC_PARTS:
            export(p, HERE / "stl" / f"{p}_jlc3dp.stl", "switch", True)
    for p in WORLD_PARTS:
        export(p, BUILD / f"{p}.stl")
    for p in POGO_WORLD:
        export(p, BUILD / f"{p}_pogo.stl", "pogo")
    for p in POGO_WORLD:
        export(p, BUILD / f"{p}_pcb.stl", "pcb")
    for p in FLEX_WORLD:
        export(p, BUILD / f"{p}.stl", "pcb")
    data = {}
    for p in WORLD_PARTS + [f"{p}_pogo" for p in POGO_WORLD] + [f"{p}_pcb" for p in POGO_WORLD] + FLEX_WORLD:
        data[p] = base64.b64encode((BUILD / f"{p}.stl").read_bytes()).decode()
    for p in PRINT_PARTS + list(SW_PARTS) + list(POGO_PARTS) + list(PCB_PARTS) + list(PCB_DIRECT_PARTS):
        src = HERE / "stl" / f"{p}.stl"
        data[p] = base64.b64encode(src.read_bytes()).decode()
    # 基板版の基板の絵 (pcb/gen_pcb.py が書き出した 3D レンダリング)
    pcb = {}
    for n in ("lapkit_R", "lapkit_L", "lapkit_flex"):
        for side in ("top", "bottom"):
            f = HERE / "pcb" / "out" / n / f"{n}_{side}.png"
            if f.exists():
                pcb[f"{n}_{side}"] = "data:image/png;base64," + base64.b64encode(f.read_bytes()).decode()
    html = (HERE / "preview_template.html").read_text().replace("__PCB__", json.dumps(pcb))
    out = BUILD / "lap-kit-preview.html"
    out.write_text(html.replace("__DATA__", json.dumps(data)))
    print("  ", out.relative_to(HERE))


if __name__ == "__main__":
    main()
