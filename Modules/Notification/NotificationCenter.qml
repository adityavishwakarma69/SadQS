import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import Quickshell.Networking
import Quickshell.Bluetooth
import Quickshell.Services.Pipewire
import Modules.Common
import Theme
import Services
import Config as C

PopupWindow {
    id: center
    anchor.window: QsWindow.window
    anchor.edges: Edges.Top | Edges.Left
    anchor.gravity: Edges.Bottom | Edges.Right
    anchor.rect.x: C.NotificationConfig.adapter.center.anchor.includes("left") ? C.NotificationConfig.adapter.center.marginX : C.NotificationConfig.adapter.center.anchor.includes("right") ? Quickshell.screens[0].width - width - C.NotificationConfig.adapter.center.marginX : (Quickshell.screens[0].width - width) / 2
    anchor.rect.y: C.NotificationConfig.adapter.center.anchor.includes("top") ? C.NotificationConfig.adapter.center.marginY : C.NotificationConfig.adapter.center.anchor.includes("bottom") ? Quickshell.screens[0].height - height - C.NotificationConfig.adapter.center.marginY : (Quickshell.screens[0].height - height) / 2
    width: C.NotificationConfig.adapter.center.width
    height: C.NotificationConfig.adapter.center.height
    grabFocus: true
    color: "transparent"
    visible: NotificationSvc.centerOpen
    onVisibleChanged: if (!visible && NotificationSvc.centerOpen)
        NotificationSvc.closeCenter()

    PwObjectTracker {
        objects: Pipewire.defaultAudioSink ? [Pipewire.defaultAudioSink] : []
    }

    Rectangle {
        id: panel
        anchors.fill: parent
        opacity: NotificationSvc.centerOpen ? 1 : 0
        scale: NotificationSvc.centerOpen ? 1 : C.NotificationConfig.adapter.center.closedScale
        transformOrigin: Item.Center
        color: Colors.fromJson(Colors.adapter.cSurfaceAlpha)
        radius: C.CommonConfig.adapter.radius
        border.width: C.NotificationConfig.adapter.card.borderWidth
        border.color: Colors.adapter.cOutlineVariant

        Behavior on opacity {
            NumberAnimation {
                duration: NotificationSvc.centerOpen ? C.NotificationConfig.adapter.center.enterDuration : C.NotificationConfig.adapter.center.exitDuration
            }
        }
        Behavior on scale {
            NumberAnimation {
                duration: NotificationSvc.centerOpen ? C.NotificationConfig.adapter.center.enterDuration : C.NotificationConfig.adapter.center.exitDuration
                easing.type: Easing.OutCubic
            }
        }

        Column {
            anchors.fill: parent
            anchors.margins: C.NotificationConfig.adapter.card.padding
            spacing: C.NotificationConfig.adapter.center.headerSpacing

            Row {
                width: parent.width
                spacing: C.NotificationConfig.adapter.center.headerSpacing

                StyledText {
                    id: title
                    text: "Notifications"
                    font.pixelSize: TypographyConfig.adapter.size.large
                    color: Colors.adapter.cOnSurface
                    anchors.verticalCenter: parent.verticalCenter
                }

                Item {
                    width: parent.width - title.implicitWidth - clearAll.implicitWidth - close.implicitWidth - C.NotificationConfig.adapter.center.headerSpacing * 3
                    height: 1
                }

                StyledText {
                    id: clearAll
                    text: "Clear all"
                    color: clearArea.containsMouse ? Colors.adapter.cPrimary : Colors.adapter.cOnSurfaceVariant
                    anchors.verticalCenter: parent.verticalCenter

                    MouseArea {
                        id: clearArea
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: NotificationSvc.clearAll()
                    }
                }

                StyledText {
                    id: close
                    text: "×"
                    color: closeArea.containsMouse ? Colors.adapter.cPrimary : Colors.adapter.cOnSurfaceVariant
                    anchors.verticalCenter: parent.verticalCenter

                    MouseArea {
                        id: closeArea
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: NotificationSvc.closeCenter()
                    }
                }
            }

            Row {
                id: toggles
                width: parent.width
                spacing: C.NotificationConfig.adapter.center.toggleSpacing

                QuickToggle {
                    label: "Wi-Fi"
                    iconSource: Networking.wifiEnabled ? "image://icon/network-wireless-signal-excellent" : "image://icon/network-wireless-disabled"
                    active: Networking.wifiEnabled
                    available: Networking.wifiHardwareEnabled
                    onToggled: Networking.wifiEnabled = !Networking.wifiEnabled
                }

                QuickToggle {
                    label: "Bluetooth"
                    iconSource: Bluetooth.defaultAdapter?.enabled ?? false ? "image://icon/bluetooth-active" : "image://icon/bluetooth-disabled"
                    active: Bluetooth.defaultAdapter?.enabled ?? false
                    available: Bluetooth.defaultAdapter != null
                    onToggled: {
                        const adapter = Bluetooth.defaultAdapter;
                        if (adapter)
                            adapter.enabled = !adapter.enabled;
                    }
                }

                QuickToggle {
                    label: "Mute"
                    iconSource: Pipewire.defaultAudioSink?.audio?.muted ?? false ? "image://icon/audio-volume-muted" : "image://icon/audio-volume-high"
                    active: Pipewire.defaultAudioSink?.audio?.muted ?? false
                    available: Pipewire.defaultAudioSink != null
                    onToggled: {
                        const sink = Pipewire.defaultAudioSink;
                        if (sink)
                            sink.audio.muted = !sink.audio.muted;
                    }
                }

                QuickToggle {
                    label: "DND"
                    iconSource: NotificationSvc.doNotDisturb ? "image://icon/notification-disabled-symbolic" : "image://icon/notification-symbolic"
                    active: NotificationSvc.doNotDisturb
                    onToggled: NotificationSvc.doNotDisturb = !NotificationSvc.doNotDisturb
                }
            }

            Item {
                id: listArea
                width: parent.width
                height: parent.height - y

                ListView {
                    id: list
                    anchors.fill: parent
                    clip: true
                    spacing: C.NotificationConfig.adapter.card.spacing
                    model: NotificationSvc.notifications
                    delegate: Rectangle {
                    id: card
                    required property var modelData
                    width: list.width
                    implicitHeight: bodyColumn.implicitHeight + C.NotificationConfig.adapter.card.padding * 2
                    radius: C.NotificationConfig.adapter.card.radius
                    color: Colors.adapter.cSurfaceContainer
                    border.width: C.NotificationConfig.adapter.card.borderWidth
                    border.color: Colors.adapter.cOutlineVariant

                    Column {
                        id: bodyColumn
                        anchors.fill: parent
                        anchors.margins: C.NotificationConfig.adapter.card.padding
                        spacing: C.NotificationConfig.adapter.card.contentSpacing

                        Row {
                            width: parent.width
                            spacing: C.NotificationConfig.adapter.card.spacing

                            IconImage {
                                source: card.modelData.appIcon || "image://icon/application-x-executable"
                                implicitSize: C.NotificationConfig.adapter.card.iconSize
                            }

                            Column {
                                width: parent.width - C.NotificationConfig.adapter.card.iconSize - C.NotificationConfig.adapter.card.spacing
                                spacing: C.NotificationConfig.adapter.card.textSpacing

                                Text {
                                    width: Math.min(parent.width, C.NotificationConfig.adapter.card.maxTextWidth)
                                    text: card.modelData.appName || card.modelData.desktopEntry || "Notification"
                                    color: Colors.adapter.cOnSurfaceVariant
                                    font.family: TypographyConfig.adapter.family
                                    font.pixelSize: TypographyConfig.adapter.size.small
                                    elide: Text.ElideRight
                                }

                                Text {
                                    width: Math.min(parent.width, C.NotificationConfig.adapter.card.maxTextWidth)
                                    text: card.modelData.summary
                                    color: Colors.adapter.cOnSurface
                                    font.family: TypographyConfig.adapter.family
                                    font.pixelSize: TypographyConfig.adapter.size.normal
                                    font.bold: true
                                    wrapMode: Text.Wrap
                                }
                            }
                        }

                        Text {
                            width: Math.min(parent.width, C.NotificationConfig.adapter.card.maxTextWidth)
                            visible: card.modelData.body !== ""
                            text: card.modelData.body
                            textFormat: Text.PlainText
                            color: Colors.adapter.cOnSurfaceVariant
                            font.family: TypographyConfig.adapter.family
                            font.pixelSize: TypographyConfig.adapter.size.small
                            wrapMode: Text.Wrap
                        }

                        Row {
                            spacing: C.NotificationConfig.adapter.card.spacing
                            Repeater {
                                model: card.modelData.actions
                                delegate: Rectangle {
                                    required property var modelData
                                    width: actionText.implicitWidth + C.NotificationConfig.adapter.card.action.padding * 2
                                    height: actionText.implicitHeight + C.NotificationConfig.adapter.card.action.padding * 2
                                    radius: C.NotificationConfig.adapter.card.action.radius
                                    color: actionArea.containsMouse ? Colors.adapter.cPrimary : Colors.adapter.cSurfaceVariant
                                    Text {
                                        id: actionText
                                        anchors.centerIn: parent
                                        text: parent.modelData.text
                                        color: actionArea.containsMouse ? Colors.adapter.cOnPrimary : Colors.adapter.cOnSurface
                                        font.family: TypographyConfig.adapter.family
                                        font.pixelSize: TypographyConfig.adapter.size.small
                                    }
                                    MouseArea {
                                        id: actionArea
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        onClicked: {
                                            parent.modelData.invoke();
                                            NotificationSvc.dismissPopup(card.modelData);
                                        }
                                    }
                                }
                            }
                        }
                    }
                    }
                }

                Text {
                    id: emptyState
                    anchors.centerIn: parent
                    visible: NotificationSvc.notifications.values.length === 0
                    text: "No Notifications"
                    color: Colors.adapter.cOnSurfaceVariant
                    font.family: TypographyConfig.adapter.family
                    font.pixelSize: TypographyConfig.adapter.size.large
                    horizontalAlignment: Text.AlignHCenter
                }
            }
        }
    }

    component QuickToggle: Rectangle {
        id: toggle
        property string label
        property string iconSource
        property bool active: false
        property bool available: true
        signal toggled

        width: (parent.width - C.NotificationConfig.adapter.center.toggleSpacing * 3) / 4
        height: C.NotificationConfig.adapter.center.toggleHeight
        radius: C.NotificationConfig.adapter.center.toggleRadius
        opacity: available ? 1 : 0.45
        color: active ? Colors.adapter.cPrimaryContainer : toggleMouse.containsMouse ? Colors.adapter.cSurfaceContainerHigh : Colors.adapter.cSurfaceContainer
        border.width: C.NotificationConfig.adapter.card.borderWidth
        border.color: active ? Colors.adapter.cPrimary : Colors.adapter.cOutlineVariant

        Column {
            anchors.centerIn: parent
            width: parent.width - C.NotificationConfig.adapter.center.togglePadding * 2
            spacing: C.NotificationConfig.adapter.card.textSpacing

            IconImage {
                anchors.horizontalCenter: parent.horizontalCenter
                source: toggle.iconSource
                implicitSize: C.NotificationConfig.adapter.center.toggleIconSize
            }

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: toggle.label
                color: toggle.active ? Colors.adapter.cOnPrimaryContainer : Colors.adapter.cOnSurface
                font.family: TypographyConfig.adapter.family
                font.pixelSize: TypographyConfig.adapter.size.small
            }
        }

        MouseArea {
            id: toggleMouse
            anchors.fill: parent
            hoverEnabled: true
            enabled: toggle.available
            onClicked: toggle.toggled()
        }
    }
}
