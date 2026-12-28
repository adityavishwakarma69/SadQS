pragma Singleton

import Quickshell.Io

FileView {
  path: Qt.resolvedUrl("./Bar.json")
  blockLoading: true
  watchChanges: true
  onFileChanged: reload()

  adapter: JsonAdapter {
    property int height: 30
    property JsonObject padding: JsonObject {
      property int left: 5
      property int right: 5
      property int top: 0
      property int bottom: 0
    }
    property JsonObject margin: JsonObject {
      property int left: 0
      property int right: 0
      property int top: 0
      property int bottom: 0
    }
    property JsonObject widget: JsonObject {
      property JsonObject margin: JsonObject {
        property int x: 6
        property int y: 0
      }
      property JsonObject innerMargin: JsonObject {
        property int x: 4
        property int y: 0
      }
      property JsonObject padding: JsonObject {
        property int x: 4
        property int y: 0
      }
    }
    property JsonObject network: JsonObject {
      property real signalWeak: 0.3
      property real signalOkay: 0.6
      property real signalGood: 0.8
      property real signalExcellent: 1
      property int percentScale: 100
      property int menuBottomOffset: 5
      property int routePollInterval: 200
    }
    property JsonObject battery: JsonObject {
      property int levelSteps: 10
      property int lowThreshold: 20
      property int chargedLevel: 100
      property int percentScale: 100
      property real chargingEffectWeight: 0.3
      property real lowEffectWeight: 1
    }
    property JsonObject brightness: JsonObject {
      property int minimum: 10
      property int percentScale: 100
      property int offThreshold: 10
      property int lowThreshold: 30
      property int mediumThreshold: 60
      property real wheelStep: 0.01
      property int pollInterval: 1000
    }
    property JsonObject volume: JsonObject {
      property real lowThreshold: 0.2
      property real mediumThreshold: 0.5
      property real wheelStep: 0.01
      property int percentScale: 100
    }
    property int windowTitleMaxWidth: 300
  }
}
