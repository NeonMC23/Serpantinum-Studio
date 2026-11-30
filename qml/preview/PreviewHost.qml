import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Item {
    id: host
    property var backend: null
    property string moduleId: ""
    property string face: ""
    property var paletteOverride: ({})
    property var previewState: null
    property bool previewHovered: false
    property bool previewActive: false

    readonly property var info: backend && backend.moduleInfo ? backend.moduleInfo(moduleId) : null
    readonly property bool hasFace: face !== ""
    readonly property string faceUrl: hasFace ? ("file://" + backend.shellRoot + "/quickshell/" + face) : ""
    readonly property bool simulated: backend ? backend.previewPresent : false

    implicitHeight: 170

    Rectangle {
        anchors.fill: parent
        radius: 8
        color: backend ? backend.uiMantle : "#151E19"
        border.width: 1
        border.color: backend ? backend.uiSurfaceAlt : "#29382E"
        clip: true

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 10
            spacing: 6

            RowLayout {
                Layout.fillWidth: true
                Label {
                    text: "PREVIEW"
                    color: backend ? backend.uiSubtext : "#A1B0A0"
                    font.pixelSize: 9
                    font.letterSpacing: 1.4
                }
                Item { Layout.fillWidth: true }
                Label {
                    text: host.simulated ? "live data" : "live / demo data"
                    color: host.simulated ? (backend ? backend.uiGreen : "#78966C") : (backend ? backend.uiYellow : "#B6AD7A")
                    font.pixelSize: 9
                }
            }

            Item {
                Layout.fillWidth: true
                Layout.fillHeight: true

                Loader {
                    id: faceLoader
                    anchors.centerIn: parent
                    active: host.hasFace
                    source: host.hasFace ? host.faceUrl : ""
                    asynchronous: false
                    onStatusChanged: {
                        if (status === Loader.Ready && item) {
                            item.widget = stub;
                            item.width = Qt.binding(function () { return item.implicitWidth; });
                            item.height = Qt.binding(function () { return item.implicitHeight; });
                        }
                    }
                }

                Label {
                    anchors.centerIn: parent
                    visible: !host.hasFace || faceLoader.status === Loader.Error
                    text: !host.hasFace
                        ? "No face available for this module."
                        : "This module could not be rendered in isolation."
                    color: backend ? backend.uiSubtext : "#A1B0A0"
                    font.pixelSize: 11
                    wrapMode: Text.WordWrap
                    width: parent.width - 20
                    horizontalAlignment: Text.AlignHCenter
                }
            }

            Label {
                Layout.fillWidth: true
                text: host.simulated
                    ? "Synthetic states available. Live values remain labelled."
                    : "State simulation requires the preview contract (PR-3); values shown are live or upstream demo values."
                color: backend ? backend.uiSubtext : "#A1B0A0"
                font.pixelSize: 9
                wrapMode: Text.WordWrap
            }
        }
    }

    QtObject {
        id: stub
        property string moduleId: host.moduleId
        property string variant: ""
        property bool isPreview: true
        property bool isCompact: false
        property bool isGrouped: false
        property bool isSolid: false
        property bool distinctPills: false
        property bool moduleActive: true
        property string orientation: "horizontal"
        property var previewState: host.previewState
        property bool previewHovered: host.previewHovered
        property bool previewActive: host.previewActive
        property var paletteOverride: host.paletteOverride
        property var barWindow: QtObject {
            property bool startupCascadeFinished: true
            property bool isStartupReady: true
            property bool isDataReady: true
            property bool fastPollerLoaded: true
            property real barOpacity: 1
            property string barPosition: "top"
            function s(v) { return v; }
            function cs(v) { return v; }
        }
        function s(v) { return v; }
        function cs(v) { return v; }
    }
}
