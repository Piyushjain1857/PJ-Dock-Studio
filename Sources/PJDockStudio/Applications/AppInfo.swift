import AppKit
import Foundation

enum AppSourceLocation: String, Codable, CaseIterable, Sendable {
    case applications = "Applications"
    case userApplications = "User Applications"
    case utilities = "Utilities"
    case systemApplications = "System"
    case coreServices = "Core Services"
    case custom = "Other"

    var priority: Int {
        switch self {
        case .applications: return 0
        case .userApplications: return 1
        case .utilities: return 2
        case .systemApplications: return 3
        case .coreServices: return 4
        case .custom: return 5
        }
    }
}

struct DiscoveredAppRecord: Identifiable, Hashable, Sendable {
    let id: String
    let bundleIdentifier: String
    let name: String
    let version: String?
    let category: String?
    let url: URL
    let sourceLocation: AppSourceLocation
}

struct AppInfo: Identifiable, Hashable {
    let id: String
    let bundleIdentifier: String
    let name: String
    let version: String?
    let category: String?
    let url: URL
    let sourceLocation: AppSourceLocation
    let icon: NSImage

    var isFinder: Bool {
        bundleIdentifier == "com.apple.finder"
    }

    init(record: DiscoveredAppRecord, icon: NSImage) {
        self.id = record.id
        self.bundleIdentifier = record.bundleIdentifier
        self.name = record.name
        self.version = record.version
        self.category = record.category
        self.url = record.url
        self.sourceLocation = record.sourceLocation
        self.icon = icon
    }

    init(
        id: String,
        bundleIdentifier: String? = nil,
        name: String,
        version: String? = nil,
        category: String? = nil,
        url: URL,
        sourceLocation: AppSourceLocation = .applications,
        icon: NSImage
    ) {
        self.id = id
        self.bundleIdentifier = bundleIdentifier ?? id
        self.name = name
        self.version = version
        self.category = category
        self.url = url
        self.sourceLocation = sourceLocation
        self.icon = icon
    }

    static func == (lhs: AppInfo, rhs: AppInfo) -> Bool { lhs.id == rhs.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }
}

enum AppCategoryFormatter {
    static func displayName(for categoryUTI: String?) -> String? {
        guard let categoryUTI, !categoryUTI.isEmpty else { return nil }
        let suffix = categoryUTI
            .replacingOccurrences(of: "public.app-category.", with: "")
            .replacingOccurrences(of: "-", with: " ")
        guard !suffix.isEmpty else { return nil }
        return suffix.localizedCapitalized
    }
}
