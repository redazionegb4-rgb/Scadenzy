import Foundation

actor ICloudBackupService {
    static let shared = ICloudBackupService()
    private init() {}

    private var backupURL: URL? {
        guard let container = FileManager.default.url(forUbiquityContainerIdentifier: nil) else { return nil }
        let documents = container.appendingPathComponent("Documents", isDirectory: true)
        try? FileManager.default.createDirectory(at: documents, withIntermediateDirectories: true)
        return documents.appendingPathComponent("ScadenzyBackup.json")
    }

    func isAvailable() -> Bool {
        FileManager.default.ubiquityIdentityToken != nil && backupURL != nil
    }

    func backup(_ deadlines: [Deadline]) throws {
        guard let url = backupURL else { throw BackupError.iCloudUnavailable }
        let data = try JSONEncoder().encode(deadlines)
        try data.write(to: url, options: [.atomic])
    }

    func restore() throws -> [Deadline] {
        guard let url = backupURL else { throw BackupError.iCloudUnavailable }
        guard FileManager.default.fileExists(atPath: url.path) else { throw BackupError.backupNotFound }
        let data = try Data(contentsOf: url)
        return try JSONDecoder().decode([Deadline].self, from: data)
    }

    func hasBackup() -> Bool {
        guard let url = backupURL else { return false }
        return FileManager.default.fileExists(atPath: url.path)
    }

    enum BackupError: LocalizedError {
        case iCloudUnavailable
        case backupNotFound
        var errorDescription: String? {
            switch self {
            case .iCloudUnavailable: return "iCloud non è disponibile su questo dispositivo."
            case .backupNotFound: return "Non è stato trovato alcun backup iCloud."
            }
        }
    }
}
