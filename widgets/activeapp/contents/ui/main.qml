import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.taskmanager as TaskManager

// The name of the app you are using, like the bold name in the macOS menu bar.
PlasmoidItem {
    id: root
    property var last: null   // the window that was active last
    property string app: ""
    property string title: ""
    readonly property string shown: app || "Desktop"
    preferredRepresentation: fullRepresentation
    Plasmoid.constraintHints: Plasmoid.CanFillArea
    toolTipMainText: shown
    toolTipSubText: title === app ? "" : title

    TaskManager.VirtualDesktopInfo { id: desktops }
    TaskManager.ActivityInfo { id: activities }
    TaskManager.TasksModel {
        id: tasks
        groupMode: TaskManager.TasksModel.GroupDisabled
        filterByVirtualDesktop: true; virtualDesktop: desktops.currentDesktop
        filterByActivity: true; activity: activities.currentActivity
        onActiveTaskChanged: wait.restart()
        onDataChanged: wait.restart()
        onRowsRemoved: wait.restart()
        onRowsInserted: wait.restart()
        onModelReset: wait.restart()
    }
    Timer { id: wait; interval: 60; running: true; onTriggered: root.update() }   // many changes arrive at once

    function update() {
        const Role = TaskManager.AbstractTasksModel;
        const active = tasks.activeTask;
        // Menus and popups take the focus for a moment: keep the name while its window is still open
        if (active.valid) last = tasks.makePersistentModelIndex(active.row);
        else if (!last || !last.valid || tasks.data(last, Role.IsMinimized)) last = null;
        app = last ? String(tasks.data(last, Role.AppName) || tasks.data(last, Role.AppId) || "") : "";
        title = last ? String(tasks.data(last, Qt.DisplayRole) || "") : "";
    }

    fullRepresentation: Item {
        Layout.minimumWidth: Math.min(240, Math.ceil(name.implicitWidth)) + 16; Layout.preferredWidth: Layout.minimumWidth; Layout.maximumWidth: Layout.minimumWidth
        Accessible.role: Accessible.StaticText; Accessible.name: root.shown
        Label {
            id: name
            property string next: root.shown
            onNextChanged: swap.restart()
            Component.onCompleted: text = next
            anchors { left: parent.left; leftMargin: 8; right: parent.right; rightMargin: 8; verticalCenter: parent.verticalCenter }
            font.pixelSize: 15; font.weight: Font.Bold
            SequentialAnimation {
                id: swap
                NumberAnimation { target: name; property: "opacity"; to: 0; duration: 70 }
                ScriptAction { script: name.text = name.next }
                NumberAnimation { target: name; property: "opacity"; to: 1; duration: 130 }
            }
        }
    }
}
