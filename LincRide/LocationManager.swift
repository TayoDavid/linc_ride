//
//  LocationManager.swift
//  LincRide
//
//  Created by Omotayo Olawoye on 05/10/2025.
//

import Foundation
import CoreLocation
import MapKit
import Combine

class LocationManager: NSObject, ObservableObject {
    private let locationManager = CLLocationManager()
    
    @Published var location: CLLocation?
    @Published var authorizationStatus: CLAuthorizationStatus = .notDetermined
    @Published var isLocationLoading = false
    @Published var locationError: String?
    @Published var region = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 6.5263286, longitude: 3.3868548),
        span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05)
    )
    
    // Default location (Lagos, Nigeria)
    private let defaultLocation = CLLocation(latitude: 6.5263286, longitude: 3.3868548)
    
    override init() {
        super.init()
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyBest
        locationManager.distanceFilter = 10
    }
    
    func requestLocationPermission() {
        locationManager.requestWhenInUseAuthorization()
    }
    
    func startLocationUpdates() {
        guard authorizationStatus == .authorizedWhenInUse || authorizationStatus == .authorizedAlways else {
            requestLocationPermission()
            return
        }
        
        isLocationLoading = true
        locationError = nil
        locationManager.startUpdatingLocation()
    }
    
    func stopLocationUpdates() {
        locationManager.stopUpdatingLocation()
        isLocationLoading = false
    }
    
    func getCurrentLocation() -> CLLocation? {
        return location ?? defaultLocation
    }
    
    func getCurrentLocationCoordinate() -> CLLocationCoordinate2D {
        return getCurrentLocation()?.coordinate ?? defaultLocation.coordinate
    }
}

// MARK: - CLLocationManagerDelegate
extension LocationManager: CLLocationManagerDelegate {
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }
        self.location = location
        self.isLocationLoading = false
        self.locationError = nil
        
        DispatchQueue.main.async {
            self.region = MKCoordinateRegion(
                center: location.coordinate,
                span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)
            )
        }
    }
    
    func locationManager(_ manager: CLLocationManager, didChangeAuthorization status: CLAuthorizationStatus) {
        DispatchQueue.main.async {
            self.authorizationStatus = status
        }
        
        switch status {
        case .authorizedWhenInUse, .authorizedAlways:
            startLocationUpdates()
        case .denied, .restricted:
            self.isLocationLoading = false
            self.locationError = "Location access denied. Please enable location access in Settings to search for nearby places."
        case .notDetermined:
            requestLocationPermission()
        @unknown default:
            break
        }
    }
    
    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        DispatchQueue.main.async {
            self.isLocationLoading = false
            self.locationError = "Failed to get location: \(error.localizedDescription)"
        }
    }
}
