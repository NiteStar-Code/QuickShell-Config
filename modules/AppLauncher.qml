import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import "../core"

PanelWindow {
    id: launcherWindow

    // ── Window State & Visibility ──
    property bool isOpen: false
    property bool windowVisible: false
    
    visible: windowVisible

    onIsOpenChanged: {
        if (isOpen) {
            windowVisible = true
            searchInput.forceActiveFocus()
            appFetcher.running = true // Refresh apps list
        }
    }

    color: "transparent"
    exclusiveZone: 0

    anchors {
        top: true
        bottom: true
        left: false
        right: false
    }

    width: 500

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

    // Close window if Escape is pressed anywhere
    Keys.onEscapePressed: isOpen = false

    // ── Data Models ──
    ListModel { id: appModel }
    ListModel { id: filteredModel }

    // ── App Fetcher Process ──
    Process {
        id: appFetcher
        command: ["python3", "/home/" + Quickshell.env("USER") + "/.config/quickshell/scripts/get_apps.py"]
        running: true 
        stdout: SplitParser {
            onRead: data => {
                if (!data || data.trim() === "") return;
                try {
                    var apps = JSON.parse(data)
                    appModel.clear()
                    filteredModel.clear()
                    
                    for (var i = 0; i < apps.length; i++) {
                        appModel.append(apps[i])
                        filteredModel.append(apps[i])
                    }
                } catch (e) {
                    console.error("Failed to parse app list JSON:", e)
                }
            }
        }
    }

    // ── Visual UI Container ──
    Rectangle {
        id: visualContainer
        width: parent.width
        height: 480

        Component.onCompleted: y = parent.height

        // Slides up from the bottom
        y: launcherWindow.isOpen
            ? parent.height - height + 5
            : parent.height

        opacity: 1.0

        color: Qt.rgba(
            Qt.darker(Theme.base, 1.1).r,
            Qt.darker(Theme.base, 1.1).g,
            Qt.darker(Theme.base, 1.1).b,
            1
        )
        radius: 16
        border.color: Qt.rgba(1, 1, 1, 0.07)
        border.width: 1

        Behavior on y {
            NumberAnimation {
                id: slideAnim
                duration: 500
                easing.type: Easing.OutExpo
                
                // Hide Wayland window entirely ONLY when animation finishes closing
                onRunningChanged: {
                    if (!running && !launcherWindow.isOpen) {
                        launcherWindow.windowVisible = false
                    }
                }
            }
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 16
            spacing: 12

            // ── App List Area (Top) ──
            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                color: "transparent"

                ListView {
                    id: appList
                    anchors.fill: parent
                    clip: true
                    spacing: 4
                    
                    model: filteredModel
                    
                    delegate: Button {
                        width: appList.width
                        height: 64 
                        
                        // Sync mouse hover with keyboard selection
                        onHoveredChanged: {
                            if (hovered) {
                                appList.currentIndex = index
                            }
                        }
                        
                        background: Rectangle {
                            color: index === appList.currentIndex ? Qt.rgba(1, 1, 1, 0.08) : "transparent"
                            radius: 12
                            Behavior on color { ColorAnimation { duration: 150 } }
                        }
                        
                        contentItem: RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 12
                            anchors.rightMargin: 12
                            spacing: 16

                            // Left: Icon
                            Image { 
                                Layout.preferredWidth: 42
                                Layout.preferredHeight: 42
                                source: model.icon ? "image://icon/" + model.icon : ""
                                sourceSize: Qt.size(42, 42)
                            }

                            // Right: Title and Description stacked
                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 2

                                Text { 
                                    text: model.name
                                    color: Theme.fg
                                    font.family: Theme.font
                                    font.pixelSize: 15
                                    font.weight: Font.DemiBold 
                                    Layout.fillWidth: true
                                    elide: Text.ElideRight 
                                }

                                Text {
                                    text: model.comment ? model.comment : "Application"
                                    color: Theme.subtext0
                                    font.family: Theme.font
                                    font.pixelSize: 12
                                    Layout.fillWidth: true
                                    elide: Text.ElideRight 
                                }
                            }
                        }

                        onClicked: {
                            Quickshell.execDetached(model.exec.split(" "))
                            launcherWindow.isOpen = false 
                        }
                    }
                }
            }

            // ── Search bar (Bottom) ──
            Rectangle {
                Layout.fillWidth: true
                height: 48
                color: Qt.rgba(1, 1, 1, 0.06)
                radius: 12 

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 16
                    anchors.rightMargin: 16
                    spacing: 12

                    Text {
                        text: "󰍉"
                        font.pixelSize: 18
                        color: Theme.subtext0
                    }

                    TextField {
                        id: searchInput
                        Layout.fillWidth: true
                        placeholderText: "Type \">\" for commands or search apps..."
                        font.family: Theme.font
                        font.pixelSize: 15
                        color: Theme.fg
                        background: Item {}
                        leftPadding: 0

                        Keys.onEscapePressed: launcherWindow.isOpen = false

                        // Keyboard Navigation Hijack
                        Keys.onUpPressed: (event) => {
                            appList.decrementCurrentIndex()
                            event.accepted = true 
                        }
                        
                        Keys.onDownPressed: (event) => {
                            appList.incrementCurrentIndex()
                            event.accepted = true
                        }
                        
                        Keys.onReturnPressed: (event) => {
                            if (filteredModel.count > 0) {
                                var app = filteredModel.get(appList.currentIndex)
                                Quickshell.execDetached(app.exec.split(" "))
                                launcherWindow.isOpen = false 
                            }
                            event.accepted = true
                        }

                        onVisibleChanged: {
                            if (launcherWindow.isOpen) {
                                forceActiveFocus()
                                appList.currentIndex = 0 
                            } else {
                                text = "" 
                            }
                        }

                        onTextChanged: {
                            filteredModel.clear()
                            for (var i = 0; i < appModel.count; i++) {
                                var app = appModel.get(i)
                                if (app.name.toLowerCase().includes(text.toLowerCase())) {
                                    filteredModel.append(app)
                                }
                            }
                            // Reset selection to the top item whenever search results change
                            appList.currentIndex = 0 
                        }
                    }
                }
            }
        }
    }
}
