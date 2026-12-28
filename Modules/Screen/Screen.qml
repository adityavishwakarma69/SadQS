import QtQuick
import Quickshell
import Quickshell.Wayland
import Modules.Common
import Config as C

Variants {
    model: Quickshell.screens

    PanelWindow {
        required property var modelData
        screen: modelData

        WlrLayershell.layer: WlrLayer.Bottom
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand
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
            spacing: C.ScreenConfig.adapter.columnSpacing
            padding: C.ScreenConfig.adapter.padding

            ClockWidget {}
            DashboardWidget {}
        }

        // right column
        Column {
            id: rightColumn
            spacing: C.ScreenConfig.adapter.columnSpacing
            padding: C.ScreenConfig.adapter.padding
            anchors.right: parent.right

            MprisWidget {}
            AudioMixerWidget {
              anchors.right: parent.right
              anchors.rightMargin: parent.padding
            }
            StickyNoteWidget{
              anchors.right: parent.right
              anchors.rightMargin: parent.padding
            }
        }
    }
}
