import QtQuick
import Quickshell.Services.Pipewire
import Theme

Rectangle {
  id: root
  implicitWidth: 300
  implicitHeight: col.implicitHeight + 28
  radius: 16
  color: Colors.cSurfaceContainerAlpha
  border.width: 2
  border.color: Colors.cOutlineVariant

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
    spacing: 4
    visible: node !== null

    // needed before volume and mute can be read or set
    PwObjectTracker { objects: row.node ? [row.node] : [] }

    Text {
      width: parent.width
      elide: Text.ElideRight
      textFormat: Text.PlainText
      text: row.label
      color: Colors.cOnSurface
      font.pixelSize: 13
    }

    Row {
      width: parent.width
      spacing: 8

      Text {
        width: 20
        anchors.verticalCenter: parent.verticalCenter
        text: row.muted ? row.mutedIcon : row.icon
        font.family: "Symbols Nerd Font"
        font.pixelSize: 16
        color: row.muted ? Colors.cError : Colors.cPrimary

        MouseArea {
          anchors.fill: parent
          cursorShape: Qt.PointingHandCursor
          onClicked: if (row.node?.audio) row.node.audio.muted = !row.muted
        }
      }

      Item {
        width: row.width - 20 - 40 - 16
        height: 16

        Rectangle {
          anchors.verticalCenter: parent.verticalCenter
          width: parent.width
          height: 6
          radius: 3
          color: Colors.cSurfaceVariant

          Rectangle {
            width: parent.width * Math.min(1, row.volume)
            height: parent.height
            radius: 3
            color: row.muted ? Colors.cOutline : Colors.cPrimary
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
          onWheel: wheel => set((row.volume + Math.sign(wheel.angleDelta.y) * 0.05) * width)
        }
      }

      Text {
        width: 40
        anchors.verticalCenter: parent.verticalCenter
        horizontalAlignment: Text.AlignRight
        text: Math.round(row.volume * 100) + "%"
        color: Colors.cOnSurfaceVariant
        font.pixelSize: 12
      }
    }
  }

  Column {
    id: col
    x: 14
    y: 14
    width: parent.width - 28
    spacing: 12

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
