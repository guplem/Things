import "package:flutter/material.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/module/auth/logged_user_service.dart";
import "package:things/module/importance/importance_helper.dart";
import "package:things/module/prioritization_algorithm.dart";
import "package:things/module/thing/data/thing_fs.dart";
import "package:things/module/thing/data/thing_repository.dart";
import "package:things/module/user/data/user_fs.dart";
import "package:things/module/user/data/user_repository.dart";
import "package:things/theme/theme_custom.dart";

/// A widget that allows the user to select a minimum importance level using a slider.
///
/// When [onSelectionChanged] is null, the widget updates the database immediately on slider change.
///
/// When [onSelectionChanged] is provided, the widget calls this callback with the current selection
/// instead of updating the database, allowing for batched updates.
class MinimumImportancePreference extends StatefulWidget {
  const MinimumImportancePreference({super.key, this.onSelectionChanged, this.showTitle = true});

  /// Callback triggered when selection changes. If null, updates are persisted immediately.
  final void Function(double minimumImportance)? onSelectionChanged;

  /// Whether to show the title above the slider.
  final bool showTitle;

  @override
  State<MinimumImportancePreference> createState() => MinimumImportancePreferenceState();
}

class MinimumImportancePreferenceState extends State<MinimumImportancePreference> {
  late double _minimumImportance;
  bool _initialized = false;

  /// Returns the current minimum importance value.
  double get minimumImportance => _minimumImportance;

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
    _minimumImportance = user?.minimumImportanceRequired ?? 0.0;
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
            child: Text(localizedText(context).minimumImportanceRequired, style: ThemeCustom.textTheme(context).titleLarge),
          ),
        if (widget.onSelectionChanged != null)
          _buildControlledSlider()
        else
          ValueListenableBuilder<UserFS?>(
            valueListenable: LoggedUserService().userNotifier,
            builder: (BuildContext context, UserFS? user, Widget? child) {
              return _buildUncontrolledSlider(user?.minimumImportanceRequired ?? 0.0);
            },
          ),
      ],
    );
  }

  /// Builds slider for controlled mode (batched updates via callback).
  Widget _buildControlledSlider() {
    return _buildSliderContent(
      value: _minimumImportance,
      onChanged: (double value) {
        setState(() {
          _minimumImportance = value;
        });
        widget.onSelectionChanged?.call(_minimumImportance);
      },
    );
  }

  /// Builds slider for uncontrolled mode (immediate database updates).
  Widget _buildUncontrolledSlider(double currentValue) {
    return _buildSliderContent(
      value: currentValue,
      onChanged: (double value) {
        UserRepository().updateMinimumImportanceRequired(newMinimumImportance: value);

        // Check if the new minimum importance is higher than the active thing's importance
        final ThingFS? activeThing = ThingRepository().rawData.firstWhereOrNull(
          (ThingFS thing) => thing.id == LoggedUserService().userNotifier.value!.activeThing,
        );
        if (activeThing != null && value > activeThing.importance) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(localizedText(context).doYouWantToGetANewActiveThing),
              duration: const Duration(seconds: 5),
              action: SnackBarAction(
                label: localizedText(context).yes,
                onPressed: () {
                  ScaffoldMessenger.of(context).hideCurrentSnackBar();
                  UserRepository().updateActiveThing(newThing: null, removeActiveThingIfEqualsGivenThing: true);
                  PrioritizationAlgorithm.updateActiveThing(context);
                },
              ),
              showCloseIcon: true,
            ),
          );
        }
      },
    );
  }

  /// Builds the slider UI with icon and explanation.
  Widget _buildSliderContent({required double value, required void Function(double) onChanged}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Slider(value: value, onChanged: onChanged, label: _getImportanceLabel(value), min: 0.0, max: 1.0, divisions: 3),
        const SizedBox(height: ThemeCustom.spaceVertical),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(getImportanceIcon(value)),
            const SizedBox(width: ThemeCustom.spaceHorizontal),
            Flexible(child: Text(_getImportanceExplanation(value))),
          ],
        ),
      ],
    );
  }

  String _getImportanceLabel(double importance) {
    if (importance < 0.01) {
      return localizedText(context).anyImportance;
    }
    return getImportanceLabel(context, importance, feminine: false);
  }

  String _getImportanceExplanation(double importance) {
    if (importance < 0.01) {
      return localizedText(context).minimumImportanceRequiredDescription;
    }
    return getImportanceExplanation(context, importance);
  }
}
