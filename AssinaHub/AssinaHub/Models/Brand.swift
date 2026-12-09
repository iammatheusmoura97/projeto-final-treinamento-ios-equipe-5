import Foundation

struct Brand: Codable, Identifiable, Hashable {
    
    var id: UUID = UUID()
    var name: String
    var iconName: String
    var color: String
    
    enum CodingKeys: String, CodingKey { case name, iconName, color }
    
}
