import QtQuick
import "../core"

Rectangle {
    id: root
    property string text: "Button"
    signal clicked()

    width: 100
    height: 40
    color: mouseArea.containsMouse ? Theme.accent : Theme.border
    radius: Theme.radius

    Text {
        anchors.centerIn: parent
        text: root.text
        color: Theme.foreground
        font.family: Theme.fontMain
    }

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        hoverEnabled: true
        onClicked: root.clicked()
    }
    
    Behavior on color { ColorAnimation { duration: 150 } }
}