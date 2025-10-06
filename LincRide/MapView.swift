//
//  MapView.swift
//  LincRide
//
//  Created by Omotayo Olawoye on 02/10/2025.
//

import SwiftUI
import MapKit
import CoreLocation
import SwiftData

struct MapView: View {
    @StateObject private var locationManager = LocationManager()
    @StateObject private var searchService = POISearchService()
    @Environment(\.modelContext) private var modelContext
    @Query private var favoritePOIs: [POI]
    
    @State private var selectedPOI: POI?
    @State private var showingPOIDetail = false
    @State private var selectedCategory: POICategory = .restaurant
    @State private var searchText = ""
    @State private var showingSearchSuggestions = false
    
    var body: some View {
        NavigationView {
            ZStack {
                // Map
                if #available(iOS 17.0, *) {
                    Map(initialPosition: .region(locationManager.region)) {
                        // User location
                        if let location = locationManager.location {
                            Annotation("My Location", coordinate: location.coordinate) {
                                Image(systemName: "location.circle.fill")
                                    .foregroundColor(.blue)
                                    .font(.title2)
                            }
                        } else if !locationManager.isLocationLoading {
                            // Show default location when user location is not available
                            Annotation("Default Location", coordinate: locationManager.getCurrentLocationCoordinate()) {
                                Image(systemName: "location.circle")
                                    .foregroundColor(.gray)
                                    .font(.title2)
                            }
                        }
                        
                        // POI annotations
                        ForEach(searchService.searchResults) { poi in
                            Annotation(poi.name, coordinate: poi.coordinate) {
                                POIAnnotationView(poi: poi, isFavorite: favoritePOIs.contains { $0.id == poi.id })
                                    .onTapGesture {
                                        selectedPOI = poi
                                        showingPOIDetail = true
                                    }
                            }
                        }
                    }
                    .mapStyle(.standard)
                    .onMapCameraChange { context in
                        locationManager.region = context.region
                    }
                } else {
                    Map(coordinateRegion: $locationManager.region, annotationItems: searchService.searchResults) { poi in
                        MapAnnotation(coordinate: poi.coordinate) {
                            POIAnnotationView(poi: poi, isFavorite: favoritePOIs.contains { $0.id == poi.id })
                                .onTapGesture {
                                    selectedPOI = poi
                                    showingPOIDetail = true
                                }
                        }
                    }
                }
                
                // Search Interface
                VStack {
                    SearchBarView(
                        searchText: $searchText,
                        showingSuggestions: $showingSearchSuggestions,
                        suggestions: searchService.searchSuggestions,
                        onSearch: performSearch,
                        onSuggestionSelected: { suggestion in
                            searchText = suggestion
                            performSearch()
                        }
                    )
                    
                    Spacer()
                    
                    // Category Picker
                    CategoryPickerView(selectedCategory: $selectedCategory) {
                        searchNearbyPOIs()
                    }
                    
                    // Search Button
                    Button(action: searchNearbyPOIs) {
                        HStack {
                            if searchService.isLoading || locationManager.isLocationLoading {
                                ProgressView()
                                    .scaleEffect(0.8)
                            } else {
                                Image(systemName: "magnifyingglass")
                            }
                            Text(locationManager.isLocationLoading ? "Getting Location..." : "Search Nearby")
                        }
                        .foregroundColor(.white)
                        .padding()
                        .background(Color.blue)
                        .cornerRadius(10)
                    }
                    .disabled(searchService.isLoading || locationManager.isLocationLoading)
                    .padding(.horizontal)
                }
            }
            .navigationTitle("LincRide")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Favorites") {
                        // Show favorites list
                    }
                }
            }
            .onAppear {
                locationManager.requestLocationPermission()
                locationManager.startLocationUpdates()
            }
            .sheet(isPresented: $showingPOIDetail) {
                if let poi = selectedPOI {
                    POIDetailView(poi: poi, isFavorite: favoritePOIs.contains { $0.id == poi.id }) {
                        toggleFavorite(poi)
                    }
                }
            }
            .alert("Error", isPresented: .constant(searchService.errorMessage != nil || locationManager.locationError != nil)) {
                Button("OK") {
                    searchService.errorMessage = nil
                    locationManager.locationError = nil
                }
            } message: {
                Text(searchService.errorMessage ?? locationManager.locationError ?? "")
            }
        }
    }
    
    private func searchNearbyPOIs() {
        // Use the improved location handling
        let coordinate = locationManager.getCurrentLocationCoordinate()
        searchService.searchNearbyPOIs(category: selectedCategory, center: coordinate)
    }
    
    private func performSearch() {
        // Use the improved location handling
        let coordinate = locationManager.getCurrentLocationCoordinate()
        searchService.searchWithQuery(searchText, center: coordinate)
        showingSearchSuggestions = false
    }
    
    private func toggleFavorite(_ poi: POI) {
        if let existingPOI = favoritePOIs.first(where: { $0.id == poi.id }) {
            existingPOI.isFavorite.toggle()
            if !existingPOI.isFavorite {
                modelContext.delete(existingPOI)
            }
        } else {
            let newPOI = POI(
                id: poi.id,
                name: poi.name,
                category: poi.category,
                address: poi.address,
                phoneNumber: poi.phoneNumber,
                website: poi.website,
                latitude: poi.latitude,
                longitude: poi.longitude,
                isFavorite: true
            )
            modelContext.insert(newPOI)
        }
    }
}

