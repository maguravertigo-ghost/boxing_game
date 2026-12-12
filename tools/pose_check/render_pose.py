"""Офлайн-рендер позы боксёра из дампа спрайтов (tests/dump_sprites.gd -> /tmp/sprites_<pose>.json).
PIL: каждая текстура натягивается на мировой квад (аффинно), координаты игры -> экран.
usage: python3 tools/pose_check/render_pose.py base block release
"""
import json, sys, os
from PIL import Image

ASSETS = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..")) + "/"

def render(pose, out_path=None):
    data = json.load(open(f"/tmp/sprites_{pose}.json"))
    W, H = 560, 600
    img = Image.new("RGBA", (W, H), (246, 246, 242, 255))
    def px(p):
        return (p[0] - 40.0, p[1] + 500.0)
    for item in data:
        full = os.path.join(ASSETS, item["path"].replace("res://", ""))
        if not os.path.exists(full):
            continue
        tex = Image.open(full).convert("RGBA")
        w, h = tex.size
        q = [px(c) for c in item["quad"]]
        (x0, y0), (x1, y1), (x3, y3) = q[0], q[1], q[3]
        e1 = (x1 - x0, y1 - y0)
        e2 = (x3 - x0, y3 - y0)
        det = e1[0] * e2[1] - e1[1] * e2[0]
        if abs(det) < 1e-9:
            continue
        inv = ((e2[1] / det, -e2[0] / det), (-e1[1] / det, e1[0] / det))
        a, b = w * inv[0][0], w * inv[0][1]
        d, e = h * inv[1][0], h * inv[1][1]
        c, f = -(a * x0 + b * y0), -(d * x0 + e * y0)
        layer = tex.transform((W, H), Image.AFFINE, (a, b, c, d, e, f), resample=Image.BICUBIC)
        img = Image.alpha_composite(img, layer)
    out_path = out_path or f"/tmp/pose_{pose}.png"
    img.convert("RGB").save(out_path)
    print("saved", out_path)

for p in sys.argv[1:]:
    render(p)
