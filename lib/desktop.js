// Drawn for 1080p. Smaller screens get smaller cards, rounded to Plasma's 16 px grid exactly as shared/Card.qml does it.
var d = desktops()[0], k = Math.min(1, (screenGeometry(d.screen).height - 138) / 848);
function f(v) { return k < 1 ? Math.floor(v * k / 16) * 16 : v; }
var L = 64, G = 16, W = f(560), S = f(272), y1 = 48, y2 = y1 + f(208) + G, y3 = y2 + S + G, y4 = y3 + f(160) + G;
[["clock", L, y1, W, f(208)], ["weather", L, y2, S, S], ["battery", L + W - S, y2, S, S], ["stats", L, y3, W, f(160)], ["music", L, y4, W, f(160)]].forEach(function (w) {
    var a = d.addWidget("local.noir." + w[0], w[1], w[2], w[3], w[4]); print(w[0] + "=" + a.id + " ");
    if (w[0] === "weather" && place) { a.currentConfigGroup = ["General"]; a.writeConfig("city", place[0]); a.writeConfig("latitude", place[1]); a.writeConfig("longitude", place[2]); }
});
