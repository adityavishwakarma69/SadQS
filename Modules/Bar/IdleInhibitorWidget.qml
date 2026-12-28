import QtQuick
import Quickshell.Wayland
import Quickshell.Widgets
import Theme
import Modules.Common
import Config as C

Item {
  id: root
  property var targetWindow
  property bool active: false
  implicitWidth: icon.implicitWidth + C.BarConfig.adapter.widget.padding.x * 2
  implicitHeight: icon.implicitHeight + C.BarConfig.adapter.widget.padding.y * 2

  IdleInhibitor {
    window: root.targetWindow
    enabled: root.active
  }

  StyledText {
    id: icon
    anchors.centerIn: parent
    text: root.active ? "" : ""
  }

  MouseArea {
    anchors.fill: parent
    hoverEnabled: true
    onClicked: root.active = !root.active
  }
}
