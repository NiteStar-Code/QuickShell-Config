import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import Quickshell.Hyprland
import "../core"

PanelWindow {
    id: root

    // ── Properties ────────────────────────────────────────────────────────
    property string batteryLevel:  "..."
    property string batteryStatus: "Unknown"
    property bool   isCharging:    batteryStatus === "Charging" || batteryStatus === "Full"
    property string wifiName:      "..."
    property string temperature:   "..."
    
    // Audio Properties
    property string trackInfo:     ""
    property bool   isPlaying:     false

    // Global styling controls
    property int    pillRadius:    16
    property int    baseFontSize:  14 
    property int    textNudge:     2 // Adjust this (1-3) to perfectly center text with icons

    color:          "transparent"
    anchors.top:    true
    anchors.left:   true
    anchors.right:  true
    height:         40

    // ── Processes ─────────────────────────────────────────────────────────
    Process {
        id: batReader
        command: ["sh", "-c", "cat /sys/class/power_supply/BAT*/capacity | head -n1"]
        stdout: SplitParser {
            onRead: data => { var v = data.trim(); if (v) root.batteryLevel = v }
        }
    }

    Process {
        id: batStatusReader
        command: ["sh", "-c", "cat /sys/class/power_supply/BAT*/status | head -n1"]
        stdout: SplitParser {
            onRead: data => { var v = data.trim(); if (v) root.batteryStatus = v }
        }
    }

    Process {
        id: mprisReader
        command: ["sh", "-c", "playerctl metadata --format '{{status}} - {{artist}}: {{title}}' 2>/dev/null || echo 'Stopped'"]
        stdout: SplitParser {
            onRead: data => {
                var v = data.trim();
                if (v === "Stopped" || v === "") {
                    root.isPlaying = false;
                    root.trackInfo = "";
                } else {
                    root.isPlaying = v.startsWith("Playing");
                    root.trackInfo = v.replace(/^(Playing|Paused) - /, "");
                }
            }
        }
    }

    Process {
        id: wifiReader
        command: ["sh", "-c", "nmcli -t -f active,ssid dev wifi | grep '^yes' | cut -d: -f2 || echo 'No WiFi'"]
        stdout: SplitParser {
            onRead: data => { var v = data.trim(); if (v) root.wifiName = v; }
        }
    }

    Process {
        id: tempReader
        command: ["sh", "-c", "curl -sL 'wttr.in/?format=%t' | tr -d '+'"]
        stdout: SplitParser {
            onRead: data => {
                var v = data.trim();
                if (v && !v.includes("html")) root.temperature = v;
            }
        }
    }

    // ── Timers ────────────────────────────────────────────────────────────
    Timer {
        interval: 30000; running: true; repeat: true
        onTriggered: {
            batReader.running       = true
            batStatusReader.running = true
            wifiReader.running      = true
        }
    }

    Timer {
        interval: 2000; running: true; repeat: true
        onTriggered: mprisReader.running = true
    }

    Timer {
        interval: 600000; running: true; repeat: true
        onTriggered: tempReader.running = true
    }

    Component.onCompleted: {
        batReader.running       = true
        batStatusReader.running = true
        mprisReader.running     = true
        wifiReader.running      = true
        tempReader.running      = true
    }

    // ── Main UI Container ─────────────────────────────────────────────────
    Rectangle {
        anchors.fill: parent
        color: "transparent"

        // LEFT: Arch & Weather
        Row {
            anchors.left: parent.left
            anchors.leftMargin: 12
            anchors.verticalCenter: parent.verticalCenter
            spacing: 8

            Rectangle {
                height: 32; width: 40; radius: root.pillRadius; color: Theme.mantle
                Text {
                    anchors.centerIn: parent
                    text: "󰣇"
                    color: Theme.fg
                    font { family: Theme.iconFont; pixelSize: root.baseFontSize + 2 }
                }
            }

            Rectangle {
                height: 32; radius: root.pillRadius; color: Theme.mantle
                width: weatherRow.width + 24
                Row {
                    id: weatherRow
                    anchors.centerIn: parent
                    spacing: 6
                    Text {
                        text: "󰖐"
                        color: Theme.subtext0
                        font { family: Theme.iconFont; pixelSize: root.baseFontSize + 2 }
                    }
                    Text {
                        text: root.temperature !== "" ? root.temperature : "…"
                        color: Theme.fg
                        font { family: Theme.font; pixelSize: root.baseFontSize; bold: true }
                        topPadding: root.textNudge
                    }
                }
            }
        }

        // CENTER: Clock & Workspaces
        Row {
            anchors.centerIn: parent
            spacing: 8

            Rectangle {
                height: 32; radius: root.pillRadius; color: Theme.mantle
                width: clockText.width + 24
                Text {
                    id: clockText
                    anchors.centerIn: parent
                    text: Qt.formatDateTime(new Date(), "hh:mm A")
                    color: Theme.subtext1
                    font { family: Theme.font; pixelSize: root.baseFontSize + 1; bold: true }
                    topPadding: root.textNudge
                    
                    Timer {
                        interval: 1000; running: true; repeat: true
                        onTriggered: clockText.text = Qt.formatDateTime(new Date(), "hh:mm A")
                    }
                }
            }

            Rectangle {
                height: 32; radius: root.pillRadius; color: Theme.mantle
                width: wsRow.width + 16
                Row {
                    id: wsRow
                    anchors.centerIn: parent
                    spacing: 6
                    Repeater {
                        model: 7 
                        Item {
                            property var ws: Hyprland.workspaces.values.find(w => w.id === index + 1)
                            property bool isActive: Hyprland.focusedWorkspace?.id === (index + 1)
                            property bool isOccupied: ws !== undefined && !isActive

                            width: isActive ? 64 : (isOccupied ? 42 : 36)
                            height: 24
                            anchors.verticalCenter: parent.verticalCenter
                            Behavior on width { NumberAnimation { duration: 250; easing.type: Easing.OutQuart } }

                            Rectangle {
                                anchors.fill: parent
                                radius: 10 
                                color: isActive ? Theme.subtext1 : (isOccupied ? Theme.blue : Theme.surface1)
                                Behavior on color { ColorAnimation { duration: 250 } }

                                Text {
                                    anchors.centerIn: parent
                                    text: isActive ? ">_" : ""
                                    color: isActive ? Theme.mantle : Theme.fg 
                                    font { family: Theme.font; pixelSize: root.baseFontSize + 1; bold: true }
                                    topPadding: root.textNudge
                                }
                            }
                            MouseArea {
                                anchors.fill: parent
                                onClicked: Hyprland.dispatch("workspace " + (index + 1))
                            }
                        }
                    }
                }
            }
        }

        // RIGHT: Audio, WiFi, Battery
        Row {
            anchors.right: parent.right
            anchors.rightMargin: 12
            anchors.verticalCenter: parent.verticalCenter
            spacing: 8

            // Audio Pill
            Rectangle {
                height: 32; radius: root.pillRadius; color: Theme.mantle
                visible: root.trackInfo !== ""
                width: Math.min(musicRow.width + 24, 250)
                clip: true
                Row {
                    id: musicRow
                    anchors.centerIn: parent
                    spacing: 8
                    Text {
                        text: root.isPlaying ? "󰎆" : "󰏤"
                        color: root.isPlaying ? Theme.blue : Theme.subtext0
                        font { family: Theme.iconFont; pixelSize: root.baseFontSize + 2 }
                    }
                    Text {
                        text: root.trackInfo
                        color: Theme.fg
                        font { family: Theme.font; pixelSize: root.baseFontSize; bold: true }
                        elide: Text.ElideRight
                        topPadding: root.textNudge
                    }
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: Quickshell.execDetached(["playerctl", "play-pause"])
                    onWheel: wheel => {
                        var cmd = wheel.angleDelta.y > 0 ? "next" : "previous"
                        Quickshell.execDetached(["playerctl", cmd])
                    }
                }
            }

            // WiFi Pill
            Rectangle {
                height: 32; radius: root.pillRadius; color: Theme.mantle
                width: wifiRow.width + 24
                
                Row {
                    id: wifiRow
                    anchors.centerIn: parent
                    spacing: 6
                    Text { text: "󰤨"; color: Theme.subtext0; font { family: Theme.iconFont; pixelSize: root.baseFontSize + 2 } }
                    Text { 
                        text: root.wifiName
                        color: Theme.fg
                        font { family: Theme.font; pixelSize: root.baseFontSize; bold: true }
                        topPadding: root.textNudge
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        controlCenter.isOpen = !controlCenter.isOpen
                    }
                }
            }

            // Battery Pill
            Rectangle {
                height: 32; radius: root.pillRadius; color: Theme.mantle
                width: batRow.width + 24
                Row {
                    id: batRow
                    anchors.centerIn: parent
                    spacing: 6
                    Text { 
                        text: root.isCharging ? "󰂄" : "󰁹"
                        color: Theme.subtext0
                        font { family: Theme.iconFont; pixelSize: root.baseFontSize + 2 }
                    }
                    Text { 
                        text: root.batteryLevel === "..." ? "…" : root.batteryLevel + "%"
                        color: Theme.fg
                        font { family: Theme.font; pixelSize: root.baseFontSize; bold: true }
                        topPadding: root.textNudge
                    }
                }
            }
        }
    }
}