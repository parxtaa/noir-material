import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import "Palette.js" as P
PlasmoidItem {
    id: root
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: fullRepresentation
    property date now: new Date()
    Timer { interval: 1000; running: true; repeat: true; onTriggered: { const d = new Date(); if (d.getMinutes() !== root.now.getMinutes() || d.getDate() !== root.now.getDate() || Math.abs(d - root.now) > 60000) root.now = d } }
    fullRepresentation: Card {
        dw: 560; dh: 208
        Label {
            anchors { left: parent.left; leftMargin: 28; verticalCenter: parent.verticalCenter }
            text: Qt.formatTime(root.now, "h:mm AP").split(" ")[0]
            font.pixelSize: 116; font.weight: Font.Medium; font.letterSpacing: -3
        }
        Column {
            anchors { right: parent.right; rightMargin: 30; verticalCenter: parent.verticalCenter }
            spacing: 3
            Label { anchors.right: parent.right; text: root.now.getHours() < 12 ? "AM" : "PM"; color: P.accent; font.pixelSize: 24; font.weight: Font.DemiBold }
            Label { anchors.right: parent.right; text: Qt.formatDate(root.now, "dddd"); color: P.dim; font.pixelSize: 19 }
            Label { anchors.right: parent.right; text: Qt.formatDate(root.now, "d MMMM"); color: P.dim; font.pixelSize: 19 }
        }
    }
}
