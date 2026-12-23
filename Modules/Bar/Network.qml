import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Networking
import Quickshell.Widgets
import Theme
import Services
import Modules.Common

Item {
  id: root
  required property var parentWindow; 
  implicitHeight: content.height
  implicitWidth: content.width

  property var primaryDevice: NetworkSvc?.primaryDevice
  property var deviceType: primaryDevice?.type
  property var connectedNetwork: root.primaryDevice?.networks?.values.find(n => n.connected)

  Row {
    id: content
    leftPadding: Metrics.bar.widget.padding.x
    rightPadding: Metrics.bar.widget.padding.x
    topPadding: Metrics.bar.widget.padding.y
    bottomPadding: Metrics.bar.widget.padding.y 
    spacing: Metrics.bar.widget.innerMargin.x

    IconImage {
      source : {
        if (!root.connectedNetwork) return "image://icon/network-offline"
        if (root.deviceType === DeviceType.Wifi){
          if (root.connectedNetwork?.signalStrength == 0 ) return "image://icon/network-wireless-signal-none"
          if (root.connectedNetwork?.signalStrength <= 0.3 ) return "image://icon/network-wireless-signal-weak"
          if (root.connectedNetwork?.signalStrength <= 0.6 ) return "image://icon/network-wireless-signal-ok"
          if (root.connectedNetwork?.signalStrength <= 0.8 ) return "image://icon/network-wireless-signal-good"
          if (root.connectedNetwork?.signalStrength <= 1 ) return "image://icon/network-wireless-signal-excellent"
        }
        if(root.deviceType === DeviceType.Wired) {
          return "image://icon/network-wired"
        }
      }
      implicitSize: Metrics.iconSizeSmall
      MultiEffect {
        anchors.fill: parent
        source: parent
        colorization: 1
        colorizationColor: Colors.cOnSurface
      }
    }

    StyledText{
      text: {
        if (!root.connectedNetwork) return "No Route"
        if (root.deviceType === DeviceType.Wifi) return Math.round((root.connectedNetwork?.signalStrength??0) * 100) + "%"
        if (root.deviceType === DeviceType.Wired) return "ETH"
        return ""
      }
      visible: text !== ""
    }
  }
  WifiMenu{
    id: menu
    anchor.window: root.parentWindow
  }
  Tooltip {
    id: tooltip
    visible: mouseArea.containsMouse
    onVisibleChanged: {
      if (visible) {
        anchor.rect.x = root.mapToItem(null, 0, 0).x - tooltip.width/2 + root.width/2
        anchor.rect.y = root.mapToItem(null, 0, 0).y + root.height
      }    
    }
    tooltipText: {
      if(root.deviceType === DeviceType.Wifi) return root.primaryDevice?.networks.values.find(n => n.connected)?.name ?? "Not Connected"
      if (root.deviceType === DeviceType.Wired) return root.primaryDevice?.name ?? "NaN"    
      return "NaN"
    }
  }
  MouseArea {
    id: mouseArea
    anchors.fill:parent
    hoverEnabled: true
    onClicked: (mouse) => {
      menu.anchor.rect.x = mapToItem(null, 0, 0).x - menu.width/2 + root.width/2
      menu.anchor.rect.y = mapToItem(root, 0, 0).y + root.parentWindow.height + 5
      menu.toggle()
    }
  }
}
