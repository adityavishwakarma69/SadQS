import QtQuick
import Quickshell
import Theme
import Config as C

Item {
    implicitWidth: column.implicitWidth
    implicitHeight: column.implicitHeight

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    Rectangle {
      color: Colors.fromJson(Colors.adapter.cSurfaceContainerAlpha);
      width: childrenRect.width
      height: childrenRect.height
      radius: C.ClockWidgetConfig.adapter.radius
      border.width: C.ClockWidgetConfig.adapter.borderWidth
      border.color: Colors.adapter.cOutlineVariant
        Column {
            id: column
            spacing: C.ClockWidgetConfig.adapter.columnSpacing
            padding: C.ClockWidgetConfig.adapter.padding

            Text {
                text: Qt.formatDateTime(clock.date, "HH:mm")
                color: Colors.adapter.cPrimary
                font.pixelSize: C.ClockWidgetConfig.adapter.timeFontSize
                font.bold: true
            }

            Text {
                text: Qt.formatDateTime(clock.date, "dddd, d MMMM")
                color: Colors.adapter.cOnSurface
                font.pixelSize: C.ClockWidgetConfig.adapter.dateFontSize
            }
        }
    }
}
