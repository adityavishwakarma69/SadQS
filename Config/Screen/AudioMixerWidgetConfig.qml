pragma Singleton

import Quickshell.Io

FileView {
  path: Qt.resolvedUrl("./AudioMixerWidget.json")
  blockLoading: true
  watchChanges: true
  onFileChanged: reload()

  adapter: JsonAdapter {
    property int width: 300
    property int frameHeightExtra: 28
    property real radius: 16
    property int borderWidth: 2
    property int contentInset: 14
    property int columnSpacing: 12
    property int rowSpacing: 4
    property int controlsSpacing: 8
    property int iconWidth: 20
    property int iconFontSize: 16
    property int sliderHeight: 16
    property int meterHeight: 6
    property int meterRadius: 3
    property int valueWidth: 40
    property int valueFontSize: 12
    property int labelFontSize: 13
    property real wheelStep: 0.05
  }
}
