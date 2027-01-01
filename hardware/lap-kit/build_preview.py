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
PRINT_PARTS = ["wedge_L", "wedge_R", "coupon_L", "coupon_R", "coupon_pcb", "pcb_cover"]
JLC_PARTS = ["wedge_L", "wedge_R", "coupon_pcb", "pcb_cover"]  # JLC3DP に出す版 (穴とすきまを広げる) も書き出す
SW_PARTS = ["wedge_L", "wedge_R", "coupon_pcb"]  # 開閉検出のスイッチ版 (sw_type = "switch")。*_sw.stl と *_sw_jlc3dp.stl
WORLD_PARTS = ["w_hinge_L", "w_hinge_R", "w_case_L", "w_case_R", "w_wedge_L", "w_wedge_R", "w_rest_L", "w_rest_R",
               "w_flex_L", "w_flex_R"]
SW_WORLD_PARTS = ["w_hinge_L", "w_hinge_R", "w_wedge_L", "w_wedge_R"]  # スイッチ版で形が変わるもの (プレビューの切り替え用)


def export(part: str, out: pathlib.Path, jlc3dp: bool = False, sw_type: str = "pogo") -> None:
    subprocess.run(
        ["openscad", "-D", f'part="{part}"', "-D", f"jlc3dp={'true' if jlc3dp else 'false'}", "-D", f'sw_type="{sw_type}"',
         "--export-format", "binstl",
         "-o", str(out), "lap_kit.scad"],
        cwd=HERE, check=True, capture_output=True)
    print("  ", out.relative_to(HERE))


def main() -> None:
    BUILD.mkdir(exist_ok=True)
    if "--stl" in sys.argv:
        for p in PRINT_PARTS:
            export(p, HERE / "stl" / f"{p}.stl")
        for p in JLC_PARTS:
            export(p, HERE / "stl" / f"{p}_jlc3dp.stl", True)
        for p in SW_PARTS:
            export(p, HERE / "stl" / f"{p}_sw.stl", False, "switch")
            export(p, HERE / "stl" / f"{p}_sw_jlc3dp.stl", True, "switch")
    for p in WORLD_PARTS:
        export(p, BUILD / f"{p}.stl")
    for p in SW_WORLD_PARTS:
        export(p, BUILD / f"{p}_sw.stl", False, "switch")
    data = {}
    for p in WORLD_PARTS:
        data[p] = base64.b64encode((BUILD / f"{p}.stl").read_bytes()).decode()
    for p in SW_WORLD_PARTS:
        data[f"{p}_sw"] = base64.b64encode((BUILD / f"{p}_sw.stl").read_bytes()).decode()
    for p in PRINT_PARTS + [f"{q}_sw" for q in SW_PARTS]:
        src = HERE / "stl" / f"{p}.stl"
        data[p] = base64.b64encode(src.read_bytes()).decode()
    # 開閉検出の基板の絵 (pcb/gen_pcb.py が書き出した 3D レンダリング)
    pcb = {}
    for n in ("lapkit_R", "lapkit_L", "lapkit_sw_R", "lapkit_sw_L", "lapkit_flex"):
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
