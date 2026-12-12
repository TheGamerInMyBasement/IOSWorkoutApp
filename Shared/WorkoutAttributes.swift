import ActivityKit
import Foundation

struct WorkoutAttributes: ActivityAttributes {
    struct ContentState: Codable, Hashable {
        var exercise: String
        var detail: String
        var label: String
        var timerEnd: Date?
        var progress: Double
    }
    var title: String
}
