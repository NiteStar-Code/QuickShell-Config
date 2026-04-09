import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import "core" // Allows this file to see your Theme.qml

PanelWindow {
    id: osdRoot
    
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "osd"
    
    // Anchor the invisible window to the bottom of the screen.
    // By leaving left/right unanchored, Hyprland centers it automatically.
    anchors.bottom: true
    
    width: 300
    height: 200 // Taller invisible window to give the pill room to float
    color: "transparent"
    
    // ── State Variables ───────────────────────────────────────────────────
    property int displayValue: 0
    property string displayIcon: ""
    property color displayColor: Theme.mauve
    property bool isShowing: false
    
    // ── The Trigger Function ──────────────────────────────────────────────
    function show(val, icon, accentColor) {
        displayValue = val
        displayIcon = icon
        displayColor = accentColor
        
        isShowing = true
        hideTimer.restart() 
    }
    
    Timer {
        id: hideTimer
        interval: 2000
        onTriggered: osdRoot.isShowing = false
    }
    
    // ── UI Design ─────────────────────────────────────────────────────────
    Rectangle {
        width: parent.width
        height: 52
        
        // Anchor the pill to the bottom of our invisible 200px window
        anchors.bottom: parent.bottom
        anchors.horizontalCenter: parent.horizontalCenter
        
        // The floating height + the animation!
        // Slides up to 100px when showing, drops down to 80px when hidden
        anchors.bottomMargin: osdRoot.isShowing ? 100 : 80
        Behavior on anchors.bottomMargin { NumberAnimation { duration: 200; easing.type: Easing.OutBack } }
        
        radius: height / 2 
        color: Theme.base
        border.color: Theme.surface0
        border.width: 1
        
        // Smooth fade in and out
        opacity: osdRoot.isShowing ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 200; easing.type: Easing.InOutQuad } }

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 20
            anchors.rightMargin: 20
            spacing: 15
            
            Text {
                text: osdRoot.displayIcon
                color: osdRoot.displayColor
                font.family: Theme.font
                font.pixelSize: 22
                Layout.alignment: Qt.AlignVCenter
            }
            
            Rectangle {
                Layout.fillWidth: true
                height: 8
                radius: 4
                color: Theme.surface0
                
                Rectangle {
                    height: parent.height
                    radius: 4
                    color: osdRoot.displayColor
                    
                    Behavior on width { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }
                    
                    width: {
                        if (isNaN(osdRoot.displayValue)) return 0
                        return Math.max(0, parent.width * (osdRoot.displayValue / 100))
                    }
                }
            }
            
            Text {
                text: osdRoot.displayValue + "%"
                color: Theme.fg
                font.family: Theme.font
                font.pixelSize: 14
                font.weight: Font.DemiBold
                Layout.minimumWidth: 40 
                horizontalAlignment: Text.AlignRight
                Layout.alignment: Qt.AlignVCenter
            }
        }
    }
}