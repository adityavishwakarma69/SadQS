import QtQuick
import QtQuick.Effects
import Quickshell.Widgets
import Modules.Common
import Services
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

    property int percent: ((BrightnessSvc.brightness / BrightnessSvc.maxBrightness) * C.BarConfig.adapter.brightness.percentScale).toFixed(0)

    spacing: C.BarConfig.adapter.widget.innerMargin.x

    IconImage {
      source: {
        if (parent.percent <= C.BarConfig.adapter.brightness.offThreshold) return "image://icon/display-brightness-off-symbolic"
        if (parent.percent <= C.BarConfig.adapter.brightness.lowThreshold) return "image://icon/display-brightness-low-symbolic"
        if (parent.percent <= C.BarConfig.adapter.brightness.mediumThreshold) return "image://icon/display-brightness-medium-symbolic"
        return "image://icon/display-brightness-high-symbolic"
      }
      implicitSize: C.CommonConfig.adapter.iconSizeSmall

      MultiEffect {
        anchors.fill: parent
        source: parent
        colorization: 1
        colorizationColor: Colors.adapter.cOnSurface
      }
    }

    StyledText {
      text: parent.percent + "%"
    }
  }
  MouseArea {
    anchors.fill: parent
    onWheel: (event) => {
      const step = Math.round(BrightnessSvc.maxBrightness * C.BarConfig.adapter.brightness.wheelStep) * (event.angleDelta.y > 0 ? 1 : -1)
      const newBrightness = (BrightnessSvc.brightness + step) * C.BarConfig.adapter.brightness.percentScale / BrightnessSvc.maxBrightness
      if (newBrightness.toFixed(0) >= C.BarConfig.adapter.brightness.minimum) BrightnessSvc.setBrightness(step)
    }
  }
}
