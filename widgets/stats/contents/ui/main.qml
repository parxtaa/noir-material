import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import "Palette.js" as P
import org.kde.ksysguard.sensors as Sensors
PlasmoidItem {
    id: root
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: fullRepresentation
    fullRepresentation: Card {
        dw: 560; dh: 160
        Row {
            anchors.centerIn: parent; spacing: 26
            Repeater {
                model: [["CPU", "cpu/all/usage"], ["Memory", "memory/physical/usedPercent"], ["Disk", "disk/all/usedPercent"]]
                Column {
                    id: cell
                    required property var modelData
                    readonly property real value: { const v = Number(sensor.value); return isFinite(v) ? Math.max(0, Math.min(100, v)) : 0 }
                    width: 150; spacing: 11
                    Sensors.Sensor { id: sensor; sensorId: cell.modelData[1]; updateRateLimit: 2000 }
                    Item {
                        width: parent.width; height: name.height
                        Label { id: name; text: cell.modelData[0]; color: P.dim }
                        Label { anchors.right: parent.right; text: Math.round(cell.value) + "%"; font.weight: Font.DemiBold }
                    }
                    Meter { width: parent.width; value: cell.value / 100; tint: cell.value > 90 ? P.warn : P.accent }
                }
            }
        }
    }
}
