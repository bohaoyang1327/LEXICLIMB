import SwiftUI
import CoreData

struct AddGymView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.dismiss) private var dismiss
    
    @State private var name = ""
    @State private var address = ""
    @State private var city = ""
    @State private var phoneNumber = ""
    @State private var website = ""
    @State private var openingHours = ""
    @State private var selectedAmenities: Set<String> = []
    
    let availableAmenities = [
        "Bouldering", "Lead", "Top Rope", "Auto Belay",
        "Yoga", "Weights", "Cafe", "Pro Shop",
        "Showers", "Lockers", "Parking", "Kids Area"
    ]
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.morandiCream.ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 20) {
                        // Basic Info
                        VStack(alignment: .leading, spacing: 16) {
                            SectionHeader(title: "Basic Information", icon: "building.2.fill")
                            
                            FormField(title: "Gym Name", placeholder: "Enter gym name", text: $name)
                            FormField(title: "Address", placeholder: "Street address", text: $address)
                            FormField(title: "City", placeholder: "City", text: $city)
                        }
                        .padding(20)
                        .background(Color.white.opacity(0.8))
                        .morandiCard()
                        
                        // Contact Info
                        VStack(alignment: .leading, spacing: 16) {
                            SectionHeader(title: "Contact", icon: "phone.fill")
                            
                            FormField(title: "Phone", placeholder: "Phone number", text: $phoneNumber)
                                .keyboardType(.phonePad)
                            FormField(title: "Website", placeholder: "https://...", text: $website)
                                .keyboardType(.URL)
                                .autocapitalization(.none)
                        }
                        .padding(20)
                        .background(Color.white.opacity(0.8))
                        .morandiCard()
                        
                        // Opening Hours
                        VStack(alignment: .leading, spacing: 16) {
                            SectionHeader(title: "Opening Hours", icon: "clock.fill")
                            
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Hours")
                                    .font(.caption)
                                    .foregroundColor(.morandiGray)
                                
                                TextField("e.g., Mon-Fri: 6am-10pm, Sat-Sun: 8am-8pm", text: $openingHours, axis: .vertical)
                                    .lineLimit(3...6)
                                    .padding()
                                    .background(Color.morandiLinen.opacity(0.5))
                                    .cornerRadius(12)
                            }
                        }
                        .padding(20)
                        .background(Color.white.opacity(0.8))
                        .morandiCard()
                        
                        // Amenities
                        VStack(alignment: .leading, spacing: 16) {
                            SectionHeader(title: "Amenities", icon: "sparkles")
                            
                            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                                ForEach(availableAmenities, id: \.self) { amenity in
                                    AmenityToggle(
                                        amenity: amenity,
                                        isSelected: selectedAmenities.contains(amenity)
                                    ) {
                                        if selectedAmenities.contains(amenity) {
                                            selectedAmenities.remove(amenity)
                                        } else {
                                            selectedAmenities.insert(amenity)
                                        }
                                    }
                                }
                            }
                        }
                        .padding(20)
                        .background(Color.white.opacity(0.8))
                        .morandiCard()
                        
                        // Save Button
                        Button(action: saveGym) {
                            HStack {
                                Image(systemName: "checkmark.circle.fill")
                                Text("Save Gym")
                                    .fontWeight(.semibold)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                        }
                        .buttonStyle(MorandiButtonStyle(backgroundColor: .morandiSage))
                        .disabled(name.isEmpty)
                        .opacity(name.isEmpty ? 0.6 : 1)
                        
                        Spacer(minLength: 20)
                    }
                    .padding()
                }
            }
            .navigationTitle("Add Gym")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(.morandiGray)
                }
            }
        }
    }
    
    private func saveGym() {
        let newGym = Gym(context: viewContext)
        newGym.id = UUID()
        newGym.name = name
        newGym.address = address.isEmpty ? nil : address
        newGym.city = city.isEmpty ? nil : city
        newGym.phoneNumber = phoneNumber.isEmpty ? nil : phoneNumber
        newGym.website = website.isEmpty ? nil : website
        newGym.openingHours = openingHours.isEmpty ? nil : openingHours
        newGym.amenities = selectedAmenities.isEmpty ? nil : selectedAmenities.joined(separator: ",")
        newGym.isFavorite = false
        
        do {
            try viewContext.save()
            dismiss()
        } catch {
            print("Error saving gym: \(error)")
        }
    }
}

