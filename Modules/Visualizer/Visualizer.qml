import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Theme
import Config as C

Scope {
    id: root
    property var values: []
    readonly property color primaryColor: Colors.adapter.cPrimary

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
    interval: C.VisualizerConfig.adapter.retryInterval
    onTriggered: cava.running = true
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
            implicitHeight: C.VisualizerConfig.adapter.height

            Row {
                id: bars
                anchors.fill: parent
                spacing: C.VisualizerConfig.adapter.barSpacing

                Repeater {
                    model: root.values.length

                    Rectangle {
                        required property int index
                        width: (bars.width - bars.spacing * (root.values.length - 1)) / root.values.length
                        height: Math.max(C.VisualizerConfig.adapter.minimumBarHeight, (root.values[index] ?? 0) / C.VisualizerConfig.adapter.inputScale * bars.height)
                        anchors.bottom: parent.bottom
                        radius: C.VisualizerConfig.adapter.barRadius
                        color.r: root.primaryColor.r;
                        color.g: root.primaryColor.g;
                        color.b: root.primaryColor.b;
                        color.a: height == 1 ? 0 : root.primaryColor.a;
                    }
                }
            }
        }
    }
}
