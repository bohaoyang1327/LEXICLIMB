import CoreData

struct PersistenceController {
    static let shared = PersistenceController()

    static var preview: PersistenceController = {
        let result = PersistenceController(inMemory: true)
        let viewContext = result.container.viewContext
        
        // Create sample data for previews
        let sampleSession = ClimbSession(context: viewContext)
        sampleSession.id = UUID()
        sampleSession.date = Date()
        sampleSession.location = "Local Gym"
        sampleSession.notes = "Great session today!"
        
        let sampleRoute = ClimbRoute(context: viewContext)
        sampleRoute.id = UUID()
        sampleRoute.name = "Route 1"
        sampleRoute.grade = "5.10a"
        sampleRoute.type = "Top Rope"
        sampleRoute.completed = true
        sampleRoute.attempts = 1
        sampleRoute.session = sampleSession
        
        do {
            try viewContext.save()
        } catch {
            let nsError = error as NSError
            fatalError("Unresolved error \(nsError), \(nsError.userInfo)")
        }
        return result
    }()

    let container: NSPersistentContainer

    init(inMemory: Bool = false) {
        container = NSPersistentContainer(name: "LEXISCLIMB")
        if inMemory {
            container.persistentStoreDescriptions.first!.url = URL(fileURLWithPath: "/dev/null")
        }
        container.loadPersistentStores(completionHandler: { (storeDescription, error) in
            if let error = error as NSError? {
                fatalError("Unresolved error \(error), \(error.userInfo)")
            }
        })
        container.viewContext.automaticallyMergesChangesFromParent = true
    }
}
