import Foundation
import CoreData

@objc(ClimbSession)
public class ClimbSession: NSManagedObject {

}

extension ClimbSession {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<ClimbSession> {
        return NSFetchRequest<ClimbSession>(entityName: "ClimbSession")
    }

    @NSManaged public var id: UUID?
    @NSManaged public var date: Date?
    @NSManaged public var location: String?
    @NSManaged public var notes: String?
    @NSManaged public var routes: NSSet?
    @NSManaged public var gym: Gym?

}

// MARK: Generated accessors for routes
extension ClimbSession {

    @objc(addRoutesObject:)
    @NSManaged public func addToRoutes(_ value: ClimbRoute)

    @objc(removeRoutesObject:)
    @NSManaged public func removeFromRoutes(_ value: ClimbRoute)

    @objc(addRoutes:)
    @NSManaged public func addToRoutes(_ values: NSSet)

    @objc(removeRoutes:)
    @NSManaged public func removeFromRoutes(_ values: NSSet)

}

extension ClimbSession : Identifiable {

}
