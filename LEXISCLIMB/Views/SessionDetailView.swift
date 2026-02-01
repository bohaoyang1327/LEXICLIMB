import SwiftUI
import CoreData

struct SessionDetailView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @ObservedObject var session: ClimbSession
    @State private var showingAddRoute = false
    @State private var showingEditSession = false
    
    @FetchRequest var routes: FetchedResults<ClimbRoute>
    
    init(session: ClimbSession) {
        self.session = session
        _routes = FetchRequest(
            entity: ClimbRoute.entity(),
            sortDescriptors: [NSSortDescriptor(keyPath: \ClimbRoute.name, ascending: true)],
            predicate: NSPredicate(format: "session == %@", session)
        )
    }
    
    var body: some View {
        ZStack {
            Color.morandiCream.ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 20) {
                    // Session Info Header
                    SessionHeaderCard(
                        session: session,
                        onEdit: { showingEditSession = true }
                    )
                    
                    // Statistics Cards
                    HStack(spacing: 12) {
                        MiniStatCard(
                            title: "Total",
                            value: "\(routes.count)",
                            icon: "mountain.2.fill",
                            color: .morandiSage
                        )
                        MiniStatCard(
                            title: "Done",
                            value: "\(completedCount)",
                            icon: "checkmark.circle.fill",
                            color: .morandiRose
                        )
                        MiniStatCard(
                            title: "Attempts",
                            value: "\(totalAttempts)",
                            icon: "arrow.clockwise",
                            color: .morandiBlue
                        )
                    }
                    
                    // Routes Section
                    VStack(alignment: .leading, spacing: 16) {
                        HStack {
                            Text("Routes")
                                .font(.title3)
                                .fontWeight(.semibold)
                                .foregroundColor(.morandiCharcoal)
                            
                            Spacer()
                            
                            Button(action: { showingAddRoute = true }) {
                                HStack(spacing: 6) {
                                    Image(systemName: "plus.circle.fill")
                                    Text("Add")
                                }
                                .font(.subheadline)
                                .fontWeight(.medium)
                                .foregroundColor(.morandiTerracotta)
                            }
                        }
                        .padding(.horizontal, 4)
                        
                        if routes.isEmpty {
                            EmptyRoutesView()
                        } else {
                            ForEach(routes) { route in
                                RouteCardView(route: route)
                            }
                        }
                    }
                    .padding(20)
                    .background(Color.white.opacity(0.8))
                    .morandiCard()
                    
                    Spacer(minLength: 20)
                }
                .padding()
            }
        }
        .navigationTitle("Session Details")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showingAddRoute) {
            AddRouteView(session: session)
        }
        .sheet(isPresented: $showingEditSession) {
            EditSessionView(session: session)
        }
    }
    
    private var completedCount: Int {
        routes.filter { $0.completed }.count
    }
    
    private var totalAttempts: Int {
        routes.reduce(0) { $0 + Int($1.attempts) }
    }
}

struct SessionHeaderCard: View {
    let session: ClimbSession
    let onEdit: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .top) {
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [Color.morandiSage.opacity(0.3), Color.morandiBlue.opacity(0.2)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 60, height: 60)
                    
                    Image(systemName: "mountain.2.fill")
                        .font(.title2)
                        .foregroundColor(.morandiSage)
                }
                
                VStack(alignment: .leading, spacing: 6) {
                    Text(session.location ?? "Unknown Location")
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundColor(.morandiCharcoal)
                    
                    if let date = session.date {
                        HStack(spacing: 4) {
                            Image(systemName: "calendar")
                                .font(.caption)
                            Text(date, style: .date)
                            Text("•")
                            Text(date, style: .time)
                        }
                        .font(.subheadline)
                        .foregroundColor(.morandiGray)
                    }
                }
                
                Spacer()
                
                Button(action: onEdit) {
                    Image(systemName: "pencil.circle.fill")
                        .font(.title2)
                        .foregroundColor(.morandiTaupe)
                }
            }
            
            if let notes = session.notes, !notes.isEmpty {
                Divider()
                    .background(Color.morandiTaupe.opacity(0.3))
                
                HStack(alignment: .top, spacing: 8) {
                    Image(systemName: "note.text")
                        .font(.caption)
                        .foregroundColor(.morandiGray)
                    
                    Text(notes)
                        .font(.subheadline)
                        .foregroundColor(.morandiGray)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .padding(20)
        .background(
            LinearGradient(
                colors: [Color.white, Color.morandiLinen.opacity(0.5)],
                startPoint: .top,
                endPoint: .bottom
            )
        )
        .morandiCard()
    }
}

struct MiniStatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(color)
            
            Text(value)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.morandiCharcoal)
            
            Text(title)
                .font(.caption2)
                .foregroundColor(.morandiGray)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(Color.white.opacity(0.9))
        .morandiCard()
    }
}

struct EmptyRoutesView: View {
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "plus.square.dashed")
                .font(.system(size: 40))
                .foregroundColor(.morandiTaupe)
            
            Text("No routes recorded")
                .font(.subheadline)
                .foregroundColor(.morandiGray)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 40)
    }
}

struct RouteCardView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @ObservedObject var route: ClimbRoute
    @State private var showingEditRoute = false
    
    var body: some View {
        HStack(spacing: 16) {
            // Completion indicator
            ZStack {
                Circle()
                    .fill(route.completed ? Color.morandiSage.opacity(0.2) : Color.morandiTaupe.opacity(0.1))
                    .frame(width: 44, height: 44)
                
                Image(systemName: route.completed ? "checkmark.circle.fill" : "circle")
                    .font(.title2)
                    .foregroundColor(route.completed ? .morandiSage : .morandiTaupe)
            }
            
            VStack(alignment: .leading, spacing: 6) {
                Text(route.name ?? "Unnamed Route")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.morandiCharcoal)
                
                HStack(spacing: 12) {
                    if let grade = route.grade, !grade.isEmpty {
                        GradeBadge(grade: grade)
                    }
                    
                    TypeBadge(type: route.type ?? "Unknown")
                    
                    if route.attempts > 1 {
                        HStack(spacing: 2) {
                            Image(systemName: "arrow.clockwise")
                            Text("\(route.attempts)")
                        }
                        .font(.caption2)
                        .foregroundColor(.morandiGray)
                    }
                }
            }
            
            Spacer()
            
            Button(action: { showingEditRoute = true }) {
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(.morandiTaupe)
            }
        }
        .padding(16)
        .background(Color.morandiLinen.opacity(0.5))
        .cornerRadius(12)
        .sheet(isPresented: $showingEditRoute) {
            EditRouteView(route: route)
        }
    }
}

struct GradeBadge: View {
    let grade: String
    
    var body: some View {
        Text(grade)
            .font(.caption)
            .fontWeight(.medium)
            .foregroundColor(.morandiTerracotta)
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(Color.morandiTerracotta.opacity(0.15))
            .cornerRadius(6)
    }
}

struct TypeBadge: View {
    let type: String
    
    var badgeColor: Color {
        switch type {
        case "Boulder": return .morandiPlum
        case "Lead": return .morandiBlue
        case "Top Rope": return .morandiSage
        default: return .morandiTaupe
        }
    }
    
    var body: some View {
        Text(type)
            .font(.caption)
            .fontWeight(.medium)
            .foregroundColor(badgeColor)
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(badgeColor.opacity(0.15))
            .cornerRadius(6)
    }
}