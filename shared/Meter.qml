import QtQuick
import "Palette.js" as P
Rectangle {
    id: m
    property real value: 0   // 0 to 1
    property color tint: P.accent
    property int glide: 600
    height: 14; radius: height / 2; color: P.higher; antialiasing: true
    Rectangle {
        height: parent.height; radius: parent.radius; color: m.tint; antialiasing: true; visible: m.value > 0
        width: Math.max(height, m.width * Math.min(1, m.value))
        Behavior on width { NumberAnimation { duration: m.glide; easing.type: Easing.OutCubic } }
    }
}
