//@ pragma IconTheme Papirus-Dark
pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.SystemTray
import Quickshell.Services.UPower
import Quickshell.Services.Pipewire

ShellRoot {
    id: root

    // Catppuccin Mocha.
    readonly property var colors: ({
        base: "#1e1e2e",
        mantle: "#181825",
        surface1: "#45475a",
        text: "#cdd6f4",
        subtext: "#a6adc8",
        blue: "#89b4fa",
        red: "#f38ba8",
        bar: "#e61e1e2e",
        dock: "#e6181825",
        border: "#313244",
        hover: "#3345475a"
    })

    property var workspaces: []
    property date now: new Date()

    readonly property var pinnedApps: [
        {
            name: "Files",
            icon: "system-file-manager",
            appIds: ["org.gnome.Nautilus", "nautilus"],
            command: ["nautilus"]
        },
        {
            name: "Zen",
            icon: "zen-browser",
            appIds: ["zen", "zen-beta", "zen-browser", "app.zen_browser.zen"],
            command: ["zen-beta"]
        },
        {
            name: "Ghostty",
            icon: "utilities-terminal",
            appIds: ["com.mitchellh.ghostty", "ghostty"],
            command: ["ghostty"]
        },
        {
            name: "Vicinae",
            icon: "system-search",
            appIds: ["vicinae"],
            command: ["vicinae", "vicinae://toggle"]
        },
        {
            name: "Vesktop",
            icon: "vesktop",
            appIds: ["vesktop"],
            command: ["vesktop"]
        },
        {
            name: "Sonora",
            icon: "sonora",
            appIds: ["sonora"],
            command: ["sonora"]
        },
        {
            name: "Steam",
            icon: "steam",
            appIds: ["steam"],
            command: ["steam"]
        }
    ]

    function workspaceLabel(workspace) {
        return workspace.name ? workspace.name : String(workspace.idx);
    }

    function niriAction(args) {
        Quickshell.execDetached(["niri", "msg", "action"].concat(args));
    }

    function appMatches(appId, app) {
        const id = (appId || "").toLowerCase();
        for (let i = 0; i < app.appIds.length; i++) {
            if (id.indexOf(app.appIds[i].toLowerCase()) !== -1)
                return true;
        }
        return false;
    }

    function isRunning(app) {
        const toplevels = ToplevelManager.toplevels.values;
        for (let i = 0; i < toplevels.length; i++) {
            if (appMatches(toplevels[i].appId, app))
                return true;
        }
        return false;
    }

    function launchOrFocus(app) {
        const toplevels = ToplevelManager.toplevels.values;
        for (let i = 0; i < toplevels.length; i++) {
            if (appMatches(toplevels[i].appId, app)) {
                toplevels[i].activate();
                return;
            }
        }
        Quickshell.execDetached(app.command);
    }

    Process {
        id: workspacesProcess
        running: true
        command: ["niri", "msg", "--json", "workspaces"]

        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.workspaces = JSON.parse(this.text);
                } catch (error) {
                    console.warn("niri workspaces: " + error);
                }
            }
        }
    }

    Process {
        id: eventProcess
        running: true
        command: ["niri", "msg", "event-stream"]

        stdout: SplitParser {
            onRead: function (line) {
                if (line.indexOf("WorkspacesChanged") !== -1
                    || line.indexOf("WorkspaceActivated") !== -1
                    || line.indexOf("WorkspaceUrgencyChanged") !== -1)
                    refreshTimer.restart();
            }
        }

        onExited: retryTimer.start()
    }

    Timer {
        id: refreshTimer
        interval: 40
        onTriggered: workspacesProcess.exec(["niri", "msg", "--json", "workspaces"])
    }

    Timer {
        id: retryTimer
        interval: 1000
        onTriggered: eventProcess.running = true
    }

    Timer {
        interval: 1000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.now = new Date()
    }

    // The volume and mute properties are only valid once the sink is bound.
    PwObjectTracker {
        objects: Pipewire.defaultAudioSink ? [Pipewire.defaultAudioSink] : []
    }

    // Top bar, one per monitor.
    Variants {
        model: Quickshell.screens

        delegate: Component {
            PanelWindow {
                id: bar
                property var modelData
                screen: modelData

                anchors {
                    top: true
                    left: true
                    right: true
                }

                height: 30
                color: "transparent"
                exclusiveZone: 30

                Rectangle {
                    anchors.fill: parent
                    color: root.colors.bar
                }

                Rectangle {
                    anchors.bottom: parent.bottom
                    width: parent.width
                    height: 1
                    color: root.colors.border
                }

                Item {
                    anchors.fill: parent
                    anchors.leftMargin: 12
                    anchors.rightMargin: 12

                    Row {
                        anchors.left: parent.left
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 10

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: "⌘"
                            color: root.colors.blue
                            font.family: "Inter"
                            font.pixelSize: 15
                        }

                        Row {
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 4

                            Repeater {
                                model: root.workspaces

                                Rectangle {
                                    required property var modelData

                                    width: Math.max(20, label.implicitWidth + 12)
                                    height: 18
                                    radius: 5
                                    color: modelData.is_focused
                                        ? root.colors.blue
                                        : (modelData.is_urgent
                                            ? root.colors.red
                                            : (workspaceMouse.containsMouse ? root.colors.hover : "transparent"))

                                    Text {
                                        id: label
                                        anchors.centerIn: parent
                                        text: root.workspaceLabel(modelData)
                                        color: modelData.is_focused ? root.colors.base : root.colors.subtext
                                        font.family: "Inter"
                                        font.pixelSize: 10
                                        font.weight: Font.Medium
                                    }

                                    MouseArea {
                                        id: workspaceMouse
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        onClicked: root.niriAction(["focus-workspace", String(modelData.idx)])
                                    }
                                }
                            }
                        }
                    }

                    Text {
                        anchors.centerIn: parent
                        width: Math.max(60, Math.min(implicitWidth, parent.width - 420))
                        text: ToplevelManager.activeToplevel
                            ? (ToplevelManager.activeToplevel.title
                                || ToplevelManager.activeToplevel.appId
                                || "Desktop")
                            : "Desktop"
                        color: root.colors.text
                        font.family: "Inter"
                        font.pixelSize: 12
                        elide: Text.ElideRight
                        horizontalAlignment: Text.AlignHCenter
                    }

                    Row {
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 10

                        Repeater {
                            model: SystemTray.items

                            Item {
                                id: trayItem
                                required property var modelData

                                width: 18
                                height: 18
                                anchors.verticalCenter: parent.verticalCenter

                                Image {
                                    anchors.fill: parent
                                    source: trayItem.modelData.icon
                                    sourceSize: Qt.size(18, 18)
                                    fillMode: Image.PreserveAspectFit
                                }

                                MouseArea {
                                    anchors.fill: parent
                                    acceptedButtons: Qt.LeftButton | Qt.RightButton

                                    onClicked: function (mouse) {
                                        if (mouse.button === Qt.RightButton)
                                            trayItem.modelData.display(bar, 0, bar.height);
                                        else
                                            trayItem.modelData.activate();
                                    }
                                }
                            }
                        }

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            visible: Pipewire.defaultAudioSink !== null
                                && Pipewire.defaultAudioSink.audio !== null
                            text: {
                                if (!Pipewire.defaultAudioSink || !Pipewire.defaultAudioSink.audio)
                                    return "";
                                if (Pipewire.defaultAudioSink.audio.muted)
                                    return "muted";
                                return Math.round(Pipewire.defaultAudioSink.audio.volume * 100) + "%";
                            }
                            color: root.colors.subtext
                            font.family: "Inter"
                            font.pixelSize: 11
                        }

                        Row {
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 4
                            visible: UPower.displayDevice.ready && UPower.displayDevice.percentage > 0

                            Image {
                                anchors.verticalCenter: parent.verticalCenter
                                width: 16
                                height: 16
                                source: Quickshell.iconPath(UPower.displayDevice.iconName, "battery")
                                sourceSize: Qt.size(16, 16)
                                fillMode: Image.PreserveAspectFit
                            }

                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: Math.round(UPower.displayDevice.percentage) + "%"
                                color: root.colors.subtext
                                font.family: "Inter"
                                font.pixelSize: 11
                            }
                        }

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: Qt.formatDateTime(root.now, "ddd d MMM  HH:mm")
                            color: root.colors.text
                            font.family: "Inter"
                            font.pixelSize: 12
                            font.weight: Font.Medium
                        }
                    }
                }
            }
        }
    }

    // macOS-style dock, one per monitor.
    Variants {
        model: Quickshell.screens

        delegate: Component {
            PanelWindow {
                id: dock
                property var modelData
                screen: modelData

                anchors.bottom: true
                margins.bottom: 8
                width: dockRow.implicitWidth + 20
                height: 66
                color: "transparent"
                exclusionMode: ExclusionMode.Ignore

                Rectangle {
                    anchors.fill: parent
                    radius: 18
                    color: root.colors.dock
                    border.width: 1
                    border.color: root.colors.border
                }

                Row {
                    id: dockRow
                    anchors.centerIn: parent
                    spacing: 2

                    Repeater {
                        model: root.pinnedApps

                        Item {
                            id: dockItem
                            required property var modelData

                            width: 52
                            height: 56

                            Rectangle {
                                anchors.centerIn: parent
                                width: 46
                                height: 46
                                radius: 12
                                color: dockMouse.containsMouse ? root.colors.hover : "transparent"
                                scale: dockMouse.containsMouse ? 1.1 : 1.0

                                Behavior on scale {
                                    NumberAnimation {
                                        duration: 120
                                        easing.type: Easing.OutCubic
                                    }
                                }

                                Image {
                                    anchors.fill: parent
                                    anchors.margins: 7
                                    source: Quickshell.iconPath(dockItem.modelData.icon, "application-x-executable")
                                    sourceSize: Qt.size(36, 36)
                                    fillMode: Image.PreserveAspectFit
                                    smooth: true
                                }
                            }

                            Rectangle {
                                anchors.bottom: parent.bottom
                                anchors.horizontalCenter: parent.horizontalCenter
                                width: 4
                                height: 4
                                radius: 2
                                color: root.colors.text
                                visible: root.isRunning(dockItem.modelData)
                            }

                            MouseArea {
                                id: dockMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                onClicked: root.launchOrFocus(dockItem.modelData)
                            }
                        }
                    }
                }
            }
        }
    }
}
