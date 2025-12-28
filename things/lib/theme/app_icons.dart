import "package:flutter/material.dart";

/// Centralized icon definitions for the Things app.
/// This provides a single source of truth for all icons used throughout the app,
/// ensuring consistency and making it easy to update icons globally.
///
/// Icons are organized by:
/// - **Concepts**: Domain entities like groups, things, needs, users
/// - **Actions**: Common operations like add, edit, delete, save
/// - **Status**: State indicators like complete, error, warning
/// - **Navigation**: Navigation-related icons
/// - **Theme & Settings**: Theme mode and settings-related icons
/// - **Miscellaneous**: Other icons that don't fit into the above categories
class AppIcons {
  AppIcons._();

  // ============================================
  // CONCEPTS - Domain entities
  // ============================================

  /// Icon representing a Group (collection of things)
  static const IconData group = Icons.folder_rounded;

  /// Icon representing a Thing (task)
  static const IconData thing = Icons.task_alt_rounded;

  /// Icon representing Needs (requirements/prerequisites)
  static const IconData need = Icons.fact_check_rounded;

  /// Icon representing a User/Person
  static const IconData user = Icons.person_rounded;

  /// Icon representing multiple users/members
  static const IconData users = Icons.groups_rounded;

  /// Icon representing importance levels
  static const IconData importance = Icons.priority_high_rounded;

  /// Icon representing duration/time
  static const IconData duration = Icons.timer_rounded;

  /// Icon for time estimate/hourglass
  static const IconData timeEstimate = Icons.hourglass_top_rounded;

  /// Icon representing schedule/calendar
  static const IconData schedule = Icons.schedule_rounded;

  /// Icon representing a calendar date
  static const IconData calendarDate = Icons.calendar_today_rounded;

  /// Icon representing frequency/repetition
  static const IconData frequency = Icons.repeat_rounded;

  /// Icon representing dependencies
  static const IconData dependency = Icons.link_rounded;

  /// Icon representing session
  static const IconData session = Icons.schedule_rounded;

  // ============================================
  // IMPORTANCE LEVELS
  // ============================================

  /// Icon for low importance
  static const IconData importanceLow = Icons.local_cafe_rounded;

  /// Icon for medium importance
  static const IconData importanceMedium = Icons.grade;

  /// Icon for high importance
  static const IconData importanceHigh = Icons.priority_high_rounded;

  /// Icon for critical/urgent importance
  static const IconData importanceCritical = Icons.whatshot_rounded;

  // ============================================
  // COMPLETION STATUS ICONS
  // ============================================

  /// Icon for not started status
  static const IconData statusNotStarted = Icons.play_arrow_rounded;

  /// Icon for in progress/ongoing status
  static const IconData statusInProgress = Icons.play_circle_fill_rounded;

  /// Icon for almost complete/temporally finished status
  static const IconData statusAlmostComplete = Icons.hourglass_bottom_rounded;

  /// Icon for complete/done status
  static const IconData statusComplete = Icons.check_circle_rounded;

  /// Icon for error/failed status
  static const IconData statusError = Icons.error_rounded;

  /// Icon for warning status
  static const IconData statusWarning = Icons.warning_rounded;

  // ============================================
  // ACTIONS - Common operations
  // ============================================

  /// Icon for adding new items
  static const IconData add = Icons.add_rounded;

  /// Icon for adding with circle emphasis
  static const IconData addCircle = Icons.add_circle_rounded;

  /// Icon for adding a task to a group
  static const IconData addTask = Icons.add_task_rounded;

  /// Icon for editing items
  static const IconData edit = Icons.edit_rounded;

  /// Icon for deleting items
  static const IconData delete = Icons.delete_rounded;

  /// Icon for removing items (from a list/collection)
  static const IconData remove = Icons.remove_circle_rounded;

  /// Icon for saving changes
  static const IconData save = Icons.save_rounded;

  /// Icon for restoring deleted items
  static const IconData restore = Icons.restore_from_trash_rounded;

