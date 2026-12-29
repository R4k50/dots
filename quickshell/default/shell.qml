import QtQuick
import Quickshell

ShellRoot {
    PanelWindow {
        anchors {
            top: true
            left: true
            right: true
        }

        implicitHeight: 50
        color: "#1e1e2e"

        Text {
            anchors.centerIn: parent
            text: "Hello World!"
            color: "white"
            font.pixelSize: 20
        }
    }
}