#!/usr/bin/env bash
# shot.sh OUT.png : screenshot of the bare desktop. Minimizes windows for a moment, then restores them.
run() { local f n; f="$(mktemp --suffix=.js)"; n="noirshot$RANDOM"; echo "$1" > "$f"; local id; id=$(qdbus-qt6 org.kde.KWin /Scripting org.kde.kwin.Scripting.loadScript "$f" "$n"); qdbus-qt6 org.kde.KWin "/Scripting/Script$id" org.kde.kwin.Script.run; sleep .2; qdbus-qt6 org.kde.KWin /Scripting org.kde.kwin.Scripting.unloadScript "$n" >/dev/null; }
L='workspace.windowList().filter(w => w.normalWindow && w.minimizable)'
run "for (const w of $L) if (!w.minimized) { w.minimized = true; w.noir = 1; w.skipSwitcher = true }"
sleep 1; spectacle -b -n -f -o "$1"; sleep 1
run "for (const w of $L) if (w.skipSwitcher) { w.skipSwitcher = false; w.minimized = false }"
