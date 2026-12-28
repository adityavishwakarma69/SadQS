pragma Singleton

import Quickshell.Io

FileView {
  path: Qt.resolvedUrl("./Wallpaper.json")
  blockLoading: true
  watchChanges: true
  onFileChanged: reload()

  adapter: JsonAdapter {
    property real previewWidthRatio: 0.8
    property real previewHeightRatio: 0.8
    property int cellWidth: 260
    property int cellHeight: 160
    property int tileInset: 12
    property int borderWidth: 3
    property int imageMargin: 3
    property int sourceWidth: 500
    property int emptyFontSize: 18
    property real matugenOpacity: 0.8
    property int matugenSourceColorIndex: 1
  }
}
