import Foundation
import SwiftUI

@MainActor
final class DeadlineStore: ObservableObject {
    @Published var deadlines: [Deadline] = [] {
        didSet { saveLocal() }
    }
    @AppStorage("hasCompletedOnboarding") var hasCompletedOnboarding = false

    private let localURL: URL

    init() {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        try? FileManager.default.createDirectory(at: base, withIntermediateDirectories: true)
        localURL = base.appendingPathComponent("deadlines.json")
        loadLocal()
    }

    func add(_ deadline: Deadline) {
        deadlines.append(deadline)
        deadlines.sort { $0.dueDate < $1.dueDate }
        NotificationService.shared.schedule(deadline)
    }

    func delete(at offsets: IndexSet) {
        let validOffsets = offsets.filter { deadlines.indices.contains($0) }
        for index in validOffsets {
            NotificationService.shared.cancel(deadline: deadlines[index])
        }
        deadlines.remove(atOffsets: IndexSet(validOffsets))
    }

    func delete(ids: Set<UUID>) {
        let itemsToDelete = deadlines.filter { ids.contains($0.id) }
        itemsToDelete.forEach { NotificationService.shared.cancel(deadline: $0) }
        deadlines.removeAll { ids.contains($0.id) }
    }

    func saveLocal() {
        guard let data = try? JSONEncoder().encode(deadlines) else { return }
        try? data.write(to: localURL, options: .atomic)
    }

    func loadLocal() {
        guard let data = try? Data(contentsOf: localURL),
              let decoded = try? JSONDecoder().decode([Deadline].self, from: data) else { return }
        deadlines = decoded
    }

    func exportBackup() throws -> URL {
        let data = try JSONEncoder().encode(deadlines)
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("Scadenzy-Backup.json")
        try data.write(to: url, options: .atomic)
        return url
    }

    func restore(from data: Data) throws {
        deadlines = try JSONDecoder().decode([Deadline].self, from: data)
        deadlines.forEach { NotificationService.shared.schedule($0) }
    }

    func backupToICloud() async throws {
        try await ICloudBackupService.shared.backup(deadlines)
    }

    func restoreFromICloud() async throws {
        deadlines = try await ICloudBackupService.shared.restore()
        deadlines.forEach { NotificationService.shared.schedule($0) }
    }

    func hasICloudBackup() async -> Bool {
        await ICloudBackupService.shared.hasBackup()
    }
}
