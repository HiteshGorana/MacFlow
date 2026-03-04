import Darwin
import Foundation

public final class NativePerformanceSamplingService: PerformanceSamplingService {
    private var previousCPUTimeNs: UInt64?
    private var previousWallTimeNs: UInt64?

    public init() {}

    public func captureSample(timestampMs: Int64) -> RuntimeResourceSample {
        let wallTimeNs = DispatchTime.now().uptimeNanoseconds
        let cpuTimeNs = Self.currentProcessCPUTimeNs()
        let memoryMB = Self.currentResidentMemoryMB()

        var cpuPercent: Double?
        if let cpuTimeNs, let previousCPUTimeNs, let previousWallTimeNs {
            let deltaCPU = cpuTimeNs >= previousCPUTimeNs ? cpuTimeNs - previousCPUTimeNs : 0
            let deltaWall = wallTimeNs >= previousWallTimeNs ? wallTimeNs - previousWallTimeNs : 0
            if deltaWall > 0 {
                let value = (Double(deltaCPU) / Double(deltaWall)) * 100
                cpuPercent = max(0, min(value, 400))
            }
        }

        previousCPUTimeNs = cpuTimeNs
        previousWallTimeNs = wallTimeNs
        return RuntimeResourceSample(timestampMs: timestampMs, cpuPercent: cpuPercent, memoryMB: memoryMB)
    }

    private static func currentResidentMemoryMB() -> Double? {
        var info = task_vm_info_data_t()
        var count = mach_msg_type_number_t(
            MemoryLayout<task_vm_info_data_t>.stride / MemoryLayout<natural_t>.stride
        )
        let result = withUnsafeMutablePointer(to: &info) { pointer in
            pointer.withMemoryRebound(to: integer_t.self, capacity: Int(count)) { intPointer in
                task_info(
                    mach_task_self_,
                    task_flavor_t(TASK_VM_INFO),
                    intPointer,
                    &count
                )
            }
        }

        guard result == KERN_SUCCESS else { return nil }
        return Double(info.phys_footprint) / (1024 * 1024)
    }

    private static func currentProcessCPUTimeNs() -> UInt64? {
        var info = task_thread_times_info_data_t()
        var count = mach_msg_type_number_t(
            MemoryLayout<task_thread_times_info_data_t>.stride / MemoryLayout<natural_t>.stride
        )
        let result = withUnsafeMutablePointer(to: &info) { pointer in
            pointer.withMemoryRebound(to: integer_t.self, capacity: Int(count)) { intPointer in
                task_info(
                    mach_task_self_,
                    task_flavor_t(TASK_THREAD_TIMES_INFO),
                    intPointer,
                    &count
                )
            }
        }

        guard result == KERN_SUCCESS else { return nil }
        return nanoseconds(from: info.user_time) + nanoseconds(from: info.system_time)
    }

    private static func nanoseconds(from timeValue: time_value_t) -> UInt64 {
        let seconds = UInt64(max(0, Int64(timeValue.seconds)))
        let microseconds = UInt64(max(0, Int64(timeValue.microseconds)))
        return (seconds * 1_000_000_000) + (microseconds * 1_000)
    }
}
