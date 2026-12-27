import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import "Palette.js" as P

PlasmoidItem {
    id: root
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: fullRepresentation
    toolTipMainText: Plasmoid.configuration.city
    toolTipSubText: updated ? "Updated " + Qt.formatTime(updated, "h:mm AP") + " · Weather data by Open-Meteo.com" : "Waiting for weather data"

    property var updated: null
    property bool stale: false
    property string temp: "--"
    property string range: ""
    property int code: -1
    property bool day: true
    readonly property string place: Plasmoid.configuration.latitude + "," + Plasmoid.configuration.longitude
    onPlaceChanged: { temp = "--"; range = ""; code = -1; updated = null; refresh() }

    readonly property var look: {
        const c = code
        if (c < 0) return ["", stale ? "Offline" : "Loading"]
        if (c === 0) return [day ? "sun" : "moon", "Clear"]
        if (c <= 2) return [day ? "part" : "moon", c === 1 ? "Mostly clear" : "Partly cloudy"]
        if (c === 3) return ["cloud", "Cloudy"]
        if (c <= 48) return ["fog", "Fog"]
        if (c <= 57) return ["rain", "Drizzle"]
        if (c <= 67) return ["rain", "Rain"]
        if (c <= 77) return ["snow", "Snow"]
        if (c <= 82) return ["rain", "Showers"]
        if (c <= 86) return ["snow", "Snow"]
        return ["storm", "Thunderstorm"]
    }

    function refresh() {
        const asked = place, x = new XMLHttpRequest()
        x.onreadystatechange = function() {
            if (x.readyState !== XMLHttpRequest.DONE || !root || asked !== root.place) return
            try {
                if (x.status !== 200) throw x.status
                const d = JSON.parse(x.responseText)
                root.temp = Math.round(d.current.temperature_2m) + "°"
                root.code = d.current.weather_code
                root.day = d.current.is_day === 1
                root.range = "High " + Math.round(d.daily.temperature_2m_max[0]) + "° · Low " + Math.round(d.daily.temperature_2m_min[0]) + "°"
                root.updated = new Date(); root.stale = false
            } catch (e) { root.stale = true }
            giveUp.stop(); poll.interval = root.stale ? 15000 : 1800000; poll.restart()
        }
        x.open("GET", "https://api.open-meteo.com/v1/forecast?latitude=" + Plasmoid.configuration.latitude + "&longitude=" + Plasmoid.configuration.longitude
            + "&current=temperature_2m,weather_code,is_day&daily=temperature_2m_max,temperature_2m_min&timezone=auto&forecast_days=1")
        x.send(); giveUp.request = x; giveUp.restart()
    }
    Timer { id: giveUp; property var request; interval: 45000; onTriggered: { request.abort(); root.stale = true; poll.interval = 3000; poll.restart() } }   // a stalled connection should not block updates
    Timer { id: poll; interval: 60000; running: true; onTriggered: root.refresh() }
    Component.onCompleted: refresh()

    fullRepresentation: Card {
        Label { x: 28; y: 34; width: 140; text: Plasmoid.configuration.city; color: P.dim; font.pixelSize: 18 }
        Glyph { anchors { right: parent.right; rightMargin: 26; top: parent.top; topMargin: 22 } width: 62; height: 62; name: root.look[0]; tint: P.accent }
        Column {
            anchors { left: parent.left; leftMargin: 28; bottom: parent.bottom; bottomMargin: 26 }
            width: 220
            Label { text: root.temp; font.pixelSize: 84; font.weight: Font.Medium; font.letterSpacing: -2; color: root.stale ? P.dim : P.text }
            Label { width: parent.width; text: root.stale && root.code >= 0 ? root.look[1] + " (offline)" : root.look[1] }
            Label { width: parent.width; text: root.range; color: P.dim; font.pixelSize: 16 }
        }
    }
}
