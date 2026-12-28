import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.private.mpris as Mpris
import org.kde.taskmanager as TaskManager
import "Palette.js" as P

PlasmoidItem {
    id: root
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: fullRepresentation
    Mpris.Mpris2Model { id: players }
    readonly property var list: players
    Follow { players: root.list }
    readonly property var player: players.currentPlayer
    readonly property bool playing: player ? player.playbackStatus === Mpris.PlaybackStatus.Playing : false
    TaskManager.TasksModel { id: tasks; groupMode: TaskManager.TasksModel.GroupDisabled; filterByVirtualDesktop: false; filterByScreen: false; filterByActivity: false }
    Plasmoid.onActivated: openSource()
    function openSource() {   // go to whatever is playing
        if (!player) return
        if (player.canRaise) { player.Raise(); return }
        const title = (player.track || "").toLowerCase()
        let best = null, bestScore = 0
        for (let i = 0; i < tasks.count; ++i) {
            const idx = tasks.makeModelIndex(i)
            if (!tasks.data(idx, TaskManager.AbstractTasksModel.IsWindow)) continue
            const pid = tasks.data(idx, TaskManager.AbstractTasksModel.AppPid)
            if (pid !== player.instancePid && pid !== player.kdePid) continue
            const name = String(tasks.data(idx, Qt.DisplayRole) || "").toLowerCase()
            const score = title && name.includes(title) ? 2 : 1   // prefer the window showing this song
            if (score > bestScore) { best = idx; bestScore = score }
        }
        if (best) tasks.requestActivate(best)
    }
    PlayTime { id: playTime; player: root.player; live: root.playing }

    fullRepresentation: Card {
        dw: 560; dh: 160
        Rectangle {   // the song itself is a button that opens the app playing it
            id: song
            x: 16; y: 22; width: 322; height: 70; radius: 20; color: area.containsMouse ? P.high : P.card
            Behavior on color { ColorAnimation { duration: 150 } }
            Accessible.role: Accessible.Button; Accessible.name: "Open " + (root.player ? root.player.identity : "player")
            Column {
                anchors { left: parent.left; leftMargin: 14; right: parent.right; rightMargin: 14; verticalCenter: parent.verticalCenter } spacing: 2
                Label { width: parent.width; text: root.player && root.player.track ? root.player.track : "Nothing playing"; font.pixelSize: 20; font.weight: Font.DemiBold }
                Label { width: parent.width; text: !root.player ? "Play some music" : area.containsMouse ? "Open " + root.player.identity : root.player.artist || root.player.identity || ""; color: area.containsMouse ? P.accent : P.dim; font.pixelSize: 16 }
            }
            MouseArea { id: area; anchors.fill: parent; enabled: !!root.player; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.openSource() }
        }
        Row {
            anchors { right: parent.right; rightMargin: 28; verticalCenter: song.verticalCenter } spacing: 10
            RoundButton { glyph: "prev"; enabled: root.player ? root.player.canGoPrevious : false; onClicked: root.player.Previous() }
            RoundButton { width: 68; filled: true; glyph: root.playing ? "pause" : "play"; enabled: root.player ? (root.player.canPlay || root.player.canPause) : false; onClicked: root.player.PlayPause() }
            RoundButton { glyph: "next"; enabled: root.player ? root.player.canGoNext : false; onClicked: root.player.Next() }
        }
        SeekBar { x: 30; y: 113; width: 500; time: playTime; stamps: false }
    }
}
