"""theme.py DARKLY_THEME OUT_THEME OUT_COLORS : color scheme plus Plasma panel, popup and highlight shapes."""
import json, os, shutil, sys
src, out, colors = sys.argv[1:4]
S0, S1, S2, S3, TX, DM, AC, ON = "1f2022", "28292c", "333538", "414347", "e9e9eb", "afb0b4", "afc1d2", "202124"
rgb = lambda h: ",".join(str(int(h[i:i+2], 16)) for i in (0, 2, 4))
def group(bg, alt, fg=TX, dim=DM, link=AC):
    return "\n".join(f"{k}={rgb(v)}" for k, v in dict(BackgroundAlternate=alt, BackgroundNormal=bg, DecorationFocus=AC, DecorationHover=AC, ForegroundActive=fg, ForegroundInactive=dim,
        ForegroundLink=link, ForegroundNegative="e6a5a1" if fg == TX else "7a2f2c", ForegroundNeutral="dcc49a" if fg == TX else "5f4a1c", ForegroundNormal=fg, ForegroundPositive="b3c9ab" if fg == TX else "2f4a2a", ForegroundVisited=dim).items())
G = [("Button", S2, S3), ("Complementary", S0, S1), ("Header", S0, S0), ("Header][Inactive", S0, S0), ("Tooltip", S2, S3), ("View", S1, "2c2d30"), ("Window", S0, S1)]
t = "[ColorEffects:Disabled]\nColor=56,56,56\nColorAmount=0\nColorEffect=0\nContrastAmount=0.65\nContrastEffect=1\nIntensityAmount=0.1\nIntensityEffect=2\n\n[ColorEffects:Inactive]\nEnable=false\n\n"
t += "".join(f"[Colors:{n}]\n{group(b, a)}\n\n" for n, b, a in G) + f"[Colors:Selection]\n{group(AC, '9fb1c2', ON, '3f444a', ON)}\n\n"
t += f"[General]\nColorScheme=NoirMaterial\nName=Noir Material\nAccentColor={rgb(AC)}\nshadeSortColumn=true\n\n[KDE]\ncontrast=2\n\n[WM]\n" + "\n".join(f"{k}={rgb(v)}" for k, v in dict(activeBackground=S0, activeBlend=TX, activeForeground=TX, inactiveBackground=S0, inactiveBlend=DM, inactiveForeground=DM).items()) + "\n"
open(colors, "w").write(t)

