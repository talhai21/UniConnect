//
//  ContentView.swift
//  Laurier Connect
//
//  Created by Chukwuka Okwusiuno on 2024-10-17.
//
import SwiftUI
import MapKit
import CoreLocation

extension CLLocationCoordinate2D: Hashable {
    public func hash(into hasher: inout Hasher) {
        hasher.combine(latitude)
        hasher.combine(longitude)
    }

    public static func == (lhs: CLLocationCoordinate2D, rhs: CLLocationCoordinate2D) -> Bool {
        lhs.latitude == rhs.latitude && lhs.longitude == rhs.longitude
    }
}

// MARK: - Models
struct User: Identifiable, Codable, Hashable {
    let id: String
    var fullName: String
    var email: String
    var major: String
    var profileImage: Data?
    var connections: Set<String>
    
    init(id: String, fullName: String, email: String, major: String, profileImage: Data? = nil, connections: Set<String> = []) {
        self.id = id
        self.fullName = fullName
        self.email = email
        self.major = major
        self.profileImage = profileImage
        self.connections = connections
    }
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
    
    static func == (lhs: User, rhs: User) -> Bool {
        lhs.id == rhs.id
    }
}

enum CrowdStatus: String, CaseIterable {
    case unknown = "Unknown"
    case empty = "Empty"
    case notCrowded = "Not Crowded"
    case veryBusy = "Very Busy"
    
    var color: Color {
        switch self {
        case .unknown: return .gray
        case .empty: return .green
        case .notCrowded: return .yellow
        case .veryBusy: return .red
        }
    }
}

struct StudySpace: Identifiable, Hashable {
    let id: String
    var building: String
    var name: String
    var location: String
    var hours: String
    var restrictions: String
    var crowdStatus: String

    init(id: String = UUID().uuidString, building: String, name: String, location: String, hours: String, restrictions: String, crowdStatus: String) {
        self.id = id
        self.building = building
        self.name = name
        self.location = location
        self.hours = hours
        self.restrictions = restrictions
        self.crowdStatus = crowdStatus
    }

    static func == (lhs: StudySpace, rhs: StudySpace) -> Bool {
        lhs.id == rhs.id
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}

struct CampusBuilding: Identifiable, Hashable {
    let id = UUID()
    let name: String
    let code: String
    let description: String
    let coordinates: CLLocationCoordinate2D
    let services: [String]
    let imageNames: [String]

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }

    static func == (lhs: CampusBuilding, rhs: CampusBuilding) -> Bool {
        lhs.id == rhs.id
    }
}

enum VenueType: String, CaseIterable {
    case restaurant = "Restaurant"
    case bar = "Bar"
    case club = "Club"
    
    var icon: String {
        switch self {
        case .restaurant: return "fork.knife"
        case .bar: return "wineglass.fill"
        case .club: return "music.note"
        }
    }
    
    var color: Color {
        switch self {
        case .restaurant: return .orange
        case .bar: return .purple
        case .club: return .pink
        }
    }
}

struct EntertainmentVenue: Identifiable, Hashable {
    let id: String
    let name: String
    let type: VenueType
    let address: String
    let hours: String
    let description: String
    let coordinates: CLLocationCoordinate2D
    let phoneNumber: String?
    let website: String?
    
    init(id: String = UUID().uuidString, name: String, type: VenueType, address: String, hours: String, description: String, coordinates: CLLocationCoordinate2D, phoneNumber: String? = nil, website: String? = nil) {
        self.id = id
        self.name = name
        self.type = type
        self.address = address
        self.hours = hours
        self.description = description
        self.coordinates = coordinates
        self.phoneNumber = phoneNumber
        self.website = website
    }
    
    static func == (lhs: EntertainmentVenue, rhs: EntertainmentVenue) -> Bool {
        lhs.id == rhs.id
    }
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}

struct RouteInfo {
    let route: MKRoute
    let destination: CampusBuilding
}

struct RouteStep: Identifiable {
    let id = UUID()
    let instruction: String
    let distance: String
}

// MARK: - Stores
class UserSettings: ObservableObject {
    @Published var currentUser: User?
    @AppStorage("isLoggedIn") var isLoggedIn = false
    
    func login(user: User) {
        self.currentUser = user
        self.isLoggedIn = true
    }
    
    func logout() {
        self.currentUser = nil
        self.isLoggedIn = false
    }
    
    func updateProfileImage(_ imageData: Data) {
        if var user = currentUser {
            user.profileImage = imageData
            currentUser = user
        }
    }
    
    func deleteAccount() {
        self.currentUser = nil
        self.isLoggedIn = false
    }
}

class StudySpaceStore: ObservableObject {
    @Published var studySpaces: [StudySpace] = []
    
    init() {
        let spaces = [
            // Bricker Academic Building
            StudySpace(building: "Bricker Academic Building", name: "Second and Third Floor", location: "Second and Third Floor", hours: "7:00 AM - 11:00 PM", restrictions: "None", crowdStatus: "Unknown"),
            
            // Fred Nichols Campus Centre
            StudySpace(building: "Fred Nichols Campus Centre", name: "24-Hour Lounge", location: "Second Floor", hours: "Always Open", restrictions: "None", crowdStatus: "Unknown"),
            StudySpace(building: "Fred Nichols Campus Centre", name: "Concourse", location: "First Floor", hours: "Always Open", restrictions: "None; OneCard required to access from 11 p.m. – 7 a.m.", crowdStatus: "Unknown"),
            StudySpace(building: "Fred Nichols Campus Centre", name: "Solarium", location: "First Floor", hours: "Always Open", restrictions: "None; OneCard required to access from 11 p.m. – 7 a.m.", crowdStatus: "Unknown"),
            
            // Lazaridis Hall
            StudySpace(building: "Lazaridis Hall", name: "Lazaridis Hall", location: "All Floors", hours: "7:00 AM - Midnight", restrictions: "None; OneCard required from 11 p.m. – midnight", crowdStatus: "Unknown"),
            
            // Library
            StudySpace(building: "Library", name: "Library Inside", location: "All Floors", hours: "Weekdays 8:30 AM - 10:00 PM; Saturdays and Sundays 11:00 AM - 5:00 PM", restrictions: "None; seventh floor is a quiet study zone", crowdStatus: "Unknown")
        ]
        
        // Load saved crowd statuses from AppStorage and apply to studySpaces
        self.studySpaces = spaces.map { space in
            var mutableSpace = space
            let key = Self.storageKey(for: space)
            if let savedStatus = UserDefaults.standard.string(forKey: key) {
                mutableSpace.crowdStatus = savedStatus
            }
            return mutableSpace
        }
    }
    
    func fetchAllSpaces() {
        // This method is used to simulate refresh.
        for index in studySpaces.indices {
            let key = Self.storageKey(for: studySpaces[index])
            if let savedStatus = UserDefaults.standard.string(forKey: key) {
                studySpaces[index].crowdStatus = savedStatus
            }
        }
    }

    func updateCrowdStatus(for space: StudySpace, to newStatus: String) {
        if let index = studySpaces.firstIndex(where: { $0.id == space.id }) {
            studySpaces[index].crowdStatus = newStatus
            let key = Self.storageKey(for: studySpaces[index])
            UserDefaults.standard.set(newStatus, forKey: key)
            fetchAllSpaces()
        }
    }
    
    private static func storageKey(for space: StudySpace) -> String {
        "crowdStatus_\(space.id)"
    }
}

class EntertainmentStore: ObservableObject {
    @Published var venues: [EntertainmentVenue] = []
    
    init() {
        let venues = [
            // Restaurants
            EntertainmentVenue(
                name: "Osmow's Shawarma",
                type: .restaurant,
                address: "210 King St N, Waterloo, ON N2J 2Y7",
                hours: "Sunday - Thursday: 9:30 AM - 4:00 AM, Friday - Saturday: 9:30 AM - 5:00 AM",
                description: "Fresh shawarma and Mediterranean cuisine",
                coordinates: CLLocationCoordinate2D(latitude: 43.4735, longitude: -80.5270)
            ),
            EntertainmentVenue(
                name: "Church's Texas Chicken",
                type: .restaurant,
                address: "247 King St N Unit 4, Waterloo, ON N2J 2Y8",
                hours: "Sunday - Wednesday: 10:00 AM - 3:00 AM, Thursday - Saturday: 10:00 AM - 4:00 AM",
                description: "Southern-style fried chicken and sides",
                coordinates: CLLocationCoordinate2D(latitude: 43.4732, longitude: -80.5268)
            ),
            EntertainmentVenue(
                name: "Juicy Birds Nashville Hot Chicken",
                type: .restaurant,
                address: "220 King St N Unit F, Waterloo, ON N2J 2Y7",
                hours: "Sunday: 12:00 PM - 3:00 AM, Monday - Wednesday: 12:00 PM - 1:00 AM, Thursday - Saturday: 12:00 PM - 3:00 AM",
                description: "Spicy Nashville-style hot chicken",
                coordinates: CLLocationCoordinate2D(latitude: 43.4734, longitude: -80.5269)
            ),
            EntertainmentVenue(
                name: "Burger Factory Waterloo",
                type: .restaurant,
                address: "253 King St N, Waterloo, ON N2J 2Y8",
                hours: "Sunday - Thursday: 12:00 PM - 3:00 AM, Friday - Saturday: 12:00 PM - 4:00 AM",
                description: "Gourmet burgers and comfort food",
                coordinates: CLLocationCoordinate2D(latitude: 43.4731, longitude: -80.5267)
            ),
            EntertainmentVenue(
                name: "Gyubee Japanese Grill",
                type: .restaurant,
                address: "253 King St N, Waterloo, ON N2J 2Y8",
                hours: "Sunday - Saturday: 12:00 PM - 10:30 PM",
                description: "Japanese BBQ and grill restaurant",
                coordinates: CLLocationCoordinate2D(latitude: 43.4731, longitude: -80.5267)
            ),
            EntertainmentVenue(
                name: "Shawarma - The Chef Signature Halal Food",
                type: .restaurant,
                address: "255 King St N Unit 10, Waterloo, ON N2J 4V2",
                hours: "Sunday - Wednesday: 11:00 AM - 1:00 AM, Thursday: 11:00 AM - 2:00 AM, Friday - Saturday: 11:00 AM - 3:30 AM",
                description: "Halal shawarma and Middle Eastern cuisine",
                coordinates: CLLocationCoordinate2D(latitude: 43.4730, longitude: -80.5266)
            ),
            EntertainmentVenue(
                name: "Lazeez Shawarma",
                type: .restaurant,
                address: "255 King St N #14, Waterloo, ON N2J 4V2",
                hours: "Sunday: 11:00 AM - 2:00 AM, Monday - Thursday: 11:00 AM - 3:00 AM, Friday - Saturday: 11:00 AM - 4:00 AM",
                description: "Fresh shawarma and Mediterranean dishes",
                coordinates: CLLocationCoordinate2D(latitude: 43.4730, longitude: -80.5266)
            ),
            
            // Bars
            EntertainmentVenue(
                name: "Ethel's Lounge",
                type: .bar,
                address: "114 King St N, Waterloo, ON N2J 2X6",
                hours: "Sunday - Monday: 11:00 AM - 12:00 AM, Tuesday - Thursday: 11:00 AM - 1:00 AM, Friday - Saturday: 11:00 AM - 2:00 AM",
                description: "Cozy lounge with craft cocktails and live music",
                coordinates: CLLocationCoordinate2D(latitude: 43.4740, longitude: -80.5275)
            ),
            EntertainmentVenue(
                name: "The Pub On King",
                type: .bar,
                address: "77 King St N, Waterloo, ON N2J 2X3",
                hours: "Sunday: 4:00 PM - 11:00 PM, Monday: 6:00 PM - 11:00 PM, Tuesday - Wednesday: 4:00 PM - 11:00 PM, Thursday - Saturday: 4:00 PM - 2:00 AM",
                description: "Traditional pub with sports viewing and pub fare",
                coordinates: CLLocationCoordinate2D(latitude: 43.4742, longitude: -80.5277)
            ),
            
            // Clubs
            EntertainmentVenue(
                name: "Pasha Shisha",
                type: .club,
                address: "253 King St N Unit FC6, Waterloo, ON N2J 2Y8",
                hours: "Sunday - Thursday: 2:00 PM - 1:00 AM, Friday - Saturday: 2:00 PM - 3:00 AM",
                description: "Shisha lounge with music and entertainment",
                coordinates: CLLocationCoordinate2D(latitude: 43.4731, longitude: -80.5267)
            ),
            EntertainmentVenue(
                name: "Phil's Grandson's Place",
                type: .club,
                address: "220 King St N, Waterloo, ON N2J 4Z4",
                hours: "Sunday: 10:00 PM - 2:00 AM, Monday - Thursday: Closed, Friday - Saturday: 10:00 PM - 2:00 AM",
                description: "Nightclub with DJs and dancing",
                coordinates: CLLocationCoordinate2D(latitude: 43.4734, longitude: -80.5269)
            ),
            EntertainmentVenue(
                name: "The Drink Uptown",
                type: .club,
                address: "56 King St N, Waterloo, ON N2J 2X1",
                hours: "Sunday - Wednesday: Closed, Thursday: 10:00 PM - 2:00 AM, Friday - Saturday: 9:30 PM - 2:00 AM",
                description: "Uptown nightclub with live entertainment",
                coordinates: CLLocationCoordinate2D(latitude: 43.4745, longitude: -80.5280)
            ),
            EntertainmentVenue(
                name: "RARE NIGHTCLUB & EVENTS CENTRE",
                type: .club,
                address: "24 King St N, Waterloo, ON N2J 2W7",
                hours: "Sunday - Thursday: Closed, Friday - Saturday: 10:00 PM - 2:30 AM",
                description: "Premier nightclub and events venue",
                coordinates: CLLocationCoordinate2D(latitude: 43.4748, longitude: -80.5283)
            )
        ]
        
        self.venues = venues
    }
    