  /// Icon for search functionality
  static const IconData search = Icons.search_rounded;

  /// Icon for clearing/dismissing content
  static const IconData clear = Icons.clear_rounded;

  /// Icon for filtering
  static const IconData filter = Icons.filter_list_rounded;

  /// Icon for refreshing content
  static const IconData refresh = Icons.refresh_rounded;

  /// Icon for copying content
  static const IconData copy = Icons.copy_rounded;

  /// Icon for switching/changing items
  static const IconData switchChange = Icons.change_circle_rounded;

  /// Icon for comparing/swapping
  static const IconData compare = Icons.compare_arrows_rounded;

  /// Icon for confirming/applying changes
  static const IconData confirm = Icons.published_with_changes_rounded;

  /// Icon for renewing/rescheduling
  static const IconData renew = Icons.autorenew_rounded;

  /// Icon for starting/activating
  static const IconData start = Icons.bolt_rounded;

  /// Icon for rejecting/canceling
  static const IconData reject = Icons.cancel_rounded;

  /// Icon for completing/marking done
  static const IconData done = Icons.check_circle_rounded;

  /// Icon for adding members to a group
  static const IconData addMembers = Icons.group_add_rounded;

  /// Icon for removing/leaving a group
  static const IconData leaveGroup = Icons.group_remove_rounded;

  /// Icon for updating/getting new
  static const IconData update = Icons.change_circle_rounded;

  // ============================================
  // NAVIGATION
  // ============================================

  /// Icon for home/main tab
  static const IconData home = Icons.home_rounded;

  /// Icon for going back
  static const IconData back = Icons.arrow_back_rounded;

  /// Icon for navigating to next
  static const IconData next = Icons.navigate_next_rounded;

  /// Icon for expanding content
  static const IconData expand = Icons.expand_more_rounded;

  /// Icon for collapsing content
  static const IconData collapse = Icons.expand_less_rounded;

  /// Icon for closing dialogs/modals
  static const IconData close = Icons.close_rounded;

  /// Icon for schedule list view
  static const IconData scheduleList = Icons.view_list_rounded;

  // ============================================
  // CONNECTIVITY STATUS
  // ============================================

  /// Icon for cloud connected status
  static const IconData cloudConnected = Icons.cloud_done_rounded;

  /// Icon for cloud disconnected status
  static const IconData cloudDisconnected = Icons.cloud_off_rounded;

  // ============================================
  // THEME & SETTINGS
  // ============================================

  /// Icon for light theme mode
  static const IconData themeLight = Icons.light_mode_rounded;

  /// Icon for dark theme mode
  static const IconData themeDark = Icons.dark_mode_rounded;

  /// Icon for auto/system theme mode
  static const IconData themeAuto = Icons.brightness_auto_rounded;

  /// Icon for Material 2 style
  static const IconData material2 = Icons.filter_2_rounded;

  /// Icon for Material 3 style
  static const IconData material3 = Icons.filter_3_rounded;

  /// Icon for color picker/palette
  static const IconData colorPicker = Icons.color_lens_rounded;

  /// Icon for palette/theme options
  static const IconData palette = Icons.palette_rounded;

  /// Icon for settings
  static const IconData settings = Icons.settings_rounded;

  // ============================================
  // MISCELLANEOUS
  // ============================================

  /// Icon for help/info
  static const IconData help = Icons.help_rounded;

  /// Icon for info tooltip
  static const IconData info = Icons.info_outline_rounded;

  /// Icon for debug/development features
  static const IconData debug = Icons.construction_rounded;

  /// Icon for logout
  static const IconData logout = Icons.logout_rounded;

  /// Icon for login
  static const IconData login = Icons.login_rounded;

  /// Icon for timer (outlined variant)
  static const IconData timerOutlined = Icons.timer_outlined;

  /// Icon for check mark (simple)
  static const IconData check = Icons.check;

  /// Icon for selected color indicator
  static const IconData selectedIndicator = Icons.check_circle;
}
