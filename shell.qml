//@ pragma IconTheme breeze-dark
import Quickshell
import Quickshell.Io
import "modules" 


ShellRoot {
    TopBar { 
        id: myBar 
    }

    WifiMenu {
        id: wifiMenu
        
        // Tells Wayland this popup belongs to the top bar
        anchor.window: myBar
        
        // Position it under the bar, shifted to the right
        anchor.rect.x: myBar.width - width - 12
        anchor.rect.y: myBar.height 
    }

    AppLauncher {
        id: appLauncher
    }

    IpcHandler {
        target: "launcher"
        function toggle(): void {
            appLauncher.isOpen = !appLauncher.isOpen
        }
    }
}
