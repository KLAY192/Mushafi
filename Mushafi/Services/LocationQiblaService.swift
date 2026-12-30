import Foundation
import CoreLocation
import Combine
import UIKit

@MainActor
final class LocationQiblaService: NSObject, ObservableObject, CLLocationManagerDelegate {
    @Published private(set) var currentHeadingDegrees: Double = 0
    @Published private(set) var qiblaBearingDegrees: Double = 0
    @Published private(set) var distanceToKaabaKm: Double = 0
    @Published private(set) var authorizationStatus: CLAuthorizationStatus = .notDetermined
    @Published private(set) var userCoordinate: CLLocationCoordinate2D?

    // Kaaba exact coordinates
    private let kaabaLatitude = 21.422487
    private let kaabaLongitude = 39.826206

    private let locationManager = CLLocationManager()
    private var wasAligned = false
    private let feedbackGenerator = UIImpactFeedbackGenerator(style: .medium)

    var needleRotationDegrees: Double {
        var delta = qiblaBearingDegrees - currentHeadingDegrees
        while delta < -180 { delta += 360 }
        while delta > 180 { delta -= 360 }
        return delta
    }

    var isAlignedWithQibla: Bool {
        abs(needleRotationDegrees) <= 3.5
    }

    override init() {
        super.init()
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyBest
        locationManager.headingFilter = 1.0
        authorizationStatus = locationManager.authorizationStatus
        computeQibla(from: CLLocationCoordinate2D(latitude: 24.5247, longitude: 39.5692)) // Default Madinah until GPS arrives
    }

    func requestPermissionAndStart() {
        locationManager.requestWhenInUseAuthorization()
        locationManager.startUpdatingLocation()
        if CLLocationManager.headingAvailable() {
            locationManager.startUpdatingHeading()
        }
    }

    func stopUpdating() {
        locationManager.stopUpdatingHeading()
        locationManager.stopUpdatingLocation()
    }

    func updateFallbackCoordinate(latitude: Double, longitude: Double) {
        guard userCoordinate == nil else { return }
        computeQibla(from: CLLocationCoordinate2D(latitude: latitude, longitude: longitude))
    }

    private func computeQibla(from coord: CLLocationCoordinate2D) {
        let lat1 = coord.latitude * .pi / 180.0
        let lon1 = coord.longitude * .pi / 180.0
        let lat2 = kaabaLatitude * .pi / 180.0
        let lon2 = kaabaLongitude * .pi / 180.0

        let dLon = lon2 - lon1
        let y = sin(dLon)
        let x = cos(lat1) * tan(lat2) - sin(lat1) * cos(dLon)
        var bearing = atan2(y, x) * 180.0 / .pi
        if bearing < 0 { bearing += 360.0 }
        qiblaBearingDegrees = bearing

        let userLoc = CLLocation(latitude: coord.latitude, longitude: coord.longitude)
        let kaabaLoc = CLLocation(latitude: kaabaLatitude, longitude: kaabaLongitude)
        distanceToKaabaKm = userLoc.distance(from: kaabaLoc) / 1000.0
    }

    nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        let status = manager.authorizationStatus
        Task { @MainActor in
            self.authorizationStatus = status
            if status == .authorizedWhenInUse || status == .authorizedAlways {
                manager.startUpdatingLocation()
                if CLLocationManager.headingAvailable() {
                    manager.startUpdatingHeading()
                }
            }
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let latest = locations.last else { return }
        Task { @MainActor in
            self.userCoordinate = latest.coordinate
            self.computeQibla(from: latest.coordinate)
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didUpdateHeading newHeading: CLHeading) {
        let heading = newHeading.trueHeading >= 0 ? newHeading.trueHeading : newHeading.magneticHeading
        Task { @MainActor in
            self.currentHeadingDegrees = heading
            let aligned = self.isAlignedWithQibla
            if aligned && !self.wasAligned {
                self.feedbackGenerator.impactOccurred()
            }
            self.wasAligned = aligned
        }
    }
}
