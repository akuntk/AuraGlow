//
//  ContentView.swift
//  AuraGlow
//

import SwiftUI

struct ContentView: View {
    @EnvironmentObject var appState: AppState

    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                colors: [
                    Color.black,
                    Color(hex: "0D0D1A"),
                    Color(hex: "1A0D2E")
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            // Main content
            if appState.hasCompletedOnboarding {
                MainTabView()
            } else {
                OnboardingView()
            }
        }
    }
}

// MARK: - Main Tab View
struct MainTabView: View {
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            SmartCameraView()
                .tabItem {
                    Image(systemName: "camera.fill")
                    Text("Scan")
                }
                .tag(0)

            ResultsHistoryView()
                .tabItem {
                    Image(systemName: "sparkles")
                    Text("My Aura")
                }
                .tag(1)

            SettingsView()
                .tabItem {
                    Image(systemName: "gearshape.fill")
                    Text("Settings")
                }
                .tag(2)
        }
        .tint(Color(hex: "A855F7"))
    }
}

// MARK: - Placeholder Views
struct ResultsHistoryView: View {
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            Text("My Aura History")
                .font(.title)
                .foregroundColor(.white)
        }
    }
}

struct SettingsView: View {
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            Text("Settings")
                .font(.title)
                .foregroundColor(.white)
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(AppState())
}
