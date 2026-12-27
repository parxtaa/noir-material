import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.kwindowsystem
import "Palette.js" as P

PlasmoidItem {
    id: root
    readonly property bool peeking: KWindowSystem.showingDesktop
    function toggle() { KWindowSystem.showingDesktop = !KWindowSystem.showingDesktop }
    Plasmoid.onActivated: toggle()
    toolTipMainText: peeking ? "Bring windows back" : "Peek at Desktop"
    toolTipSubText: peeking ? "Return windows to where they were" : "Hide windows for a moment (Meta+D)"
    preferredRepresentation: fullRepresentation
    fullRepresentation: MouseArea {
        id: area
        Layout.minimumWidth: height; Layout.preferredWidth: height; Layout.maximumWidth: height
        hoverEnabled: true
        Accessible.role: Accessible.Button; Accessible.name: root.toolTipMainText
        onClicked: root.toggle()
        Rectangle {
            anchors.centerIn: parent
            width: Math.min(area.width, area.height) * 0.92; height: width * 0.86; radius: height / 2; antialiasing: true
            color: root.peeking ? P.accent : area.containsMouse ? P.higher : "#00414347"
            Behavior on color { ColorAnimation { duration: 180 } }
        }
        Glyph { anchors.centerIn: parent; width: Math.round(Math.min(area.width, area.height) * 0.56); height: width; name: "peek"; tint: root.peeking ? P.onAccent : P.text }
    }
}
