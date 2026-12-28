pragma ComponentBehavior: Bound
import Modules.Common
import Quickshell
import Quickshell.Networking
import QtQuick
import Services
import Theme
import Config as C

PopupWindow {
  id: root
  implicitWidth: C.WifiMenuConfig.adapter.width
  implicitHeight: C.WifiMenuConfig.adapter.height
  anchor.window: QsWindow.window
  grabFocus: true

  property var wifiDevice: NetworkSvc.primaryDevice?.type === DeviceType.Wifi ? NetworkSvc.primaryDevice : Networking.devices.values.find(d => d.type === DeviceType.Wifi)

  onVisibleChanged: {
    root.wifiDevice.scannerEnabled = visible
  }
  color: "transparent"


  Rectangle {
    id: content 
    anchors.fill: parent
    color: Colors.fromJson(Colors.adapter.cSurfaceAlpha)
    radius: C.WifiMenuConfig.adapter.radius
    border.width: C.WifiMenuConfig.adapter.borderWidth
    border.color: Colors.adapter.cOutline

    ListView {
      id: list
      anchors.fill: parent
      anchors.margins: C.WifiMenuConfig.adapter.contentMargin
      model: root.wifiDevice?.networks?.values ?? []
      spacing: C.WifiMenuConfig.adapter.itemSpacing
      clip: true
      delegate: Rectangle {
        id: item
        color: modelData.connected ? Colors.adapter.cPrimary : (mouseArea.containsMouse? Colors.adapter.cSurfaceVariant: "transparent")
        required property var modelData
        required property int index
        implicitHeight: childrenRect.height
        implicitWidth: ListView.view.width
        StyledText {
          text: (item.modelData.connected ? "* " : "") + item.modelData.name
          color: item.modelData.connected ? Colors.adapter.cOnPrimary : Colors.adapter.cOnSurface
          width: parent.width
          elide: Text.ElideRight
          leftPadding: C.WifiMenuConfig.adapter.itemSpacing
          rightPadding: C.WifiMenuConfig.adapter.itemSpacing
        }
        MouseArea {
          anchors.fill: parent
          id: mouseArea
          hoverEnabled: true
          onClicked: {
            root.connect(item.modelData)
          }
        }
      }
    }
  }
  TextInputPopup {
    id: passwordDialog
    property var network;
    echoMode: TextInput.Password
    title: "Wifi network" + " '" + (network?.name?? "") + "' " + "requires passkey"
    placeholderText: "Passkey for " + (network?.name?? "")
    onReturnValue: (psk) => {
      network?.connectWithPsk(psk)
      passwordDialog.close()
    }
    onCancel: { 
      passwordDialog.close()
    }
    Connections{
      target: passwordDialog.network ?? null
      function onConnectionFailed(reason){
        if (reason == ConnectionFailReason.NoSecrets) {
          target.forget()
        }
      }
    }
  }
  function pskreq (network: WifiNetwork): bool{
    return (network.security === WifiSecurityType.WpaPsk || network.security === WifiSecurityType.Wpa2Psk || network.security === WifiSecurityType.Sae) && !(network.known)
  }
  function connect(network: WifiNetwork): void {
    if (pskreq(network)) {
      passwordDialog.network = network
      passwordDialog.open()
      root.close()
    } else if (!network.connected) {
      console.log("connecting to " + network.name)
      network.connect()
      root.close()
    }
  }

  function toggle() {visible = !visible}
  function close() {visible = false}
  function open() {visible = true}
} 
