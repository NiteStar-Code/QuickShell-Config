import QtQuick
import QtQuick.Layouts
import Quickshell
import "../core"

PopupWindow {
    id: controlCenter
    
    // Manage visibility
    property bool isOpen: false
    visible: isOpen

    // Sync visibility state if the Wayland compositor closes it natively
    onVisibleChanged: {
        if (!visible && isOpen) isOpen = false;
    }

    width: 420
    height: 780
    color: "transparent"

    // ── Custom Colors Extracted from Image ──────────────────────────────
    property color bgDark: "#181818"
    property color cardDark: "#242424"
    property color accentGreen: "#d4e0b1"
    property color textMain: "#ffffff"
    property color textMuted: "#a0a0a0"

    // ── Animation Wrapper ───────────────────────────────────────────────
    // The Item stays static (filling the 420x780 window), while the Rectangle slides inside it
    Item {
        anchors.fill: parent

        Rectangle {
            id: menuCard
            width: parent.width
            height: parent.height
            color: bgDark
            radius: 24
            border.color: "#333333"
            border.width: 1
            clip: true

            // ── The Cubic Animation ──
            // When open, snap to x:0. When closed, push it 40px to the right.
            x: controlCenter.isOpen ? 0 : 40
            opacity: controlCenter.isOpen ? 1 : 0
            
            Behavior on x { 
                NumberAnimation { 
                    duration: 350 
                    easing.type: Easing.OutCubic 
                } 
            }
            
            Behavior on opacity { 
                NumberAnimation { 
                    duration: 250 
                    easing.type: Easing.OutCubic 
                } 
            }

            // ── Main UI Content ─────────────────────────────────────────
            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 24
                spacing: 24

                // 1. Header Row
                RowLayout {
                    Layout.fillWidth: true
                    
                    Row {
                        spacing: 8
                        Text { text: "☁️"; font.pixelSize: 16 }
                        Text { 
                            text: "Up 13h, 44m"
                            color: textMain
                            font.family: Theme.font
                            font.bold: true
                            font.pixelSize: 14 
                        }
                    }
                    
                    Item { Layout.fillWidth: true } // Spacer
                    
                    Row {
                        spacing: 16
                        Repeater {
                            // Edit, Refresh, Settings, Power
                            model: ["󰏫", "󰑐", "󰒓", "󰐥"] 
                            Text { 
                                text: modelData
                                color: textMuted
                                font.family: Theme.iconFont
                                font.pixelSize: 16
                            }
                        }
                    }
                }

                // 2. Quick Settings Grid
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 12

                    // Top Row (Internet, Bluetooth)
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 12
                        
                        // Internet Pill
                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 64
                            color: cardDark
                            radius: 32
                            
                            RowLayout {
                                anchors.fill: parent
                                anchors.margins: 10
                                spacing: 12
                                
                                Rectangle { 
                                    width: 44; height: 44; radius: 22; color: accentGreen
                                    Text { anchors.centerIn: parent; text: "󰤨"; color: bgDark; font.family: Theme.iconFont } 
                                }
                                ColumnLayout {
                                    spacing: 2
                                    Text { text: "Internet"; color: textMain; font.family: Theme.font; font.bold: true; font.pixelSize: 14 }
                                    Text { text: "Connected"; color: textMuted; font.family: Theme.font; font.pixelSize: 12 }
                                }
                            }
                        }
                        
                        // Bluetooth Pill
                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 64
                            color: cardDark
                            radius: 32
                            
                            RowLayout {
                                anchors.fill: parent
                                anchors.margins: 10
                                spacing: 12
                                
                                Rectangle { 
                                    width: 44; height: 44; radius: 22; color: accentGreen
                                    Text { anchors.centerIn: parent; text: "󰂯"; color: bgDark; font.family: Theme.iconFont } 
                                }
                                ColumnLayout {
                                    spacing: 2
                                    Text { text: "Bluetooth"; color: textMain; font.family: Theme.font; font.bold: true; font.pixelSize: 14 }
                                    Text { text: "On"; color: textMuted; font.family: Theme.font; font.pixelSize: 12 }
                                }
                            }
                        }
                    }

                    // Bottom Row (Audio, Night Light, Dark Mode)
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 12
                        
                        // Audio
                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 56
                            color: accentGreen
                            radius: 28
                            RowLayout {
                                anchors.fill: parent; anchors.margins: 12; spacing: 8
                                Text { 
                                    text: "󰕾"
                                    color: bgDark
                                    font.family: Theme.iconFont
                                    font.pixelSize: 20
                                    Layout.alignment: Qt.AlignVCenter 
                                }
                            }
                        }
                        
                        // Night Light
                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 56
                            color: accentGreen
                            radius: 28
                            RowLayout {
                                anchors.fill: parent; anchors.margins: 12; spacing: 8
                                Text { 
                                    text: "󰃠"
                                    color: bgDark
                                    font.family: Theme.iconFont
                                    font.pixelSize: 20
                                    Layout.alignment: Qt.AlignVCenter 
                                }
                                ColumnLayout {
                                    spacing: 0
                                    Text { text: "Night Light"; color: bgDark; font.family: Theme.font; font.bold: true; font.pixelSize: 12 }
                                    Text { text: "Auto"; color: bgDark; font.family: Theme.font; font.pixelSize: 10 }
                                }
                            }
                        }
                        
                        // Dark Mode
                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 56
                            color: accentGreen
                            radius: 28
                            RowLayout {
                                anchors.fill: parent; anchors.margins: 12; spacing: 8
                                Text { 
                                    text: "󰖔"
                                    color: bgDark
                                    font.family: Theme.iconFont
                                    font.pixelSize: 20
                                    Layout.alignment: Qt.AlignVCenter 
                                }
                                ColumnLayout {
                                    spacing: 0
                                    Text { text: "Dark Mode"; color: bgDark; font.family: Theme.font; font.bold: true; font.pixelSize: 12 }
                                    Text { text: "On"; color: bgDark; font.family: Theme.font; font.pixelSize: 10 }
                                }
                            }
                        }
                    }
                }

                // 3. Tabs (Notifications / Audio)
                RowLayout {
                    Layout.fillWidth: true
                    Item { Layout.fillWidth: true } // Left spacer
                    
                    Column {
                        spacing: 4
                        Text { text: "Notifications"; color: accentGreen; font.family: Theme.font; font.bold: true; font.pixelSize: 14 }
                        Rectangle { width: parent.width; height: 2; color: accentGreen; radius: 1 } // Active underline
                    }
                    
                    Item { Layout.fillWidth: true } // Middle spacer
                    
                    Text { text: "Audio"; color: textMuted; font.family: Theme.font; font.bold: true; font.pixelSize: 14 }
                    
                    Item { Layout.fillWidth: true } // Right spacer
                }

                // 4. Notifications List
                ListView {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true
                    spacing: 16
                    
                    model: ListModel {
                        ListElement { app: "Shell"; time: "26m"; title: "Cloudflare WARP"; desc: "Registration failed. Please try again." }
                        ListElement { app: "Recorder"; time: "1h"; title: "Recording Stopped"; desc: "Starting recording 2025-10-18..." }
                    }
                    
                    delegate: Rectangle {
                        width: ListView.view.width
                        height: 60
                        color: "transparent"
                        
                        RowLayout {
                            anchors.fill: parent
                            spacing: 16
                            // App Icon
                            Rectangle { 
                                width: 40; height: 40; radius: 20; color: cardDark
                                Text { anchors.centerIn: parent; text: "󰂚"; color: accentGreen; font.family: Theme.iconFont } 
                            }
                            // Notification Text
                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 2
                                RowLayout {
                                    Text { 
                                        text: app
                                        color: textMuted
                                        font.family: Theme.font
                                        font.pixelSize: 12
                                        Layout.fillWidth: true 
                                    }
                                    Text { 
                                        text: time
                                        color: textMuted
                                        font.family: Theme.font
                                        font.pixelSize: 12 
                                    }
                                }
                                Text { 
                                    text: title
                                    color: textMain
                                    font.family: Theme.font
                                    font.bold: true
                                    font.pixelSize: 14 
                                }
                                Text { 
                                    text: desc
                                    color: textMuted
                                    font.family: Theme.font
                                    font.pixelSize: 12
                                    elide: Text.ElideRight
                                    Layout.fillWidth: true 
                                }
                            }
                        }
                    }
                }

                // Footer of Notifications
                RowLayout {
                    Layout.fillWidth: true
                    Text { 
                        text: "22 notifications"
                        color: textMuted
                        font.family: Theme.font
                        font.pixelSize: 12
                        Layout.fillWidth: true 
                    }
                    Row {
                        spacing: 16
                        Text { text: "󰂛 Silent"; color: textMuted; font.family: Theme.font; font.pixelSize: 12 }
                        Text { text: "󰅖 Clear"; color: textMuted; font.family: Theme.font; font.pixelSize: 12 }
                    }
                }

                // Divider
                Rectangle { Layout.fillWidth: true; height: 1; color: cardDark }

                // 5. Calendar Section
                RowLayout {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 220
                    spacing: 24

                    // Left Tabs
                    ColumnLayout {
                        Layout.alignment: Qt.AlignTop
                        spacing: 24
                        Column { 
                            spacing: 8
                            Text { 
                                text: "󰃭"
                                color: accentGreen
                                font.family: Theme.iconFont
                                font.pixelSize: 20
                                anchors.horizontalCenter: parent.horizontalCenter 
                            } 
                            Text { text: "Calendar"; color: accentGreen; font.family: Theme.font; font.pixelSize: 10 } 
                        }
                        Column { 
                            spacing: 8
                            Text { 
                                text: "󰄲"
                                color: textMuted
                                font.family: Theme.iconFont
                                font.pixelSize: 20
                                anchors.horizontalCenter: parent.horizontalCenter 
                            } 
                            Text { text: "To Do"; color: textMuted; font.family: Theme.font; font.pixelSize: 10 } 
                        }
                    }

                    // Mini Calendar Grid
                    ColumnLayout {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        spacing: 12

                        RowLayout {
                            Layout.fillWidth: true
                            Text { 
                                text: "October 2025"
                                color: textMain
                                font.family: Theme.font
                                font.bold: true
                                font.pixelSize: 14
                                Layout.fillWidth: true 
                            }
                            Text { text: "<   >"; color: textMuted; font.bold: true }
                        }

                        GridLayout {
                            columns: 7
                            rowSpacing: 10; columnSpacing: 10
                            Layout.fillWidth: true
                            
                            Repeater {
                                model: ["Mo","Tu","We","Th","Fr","Sa","Su"]
                                Text { 
                                    text: modelData
                                    color: textMuted
                                    font.family: Theme.font
                                    font.pixelSize: 12
                                    Layout.alignment: Qt.AlignHCenter 
                                }
                            }
                            
                            // Generating 31 days
                            Repeater {
                                model: 31
                                Rectangle {
                                    width: 28; height: 28; radius: 14
                                    color: index === 17 ? accentGreen : "transparent"
                                    Text { 
                                        anchors.centerIn: parent
                                        text: index + 1
                                        color: index === 17 ? bgDark : textMain
                                        font.family: Theme.font
                                        font.pixelSize: 12
                                        font.bold: index === 17
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}