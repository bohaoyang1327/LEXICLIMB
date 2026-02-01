import Foundation
import CoreData

@objc(Gym)
public class Gym: NSManagedObject {

}

extension Gym {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<Gym> {
        return NSFetchRequest<Gym>(entityName: "Gym")
    }

    @NSManaged public var id: UUID?
    @NSManaged public var name: String?
    @NSManaged public var address: String?
    @NSManaged public var city: String?
    @NSManaged public var phoneNumber: String?
    @NSManaged public var website: String?
    @NSManaged public var openingHours: String?
    @NSManaged public var amenities: String?  // Comma-separated: "Bouldering,Lead,Top Rope,Yoga,Weights"
    @NSManaged public var isFavorite: Bool
    @NSManaged public var latitude: Double
    @NSManaged public var longitude: Double
    @NSManaged public var imageURL: String?
    @NSManaged public var reviews: NSSet?
    @NSManaged public var sessions: NSSet?
    
    // Computed property for average rating
    var averageRating: Double {
        guard let reviewSet = reviews as? Set<GymReview>, !reviewSet.isEmpty else {
            return 0.0
        }
        let total = reviewSet.reduce(0.0) { $0 + Double($1.rating) }
        return total / Double(reviewSet.count)
    }
    
    var reviewCount: Int {
        (reviews as? Set<GymReview>)?.count ?? 0
    }
    
    var amenitiesList: [String] {
        amenities?.components(separatedBy: ",").map { $0.trimmingCharacters(in: .whitespaces) } ?? []
    }
}

// MARK: Generated accessors for reviews
extension Gym {

    @objc(addReviewsObject:)
    @NSManaged public func addToReviews(_ value: GymReview)

    @objc(removeReviewsObject:)
    @NSManaged public func removeFromReviews(_ value: GymReview)

    @objc(addReviews:)
    @NSManaged public func addToReviews(_ values: NSSet)

    @objc(removeReviews:)
    @NSManaged public func removeFromReviews(_ values: NSSet)

}

extension Gym : Identifiable {

}