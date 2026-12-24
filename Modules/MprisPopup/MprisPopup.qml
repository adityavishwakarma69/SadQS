import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Mpris
import Modules.Common

PanelWindow {
  id: win

  readonly property MprisPlayer player:
    Mpris.players.values.find(p => p.isPlaying) ?? Mpris.players.values[0] ?? null
  readonly property string track:
    player?.trackTitle ? player.trackTitle + "\n" + player.trackArtist : ""

  property string lastShown: ""
  property bool open: false

  // wait for title and artist to both arrive
  onTrackChanged: settle.restart()

  Timer {
    id: settle
    interval: 300
    onTriggered: {
      if (win.track === "" || win.track === win.lastShown || !win.player.isPlaying) return
      win.lastShown = win.track
      win.open = true
      hide.restart()
    }
  }

  Timer {
    id: hide
    interval: 2500
    // stay open while hovered
    onTriggered: hover.hovered ? restart() : win.open = false
  }

  visible: open || content.opacity > 0
  WlrLayershell.layer: WlrLayer.Overlay
  anchors.top: true   // centered horizontally
  margins.top: 20
  exclusiveZone: 0    // don't push windows down
  implicitWidth: 380
  implicitHeight: 140
  color: "transparent"

  Item {
    id: content
    anchors.fill: parent
    opacity: win.open ? 1 : 0
    Behavior on opacity { NumberAnimation { duration: 250 } }

    HoverHandler { id: hover }

    MprisWidget { anchors.fill: parent }
  }
}
