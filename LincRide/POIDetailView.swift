//
//  POIDetailView.swift
//  LincRide
//
//  Created by Omotayo Olawoye on 05/10/2025.
//

import SwiftUI
import MapKit
import CoreLocation

struct POIDetailView: View {
    let poi: POI
    let isFavorite: Bool
    let onToggleFavorite: () -> Void
    
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Header
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text(poi.name)
                                .font(.title2)
                                .fontWeight(.bold)
                            
                            Spacer()
                            
                            Button(action: onToggleFavorite) {
                                Image(systemName: isFavorite ? "heart.fill" : "heart")
                                    .foregroundColor(isFavorite ? .red : .gray)
                                    .font(.title2)
                            }
                        }
                        
                        Text(poi.category)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    
                    Divider()
                    
                    // Address
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Address")
                            .font(.headline)
                        
                        Text(poi.address)
                            .font(.body)
                    }
                    
                    // Contact Information
                    if let phoneNumber = poi.phoneNumber {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Phone")
                                .font(.headline)
                            
                            Button(phoneNumber) {
                                if let url = URL(string: "tel:\(phoneNumber)") {
                                    UIApplication.shared.open(url)
                                }
                            }
                            .foregroundColor(.blue)
                        }
                    }
                    
                    if let website = poi.website {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Website")
                                .font(.headline)
                            
                            Button(website) {
                                if let url = URL(string: website) {
                                    UIApplication.shared.open(url)
                                }
                            }
                            .foregroundColor(.blue)
                        }
                    }
                    
                    // Map
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Location")
                            .font(.headline)
                        
                        if #available(iOS 17.0, *) {
                            Map(initialPosition: .region(MKCoordinateRegion(
                                center: poi.coordinate,
                                span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)
                            ))) {
                                Annotation(poi.name, coordinate: poi.coordinate) {
                                    Image(systemName: "mappin.circle.fill")
                                        .foregroundColor(.red)
                                        .font(.title)
                                }
                            }
                            .frame(height: 200)
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                        } else {
                            Map(
                                coordinateRegion: .constant(MKCoordinateRegion(
                                    center: poi.coordinate,
                                    span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)
                                )),
                                annotationItems: [poi]
                            ) { item in
                                MapAnnotation(coordinate: item.coordinate) {
                                    Image(systemName: "mappin.circle.fill")
                                        .foregroundColor(.red)
                                        .font(.title)
                                }
                            }
                            .frame(height: 200)
                            .cornerRadius(10)
                        }
                    }
                    
                    // Actions
                    VStack(spacing: 12) {
                        Button("Get Directions") {
                            openInMaps()
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                        
                        Button("Share Location") {
                            shareLocation()
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.gray.opacity(0.2))
                        .foregroundColor(.primary)
                        .cornerRadius(10)
                    }
                }
                .padding()
            }
            .navigationTitle("Place Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
    
    private func openInMaps() {
        // Compatible across iOS versions: open driving directions from current location to the POI
        let coordinate = CLLocationCoordinate2D(latitude: poi.latitude, longitude: poi.longitude)
        let placemark = MKPlacemark(coordinate: coordinate)
        let destination = MKMapItem(placemark: placemark)
        destination.name = poi.name
        
        let options = [MKLaunchOptionsDirectionsModeKey: MKLaunchOptionsDirectionsModeDriving]
        MKMapItem.openMaps(with: [.forCurrentLocation(), destination], launchOptions: options)
    }
    
    private func shareLocation() {
        let activityViewController = UIActivityViewController(
            activityItems: ["Check out \(poi.name) at \(poi.address)"],
            applicationActivities: nil
        )
        
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let window = windowScene.windows.first {
            window.rootViewController?.present(activityViewController, animated: true)
        }
    }
}

#Preview {
    POIDetailView(
        poi: POI(
            id: "1",
            name: "Sample Restaurant",
            category: "Restaurant",
            address: "123 Main St, City, State",
            phoneNumber: "(555) 123-4567",
            website: "https://example.com",
            latitude: 37.3349,
            longitude: -122.00902
        ),
        isFavorite: false,
        onToggleFavorite: {}
    )
}
