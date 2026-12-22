import AppKit
import Combine
import SwiftUI

@main
struct CadenceEntryPoint {
    static func main() {
        let app = NSApplication.shared
        let delegate = AppDelegate()
        app.delegate = delegate
        app.run()
    }
}

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate, NSWindowDelegate {
    private var statusItem: NSStatusItem!
    private var popover: NSPopover!
    private var dashboardWindow: NSWindow?
    private var eventMonitor: Any?
    private var cancellables = Set<AnyCancellable>()
    private var themeObserver: NSObjectProtocol?

    let store = SubscriptionStore()

    func applicationDidFinishLaunching(_ notification: Notification) {
        NotificationManager.shared.store = store
        NotificationManager.shared.configure()
        NotificationManager.shared.rescheduleAll(subscriptions: store.subscriptions, settings: store.settings)

        store.onAppearanceChange = { [weak self] mode in
            self?.applyAppearance(mode)
        }
        store.onOpenDashboard = { [weak self] in
            self?.showDashboardWindow()
        }

        applyAppearance(store.settings.appearance)
        setupMainMenu()
        setupStatusItem()
        setupPopover()

        // React immediately when macOS switches between Light and Dark Mode
        themeObserver = DistributedNotificationCenter.default().addObserver(
            forName: Notification.Name("AppleInterfaceThemeChangedNotification"),
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor [weak self] in
                guard let self else { return }
                self.store.systemIsDark = UserDefaults.standard.string(forKey: "AppleInterfaceStyle") == "Dark"
                if self.store.settings.appearance == .system {
                    self.applyAppearance(.system)
                }
                self.updateStatusButton()
            }
        }

        // Keep menu bar icon synced with subscription/settings mutations
        store.$subscriptions
            .combineLatest(store.$settings)
            .receive(on: RunLoop.main)
            .sink { [weak self] _, _ in
                self?.updateStatusButton()
            }
            .store(in: &cancellables)

        updateStatusButton()

        // Open Dashboard on launch if requested or if user disabled menu-bar-only start
        if store.settings.openDashboardAtStartup || !store.settings.startInMenuBar {
            showDashboardWindow()
        } else {
            NSApp.setActivationPolicy(.accessory)
        }
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        if !flag {
            showDashboardWindow()
        }
        return true
    }

    func applicationWillTerminate(_ notification: Notification) {
        if let eventMonitor {
            NSEvent.removeMonitor(eventMonitor)
        }
        if let themeObserver {
            DistributedNotificationCenter.default().removeObserver(themeObserver)
        }
    }

    // MARK: - Appearance

    private func applyAppearance(_ mode: AppearanceMode) {
        store.systemIsDark = UserDefaults.standard.string(forKey: "AppleInterfaceStyle") == "Dark"

        let nsAppearance: NSAppearance?
        switch mode {
        case .system: nsAppearance = nil
        case .light: nsAppearance = NSAppearance(named: .aqua)
        case .dark: nsAppearance = NSAppearance(named: .darkAqua)
        }
        NSApp.appearance = nsAppearance
        dashboardWindow?.appearance = nsAppearance
        popover?.appearance = nsAppearance
        popover?.contentViewController?.view.appearance = nsAppearance
        dashboardWindow?.contentView?.appearance = nsAppearance

        // Ensure open sheets & subviews redraw immediately when clearing override (Light/Dark -> System)
        dashboardWindow?.sheets.forEach { $0.appearance = nsAppearance }
        dashboardWindow?.contentView?.needsDisplay = true
        dashboardWindow?.viewsNeedDisplay = true
        dashboardWindow?.invalidateShadow()
        popover?.contentViewController?.view.needsDisplay = true
        updateStatusButton()
    }

    // MARK: - Main Menu (Keyboard shortcuts: Cmd+N, Cmd+,, Cmd+1..5, Cmd+W, Cmd+Q)

    private func setupMainMenu() {
        let mainMenu = NSMenu()

        // App menu
        let appMenuItem = NSMenuItem()
        mainMenu.addItem(appMenuItem)
        let appMenu = NSMenu()
        appMenu.addItem(withTitle: "About Cadence", action: #selector(NSApplication.orderFrontStandardAboutPanel(_:)), keyEquivalent: "")
        appMenu.addItem(.separator())
        let prefsItem = NSMenuItem(title: "Settings…", action: #selector(openSettingsFromMenu), keyEquivalent: ",")
        prefsItem.target = self
        appMenu.addItem(prefsItem)
        appMenu.addItem(.separator())
        appMenu.addItem(withTitle: "Quit Cadence", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        appMenuItem.submenu = appMenu

        // File menu
        let fileMenuItem = NSMenuItem()
        mainMenu.addItem(fileMenuItem)
        let fileMenu = NSMenu(title: "File")
        let addItem = NSMenuItem(title: "Add Subscription…", action: #selector(addSubscriptionFromMenu), keyEquivalent: "n")
        addItem.target = self
        fileMenu.addItem(addItem)
        fileMenu.addItem(.separator())
        fileMenu.addItem(withTitle: "Close Window", action: #selector(NSWindow.performClose(_:)), keyEquivalent: "w")
        fileMenuItem.submenu = fileMenu

        // Edit menu (enables Copy/Paste/Select All in text fields!)
        let editMenuItem = NSMenuItem()
        mainMenu.addItem(editMenuItem)
        let editMenu = NSMenu(title: "Edit")
        editMenu.addItem(withTitle: "Undo", action: Selector(("undo:")), keyEquivalent: "z")
        editMenu.addItem(withTitle: "Redo", action: Selector(("redo:")), keyEquivalent: "Z")
        editMenu.addItem(.separator())
        editMenu.addItem(withTitle: "Cut", action: #selector(NSText.cut(_:)), keyEquivalent: "x")
        editMenu.addItem(withTitle: "Copy", action: #selector(NSText.copy(_:)), keyEquivalent: "c")
        editMenu.addItem(withTitle: "Paste", action: #selector(NSText.paste(_:)), keyEquivalent: "v")
        editMenu.addItem(withTitle: "Select All", action: #selector(NSText.selectAll(_:)), keyEquivalent: "a")
        editMenuItem.submenu = editMenu

        // View menu
        let viewMenuItem = NSMenuItem()
        mainMenu.addItem(viewMenuItem)
        let viewMenu = NSMenu(title: "View")
        for (idx, dest) in SidebarDestination.allCases.enumerated() {
            let item = NSMenuItem(title: dest.rawValue, action: #selector(selectDestinationFromMenu(_:)), keyEquivalent: "\(idx + 1)")
            item.tag = idx
            item.target = self
            viewMenu.addItem(item)
        }
        viewMenuItem.submenu = viewMenu

        NSApp.mainMenu = mainMenu
    }

    // MARK: - Menu Bar Status Item & Popover

    private func setupStatusItem() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        guard let button = statusItem.button else { return }
        button.target = self
        button.action = #selector(togglePopover(_:))
        button.sendAction(on: [.leftMouseUp, .rightMouseUp])
        button.toolTip = "Cadence — Subscription Tracker"
    }

    private func updateStatusButton() {
        guard let button = statusItem?.button else { return }
        let img = MenuBarStatusRenderer.render(
            state: store.menuBarState,
            showBadge: store.settings.showMenuBarBadge
        )
        button.image = img
        button.imagePosition = .imageOnly
    }

    private func setupPopover() {
        let popover = NSPopover()
        popover.behavior = .transient
        popover.animates = true
        let root = MenuBarPopoverView(
            store: store,
            onOpenDashboard: { [weak self] in
                self?.closePopover()
                self?.showDashboardWindow()
            },
            onOpenSettings: { [weak self] in
                self?.closePopover()
                self?.store.navigateTo(.settings)
            },
            onAddSubscription: { [weak self] in
                self?.closePopover()
                self?.showDashboardWindow()
                self?.store.presentingSheet = .add
            },
            onSelectSubscription: { [weak self] id in
                self?.closePopover()
                self?.store.openSubscriptionDetail(id: id)
            },
            onViewAll: { [weak self] in
                self?.closePopover()
                self?.store.navigateTo(.allSubscriptions)
            },
            onQuit: {
                NSApp.terminate(nil)
            }
        )
        popover.contentViewController = NSHostingController(rootView: root)
        self.popover = popover
    }

    @objc private func togglePopover(_ sender: AnyObject?) {
        guard let button = statusItem.button else { return }
        if NSApp.currentEvent?.type == .rightMouseUp {
            let menu = NSMenu()
            let openDash = NSMenuItem(title: "Open Dashboard", action: #selector(openDashboardFromMenu), keyEquivalent: "")
            openDash.target = self
            menu.addItem(openDash)
            let addSub = NSMenuItem(title: "Add Subscription…", action: #selector(addSubscriptionFromMenu), keyEquivalent: "n")
            addSub.target = self
            menu.addItem(addSub)
            let prefs = NSMenuItem(title: "Settings…", action: #selector(openSettingsFromMenu), keyEquivalent: ",")
            prefs.target = self
            menu.addItem(prefs)
            menu.addItem(.separator())
            menu.addItem(withTitle: "Quit Cadence", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
            statusItem.menu = menu
            button.performClick(nil)
            statusItem.menu = nil
            return
        }

        if popover.isShown {
            closePopover()
        } else {
            popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
            popover.contentViewController?.view.window?.makeKey()
            eventMonitor = NSEvent.addGlobalMonitorForEvents(matching: [.leftMouseDown, .rightMouseDown]) { [weak self] _ in
                self?.closePopover()
            }
        }
    }

    private func closePopover() {
        popover.performClose(nil)
        if let eventMonitor {
            NSEvent.removeMonitor(eventMonitor)
            self.eventMonitor = nil
        }
    }

    // MARK: - Dashboard Window

    func showDashboardWindow() {
        NSApp.setActivationPolicy(.regular)

        if let window = dashboardWindow {
            window.makeKeyAndOrderFront(nil)
            NSApp.activate(ignoringOtherApps: true)
            return
        }

        let contentView = MainDashboardView(store: store)
        let hosting = NSHostingController(rootView: contentView)

        let window = NSWindow(contentViewController: hosting)
        window.title = "Cadence"
        window.setContentSize(NSSize(width: 1180, height: 780))
        window.minSize = NSSize(width: 900, height: 620)
        window.styleMask = [.titled, .closable, .miniaturizable, .resizable, .fullSizeContentView]
        window.titleVisibility = .hidden
        window.titlebarAppearsTransparent = true
        window.isMovableByWindowBackground = true
        window.backgroundColor = CadenceTheme.dynamicNSColor(light: 0xF6FAF7, dark: 0x101614)
        window.delegate = self
        window.center()
        window.makeKeyAndOrderFront(nil)

        applyAppearance(store.settings.appearance)
        NSApp.activate(ignoringOtherApps: true)
        self.dashboardWindow = window
    }

    func windowWillClose(_ notification: Notification) {
        if (notification.object as? NSWindow) === dashboardWindow {
            dashboardWindow = nil
            if store.settings.startInMenuBar {
                NSApp.setActivationPolicy(.accessory)
            }
        }
    }

    // MARK: - Menu Selectors

    @objc private func openDashboardFromMenu() {
        showDashboardWindow()
    }

    @objc private func openSettingsFromMenu() {
        store.navigateTo(.settings)
    }

    @objc private func addSubscriptionFromMenu() {
        showDashboardWindow()
        store.presentingSheet = .add
    }

    @objc private func selectDestinationFromMenu(_ sender: NSMenuItem) {
        let all = SidebarDestination.allCases
        guard sender.tag >= 0 && sender.tag < all.count else { return }
        store.navigateTo(all[sender.tag])
    }
}
