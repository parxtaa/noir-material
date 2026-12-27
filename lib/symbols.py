"""symbols.py list | symbols.py build SVG_DIR ICON_THEME : filled Material Symbols (Google, Apache 2.0) under KDE's icon names."""
import os, re, shutil, sys
B = "/usr/share/icons/breeze-dark"
A = {}   # used at every size
def m(sym, *names):
    for n in names: A[n] = sym
WIFI = {"0": "signal_wifi_0_bar", "20": "network_wifi_1_bar", "40": "network_wifi_2_bar", "60": "network_wifi_3_bar", "80": "network_wifi_3_bar", "100": "signal_wifi_4_bar"}
for p, s in WIFI.items():
    m(s, f"network-wireless-{p}", f"network-wireless-connected-{p if p != '0' else '00'}"); m("signal_wifi_4_bar_lock" if p == "100" else s, f"network-wireless-{p}-locked"); m("signal_wifi_bad", f"network-wireless-{p}-limited")
m("network_wifi_1_bar", "network-wireless-connected-25", "network-wireless-signal-weak"); m("network_wifi_2_bar", "network-wireless-connected-50", "network-wireless-signal-ok"); m("network_wifi_3_bar", "network-wireless-connected-75", "network-wireless-signal-good")
m("signal_wifi_4_bar", "network-wireless", "network-wireless-on", "network-wireless-signal-excellent"); m("signal_wifi_0_bar", "network-wireless-available", "network-wireless-acquiring", "network-wireless-signal-none")
m("signal_wifi_off", "network-wireless-off", "network-wireless-disconnected", "network-unavailable", "network-offline"); m("signal_wifi_bad", "network-limited")
m("wifi_tethering", "network-wireless-hotspot"); m("lan", "network-wired", "network-wired-activated", "network-wired-available", "network-wired-activated-locked", "network-wired-activated-limited"); m("link_off", "network-wired-disconnected", "network-wired-unavailable")
m("vpn_key", "network-vpn"); m("airplanemode_active", "network-flightmode-on"); m("airplanemode_inactive", "network-flightmode-off"); m("link", "network-connect"); m("link_off", "network-disconnect")
for p, s in {"0": "0", "20": "1", "40": "2", "60": "3", "80": "3", "100": "4"}.items(): m(f"signal_cellular_{s}_bar", f"network-mobile-{p}")
m("bluetooth", "network-bluetooth", "network-wireless-bluetooth", "preferences-system-bluetooth"); m("bluetooth_connected", "network-bluetooth-activated", "network-bluetooth-activated-locked"); m("bluetooth_disabled", "network-bluetooth-inactive")
m("volume_up", "audio-volume-high", "audio-volume-high-warning", "audio-volume-high-danger", "audio-volume", "player-volume", "audio-on", "audio-ready"); m("volume_down", "audio-volume-medium"); m("volume_mute", "audio-volume-low"); m("volume_off", "audio-volume-muted", "player-volume-muted", "audio-off")
m("mic", "microphone-sensitivity-high", "microphone-sensitivity-medium", "microphone-sensitivity-low", "mic-on", "mic-ready", "audio-input-microphone"); m("mic_off", "microphone-sensitivity-muted", "mic-off")
m("speaker", "audio-speakers", "audio-card"); m("headphones", "audio-headphones", "audio-headphones-bluetooth"); m("headset_mic", "audio-headset", "audio-headset-bluetooth")
m("light_mode", "brightness-high", "video-display-brightness", "high-brightness"); m("brightness_5", "brightness-low", "low-brightness"); m("backlight_high", "input-keyboard-brightness")
m("nightlight", "redshift-status-on"); m("wb_sunny", "redshift-status-day"); m("nights_stay", "redshift-status-off")
CH = {0: "battery_charging_20", 10: "battery_charging_20", 20: "battery_charging_20", 30: "battery_charging_30", 40: "battery_charging_50", 50: "battery_charging_50", 60: "battery_charging_60", 70: "battery_charging_80", 80: "battery_charging_80", 90: "battery_charging_90", 100: "battery_charging_full"}
BT = {0: "battery_0_bar", 10: "battery_1_bar", 20: "battery_1_bar", 30: "battery_2_bar", 40: "battery_3_bar", 50: "battery_3_bar", 60: "battery_4_bar", 70: "battery_5_bar", 80: "battery_5_bar", 90: "battery_6_bar", 100: "battery_full"}
for p in BT:
    for q in ("", "-profile-balanced", "-profile-performance", "-profile-powersave"): m(BT[p], f"battery-{p:03}{q}"); m(CH[p], f"battery-{p:03}-charging{q}")
