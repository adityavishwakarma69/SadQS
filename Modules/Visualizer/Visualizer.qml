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
    id: cava
    running: true
    command: ["cava", "-p", Quickshell.shellPath("Cava/cava.conf")]
    stdout: SplitParser {
      onRead: data => root.values = data.split(";").filter(s => s !== "").map(Number)
    }
    stderr: SplitParser {
      onRead: data => console.warn("cava:", data)
    }
    onRunningChanged: if (!running) retry.start()
  }

  Timer {
    id: retry
    interval: 2000
    onTriggered: cava.running = true
  }

    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: win
            required property var modelData
            screen: modelData

            WlrLayershell.layer: WlrLayer.Top 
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
                        height: Math.max(1, (root.values[index] ?? 0) / 1000 * bars.height)
                        anchors.bottom: parent.bottom
                        radius: Metrics.visualizer.barRadius
                        color.r: Colors.cPrimary.r;
                        color.g: Colors.cPrimary.g;
                        color.b: Colors.cPrimary.b;
                        color.a: height == 1 ? 0 : 0.3; 
                    }
                }
            }
        }
    }
}
