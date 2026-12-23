import QtQuick
import Modules.Common
import Quickshell
import Theme

StyledText {
  id: root
  leftPadding: Metrics.bar.widget.padding.x
  rightPadding: Metrics.bar.widget.padding.x
  topPadding: Metrics.bar.widget.padding.y
  bottomPadding: Metrics.bar.widget.padding.y 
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

