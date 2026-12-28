import QtQuick
import QtQuick.Effects
import Quickshell.Widgets
import Services
import Theme
import Config as C

Row {
  id: root
  leftPadding: C.BarConfig.adapter.widget.padding.x
  rightPadding: C.BarConfig.adapter.widget.padding.x
  topPadding: C.BarConfig.adapter.widget.padding.y
  bottomPadding: C.BarConfig.adapter.widget.padding.y
  spacing: C.BarConfig.adapter.widget.innerMargin.x

  Item {
    id: button
    width: icon.width
    height: icon.height
    implicitWidth: icon.width
    implicitHeight: icon.height

    IconImage {
      id: icon
      source: NotificationSvc.doNotDisturb ? "image://icon/notification-disabled-symbolic" : "image://icon/notification-symbolic"
      implicitSize: C.NotificationWidgetConfig.adapter.iconSize

      MultiEffect {
        anchors.fill: parent
        source: parent
        colorization: 1
        colorizationColor: mouse.containsMouse ? Colors.adapter.cPrimary : Colors.adapter.cOnSurface
      }
    }

    Rectangle {
      visible: NotificationSvc.notifications.values.length > 0
      width: C.NotificationWidgetConfig.adapter.badgeSize
      height: width
      radius: width / 2
      anchors.right: parent.right
      anchors.top: parent.top
      color: Colors.adapter.cPrimary

      Text {
        anchors.centerIn: parent
        text: NotificationSvc.notifications.values.length > C.NotificationWidgetConfig.adapter.badgeMaxCount
          ? C.NotificationWidgetConfig.adapter.badgeMaxCount + "+"
          : NotificationSvc.notifications.values.length
        color: Colors.adapter.cOnPrimary
        font.family: TypographyConfig.adapter.family
        font.pixelSize: TypographyConfig.adapter.size.small
      }
    }

    MouseArea {
      id: mouse
      anchors.fill: parent
      hoverEnabled: true
      onClicked: NotificationSvc.toggleCenter()
    }
  }
}
