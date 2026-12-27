"""icons.py YAMIS_DIR OUT_DIR : Android-style themed icons, each glyph in accent color on a grey circle."""
import os, re, shutil, sys
import xml.etree.ElementTree as E
src, out = sys.argv[1] + "/apps/scalable", sys.argv[2]; dst = out + "/apps/scalable"; os.makedirs(dst)
S = "http://www.w3.org/2000/svg"; E.register_namespace("", S); E.register_namespace("xlink", "http://www.w3.org/1999/xlink")
AC, BG = "#afc1d2", "#383a3e"
wrap = lambda inner, defs="": f'<svg xmlns="{S}" xmlns:xlink="http://www.w3.org/1999/xlink" width="64" height="64" viewBox="0 0 64 64">{defs}<circle cx="32" cy="32" r="31" fill="{BG}"/>{inner}</svg>'
P = {"files": '<path fill="%s" d="M16 24a5 5 0 0 1 5-5h7l4.500 4.500H43a5 5 0 0 1 5 5V41a5 5 0 0 1-5 5H21a5 5 0 0 1-5-5z"/>' % AC}
bad = 0
# names that are really buttons or status symbols keep KDE's plain line icons
B = "/usr/share/icons/breeze-dark"; plain = {f for g in ("actions", "status", "devices", "emblems", "places", "mimetypes") for _, _, fs in os.walk(f"{B}/{g}") for f in fs} - {"system-file-manager.svg"}
for n in sorted(os.listdir(src)):
    if n in plain: continue
    a, b = os.path.join(src, n), os.path.join(dst, n)
    if os.path.islink(a):
        t = os.readlink(a)
        if "/" not in t and os.path.exists(a): os.symlink(t, b)
        continue
    try:
        r = E.parse(a).getroot(); vb = r.get("viewBox")
        x, y, w, h = [float(v) for v in re.split(r"[ ,]+", vb.strip())] if vb else (0, 0, float(re.sub("[a-z]", "", r.get("width"))), float(re.sub("[a-z]", "", r.get("height"))))
        kids = []
        for c in list(r):
            if not c.tag.startswith("{" + S) or c.tag.split("}")[1] in ("metadata", "title", "desc"): continue
            for q in c.iter():
                for k in [k for k in q.attrib if k.startswith("{") and "xlink" not in k]: del q.attrib[k]
            for q in list(c.iter()):
                for g in [g for g in q if g.tag.endswith("}style") or not g.tag.startswith("{" + S)]: q.remove(g)
            kids.append(E.tostring(c, encoding="unicode"))
        inner = "".join(kids).replace("currentColor", AC); inner = re.sub(r' xmlns(:\w+)?="[^"]+"', "", inner)
        k = 36 / max(w, h)
        open(b, "w").write(wrap(f'<g color="{AC}" fill="{AC}" transform="translate({32-k*(x+w/2):.4f} {32-k*(y+h/2):.4f}) scale({k:.5f})">{inner}</g>'))
        E.parse(b)
    except Exception as e:
        bad += 1; os.path.exists(b) and os.remove(b); print("skipped", n, e)
for n in ("dolphin", "org.kde.dolphin", "system-file-manager"):
    p = f"{dst}/{n}.svg"
    if os.path.lexists(p): os.remove(p)
    open(p, "w").write(wrap(P["files"]))
dots = "".join(f'<circle cx="{x}" cy="{y}" r="6.500" fill="#e9e9eb"/>' for x in (20, 44) for y in (20, 44))
open(f"{dst}/noir-launcher.svg", "w").write(f'<svg xmlns="{S}" width="64" height="64" viewBox="0 0 64 64">{dots}</svg>')
os.makedirs(out + "/places/scalable")
for n in ("user-desktop", "folder-desktop"): shutil.copy(f"{B}/places/64/folder.svg", f"{out}/places/scalable/{n}.svg")
open(out + "/index.theme", "w").write("[Icon Theme]\nName=Noir Material\nComment=YAMIS glyphs by dirn (GPL-3.0) on tonal circles\nInherits=breeze-dark,hicolor\nFollowsColorScheme=true\nDirectories=apps/scalable,places/scalable\n\n[apps/scalable]\nContext=Applications\nSize=64\nMinSize=8\nMaxSize=512\nType=Scalable\n\n[places/scalable]\nContext=Places\nSize=64\nMinSize=32\nMaxSize=512\nType=Scalable\n")
print(len(os.listdir(dst)), "icons,", bad, "skipped")
