pragma Singleton
import QtQuick

QtObject {
    property string currentTime: ""

    Timer {
        interval: 1000 // Updates every second
        running: true
        repeat: true
        onTriggered: {
            currentTime = Qt.formatDateTime(new Date(), "hh:mm ap")
        }
    }
}