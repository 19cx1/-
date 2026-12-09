import Foundation
import CoreLocation

final class LocationManager: NSObject, ObservableObject, CLLocationManagerDelegate {
    @Published var coordinate = CLLocationCoordinate2D(latitude: 21.4225, longitude: 39.8262)
    @Published var heading: Double? = nil
    @Published var placeName = "مكة المكرمة (افتراضي)"
    @Published var authorized = false

    private let manager = CLLocationManager()
    private let geocoder = CLGeocoder()

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyKilometer
    }

    func start() {
        manager.requestWhenInUseAuthorization()
        manager.startUpdatingLocation()
        if CLLocationManager.headingAvailable() { manager.startUpdatingHeading() }
    }

    func locationManagerDidChangeAuthorization(_ m: CLLocationManager) {
        authorized = [.authorizedWhenInUse, .authorizedAlways].contains(m.authorizationStatus)
        if authorized { m.startUpdatingLocation() }
    }

    func locationManager(_ m: CLLocationManager, didUpdateLocations locs: [CLLocation]) {
        guard let l = locs.last else { return }
        coordinate = l.coordinate
        geocoder.reverseGeocodeLocation(l, preferredLocale: Locale(identifier: "ar")) { [weak self] p, _ in
            if let pl = p?.first {
                self?.placeName = [pl.locality, pl.country].compactMap { $0 }.joined(separator: "، ")
            }
        }
    }

    func locationManager(_ m: CLLocationManager, didUpdateHeading h: CLHeading) {
        heading = h.trueHeading >= 0 ? h.trueHeading : h.magneticHeading
    }
}
