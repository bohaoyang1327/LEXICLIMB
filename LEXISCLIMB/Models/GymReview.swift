import Foundation
import CoreData

@objc(GymReview)
public class GymReview: NSManagedObject {

}

extension GymReview {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<GymReview> {
        return NSFetchRequest<GymReview>(entityName: "GymReview")
    }

    @NSManaged public var id: UUID?
    @NSManaged public var rating: Int16          // 1-5 stars
    @NSManaged public var title: String?
    @NSManaged public var content: String?
    @NSManaged public var date: Date?
    @NSManaged public var authorName: String?
    @NSManaged public var gym: Gym?

}

extension GymReview : Identifiable {

}