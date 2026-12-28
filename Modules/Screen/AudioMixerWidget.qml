import QtQuick
import Quickshell.Services.Pipewire
import Theme
import Config as C

Rectangle {
  id: root
  implicitWidth: C.AudioMixerWidgetConfig.adapter.width
  implicitHeight: col.implicitHeight + C.AudioMixerWidgetConfig.adapter.frameHeightExtra
  radius: C.AudioMixerWidgetConfig.adapter.radius
  color: Colors.fromJson(Colors.adapter.cSurfaceContainerAlpha)
  border.width: C.AudioMixerWidgetConfig.adapter.borderWidth
  border.color: Colors.adapter.cOutlineVariant

  // apps currently connected to the default output
  PwNodeLinkTracker {
    id: links
    node: Pipewire.defaultAudioSink
  }

  component MixerRow: Column {
    id: row
    property PwNode node
    property string label
    property string icon: "\uf028"
    property string mutedIcon: "\uf026"
    readonly property real volume: node?.audio?.volume ?? 0
    readonly property bool muted: node?.audio?.muted ?? false

    width: parent.width
    spacing: C.AudioMixerWidgetConfig.adapter.rowSpacing
    visible: node !== null

    // needed before volume and mute can be read or set
    PwObjectTracker { objects: row.node ? [row.node] : [] }

    Text {
      width: parent.width
      elide: Text.ElideRight
      textFormat: Text.PlainText
      text: row.label
      color: Colors.adapter.cOnSurface
      font.pixelSize: C.AudioMixerWidgetConfig.adapter.labelFontSize
    }

    Row {
      width: parent.width
      spacing: C.AudioMixerWidgetConfig.adapter.controlsSpacing

      Text {
        width: C.AudioMixerWidgetConfig.adapter.iconWidth
        anchors.verticalCenter: parent.verticalCenter
        text: row.muted ? row.mutedIcon : row.icon
        font.pixelSize: C.AudioMixerWidgetConfig.adapter.iconFontSize
        color: row.muted ? Colors.adapter.cError : Colors.adapter.cPrimary

        MouseArea {
          anchors.fill: parent
          cursorShape: Qt.PointingHandCursor
          onClicked: if (row.node?.audio) row.node.audio.muted = !row.muted
        }
      }

      Item {
        width: row.width - C.AudioMixerWidgetConfig.adapter.iconWidth - C.AudioMixerWidgetConfig.adapter.valueWidth - C.AudioMixerWidgetConfig.adapter.controlsSpacing * 2
        height: C.AudioMixerWidgetConfig.adapter.sliderHeight

        Rectangle {
          anchors.verticalCenter: parent.verticalCenter
          width: parent.width
          height: C.AudioMixerWidgetConfig.adapter.meterHeight
          radius: C.AudioMixerWidgetConfig.adapter.meterRadius
          color: Colors.adapter.cSurfaceVariant

          Rectangle {
            width: parent.width * Math.min(1, row.volume)
            height: parent.height
            radius: C.AudioMixerWidgetConfig.adapter.meterRadius
            color: row.muted ? Colors.adapter.cOutline : Colors.adapter.cPrimary
          }
        }

        MouseArea {
          anchors.fill: parent
          cursorShape: Qt.PointingHandCursor

          function set(x) {
            if (row.node?.audio) row.node.audio.volume = Math.max(0, Math.min(1, x / width))
          }

          onPressed: mouse => set(mouse.x)
          onPositionChanged: mouse => set(mouse.x)
          onWheel: wheel => set((row.volume + Math.sign(wheel.angleDelta.y) * C.AudioMixerWidgetConfig.adapter.wheelStep) * width)
        }
      }

      Text {
        width: C.AudioMixerWidgetConfig.adapter.valueWidth
        anchors.verticalCenter: parent.verticalCenter
        horizontalAlignment: Text.AlignRight
        text: Math.round(row.volume * 100) + "%"
        color: Colors.adapter.cOnSurfaceVariant
        font.pixelSize: C.AudioMixerWidgetConfig.adapter.valueFontSize
      }
    }
  }

  Column {
    id: col
    x: C.AudioMixerWidgetConfig.adapter.contentInset
    y: C.AudioMixerWidgetConfig.adapter.contentInset
    width: parent.width - C.AudioMixerWidgetConfig.adapter.contentInset * 2
    spacing: C.AudioMixerWidgetConfig.adapter.columnSpacing

    MixerRow {
      node: Pipewire.defaultAudioSink
      label: "Output"
    }

    MixerRow {
      node: Pipewire.defaultAudioSource
      label: "Microphone"
      icon: "\uf130"
      mutedIcon: "\uf131"
    }

    Repeater {
      model: links.linkGroups

      MixerRow {
        required property PwLinkGroup modelData
        node: modelData.source
        label: node?.properties["application.name"] ?? node?.description ?? node?.name ?? ""
      }
    }
  }
}
