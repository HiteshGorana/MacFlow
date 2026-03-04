import Foundation

public enum PerformanceProfile: String, Codable, CaseIterable, Sendable {
    case balanced
    case lowLatency
    case efficiency
}

public enum PerformanceBaselineState: Sendable, Equatable {
    case idle
    case evaluating
    case healthy
    case warning
    case critical
}

public struct PerformanceBudget: Sendable, Equatable {
    public var firstPartialP50Ms: Int
    public var firstPartialP95Ms: Int
    public var idleCPUPercent: Double
    public var activeCPUPercent: Double
    public var maxMemoryMB: Double

    public init(
        firstPartialP50Ms: Int,
        firstPartialP95Ms: Int,
        idleCPUPercent: Double,
        activeCPUPercent: Double,
        maxMemoryMB: Double
    ) {
        self.firstPartialP50Ms = firstPartialP50Ms
        self.firstPartialP95Ms = firstPartialP95Ms
        self.idleCPUPercent = idleCPUPercent
        self.activeCPUPercent = activeCPUPercent
        self.maxMemoryMB = maxMemoryMB
    }

    public static let v1 = PerformanceBudget(
        firstPartialP50Ms: 300,
        firstPartialP95Ms: 500,
        idleCPUPercent: 2,
        activeCPUPercent: 35,
        maxMemoryMB: 600
    )
}

public struct RuntimeResourceSample: Sendable, Equatable {
    public var timestampMs: Int64
    public var cpuPercent: Double?
    public var memoryMB: Double?

    public init(timestampMs: Int64, cpuPercent: Double?, memoryMB: Double?) {
        self.timestampMs = timestampMs
        self.cpuPercent = cpuPercent
        self.memoryMB = memoryMB
    }
}

