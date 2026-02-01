import SwiftUI

struct ContentView: View {
    @State private var selectedTab = 0
    
    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                colors: [Color.morandiCream, Color.morandiMist],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            TabView(selection: $selectedTab) {
                SessionListView()
                    .tabItem {
                        Label("Sessions", systemImage: "calendar.badge.clock")
                    }
                    .tag(0)
                
                GymsView()
                    .tabItem {
                        Label("Gyms", systemImage: "building.2.fill")
                    }
                    .tag(1)
                
                AddSessionView()
                    .tabItem {
                        Label("New", systemImage: "plus.circle.fill")
                    }
                    .tag(2)
                
                StatsView()
                    .tabItem {
                        Label("Progress", systemImage: "chart.line.uptrend.xyaxis")
                    }
                    .tag(3)
            }
            .tint(Color.morandiTerracotta)
        }
    }
}

// New Stats View for tracking progress
struct StatsView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \ClimbSession.date, ascending: false)],
        animation: .default)
    private var sessions: FetchedResults<ClimbSession>
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.morandiCream.ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Header Card
                        VStack(spacing: 8) {
                            Image(systemName: "mountain.2.fill")
                                .font(.system(size: 50))
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [Color.morandiSage, Color.morandiOlive],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                            
                            Text("Your Climbing Journey")
                                .font(.title2)
                                .fontWeight(.semibold)
                                .foregroundColor(.morandiCharcoal)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 30)
                        .background(
                            LinearGradient(
                                colors: [Color.white, Color.morandiLinen],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .morandiCard()
                        
                        // Stats Grid
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                            StatCardView(
                                title: "Total Sessions",
                                value: "\(sessions.count)",
                                icon: "calendar",
                                color: .morandiSage
                            )
                            
                            StatCardView(
                                title: "Routes Climbed",
                                value: "\(totalRoutes)",
                                icon: "mountain.2",
                                color: .morandiBlue
                            )
                            
                            StatCardView(
                                title: "Completed",
                                value: "\(completedRoutes)",
                                icon: "checkmark.circle",
                                color: .morandiRose
                            )
                            
                            StatCardView(
                                title: "Success Rate",
                                value: successRate,
                                icon: "percent",
                                color: .morandiMauve
                            )
                        }
                        
                        // Recent Activity
                        if !sessions.isEmpty {
                            VStack(alignment: .leading, spacing: 16) {
                                Text("Recent Activity")
                                    .font(.headline)
                                    .foregroundColor(.morandiCharcoal)
                                    .padding(.horizontal, 4)
                                
                                ForEach(Array(sessions.prefix(3))) { session in
                                    RecentSessionRow(session: session)
                                }
                            }
                            .padding(20)
                            .background(Color.white.opacity(0.8))
                            .morandiCard()
                        }
                        
                        Spacer(minLength: 20)
                    }
                    .padding()
                }
            }
            .navigationTitle("Progress")
            .navigationBarTitleDisplayMode(.large)
        }
    }
    
    private var totalRoutes: Int {
        sessions.reduce(0) { sum, session in
            sum + ((session.routes as? Set<ClimbRoute>)?.count ?? 0)
        }
    }
    
    private var completedRoutes: Int {
        sessions.reduce(0) { sum, session in
            sum + ((session.routes as? Set<ClimbRoute>)?.filter { $0.completed }.count ?? 0)
        }
    }
    
    private var successRate: String {
        guard totalRoutes > 0 else { return "0%" }
        let rate = Double(completedRoutes) / Double(totalRoutes) * 100
        return String(format: "%.0f%%", rate)
    }
}

struct StatCardView: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(color.opacity(0.15))
                    .frame(width: 50, height: 50)
                
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(color)
            }
            
            Text(value)
                .font(.title)
                .fontWeight(.bold)
                .foregroundColor(.morandiCharcoal)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.morandiGray)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
        .background(Color.white.opacity(0.9))
        .morandiCard()
    }
}

struct RecentSessionRow: View {
    let session: ClimbSession
    
    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(Color.morandiSage.opacity(0.2))
                    .frame(width: 44, height: 44)
                
                Image(systemName: "mountain.2.fill")
                    .foregroundColor(.morandiSage)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(session.location ?? "Unknown")
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(.morandiCharcoal)
                
                if let date = session.date {
                    Text(date, style: .date)
                        .font(.caption)
                        .foregroundColor(.morandiGray)
                }
            }
            
            Spacer()
            
            if let routes = session.routes as? Set<ClimbRoute> {
                Text("\(routes.count) routes")
                    .font(.caption)
                    .foregroundColor(.morandiTerracotta)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(Color.morandiTerracotta.opacity(0.1))
                    .cornerRadius(8)
            }
        }
        .padding(.vertical, 8)
    }
}