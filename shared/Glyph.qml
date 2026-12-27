import QtQuick
import "Palette.js" as P
Image { property string name; property color tint: P.text; source: name ? P.icon(name, String(tint)) : ""; sourceSize: Qt.size(width * 2, height * 2); smooth: true; mipmap: true }
