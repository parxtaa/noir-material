import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.kirigami as Kirigami
import org.kde.plasma.private.mpris as Mpris
import org.kde.taskmanager as TaskManager
import "Palette.js" as P

PlasmoidItem {
    id: root
    Mpris.Mpris2Model { id: players }
    readonly property var list: players
    Follow { id: follow; players: root.list }
    readonly property var player: players.currentPlayer
    readonly property bool playing: player ? player.playbackStatus === Mpris.PlaybackStatus.Playing : false
    readonly property bool active: !!player && (playing || !!player.track) && player.playbackStatus !== Mpris.PlaybackStatus.Stopped
    function nice(n) { const m = (n || "").match(/^@([^\/]+)\//); return m ? m[1].charAt(0).toUpperCase() + m[1].slice(1) : n || "" }   // some apps call themselves "@name/desktop"
    readonly property string app: player ? nice(player.identity) : ""
    readonly property string track: player ? player.track || app : ""
    readonly property string artist: player ? player.artist || "" : ""
    readonly property string art: player ? String(player.artUrl || "") : ""
    toolTipMainText: active ? track : ""
    toolTipSubText: active ? (artist ? artist + " · " : "") + app : ""
    Plasmoid.constraintHints: Plasmoid.CanFillArea
    preferredRepresentation: compactRepresentation
    onActiveChanged: if (!active) root.expanded = false
    PlayTime { id: playTime; player: root.player; live: root.expanded && root.active }

    TaskManager.TasksModel { id: tasks; groupMode: TaskManager.TasksModel.GroupDisabled; filterByVirtualDesktop: false; filterByScreen: false; filterByActivity: false }
    function openSource() {   // same as the desktop music widget
        if (!player) return
        root.expanded = false
        if (player.canRaise) { player.Raise(); return }
        const title = (player.track || "").toLowerCase()
        let best = null, bestScore = 0
        for (let i = 0; i < tasks.count; ++i) {
            const idx = tasks.makeModelIndex(i)
            if (!tasks.data(idx, TaskManager.AbstractTasksModel.IsWindow)) continue
            const pid = tasks.data(idx, TaskManager.AbstractTasksModel.AppPid)
            if (pid !== player.instancePid && pid !== player.kdePid) continue
            const name = String(tasks.data(idx, Qt.DisplayRole) || "").toLowerCase()
            const score = title && name.includes(title) ? 2 : 1
            if (score > bestScore) { best = idx; bestScore = score }
        }
        if (best) tasks.requestActivate(best)
    }

    component Cover: Rectangle {
        id: cover
        property real corner: 12
        radius: corner; color: P.accent; antialiasing: true
        Glyph { anchors.centerIn: parent; width: parent.width * .6; height: width; name: "note"; tint: P.onAccent }
        Kirigami.ShadowedImage { anchors.fill: parent; radius: cover.corner; color: "transparent"; source: root.art; sourceSize: Qt.size(width * 2, height * 2); fillMode: Image.PreserveAspectCrop; visible: root.art !== "" && status === Image.Ready }
    }
    component Mini: MouseArea {
        property alias glyph: g.name
        width: 28; height: 28; hoverEnabled: true; opacity: enabled ? 1 : .35
        Accessible.role: Accessible.Button; Accessible.name: glyph
        Rectangle { anchors.fill: parent; radius: 14; color: "#54575c"; opacity: parent.containsMouse ? 1 : 0; Behavior on opacity { NumberAnimation { duration: 150 } } }
        Glyph { id: g; anchors.centerIn: parent; width: 18; height: 18; scale: parent.pressed ? .85 : 1; Behavior on scale { NumberAnimation { duration: 150 } } }
    }

    compactRepresentation: Item {
        id: bar
        readonly property real want: root.active ? pill.implicitWidth : 0
        Layout.minimumWidth: want; Layout.preferredWidth: want; Layout.maximumWidth: want
        Rectangle {
            id: pill
            visible: root.active   // on the pill itself, because the panel controls whether its parent is shown
            implicitWidth: 4 + 24 + 10 + words.width + 8 + controls.width + 4
            anchors { fill: parent; topMargin: 3; bottomMargin: 3 }
            radius: height / 2; antialiasing: true; color: songArea.containsMouse || root.expanded ? P.higher : P.high
            Behavior on color { ColorAnimation { duration: 150 } }
            MouseArea { id: songArea; anchors.fill: parent; hoverEnabled: true; onClicked: root.expanded = !root.expanded
                Accessible.role: Accessible.Button; Accessible.name: "Now playing: " + root.track }
            Cover { id: thumb; x: 4; anchors.verticalCenter: parent.verticalCenter; width: 24; height: 24; corner: 12 }
            Row {
                id: words
                anchors { left: thumb.right; leftMargin: 10; verticalCenter: parent.verticalCenter } spacing: 8
                Label { id: t; width: Math.min(implicitWidth, 210); text: root.track; font.pixelSize: 14; font.weight: Font.DemiBold }
                Label { width: Math.min(implicitWidth, 120); visible: root.artist !== ""; text: root.artist; font.pixelSize: 14; color: P.dim }
            }
            Row {
                id: controls
                anchors { right: parent.right; rightMargin: 4; verticalCenter: parent.verticalCenter }
                Mini { glyph: "prev"; enabled: root.player ? root.player.canGoPrevious : false; onClicked: root.player.Previous() }
                Mini { glyph: root.playing ? "pause" : "play"; enabled: root.player ? root.player.canPlay || root.player.canPause : false; onClicked: root.player.PlayPause() }
                Mini { glyph: "next"; enabled: root.player ? root.player.canGoNext : false; onClicked: root.player.Next() }
            }
        }
    }

    fullRepresentation: Item {
        id: full
        property bool many: false   // two or more apps
        function recount() {
            const seen = []
            for (let i = 0; i < sources.count; ++i) {
                const c = sources.itemAt(i)
                if (!c) continue
                c.shown = c.isMultiplexer || !seen.includes(c.pid)   // VLC lists itself twice, show it once
                if (!c.isMultiplexer && c.shown) seen.push(c.pid)
            }
            many = seen.length > 1
        }
        readonly property int tall: many ? 280 : 236
        Layout.minimumWidth: 380; Layout.preferredWidth: 380; Layout.maximumWidth: 380
        Layout.minimumHeight: tall; Layout.preferredHeight: tall; Layout.maximumHeight: tall
        Flickable {   // pick which app to control; Auto follows whatever is playing
            visible: full.many; x: 10; width: parent.width - 20; height: 32; anchors { bottom: parent.bottom; bottomMargin: 6 }
            contentWidth: chips.width; clip: true; boundsBehavior: Flickable.StopAtBounds
            Row {
                id: chips; spacing: 8
                Repeater {
                    id: sources
                    model: players
                    onItemAdded: Qt.callLater(full.recount)
                    onItemRemoved: Qt.callLater(full.recount)
                    Rectangle {
                        id: chip
                        required property int index
                        required property string identity
                        required property bool isMultiplexer
                        required property var container
                        readonly property int pid: container ? container.instancePid : 0
                        property bool shown: true
                        onPidChanged: Qt.callLater(full.recount)
                        visible: shown
                        readonly property bool on: isMultiplexer ? follow.auto : !follow.auto && follow.picked === pid
                        width: Math.min(150, name.implicitWidth + 28); height: 32; radius: 16; color: on ? P.accent : chipArea.containsMouse ? "#54575c" : P.higher
                        Label { id: name; anchors.centerIn: parent; width: Math.min(implicitWidth, 122); text: chip.isMultiplexer ? "Auto" : root.nice(chip.identity); font.pixelSize: 13; font.weight: chip.on ? Font.DemiBold : Font.Normal; color: chip.on ? P.onAccent : P.text }
                        MouseArea { id: chipArea; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: chip.isMultiplexer ? follow.release() : follow.pick(chip.index, chip.pid) }
                    }
                }
            }
        }
        Cover { id: big; x: 10; y: 8; width: 92; height: 92; corner: 22 }
        Column {
            anchors { left: big.right; leftMargin: 16; right: parent.right; rightMargin: 10; verticalCenter: big.verticalCenter } spacing: 4
            Label { width: parent.width; text: root.track; font.pixelSize: 18; font.weight: Font.DemiBold; wrapMode: Text.Wrap; maximumLineCount: 2 }
            Label { width: parent.width; visible: text !== ""; text: root.artist; font.pixelSize: 14; color: P.dim }
            Rectangle {
                width: Math.min(parent.width, from.implicitWidth + 24); height: 26; radius: 13; color: openArea.containsMouse ? "#54575c" : P.higher
                Label { id: from; anchors.centerIn: parent; width: Math.min(implicitWidth, parent.width - 20); text: "Open " + root.app; font.pixelSize: 13 }
                MouseArea { id: openArea; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.openSource() }
            }
        }
        SeekBar { x: 14; y: 112; width: parent.width - 28; time: playTime; visible: playTime.length > 0 }
        Row {
            anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: full.many ? 52 : 8 } spacing: 12
            RoundButton { glyph: "prev"; enabled: root.player ? root.player.canGoPrevious : false; onClicked: root.player.Previous() }
            RoundButton { width: 76; filled: true; glyph: root.playing ? "pause" : "play"; enabled: root.player ? root.player.canPlay || root.player.canPause : false; onClicked: root.player.PlayPause() }
            RoundButton { glyph: "next"; enabled: root.player ? root.player.canGoNext : false; onClicked: root.player.Next() }
        }
    }
}
