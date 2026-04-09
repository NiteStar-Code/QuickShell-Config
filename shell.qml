//@ pragma IconTheme breeze-dark
import Quickshell
import Quickshell.Io
import "modules" 

ShellRoot {
    TopBar {
        id: myBar
    }

    // Ensure AppLauncher.qml exists in your modules folder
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