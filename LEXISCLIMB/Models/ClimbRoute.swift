import Foundation
import CoreData

@objc(ClimbRoute)
public class ClimbRoute: NSManagedObject {

}

extension ClimbRoute {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<ClimbRoute> {
        return NSFetchRequest<ClimbRoute>(entityName: "ClimbRoute")
    }

    @NSManaged public var id: UUID?
    @NSManaged public var name: String?
    @NSManaged public var grade: String?
    @NSManaged public var type: String?
    @NSManaged public var completed: Bool
    @NSManaged public var attempts: Int32
    @NSManaged public var notes: String?
    @NSManaged public var session: ClimbSession?

}

extension ClimbRoute : Identifiable {

}
