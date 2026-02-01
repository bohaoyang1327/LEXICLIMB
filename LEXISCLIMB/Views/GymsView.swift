import SwiftUI
import CoreData

struct GymsView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \Gym.name, ascending: true)],
        animation: .default)
    private var gyms: FetchedResults<Gym>
    
    @State private var searchText = ""
    @State private var showingAddGym = false
    @State private var selectedFilter: GymFilter = .all
    
    enum GymFilter: String, CaseIterable {
        case all = "All"
        case favorites = "Favorites"
        case nearby = "Nearby"
    }
    
    var filteredGyms: [Gym] {
        var result = Array(gyms)
        
        // Apply search filter
        if !searchText.isEmpty {
            result = result.filter { gym in
                (gym.name?.localizedCaseInsensitiveContains(searchText) ?? false) ||
                (gym.city?.localizedCaseInsensitiveContains(searchText) ?? false) ||
                (gym.amenities?.localizedCaseInsensitiveContains(searchText) ?? false)
            }
        }
        
        // Apply category filter
        switch selectedFilter {
        case .favorites:
            result = result.filter { $0.isFavorite }
        case .nearby:
            // For now, just show all - could add location sorting later
            break
        case .all:
            break
        }
        
        return result
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.morandiCream.ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Search Bar
                    SearchBarView(text: $searchText)
                        .padding(.horizontal)
                        .padding(.top, 8)
                    
                    // Filter Pills
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 10) {
                            ForEach(GymFilter.allCases, id: \.self) { filter in
                                FilterPill(
                                    title: filter.rawValue,
                                    isSelected: selectedFilter == filter,
                                    icon: iconForFilter(filter)
                                ) {
                                    withAnimation(.easeInOut(duration: 0.2)) {
                                        selectedFilter = filter
                                    }
                                }
                            }
                        }
                        .padding(.horizontal)
                        .padding(.vertical, 12)
                    }
                    
                    if filteredGyms.isEmpty {
                        EmptyGymsView(onAdd: { showingAddGym = true })
                    } else {
                        ScrollView {
                            LazyVStack(spacing: 16) {
                                ForEach(filteredGyms) { gym in
                                    NavigationLink(destination: GymDetailView(gym: gym)) {
                                        GymCardView(gym: gym)
                                    }
                                    .buttonStyle(PlainButtonStyle())
                                }
                            }
                            .padding()
                        }
                    }
                }
            }
            .navigationTitle("Climbing Gyms")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingAddGym = true }) {
                        Image(systemName: "plus.circle.fill")
                            .foregroundColor(.morandiTerracotta)
                    }
                }
            }
            .sheet(isPresented: $showingAddGym) {
                AddGymView()
            }
        }
    }
    
    private func iconForFilter(_ filter: GymFilter) -> String {
        switch filter {
        case .all: return "building.2"
        case .favorites: return "heart.fill"
        case .nearby: return "location.fill"
        }
    }
}

struct SearchBarView: View {
    @Binding var text: String
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.morandiGray)
            
            TextField("Search gyms, cities, or amenities...", text: $text)
                .foregroundColor(.morandiCharcoal)
            
            if !text.isEmpty {
                Button(action: { text = "" }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.morandiTaupe)
                }
            }
        }
        .padding(14)
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: Color.morandiCharcoal.opacity(0.06), radius: 4, x: 0, y: 2)
    }
}

struct FilterPill: View {
    let title: String
    let isSelected: Bool
    let icon: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.caption)
                Text(title)
                    .font(.subheadline)
                    .fontWeight(isSelected ? .semibold : .regular)
            }
            .foregroundColor(isSelected ? .white : .morandiCharcoal)
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(isSelected ? Color.morandiSage : Color.white)
            .cornerRadius(20)
            .shadow(color: Color.morandiCharcoal.opacity(0.05), radius: 2, x: 0, y: 1)
        }
    }
}

