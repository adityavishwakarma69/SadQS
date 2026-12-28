pragma Singleton

import Quickshell.Io

FileView {
  path: Qt.resolvedUrl("./DashboardWidget.json")
  blockLoading: true
  watchChanges: true
  onFileChanged: reload()

  adapter: JsonAdapter {
    property int width: 300
    property int frameHeightExtra: 28
    property real radius: 16
    property int borderWidth: 2
    property int contentInset: 14
    property int columnSpacing: 10
    property int statSpacing: 4
    property int statLabelHeight: 18
    property int statBarHeight: 6
    property int statBarRadius: 3
    property int fontSize: 13
    property int statusFontSize: 14
    property int updateFontSize: 12
    property int maxUpdateRows: 5
    property real warningThreshold: 0.85
  }
}
