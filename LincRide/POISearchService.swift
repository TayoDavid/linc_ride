//
//  POISearchService.swift
//  LincRide
//
//  Created by Omotayo Olawoye on 05/10/2025.
//

import Foundation
import MapKit
import CoreLocation
import Combine
import Contacts

class POISearchService: NSObject, ObservableObject {
    @Published var searchResults: [POI] = []
    @Published var searchSuggestions: [String] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let searchCompleter = MKLocalSearchCompleter()
    
    override init() {
        super.init()
        searchCompleter.delegate = self
        searchCompleter.resultTypes = [.pointOfInterest, .address]
    }
    
    func searchNearbyPOIs(category: POICategory, center: CLLocationCoordinate2D, radius: CLLocationDistance = 5000) {
        isLoading = true
        errorMessage = nil
        
        let request = MKLocalSearch.Request()
        request.naturalLanguageQuery = category.rawValue
        request.region = MKCoordinateRegion(
            center: center,
            latitudinalMeters: radius * 2,
            longitudinalMeters: radius * 2
        )
        
        if let mapKitCategory = category.mapKitCategory {
            request.pointOfInterestFilter = MKPointOfInterestFilter(including: [mapKitCategory])
        }
        
        let search = MKLocalSearch(request: request)
        search.start { [weak self] response, error in
            DispatchQueue.main.async {
                self?.isLoading = false
                
                if let error = error {
                    self?.errorMessage = "Search failed: \(error.localizedDescription)"
                    return
                }
                
                guard let response = response else {
                    self?.errorMessage = "No results found"
                    return
                }
                
                self?.searchResults = response.mapItems.compactMap { mapItem -> POI? in
                    guard let name = mapItem.name else { return nil }
                    
                    guard let coordinate = POISearchService.coordinate(from: mapItem) else {
                        return nil
                    }
                    
                    let addressString = POISearchService.formattedAddress(from: mapItem)
                    
                    return POI(
                        id: UUID().uuidString,
                        name: name,
                        category: category.rawValue,
                        address: addressString,
                        phoneNumber: mapItem.phoneNumber,
                        website: mapItem.url?.absoluteString,
                        latitude: coordinate.latitude,
                        longitude: coordinate.longitude
                    )
                }
            }
        }
    }
    
    func searchWithQuery(_ query: String, center: CLLocationCoordinate2D, radius: CLLocationDistance = 5000) {
        isLoading = true
        errorMessage = nil
        
        let request = MKLocalSearch.Request()
        request.naturalLanguageQuery = query
        request.region = MKCoordinateRegion(
            center: center,
            latitudinalMeters: radius * 2,
            longitudinalMeters: radius * 2
        )
        
        let search = MKLocalSearch(request: request)
        search.start { [weak self] response, error in
            DispatchQueue.main.async {
                self?.isLoading = false
                
                if let error = error {
                    self?.errorMessage = "Search failed: \(error.localizedDescription)"
                    return
                }
                
                guard let response = response else {
                    self?.errorMessage = "No results found"
                    return
                }
                
                self?.searchResults = response.mapItems.compactMap { mapItem -> POI? in
                    guard let name = mapItem.name else { return nil }
                    
                    guard let coordinate = POISearchService.coordinate(from: mapItem) else {
                        return nil
                    }
                    
                    let categoryString = self?.determineCategory(from: mapItem) ?? "Other"
                    let addressString = POISearchService.formattedAddress(from: mapItem)
                    
                    return POI(
                        id: UUID().uuidString,
                        name: name,
                        category: categoryString,
                        address: addressString,
                        phoneNumber: mapItem.phoneNumber,
                        website: mapItem.url?.absoluteString,
                        latitude: coordinate.latitude,
                        longitude: coordinate.longitude
                    )
                }
            }
        }
    }
    
    private func determineCategory(from mapItem: MKMapItem) -> String {
        guard let pointOfInterestCategory = mapItem.pointOfInterestCategory else {
            return "Other"
        }
        
        switch pointOfInterestCategory {
        case .restaurant:
            return "Restaurant"
        case .cafe:
            return "Cafe"
        case .gasStation:
            return "Gas Station"
        case .hospital:
            return "Hospital"
        case .pharmacy:
            return "Pharmacy"
        case .bank:
            return "Bank"
        case .atm:
            return "ATM"
        case .hotel:
            return "Hotel"
        case .store:
            return "Shopping"
        case .amusementPark:
            return "Entertainment"
        default:
            return "Other"
        }
    }
    
    func updateSearchQuery(_ query: String) {
        searchCompleter.queryFragment = query
    }
    
    // MARK: - Helpers for coordinate and address formatting
    private static func coordinate(from mapItem: MKMapItem) -> CLLocationCoordinate2D? {
        if #available(iOS 18.0, *) {
            return mapItem.location.coordinate
        } else {
            return mapItem.placemark.coordinate
        }
    }
    
    private static func formattedAddress(from mapItem: MKMapItem) -> String {
        // Prefer CNPostalAddress via MKPlacemark when available (iOS 11+)
        if let postal = mapItem.placemark.postalAddress {
            let formatter = CNPostalAddressFormatter()
            formatter.style = .mailingAddress
            let formatted = formatter.string(from: postal)
            let singleLine = formatted
                .split(separator: "\n")
                .map { String($0).trimmingCharacters(in: CharacterSet.whitespacesAndNewlines) }
                .filter { !$0.isEmpty }
                .joined(separator: ", ")
            if !singleLine.isEmpty {
                return singleLine
            }
        }
        
        // Fallback: build from MKPlacemark components
        return formattedAddress(from: mapItem.placemark)
    }
    
    // MARK: - Address formatting helper (pre-iOS 26 using MKPlacemark)
    private static func formattedAddress(from placemark: MKPlacemark) -> String {
        let street = [placemark.subThoroughfare, placemark.thoroughfare]
            .compactMap { $0 }
            .joined(separator: " ")
        let cityState = [placemark.locality, placemark.administrativeArea]
            .compactMap { $0 }
            .joined(separator: ", ")
        
        var parts: [String] = []
        if !street.isEmpty { parts.append(street) }
        if !cityState.isEmpty { parts.append(cityState) }
        if let postalCode = placemark.postalCode { parts.append(postalCode) }
        if let country = placemark.country { parts.append(country) }
        
        return parts.isEmpty ? "Address not available" : parts.joined(separator: ", ")
    }
}

// MARK: - MKLocalSearchCompleterDelegate
extension POISearchService: MKLocalSearchCompleterDelegate {
    func completerDidUpdateResults(_ completer: MKLocalSearchCompleter) {
        searchSuggestions = completer.results.map { $0.title }
    }
    
    func completer(_ completer: MKLocalSearchCompleter, didFailWithError error: Error) {
        print("Search completer error: \(error.localizedDescription)")
    }
}
