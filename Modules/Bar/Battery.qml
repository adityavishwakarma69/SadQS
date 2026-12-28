import QtQuick
import QtQuick.Effects
import Quickshell.Services.UPower
import Quickshell.Widgets
import Modules.Common
import Theme
import Config as C

Item {
  id: root
  implicitWidth: content.width
  implicitHeight: content.height
  Row {
    id: content
    leftPadding: C.BarConfig.adapter.widget.padding.x
    rightPadding: C.BarConfig.adapter.widget.padding.x
    topPadding: C.BarConfig.adapter.widget.padding.y
    bottomPadding: C.BarConfig.adapter.widget.padding.y
    property UPowerDevice powerDevice: UPower.displayDevice  
    property bool isBattery: powerDevice.isLaptopBattery
    property var powerState: powerDevice.state;
    spacing: C.BarConfig.adapter.widget.innerMargin.x
    IconImage {
      property int batteryLevel: {
        let level = Math.floor(parent.powerDevice.percentage * C.BarConfig.adapter.battery.levelSteps) * C.BarConfig.adapter.battery.chargedLevel / C.BarConfig.adapter.battery.levelSteps
        return level.toFixed(0)
      }
      property string iconSuffix: {
        if (parent.powerState === UPowerDeviceState.Charging || parent.powerState === UPowerDeviceState.FullyCharged) {
          if(batteryLevel === C.BarConfig.adapter.battery.chargedLevel) return "-charged-symbolic"
          return "-charging-symbolic"
        }
        return "-symbolic"  // discharging
      }
      source: "image://icon/battery-level-" + batteryLevel + iconSuffix
      implicitSize: C.CommonConfig.adapter.iconSizeSmall

      // Color multiplication
      MultiEffect {
        property color effectColor: {
          if (parent.batteryLevel <= C.BarConfig.adapter.battery.lowThreshold) return Colors.adapter.cError
          if (parent.batteryLevel > C.BarConfig.adapter.battery.lowThreshold && content.powerState === UPowerDeviceState.Charging) return Colors.adapter.cError
          return Colors.adapter.cOnSurface
        }
        property real effectWeight: {
          if (parent.batteryLevel <= C.BarConfig.adapter.battery.lowThreshold) return C.BarConfig.adapter.battery.lowEffectWeight
          return C.BarConfig.adapter.battery.chargingEffectWeight
        }
        anchors.fill: parent
        source: parent
        colorization: effectWeight
        colorizationColor: effectColor
      }
    }

    StyledText {
      visible: parent.isBattery
      property color textColor: parent.powerDevice.percentage * C.BarConfig.adapter.battery.chargedLevel <= C.BarConfig.adapter.battery.lowThreshold ? Colors.adapter.cError : Colors.adapter.cOnSurface
      text: (parent.isBattery ? (parent.powerDevice.percentage * C.BarConfig.adapter.battery.percentScale).toFixed(0) + "%" : "")
      color: textColor
    }
  }

  Tooltip{
    id: tooltip
    visible: mouseArea.containsMouse
    onVisibleChanged: {
      if (visible) {
        anchor.rect.x = root.mapToItem(null, 0, 0).x - width/2 + root.width/2
        anchor.rect.y = root.mapToItem(null, 0, 0).y + root.height
      }    
    }
    function formatTime(seconds) {
      let hours = Math.floor(seconds / 3600)
      let minutes = Math.floor((seconds % 3600) / 60)
      let secs = Math.floor(seconds % 60)

      return `${hours}:${String(minutes).padStart(2, '0')}:${String(secs).padStart(2, '0')}`
    }
    tooltipText: {
      if (content.isBattery) {
        if (content.powerDevice?.state === UPowerDeviceState.Charging) return formatTime(content.powerDevice?.timeToFull) + " To Full"
        if (content.powerDevice?.state === UPowerDeviceState.FullyCharged) return "Fully Charged"
        if (content.powerDevice?.state === UPowerDeviceState.Discharging) return formatTime(content.powerDevice?.timeToEmpty) + " To Empty"
      }
      return "NaN"
    }
  }
  MouseArea {
    id: mouseArea
    anchors.fill: parent
    hoverEnabled: true
  }
}
