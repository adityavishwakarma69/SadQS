pragma ComponentBehavior: Bound

import Quickshell
import Quickshell.Widgets
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Theme
import Modules.Common
import Config as C

Overlay {
  id: root
  color: "transparent"
  implicitWidth: C.LauncherConfig.adapter.width
  implicitHeight: C.LauncherConfig.adapter.height

  property int contentPadding: C.LauncherConfig.adapter.content.padding
  property int contentSpacing: C.LauncherConfig.adapter.content.margin
  property int iconSize: C.LauncherConfig.adapter.iconSize
  property var apps: DesktopEntries.applications
  onVisibleChanged: {
    if (visible) {
      Qt.callLater(() => searchInput.forceActiveFocus())  
      return
    }
    searchInput.clear()
  }
  Item {
    anchors.fill: parent
    focus: root.visible

    Keys.onEscapePressed: root.close()
  }
  Rectangle {
    id: content
    anchors.fill: parent
    color: Colors.fromJson(Colors.adapter.cSurfaceAlpha)
    opacity: root.visible ? 1 : 0
    scale: root.visible ? 1 : C.LauncherConfig.adapter.closedScale
    border.width: C.LauncherConfig.adapter.borderWidth
    border.color: Colors.adapter.cOutline
    radius: C.LauncherConfig.adapter.radius
    
    Behavior on opacity {
        NumberAnimation { duration: C.LauncherConfig.adapter.animationDuration; easing.type: Easing.OutCirc }
    }
    Behavior on scale {
        NumberAnimation { duration: C.LauncherConfig.adapter.animationDuration; easing.type: Easing.OutCirc }
    }

    ColumnLayout {
      anchors.fill: parent
      anchors.margins: root.contentPadding
      spacing: root.contentSpacing

      // Search input
      TextField {
        id: searchInput
        placeholderText: "Search applications..."
        Layout.fillWidth: true
        bottomPadding: C.LauncherConfig.adapter.field.padding
        topPadding: C.LauncherConfig.adapter.field.padding
        font.pixelSize: TypographyConfig.adapter.size.large
        color: Colors.adapter.cPrimary
        placeholderTextColor: Colors.adapter.cOnSurfaceVariant
        background: Rectangle {
          color: "transparent"
          //border.width: 1
          //border.color: Colors.adapter.cPrimary
          radius: C.LauncherConfig.adapter.field.radius
        }
        // start with first
        property int index: 0
        property var filteredApps: {
          let apps = root.apps.values;
          let search = searchInput.text.trim().toLowerCase();
          let filtered = apps.filter(app => {
            let name = (app.name || "").toLowerCase();
            let description = (app.comment || "").toLowerCase();
            return name.includes(search) || description.includes(search);
          });
          return filtered.sort((a, b) => {
            let nameA = (a.name || "").toLowerCase();
            let nameB = (b.name || "").toLowerCase();
            let descriptionA = (a.comment || "").toLowerCase();
            let descriptionB = (b.comment || "").toLowerCase();
            let rank = app => {
              let nameIndex = (app.name || "").toLowerCase().indexOf(search);
              if (nameIndex >= 0) return nameIndex;
              return 1000 + (app.comment || "").toLowerCase().indexOf(search);
            };
            return rank(a) - rank(b)
              || nameA.localeCompare(nameB)
              || descriptionA.localeCompare(descriptionB);
          });
        }
        onFilteredAppsChanged:{
          index = 0
        }
        Keys.onUpPressed: {
          let newIndex = index - 1;
          if (newIndex >= 0) {
            index = newIndex;
          }
        }
        Keys.onDownPressed: {
          let newIndex = index + 1;
          if (newIndex < filteredApps.length) {
            index = newIndex;
          }
        }
        Keys.onEscapePressed: {
          root.close();  // close the Overlay
        }
        Keys.onReturnPressed: {
          if (filteredApps[index]) root.run(filteredApps[index])
          index = 0
          clear()
          // this must be at last
          root.close();
        }
      }

      // App list
      ScrollView {
        id: scrollView
        Layout.fillWidth: true
        Layout.fillHeight: true
        ScrollBar.vertical.policy: ScrollBar.AlwaysOff
        ScrollBar.horizontal.policy: ScrollBar.AlwaysOff
        topPadding: C.LauncherConfig.adapter.content.padding
        bottomPadding: C.LauncherConfig.adapter.content.padding
        ListView {
          id: listView
          model: searchInput.filteredApps
          spacing: C.LauncherConfig.adapter.content.margin
          clip: true

          Connections {
            target: searchInput
            function onIndexChanged() {
              listView.positionViewAtIndex(searchInput.index, ListView.Contain);
            }
          }

          delegate: Rectangle {
            id: delegate
            required property var modelData
            required property int index
            property bool selected: index === searchInput.index
            width: ListView.view.width
            height: childrenRect.height
            color: mouseArea.containsMouse || selected ? Colors.adapter.cPrimary : "transparent"
            radius: C.LauncherConfig.adapter.content.radius

            /*
            onSelectedChanged: {
              if (selected) {
                ListView.view.positionViewAtIndex(index, ListView.Contain);
              }
            }
            */

            RowLayout {
              Layout.fillWidth: true
              spacing: C.LauncherConfig.adapter.content.margin
              Layout.preferredHeight: childrenRect.height
              Layout.preferredWidth: childrenRect.width
              IconImage {
                source: delegate.modelData.icon ? "image://icon/" + delegate.modelData.icon : "image://icon/application-x-executable"
                implicitSize: C.LauncherConfig.adapter.iconSize
                mipmap: true
                onStatusChanged: {
                  if (status === Image.Error) {
                    source = "image://icon/application-x-executable";
                  }
                }
              }
              StyledText {
                text: delegate.modelData.name
                font.pixelSize: TypographyConfig.adapter.size.large
                color: mouseArea.containsMouse || delegate.selected ? Colors.adapter.cOnPrimary : Colors.adapter.cOnSurface
              }
            }
            MouseArea {
              id: mouseArea
              anchors.fill: parent
              hoverEnabled: true
              onClicked: {
                root.close();
                root.run(delegate.modelData)
                searchInput.index = 0
                searchInput.clear()
              }
            }
          }
        }
      }
    }
  }
  function run(app : DesktopEntry) {
    var args = []
    if (app.runInTerminal) {
      // TODO : foot -> config.term
      args = args.concat(["foot", "-e"])
    }
    args = args.concat(app.command)
    Quickshell.execDetached({
      command: args,
      workingDirectory: app.workingDirectory !== "" ? app.workingDirectory : Quickshell.env("HOME"),
    });
  }
}