    func fetchAllVenues() {
        // No need to reload anything since we don't have crowd status
    }
}

// MARK: - App Entry Point
@main
struct LaurierConnectApp: App {
    @StateObject private var userSettings = UserSettings()
    @StateObject private var studySpaceStore = StudySpaceStore()
    @StateObject private var entertainmentStore = EntertainmentStore()
    
    init() {
        // Initialize any other necessary setup
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(userSettings)
                .environmentObject(studySpaceStore)
                .environmentObject(entertainmentStore)
        }
    }
}

// MARK: - Views
struct ContentView: View {
    @State private var started = false
    @State private var selectedUniversity: University? = nil
    
    var body: some View {
        if !started {
            WelcomeScreen(started: $started)
        } else if selectedUniversity == nil {
            UniversitySelectionView(selectedUniversity: $selectedUniversity)
        } else {
            MainTabView(selectedUniversity: $selectedUniversity)
        }
    }
}

struct WelcomeScreen: View {
    @Binding var started: Bool
    @State private var isPressed = false
    var body: some View {
        ZStack {
            Color(red: 0.09, green: 0.18, blue: 0.36) // Nice blue background
                .ignoresSafeArea()
            VStack(spacing: 24) {
                Image(systemName: "graduationcap.fill")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 120, height: 120)
                    .foregroundColor(.white)
                    .background(
                        Circle()
                            .fill(Color.white.opacity(0.2))
                            .frame(width: 180, height: 180)
                    )
                    .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 10)
                Text("Welcome to UniConnect")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                Text("Your campus, your connections, one app.")
                    .font(.title3)
                    .foregroundColor(.white.opacity(0.85))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
                Button(action: {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                        isPressed = true
                    }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                        isPressed = false
                        started = true
                    }
                }) {
                    Text("Let's Get Started")
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .cornerRadius(10)
                        .padding(.horizontal, 60)
                }
                .scaleEffect(isPressed ? 0.96 : 1.0)
            }
            .padding(.top, 100)
        }
    }
}

// Adaptive sheet/fullScreen extension
extension View {
    @ViewBuilder
    func adaptiveSheet<Content: View>(isPresented: Binding<Bool>, onDismiss: (() -> Void)? = nil, @ViewBuilder content: @escaping () -> Content) -> some View {
        if UIDevice.current.userInterfaceIdiom == .pad {
            self.sheet(isPresented: isPresented, onDismiss: onDismiss) {
                content()
                    .frame(minWidth: 400, idealWidth: 500, maxWidth: 600,
                           minHeight: 500, idealHeight: 600, maxHeight: 700)
                    .presentationDetents([.medium, .large])
                    .presentationDragIndicator(.visible)
            }
        } else {
            self.fullScreenCover(isPresented: isPresented, onDismiss: onDismiss, content: content)
        }
    }
    
    @ViewBuilder
    func adaptForiPad() -> some View {
        if UIDevice.current.userInterfaceIdiom == .pad {
            self
                .frame(width: 500, height: 600)
                .background(Color(.systemBackground))
                .cornerRadius(20)
                .shadow(radius: 10)
        } else {
            self
        }
    }
}

struct MainTabView: View {
    @Binding var selectedUniversity: University?
    @State private var showSettings = false
    var body: some View {
        let accent = selectedUniversity?.themeColor ?? Color.blue
        Group {
            if UIDevice.current.userInterfaceIdiom == .pad {
                NavigationSplitView {
                    SidebarView(selectedUniversity: selectedUniversity ?? .laurier, showSettings: $showSettings)
                } detail: {
                    CampusNavigationView(selectedUniversity: selectedUniversity ?? .laurier)
                        .navigationTitle("Campus Map")
                }
                .sheet(isPresented: $showSettings) {
                    SettingsView(onSwitchUniversity: {
                        selectedUniversity = nil
                        showSettings = false
                    })
                }
            } else {
                TabView {
                    if selectedUniversity == .guelph {
                        CampusNavigationView(selectedUniversity: .guelph)
                            .tabItem {
                                Label("Map", systemImage: "map.fill")
                            }
                        SettingsView(onSwitchUniversity: {
                            selectedUniversity = nil
                        })
                        .tabItem {
                            Label("Settings", systemImage: "gearshape.fill")
                        }
                    } else if selectedUniversity == .uwaterloo {
                        CampusNavigationView(selectedUniversity: .uwaterloo)
                            .tabItem {
                                Label("Map", systemImage: "map.fill")
                            }
                        EntertainmentView()
                            .tabItem {
                                Label("Entertainment", systemImage: "party.popper.fill")
                            }
                        SettingsView(onSwitchUniversity: {
                            selectedUniversity = nil
                        })
                        .tabItem {
                            Label("Settings", systemImage: "gearshape.fill")
                        }
                    } else {
                        CampusNavigationView(selectedUniversity: selectedUniversity ?? .laurier)
                            .tabItem {
                                Label("Map", systemImage: "map.fill")
                            }
                        StudySpacesView()
                            .tabItem {
                                Label("Study", systemImage: "book.fill")
                            }
                        EntertainmentView()
                            .tabItem {
                                Label("Entertainment", systemImage: "party.popper.fill")
                            }
                        SettingsView(onSwitchUniversity: {
                            selectedUniversity = nil
                        })
                        .tabItem {
                            Label("Settings", systemImage: "gearshape.fill")
                        }
                    }
                }
                .accentColor(accent)
            }
        }
    }
}

struct SidebarView: View {
    let selectedUniversity: University
    @Binding var showSettings: Bool
    var body: some View {
        List {
            Section(header: Text("Navigation").font(.headline)) {
                NavigationLink {
                    CampusNavigationView(selectedUniversity: selectedUniversity)
                } label: {
                    Label("Map", systemImage: "map.fill")
                }
                .listRowBackground(Color(.systemGray6))
                if selectedUniversity == .laurier {
                    NavigationLink {
                        StudySpacesView()
                    } label: {
                        Label("Study Spaces", systemImage: "book.fill")
                    }
                    .listRowBackground(Color(.systemGray6))
                    NavigationLink {
                        EntertainmentView()
                    } label: {
                        Label("Entertainment", systemImage: "party.popper.fill")
                    }
                    .listRowBackground(Color(.systemGray6))
                } else if selectedUniversity == .uwaterloo {
                    NavigationLink {
                        EntertainmentView()
                    } label: {
                        Label("Entertainment", systemImage: "party.popper.fill")
                    }
                    .listRowBackground(Color(.systemGray6))
                }
                Button(action: { showSettings = true }) {
                    Label("Settings", systemImage: "gearshape.fill")
                }
                .listRowBackground(Color(.systemGray6))
            }
        }
        .listStyle(.sidebar)
        .navigationTitle("Laurier Connect")
    }
}

struct SettingsView: View {
    var onSwitchUniversity: () -> Void
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Account")) {
                    Button(action: onSwitchUniversity) {
                        HStack {
                            Image(systemName: "arrow.2.squarepath")
                            Text("Switch University")
                        }
                    }
                }
            }
            .navigationTitle("Settings")
        }
    }
}

// MARK: - Study Spaces View
struct StudySpacesView: View {
    @EnvironmentObject var studySpaceStore: StudySpaceStore
    @State private var selectedSpace: StudySpace?
    @State private var path: [String] = []
    @State private var refreshTimer: Timer? = nil
    
    var body: some View {
        if UIDevice.current.userInterfaceIdiom == .pad {
            NavigationSplitView {
                List(studySpaceStore.studySpaces, selection: $selectedSpace) { space in
                    NavigationLink(value: space) {
                        StudySpaceRow(space: space)
                    }
                    .tag(space)
                }
                .id(studySpaceStore.studySpaces.map { $0.crowdStatus + $0.id }.joined())
                .navigationTitle("Study Spaces")
                .refreshable {
                    studySpaceStore.fetchAllSpaces()
                }
            } detail: {
                if let selectedSpace {
                    if let index = studySpaceStore.studySpaces.firstIndex(where: { $0.id == selectedSpace.id }) {
                        StudySpaceDetailView(space: $studySpaceStore.studySpaces[index])
                            .environmentObject(studySpaceStore)
                    } else {
                        Text("Select a study space")
                            .foregroundColor(.secondary)
                    }
                } else {
                    Text("Select a study space")
                        .foregroundColor(.secondary)
                }
            }
            .onAppear {
                refreshTimer?.invalidate()
                refreshTimer = Timer.scheduledTimer(withTimeInterval: 30, repeats: true) { _ in
                    studySpaceStore.fetchAllSpaces()
                }
            }
            .onDisappear {
                refreshTimer?.invalidate()
                refreshTimer = nil
            }
        } else {
            NavigationStack(path: $path) {
                List(studySpaceStore.studySpaces) { space in
                    NavigationLink(value: space.id) {
                        StudySpaceRow(space: space)
                    }
                }
                .id(studySpaceStore.studySpaces.map { $0.crowdStatus + $0.id }.joined())
                .navigationTitle("Study Spaces")
                .navigationDestination(for: String.self) { id in
                    if let index = studySpaceStore.studySpaces.firstIndex(where: { $0.id == id }) {
                        StudySpaceDetailView(space: $studySpaceStore.studySpaces[index])
                            .environmentObject(studySpaceStore)
                    } else {
                        Text("Study space not found")
                    }
                }
                .refreshable {
                    studySpaceStore.fetchAllSpaces()
                }
                .onAppear {
                    refreshTimer?.invalidate()
                    refreshTimer = Timer.scheduledTimer(withTimeInterval: 30, repeats: true) { _ in
                        studySpaceStore.fetchAllSpaces()
                    }
                }
                .onDisappear {
                    refreshTimer?.invalidate()
                    refreshTimer = nil
                }
            }
        }
    }
}

