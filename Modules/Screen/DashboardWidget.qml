import QtQuick
import Theme
import Config as C
import Services

Rectangle {
  id: root
  implicitWidth: C.DashboardWidgetConfig.adapter.width
  implicitHeight: col.implicitHeight + C.DashboardWidgetConfig.adapter.frameHeightExtra
  radius: C.DashboardWidgetConfig.adapter.radius
  color: Colors.fromJson(Colors.adapter.cSurfaceContainerAlpha)
  border.width: C.DashboardWidgetConfig.adapter.borderWidth
  border.color: Colors.adapter.cOutlineVariant

  readonly property var stats: SystemStatisticsSvc

  component Stat: Column {
    property string label
    property string valueText
    property real value
    width: parent.width
    spacing: C.DashboardWidgetConfig.adapter.statSpacing

    Item {
      width: parent.width
      height: C.DashboardWidgetConfig.adapter.statLabelHeight
      Text { text: label; color: Colors.adapter.cOnSurface; font.pixelSize: C.DashboardWidgetConfig.adapter.fontSize }
      Text { anchors.right: parent.right; text: valueText; color: Colors.adapter.cOnSurfaceVariant; font.pixelSize: C.DashboardWidgetConfig.adapter.fontSize }
    }

    Rectangle {
      width: parent.width
      height: C.DashboardWidgetConfig.adapter.statBarHeight
      radius: C.DashboardWidgetConfig.adapter.statBarRadius
      color: Colors.adapter.cSurfaceVariant

      Rectangle {
        width: parent.width * Math.max(0, Math.min(1, value))
        height: parent.height
        radius: C.DashboardWidgetConfig.adapter.statBarRadius
        color: value > C.DashboardWidgetConfig.adapter.warningThreshold ? Colors.adapter.cError : Colors.adapter.cPrimary
      }
    }
  }

  Column {
    id: col
    x: C.DashboardWidgetConfig.adapter.contentInset
    y: C.DashboardWidgetConfig.adapter.contentInset
    width: parent.width - C.DashboardWidgetConfig.adapter.contentInset * 2
    spacing: C.DashboardWidgetConfig.adapter.columnSpacing

    Stat { label: "CPU"; value: root.stats.cpu; valueText: Math.round(root.stats.cpu * 100) + "%" }
    Stat { label: "Memory"; value: root.stats.memory; valueText: Math.round(root.stats.memory * 100) + "%" }
    Stat { label: "Disk /"; value: root.stats.disk; valueText: Math.round(root.stats.disk * 100) + "%" }
    Stat { label: "CPU temp"; value: root.stats.temperature / 100; valueText: root.stats.temperature ? Math.round(root.stats.temperature) + " °C" : "n/a" }

    Text {
      text: root.stats.checkingUpdates ? "Checking for updates..."
        : root.stats.updateError || (root.stats.updates.length ? root.stats.updates.length + " updates available" : "System up to date")
      color: root.stats.updateError ? Colors.adapter.cError : Colors.adapter.cPrimary
      font.pixelSize: C.DashboardWidgetConfig.adapter.statusFontSize
      font.bold: true

      MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.stats.refreshUpdates()
      }
    }

    Repeater {
      model: root.stats.updates.slice(0, C.DashboardWidgetConfig.adapter.maxUpdateRows)

      Text {
        required property string modelData
        width: col.width
        elide: Text.ElideRight
        text: modelData
        color: Colors.adapter.cOnSurfaceVariant
        font.pixelSize: C.DashboardWidgetConfig.adapter.updateFontSize
      }
    }
  }
}
