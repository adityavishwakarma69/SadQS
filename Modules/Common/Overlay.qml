// Overlay.qml
import Quickshell
import QtQuick
import Quickshell.Wayland
import Config as C

PanelWindow {
    id: root
    
    visible: false
    //color: ""
    
    implicitHeight: C.CommonConfig.adapter.overlay.height
    implicitWidth: C.CommonConfig.adapter.overlay.width
    anchors {
      top: true
      left: true
    }
    
    margins {
        left: (Screen.width - width) / 2
        top: (Screen.height - height) / 2
    }
    
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive  
   
    function open()  { visible = true }
    function close() { visible = false }
    function toggle() { visible = !visible }
}