struct StudySpaceRow: View {
    let space: StudySpace
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(space.name)
                    .font(.headline)
                Text(space.building)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                HStack {
                    let statusEnum = CrowdStatus(rawValue: space.crowdStatus) ?? .unknown
                    Circle()
                        .fill(statusEnum.color)
                        .frame(width: 10, height: 10)
                    Text(statusEnum.rawValue)
                        .font(.caption)
                }
                .padding(.top, 2)
            }
            Spacer()
            Image(systemName: "chevron.right")
                .foregroundColor(.gray)
        }
        .padding(.vertical, 8)
    }
}

struct StudySpaceDetailView: View {
    @EnvironmentObject var studySpaceStore: StudySpaceStore
    @Binding var space: StudySpace
    @State private var pickerStatus: CrowdStatus? = nil
    private var selectableStatuses: [CrowdStatus] {
        CrowdStatus.allCases.filter { $0 != .unknown }
    }
    
    var body: some View {
        Form {
            Section(header: Text("Location Info")) {
                InfoRow(label: "Building", value: space.building)
                InfoRow(label: "Name", value: space.name)
                InfoRow(label: "Location", value: space.location)
                InfoRow(label: "Hours", value: space.hours)
                InfoRow(label: "Restrictions", value: space.restrictions)
            }
            Section(header: Text("Update Status")) {
                Picker("Crowd Status", selection: Binding<CrowdStatus?>(
                    get: {
                        if let status = pickerStatus {
                            return status
                        }
                        let current = CrowdStatus(rawValue: space.crowdStatus)
                        if let valid = current, valid != .unknown {
                            return valid
                        }
                        return nil
                    },
                    set: { newValue in
                        pickerStatus = newValue
                        if let newStatus = newValue {
                            space.crowdStatus = newStatus.rawValue
                            studySpaceStore.updateCrowdStatus(for: space, to: newStatus.rawValue)
                            studySpaceStore.objectWillChange.send()
                        }
                    }
                )) {
                    Text("Select").tag(CrowdStatus?.none)
                    ForEach(selectableStatuses, id: \.self) { status in
                        Text(status.rawValue).tag(Optional(status))
                    }
                }
                .pickerStyle(SegmentedPickerStyle())
                .padding(.vertical, 8)
                .onChange(of: space.crowdStatus) { newValue in
                    let current = CrowdStatus(rawValue: newValue)
                    if let valid = current, valid != .unknown {
                        pickerStatus = valid
                    } else {
                        pickerStatus = nil
                    }
                }
                HStack {
                    Spacer()
                    VStack(spacing: 4) {
                        Text("Current Status")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        let statusEnum = CrowdStatus(rawValue: studySpaceStore.studySpaces.first(where: { $0.id == space.id })?.crowdStatus ?? space.crowdStatus) ?? .unknown
                        HStack(spacing: 6) {
                            Circle()
                                .fill(statusEnum.color)
                                .frame(width: 10, height: 10)
                            Text(statusEnum.rawValue)
                                .font(.headline)
                        }
                    }
                    Spacer()
                }
                .padding(.vertical, 8)
            }
        }
        .navigationTitle(space.name)
    }
}

struct InfoRow: View {
    let label: String
    let value: String
    
    var body: some View {
        HStack {
            Text(label)
                .font(.subheadline)
                .foregroundColor(.secondary)
            Spacer()
            Text(value)
                .multilineTextAlignment(.trailing)
                .font(.body)
        }
        .padding(.vertical, 6)
    }
}

// MARK: - Entertainment View
struct EntertainmentView: View {
    @EnvironmentObject var entertainmentStore: EntertainmentStore
    @State private var selectedVenue: EntertainmentVenue?
    @State private var path: [String] = []
    @State private var selectedFilter: VenueType? = nil
    
    var filteredVenues: [EntertainmentVenue] {
        if let filter = selectedFilter {
            return entertainmentStore.venues.filter { $0.type == filter }
        }
        return entertainmentStore.venues
    }
    
    var body: some View {
        if UIDevice.current.userInterfaceIdiom == .pad {
            NavigationSplitView {
                VStack {
                    // Filter buttons
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            FilterButton(title: "All", isSelected: selectedFilter == nil) {
                                selectedFilter = nil
                            }
                            ForEach(VenueType.allCases, id: \.self) { type in
                                FilterButton(title: type.rawValue, isSelected: selectedFilter == type) {
                                    selectedFilter = type
                                }
                            }
                        }
                        .padding(.horizontal)
                    }
                    .padding(.vertical, 8)
                    
                    List(filteredVenues, selection: $selectedVenue) { venue in
                        NavigationLink(value: venue) {
                            EntertainmentVenueRow(venue: venue)
                        }
                        .tag(venue)
                    }
                    .navigationTitle("Entertainment")
                }
            } detail: {
                if let selectedVenue {
                    if let index = entertainmentStore.venues.firstIndex(where: { $0.id == selectedVenue.id }) {
                        EntertainmentVenueDetailView(venue: entertainmentStore.venues[index])
                            .environmentObject(entertainmentStore)
                    } else {
                        Text("Select a venue")
                            .foregroundColor(.secondary)
                    }
                } else {
                    Text("Select a venue")
                        .foregroundColor(.secondary)
                }
            }
        } else {
            NavigationStack(path: $path) {
                VStack {
                    // Filter buttons
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            FilterButton(title: "All", isSelected: selectedFilter == nil) {
                                selectedFilter = nil
                            }
                            ForEach(VenueType.allCases, id: \.self) { type in
                                FilterButton(title: type.rawValue, isSelected: selectedFilter == type) {
                                    selectedFilter = type
                                }
                            }
                        }
                        .padding(.horizontal)
                    }
                    .padding(.vertical, 8)
                    
                    List(filteredVenues) { venue in
                        NavigationLink(value: venue.id) {
                            EntertainmentVenueRow(venue: venue)
                        }
                    }
                    .navigationTitle("Entertainment")
                    .navigationDestination(for: String.self) { id in
                        if let index = entertainmentStore.venues.firstIndex(where: { $0.id == id }) {
                            EntertainmentVenueDetailView(venue: entertainmentStore.venues[index])
                                .environmentObject(entertainmentStore)
                        } else {
                            Text("Venue not found")
                        }
                    }
                }
            }
        }
    }
}

struct FilterButton: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline)
                .fontWeight(.medium)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(isSelected ? Color.accentColor : Color(.systemGray5))
                .foregroundColor(isSelected ? .white : .primary)
                .cornerRadius(20)
        }
    }
}

struct EntertainmentVenueRow: View {
    let venue: EntertainmentVenue
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: venue.type.icon)
                .foregroundColor(venue.type.color)
                .font(.title2)
                .frame(width: 30)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(venue.name)
                    .font(.headline)
                Text(venue.type.rawValue)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 2) {
                Text(venue.hours)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.trailing)
                Image(systemName: "chevron.right")
                    .foregroundColor(.gray)
                    .font(.caption)
            }
        }
        .padding(.vertical, 8)
    }
}

struct EntertainmentVenueDetailView: View {
    @EnvironmentObject var entertainmentStore: EntertainmentStore
    let venue: EntertainmentVenue
    @State private var showingDirections = false
    @StateObject private var locationManager = LocationManager()
    
    var body: some View {
        Form {
            Section(header: Text("Venue Info")) {
                HStack {
                    Image(systemName: venue.type.icon)
                        .foregroundColor(venue.type.color)
                        .font(.title2)
                    VStack(alignment: .leading) {
                        Text(venue.name)
                            .font(.headline)
                        Text(venue.type.rawValue)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                }
                .padding(.vertical, 4)
                
                InfoRow(label: "Address", value: venue.address)
                InfoRow(label: "Hours", value: venue.hours)
                InfoRow(label: "Description", value: venue.description)
                
                if let phone = venue.phoneNumber {
                    InfoRow(label: "Phone", value: phone)
                }
                
                if let website = venue.website {
                    InfoRow(label: "Website", value: website)
                }
            }
            
            Section {
                Button(action: {
                    showingDirections = true
                }) {
                    HStack {
                        Image(systemName: "map.fill")
                        Text("Get Directions")
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.accentColor)
                    .foregroundColor(.white)
                    .cornerRadius(10)
                }
            }
        }
        .navigationTitle(venue.name)
        .sheet(isPresented: $showingDirections) {
            NavigationView {
                EntertainmentDirectionsView(venue: venue)
            }
        }
    }
}

struct EntertainmentDirectionsView: View {
    let venue: EntertainmentVenue
    @Environment(\.dismiss) var dismiss
    @StateObject private var locationManager = LocationManager()
    @State private var routeSteps: [RouteStep] = []
    @State private var isLoadingDirections = false
    @State private var errorMessage: String?
    @State private var showingError = false
    @State private var selectedTransportRawValue: UInt = MKDirectionsTransportType.walking.rawValue
    
    var selectedTransportType: MKDirectionsTransportType {
        MKDirectionsTransportType(rawValue: selectedTransportRawValue)
    }
    
