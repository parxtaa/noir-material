import QtQuick
import org.kde.plasma.private.mpris as Mpris
// Where the song is. Uses the player's own time when it moves, and keeps its own clock when the player's time is stuck at the end.
Item {
    id: pt
    visible: false
    property var player: null
    property bool live: false          // ask the player every second (only while something shows the time)
    readonly property bool playing: player ? player.playbackStatus === Mpris.PlaybackStatus.Playing : false
    readonly property real length: player ? player.length : 0      // microseconds, like everything here
    readonly property string song: player ? player.instancePid + "|" + player.track + "|" + player.artist : ""
    property bool known: false         // false until we have seen a song start or a time we can trust
    property real position: 0
    property real base: 0              // position at the moment `since`
    property real since: 0
    property real last: -1
    property bool fresh: true          // the first song after loading may already be halfway
    function now() { return Date.now() * 1000 }
    function set(p) { base = p; since = now(); known = true; show() }
    function show() { let p = base + (playing ? now() - since : 0); if (length > 0 && p > length) p = playing ? p % length : length; position = known ? p : 0 }
    function seek(p) { if (!player) return; player.position = Math.round(p); last = -1; set(p) }
    onSongChanged: { last = -1; if (fresh) { known = false; fresh = song === "" } else set(0); if (known) show(); else position = 0 }
    onPlayingChanged: { if (!playing) base += now() - since; since = now(); last = -1; show() }
    onLiveChanged: last = -1
    Timer {
        interval: 1000; repeat: true; triggeredOnStart: true; running: pt.live && !!pt.player
        onTriggered: {
            const p = pt.player.position, step = p - pt.last, inside = pt.length > 0 && p < pt.length - 1000000
            // trust a time that moves like a clock; at rest, or before we know anything, any time inside the song will do
            if (inside && ((pt.last >= 0 && step > 300000 && step < 3000000) || !pt.playing || !pt.known)) pt.set(p); else pt.show()
            pt.last = p
            pt.player.updatePosition()
        }
    }
}
