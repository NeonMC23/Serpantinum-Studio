import QtQuick

Rectangle {
    id: toggle
    property bool checked: false
    property color accentColor: "#819B9B"
    property color surfaceColor: "#35463A"
    signal toggled(bool value)

    implicitWidth: 36
    implicitHeight: 20
    radius: 10
    color: checked ? accentColor : surfaceColor

    Rectangle {
        width: 14
        height: 14
        radius: 7
        y: 3
        x: toggle.checked ? toggle.width - width - 3 : 3
        color: toggle.checked ? "#101713" : "#A1B0A0"
        Behavior on x { NumberAnimation { duration: 100 } }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: { toggle.checked = !toggle.checked; toggle.toggled(toggle.checked); }
    }
}