    var body: some View {
        VStack {
            HStack {
                Text("Directions to \(venue.name)")
                    .font(.headline)
                Spacer()
                Button("Done") {
                    dismiss()
                }
            }
            .padding()
            
            Picker("Transport Mode", selection: $selectedTransportRawValue) {
                Text("Walking").tag(MKDirectionsTransportType.walking.rawValue)
                Text("Driving").tag(MKDirectionsTransportType.automobile.rawValue)
            }
            .pickerStyle(SegmentedPickerStyle())
            .padding(.horizontal)
            .onChange(of: selectedTransportRawValue) { _ in
                fetchDirections()
            }
            
            if isLoadingDirections {
                ProgressView("Calculating route...")
                    .progressViewStyle(CircularProgressViewStyle())
                    .padding()
            } else if !routeSteps.isEmpty {
                List {
                    ForEach(Array(routeSteps.enumerated()), id: \.element.id) { index, step in
                        HStack(alignment: .top, spacing: 12) {
                            Text("\(index + 1).")
                                .foregroundColor(.accentColor)
                                .font(.headline)
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text(step.instruction)
                                    .font(.subheadline)
                                Text(step.distance)
                                    .font(.caption)
                                    .foregroundColor(.gray)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }
            } else {
                Spacer()
                Text("Tap to get directions")
                    .foregroundColor(.secondary)
                Spacer()
            }
        }
        .alert("Navigation Error", isPresented: $showingError, presenting: errorMessage) { _ in
            Button("OK", role: .cancel) { }
        } message: { error in
            Text(error)
        }
        .onAppear {
            fetchDirections()
        }
    }
    
    private func fetchDirections() {
        guard let userLocation = locationManager.location else {
            errorMessage = "Unable to determine your location"
            showingError = true
            return
        }
        
        isLoadingDirections = true
        
        let request = MKDirections.Request()
        request.source = MKMapItem(placemark: MKPlacemark(coordinate: userLocation.coordinate))
        request.destination = MKMapItem(placemark: MKPlacemark(coordinate: venue.coordinates))
        request.transportType = selectedTransportType
        
        let directions = MKDirections(request: request)
        directions.calculate { response, error in
            DispatchQueue.main.async {
                isLoadingDirections = false
                
                if let error = error {
                    errorMessage = error.localizedDescription
                    showingError = true
                    return
                }
                
                guard let route = response?.routes.first else {
                    errorMessage = "No route found"
                    showingError = true
                    return
                }
                
                routeSteps = route.steps.map { step in
                    RouteStep(
                        instruction: step.instructions,
                        distance: formatDistance(step.distance)
                    )
                }
            }
        }
    }
    
    private func formatDistance(_ distance: CLLocationDistance) -> String {
        let formatter = MKDistanceFormatter()
        formatter.unitStyle = .abbreviated
        return formatter.string(fromDistance: distance)
    }
}

// MARK: - Campus Navigation View
struct CampusNavigationView: View {
    let selectedUniversity: University
    @State private var searchText = ""
    @State private var selectedBuilding: CampusBuilding?
    @State private var showingBuildingDetail = false
    @StateObject private var locationManager = LocationManager()
    @State private var region: MKCoordinateRegion
    @State private var mapType: MKMapType = .standard
    @State private var activeRoute: RouteInfo?
    @State private var currentStepIndex: Int = 0
    @State private var routeSteps: [RouteStep] = []
    @State private var userTrackingMode: MapUserTrackingMode = .none
    @State private var isLoadingDirections = false
    @State private var errorMessage: String?
    @State private var showingError = false
    @State private var isSearching = false
    @State private var showingLegend = false
    
    @EnvironmentObject var studySpaceStore: StudySpaceStore
    
    init(selectedUniversity: University) {
        self.selectedUniversity = selectedUniversity
        // Set initial region based on university
        if selectedUniversity == .laurier {
            _region = State(initialValue: MKCoordinateRegion(
                center: CLLocationCoordinate2D(latitude: 43.4735, longitude: -80.5273),
                span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)
            ))
        } else if selectedUniversity == .uwaterloo {
            _region = State(initialValue: MKCoordinateRegion(
                center: CLLocationCoordinate2D(latitude: 43.4717, longitude: -80.5422),
                span: MKCoordinateSpan(latitudeDelta: 0.012, longitudeDelta: 0.012)
            ))
        } else {
            // Guelph
            _region = State(initialValue: MKCoordinateRegion(
                center: CLLocationCoordinate2D(latitude: 43.5315, longitude: -80.2275),
                span: MKCoordinateSpan(latitudeDelta: 0.012, longitudeDelta: 0.012)
            ))
        }
    }
    
    var laurierBuildings: [CampusBuilding] {
        [
            CampusBuilding(
                name: "Lazaridis Hall",
                code: "LH",
                description: "Home to the Lazaridis School of Business & Economics and Department of Mathematics",
                coordinates: CLLocationCoordinate2D(latitude: 43.47511, longitude: -80.5295),
                services: ["Business School", "Mathematics Department", "Starbucks", "Study Rooms", "Computer Labs"],
                imageNames: ["lazaridis_hall"]
            ),
            CampusBuilding(
                name: "Fred Nichols Campus Centre",
                code: "FNCC",
                description: "Student union building with food court and student services",
                coordinates: CLLocationCoordinate2D(latitude: 43.473366604806664, longitude: -80.52876895007834),
                services: ["Food Court", "Wilf's Pub", "Student Services", "Bookstore", "OneCard Office"],
                imageNames: ["fncc"]
            ),
            CampusBuilding(
                name: "Schlegel Building",
                code: "SBE",
                description: "Part of the School of Business & Economics",
                coordinates: CLLocationCoordinate2D(latitude: 43.47325, longitude: -80.53027),
                services: ["Classrooms", "Faculty Offices", "Study Areas"],
                imageNames: ["schlegel_building"]
            ),
            CampusBuilding(
                name: "Little House Residence",
                code: "LH",
                description: "Traditional-style residence building",
                coordinates: CLLocationCoordinate2D(latitude: 43.47332, longitude: -80.52774),
                services: ["Student Housing", "Common Rooms", "Laundry Facilities"],
                imageNames: ["little_house"]
            ),
            CampusBuilding(
                name: "Leopold Residence",
                code: "LP",
                description: "Modern residence building",
                coordinates: CLLocationCoordinate2D(latitude: 43.47264, longitude: -80.52822),
                services: ["Student Housing", "Study Rooms", "Laundry Facilities"],
                imageNames: ["leopold"]
            ),
            CampusBuilding(
                name: "Bricker Residence",
                code: "BR",
                description: "Apartment-style residence building",
                coordinates: CLLocationCoordinate2D(latitude: 43.47245, longitude: -80.52743),
                services: ["Student Housing", "Kitchen Facilities", "Laundry Facilities"],
                imageNames: ["bricker_residence"]
            ),
            CampusBuilding(
                name: "Bouckaert Residence",
                code: "BC",
                description: "Traditional-style residence building",
                coordinates: CLLocationCoordinate2D(latitude: 43.47288, longitude: -80.52714),
                services: ["Student Housing", "Common Areas", "Laundry Facilities"],
                imageNames: ["bouckaert"]
            ),
            CampusBuilding(
                name: "53 Bricker Avenue",
                code: "53B",
                description: "Student residence building",
                coordinates: CLLocationCoordinate2D(latitude: 43.47137, longitude: -80.52788),
                services: ["Student Housing", "Study Areas", "Laundry Facilities"],
                imageNames: ["53_bricker"]
            ),
            CampusBuilding(
                name: "Willison Residence",
                code: "WH",
                description: "Traditional-style residence building",
                coordinates: CLLocationCoordinate2D(latitude: 43.47367, longitude: -80.52672),
                services: ["Student Housing", "Common Rooms", "Laundry Facilities"],
                imageNames: ["willison"]
            ),
            CampusBuilding(
                name: "Alumni Field",
                code: "AF",
                description: "Outdoor athletic field with artificial turf",
                coordinates: CLLocationCoordinate2D(latitude: 43.47415, longitude: -80.52552),
                services: ["Sports Field", "Outdoor Events", "Recreation Area"],
                imageNames: ["alumni_field"]
            ),
            CampusBuilding(
                name: "Athletic Complex",
                code: "AC",
                description: "Main athletic and recreation facility",
                coordinates: CLLocationCoordinate2D(latitude: 43.47522, longitude: -80.52571),
                services: ["Gymnasium", "Fitness Center", "Pool", "Change Rooms", "Athletic Services"],
                imageNames: ["athletic_complex"]
            ),
            CampusBuilding(
                name: "Parking Lot 4",
                code: "P4",
                description: "Main campus parking lot",
                coordinates: CLLocationCoordinate2D(latitude: 43.47384, longitude: -80.52707),
                services: ["Student Parking", "Faculty Parking", "Visitor Parking"],
                imageNames: ["parking_lot"]
            ),
            CampusBuilding(
                name: "Parking Lot 20",
                code: "P20",
                description: "Athletic Complex parking lot",
                coordinates: CLLocationCoordinate2D(latitude: 43.47426, longitude: -80.52721),
                services: ["Student Parking", "Event Parking", "Visitor Parking"],
                imageNames: ["parking_lot"]
            ),
            CampusBuilding(
                name: "Arts Building",
                code: "AB",
                description: "Home to arts and humanities departments",
                coordinates: CLLocationCoordinate2D(latitude: 43.4738, longitude: -80.5292),
                services: ["Classrooms", "Performance Spaces", "Faculty Offices"],
                imageNames: ["arts_building"]
            ),
        ]
    }
    var uwaterlooBuildings: [CampusBuilding] {
        [
            CampusBuilding(name: "Science Teaching Complex (STC)", code: "STC", description: "Science Teaching Complex", coordinates: CLLocationCoordinate2D(latitude: 43.47061590633491, longitude: -80.54347039313079), services: [], imageNames: []),
            CampusBuilding(name: "Arts Lecture Hall", code: "ALH", description: "Arts Lecture Hall", coordinates: CLLocationCoordinate2D(latitude: 43.469102704853974, longitude: -80.54172335300882), services: [], imageNames: []),
            CampusBuilding(name: "Davis Centre Library", code: "DC Library", description: "Davis Centre Library", coordinates: CLLocationCoordinate2D(latitude: 43.47302315974513, longitude: -80.54165798713733), services: [], imageNames: []),
            CampusBuilding(name: "Biology 1", code: "BIO1", description: "Biology 1", coordinates: CLLocationCoordinate2D(latitude: 43.471416124944184, longitude: -80.54288502636125), services: [], imageNames: []),
            CampusBuilding(name: "Environment 1 (EV1)", code: "EV1", description: "Environment 1", coordinates: CLLocationCoordinate2D(latitude: 43.46836037963551, longitude: -80.54253824372759), services: [], imageNames: []),
            CampusBuilding(name: "Environment 3 (EV3)", code: "EV3", description: "Environment 3", coordinates: CLLocationCoordinate2D(latitude: 43.46861943051083, longitude: -80.54358391653987), services: [], imageNames: []),
            CampusBuilding(name: "Douglas Wright Engineering Building", code: "DWE", description: "Douglas Wright Engineering Building", coordinates: CLLocationCoordinate2D(latitude: 43.46993443197244, longitude: -80.540216694519), services: [], imageNames: []),
            CampusBuilding(name: "Earth Sciences & Chemistry", code: "ESC", description: "Earth Sciences & Chemistry", coordinates: CLLocationCoordinate2D(latitude: 43.471537837356884, longitude: -80.5427113060897), services: [], imageNames: []),
            CampusBuilding(name: "Conrad Grebel University College", code: "CGUC", description: "Conrad Grebel University College", coordinates: CLLocationCoordinate2D(latitude: 43.46646332004998, longitude: -80.54350139393698), services: [], imageNames: []),
            CampusBuilding(name: "United College", code: "UC", description: "United College", coordinates: CLLocationCoordinate2D(latitude: 43.46744171382774, longitude: -80.54582439887665), services: [], imageNames: []),
            CampusBuilding(name: "Renison Great Hall and Cafeteria", code: "Renison", description: "Renison Great Hall and Cafeteria", coordinates: CLLocationCoordinate2D(latitude: 43.46892430137622, longitude: -80.5475195020395), services: [], imageNames: []),
            CampusBuilding(name: "J.R. Coutts Engineering Lecture Hall (RCH)", code: "RCH", description: "J.R. Coutts Engineering Lecture Hall", coordinates: CLLocationCoordinate2D(latitude: 43.47031813956925, longitude: -80.54084189545569), services: [], imageNames: []),
            CampusBuilding(name: "J.G. Hagey Hall of the Humanities", code: "HH", description: "J.G. Hagey Hall of the Humanities", coordinates: CLLocationCoordinate2D(latitude: 43.46781725037963, longitude: -80.54157340932412), services: [], imageNames: []),
            CampusBuilding(name: "W Store | South Campus Hall", code: "SCH", description: "W Store | South Campus Hall", coordinates: CLLocationCoordinate2D(latitude: 43.46926325395226, longitude: -80.53986295077446), services: [], imageNames: []),
            CampusBuilding(name: "St. Jerome's University", code: "SJU", description: "St. Jerome's University", coordinates: CLLocationCoordinate2D(latitude: 43.469726189762326, longitude: -80.54652626085662), services: [], imageNames: []),
            CampusBuilding(name: "St. Jerome's University Library", code: "SJU Library", description: "St. Jerome's University Library", coordinates: CLLocationCoordinate2D(latitude: 43.46883706072005, longitude: -80.5455252591304), services: [], imageNames: []),
            CampusBuilding(name: "Research Advancement Centre", code: "RAC", description: "Research Advancement Centre", coordinates: CLLocationCoordinate2D(latitude: 43.47885215209238, longitude: -80.55481206130193), services: [], imageNames: []),
            CampusBuilding(name: "East Campus 1", code: "EC1", description: "East Campus 1", coordinates: CLLocationCoordinate2D(latitude: 43.47622761611894, longitude: -80.54030893405209), services: [], imageNames: []),
            CampusBuilding(name: "East Campus 2", code: "EC2", description: "East Campus 2", coordinates: CLLocationCoordinate2D(latitude: 43.47460737613814, longitude: -80.54117927249739), services: [], imageNames: []),
            CampusBuilding(name: "East Campus 3", code: "EC3", description: "East Campus 3", coordinates: CLLocationCoordinate2D(latitude: 43.47566451915034, longitude: -80.5421944253079), services: [], imageNames: []),
            CampusBuilding(name: "East Campus 4 (EC4)", code: "EC4", description: "East Campus 4", coordinates: CLLocationCoordinate2D(latitude: 43.47498538050949, longitude: -80.53952211549051), services: [], imageNames: []),
            CampusBuilding(name: "Engineering 2", code: "E2", description: "Engineering 2", coordinates: CLLocationCoordinate2D(latitude: 43.47109492846568, longitude: -80.54041130233983), services: [], imageNames: []),
            CampusBuilding(name: "Engineering 3", code: "E3", description: "Engineering 3", coordinates: CLLocationCoordinate2D(latitude: 43.47167908976196, longitude: -80.54081808401845), services: [], imageNames: []),
            CampusBuilding(name: "Engineering 5", code: "E5", description: "Engineering 5", coordinates: CLLocationCoordinate2D(latitude: 43.47280948867867, longitude: -80.5401327528192), services: [], imageNames: []),
            CampusBuilding(name: "Engineering 6", code: "E6", description: "Engineering 6", coordinates: CLLocationCoordinate2D(latitude: 43.4730411560944, longitude: -80.5386274236317), services: [], imageNames: []),
            CampusBuilding(name: "Engineering 7", code: "E7", description: "Engineering 7", coordinates: CLLocationCoordinate2D(latitude: 43.47312961751113, longitude: -80.53909286550555), services: [], imageNames: []),
            CampusBuilding(name: "Dana Porter Library", code: "DP Library", description: "Dana Porter Library", coordinates: CLLocationCoordinate2D(latitude: 43.46977048095052, longitude: -80.54207808827017), services: [], imageNames: []),
            CampusBuilding(name: "University Of Waterloo Station", code: "UW Station", description: "University Of Waterloo Station", coordinates: CLLocationCoordinate2D(latitude: 43.473702981756496, longitude: -80.53973343641606), services: [], imageNames: []),
            CampusBuilding(name: "SLC Great Hall", code: "SLC", description: "SLC Great Hall", coordinates: CLLocationCoordinate2D(latitude: 43.4715278445751, longitude: -80.54527187461463), services: [], imageNames: []),
            CampusBuilding(name: "Waterloo Advanced Technology Laboratory", code: "WATL", description: "Waterloo Advanced Technology Laboratory", coordinates: CLLocationCoordinate2D(latitude: 43.472114187352076, longitude: -80.54266189723053), services: [], imageNames: []),
            CampusBuilding(name: "Physical Activities Complex (PAC)", code: "PAC", description: "Physical Activities Complex", coordinates: CLLocationCoordinate2D(latitude: 43.472223623316054, longitude: -80.54590551178444), services: [], imageNames: []),
            CampusBuilding(name: "Lyle S. Hallman Institute for Health Promotion (LHI)", code: "LHI", description: "Lyle S. Hallman Institute for Health Promotion", coordinates: CLLocationCoordinate2D(latitude: 43.47330228398104, longitude: -80.54606517738583), services: [], imageNames: []),
            CampusBuilding(name: "Mathematics & Computer Building", code: "MC", description: "Mathematics & Computer Building", coordinates: CLLocationCoordinate2D(latitude: 43.47216318839545, longitude: -80.54397589171208), services: [], imageNames: []),
            CampusBuilding(name: "Mathematics 3 (M3)", code: "M3", description: "Mathematics 3", coordinates: CLLocationCoordinate2D(latitude: 43.473235609217525, longitude: -80.54405156899486), services: [], imageNames: []),
            CampusBuilding(name: "Minota Hagey Residence", code: "MHR", description: "Minota Hagey Residence", coordinates: CLLocationCoordinate2D(latitude: 43.46582950292408, longitude: -80.54252887381544), services: [], imageNames: []),
            CampusBuilding(name: "Village 1 University of Waterloo", code: "V1", description: "Village 1 University of Waterloo", coordinates: CLLocationCoordinate2D(latitude: 43.4718174329484, longitude: -80.55005874112456), services: [], imageNames: []),
            CampusBuilding(name: "Mackenzie King Village (MKV)", code: "MKV", description: "Mackenzie King Village", coordinates: CLLocationCoordinate2D(latitude: 43.4717907907179, longitude: -80.55212324111199), services: [], imageNames: []),
            CampusBuilding(name: "Columbia Lake Village (CLV) Community Centre", code: "CLV CC", description: "Columbia Lake Village Community Centre", coordinates: CLLocationCoordinate2D(latitude: 43.469723902020085, longitude: -80.5622552521751), services: [], imageNames: []),
            CampusBuilding(name: "Columbia Lake Village South", code: "CLV South", description: "Columbia Lake Village South", coordinates: CLLocationCoordinate2D(latitude: 43.47043091217595, longitude: -80.56105854252172), services: [], imageNames: []),
            CampusBuilding(name: "Ron Eydt Village (REV)", code: "REV", description: "Ron Eydt Village", coordinates: CLLocationCoordinate2D(latitude: 43.470292852957265, longitude: -80.55379224386392), services: [], imageNames: []),
        ]
    }
    var guelphBuildings: [CampusBuilding] {
        [
            CampusBuilding(name: "McLaughlin Library", code: "LIB", description: "McLaughlin Library", coordinates: CLLocationCoordinate2D(latitude: 43.53153374620092, longitude: -80.22747286780175), services: [], imageNames: []),
            CampusBuilding(name: "Albert A. Thornbrough Building", code: "THRN", description: "Albert A. Thornbrough Building", coordinates: CLLocationCoordinate2D(latitude: 43.53141495263507, longitude: -80.22453847815497), services: [], imageNames: []),
            CampusBuilding(name: "Gryphon Soccer Complex", code: "SOCCER", description: "Gryphon Soccer Complex", coordinates: CLLocationCoordinate2D(latitude: 43.534779249601414, longitude: -80.21858888871164), services: [], imageNames: []),
            CampusBuilding(name: "Food Science Building", code: "FSB", description: "Food Science Building", coordinates: CLLocationCoordinate2D(latitude: 43.529822002587345, longitude: -80.23078745124623), services: [], imageNames: []),
            CampusBuilding(name: "Reynolds Building", code: "REYN", description: "Reynolds Building", coordinates: CLLocationCoordinate2D(latitude: 43.530820872228546, longitude: -80.22908071108739), services: [], imageNames: []),
            CampusBuilding(name: "Bioproducts Discovery & Development Center (BDDC)", code: "BDDC", description: "Bioproducts Discovery & Development Center", coordinates: CLLocationCoordinate2D(latitude: 43.53169124268267, longitude: -80.22331620737229), services: [], imageNames: []),
            CampusBuilding(name: "Rozanski Hall", code: "ROZH", description: "Rozanski Hall", coordinates: CLLocationCoordinate2D(latitude: 43.53222816325308, longitude: -80.22544553622416), services: [], imageNames: []),
            CampusBuilding(name: "Summerlee Science Complex", code: "SSC", description: "Summerlee Science Complex", coordinates: CLLocationCoordinate2D(latitude: 43.53083894889899, longitude: -80.22832839045084), services: [], imageNames: []),
            CampusBuilding(name: "MacDonald Hall (MAC)", code: "MAC", description: "MacDonald Hall", coordinates: CLLocationCoordinate2D(latitude: 43.53420582206693, longitude: -80.23105941583917), services: [], imageNames: []),
            CampusBuilding(name: "Gordon S. Lang School of Business and Economics", code: "LANG", description: "Gordon S. Lang School of Business and Economics", coordinates: CLLocationCoordinate2D(latitude: 43.534096255921604, longitude: -80.23086085249537), services: [], imageNames: []),
            CampusBuilding(name: "OVC Smith Lane Animal Hospital", code: "OVC", description: "OVC Smith Lane Animal Hospital", coordinates: CLLocationCoordinate2D(latitude: 43.52833058769097, longitude: -80.23326829124136), services: [], imageNames: []),
            CampusBuilding(name: "University of Guelph West Residences", code: "WEST RES", description: "University of Guelph West Residences", coordinates: CLLocationCoordinate2D(latitude: 43.5258885922663, longitude: -80.23433712749684), services: [], imageNames: []),
            CampusBuilding(name: "Creelman Hall", code: "CREELMAN", description: "Creelman Hall", coordinates: CLLocationCoordinate2D(latitude: 43.53392387150476, longitude: -80.22948432702654), services: [], imageNames: []),
            CampusBuilding(name: "Johnston Hall", code: "JOHN", description: "Johnston Hall", coordinates: CLLocationCoordinate2D(latitude: 43.53296135743841, longitude: -80.22855029786486), services: [], imageNames: []),
            CampusBuilding(name: "Mills Hall", code: "MILLS", description: "Mills Hall", coordinates: CLLocationCoordinate2D(latitude: 43.53328483074539, longitude: -80.23039340608092), services: [], imageNames: []),
            CampusBuilding(name: "Lennox/Addington Hall", code: "LEN/ADD", description: "Lennox/Addington Hall", coordinates: CLLocationCoordinate2D(latitude: 43.5350961994739, longitude: -80.23155189391252), services: [], imageNames: []),
            CampusBuilding(name: "Watson Hall", code: "WATSON", description: "Watson Hall", coordinates: CLLocationCoordinate2D(latitude: 43.53570141493709, longitude: -80.2310182389622), services: [], imageNames: []),
            CampusBuilding(name: "Lambton Hall", code: "LAMBTON", description: "Lambton Hall", coordinates: CLLocationCoordinate2D(latitude: 43.53524000249936, longitude: -80.23050433130271), services: [], imageNames: []),
            CampusBuilding(name: "Prairie Hall", code: "PRAIRIE", description: "Prairie Hall", coordinates: CLLocationCoordinate2D(latitude: 43.53051993437555, longitude: -80.22247596498399), services: [], imageNames: []),
            CampusBuilding(name: "Maritime Hall", code: "MARITIME", description: "Maritime Hall", coordinates: CLLocationCoordinate2D(latitude: 43.5315161105367, longitude: -80.22135466679065), services: [], imageNames: []),
            CampusBuilding(name: "East Residences", code: "EAST RES", description: "East Residences", coordinates: CLLocationCoordinate2D(latitude: 43.535287324493574, longitude: -80.2221817171731), services: [], imageNames: []),
            CampusBuilding(name: "GO Terminal, University Center Bus Loop, Guelph", code: "GO", description: "GO Terminal, University Center Bus Loop", coordinates: CLLocationCoordinate2D(latitude: 43.52972916536786, longitude: -80.22408409448572), services: [], imageNames: []),
            CampusBuilding(name: "Gryphon Alumni Stadium", code: "STADIUM", description: "Gryphon Alumni Stadium", coordinates: CLLocationCoordinate2D(latitude: 43.53482077800211, longitude: -80.22666969912753), services: [], imageNames: []),
            CampusBuilding(name: "W. F. Mitchell Athletics Centre", code: "MITCHELL", description: "W. F. Mitchell Athletics Centre", coordinates: CLLocationCoordinate2D(latitude: 43.53343902285401, longitude: -80.22404450442703), services: [], imageNames: []),
            CampusBuilding(name: "Guelph Gryphons Athletics Centre", code: "GGAC", description: "Guelph Gryphons Athletics Centre", coordinates: CLLocationCoordinate2D(latitude: 43.53360511882188, longitude: -80.2236983912161), services: [], imageNames: []),
            CampusBuilding(name: "Varsity Field", code: "VARSITY", description: "Varsity Field", coordinates: CLLocationCoordinate2D(latitude: 43.53714013471291, longitude: -80.22388382139586), services: [], imageNames: []),
        ]
    }
    var buildings: [CampusBuilding] {
        switch selectedUniversity {
        case .laurier: return laurierBuildings
        case .uwaterloo: return uwaterlooBuildings
        case .guelph: return guelphBuildings
        }
    }
    
    var body: some View {
        let themeColor = selectedUniversity.themeColor
        let bgColor = selectedUniversity.backgroundColor
        if UIDevice.current.userInterfaceIdiom == .pad {
            NavigationSplitView {
                List(buildings, selection: $selectedBuilding) { building in
                    NavigationLink(value: building) {
                        HStack(spacing: 12) {
                            Image(systemName: "building.2.fill")
                                .foregroundColor(themeColor)
                            VStack(alignment: .leading) {
                                Text(building.name)
                                    .fontWeight(selectedBuilding?.id == building.id ? .bold : .regular)
                                    .foregroundColor(.primary)
                                Text(building.code)
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }
                        .padding(8)
                        .background(selectedBuilding?.id == building.id ? themeColor.opacity(0.1) : Color.clear)
                        .cornerRadius(10)
                    }
                    .tag(building)
                }
                .navigationTitle("Buildings")
                .searchable(text: $searchText)
                .padding(.vertical, 8)
                .frame(maxWidth: 350)
                .background(bgColor.ignoresSafeArea())
            } detail: {
                if let selectedBuilding {
                    BuildingDetailView(building: selectedBuilding, onShowRoute: showRouteOnMap)
                        .background(bgColor.ignoresSafeArea())
                } else {
                    // Main map view when no building is selected
                    VStack(spacing: 0) {
                        // --- Modern search bar ---
                        HStack {
                            HStack {
                                Image(systemName: "magnifyingglass")
                                    .foregroundColor(.gray)
                                TextField("Search buildings...", text: $searchText)
                                    .autocapitalization(.none)
                                    .padding(.vertical, 8)
                                if !searchText.isEmpty {
                                    Button(action: { searchText = ""; isSearching = false }) {
                                        Image(systemName: "xmark.circle.fill")
                                            .foregroundColor(.gray)
                                    }
                                }
                            }
                            .padding(10)
                            .background(.ultraThinMaterial)
                            .cornerRadius(16)
                            .shadow(radius: 8)
                            .padding(.horizontal)
                            .padding(.top, 16)
                        }
                        // --- Map type picker ---
                        Picker("Map Type", selection: $mapType) {
                            Text("Standard").tag(MKMapType.standard)
                            Text("Satellite").tag(MKMapType.satellite)
                            Text("Hybrid").tag(MKMapType.hybrid)
                        }
                        .pickerStyle(SegmentedPickerStyle())
                        .padding(10)
                        .background(.ultraThinMaterial)
                        .cornerRadius(16)
                        .shadow(radius: 8)
                        .padding(.horizontal)
                        .padding(.top, 8)
                        // --- Map ---
                        ZStack {
                            Map(coordinateRegion: $region,
                                interactionModes: .all,
                                showsUserLocation: true,
                                userTrackingMode: $userTrackingMode,
                                annotationItems: filteredBuildings
                            ) { building in
                                MapAnnotation(coordinate: building.coordinates) {
                                    BuildingMarker(building: building, selected: selectedBuilding?.id == building.id, themeColor: themeColor)
                                        .scaleEffect(selectedBuilding?.id == building.id ? 1.2 : 1.0)
                                        .shadow(color: selectedBuilding?.id == building.id ? themeColor.opacity(0.4) : .clear, radius: 8)
                                        .onTapGesture {
                                            withAnimation(.spring()) {
                                                selectedBuilding = building
                                            }
                                        }
                                }
                            }
                            // --- Info and location buttons ---
                            HStack {
                                Button(action: { showingLegend = true }) {
                                    Label("Legend", systemImage: "info.circle")
                                        .labelStyle(.iconOnly)
                                        .font(.title2)
                                        .foregroundColor(.accentColor)
                                        .padding(10)
                                        .background(.ultraThinMaterial)
                                        .cornerRadius(16)
                                        .shadow(radius: 4)
                                }
                                Button(action: centerOnUser) {
                                    Label("My Location", systemImage: "location.fill")
                                        .labelStyle(.iconOnly)
                                        .font(.title2)
                                        .foregroundColor(.accentColor)
                                        .padding(10)
                                        .background(.ultraThinMaterial)
                                        .cornerRadius(16)
                                        .shadow(radius: 4)
                                }
                            }
                            .padding(.top, 16)
                            .padding(.leading, 24)
                            .frame(maxWidth: .infinity, alignment: .topLeading)
                        }
                        .frame(maxWidth: 700, maxHeight: .infinity)
                        .padding(.horizontal, 24)
                        .background(Color(.systemBackground))
                        // --- Step controls and directions as bottom sheet ---
                        if !routeSteps.isEmpty {
                            VStack {
                                Text("\(currentStepIndex + 1) of \(routeSteps.count)")
                                    .font(.caption)
                                    .foregroundColor(.gray)
                                    .padding(.top, 8)
                                HStack {
                                    Button(action: previousStep) {
                                        Image(systemName: "chevron.left")
                                            .font(.title3)
                                            .foregroundColor(currentStepIndex > 0 ? .purple : .gray)
                                            .padding()
                                    }
                                    .disabled(currentStepIndex == 0)
                                    Spacer()
                                    Button(action: nextStep) {
                                        Image(systemName: "chevron.right")
                                            .font(.title3)
                                            .foregroundColor(currentStepIndex < routeSteps.count - 1 ? .purple : .gray)
                                            .padding()
                                    }
                                    .disabled(currentStepIndex >= routeSteps.count - 1)
                                }
                            }
                            .background(.ultraThinMaterial)
                            .cornerRadius(16)
                            .shadow(radius: 8)
                            .padding(.horizontal, 24)
                            .padding(.bottom, 8)
                            .frame(maxWidth: 700)
                        }
                    }
                    .background(Color(.systemBackground))
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            }
            .navigationSplitViewStyle(.balanced)
            .alert("Navigation Error", isPresented: $showingError, presenting: errorMessage) { _ in
                Button("OK", role: .cancel) { }
            } message: { error in
                Text(error)
            }
            .onTapGesture {
                UIApplication.shared.endEditing()
                isSearching = false
            }
            .sheet(isPresented: $showingLegend) {
                CampusLegendView()
            }
        } else {
            NavigationStack {
                VStack(spacing: 0) {
                    // Map
                    Map(coordinateRegion: $region,
                        interactionModes: .all,
                        showsUserLocation: true,
                        userTrackingMode: $userTrackingMode,
                        annotationItems: filteredBuildings
                    ) { building in
                        MapAnnotation(coordinate: building.coordinates) {
                            BuildingMarker(building: building, selected: selectedBuilding?.id == building.id, themeColor: themeColor)
                                .onTapGesture {
                                    selectedBuilding = building
                                }
                        }
                    }
                    .frame(height: 250)
                    .cornerRadius(16)
                    .padding(.horizontal)
                    .padding(.top)
                    // List
                    List(filteredBuildings) { building in
                        NavigationLink(destination: {
                            BuildingDetailView(building: building, onShowRoute: showRouteOnMap)
                        }) {
                            HStack(spacing: 12) {
                                Image(systemName: "building.2.fill")
                                    .foregroundColor(themeColor)
                                VStack(alignment: .leading) {
                                    Text(building.name)
                                        .fontWeight(.regular)
                                        .foregroundColor(.primary)
                                    Text(building.code)
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                            }
                            .padding(8)
                            .cornerRadius(10)
                        }
                    }
                    .listStyle(.plain)
                    .refreshable {
                        studySpaceStore.fetchAllSpaces()
                    }
                }
                .navigationTitle("Buildings")
                .searchable(text: $searchText)
                .background(bgColor.ignoresSafeArea())
            }
        }
    }
    
    var filteredBuildings: [CampusBuilding] {
        if searchText.isEmpty {
            return buildings
        }
        return buildings.filter { building in
            building.name.lowercased().contains(searchText.lowercased()) ||
            building.code.lowercased().contains(searchText.lowercased()) ||
            building.description.lowercased().contains(searchText.lowercased())
        }
    }
    
    func showRouteOnMap(to building: CampusBuilding) {
        guard let userLocation = locationManager.location else {
            errorMessage = "Unable to determine your location"
            showingError = true
            return
        }
        
        let buildingLocation = CLLocation(latitude: building.coordinates.latitude,
                                        longitude: building.coordinates.longitude)
        let distanceToBuilding = userLocation.distance(from: buildingLocation)
        
        if distanceToBuilding > 5000 {
            errorMessage = "You appear to be too far from campus. This navigation is intended for on-campus use."
            showingError = true
            return
        }
        
        isLoadingDirections = true
        
        let request = MKDirections.Request()
        request.source = MKMapItem(placemark: MKPlacemark(coordinate: userLocation.coordinate))
        request.destination = MKMapItem(placemark: MKPlacemark(coordinate: building.coordinates))
        request.transportType = .walking
        
        let directions = MKDirections(request: request)
        directions.calculate { response, error in
            DispatchQueue.main.async {
                isLoadingDirections = false
                
                if let error = error {
                    errorMessage = "Unable to calculate route: \(error.localizedDescription)"
                    showingError = true
                    return
                }
                
                guard let route = response?.routes.first else {
                    errorMessage = "No walking route found. You might be too far away."
                    showingError = true
                    return
                }
                
                if route.distance > 5000 {
                    errorMessage = "This route is too long for walking directions. Consider using Apple Maps for driving directions."
                    showingError = true
                    return
                }
                
                withAnimation {
                    activeRoute = RouteInfo(route: route, destination: building)
                    routeSteps = route.steps.map { step in
                        RouteStep(
                            instruction: step.instructions,
                            distance: formatDistance(step.distance)
                        )
                    }
                    
                    guard !routeSteps.isEmpty else {
                        errorMessage = "Unable to generate walking directions"
                        showingError = true
                        return
                    }
                    
                    currentStepIndex = 0
                    
                    let padding: CLLocationDegrees = 0.002
                    let minLat = min(userLocation.coordinate.latitude, building.coordinates.latitude) - padding
                    let maxLat = max(userLocation.coordinate.latitude, building.coordinates.latitude) + padding
                    let minLon = min(userLocation.coordinate.longitude, building.coordinates.longitude) - padding
                    let maxLon = max(userLocation.coordinate.longitude, building.coordinates.longitude) + padding
                    
                    let center = CLLocationCoordinate2D(
                        latitude: (minLat + maxLat) / 2,
                        longitude: (minLon + maxLon) / 2
                    )
                    
                    let span = MKCoordinateSpan(
                        latitudeDelta: (maxLat - minLat) * 1.5,
                        longitudeDelta: (maxLon - minLon) * 1.5
                    )
                    
                    region = MKCoordinateRegion(center: center, span: span)
                    userTrackingMode = .follow
                }
            }
        }
    }
    
    private func formatDistance(_ distance: CLLocationDistance) -> String {
        let formatter = MKDistanceFormatter()
        formatter.unitStyle = .abbreviated
        return formatter.string(fromDistance: distance)
    }
    
    private func centerOnUser() {
        if let userLocation = locationManager.location?.coordinate {
            withAnimation {
                region = MKCoordinateRegion(
                    center: userLocation,
                    span: MKCoordinateSpan(latitudeDelta: 0.005, longitudeDelta: 0.005)
                )
                userTrackingMode = .follow
            }
        }
    }
    
    private func nextStep() {
        withAnimation {
            currentStepIndex = min(currentStepIndex + 1, routeSteps.count - 1)
        }
    }
    
    private func previousStep() {
        withAnimation {
            currentStepIndex = max(currentStepIndex - 1, 0)
        }
    }
}

struct MapRouteOverlay: View {
    let route: MKRoute
    
    var body: some View {
        Path { path in
            var coordinates: [CLLocationCoordinate2D] = []
            route.polyline.getCoordinates(&coordinates, range: NSRange(location: 0, length: route.polyline.pointCount))
            
            guard let firstCoordinate = coordinates.first else { return }
            
            path.move(to: CGPoint(x: firstCoordinate.longitude, y: firstCoordinate.latitude))
            
            for coordinate in coordinates.dropFirst() {
                path.addLine(to: CGPoint(x: coordinate.longitude, y: coordinate.latitude))
            }
        }
        .stroke(Color.purple, lineWidth: 4)
    }
}

struct BuildingMarker: View {
    let building: CampusBuilding
    let selected: Bool
    let themeColor: Color
    
    var body: some View {
        VStack(spacing: 2) {
            Image(systemName: "mappin.circle.fill")
                .resizable()
                .frame(width: 34, height: 34)
                .foregroundColor(selected ? themeColor : themeColor.opacity(0.8))
                .background(
                    Circle()
                        .fill(Color.white)
                        .frame(width: 38, height: 38)
                        .shadow(color: selected ? themeColor.opacity(0.2) : .clear, radius: 6)
                )
                .scaleEffect(selected ? 1.2 : 1.0)
                .animation(.spring(), value: selected)
            Text(building.code)
                .font(.caption2)
                .fontWeight(.bold)
                .padding(4)
                .background(selected ? themeColor.opacity(0.15) : Color.white)
                .cornerRadius(4)
                .shadow(radius: selected ? 4 : 0)
        }
    }
}

struct BuildingDetailView: View {
    let building: CampusBuilding
    @Environment(\.dismiss) var dismiss
    @StateObject private var locationManager = LocationManager()
    @State private var routeSteps: [RouteStep] = []
    @State private var showingDirections = false
    @State private var errorMessage: String?
    @State private var showingError = false
    @State private var showingNavigationOptions = false
    @State private var isLoadingDirections = false
    @State private var showingTransportTypePicker = false
    
    // CHANGE HERE: Use rawValue UInt for selection
    @State private var selectedTransportRawValue: UInt = MKDirectionsTransportType.walking.rawValue
    
    // Computed property for transport type
    var selectedTransportType: MKDirectionsTransportType {
        MKDirectionsTransportType(rawValue: selectedTransportRawValue)
    }
    
    var onShowRoute: ((CampusBuilding) -> Void)?
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    TabView {
                        ForEach(building.imageNames, id: \.self) { imageName in
                            Image(imageName)
                                .resizable()
                                .scaledToFill()
                        }
                    }
                    .frame(height: 200)
                    .tabViewStyle(PageTabViewStyle())
                    
                    VStack(alignment: .leading, spacing: 16) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text(building.name)
                                .font(.title)
                                .fontWeight(.bold)
                            
                            // Show the code (abbreviation) as a badge
                            HStack(spacing: 8) {
                                Text(building.code)
                                    .font(.subheadline)
                                    .fontWeight(.semibold)
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 4)
                                    .background(Color.blue.opacity(0.15))
                                    .foregroundColor(.blue)
                                    .cornerRadius(8)
                                Spacer()
                            }
                        }
                        
                        Text(building.description)
                            .font(.body)
                        
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Services & Facilities")
                                .font(.headline)
                            
                            ForEach(building.services, id: \.self) { service in
                                HStack {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundColor(.green)
                                    Text(service)
                                }
                            }
                        }
                        
                        VStack(spacing: 16) {
                            Button(action: {
                                showingNavigationOptions = true
                            }) {
                                HStack {
                                    Image(systemName: "map.fill")
                                    Text("Get Directions")
                                }
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.purple)
                                .foregroundColor(.white)
                                .cornerRadius(10)
                            }
                            .confirmationDialog("Navigation Options",
                                isPresented: $showingNavigationOptions,
                                titleVisibility: .visible
                            ) {
                                Button("Step-by-Step Directions") {
                                    showingTransportTypePicker = true
                                }
                                
                                Button("Open in Apple Maps") {
                                    openInMaps(coordinates: building.coordinates, name: building.name)
                                }
                                
                                Button("Cancel", role: .cancel) {}
                            } message: {
                                Text("Choose how you want to navigate")
                            }
                            .sheet(isPresented: $showingTransportTypePicker) {
                                // Pass binding to rawValue UInt
                                TransportTypeSelectionView(selectedTransportRawValue: $selectedTransportRawValue, onDismiss: {
                                    showingTransportTypePicker = false
                                    // Automatically fetch directions when transport type is selected
                                    fetchDirections()
                                })
                            }
                            
                            if isLoadingDirections {
                                ProgressView("Calculating route...")
                                    .progressViewStyle(CircularProgressViewStyle())
                            }
                            
                            if showingDirections && !routeSteps.isEmpty {
                                VStack(alignment: .leading, spacing: 12) {
                                    Text("Directions")
                                        .font(.headline)
                                        .padding(.vertical, 8)
                                    
                                    Picker("Transport Mode", selection: $selectedTransportRawValue) {
                                        Text("Walking").tag(MKDirectionsTransportType.walking.rawValue)
                                        Text("Driving").tag(MKDirectionsTransportType.automobile.rawValue)
                                    }
                                    .pickerStyle(SegmentedPickerStyle())
                                    .padding(.bottom)
                                    .onChange(of: selectedTransportRawValue) { _ in
                                        fetchDirections()
                                    }
                                    
                                    ForEach(Array(routeSteps.enumerated()), id: \.element.id) { index, step in
                                        HStack(alignment: .top, spacing: 12) {
                                            Text("\(index + 1).")
                                                .foregroundColor(.purple)
                                                .font(.headline)
                                            
                                            VStack(alignment: .leading, spacing: 4) {
                                                Text(step.instruction)
                                                    .font(.subheadline)
                                                Text(step.distance)
                                                    .font(.caption)
                                                    .foregroundColor(.gray)
                                            }
                                        }
                                        .padding(.vertical, 4)
                                    }
                                }
                                .padding()
                                .background(Color(.systemGray6))
                                .cornerRadius(10)
                            }
                        }
                        .padding()
                    }
                }
            }
            .navigationTitle(building.name)
            .navigationBarItems(trailing: Button("Done") { dismiss() })
            .alert("Navigation Error", isPresented: $showingError, presenting: errorMessage) { _ in
                Button("OK", role: .cancel) { }
            } message: { error in
                Text(error)
            }
            .onAppear {
                if showingDirections {
                    fetchDirections()
                }
            }
        }
    }
    
    private func fetchDirections() {
        guard let userLocation = locationManager.location else {
            errorMessage = "Unable to determine your location"
            showingError = true
            return
        }
        
        isLoadingDirections = true
        
        let request = MKDirections.Request()
        request.source = MKMapItem(placemark: MKPlacemark(coordinate: userLocation.coordinate))
        request.destination = MKMapItem(placemark: MKPlacemark(coordinate: building.coordinates))
        request.transportType = selectedTransportType
        
        let directions = MKDirections(request: request)
        directions.calculate { response, error in
            DispatchQueue.main.async {
                isLoadingDirections = false
                
                if let error = error {
                    errorMessage = error.localizedDescription
                    showingError = true
                    return
                }
                
                guard let route = response?.routes.first else {
                    errorMessage = "No route found"
                    showingError = true
                    return
                }
                
                // If walking, check for long routes
                if selectedTransportType == .walking && route.distance > 5000 {
                    errorMessage = "This route is too long for walking directions. Consider using Apple Maps for driving directions."
                    showingError = true
                    return
                }
                
                routeSteps = route.steps.map { step in
                    RouteStep(
                        instruction: step.instructions,
                        distance: formatDistance(step.distance)
                    )
                }
                
                showingDirections = true
                onShowRoute?(building)
                // Do not dismiss here, keep sheet open to show directions and picker
            }
        }
    }
    
    private func formatDistance(_ distance: CLLocationDistance) -> String {
        let formatter = MKDistanceFormatter()
        formatter.unitStyle = .abbreviated
        return formatter.string(fromDistance: distance)
    }
    
    private func openInMaps(coordinates: CLLocationCoordinate2D, name: String) {
        let mapItem = MKMapItem(placemark: MKPlacemark(coordinate: coordinates))
        mapItem.name = name
        mapItem.openInMaps(launchOptions: [
            MKLaunchOptionsDirectionsModeKey: MKLaunchOptionsDirectionsModeDriving,
            MKLaunchOptionsShowsTrafficKey: true
        ])
    }
}

