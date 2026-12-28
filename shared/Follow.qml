import QtQuick
import org.kde.plasma.private.mpris as Mpris
// Chooses the player to show: stays with one while it plays, then moves to another that is playing
Instantiator {
    id: follow
    required property var players
    property bool auto: true      // off while the user has picked an app
    property int picked: 0        // that app's process
    model: players
    delegate: QtObject {
        required property int index
        required property bool isMultiplexer
        required property var container
        readonly property int pid: container ? container.instancePid : 0
        readonly property bool playing: !isMultiplexer && !!container && container.playbackStatus === Mpris.PlaybackStatus.Playing
        onPlayingChanged: Qt.callLater(follow.choose)
        onIndexChanged: Qt.callLater(follow.choose)
    }
    onObjectAdded: Qt.callLater(choose)
    onObjectRemoved: Qt.callLater(choose)
    // rows move when apps come and go, so what the current position points at must be checked again
    property Connections watch: Connections { target: follow.players; function onCurrentIndexChanged() { Qt.callLater(follow.choose) } }
    function choose() {
        let best = -1, mine = -1
        for (let i = 0; i < count; i++) {
            const p = objectAt(i)
            if (!p || p.isMultiplexer) continue
            const here = p.index === players.currentIndex
            if (p.pid === picked && (mine < 0 || here)) mine = p.index
            if (p.playing && (best < 0 || here)) best = p.index
        }
        if (!auto && mine < 0) auto = true   // the picked app was closed
        const want = auto ? best : mine
        if (want >= 0 && players.currentIndex !== want) players.currentIndex = want
    }
    function pick(index, pid) { auto = false; picked = pid; players.currentIndex = index }
    function release() { auto = true; choose() }
}
