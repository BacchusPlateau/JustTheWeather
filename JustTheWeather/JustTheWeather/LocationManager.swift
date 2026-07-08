import Foundation
import CoreLocation
import Combine

// ObservableObject lets SwiftUI views subscribe to changes on this class.
// Whenever a @Published property changes, any view reading it will redraw.
class LocationManager: NSObject, ObservableObject {

    // The system object that actually talks to GPS/Wi-Fi/cell hardware.
    private let manager = CLLocationManager()

    // @Published means SwiftUI views watching this property auto-update
    // whenever it changes. Starts as nil since we don't have a location yet.
    @Published var currentLocation: CLLocationCoordinate2D?

    // Tracks whether the user has granted/denied permission, so the UI
    // can show an appropriate message instead of just hanging.
    @Published var authorizationStatus: CLAuthorizationStatus

    override init() {
        // Read whatever the current permission status is before we've
        // even asked, in case the user already granted/denied it previously.
        authorizationStatus = manager.authorizationStatus
        super.init()

        // This class will receive location/permission callbacks.
        manager.delegate = self

        // "Best for navigation" is overkill for weather — reduced accuracy
        // is fine and saves battery.
        manager.desiredAccuracy = kCLLocationAccuracyReduced
    }

    // Call this from the UI (e.g. on a button tap or .onAppear) to trigger
    // the system permission prompt if we don't already have an answer.
    func requestPermission() {
        manager.requestWhenInUseAuthorization()
    }

    // Call this once we have permission, to get a single location reading.
    func requestLocation() {
        manager.requestLocation()
    }
}

// MARK: - CLLocationManagerDelegate
// These methods are called BY the system, not by us — they're callbacks.
extension LocationManager: CLLocationManagerDelegate {

    // Fires whenever permission status changes (e.g. user responds to the
    // system prompt, or changes it later in Settings).
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        authorizationStatus = manager.authorizationStatus

        // If we just got permission, go ahead and request a location right away.
        if authorizationStatus == .authorizedWhenInUse || authorizationStatus == .authorizedAlways {
            manager.requestLocation()
        }
    }

    // Fires when requestLocation() succeeds. `locations` is an array but
    // for requestLocation() it only ever contains one element — the latest fix.
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }
        currentLocation = location.coordinate
    }

    // Fires if location retrieval fails (permission denied, no signal, etc.)
    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        print("Location error: \(error.localizedDescription)")
    }
}