// MARK: - POI Annotation View
struct POIAnnotationView: View {
    let poi: POI
    let isFavorite: Bool
    
    var body: some View {
        VStack {
            Image(systemName: categoryIcon)
                .foregroundColor(.white)
                .font(.title2)
                .frame(width: 30, height: 30)
                .background(categoryColor)
                .clipShape(Circle())
            
            if isFavorite {
                Image(systemName: "heart.fill")
                    .foregroundColor(.red)
                    .font(.caption)
            }
        }
    }
    
    private var categoryIcon: String {
        switch poi.category {
        case "Restaurant":
            return "fork.knife"
        case "Cafe":
            return "cup.and.saucer"
        case "Gas Station":
            return "fuelpump"
        case "Hospital":
            return "cross"
        case "Pharmacy":
            return "pills"
        case "Bank":
            return "banknote"
        case "ATM":
            return "creditcard"
        case "Hotel":
            return "bed.double"
        case "Shopping":
            return "bag"
        case "Entertainment":
            return "gamecontroller"
        default:
            return "mappin"
        }
    }
    
    private var categoryColor: Color {
        switch poi.category {
        case "Restaurant":
            return .orange
        case "Cafe":
            return .brown
        case "Gas Station":
            return .yellow
        case "Hospital":
            return .red
        case "Pharmacy":
            return .green
        case "Bank":
            return .blue
        case "ATM":
            return .purple
        case "Hotel":
            return .pink
        case "Shopping":
            return .cyan
        case "Entertainment":
            return .mint
        default:
            return .gray
        }
    }
}

// MARK: - Search Bar View
struct SearchBarView: View {
    @Binding var searchText: String
    @Binding var showingSuggestions: Bool
    let suggestions: [String]
    let onSearch: () -> Void
    let onSuggestionSelected: (String) -> Void
    
    var body: some View {
        VStack {
            HStack {
                if #available(iOS 17.0, *) {
                    TextField("Search places...", text: $searchText)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .onSubmit {
                            onSearch()
                        }
                        .onChange(of: searchText) { _, newValue in
                            showingSuggestions = !newValue.isEmpty
                        }
                } else {
                    TextField("Search places...", text: $searchText)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .onSubmit {
                            onSearch()
                        }
                        .onChange(of: searchText) { newValue in
                            showingSuggestions = !newValue.isEmpty
                        }
                }
                
                Button("Search") {
                    onSearch()
                }
                .disabled(searchText.isEmpty)
            }
            .padding()
            
            if showingSuggestions && !suggestions.isEmpty {
                List(suggestions, id: \.self) { suggestion in
                    Button(suggestion) {
                        onSuggestionSelected(suggestion)
                    }
                    .foregroundColor(.primary)
                }
                .frame(maxHeight: 200)
                .background(Color(.systemBackground))
                .cornerRadius(8)
                .padding(.horizontal)
            }
        }
    }
}

// MARK: - Category Picker View
struct CategoryPickerView: View {
    @Binding var selectedCategory: POICategory
    let onCategoryChanged: () -> Void
    
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(POICategory.allCases, id: \.self) { category in
                    Button(category.rawValue) {
                        selectedCategory = category
                        onCategoryChanged()
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(selectedCategory == category ? Color.blue : Color.gray.opacity(0.2))
                    .foregroundColor(selectedCategory == category ? .white : .primary)
                    .cornerRadius(20)
                }
            }
            .padding(.horizontal)
        }
    }
}

#Preview {
    MapView()
        .modelContainer(for: POI.self, inMemory: true)
}
