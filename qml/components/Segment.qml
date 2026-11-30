import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

RowLayout {
    id: segment
    property var options: []
    property string current: ""
    property color accentColor: "#819B9B"
    property color surfaceColor: "#202D25"
    property color textColor: "#D5DED3"
    property color selectedTextColor: "#101713"
    signal picked(string value)

    spacing: 4

    Repeater {
        model: segment.options
        delegate: Rectangle {
            radius: 5
            implicitHeight: 26
            implicitWidth: Math.max(52, label.implicitWidth + 20)
            color: segment.current === modelData.value ? segment.accentColor : segment.surfaceColor
            border.width: 1
            border.color: segment.current === modelData.value ? segment.accentColor : "transparent"
            Label {
                id: label
                anchors.centerIn: parent
                text: modelData.label
                color: segment.current === modelData.value ? segment.selectedTextColor : segment.textColor
                font.pixelSize: 10
            }
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: segment.picked(modelData.value)
            }
        }
    }
}
