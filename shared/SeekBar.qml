import QtQuick
import "Palette.js" as P
Item {
    id: seek
    property var time                  // a PlayTime
    property bool stamps: true
    readonly property bool can: time && time.player ? time.player.canSeek && time.length > 0 : false
    property real drag: -1
    readonly property real at: drag >= 0 ? drag : time && time.length > 0 && time.known ? Math.max(0, Math.min(1, time.position / time.length)) : 0
    height: 22
    function clock(us) { const s = Math.max(0, Math.floor(us / 1000000)), m = Math.floor(s / 60), h = Math.floor(m / 60), p = n => String(n).padStart(2, "0"); return h ? h + ":" + p(m % 60) + ":" + p(s % 60) : m + ":" + p(s % 60) }
    Meter { anchors.verticalCenter: parent.verticalCenter; width: parent.width; height: 8; value: seek.at; glide: seek.drag >= 0 ? 0 : 300 }
    Rectangle { visible: seek.can; width: 5; height: 20; radius: 2.5; color: P.accent; anchors.verticalCenter: parent.verticalCenter; x: seek.at * (parent.width - width) }
    MouseArea {
        anchors.fill: parent; enabled: seek.can; cursorShape: Qt.PointingHandCursor; preventStealing: true
        function f(x) { return Math.max(0, Math.min(1, x / width)) }
        onPressed: e => seek.drag = f(e.x)
        onPositionChanged: e => { if (pressed) seek.drag = f(e.x) }
        onReleased: { seek.time.seek(seek.drag * seek.time.length); seek.drag = -1 }
        onCanceled: seek.drag = -1
    }
    Label { visible: seek.stamps; anchors { left: parent.left; top: parent.bottom } text: seek.drag >= 0 || (seek.time && seek.time.known) ? seek.clock(seek.at * seek.time.length) : "–:––"; font.pixelSize: 12; color: P.dim }
    Label { visible: seek.stamps; anchors { right: parent.right; top: parent.bottom } text: seek.time ? seek.clock(seek.time.length) : ""; font.pixelSize: 12; color: P.dim }
}
