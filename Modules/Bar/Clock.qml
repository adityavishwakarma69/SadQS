import QtQuick
import Modules.Common
import Quickshell
import Theme
import Config as C

StyledText {
  id: root
  leftPadding: C.BarConfig.adapter.widget.padding.x
  rightPadding: C.BarConfig.adapter.widget.padding.x
  topPadding: C.BarConfig.adapter.widget.padding.y
  bottomPadding: C.BarConfig.adapter.widget.padding.y
  text: Qt.formatDateTime(clock.date, "hh:mm AP")
  SystemClock {
    id: clock
    precision: SystemClock.Seconds
  }
  Tooltip{
    id: tooltip
    tooltipText: Qt.formatDateTime(clock.date, "dddd, dd of MMMM HH:mm:ss t") 
    visible: mouseArea.containsMouse
    onVisibleChanged: {
      if (visible) {
        anchor.rect.x = root.mapToItem(null, 0, 0).x - tooltip.width/2 + root.width/2
        anchor.rect.y = root.mapToItem(null, 0, 0).y + root.height
      }    
    }
  }
  MouseArea {
    id: mouseArea
    anchors.fill: parent
    hoverEnabled: true
  }
}

