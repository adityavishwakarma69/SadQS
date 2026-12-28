pragma Singleton

import Quickshell.Services.Notifications
import Quickshell
import Config as C

Singleton {
  id: root

  property var popups: []
  property bool centerOpen: false
  property bool doNotDisturb: false
  readonly property var notifications: server.trackedNotifications

  onDoNotDisturbChanged: if (doNotDisturb) root.popups = []

  NotificationServer {
    id: server
    actionsSupported: true
    persistenceSupported: true
    bodyMarkupSupported: false
    keepOnReload: true

    onNotification: notification => {
      if (!notification.transient) notification.tracked = true
      if (!root.doNotDisturb && !root.centerOpen) root.addPopup(notification)
    }
  }

  function addPopup(notification): void {
    if (root.centerOpen || root.doNotDisturb) return
    let current = root.popups.slice()
    current.push(notification)
    const maxCards = C.NotificationConfig.adapter.card.maxPopupCards
    if (current.length > maxCards) current = current.slice(current.length - maxCards)
    root.popups = current
  }

  function dismissPopup(notification): void {
    root.popups = root.popups.filter(item => item.id !== notification.id)
  }

  function toggleCenter(): void {
    root.centerOpen = !root.centerOpen
  }

  function closeCenter(): void {
    root.centerOpen = false
  }

  function clearAll(): void {
    const current = server.trackedNotifications.values.slice()
    for (const notification of current) notification.dismiss()
    root.popups = []
  }
}
