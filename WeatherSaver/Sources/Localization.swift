import Foundation

/// The screen saver's own bundle. In a screen saver, `Bundle.main` is the host process
/// (legacyScreenSaver or System Settings), so localized strings must be looked up here.
/// In the Preview app this is the app bundle, which carries the same string catalog.
let saverBundle = Bundle(for: WeatherSaverView.self)

/// A localized string from the screen saver's bundle (see `saverBundle`).
func L(_ key: String.LocalizationValue, comment: StaticString? = nil) -> String {
    String(localized: key, bundle: saverBundle, comment: comment)
}
