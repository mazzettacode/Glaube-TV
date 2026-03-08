import Foundation

enum BibleLanguage: String, CaseIterable {
    case german = "de_schlachter"
    case english = "Biblia KJV"
    case portuguese = "Biblia ACF"
    case spanish = "Biblia RV"
    case russian = "Biblia RST"
    
    var displayName: String {
        switch self {
        case .german: return "Deutsch (SCH)"
        case .english: return "English (KJV)"
        case .portuguese: return "Português (ACF)"
        case .spanish: return "Español (RV)"
        case .russian: return "Русский (RST)"
        }
    }
}

typealias Bible = [BibleBook]

struct BibleBook: Decodable {
    let abbrev: String
    let chapters: [[String]]
    let name: String

    enum CodingKeys: String, CodingKey {
        case abbrev, chapters, name, id, book
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.chapters = try container.decode([[String]].self, forKey: .chapters)
        
        if let abbrevValue = try? container.decode(String.self, forKey: .abbrev) {
            self.abbrev = abbrevValue
        } else if let idValue = try? container.decode(String.self, forKey: .id) {
            self.abbrev = idValue
        } else { self.abbrev = "" }
        
        if let nameValue = try? container.decode(String.self, forKey: .name) {
            self.name = nameValue
        } else if let bookValue = try? container.decode(String.self, forKey: .book) {
            self.name = bookValue
        } else { self.name = "" }
    }
}
