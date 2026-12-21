import QtQuick
import org.kde.taskmanager as TaskManager

// Tells whether a fullscreen window is visible on the current virtual
// desktop and activity, on any screen.
Item {
    id: watcher

    readonly property bool fullscreen: windows.fullscreenCount > 0

    TaskManager.VirtualDesktopInfo { id: desktops }
    TaskManager.ActivityInfo { id: activities }

    TaskManager.TasksModel {
        id: tasks
        filterByVirtualDesktop: true
        virtualDesktop: desktops.currentDesktop
        filterByActivity: true
        activity: activities.currentActivity
        groupMode: TaskManager.TasksModel.GroupDisabled
    }

    Instantiator {
        id: windows

        property int fullscreenCount: 0

        model: tasks

        delegate: QtObject {
            required property var model
            readonly property bool covers: model.IsWindow === true
                && model.IsFullScreen === true && model.IsMinimized !== true

            onCoversChanged: windows.fullscreenCount += covers ? 1 : -1
            Component.onDestruction: if (covers) windows.fullscreenCount--
        }
    }
}
