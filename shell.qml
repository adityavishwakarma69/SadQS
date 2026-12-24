//@ pragma UseQApplication
import Quickshell
import Quickshell.Io
import QtQuick
import "Modules/Visualizer"
import "Modules/Powermenu"
import "Modules/Bar"
import "Modules/Launcher"
import "Modules/Polkit"
import "Modules/Screen"
import "Modules/MprisPopup"

ShellRoot{
  Bar{}
  Launcher{
    id: launcher
  }
  /*WifiMenu{
    id: wifiMenu
  }
  */
  IpcHandler{
    target: "launcher"
    function toggle():void{
      launcher.toggle()
    }
  }

  Polkit{}
  Visualizer{}
  Screen{}
  MprisPopup {}
  Powermenu{
    id: powermenu
  }

  IpcHandler {
    target: "powermenu"
    function toggle(): void { powermenu.open = !powermenu.open }
  }

  /*IpcHandler{
    target: "wifiMenu"
    function toggle():void{
      wifiMenu.toggle()
    }
  }
  */
}