// UPDATED TransportTypeSelectionView to automatically dismiss and fetch directions when selection changes
struct TransportTypeSelectionView: View {
    @Binding var selectedTransportRawValue: UInt
    var onDismiss: () -> Void
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Choose Transport Mode")) {
                    Picker("Transport Mode", selection: $selectedTransportRawValue) {
                        Text("Walking").tag(MKDirectionsTransportType.walking.rawValue)
                        Text("Driving").tag(MKDirectionsTransportType.automobile.rawValue)
                    }
                    .pickerStyle(SegmentedPickerStyle())
                    .onChange(of: selectedTransportRawValue) { _ in
                        // Automatically dismiss and fetch directions when transport type changes
                        onDismiss()
                    }
                }
                
                Section {
                    Text("Select your preferred transport mode to automatically generate step-by-step directions.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            .navigationTitle("Select Mode")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        onDismiss()
                    }
                }
            }
        }
    }
}

struct DirectionBanner: View {
    let step: RouteStep
    let isLastStep: Bool
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: "arrow.right.circle.fill")
                .font(.title2)
                .foregroundColor(.purple)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(step.instruction)
                    .font(.headline)
                Text(step.distance)
                    .font(.subheadline)
                    .foregroundColor(.gray)
            }
            
            Spacer()
            
            if !isLastStep {
                Image(systemName: "chevron.right")
                    .foregroundColor(.gray)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(radius: 2)
        .padding(.horizontal)
    }
}

