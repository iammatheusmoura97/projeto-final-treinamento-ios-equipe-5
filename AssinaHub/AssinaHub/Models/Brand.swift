import Foundation

struct Brand: Codable, Identifiable, Hashable {
    
    var id: UUID = UUID()
    var name: String
    var iconName: String
    var color: String
    /// Tipo da marca no backend (`netflix`, `generic`, ...). Nil para marcas locais.
    var type: String?
    /// SF Symbol usado quando não existe imagem no catálogo de assets.
    var symbol: String?
    
    init(
        name: String,
        iconName: String,
        color: String,
        type: String? = nil,
        symbol: String? = nil
    ) {
        self.name = name
        self.iconName = iconName
        self.color = color
        self.type = type
        self.symbol = symbol
    }
    
    enum CodingKeys: String, CodingKey { case name, iconName, color, type, symbol }
    
}
