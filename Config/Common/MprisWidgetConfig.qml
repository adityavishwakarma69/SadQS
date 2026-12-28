pragma Singleton

import Quickshell.Io

FileView {
  path: Qt.resolvedUrl("./MprisWidget.json")
  blockLoading: true
  watchChanges: true
  onFileChanged: reload()

  adapter: JsonAdapter {
    property int width: 380
    property int height: 140
    property real radius: 16
    property int borderWidth: 2
    property int coverX: 14
    property int coverY: 14
    property int coverSize: 112
    property int coverSourceSize: 224
    property int detailsMargin: 14
    property int columnSpacing: 10
    property int buttonWidth: 24
    property int buttonFontSize: 18
    property int buttonHitMargin: -4
    property int titleFontSize: 16
    property int artistFontSize: 13
    property int seekHeight: 14
    property int trackHeight: 4
    property int trackRadius: 2
    property int handleSize: 12
    property int handleRadius: 6
    property int controlsSpacing: 28
    property int positionUpdateInterval: 1000
  }
}
