//
//  POI.swift
//  LincRide
//
//  Created by Omotayo Olawoye on 05/10/2025.
//

import Foundation
import SwiftData
import CoreLocation
import MapKit

@Model
final class POI {
    var id: String
    var name: String
    var category: String
    var address: String
    var phoneNumber: String?
    var website: String?
    var latitude: Double
    var longitude: Double
    var isFavorite: Bool
    var dateAdded: Date
    
    init(id: String, name: String, category: String, address: String, phoneNumber: String? = nil, website: String? = nil, latitude: Double, longitude: Double, isFavorite: Bool = false) {
        self.id = id
        self.name = name
        self.category = category
        self.address = address
        self.phoneNumber = phoneNumber
        self.website = website
        self.latitude = latitude
        self.longitude = longitude
        self.isFavorite = isFavorite
        self.dateAdded = Date()
    }
    
    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
}

// MARK: - POI Categories
enum POICategory: String, CaseIterable {
    case restaurant = "Restaurant"
    case cafe = "Cafe"
    case gasStation = "Gas Station"
    case hospital = "Hospital"
    case pharmacy = "Pharmacy"
    case bank = "Bank"
    case atm = "ATM"
    case hotel = "Hotel"
    case shopping = "Shopping"
    case entertainment = "Entertainment"
    
    var mapKitCategory: MKPointOfInterestCategory? {
        switch self {
        case .restaurant:
            return .restaurant
        case .cafe:
            return .cafe
        case .gasStation:
            return .gasStation
        case .hospital:
            return .hospital
        case .pharmacy:
            return .pharmacy
        case .bank:
            return .bank
        case .atm:
            return .atm
        case .hotel:
            return .hotel
        case .shopping:
            return .store
        case .entertainment:
            return .amusementPark
        }
    }
}