struct SearchResultRow: View {
    let building: CampusBuilding
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(building.name)
                    .font(.headline)
                Spacer()
                Text(building.code)
                    .font(.subheadline)
                    .foregroundColor(.gray)
            }
            
            Text(building.description)
                .font(.subheadline)
                .foregroundColor(.gray)
                .lineLimit(1)
        }
        .padding()
        .background(Color(.systemBackground))
    }
}

struct CampusLegendView: View {
    @Environment(\.dismiss) var dismiss
    
    let categories: [(String, [CampusBuilding])] = [
        ("Academic Buildings", [
            CampusBuilding(name: "Lazaridis Hall", code: "LH", description: "Business School and Mathematics", coordinates: CLLocationCoordinate2D(latitude: 43.47511, longitude: -80.5295), services: [], imageNames: []),
            CampusBuilding(name: "Schlegel Building", code: "SBE", description: "Business School", coordinates: CLLocationCoordinate2D(latitude: 43.47325, longitude: -80.53027), services: [], imageNames: []),
            CampusBuilding(name: "Science Building", code: "SB", description: "Science departments", coordinates: CLLocationCoordinate2D(latitude: 43.4748, longitude: -80.5285), services: [], imageNames: []),
            CampusBuilding(name: "Library", code: "LIB", description: "Main campus library", coordinates: CLLocationCoordinate2D(latitude: 43.4742, longitude: -80.5288), services: [], imageNames: []),
            CampusBuilding(name: "Arts Building", code: "AB", description: "Arts and humanities", coordinates: CLLocationCoordinate2D(latitude: 43.4738, longitude: -80.5292), services: [], imageNames: [])
        ]),
        ("Student Services", [
            CampusBuilding(name: "Fred Nichols Campus Centre", code: "FNCC", description: "Student union building", coordinates: CLLocationCoordinate2D(latitude: 43.4731, longitude: -80.5278), services: [], imageNames: []),
            CampusBuilding(name: "Student Wellness Centre", code: "SWC", description: "Health services", coordinates: CLLocationCoordinate2D(latitude: 43.4735, longitude: -80.5265), services: [], imageNames: [])
        ]),
        ("Residences", [
            CampusBuilding(name: "Little House Residence", code: "LH", description: "Traditional residence", coordinates: CLLocationCoordinate2D(latitude: 43.47332, longitude: -80.52774), services: [], imageNames: []),
            CampusBuilding(name: "Leopold Residence", code: "LP", description: "Modern residence", coordinates: CLLocationCoordinate2D(latitude: 43.47264, longitude: -80.52822), services: [], imageNames: []),
            CampusBuilding(name: "Bricker Residence", code: "BR", description: "Apartment-style", coordinates: CLLocationCoordinate2D(latitude: 43.47245, longitude: -80.52743), services: [], imageNames: []),
            CampusBuilding(name: "Bouckaert Residence", code: "BC", description: "Traditional residence", coordinates: CLLocationCoordinate2D(latitude: 43.47288, longitude: -80.52714), services: [], imageNames: []),
            CampusBuilding(name: "Willison Residence", code: "WH", description: "Traditional residence", coordinates: CLLocationCoordinate2D(latitude: 43.47367, longitude: -80.52672), services: [], imageNames: []),
            CampusBuilding(name: "53 Bricker Avenue", code: "53B", description: "Student residence", coordinates: CLLocationCoordinate2D(latitude: 43.47137, longitude: -80.52788), services: [], imageNames: [])
        ]),
        ("Athletic Facilities", [
            CampusBuilding(name: "Athletic Complex", code: "AC", description: "Main athletic facility", coordinates: CLLocationCoordinate2D(latitude: 43.47522, longitude: -80.52571), services: [], imageNames: []),
            CampusBuilding(name: "Alumni Field", code: "AF", description: "Outdoor field", coordinates: CLLocationCoordinate2D(latitude: 43.47415, longitude: -80.52552), services: [], imageNames: [])
        ]),
        ("Dining", [
            CampusBuilding(name: "Dining Hall", code: "DH", description: "Main dining facility", coordinates: CLLocationCoordinate2D(latitude: 43.4733, longitude: -80.5270), services: [], imageNames: [])
        ]),
        ("Parking", [
            CampusBuilding(name: "Parking Lot 4", code: "P4", description: "Main campus parking", coordinates: CLLocationCoordinate2D(latitude: 43.47384, longitude: -80.52707), services: [], imageNames: []),
            CampusBuilding(name: "Parking Lot 20", code: "P20", description: "Athletic Complex parking", coordinates: CLLocationCoordinate2D(latitude: 43.47426, longitude: -80.52721), services: [], imageNames: [])
        ])
    ]
    
