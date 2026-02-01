import SwiftUI
import CoreData

struct SessionListView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \ClimbSession.date, ascending: false)],
        animation: .default)
    private var sessions: FetchedResults<ClimbSession>

    var body: some View {
        NavigationView {
            ZStack {
                // Morandi background
                Color.morandiCream.ignoresSafeArea()
                
                if sessions.isEmpty {
                    EmptyStateView()
                } else {
                    ScrollView {
                        LazyVStack(spacing: 16) {
                            ForEach(sessions) { session in
                                NavigationLink(destination: SessionDetailView(session: session)) {
                                    SessionCardView(session: session)
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                        }
                        .padding()
                    }
                }
            }
            .navigationTitle("My Sessions")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    EditButton()
                        .foregroundColor(.morandiTerracotta)
                }
            }
        }
    }
}

struct EmptyStateView: View {
    var body: some View {
        VStack(spacing: 24) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Color.morandiSage.opacity(0.3), Color.morandiBlue.opacity(0.2)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 120, height: 120)
                
                Image(systemName: "mountain.2.fill")
                    .font(.system(size: 50))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color.morandiSage, Color.morandiOlive],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
            }
            
            VStack(spacing: 8) {
                Text("No Climbing Sessions Yet")
                    .font(.title2)
                    .fontWeight(.semibold)
                    .foregroundColor(.morandiCharcoal)
                
                Text("Start your climbing journey by\nrecording your first session")
                    .font(.subheadline)
                    .foregroundColor(.morandiGray)
                    .multilineTextAlignment(.center)
            }
            
            HStack(spacing: 4) {
                Image(systemName: "hand.point.right.fill")
                Text("Tap the + tab to begin")
            }
            .font(.subheadline)
            .foregroundColor(.morandiTerracotta)
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
            .background(Color.morandiTerracotta.opacity(0.1))
            .cornerRadius(20)
        }
        .padding(40)
    }
}

struct SessionCardView: View {
    let session: ClimbSession
    
    private var routeCount: Int {
        (session.routes as? Set<ClimbRoute>)?.count ?? 0
    }
    
    private var completedCount: Int {
        (session.routes as? Set<ClimbRoute>)?.filter { $0.completed }.count ?? 0
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Header
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(session.location ?? "Unknown Location")
                        .font(.headline)
                        .fontWeight(.semibold)
                        .foregroundColor(.morandiCharcoal)
                    
                    if let date = session.date {
                        HStack(spacing: 4) {
                            Image(systemName: "calendar")
                                .font(.caption)
                            Text(date, style: .date)
                                .font(.subheadline)
                        }
                        .foregroundColor(.morandiGray)
                    }
                }
                
                Spacer()
                
                // Route indicator
                ZStack {
                    Circle()
                        .fill(Color.morandiSage.opacity(0.15))
                        .frame(width: 50, height: 50)
                    
                    VStack(spacing: 0) {
                        Text("\(routeCount)")
                            .font(.headline)
                            .fontWeight(.bold)
                            .foregroundColor(.morandiSage)
                        Text("routes")
                            .font(.system(size: 8))
                            .foregroundColor(.morandiGray)
                    }
                }
            }
            
            // Progress bar
            if routeCount > 0 {
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text("\(completedCount) of \(routeCount) completed")
                            .font(.caption)
                            .foregroundColor(.morandiGray)
                        
                        Spacer()
                        
                        Text("\(Int(Double(completedCount) / Double(routeCount) * 100))%")
                            .font(.caption)
                            .fontWeight(.medium)
                            .foregroundColor(.morandiTerracotta)
                    }
                    
                    GeometryReader { geometry in
                        ZStack(alignment: .leading) {
                            RoundedRectangle(cornerRadius: 4)
                                .fill(Color.morandiLinen)
                                .frame(height: 6)
                            
                            RoundedRectangle(cornerRadius: 4)
                                .fill(
                                    LinearGradient(
                                        colors: [Color.morandiSage, Color.morandiTerracotta],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .frame(width: geometry.size.width * CGFloat(completedCount) / CGFloat(max(routeCount, 1)), height: 6)
                        }
                    }
                    .frame(height: 6)
                }
            }
            
            // Notes preview
            if let notes = session.notes, !notes.isEmpty {
                Text(notes)
                    .font(.caption)
                    .foregroundColor(.morandiGray)
                    .lineLimit(2)
                    .padding(.top, 4)
            }
        }
        .padding(20)
        .background(
            LinearGradient(
                colors: [Color.white, Color.morandiLinen.opacity(0.5)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .morandiCard()
    }
}