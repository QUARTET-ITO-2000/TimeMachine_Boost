import AppKit
import Combine

/// Owns the window-level Touch Bar for the main window.
///
/// AppKit is used for the bar itself because `NSWindow` provides a stable lifetime
/// independent of which SwiftUI control currently has focus. All state and
/// authorization still go through `BoostViewModel`; this controller only renders
/// that state and forwards button actions.
@MainActor
final class BoostTouchBarController: NSObject, ObservableObject {
    private enum ItemIdentifier {
        static let status = NSTouchBarItem.Identifier(
            "local.mokuchonu.TimeMachineBoost.touchbar.status"
        )
        static let primary = NSTouchBarItem.Identifier(
            "local.mokuchonu.TimeMachineBoost.touchbar.primary"
        )
        static let refresh = NSTouchBarItem.Identifier(
            "local.mokuchonu.TimeMachineBoost.touchbar.refresh"
        )
    }

    private let touchBar = NSTouchBar()
    private let statusField = NSTextField(labelWithString: "")
    private let statusItem: NSCustomTouchBarItem
    private let primaryItem: NSButtonTouchBarItem
    private let refreshItem: NSButtonTouchBarItem

    private weak var attachedWindow: NSWindow?
    private var model: BoostViewModel?
    private var observation: AnyCancellable?

    override init() {
        statusItem = NSCustomTouchBarItem(identifier: ItemIdentifier.status)
        primaryItem = NSButtonTouchBarItem(
            identifier: ItemIdentifier.primary,
            title: "",
            image: Self.symbol(named: "bolt.fill"),
            target: nil,
            action: nil
        )
        refreshItem = NSButtonTouchBarItem(
            identifier: ItemIdentifier.refresh,
            title: L10n.t("touchbar.refresh"),
            image: Self.symbol(
                named: "arrow.clockwise",
                description: L10n.t("touchbar.refresh")
            ),
            target: nil,
            action: nil
        )

        super.init()

        statusField.font = .systemFont(ofSize: 13, weight: .medium)
        statusField.textColor = .labelColor
        statusField.lineBreakMode = .byTruncatingTail
        statusItem.view = statusField

        primaryItem.target = self
        primaryItem.action = #selector(performPrimaryAction)
        refreshItem.target = self
        refreshItem.action = #selector(refresh)

        touchBar.templateItems = [statusItem, primaryItem, refreshItem]
        touchBar.defaultItemIdentifiers = [
            ItemIdentifier.status,
            .flexibleSpace,
            ItemIdentifier.primary,
            .fixedSpaceSmall,
            ItemIdentifier.refresh,
        ]
        touchBar.principalItemIdentifier = ItemIdentifier.primary
    }

    func attach(to window: NSWindow?, model: BoostViewModel) {
        guard let window else {
            detach()
            return
        }

        if attachedWindow === window, self.model === model, window.touchBar === touchBar {
            update(with: model)
            return
        }

        detach()
        attachedWindow = window
        self.model = model

        observation = model.objectWillChange.sink { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.update()
            }
        }

        window.touchBar = touchBar
        update(with: model)
    }

    func detach() {
        observation = nil
        if let window = attachedWindow, window.touchBar === touchBar {
            window.touchBar = nil
        }
        attachedWindow = nil
        model = nil
    }

    private func update() {
        guard let model else { return }
        update(with: model)
    }

    private func update(with model: BoostViewModel) {
        let presentation = Presentation(model: model)

        statusField.stringValue = presentation.statusTitle
        statusField.setAccessibilityLabel(L10n.t("a11y.status.label"))
        statusField.setAccessibilityValue(presentation.statusTitle)
        primaryItem.title = presentation.primaryTitle
        primaryItem.image = Self.symbol(named: presentation.primarySymbol)
        primaryItem.isEnabled = presentation.primaryEnabled
        refreshItem.isEnabled = model.canRefresh
        refreshItem.view?.setAccessibilityLabel(L10n.t("touchbar.refresh"))
        refreshItem.view?.setAccessibilityHelp(L10n.t("a11y.refresh.hint"))
    }

    @objc private func performPrimaryAction() {
        guard let model else { return }
        if model.state.isKnown {
            let target = !model.state.isBoostEnabled
            Task { await model.setBoost(enabled: target) }
        } else {
            Task { await model.refresh() }
        }
    }

    @objc private func refresh() {
        guard let model else { return }
        Task { await model.refresh() }
    }

    private static func symbol(named name: String, description: String? = nil) -> NSImage {
        NSImage(systemSymbolName: name, accessibilityDescription: description)
            ?? NSImage(size: NSSize(width: 18, height: 18))
    }
}

/// Short, presentation-only strings for the limited space of the Touch Bar.
@MainActor
private struct Presentation {
    let statusTitle: String
    let primaryTitle: String
    let primarySymbol: String
    let primaryEnabled: Bool

    init(model: BoostViewModel) {
        statusTitle = Self.statusTitle(for: model)
        primaryTitle = Self.primaryTitle(for: model)
        primarySymbol = Self.primarySymbol(for: model)
        primaryEnabled = !model.isBusy
            && (model.state.isKnown ? model.canToggle : model.canRefresh)
    }

    private static func statusTitle(for model: BoostViewModel) -> String {
        if let status = model.status, status.isError {
            if case .authorizationCancelled = status {
                return L10n.t("touchbar.status.cancelled")
            }
            return model.state.isKnown
                ? L10n.t("touchbar.status.notChanged")
                : L10n.t("touchbar.status.unknown")
        }

        switch model.state {
        case .throttleDisabled:
            return L10n.t("touchbar.status.boost")
        case .throttleEnabled:
            return L10n.t("touchbar.status.default")
        case .unknown:
            return L10n.t("touchbar.status.unknown")
        }
    }

    private static func primaryTitle(for model: BoostViewModel) -> String {
        if model.isBusy {
            return L10n.t("touchbar.status.busy")
        }
        guard model.state.isKnown else {
            return L10n.t("touchbar.action.readState")
        }
        return model.state.isBoostEnabled
            ? L10n.t("touchbar.action.restoreDefault")
            : L10n.t("touchbar.action.enableBoost")
    }

    private static func primarySymbol(for model: BoostViewModel) -> String {
        if model.isBusy {
            return "hourglass"
        }
        guard model.state.isKnown else {
            return "arrow.clockwise"
        }
        return model.state.isBoostEnabled ? "clock.arrow.circlepath" : "bolt.fill"
    }
}
