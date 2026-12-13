/// Temporary compatibility layer for LIFEORA's Planner reminder UI.
///
/// This keeps the app buildable while the Android notification integration
/// is prepared. It deliberately does not claim to schedule real notifications.
/// A later update will replace this with a fully configured notification
/// implementation.
class ReminderService {
  /// Notifications are not enabled in this compatibility version.
  Future<bool> requestPermission() async => false;

  /// No notification is scheduled by this compatibility implementation.
  Future<void> schedule({
    required String taskId,
    required String title,
    required DateTime at,
  }) async {
    // Intentionally left inactive until Android notification setup is added.
  }

  /// Safe no-op while notifications are not enabled.
  Future<void> cancel(String taskId) async {
    // Intentionally left inactive until Android notification setup is added.
  }
}
