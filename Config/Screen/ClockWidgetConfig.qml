pragma Singleton

import Quickshell.Io

FileView {
  path: Qt.resolvedUrl("./ClockWidget.json")
  blockLoading: true
  watchChanges: true
  onFileChanged: reload()

  adapter: JsonAdapter {
    property real radius: 10
    property int borderWidth: 2
    property int padding: 10
    property int columnSpacing: 0
    property int timeFontSize: 96
    property int dateFontSize: 22
  }
}
