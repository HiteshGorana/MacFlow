import Foundation

public enum FlowErrorCode: String, CaseIterable, Sendable {
    case permissionsMissing = "permissions_missing"
    case permissionRecoveryRequired = "permission_recovery_required"
    case permissionOpenSettingsFailed = "permission_open_settings_failed"
    case holdToTalkDisabled = "hold_to_talk_disabled"
    case handsFreeModeDisabled = "hands_free_mode_disabled"
    case sessionAlreadyActive = "session_already_active"
    case sessionNotActive = "session_not_active"
    case dictationStartFailed = "dictation_start_failed"
    case sessionInterruption = "session_interruption"
    case insertionFailed = "insertion_failed"
    case postInsertUndoFailed = "post_insert_undo_failed"
    case snippetReuseFailed = "snippet_reuse_failed"
    case configSaveFailed = "config_save_failed"
    case diagnosticsOperationFailed = "diagnostics_operation_failed"
    case privacyRetentionCheckFailed = "privacy_retention_check_failed"
    case performanceBaselineExceeded = "performance_baseline_exceeded"
}
