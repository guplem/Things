import "package:flutter/material.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/module/auth/logged_user_service.dart";
import "package:things/module/need/data/need_fs.dart";
import "package:things/module/need/data/need_repository.dart";
import "package:things/module/prioritization_algorithm.dart";
import "package:things/module/thing/data/thing_fs.dart";
import "package:things/module/thing/data/thing_repository.dart";
import "package:things/module/user/data/user_fs.dart";
import "package:things/module/user/data/user_repository.dart";
import "package:things/theme/theme_custom.dart";

/// A widget that displays a list of needs as filter chips, allowing the user to select which needs are currently covered.
///
/// When [onSelectionChanged] is null, the widget updates the database immediately on each chip selection
/// and shows a SnackBar asking if the user wants a new active thing.
///
/// When [onSelectionChanged] is provided, the widget calls this callback with the current selection
/// instead of updating the database, allowing for batched updates.
class NeedsPreference extends StatefulWidget {
  const NeedsPreference({super.key, this.onSelectionChanged, this.showTitle = true});

  /// Callback triggered when selection changes. If null, updates are persisted immediately.
  /// The set contains the IDs of needs that are selected (covered/met).
  final void Function(Set<String> coveredNeedIds)? onSelectionChanged;

  /// Whether to show the title above the need chips.
  final bool showTitle;

  @override
  State<NeedsPreference> createState() => NeedsPreferenceState();
}

class NeedsPreferenceState extends State<NeedsPreference> {
  late Set<String> _coveredNeedIds;
  bool _initialized = false;

  /// Returns the current set of covered (met) need IDs.
  Set<String> get coveredNeedIds => Set.unmodifiable(_coveredNeedIds);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initializeSelection();
      _initialized = true;
    }
  }

  void _initializeSelection() {
    final UserFS? user = LoggedUserService().userNotifier.value;
    final Set<ValueNotifier<NeedFS?>> needNotifiers = NeedRepository().getAllLoaded.value;
    final Set<String> unmetNeeds = user?.unmetNeeds ?? {};

    // Initialize with all needs that are NOT unmet (i.e., covered needs)
    _coveredNeedIds = needNotifiers
        .where((notifier) => notifier.value?.id != null && !unmetNeeds.contains(notifier.value!.id))
        .map((notifier) => notifier.value!.id!)
        .toSet();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.showTitle)
          Padding(
            padding: const EdgeInsets.only(bottom: ThemeCustom.spaceVertical),
            child: Text(localizedText(context).metNeeds(2), style: ThemeCustom.textTheme(context).titleLarge),
          ),
        ValueListenableBuilder<Set<ValueNotifier<NeedFS?>>>(
          valueListenable: NeedRepository().getAllLoaded,
          builder: (BuildContext context, Set<ValueNotifier<NeedFS?>> needs, Widget? child) {
            if (widget.onSelectionChanged != null) {
              // Controlled mode: use local state for selection
              return Wrap(
                spacing: ThemeCustom.spaceHorizontal * 0.5,
                runSpacing: ThemeCustom.spaceVertical * 0.5,
                children: _needsWidgetsControlled(needs),
              );
            } else {
              // Uncontrolled mode: read selection from user notifier
              return ValueListenableBuilder<UserFS?>(
                valueListenable: LoggedUserService().userNotifier,
                builder: (BuildContext context, UserFS? user, Widget? child) {
                  return Wrap(
                    spacing: ThemeCustom.spaceHorizontal * 0.5,
                    runSpacing: ThemeCustom.spaceVertical * 0.5,
                    children: _needsWidgetsUncontrolled(needs, user!.unmetNeeds),
                  );
                },
              );
            }
          },
        ),
      ],
    );
  }

  /// Builds need chips for controlled mode (batched updates via callback).
  List<Widget> _needsWidgetsControlled(Set<ValueNotifier<NeedFS?>> needNotifiers) {
    return _buildNeedChips(
      needNotifiers,
      isSelected: (need) => _coveredNeedIds.contains(need.id),
      onSelected: (need, state) {
        setState(() {
          if (state) {
            _coveredNeedIds.add(need.id!);
          } else {
            _coveredNeedIds.remove(need.id!);
          }
        });
        widget.onSelectionChanged?.call(_coveredNeedIds);
      },
    );
  }

  /// Builds need chips for uncontrolled mode (immediate database updates).
  List<Widget> _needsWidgetsUncontrolled(Set<ValueNotifier<NeedFS?>> needNotifiers, Set<String> unmetNeedIds) {
    return _buildNeedChips(
      needNotifiers,
      isSelected: (need) => !unmetNeedIds.contains(need.id),
      onSelected: (need, state) {
        // Update in database
        UserRepository().updateCoveredNeeds(needId: need.id!, isCovered: state);

        // Ask the user if they want to change the active thing if the need of the active thing is not covered
        if (!state) {
          ThingFS? activeThing = ThingRepository().rawData.firstWhereOrNull(
            (thing) => thing.id == LoggedUserService().userNotifier.value!.activeThing,
          );
          if (activeThing?.needs.contains(need.id) ?? false) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(localizedText(context).doYouWantToGetANewActiveThing),
                duration: const Duration(seconds: 5),
                action: SnackBarAction(
                  label: localizedText(context).yes,
                  onPressed: () {
                    PrioritizationAlgorithm.updateActiveThing(context);
                    ScaffoldMessenger.of(context).hideCurrentSnackBar();
                  },
                ),
                showCloseIcon: true,
              ),
            );
          }
        }
      },
    );
  }

  /// Builds a list of FilterChip widgets for the given need notifiers.
  /// The [isSelected] function determines if a need should be shown as selected (covered).
  /// The [onSelected] callback is called when a chip is tapped.
  List<Widget> _buildNeedChips(
    Set<ValueNotifier<NeedFS?>> needNotifiers, {
    required bool Function(NeedFS need) isSelected,
    required void Function(NeedFS need, bool state) onSelected,
  }) {
    List<ValueNotifier<NeedFS?>> needNotifiersSorted = needNotifiers.toList()
      ..sort((a, b) {
        if (a.value == null && b.value == null) return 0;
        if (a.value == null) return 1;
        if (b.value == null) return -1;
        return a.value!.name.compareTo(b.value!.name);
      });

    return needNotifiersSorted.map((needNotifier) {
      return ValueListenableBuilder<NeedFS?>(
        valueListenable: needNotifier,
        builder: (context, need, child) {
          if (need?.id == null) return const SizedBox.shrink();
          return FilterChip(selected: isSelected(need!), label: Text(need.name), onSelected: (bool state) => onSelected(need, state));
        },
      );
    }).toList();
  }
}
