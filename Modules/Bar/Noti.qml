import QtQuick
import Modules.Common
import Modules.Notification
import Quickshell
import Theme

StyledText {
  leftPadding: Metrics.bar.widget.padding.x
  rightPadding: Metrics.bar.widget.padding.x
  topPadding: Metrics.bar.widget.padding.y
  bottomPadding: Metrics.bar.widget.padding.y 
  text: center.centerOpen ? "󰂚" : ""
  Notification{
    id: center
    function toggle(){
      centerOpen = !centerOpen
    }
  }
  MouseArea {
    anchors.fill: parent
    onClicked: center.toggle() 
  }
}