    var body: some View {
        NavigationView {
            List {
                ForEach(categories, id: \.0) { category, buildings in
                    Section(header: Text(category)) {
                        ForEach(buildings) { building in
                            VStack(alignment: .leading, spacing: 4) {
                                HStack {
                                    Text(building.name)
                                        .font(.headline)
                                    Spacer()
                                    Text(building.code)
                                        .font(.subheadline)
                                        .foregroundColor(.gray)
                                }
                                Text(building.description)
                                    .font(.subheadline)
                                    .foregroundColor(.gray)
                                    .lineLimit(2)
                            }
                            .padding(.vertical, 4)
                        }
                    }
                }
            }
            .navigationTitle("Campus Legend")
            .navigationBarItems(trailing: Button("Done") { dismiss() })
        }
    }
}

// MARK: - Location Manager
class LocationManager: NSObject, ObservableObject, CLLocationManagerDelegate {
    private let locationManager = CLLocationManager()
    @Published var location: CLLocation?
    @Published var authorizationStatus: CLAuthorizationStatus?
    @Published var locationError: Error?
    
    override init() {
        super.init()
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyBest
        locationManager.distanceFilter = 10
        locationManager.requestWhenInUseAuthorization()
    }
    
    func startUpdatingLocation() {
        locationManager.startUpdatingLocation()
    }
    