if os.path.isdir(out): shutil.rmtree(out)
shutil.copytree(src, out)
m = json.load(open(out + "/metadata.json")); m["KPlugin"].update(Id="noir", Name="Noir Material", Description="Tonal rounded panels, based on Darkly"); json.dump(m, open(out + "/metadata.json", "w"), indent=2)
class Svg:
    def __init__(s): s.b, s.y = [], 0
    def frame(s, pre, r, fill, op=1, mask=False, margin=None):
        """nine pieces: r is the corner radius"""
        e, y, q, L = (pre + "-" if pre else ""), s.y, r, 32; X = [0, q, q + L, 2 * q + L]
        R = lambda i, x, yy, w, h: s.b.append(f'<rect id="{i}" x="{x}" y="{yy}" width="{w}" height="{h}" fill="{fill}" fill-opacity="{op}"/>')
        D = lambda i, d: s.b.append(f'<path id="{i}" d="{d}" fill="{fill}" fill-opacity="{op}"/>')
        for e2 in [e] + (["mask-"] if mask else []):
            y = s.y
            D(e2 + "topleft", f"M0 {y+q}A{q} {q} 0 0 1 {q} {y}V{y+q}Z"); R(e2 + "top", X[1], y, L, q); D(e2 + "topright", f"M{X[2]} {y}A{q} {q} 0 0 1 {X[3]} {y+q}H{X[2]}Z")
            R(e2 + "left", 0, y + q, q, L); R(e2 + "center", q, y + q, L, L); R(e2 + "right", X[2], y + q, q, L)
            b = y + q + L
            D(e2 + "bottomleft", f"M0 {b}H{q}V{b+q}A{q} {q} 0 0 1 0 {b}Z"); R(e2 + "bottom", X[1], b, L, q); D(e2 + "bottomright", f"M{X[2]} {b}H{X[3]}A{q} {q} 0 0 1 {X[2]} {b+q}Z")
            s.y += 2 * q + L + 4
        if margin is not None: s.margins(e, *margin)
    def margins(s, e, h, v):
        for side, w, hh in (("top", 8, v), ("bottom", 8, v), ("left", h, 8), ("right", h, 8)): s.b.append(f'<rect id="{e}hint-{side}-margin" x="200" y="{s.y}" width="{w}" height="{hh}" fill="#f0f"/>'); s.y += 12 + v
    def ring(s, pre, r, col, t=2, op=1):
        """a round outline in nine pieces; the clear squares keep every piece at its full size"""
        q, L, e = r, 32, pre + "-"; h = t / 2
        def P(i, x, y, w, hh, d): s.b.append(f'<g id="{e}{i}"><rect x="{x}" y="{y}" width="{w}" height="{hh}" fill="#000" fill-opacity="0"/><path d="{d}" fill="{col}" fill-opacity="{op}"/></g>')
        y, a, b = s.y, q + L, s.y + q + L; k = q - t
        P("topleft", 0, y, q, q, f"M0 {y+q}A{q} {q} 0 0 1 {q} {y}V{y+t}A{k} {k} 0 0 0 {t} {y+q}Z"); P("topright", a, y, q, q, f"M{a} {y}A{q} {q} 0 0 1 {a+q} {y+q}H{a+k}A{k} {k} 0 0 0 {a} {y+t}Z")
        P("bottomleft", 0, b, q, q, f"M0 {b}A{q} {q} 0 0 0 {q} {b+q}V{b+k}A{k} {k} 0 0 1 {t} {b}Z"); P("bottomright", a, b, q, q, f"M{a} {b+q}A{q} {q} 0 0 0 {a+q} {b}H{a+k}A{k} {k} 0 0 1 {a} {b+k}Z")
        P("top", q, y, L, q, f"M{q} {y}h{L}v{t}h-{L}Z"); P("bottom", q, b, L, q, f"M{q} {b+k}h{L}v{t}h-{L}Z"); P("left", 0, y+q, q, L, f"M0 {y+q}h{t}v{L}h-{t}Z"); P("right", a, y+q, q, L, f"M{a+k} {y+q}h{t}v{L}h-{t}Z")
        s.b.append(f'<rect id="{e}center" x="{q}" y="{y+q}" width="{L}" height="{L}" fill="#000" fill-opacity="0"/>'); s.y += 2 * q + L + 4; s.margins(e, 1, 1)
    def dot(s, pre, w, h, col, op=1, half=40, gap=2):
        """a small pill at the bottom centre: each bottom corner carries one half, so it never stretches"""
        e, q, L, y, r = pre + "-", half, 32, s.y, h / 2; H = 12; x = w / 2 - 1; u = min(x, r); dy = (r * r - (r - u) ** 2) ** .5  # the middle piece adds about 2 px
        clear = lambda i, X, Y, W, hh, extra="": s.b.append(f'<g id="{e}{i}"><rect x="{X}" y="{Y}" width="{W}" height="{hh}" fill="#000" fill-opacity="0"/>{extra}</g>')
        shape = lambda d: f'<path d="{d}" fill="{col}" fill-opacity="{op}"/>'
        b = y + H + L; t = b + H - gap - h; c = t + r
        clear("topleft", 0, y, q, H); clear("top", q, y, L, H); clear("topright", q + L, y, q, H)
        clear("left", 0, y + H, q, L); clear("center", q, y + H, L, L); clear("right", q + L, y + H, q, L)
        clear("bottomleft", 0, b, q, H, shape(f"M{q} {c-dy}H{q-x+u}A{r} {r} 0 0 0 {q-x+u} {c+dy}H{q}Z"))
        clear("bottom", q, b, L, H, shape(f"M{q} {t}h{L}v{h}h-{L}Z"))
        clear("bottomright", q + L, b, q, H, shape(f"M{q+L} {c-dy}H{q+L+x-u}A{r} {r} 0 0 1 {q+L+x-u} {c+dy}H{q+L}Z"))
        s.y = b + H + 4
    def merge(s, f, prefixes):
        """puts these shapes into an existing file in place of its own"""
        import re
        p = f"{out}/{f}"; x = open(p).read(); pat = "|".join(prefixes)
        x = re.sub(rf'(\sid=")((?:{pat})-(?:top|bottom|left|right|topleft|topright|bottomleft|bottomright|center|hint-[a-z-]+)")', r'\1old-\2', x)
        i = x.rindex("</svg>"); open(p, "w").write(x[:i] + '<g transform="translate(0,4000)">' + "".join(s.b) + "</g>" + x[i:])
    def tag(s, i): s.b.append(f'<rect id="{i}" x="230" y="{s.y}" width="4" height="4" fill="#f0f"/>'); s.y += 8
    def save(s, f):
        p = f"{out}/{f}"; open(p, "w").write(f'<svg xmlns="http://www.w3.org/2000/svg" width="260" height="{s.y+4}" viewBox="0 0 260 {s.y+4}">' + "".join(s.b) + "</svg>")
