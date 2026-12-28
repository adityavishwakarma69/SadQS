import QtQuick
import QtQuick.Effects
import Quickshell.Widgets
import Modules.Common
import Quickshell.Services.Pipewire
import Theme
import Config as C

Item {
  id: root
  implicitHeight: content.height
  implicitWidth: content.width

  PwObjectTracker{
    objects: [Pipewire.defaultAudioSink]
  }
  property var sink: Pipewire.defaultAudioSink
  property bool muted: sink ? sink.audio.muted : false
  property real volume: sink ? sink.audio.volume : 0
  Row {
    id: content
    leftPadding: C.BarConfig.adapter.widget.padding.x
    rightPadding: C.BarConfig.adapter.widget.padding.x
    topPadding: C.BarConfig.adapter.widget.padding.y
    bottomPadding: C.BarConfig.adapter.widget.padding.y

    spacing: C.BarConfig.adapter.widget.innerMargin.x

    IconImage {
      source: {
        if (root.muted) return "image://icon/audio-volume-muted"
        if (root.volume <= C.BarConfig.adapter.volume.lowThreshold) return "image://icon/audio-volume-low"
        if (root.volume <= C.BarConfig.adapter.volume.mediumThreshold) return "image://icon/audio-volume-medium"
        if (root.volume <= 1) return "image://icon/audio-volume-high"
      }
      implicitSize: C.CommonConfig.adapter.iconSizeSmall
      MultiEffect {
        anchors.fill: parent
        source: parent
        colorization: 1
        colorizationColor: root.muted ? Colors.adapter.cError : Colors.adapter.cOnSurface
      }
    }

    StyledText {
      text: Math.round(root.volume * C.BarConfig.adapter.volume.percentScale) + "%"
      color: root.muted ? Colors.adapter.cError : Colors.adapter.cOnSurface
    }
  }
  MouseArea {
    anchors.fill: parent
    onWheel: (wheel) => {
      const step = (wheel.angleDelta.y > 0 ? C.BarConfig.adapter.volume.wheelStep : -C.BarConfig.adapter.volume.wheelStep)
      root.sink.audio.volume = root.volume + step
    }
    onClicked: {
      root.sink.audio.muted = !root.sink.audio.muted 
    }
  }
}
