pragma Singleton

import Quickshell.Io

FileView {
  path: Qt.resolvedUrl("./MprisPopup.json")
  blockLoading: true
  watchChanges: true
  onFileChanged: reload()

  adapter: JsonAdapter {
    property int settleInterval: 300
    property int hideInterval: 2500
    property int topMargin: 20
    property int fadeDuration: 250
  }
}
