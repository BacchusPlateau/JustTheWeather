//
//  ContentView.swift
//  JustTheWeather
//
//  Created by Bret Williams on 7/7/26.
//

import SwiftUI
import CoreLocation

struct ContentView: View {
    
    @StateObject private var locationManager = LocationManager()
    
    var body: some View {
        
        VStack(spacing: 20) {
            Text("Just the Weather")
                .font(.largeTitle)
                .bold()
            
            Button("Allow Location Access") {
                locationManager.requestPermission()
            }
            
            if let coordinate = locationManager.currentLocation {
                Text("Latitude: \(coordinate.latitude)")
                Text("Longitude: \(coordinate.longitude)")
            }
            
        }
        .padding()
    }
}

#Preview {
    ContentView()
}

