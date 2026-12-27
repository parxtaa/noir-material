// Wallpaper for the lock screen: draws only a picture, the time and the date.
import QtQuick
import org.kde.plasma.plasmoid
import org.kde.plasma.clock as PlasmaClock

WallpaperItem {
    id: root
    readonly property real u: height / 1080
    readonly property string family: "Google Sans Flex Rounded"

    Rectangle { anchors.fill: parent; color: "#28292c" }
    Image {
        anchors.fill: parent
        source: root.configuration.Image
        sourceSize: Qt.size(root.width, root.height)
        fillMode: Image.PreserveAspectCrop
        asynchronous: false
    }
    PlasmaClock.Clock { id: time }
    // Step aside while the password box is up. If the lock screen ever changes, the clock simply stays.
    property Item host: null
    readonly property bool unlocking: host ? host.uiVisible === true : false
    function findHost(item, depth) {
        if (!item || depth > 6) return null;
        if (item.uiVisible !== undefined) return item;
        for (let i = 0; i < item.children.length; i++) { const f = findHost(item.children[i], depth + 1); if (f) return f; }
        return null;
    }
    Timer { property int tries: 0; interval: 300; running: !root.host && tries < 10; repeat: true
        onTriggered: { tries++; let top = root; while (top.parent) top = top.parent; root.host = root.findHost(top, 0); } }
    component Digits: Text {
        height: 236 * root.u
        verticalAlignment: Text.AlignVCenter
        renderType: Text.CurveRendering
        font { family: root.family; weight: 600; pixelSize: 300 * root.u; letterSpacing: -8 * root.u; features: { "tnum": 1 } }
    }
    Column {
        x: (root.unlocking ? 90 : 130) * root.u
        opacity: root.unlocking ? 0 : 1
        Behavior on opacity { NumberAnimation { duration: 260; easing.type: Easing.OutCubic } }
        Behavior on x { NumberAnimation { duration: 380; easing.type: Easing.OutCubic } }
        anchors.verticalCenter: parent.verticalCenter
        Rectangle {
            width: date.implicitWidth + 48 * root.u; height: 56 * root.u; radius: height / 2
            color: "#303236"
            Text { id: date; anchors.centerIn: parent; text: Qt.formatDate(time.dateTime, "dddd, d MMMM"); color: "#e9e9eb"
                font { family: root.family; weight: 500; pixelSize: 25 * root.u } }
        }
        Item { width: 1; height: 26 * root.u }
        Digits { text: Qt.formatTime(time.dateTime, "hh AP").split(" ")[0]; color: "#afc1d2" }
        Digits { text: Qt.formatTime(time.dateTime, "mm"); color: "#e9e9eb" }
    }
}
