import AboutKit
import AppKit

final class AppDelegate: NSObject, NSApplicationDelegate {
    private var windowController: PreviewWindowController?

    func applicationDidFinishLaunching(_ notification: Notification) {
        setupMenu()
        setupWindow()
    }
    
    private func setupMenu() {
        let mainMenu = NSMenu()
        let appMenuItem = NSMenuItem()
        mainMenu.addItem(appMenuItem)
        
        let appMenu = NSMenu()
        appMenu.addItem(withTitle: String(localized: "About WeatherSaver"), action: #selector(showAbout(_:)), keyEquivalent: "")
        appMenu.addItem(NSMenuItem.separator())
        appMenu.addItem(withTitle: String(localized: "Settings…"), action: #selector(showPreferences(_:)), keyEquivalent: ",")
        appMenu.addItem(NSMenuItem.separator())
        appMenu.addItem(withTitle: String(localized: "Quit WeatherSaver Preview"), action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        appMenuItem.submenu = appMenu
        
        NSApp.mainMenu = mainMenu
    }

    private func setupWindow() {
        windowController = PreviewWindowController()
        windowController?.showWindow(nil)
    }
    
    @objc func showAbout(_ sender: NSObject?) {
        AboutWindowController.shared.show(AboutConfiguration(
            tagline: String(localized: "Live weather from the Deutscher Wetterdienst over an animated sky – as a screen saver."),
            links: [
                .sourceCode(URL(string: "https://github.com/dirkclemens/weather_saver")!),
                .website(URL(string: "https://www.adcore.de/public/WeatherSaver/landing.html")!),
                .feedback(URL(string: "https://github.com/dirkclemens/weather_saver/issues")!)
            ],
            credits: [
                AboutCredit(name: "Bright Sky", license: "Weather data: Deutscher Wetterdienst (DWD)",
                            url: URL(string: "https://brightsky.dev"))
            ],
            license: "PolyForm Noncommercial 1.0.0",
            publisher: "adcore.de",
            appName: "WeatherSaver",
            copyright: "© 2026 Dirk Clemens"
        ))
    }

    @objc func showPreferences(_ sender: NSObject?) {
        windowController?.showPreferences(sender)
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        return true
    }
}