struct EmptyGymsView: View {
    let onAdd: () -> Void
    
    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Color.morandiBlue.opacity(0.2), Color.morandiSage.opacity(0.2)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 120, height: 120)
                
                Image(systemName: "building.2.fill")
                    .font(.system(size: 50))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color.morandiBlue, Color.morandiSage],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
            }
            
            VStack(spacing: 8) {
                Text("No Gyms Found")
                    .font(.title2)
                    .fontWeight(.semibold)
                    .foregroundColor(.morandiCharcoal)
                
                Text("Add your favorite climbing gyms\nto track sessions and reviews")
                    .font(.subheadline)
                    .foregroundColor(.morandiGray)
                    .multilineTextAlignment(.center)
            }
            
            Button(action: onAdd) {
                HStack {
                    Image(systemName: "plus.circle.fill")
                    Text("Add a Gym")
                }
                .font(.subheadline)
                .fontWeight(.medium)
            }
            .buttonStyle(MorandiButtonStyle(backgroundColor: .morandiSage))
            
            Spacer()
        }
        .padding()
    }
}

struct GymCardView: View {
    @ObservedObject var gym: Gym
    @Environment(\.managedObjectContext) private var viewContext
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Header Image Placeholder
            ZStack {
                LinearGradient(
                    colors: [Color.morandiBlue.opacity(0.3), Color.morandiSage.opacity(0.3)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                
                Image(systemName: "mountain.2.fill")
                    .font(.system(size: 40))
                    .foregroundColor(.white.opacity(0.8))
            }
            .frame(height: 120)
            .clipped()
            
            VStack(alignment: .leading, spacing: 12) {
                // Title Row
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(gym.name ?? "Unknown Gym")
                            .font(.headline)
                            .fontWeight(.semibold)
                            .foregroundColor(.morandiCharcoal)
                        
                        HStack(spacing: 4) {
                            Image(systemName: "mappin")
                                .font(.caption2)
                            Text(gym.city ?? "Unknown City")
                                .font(.subheadline)
                        }
                        .foregroundColor(.morandiGray)
                    }
                    
                    Spacer()
                    
                    // Favorite Button
                    Button(action: toggleFavorite) {
                        Image(systemName: gym.isFavorite ? "heart.fill" : "heart")
                            .font(.title3)
                            .foregroundColor(gym.isFavorite ? .morandiRose : .morandiTaupe)
                    }
                }
                
                // Rating
                HStack(spacing: 4) {
                    StarRatingView(rating: gym.averageRating, size: 14)
                    
                    Text(String(format: "%.1f", gym.averageRating))
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(.morandiCharcoal)
                    
                    Text("(\(gym.reviewCount) reviews)")
                        .font(.caption)
                        .foregroundColor(.morandiGray)
                }
                
                // Amenities
                if !gym.amenitiesList.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(gym.amenitiesList.prefix(4), id: \.self) { amenity in
                                AmenityBadge(amenity: amenity)
                            }
                            if gym.amenitiesList.count > 4 {
                                Text("+\(gym.amenitiesList.count - 4)")
                                    .font(.caption2)
                                    .foregroundColor(.morandiGray)
                            }
                        }
                    }
                }
            }
            .padding(16)
        }
        .background(Color.white)
        .morandiCard()
    }
    
    private func toggleFavorite() {
        gym.isFavorite.toggle()
        try? viewContext.save()
    }
}

struct StarRatingView: View {
    let rating: Double
    let size: CGFloat
    var interactive: Bool = false
    var onRatingChange: ((Int) -> Void)? = nil
    
    var body: some View {
        HStack(spacing: 2) {
            ForEach(1...5, id: \.self) { index in
                Image(systemName: starType(for: index))
                    .font(.system(size: size))
                    .foregroundColor(.morandiTerracotta)
                    .onTapGesture {
                        if interactive {
                            onRatingChange?(index)
                        }
                    }
            }
        }
    }
    
    private func starType(for index: Int) -> String {
        if Double(index) <= rating {
            return "star.fill"
        } else if Double(index) - 0.5 <= rating {
            return "star.leadinghalf.filled"
        } else {
            return "star"
        }
    }
}

struct AmenityBadge: View {
    let amenity: String
    
    var badgeColor: Color {
        switch amenity.lowercased() {
        case "bouldering": return .morandiPlum
        case "lead": return .morandiBlue
        case "top rope": return .morandiSage
        case "yoga": return .morandiMauve
        case "weights": return .morandiTerracotta
        case "cafe": return .morandiTaupe
        default: return .morandiOlive
        }
    }
    
    var body: some View {
        Text(amenity)
            .font(.caption2)
            .fontWeight(.medium)
            .foregroundColor(badgeColor)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(badgeColor.opacity(0.15))
            .cornerRadius(6)
    }
}