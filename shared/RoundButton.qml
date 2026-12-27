import QtQuick
import "Palette.js" as P
Rectangle {
    id: btn
    property string glyph
    property bool filled: false
    signal clicked()
    width: 52; height: 52; radius: filled ? 24 : height / 2; antialiasing: true
    color: filled ? (area.containsMouse ? Qt.lighter(P.accent, 1.08) : P.accent) : area.containsMouse ? "#54575c" : P.higher
    opacity: enabled ? 1 : 0.4
    scale: area.pressed ? 0.92 : 1
    Behavior on color { ColorAnimation { duration: 150 } }
    Behavior on scale { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
    Accessible.role: Accessible.Button; Accessible.name: glyph
    Glyph { anchors.centerIn: parent; width: 26; height: 26; name: btn.glyph; tint: btn.filled ? P.onAccent : P.text }
    MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: btn.clicked() }
}
