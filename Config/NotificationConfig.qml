pragma Singleton

import Quickshell.Io

FileView {
  path: Qt.resolvedUrl("./Notification.json")
  blockLoading: true
  watchChanges: true
  onFileChanged: reload()

  adapter: JsonAdapter {
    property JsonObject card: JsonObject {
      property int width: 360
      property int maxTextWidth: 300
      property int padding: 12
      property int spacing: 8
      property real radius: 12
      property real borderWidth: 1.5
      property int contentSpacing: 8
      property int iconSize: 32
      property int popupDuration: 6000
      property int popupSpacing: 10
      property int popupMargin: 40
      property string anchor: "top-center"
      property int enterDuration: 180
      property int exitDuration: 160
      property real closedScale: 0.96
      property int closedYOffset: 8
      property int maxPopupCards: 4
      property int textSpacing: 2
      property JsonObject action: JsonObject {
        property int padding: 5
        property int radius: 5
      }
    }
    property JsonObject center: JsonObject {
      property int width: 440
      property int height: 560
      property int headerSpacing: 12
      property string anchor: "top-center"
      property int marginX: 24
      property int marginY: 40
      property int toggleSpacing: 8
      property int toggleHeight: 68
      property int togglePadding: 8
      property int toggleIconSize: 20
      property real toggleRadius: 10
      property int enterDuration: 180
      property int exitDuration: 140
      property real closedScale: 0.94
    }
  }
}
