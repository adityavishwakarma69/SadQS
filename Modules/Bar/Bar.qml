import Quickshell
import QtQuick
import Theme
import Config as C
import Modules.Notification

PanelWindow {

  // bar margin
  margins {
    right: C.BarConfig.adapter.margin.right
    left: C.BarConfig.adapter.margin.left
    top: C.BarConfig.adapter.margin.top
    bottom: C.BarConfig.adapter.margin.bottom
  }

  id: bar

  Rectangle {
    id: root
    anchors.fill: parent
    // bar padding
    anchors.leftMargin: C.BarConfig.adapter.padding.left
    anchors.rightMargin: C.BarConfig.adapter.padding.right
    anchors.topMargin: C.BarConfig.adapter.padding.top
    anchors.bottomMargin: C.BarConfig.adapter.padding.bottom

    color: "transparent"

    // left widgets
    Row {
      anchors.left: parent.left
      anchors.verticalCenter: parent.verticalCenter
      spacing: C.BarConfig.adapter.widget.margin.x
      // widgets
      WorkspacesNiri{}
      WindowNiri{}
    }

    // center widgets
    Row {
      anchors.horizontalCenter: parent.horizontalCenter
      anchors.verticalCenter: parent.verticalCenter
      spacing: C.BarConfig.adapter.widget.margin.x
      // widgets
      IdleInhibitorWidget { targetWindow: bar }
      Clock{}
      NotificationWidget{}
    }

    // right widgets
    Row {
      anchors.right: parent.right
      anchors.verticalCenter: parent.verticalCenter
      spacing: C.BarConfig.adapter.widget.margin.x
      // widgets
      SysTray{}
      Network{parentWindow: bar}
      PwVol{}
      Backlight{}
      Battery{}
    }
    
  }
  NotificationCenter {}

  anchors.top: true
  anchors.right: true
  anchors.left: true
  implicitHeight: C.BarConfig.adapter.height
  color: Colors.fromJson(Colors.adapter.cSurfaceAlpha)
}
