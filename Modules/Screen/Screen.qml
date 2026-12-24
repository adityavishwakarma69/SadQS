import QtQuick
import Quickshell
import Quickshell.Wayland
import Modules.Common

Variants {
    model: Quickshell.screens

    PanelWindow {
        required property var modelData
        screen: modelData

        WlrLayershell.layer: WlrLayer.Bottom
        anchors {
            top: true
            bottom: true
            left: true
            right: true
        }
        color: "transparent"

        mask: Region {
            regions: [
                Region {
                    item: leftColumn
                },
                Region {
                    item: rightColumn
                }
            ]
        }

        // left column
        Column {
            id: leftColumn
            spacing: 30
            padding: 30

            ClockWidget {}
            DashboardWidget {}
        }

        // right column
        Column {
            id: rightColumn
            spacing: 30
            padding: 30
            anchors.right: parent.right

            MprisWidget {}
            AudioMixerWidget {
              anchors.right: parent.right
              anchors.rightMargin: parent.padding
            }
        }
    }
}