struct FormField: View {
    let title: String
    let placeholder: String
    @Binding var text: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.caption)
                .foregroundColor(.morandiGray)
            
            TextField(placeholder, text: $text)
                .padding()
                .background(Color.morandiLinen.opacity(0.5))
                .cornerRadius(12)
        }
    }
}

struct AmenityToggle: View {
    let amenity: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .foregroundColor(isSelected ? .morandiSage : .morandiTaupe)
                
                Text(amenity)
                    .font(.subheadline)
                    .foregroundColor(isSelected ? .morandiCharcoal : .morandiGray)
                
                Spacer()
            }
            .padding(12)
            .background(isSelected ? Color.morandiSage.opacity(0.1) : Color.morandiLinen.opacity(0.5))
            .cornerRadius(10)
        }
    }
}

struct EditGymView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var gym: Gym
    
    @State private var name = ""
    @State private var address = ""
    @State private var city = ""
    @State private var phoneNumber = ""
    @State private var website = ""
    @State private var openingHours = ""
    @State private var selectedAmenities: Set<String> = []
    
    let availableAmenities = [
        "Bouldering", "Lead", "Top Rope", "Auto Belay",
        "Yoga", "Weights", "Cafe", "Pro Shop",
        "Showers", "Lockers", "Parking", "Kids Area"
    ]
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.morandiCream.ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 20) {
                        VStack(alignment: .leading, spacing: 16) {
                            SectionHeader(title: "Basic Information", icon: "building.2.fill")
                            
                            FormField(title: "Gym Name", placeholder: "Enter gym name", text: $name)
                            FormField(title: "Address", placeholder: "Street address", text: $address)
                            FormField(title: "City", placeholder: "City", text: $city)
                        }
                        .padding(20)
                        .background(Color.white.opacity(0.8))
                        .morandiCard()
                        
                        VStack(alignment: .leading, spacing: 16) {
                            SectionHeader(title: "Contact", icon: "phone.fill")
                            
                            FormField(title: "Phone", placeholder: "Phone number", text: $phoneNumber)
                            FormField(title: "Website", placeholder: "https://...", text: $website)
                        }
                        .padding(20)
                        .background(Color.white.opacity(0.8))
                        .morandiCard()
                        
                        VStack(alignment: .leading, spacing: 16) {
                            SectionHeader(title: "Opening Hours", icon: "clock.fill")
                            
                            TextField("Hours", text: $openingHours, axis: .vertical)
                                .lineLimit(3...6)
                                .padding()
                                .background(Color.morandiLinen.opacity(0.5))
                                .cornerRadius(12)
                        }
                        .padding(20)
                        .background(Color.white.opacity(0.8))
                        .morandiCard()
                        
                        VStack(alignment: .leading, spacing: 16) {
                            SectionHeader(title: "Amenities", icon: "sparkles")
                            
                            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                                ForEach(availableAmenities, id: \.self) { amenity in
                                    AmenityToggle(
                                        amenity: amenity,
                                        isSelected: selectedAmenities.contains(amenity)
                                    ) {
                                        if selectedAmenities.contains(amenity) {
                                            selectedAmenities.remove(amenity)
                                        } else {
                                            selectedAmenities.insert(amenity)
                                        }
                                    }
                                }
                            }
                        }
                        .padding(20)
                        .background(Color.white.opacity(0.8))
                        .morandiCard()
                    }
                    .padding()
                }
            }
            .navigationTitle("Edit Gym")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }
                        .foregroundColor(.morandiGray)
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") { saveChanges() }
                        .fontWeight(.semibold)
                        .foregroundColor(.morandiTerracotta)
                }
            }
            .onAppear {
                name = gym.name ?? ""
                address = gym.address ?? ""
                city = gym.city ?? ""
                phoneNumber = gym.phoneNumber ?? ""
                website = gym.website ?? ""
                openingHours = gym.openingHours ?? ""
                selectedAmenities = Set(gym.amenitiesList)
            }
        }
    }
    
    private func saveChanges() {
        gym.name = name
        gym.address = address.isEmpty ? nil : address
        gym.city = city.isEmpty ? nil : city
        gym.phoneNumber = phoneNumber.isEmpty ? nil : phoneNumber
        gym.website = website.isEmpty ? nil : website
        gym.openingHours = openingHours.isEmpty ? nil : openingHours
        gym.amenities = selectedAmenities.isEmpty ? nil : selectedAmenities.joined(separator: ",")
        
        try? viewContext.save()
        dismiss()
    }
}

