pragma Singleton

import Quickshell.Io

FileView {
  path: Qt.resolvedUrl("./TextInputPopup.json")
  blockLoading: true
  watchChanges: true
  onFileChanged: reload()

  adapter: JsonAdapter {
    property int maxMargins: 200
    property int contentMargin: 10
    property real radius: 10
    property real fieldRadius: 5
    property real borderWidth: 1.5
  }
}
