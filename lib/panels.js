// Top bar and dock. Replaces the current panels (they are in the backup).
var old = panels();
var bar = new Panel;
bar.location = "top"; bar.height = 38; bar.floating = false; bar.hiding = "none"; bar.opacity = "opaque"; bar.lengthMode = "fill";
var menu = bar.addWidget("org.kde.plasma.kickoff");
menu.currentConfigGroup = ["General"]; menu.writeConfig("icon", "noir-launcher");
bar.addWidget("local.noir.activeapp");
bar.addWidget("org.kde.plasma.panelspacer");
bar.addWidget("local.noir.barmusic");   // centered between two spacers
bar.addWidget("org.kde.plasma.panelspacer");
var tray = bar.addWidget("org.kde.plasma.systemtray");
tray.currentConfigGroup = ["General"]; tray.writeConfig("hiddenItems", ["org.kde.plasma.mediacontroller"]);   // the bar has its own player
bar.addWidget("local.noir.peek");
bar.addWidget("local.noir.barclock");
var dock = new Panel;
dock.location = "bottom"; dock.height = 76; dock.floating = true; dock.lengthMode = "fit"; dock.alignment = "center"; dock.opacity = "opaque"; dock.hiding = "dodgewindows";
var tasks = dock.addWidget("org.kde.plasma.icontasks");
tasks.currentConfigGroup = ["General"];
tasks.writeConfig("launchers", @LAUNCHERS@);
tasks.writeConfig("iconSpacing", 1); tasks.writeConfig("indicateAudioStreams", false);
old.forEach(function (p) { p.remove(); });
var d = desktops()[0];
["clock", "weather", "battery", "stats", "music"].forEach(function (n) { d.widgets("local.noir." + n).forEach(function (w) { w.remove(); }); });
