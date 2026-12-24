import QtQuick
import Quickshell
import Theme

Item {
    implicitWidth: column.implicitWidth
    implicitHeight: column.implicitHeight

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    Rectangle {
      color: Colors.cSurfaceContainerAlpha;
      width: childrenRect.width
      height: childrenRect.height
      radius: 10
      border.width: 2
      border.color: Colors.cOutlineVariant
        Column {
            id: column
            spacing: 0
            padding: 10

            Text {
                text: Qt.formatDateTime(clock.date, "HH:mm")
                color: Colors.cPrimary
                font.pixelSize: 96
                font.bold: true
            }

            Text {
                text: Qt.formatDateTime(clock.date, "dddd, d MMMM")
                color: Colors.cOnSurface
                font.pixelSize: 22
            }
        }
    }
}
