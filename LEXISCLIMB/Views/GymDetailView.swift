import SwiftUI
import CoreData

struct GymDetailView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @ObservedObject var gym: Gym
    @State private var showingAddReview = false
    @State private var showingEditGym = false
    
    @FetchRequest var reviews: FetchedResults<GymReview>
    
    init(gym: Gym) {
        self.gym = gym
        _reviews = FetchRequest(
            entity: GymReview.entity(),
            sortDescriptors: [NSSortDescriptor(keyPath: \GymReview.date, ascending: false)],
            predicate: NSPredicate(format: "gym == %@", gym)
        )
    }
    
    var body: some View {
        ZStack {
            Color.morandiCream.ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 20) {
                    // Hero Section
                    GymHeroView(gym: gym) {
                        toggleFavorite()
                    }
                    
                    // Info Cards
                    VStack(spacing: 16) {
                        // Contact Info
                        GymInfoCard(gym: gym)
                        
                        // Amenities
                        if !gym.amenitiesList.isEmpty {
                            AmenitiesCard(amenities: gym.amenitiesList)
                        }
                        
                        // Opening Hours
                        if let hours = gym.openingHours, !hours.isEmpty {
                            HoursCard(hours: hours)
                        }
                    }
                    
                    // Reviews Section
                    VStack(alignment: .leading, spacing: 16) {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Reviews")
                                    .font(.title3)
                                    .fontWeight(.semibold)
                                    .foregroundColor(.morandiCharcoal)
                                
                                HStack(spacing: 8) {
                                    StarRatingView(rating: gym.averageRating, size: 16)
                                    Text(String(format: "%.1f", gym.averageRating))
                                        .font(.headline)
                                        .foregroundColor(.morandiCharcoal)
                                    Text("(\(reviews.count))")
                                        .font(.subheadline)
                                        .foregroundColor(.morandiGray)
                                }
                            }
                            
                            Spacer()
                            
                            Button(action: { showingAddReview = true }) {
                                HStack(spacing: 6) {
                                    Image(systemName: "square.and.pencil")
                                    Text("Write")
                                }
                                .font(.subheadline)
                                .fontWeight(.medium)
                                .foregroundColor(.morandiTerracotta)
                            }
                        }
                        
                        if reviews.isEmpty {
                            EmptyReviewsView(onAdd: { showingAddReview = true })
                        } else {
                            ForEach(reviews) { review in
                                ReviewCardView(review: review)
                            }
                        }
                    }
                    .padding(20)
                    .background(Color.white.opacity(0.8))
                    .morandiCard()
                    
                    // Quick Actions
                    QuickActionsView(gym: gym)
                    
                    Spacer(minLength: 20)
                }
                .padding()
            }
        }
        .navigationTitle(gym.name ?? "Gym")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: { showingEditGym = true }) {
                    Image(systemName: "pencil.circle")
                        .foregroundColor(.morandiTerracotta)
                }
            }
        }
        .sheet(isPresented: $showingAddReview) {
            AddReviewView(gym: gym)
        }
        .sheet(isPresented: $showingEditGym) {
            EditGymView(gym: gym)
        }
    }
    
    private func toggleFavorite() {
        gym.isFavorite.toggle()
        try? viewContext.save()
    }
}

struct GymHeroView: View {
    let gym: Gym
    let onFavoriteTap: () -> Void
    
    var body: some View {
        ZStack(alignment: .bottomLeading) {
            // Background Image
            ZStack {
                LinearGradient(
                    colors: [Color.morandiBlue.opacity(0.4), Color.morandiSage.opacity(0.4)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                
                Image(systemName: "mountain.2.fill")
                    .font(.system(size: 80))
                    .foregroundColor(.white.opacity(0.3))
            }
            .frame(height: 200)
            
            // Gradient Overlay
            LinearGradient(
                colors: [.clear, .black.opacity(0.5)],
                startPoint: .top,
                endPoint: .bottom
            )
            
            // Content
            HStack(alignment: .bottom) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(gym.name ?? "Unknown Gym")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                    
                    HStack(spacing: 4) {
                        Image(systemName: "mappin.circle.fill")
                        Text(gym.address ?? gym.city ?? "Unknown Location")
                    }
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.9))
                }
                
                Spacer()
                
                Button(action: onFavoriteTap) {
                    ZStack {
                        Circle()
                            .fill(Color.white.opacity(0.2))
                            .frame(width: 44, height: 44)
                        
                        Image(systemName: gym.isFavorite ? "heart.fill" : "heart")
                            .font(.title2)
                            .foregroundColor(gym.isFavorite ? .morandiRose : .white)
                    }
                }
            }
            .padding(20)
        }
        .cornerRadius(16)
        .shadow(color: Color.morandiCharcoal.opacity(0.1), radius: 8, x: 0, y: 4)
    }
}

struct GymInfoCard: View {
    let gym: Gym
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Contact Info", icon: "info.circle.fill")
            
            VStack(spacing: 12) {
                if let address = gym.address {
                    InfoRow(icon: "mappin.circle.fill", title: "Address", value: address, color: .morandiTerracotta)
                }
                
                if let city = gym.city {
                    InfoRow(icon: "building.2.fill", title: "City", value: city, color: .morandiBlue)
                }
                
                if let phone = gym.phoneNumber, !phone.isEmpty {
                    InfoRow(icon: "phone.fill", title: "Phone", value: phone, color: .morandiSage)
                }
                
                if let website = gym.website, !website.isEmpty {
                    InfoRow(icon: "globe", title: "Website", value: website, color: .morandiMauve)
                }
            }
        }
        .padding(20)
        .background(Color.white.opacity(0.8))
        .morandiCard()
    }
}

