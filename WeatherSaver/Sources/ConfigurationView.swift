import SwiftUI
import AppKit
import CoreLocation

public struct ConfigurationView: View {
    @ObservedObject var preferences = WeatherPreferences.shared
    public var onClose: (() -> Void)?

    @State private var isFetchingLocation = false
    @State private var locationError: String?
    @State private var locationSuccess = false

    public init(onClose: (() -> Void)? = nil) {
        self.onClose = onClose
    }

    private func fetchCurrentLocation() {
        isFetchingLocation = true
        locationError = nil
        locationSuccess = false

        Task {
            do {
                let locationManager = LocationManager()
                let location = try await locationManager.requestLocation()

                let locationName = await reverseGeocode(location: location) ?? L("Current Location")

                await MainActor.run {
                    preferences.latitude = location.coordinate.latitude
                    preferences.longitude = location.coordinate.longitude
                    preferences.locationName = locationName
                    isFetchingLocation = false
                    locationSuccess = true
                    DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                        locationSuccess = false
                    }
                }
            } catch {
                await MainActor.run {
                    isFetchingLocation = false
                    locationError = error.localizedDescription
                }
            }
        }
    }

    private func reverseGeocode(location: CLLocation) async -> String? {
        await withCheckedContinuation { continuation in
            CLGeocoder().reverseGeocodeLocation(location) { placemarks, _ in
                let placemark = placemarks?.first
                let name = placemark?.locality
                    ?? placemark?.subLocality
                    ?? placemark?.name
                    ?? placemark?.administrativeArea
                continuation.resume(returning: name)
            }
        }
    }

    public var body: some View {
        VStack(spacing: 20) {
            // Header
            HStack(spacing: 12) {
                Text(L("🌤"))
                    .font(.system(size: 26, weight: .bold))
                    .foregroundColor(.blue)

                VStack(alignment: .leading, spacing: 2) {
                    Text("WeatherSaver")
                        .font(.headline)
                        .foregroundColor(.primary)
                    Text(L("Weather screensaver with live conditions"))
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                Spacer()
            }
            .padding(.bottom, 4)

            Divider()

            // Settings Form
            Form {
                Section(L("Location")) {
                    HStack {
                        Text(L("Latitude"))
                            .frame(alignment: .leading)
                        TextField("", value: $preferences.latitude, format: .number.precision(.fractionLength(6)))
                            .textFieldStyle(.roundedBorder)
                            .frame(width: 220)
                    }

                    HStack {
                        Text(L("Longitude"))
                            .frame(alignment: .leading)
                        TextField("", value: $preferences.longitude, format: .number.precision(.fractionLength(6)))
                            .textFieldStyle(.roundedBorder)
                            .frame(width: 220)
                    }
                    
                    HStack {
                            Text(L("Location Name"))
                                .frame(alignment: .leading)                            
                            TextField("", text: $preferences.locationName)
                                .textFieldStyle(.roundedBorder)
                                .frame(width: 220)
                        }

                    HStack {
                        Button(action: fetchCurrentLocation) {
                            if isFetchingLocation {
                                HStack(spacing: 6) {
                                    ProgressView()
                                        .controlSize(.small)
                                    Text(L("Fetching..."))
                                }
                            } else {
                                Text(L("Use Current Location"))
                            }
                        }
                        .disabled(isFetchingLocation)
                        .buttonStyle(.borderedProminent)

                        if let error = locationError {
                            Text(error)
                                .font(.caption)
                                .foregroundColor(.red)
                        } else if locationSuccess {
                            Text(L("Location updated!"))
                                .font(.caption)
                                .foregroundColor(.green)
                        }
                    }
                }
                    
                Section(L("Display Options")) {
                    Toggle(L("Show Forecast"), isOn: $preferences.showForecast)
                    Toggle(L("Show Details (Wind, Humidity, Pressure)"), isOn: $preferences.showDetails)
                    Toggle(L("Show Location Name"), isOn: $preferences.showLocationName)
                    Toggle(L("Use Metric Units"), isOn: $preferences.useMetricUnits)
                    Toggle(L("Glossy Card (Liquid Glass)"), isOn: $preferences.glossyCard)
                }
                
                Section(L("Animation")) {
                    HStack {
                        Text(L("Animation Speed:"))
                            .frame(alignment: .leading)
                        Picker("", selection: $preferences.animationSpeed) {
                            Text(L("Slow (0.5x)")).tag(0.5)
                            Text(L("Normal (1.0x)")).tag(1.0)
                            Text(L("Fast (1.5x)")).tag(1.5)
                            Text(L("Very Fast (2.0x)")).tag(2.0)
                        }
                        .pickerStyle(.automatic)
                    }
                    
                    HStack {
                        Text(L("Cloud Opacity:"))
                            .frame(alignment: .leading)
                        Picker("", selection: $preferences.cloudOpacity) {
                            Text(L("Low (0.5x)")).tag(0.5)
                            Text(L("Normal (1.0x)")).tag(1.0)
                            Text(L("High (1.5x)")).tag(1.5)
                            Text(L("Very High (2.0x)")).tag(2.0)
                        }
                        .pickerStyle(.automatic)
                    }
                }
                
                Section(L("Update Interval")) {
                    Picker(L("Update Interval:"), selection: $preferences.updateInterval) {
                        Text(L("1 Minute")).tag(60.0)
                        Text(L("5 Minutes (Default)")).tag(300.0)
                        Text(L("10 Minutes")).tag(600.0)
                        Text(L("30 Minutes")).tag(1800.0)
                        Text(L("1 Hour")).tag(3600.0)
                    }
                    .pickerStyle(.menu)
                    .frame(alignment: .leading)
                }

                Section(L("Simulation")) {
                    Toggle(L("Simulation Mode"), isOn: $preferences.simulateWeather)

                    Picker(L("Condition:"), selection: $preferences.simulatedCondition) {
                        Text(L("Sunny")).tag("sunny")
                        Text(L("Partly Cloudy")).tag("partlycloudy")
                        Text(L("Cloudy")).tag("cloudy")
                        Text(L("Overcast")).tag("overcast")
                        Text(L("Fog")).tag("fog")
                        Text(L("Drizzle")).tag("drizzle")
                        Text(L("Rain")).tag("rain")
                        Text(L("Heavy Rain")).tag("heavyrain")
                        Text(L("Sleet")).tag("sleet")
                        Text(L("Snow")).tag("snow")
                        Text(L("Heavy Snow")).tag("heavysnow")
                        Text(L("Thunderstorm")).tag("thunderstorm")
                    }
                    .disabled(!preferences.simulateWeather)
                    .pickerStyle(.menu)
                    .frame(alignment: .leading)

                    if preferences.simulateWeather {
                        Text(L("Using simulated weather data instead of live API"))
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                Spacer()
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            Divider()

            // Footer
            HStack {
                Text(L("Weather data by Deutscher Wetterdienst (DWD)"))
                    .font(.caption)
                    .foregroundColor(.secondary)

                Spacer()

                Button(L("Done")) {
                    onClose?()
                }
                .keyboardShortcut(.defaultAction)
            }
        }
        .padding(24)
        .frame(width: 500)
    }
}

// MARK: - Configuration Sheet Controller for ScreenSaverView
public final class ConfigurationSheetController: NSObject {
    public private(set) var window: NSWindow?
    private var hostingController: NSHostingController<ConfigurationView>?

    public override init() {
        super.init()
        setupWindow()
    }

    private func setupWindow() {
        let view = ConfigurationView { [weak self] in
            self?.close()
        }

        hostingController = NSHostingController(rootView: view)
        window = NSWindow(contentViewController: hostingController!)
        window?.title = L("WeatherSaver Preferences")
        window?.styleMask = [.titled, .closable]
        window?.isReleasedWhenClosed = false
        window?.center()
    }

    public func close() {
        if let sheetParent = window?.sheetParent {
            sheetParent.endSheet(window!)
        } else {
            window?.close()
        }
    }
}