    func stopUpdatingLocation() {
        locationManager.stopUpdatingLocation()
    }
    
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        location = locations.last
    }
    
    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        locationError = error
        print("Location error: \(error.localizedDescription)")
    }
    
    func locationManager(_ manager: CLLocationManager, didChangeAuthorization status: CLAuthorizationStatus) {
        authorizationStatus = status
        
        switch status {
        case .authorizedWhenInUse, .authorizedAlways:
            startUpdatingLocation()
        default:
            stopUpdatingLocation()
        }
    }
}

// MARK: - Keyboard Extension
extension UIApplication {
    func endEditing() {
        sendAction(#selector(UIResponder.resignFirstResponder),
                  to: nil, from: nil, for: nil)
    }
}

struct IdentifiableUUID: Identifiable, Hashable {
    let id: String
}

enum University: String, CaseIterable, Identifiable {
    case laurier = "Laurier"
    case uwaterloo = "UWaterloo"
    case guelph = "Guelph"
    var id: String { rawValue }
    var displayName: String {
        switch self {
        case .laurier: return "Laurier"
        case .uwaterloo: return "UWaterloo"
        case .guelph: return "Guelph"
        }
    }
    var logoName: String {
        switch self {
        case .laurier: return "LaurierLogo"
        case .uwaterloo: return "UWaterlooLogo"
        case .guelph: return "GuelphLogo"
        }
    }
    var themeColor: Color {
        switch self {
        case .laurier: return Color.purple
        case .uwaterloo: return Color(red: 1.0, green: 0.8, blue: 0.0) // Gold
        case .guelph: return Color(red: 0.8, green: 0.0, blue: 0.1) // Deep red
        }
    }
    var backgroundColor: Color {
        switch self {
        case .laurier: return Color.purple.opacity(0.18)
        case .uwaterloo: return Color(red: 1.0, green: 0.9, blue: 0.4, opacity: 0.22) // more visible gold
        case .guelph: return Color(red: 0.8, green: 0.0, blue: 0.1, opacity: 0.18) // more visible red
        }
    }
}

struct UniversitySelectionView: View {
    @Binding var selectedUniversity: University?
    @State private var pressedUniversity: University? = nil
    var body: some View {
        GeometryReader { geometry in
            VStack(spacing: 32) {
                Text("Select Your University")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .padding(.top, 60)
                VStack(spacing: 20) {
                    ForEach(University.allCases) { university in
                        Button(action: {
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                pressedUniversity = university
                            }
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                                pressedUniversity = nil
                                selectedUniversity = university
                            }
                        }) {
                            HStack(spacing: 20) {
                                Image(university.logoName)
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 60, height: 60)
                                    .clipShape(RoundedRectangle(cornerRadius: 16))
                                    .shadow(radius: 4)
                                Text(university.displayName)
                                    .font(.title2)
                                    .fontWeight(.semibold)
                                    .foregroundColor(.primary)
                                Spacer()
                            }
                            .padding()
                            .frame(maxWidth: min(geometry.size.width * 0.9, 400), minHeight: 80)
                            .background(
                                (selectedUniversity == university || pressedUniversity == university) ? university.themeColor.opacity(0.18) : Color(.systemBackground)
                            )
                            .cornerRadius(18)
                            .shadow(color: (selectedUniversity == university || pressedUniversity == university) ? university.themeColor.opacity(0.18) : .black.opacity(0.08), radius: 8, x: 0, y: 4)
                            .overlay(
                                RoundedRectangle(cornerRadius: 18)
                                    .stroke((selectedUniversity == university || pressedUniversity == university) ? university.themeColor : Color.blue.opacity(0.15), lineWidth: 2)
                            )
                        }
                        .buttonStyle(PlainButtonStyle())
                        .scaleEffect(pressedUniversity == university ? 0.96 : 1.0)
                        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: pressedUniversity)
                    }
                }
                .frame(maxWidth: .infinity)
                Spacer()
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color(.systemGroupedBackground).ignoresSafeArea())
        }
    }
}

