import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import "Palette.js" as P
import org.kde.plasma.private.battery
PlasmoidItem {
    id: root
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: fullRepresentation
    BatteryControlModel { id: battery }
    readonly property bool present: battery.hasCumulative
    readonly property int percent: present ? battery.percent : 0
    readonly property bool low: present && percent <= 20 && !battery.pluggedIn
    fullRepresentation: Card {
        Canvas {
            id: ring
            anchors.centerIn: parent; width: 212; height: 212
            property real shown: root.percent
            Behavior on shown { NumberAnimation { duration: 700; easing.type: Easing.OutCubic } }
            onShownChanged: requestPaint()
            Connections { target: root; function onLowChanged() { ring.requestPaint() } }
            onPaint: {
                const c = getContext("2d"), r = 92, a = -Math.PI / 2
                c.reset(); c.lineWidth = 21; c.lineCap = "round"
                c.strokeStyle = P.higher; c.beginPath(); c.arc(106, 106, r, 0, 2 * Math.PI); c.stroke()
                if (shown > 0) { c.strokeStyle = root.low ? P.warn : P.accent; c.beginPath(); c.arc(106, 106, r, a, a + 2 * Math.PI * Math.min(shown, 99.99) / 100); c.stroke() }
            }
        }
        Column {
            anchors.centerIn: parent; spacing: -2
            Label { anchors.horizontalCenter: parent.horizontalCenter; text: root.present ? root.percent + "%" : "--"; font.pixelSize: 46; font.weight: Font.DemiBold }
            Label { anchors.horizontalCenter: parent.horizontalCenter; text: !root.present ? "No battery" : battery.pluggedIn ? "Plugged in" : root.low ? "Low" : "Battery"; color: root.low ? P.warn : P.dim; font.pixelSize: 18 }
        }
    }
}
