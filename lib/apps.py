"""apps.py vsix OUT : packs the VS Code theme. apps.py vscode FILE | vlc FILE : edits settings."""
import json, os, re, sys, zipfile
H = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); mode, f = sys.argv[1:3]
if mode == "vsix":
    ty = '<?xml version="1.0" encoding="utf-8"?><Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types"><Default Extension=".json" ContentType="application/json"/><Default Extension=".vsixmanifest" ContentType="text/xml"/></Types>'
    man = '<?xml version="1.0" encoding="utf-8"?><PackageManifest Version="2.0.0" xmlns="http://schemas.microsoft.com/developer/vsx-schema/2011"><Metadata><Identity Language="en-US" Id="noir-material" Version="1.0.0" Publisher="local"/><DisplayName>Noir Material</DisplayName><Description xml:space="preserve">Soft noir greys with mist blue</Description><Categories>Themes</Categories></Metadata><Installation><InstallationTarget Id="Microsoft.VisualStudio.Code"/></Installation><Dependencies/><Assets><Asset Type="Microsoft.VisualStudio.Code.Manifest" Path="extension/package.json" Addressable="true"/></Assets></PackageManifest>'
    with zipfile.ZipFile(f, "w", zipfile.ZIP_DEFLATED) as z:
        z.writestr("[Content_Types].xml", ty); z.writestr("extension.vsixmanifest", man)
        for n in ("package.json", "themes/noir.json"): z.write(f"{H}/apps/vscode/{n}", "extension/" + n)
elif mode == "vscode":
    t = open(f, encoding="utf-8").read() if os.path.exists(f) else ""
    try: cur = json.loads(t) if t.strip() else {}
    except ValueError: sys.exit("  VS Code: your settings file has comments, so it was left alone. Pick the theme with Ctrl+K Ctrl+T.")
    cur.update({"workbench.colorTheme": "Noir Material", "window.titleBarStyle": "custom"})
    os.makedirs(os.path.dirname(f), exist_ok=True); json.dump(cur, open(f, "w", encoding="utf-8"), indent=2, ensure_ascii=False)
elif mode == "vlc":   # hides the orange cone on the empty player
    s = open(f).read(); s = re.sub(r"(?m)^#?qt-bgcone=.*$", "qt-bgcone=0", s); open(f, "w").write(s)