bar = "#242528"
v = Svg(); v.frame("", 18, bar, mask=True, margin=(6, 2)); v.margins("thick-", 8, 2)
v.frame("south", 36, bar, margin=(6, 2)); v.frame("south-mask", 36, bar); v.save("widgets/panel-background.svg")   # the dock gets fully round ends
v = Svg(); v.frame("", 24, "#303236", mask=True, margin=(12, 12)); v.save("dialogs/background.svg")
v = Svg(); v.frame("", 14, "#333538", mask=True, margin=(10, 8)); v.save("widgets/tooltip.svg")
v = Svg(); v.frame("", 28, "#28292c", mask=True, margin=(12, 12)); v.save("widgets/background.svg")
v = Svg()
for n, op in (("normal", 0), ("hover", .09), ("selected", .14), ("selected+hover", .18)): v.frame(n, 12, "#e9e9eb", op)
v.save("widgets/viewitem.svg")
v = Svg()   # dock: a dot under the icon shows what is running, a wider accent pill what is in front
for n, w, c in (("normal", 6, "#afb0b4"), ("minimized", 6, "#6b6e74"), ("focus", 18, "#afc1d2"), ("attention", 6, "#e6a5a1")):
    v.dot(n, w, 6, c); v.dot(n + "-hover", w + 4, 6, "#e9e9eb" if n in ("normal", "minimized") else c)
v.dot("hover", 6, 6, "#000", 0); v.frame("progress", 34, "#afc1d2", .5)
for side, w, h in (("top", 8, 2), ("bottom", 8, 9), ("left", 3, 8), ("right", 3, 8)): v.b.append(f'<rect id="normal-hint-{side}-margin" x="200" y="{v.y}" width="{w}" height="{h}" fill="#f0f"/>'); v.y += 14
v.save("widgets/tasks.svg")
# the highlight behind an open bar item: a soft grey pill in place of Darkly's accent block
v = Svg()
for n in ("north", "south", "west", "east"): v.frame(n + "-active-tab", 13, "#414347")
v.margins("north-active-tab-", 4, 4); v.save("widgets/tabbar.svg")
# pill shaped text boxes and buttons
v = Svg(); v.frame("base", 17, "#333538", margin=(14, 8)); v.ring("hover", 17, "#6b6e74"); v.ring("focus", 17, "#afc1d2"); v.ring("focusframe", 17, "#afc1d2"); v.merge("widgets/lineedit.svg", ["base", "hover", "focus", "focusframe"])
v = Svg(); v.frame("normal", 15, "#565a61", margin=(12, 7)); v.frame("pressed", 15, "#6b7884", margin=(12, 7)); v.ring("hover", 15, "#8a8d93"); v.ring("focus", 15, "#afc1d2"); v.merge("widgets/button.svg", ["normal", "pressed", "hover", "focus"])
print("theme ok")
