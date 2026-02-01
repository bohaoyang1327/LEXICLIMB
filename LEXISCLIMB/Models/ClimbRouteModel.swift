import Foundation

// View model for creating/editing routes
struct ClimbRouteModel {
    var name: String = ""
    var grade: String = ""
    var type: String = "Top Rope"
    var completed: Bool = false
    var attempts: Int = 1
    var notes: String = ""
    
    static let routeTypes = ["Top Rope", "Lead", "Boulder", "Auto Belay"]
    static let grades = ["5.5", "5.6", "5.7", "5.8", "5.9", "5.10a", "5.10b", "5.10c", "5.10d",
                          "5.11a", "5.11b", "5.11c", "5.11d", "5.12a", "5.12b", "5.12c", "5.12d",
                          "5.13a", "5.13b", "5.13c", "5.13d", "V0", "V1", "V2", "V3", "V4", "V5",
                          "V6", "V7", "V8", "V9", "V10"]
}
