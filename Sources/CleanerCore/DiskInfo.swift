import Foundation

enum DiskInfo {
    static func summary(for volume: URL = URL(fileURLWithPath: "/")) -> DiskSummary {
        let values = try? volume.resourceValues(forKeys: [
            .volumeTotalCapacityKey,
            .volumeAvailableCapacityKey,
            .volumeAvailableCapacityForImportantUsageKey
        ])

        let total = Int64(values?.volumeTotalCapacity ?? 0)
        let available = Int64(values?.volumeAvailableCapacity ?? 0)
        let important = Int64(values?.volumeAvailableCapacityForImportantUsage ?? available)
        return DiskSummary(
            totalBytes: total,
            availableBytes: available,
            importantAvailableBytes: important
        )
    }
}
