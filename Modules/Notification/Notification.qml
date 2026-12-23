pragma ComponentBehavior: Bound
import Quickshell
import Quickshell.Widgets
import Quickshell.Services.Notifications
import Quickshell.Wayland
import Quickshell.Io
import QtQuick
import QtQuick.Layouts
import QtQml.Models
import Modules.Common
import Theme

Scope {
  id: root
  property bool centerOpen: false
  ListModel {id: history}
  IpcHandler {
    target: "notification-center"
    function toggle(): void {root.centerOpen = !root.centerOpen}
    function open(): void {root.centerOpen = true}
    function close(): void {root.centerOpen = false}
  }

  // server
  NotificationServer {
    id: server
    actionsSupported: true
    bodySupported: true
    imageSupported: true
    onNotification: (n) => {
      n.tracked = true
      history.insert(0, {
        "summary": n.summary, 
        "body": n.body,
        "appName": n.appName,
        "appIcon": n.appIcon,
        "urgency": n.urgency,
        "time": Qt.formatDateTime(new Date(), "HH:mm")
      })
    }
  }

  // notification center
  PanelWindow {
    id: center
    visible: root.centerOpen
    implicitWidth: Math.max(1, centerRect.width)
    implicitHeight: Math.max(1, centerRect.height)
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
    Item {
      focus: root.centerOpen
      Keys.onEscapePressed :{
        root.centerOpen = false
      }
    }
    anchors {top: true; bottom: true} // only wanted to set top anchor but this some how solves the issue
    margins {top: 5}
    color: "transparent"
    Rectangle {
      id: centerRect
      width: childrenRect.width
      height: childrenRect.height
      color: Colors.cSurfaceAlpha
      border.color: Colors.cPrimaryFixed
      radius: 10
      border.width: 1.5
      ColumnLayout {
        Item {
          implicitWidth: Math.max(title.width + clear.width, parent.width)
          implicitHeight: Math.max(title.height, clear.height)
          StyledText {
            id: title
            anchors.left: parent.left
            padding: 10
            text: "Notifications"
            font.pixelSize: Typography.font.size.large
            color: Colors.cPrimary
          }
          StyledText {
            anchors.right: parent.right
            id: clear
            padding: 10
            text: "Clear"
            font.pixelSize: Typography.font.size.large
            color: clearArea.containsMouse?  Colors.cOnPrimary : Colors.cError
            Rectangle {
              implicitHeight: parent.implicitHeight - parent.padding
              implicitWidth: parent.implicitWidth - parent.padding
              anchors.horizontalCenter: parent.horizontalCenter
              anchors.verticalCenter: parent.verticalCenter
              radius: 5
              color: clearArea.containsMouse ? Colors.cPrimary : "transparent"
              z: -1
            }
            MouseArea {
              id: clearArea
              hoverEnabled: true
              anchors.fill: parent
              onClicked: history.clear()
            }
          }
        }
        Rectangle {
          id: historyRect
          implicitWidth: childrenRect.width + (childrenRect.width===0?0:1)*10*2
          implicitHeight: childrenRect.height + (childrenRect.height===0?0:1)*10*2
          color: "transparent"
          ListView {
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.margins: 10
            width: contentItem.childrenRect.width
            height: Math.min(contentItem.height, 300)
            spacing: 5
            clip: true
            model: history
            delegate: Rectangle {
              id: histroyCard
              required property var modelData
              required property int index
              width: childrenRect.width
              height: childrenRect.height
              color: Colors.cSurfaceAlpha
              radius: Metrics.notification.card.radius
              border.width: Metrics.notification.card.borderWidth
              border.color: modelData.urgency === NotificationUrgency.Critical ? Colors.cError : Colors.cPrimaryFixed
              Row {
                padding: Metrics.notification.card.padding
                spacing: Metrics.notification.card.contentSpacing
                IconImage {
                  implicitSize: visible ? centerTextCol.height : 0
                  source: histroyCard.modelData.appIcon
                  visible: histroyCard.modelData.appIcon.trim() !== ""
                  mipmap: true
                }
                Column {
                  id: centerTextCol
                  StyledText {
                    id: histSummary
                    text: histroyCard.modelData.summary
                    font.pixelSize: Typography.font.size.large
                    font.bold: true
                    color: modelData.urgency === NotificationUrgency.Critical ? Colors.cError : Colors.cPrimary
                    width: Metrics.notification.card.maxTextWidth
                    wrapMode: Text.Wrap
                    StyledText {
                      anchors.right: parent.right
                      text: " X "
                      color: closeArea.containsMouse?  Colors.cOnPrimary : Colors.cError
                      Rectangle {
                        anchors.fill: parent
                        color: closeArea.containsMouse ? Colors.cPrimary : "transparent"
                        radius: 5
                        z: -1
                      }
                      MouseArea {
                        id: closeArea
                        hoverEnabled: true
                        anchors.fill: parent
                        onClicked: history.remove(histroyCard.index)
                      }
                    }
                  }
                  StyledText {
                    id: histBody
                    text: histroyCard.modelData.body
                    font.pixelSize: Typography.font.size.normal
                    color: modelData.urgency === NotificationUrgency.Critical ? Colors.cError : Colors.cPrimaryFixed
                    wrapMode: Text.Wrap
                    width: Math.min(Metrics.notification.card.maxTextWidth, implicitWidth)
                  }
                }
              }
            }
          }
        }
      }
    }
  }

  // notification cards
  PanelWindow {
    id: popupPanel
    anchors {top: true; right: true}
    margins {top: 10; right: 10}
    implicitWidth: Math.max(1, col.width)
    implicitHeight: Math.max(1, col.height)
    WlrLayershell.layer: WlrLayer.Overlay
    //exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    Column {
      id: col
      spacing: Metrics.notification.card.spacing
      Repeater {
        model: server.trackedNotifications
        delegate: Rectangle {
          anchors.right: parent.right
          id: card
          required property var modelData
          width: childrenRect.width
          height: childrenRect.height
          color: Colors.cSurfaceAlpha
          radius: Metrics.notification.card.radius
          border.width: Metrics.notification.card.borderWidth
          border.color: modelData.urgency === NotificationUrgency.Critical ? Colors.cError : Colors.cPrimaryFixed
          Row {
            padding: Metrics.notification.card.padding
            spacing: Metrics.notification.card.contentSpacing
            IconImage {
              implicitSize: visible ? textCol.height : 0
              source: card.modelData.appIcon
              visible: card.modelData.appIcon.trim() !== ""
              mipmap: true
            }
            Column {
              id: textCol
              StyledText {
                id: summary
                text: card.modelData.summary
                font.pixelSize: Typography.font.size.large
                font.bold: true
                color: modelData.urgency === NotificationUrgency.Critical ? Colors.cError : Colors.cPrimary
                width: Metrics.notification.card.maxTextWidth
                wrapMode: Text.Wrap
              }
              StyledText {
                id: body
                text: card.modelData.body
                font.pixelSize: Typography.font.size.normal
                color: modelData.urgency === NotificationUrgency.Critical ? Colors.cError : Colors.cPrimaryFixed
                wrapMode: Text.Wrap
                width: Math.min(Metrics.notification.card.maxTextWidth, implicitWidth)
              }
              Row {
                id: actionRow
                width: Math.max(summary.width, body.width)
                height: childrenRect.height
                Repeater {
                  model: card.modelData.actions
                  delegate: StyledText{
                    padding: Metrics.notification.card.action.padding
                    required property var modelData
                    width: actionRow.width/card.modelData.actions.length
                    text: modelData.text
                    horizontalAlignment: Text.AlignHCenter
                    Rectangle {
                      anchors.fill: parent
                      color: hoverArea.containsMouse ? Colors.cSurfaceVariant : "transparent"
                      radius: Metrics.notification.card.action.radius
                      z: -1
                    }
                    MouseArea {
                      id: hoverArea
                      hoverEnabled: true
                      anchors.fill: parent
                      enabled: true
                      onClicked: {
                        parent.modelData.invoke()
                      }
                    }
                  }
                }
              }
            }
            Timer {
              running: {
                if (card.modelData.urgency === NotificationUrgency.Critical) return false
                if (card.modelData.actions.length !== 0) return false
                return true
              }
              interval: card.modelData.expireTimeout < 0 ? 5000 : card.modelData.expireTimeout
              onTriggered: card.modelData.dismiss()
            }
          }
          MouseArea {
            id: mouseArea
            anchors.fill: parent
            propagateComposedEvents: true
            onClicked: (mouse) => {
              if (card.modelData.actions.length === 0) card.modelData.dismiss()
              mouse.accepted = false
            }
          }
        }
      }
    }
  }
}
