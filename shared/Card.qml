import QtQuick
import QtQuick.Layouts
import "Palette.js" as P
// Solid rounded card drawn at a fixed design size, then scaled to the widget
Item {
    id: holder
    property int dw: 272
    property int dh: 272
    property alias radius: card.radius
    default property alias content: card.data
    Layout.minimumWidth: dw / 2; Layout.minimumHeight: dh / 2
    // new cards start smaller on screens under 1080p; same sums as lib/desktop.js
    readonly property real fit: Screen.height > 0 ? Math.min(1, (Screen.height - 138) / 848) : 1
    Layout.preferredWidth: fit < 1 ? Math.floor(dw * fit / 16) * 16 : dw; Layout.preferredHeight: fit < 1 ? Math.floor(dh * fit / 16) * 16 : dh
    Rectangle {
        id: card
        anchors.centerIn: parent
        width: holder.dw; height: holder.dh; radius: 36; color: P.card; antialiasing: true
        scale: Math.min(holder.width / width, holder.height / height)
    }
}
