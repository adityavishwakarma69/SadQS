import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Mpris
import Modules.Common
import Config as C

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
    interval: C.MprisPopupConfig.adapter.settleInterval
    onTriggered: {
      if (win.track === "" || win.track === win.lastShown || !win.player.isPlaying) return
      win.lastShown = win.track
      win.open = true
      hide.restart()
    }
  }

  Timer {
    id: hide
    interval: C.MprisPopupConfig.adapter.hideInterval
    // stay open while hovered
    onTriggered: hover.hovered ? restart() : win.open = false
  }

  visible: open || content.opacity > 0
  WlrLayershell.layer: WlrLayer.Overlay
  anchors.top: true   // centered horizontally
  margins.top: C.MprisPopupConfig.adapter.topMargin
  exclusiveZone: 0    // don't push windows down
  implicitWidth: C.MprisWidgetConfig.adapter.width
  implicitHeight: C.MprisWidgetConfig.adapter.height
  color: "transparent"

  Item {
    id: content
    anchors.fill: parent
    opacity: win.open ? 1 : 0
    Behavior on opacity { NumberAnimation { duration: C.MprisPopupConfig.adapter.fadeDuration } }

    HoverHandler { id: hover }

    MprisWidget { anchors.fill: parent }
  }
}