for w, p in (("empty", 0), ("caution", 10), ("low", 20), ("good", 60), ("full", 100)): m(BT[p], f"battery-{w}"); m(CH[p], f"battery-{w}-charging")
m("battery_unknown", "battery-missing"); m("energy_savings_leaf", "battery-profile-powersave"); m("balance", "battery-profile-balanced"); m("speed", "battery-profile-performance")
m("notifications", "notifications", "notification-inactive", "notification-empty", "notification-progress-inactive"); m("notifications_active", "notification-active", "notification-progress-active"); m("notifications_off", "notifications-disabled", "notification-disabled")
m("content_paste", "edit-paste"); m("assignment", "klipper", "klipper-symbolic"); m("cast", "org.kde.xwaylandvideobridge", "xwaylandvideobridge"); m("devices", "kdeconnect", "kdeconnect-tray"); m("screenshot_monitor", "osd-duplicate"); m("tv_displays", "video-television", "preferences-desktop-display-randr")
m("system_update_alt", "update-low", "update-medium", "update-high"); m("check_circle", "update-none", "state-ok"); m("print", "printer"); m("keyboard", "input-keyboard", "keyboard-layout", "input-keyboard-virtual-on"); m("usb", "drive-removable-media-usb", "device-notifier"); m("lock", "plasmavault", "object-locked", "system-lock-screen"); m("photo_camera", "camera-on", "camera-ready", "camera-web")
for d, s in (("up", "keyboard_arrow_up"), ("down", "keyboard_arrow_down"), ("left", "keyboard_arrow_left"), ("right", "keyboard_arrow_right")): m(s, f"arrow-{d}")
m("keyboard_arrow_up", "go-up"); m("keyboard_arrow_down", "go-down"); m("arrow_back", "go-previous"); m("arrow_forward", "go-next")
m("play_arrow", "media-playback-start", "media-playback-playing"); m("pause", "media-playback-pause", "media-playback-paused"); m("stop", "media-playback-stop", "media-playback-stopped"); m("skip_previous", "media-skip-backward"); m("skip_next", "media-skip-forward")
m("power_settings_new", "system-shutdown"); m("restart_alt", "system-reboot"); m("bedtime", "system-suspend"); m("mode_standby", "system-suspend-hibernate"); m("logout", "system-log-out"); m("switch_account", "system-switch-user", "system-users")
m("search", "system-search", "search", "edit-find"); m("tune", "configure", "settings-configure"); m("menu", "application-menu"); m("close", "window-close", "dialog-close"); m("keep", "window-pin"); m("info", "help-about", "dialog-information")
m("add", "list-add"); m("remove", "list-remove"); m("edit", "document-edit", "edit-rename"); m("content_copy", "edit-copy"); m("content_cut", "edit-cut"); m("refresh", "view-refresh"); m("grid_view", "view-list-icons"); m("view_list", "view-list-details", "view-list-text"); m("vertical_split", "view-split-left-right", "view-right-new"); m("create_new_folder", "folder-new"); m("open_in_new", "document-open-folder")
C = {}   # launcher categories
for n, s in dict(development="code", education="school", graphics="palette", internet="public", multimedia="perm_media", office="business_center", system="memory", utilities="home_repair_service", other="category", games="sports_esports", science="science", all="apps").items(): C["applications-" + n] = s
C.update({"applications-all": "apps", "view-app-grid": "apps", "bookmarks": "star", "favorite": "star", "compass": "explore", "system-help": "help", "help-contents": "help", "help-browser": "help"})
A.update(C)
S = {"user-home": "home", "user-desktop": "desktop_windows", "folder": "folder", "folder-documents": "description", "folder-download": "download", "folder-downloads": "download", "folder-music": "music_note", "folder-pictures": "image", "folder-videos": "movie", "folder-publicshare": "group", "folder-templates": "draft", "folder-network": "hub", "network-workgroup": "hub", "user-trash": "delete", "user-trash-full": "delete", "document-open-recent": "schedule", "drive-harddisk": "hard_drive", "drive-harddisk-root": "hard_drive", "drive-partition": "hard_drive", "folder-remote": "lan"}   # small only; big folders stay blue folders
if sys.argv[1] == "list": print("\n".join(sorted(set(A.values()) | set(S.values())))); sys.exit()
src, out = sys.argv[2:4]; miss = set()
def write(d, n, s):
    p = f"{src}/{s}.svg"
    t = open(p).read() if os.path.exists(p) else ""
    if "<path" not in t: miss.add(s); return
    paths = "".join(f'<path class="ColorScheme-Text" fill="currentColor" d="{x}"/>' for x in re.findall(r'\bd="([^"]+)"', t))
    g = f'<svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24"><defs><style type="text/css" id="current-color-scheme">.ColorScheme-Text{{color:#e9e9eb;}}</style></defs><g transform="scale(.025) translate(0 960)">{paths}</g></svg>'
    for v in (n, n + "-symbolic") if not n.endswith("-symbolic") else (n,): 
        f = f"{out}/{d}/{v}.svg"; os.path.lexists(f) and os.remove(f); open(f, "w").write(g)
os.makedirs(out + "/symbols/scalable", exist_ok=True); os.makedirs(out + "/symbols/small", exist_ok=True); os.makedirs(out + "/places/scalable", exist_ok=True)
for n, s in A.items():
    write("symbols/scalable", n, s)
    for v in (n, n + "-symbolic"):   # a circled app icon with the same name would win otherwise
        f = f"{out}/apps/scalable/{v}.svg"; os.path.lexists(f) and os.remove(f)
for n, s in S.items():
    write("symbols/small", n, s)
    big = next((f for f in (f"{B}/places/64/{n}.svg", f"{B}/devices/64/{n}.svg", f"{B}/mimetypes/64/{n}.svg", f"{B}/actions/32/{n}.svg", f"{B}/actions/22/{n}.svg") if os.path.exists(f)), None)
    if big and not os.path.exists(f"{out}/places/scalable/{n}.svg"): shutil.copy(big, f"{out}/places/scalable/{n}.svg")
p = out + "/index.theme"; t = open(p).read()
if "symbols/" not in t:
    t = t.replace("Directories=", "Directories=symbols/scalable,symbols/small,")
    t += "\n[symbols/scalable]\nContext=Status\nSize=24\nMinSize=8\nMaxSize=512\nType=Scalable\n\n[symbols/small]\nContext=Places\nSize=22\nMinSize=8\nMaxSize=31\nType=Scalable\n"; open(p, "w").write(t)
print(len(A) + len(S), "names,", "missing:", sorted(miss))
