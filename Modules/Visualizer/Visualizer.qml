import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Theme

Scope {
    id: root
    property var values: []

    // one cava instance shared by all monitors
    Process {
        running: true
        command: ["cava", "-p", Quickshell.shellPath("Cava/cava.conf")]
        stdout: SplitParser {
            onRead: data => root.values = data.split(";").filter(s => s !== "").map(Number)
        }
    }

    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: win
            required property var modelData
            screen: modelData

            WlrLayershell.layer: WlrLayer.Bottom
            exclusionMode: ExclusionMode.Ignore
            mask: Region {}   // clicks pass through
            color: "transparent"
            anchors {
                left: true
                right: true
                bottom: true
            }
            implicitHeight: 300

            Row {
                id: bars
                anchors.fill: parent
                spacing: Metrics.visualizer.barSpacing

                Repeater {
                    model: root.values.length

                    Rectangle {
                        required property int index
                        width: (bars.width - bars.spacing * (root.values.length - 1)) / root.values.length
                        height: Math.max(0, (root.values[index] ?? 0) / 1000 * bars.height)
                        anchors.bottom: parent.bottom
                        radius: Metrics.visualizer.barRadius
                        color: Colors.cPrimary;
                    }
                }
            }
        }
    }
}
