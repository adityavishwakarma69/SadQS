import Quickshell.Services.Polkit
import QtQuick
import Modules.Common
import Services

TextInputPopup {
  id: dialog
  visible: PolkitSvc.isActive
  title: (PolkitSvc.flow?.message ?? "")+ (" " + PolkitSvc.flow?.supplementaryMessage ?? "")
  placeholderText: (PolkitSvc.flow?.inputPrompt ?? "Input")
  echoMode: (PolkitSvc.flow?.responseVisible ?? false) ? TextInput.Normal : TextInput.Password
  onCancel: {
    PolkitSvc.flow?.cancelAuthenticationRequest()
  }
  onReturnValue: (value) => {
    PolkitSvc.flow?.submit(value)
  }
}