struct InfoRow: View {
    let icon: String
    let title: String
    let value: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(color.opacity(0.15))
                    .frame(width: 36, height: 36)
                
                Image(systemName: icon)
                    .font(.subheadline)
                    .foregroundColor(color)
            }
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.caption)
                    .foregroundColor(.morandiGray)
                
                Text(value)
                    .font(.subheadline)
                    .foregroundColor(.morandiCharcoal)
            }
            
            Spacer()
        }
    }
}

struct AmenitiesCard: View {
    let amenities: [String]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Amenities", icon: "sparkles")
            
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                ForEach(amenities, id: \.self) { amenity in
                    AmenityItemView(amenity: amenity)
                }
            }
        }
        .padding(20)
        .background(Color.white.opacity(0.8))
        .morandiCard()
    }
}

struct AmenityItemView: View {
    let amenity: String
    
    var icon: String {
        switch amenity.lowercased() {
        case "bouldering": return "triangle.fill"
        case "lead": return "arrow.up.circle.fill"
        case "top rope": return "arrow.down.to.line"
        case "yoga": return "figure.yoga"
        case "weights": return "dumbbell.fill"
        case "cafe": return "cup.and.saucer.fill"
        case "showers": return "shower.fill"
        case "lockers": return "lock.fill"
        case "parking": return "car.fill"
        case "pro shop": return "bag.fill"
        default: return "checkmark.circle.fill"
        }
    }
    
    var color: Color {
        switch amenity.lowercased() {
        case "bouldering": return .morandiPlum
        case "lead": return .morandiBlue
        case "top rope": return .morandiSage
        case "yoga": return .morandiMauve
        case "weights": return .morandiTerracotta
        default: return .morandiOlive
        }
    }
    
    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .font(.subheadline)
                .foregroundColor(color)
            
            Text(amenity)
                .font(.subheadline)
                .foregroundColor(.morandiCharcoal)
            
            Spacer()
        }
        .padding(12)
        .background(color.opacity(0.08))
        .cornerRadius(10)
    }
}

struct HoursCard: View {
    let hours: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Opening Hours", icon: "clock.fill")
            
            Text(hours)
                .font(.subheadline)
                .foregroundColor(.morandiCharcoal)
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.morandiLinen.opacity(0.5))
                .cornerRadius(10)
        }
        .padding(20)
        .background(Color.white.opacity(0.8))
        .morandiCard()
    }
}

struct EmptyReviewsView: View {
    let onAdd: () -> Void
    
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "text.bubble")
                .font(.system(size: 40))
                .foregroundColor(.morandiTaupe)
            
            Text("No reviews yet")
                .font(.subheadline)
                .foregroundColor(.morandiGray)
            
            Text("Be the first to share your experience!")
                .font(.caption)
                .foregroundColor(.morandiGray)
            
            Button(action: onAdd) {
                Text("Write a Review")
                    .font(.subheadline)
            }
            .buttonStyle(MorandiSecondaryButtonStyle())
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 30)
    }
}

struct ReviewCardView: View {
    let review: GymReview
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header
            HStack {
                ZStack {
                    Circle()
                        .fill(Color.morandiSage.opacity(0.2))
                        .frame(width: 40, height: 40)
                    
                    Text(String((review.authorName ?? "A").prefix(1)).uppercased())
                        .font(.headline)
                        .foregroundColor(.morandiSage)
                }
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(review.authorName ?? "Anonymous")
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(.morandiCharcoal)
                    
                    if let date = review.date {
                        Text(date, style: .date)
                            .font(.caption)
                            .foregroundColor(.morandiGray)
                    }
                }
                
                Spacer()
                
                StarRatingView(rating: Double(review.rating), size: 12)
            }
            
            // Title
            if let title = review.title, !title.isEmpty {
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.morandiCharcoal)
            }
            
            // Content
            if let content = review.content, !content.isEmpty {
                Text(content)
                    .font(.subheadline)
                    .foregroundColor(.morandiGray)
                    .lineLimit(4)
            }
        }
        .padding(16)
        .background(Color.morandiLinen.opacity(0.5))
        .cornerRadius(12)
    }
}

struct QuickActionsView: View {
    let gym: Gym
    
    var body: some View {
        HStack(spacing: 12) {
            ActionButton(icon: "phone.fill", title: "Call", color: .morandiSage) {
                if let phone = gym.phoneNumber, let url = URL(string: "tel:\(phone)") {
                    UIApplication.shared.open(url)
                }
            }
            
            ActionButton(icon: "safari.fill", title: "Website", color: .morandiBlue) {
                if let website = gym.website, let url = URL(string: website) {
                    UIApplication.shared.open(url)
                }
            }
            
            ActionButton(icon: "map.fill", title: "Directions", color: .morandiTerracotta) {
                if let address = gym.address ?? gym.city {
                    let encodedAddress = address.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
                    if let url = URL(string: "maps://?q=\(encodedAddress)") {
                        UIApplication.shared.open(url)
                    }
                }
            }
        }
    }
}

struct ActionButton: View {
    let icon: String
    let title: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                ZStack {
                    Circle()
                        .fill(color.opacity(0.15))
                        .frame(width: 50, height: 50)
                    
                    Image(systemName: icon)
                        .font(.title3)
                        .foregroundColor(color)
                }
                
                Text(title)
                    .font(.caption)
                    .foregroundColor(.morandiCharcoal)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(Color.white.opacity(0.8))
            .morandiCard()
        }
    }
}