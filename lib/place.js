// Prints the weather city that is set now, as ["City",latitude,longitude].
var w = desktops().map(function (d) { return d.widgets("local.noir.weather"); }).reduce(function (a, b) { return a.concat(b); }, [])[0];
if (w) { w.currentConfigGroup = ["General"]; var c = String(w.readConfig("city", "")), la = Number(w.readConfig("latitude", "")), lo = Number(w.readConfig("longitude", "")); if (c && (la || lo)) print(JSON.stringify([c, la, lo])); }
