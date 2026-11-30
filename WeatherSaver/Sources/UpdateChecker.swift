//
//  UpdateChecker.swift
//  WeatherSaver
//

import Foundation
import ScreenSaver

/// Fire-and-forget "is a newer version available" check against
/// https://api.adcore.de/apps/check.php. Purely informational for now —
/// the result is only logged, nothing else happens with it yet.
///
/// A screen saver starts many times a day, so the check runs at most once
/// every 24 hours, and only in the installed `.saver` (not in the Preview app).
enum UpdateChecker {
    private static let appIdentifier = "WeatherSaver"
    private static let saverBundleIdentifier = "de.adcore.WeatherSaver"
    private static let endpoint = URL(string: "https://api.adcore.de/apps/check.php")!
    private static let lastCheckKey = "lastUpdateCheck"
    private static let checkInterval: TimeInterval = 24 * 60 * 60

    /// The bundle this code lives in. `Bundle.main` would be the screen saver host
    /// process (legacyScreenSaver), not WeatherSaver.saver.
    private final class BundleToken {}
    private static var bundle: Bundle { Bundle(for: BundleToken.self) }

    static func checkForUpdateIfDue() {
        guard bundle.bundleIdentifier == saverBundleIdentifier,
              let defaults = ScreenSaverDefaults(forModuleWithName: saverBundleIdentifier)
        else { return }

        let now = Date()
        if let last = defaults.object(forKey: lastCheckKey) as? Date,
           now.timeIntervalSince(last) < checkInterval {
            return
        }
        defaults.set(now, forKey: lastCheckKey)
        defaults.synchronize()

        checkForUpdate()
    }

    private static func checkForUpdate() {
        let version = (bundle.infoDictionary?["CFBundleShortVersionString"] as? String) ?? "0"

        var components = URLComponents(url: endpoint, resolvingAgainstBaseURL: false)!
        components.queryItems = [
            URLQueryItem(name: "app", value: appIdentifier),
            URLQueryItem(name: "version", value: version),
            URLQueryItem(name: "os", value: ProcessInfo.processInfo.operatingSystemVersionString),
            URLQueryItem(name: "arch", value: currentArchitecture),
        ]
        guard let url = components.url else { return }

        var request = URLRequest(url: url)
        request.setValue("\(appIdentifier)/\(version)", forHTTPHeaderField: "User-Agent")

        URLSession.shared.dataTask(with: request) { data, _, error in
            guard let data, error == nil,
                  let result = try? JSONDecoder().decode(UpdateCheckResponse.self, from: data)
            else { return }
            #if DEBUG
            NSLog("WeatherSaver UpdateChecker: current=\(result.currentVersion ?? "?") latest=\(result.latestVersion ?? "?") updateAvailable=\(result.updateAvailable ?? false)")
            #endif
        }.resume()
    }

    private static var currentArchitecture: String {
        #if arch(arm64)
        return "arm64"
        #elseif arch(x86_64)
        return "x86_64"
        #else
        return "unknown"
        #endif
    }
}

private struct UpdateCheckResponse: Decodable {
    let app: String?
    let currentVersion: String?
    let latestVersion: String?
    let updateAvailable: Bool?
    let downloadURL: String?

    enum CodingKeys: String, CodingKey {
        case app
        case currentVersion = "current_version"
        case latestVersion = "latest_version"
        case updateAvailable = "update_available"
        case downloadURL = "download_url"
    }
}