struct AddReviewView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.dismiss) private var dismiss
    let gym: Gym
    
    @State private var rating = 5
    @State private var title = ""
    @State private var content = ""
    @State private var authorName = ""
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.morandiCream.ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 20) {
                        // Rating
                        VStack(spacing: 16) {
                            Text("Your Rating")
                                .font(.headline)
                                .foregroundColor(.morandiCharcoal)
                            
                            HStack(spacing: 12) {
                                ForEach(1...5, id: \.self) { star in
                                    Button(action: { rating = star }) {
                                        Image(systemName: star <= rating ? "star.fill" : "star")
                                            .font(.system(size: 36))
                                            .foregroundColor(.morandiTerracotta)
                                    }
                                }
                            }
                            
                            Text(ratingText)
                                .font(.subheadline)
                                .foregroundColor(.morandiGray)
                        }
                        .padding(24)
                        .background(Color.white.opacity(0.8))
                        .morandiCard()
                        
                        // Review Content
                        VStack(alignment: .leading, spacing: 16) {
                            SectionHeader(title: "Your Review", icon: "square.and.pencil")
                            
                            FormField(title: "Your Name", placeholder: "How should we call you?", text: $authorName)
                            FormField(title: "Title", placeholder: "Summarize your experience", text: $title)
                            
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Review")
                                    .font(.caption)
                                    .foregroundColor(.morandiGray)
                                
                                TextField("Share your experience...", text: $content, axis: .vertical)
                                    .lineLimit(5...10)
                                    .padding()
                                    .background(Color.morandiLinen.opacity(0.5))
                                    .cornerRadius(12)
                            }
                        }
                        .padding(20)
                        .background(Color.white.opacity(0.8))
                        .morandiCard()
                        
                        // Submit Button
                        Button(action: saveReview) {
                            HStack {
                                Image(systemName: "paperplane.fill")
                                Text("Submit Review")
                                    .fontWeight(.semibold)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                        }
                        .buttonStyle(MorandiButtonStyle(backgroundColor: .morandiTerracotta))
                        .disabled(authorName.isEmpty || title.isEmpty)
                        .opacity(authorName.isEmpty || title.isEmpty ? 0.6 : 1)
                        
                        Spacer(minLength: 20)
                    }
                    .padding()
                }
            }
            .navigationTitle("Write Review")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }
                        .foregroundColor(.morandiGray)
                }
            }
        }
    }
    
    private var ratingText: String {
        switch rating {
        case 1: return "Poor"
        case 2: return "Fair"
        case 3: return "Good"
        case 4: return "Very Good"
        case 5: return "Excellent"
        default: return ""
        }
    }
    
    private func saveReview() {
        let review = GymReview(context: viewContext)
        review.id = UUID()
        review.rating = Int16(rating)
        review.title = title
        review.content = content.isEmpty ? nil : content
        review.authorName = authorName
        review.date = Date()
        review.gym = gym
        
        do {
            try viewContext.save()
            dismiss()
        } catch {
            print("Error saving review: \(error)")
        }
    }
}