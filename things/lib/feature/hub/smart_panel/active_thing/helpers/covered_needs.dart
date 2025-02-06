import "package:flutter/material.dart";
import "package:things/feature/auth/logged_user_service.dart";
import "package:things/feature/need/data/need_fs.dart";
import "package:things/feature/thing/data/thing_fs.dart";
import "package:things/feature/user/data/user_fs.dart";
import "package:things/feature/user/data/user_repository.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/prioritization_algorithm.dart";
import "package:things/theme/theme_custom.dart";

class CoveredNeeds extends StatefulWidget {
  const CoveredNeeds({super.key});

  @override
  State<CoveredNeeds> createState() => _CoveredNeedsState();
}

class _CoveredNeedsState extends State<CoveredNeeds> {
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Set<NeedFS>>(
        valueListenable: LoggedUserService().needsNotifier,
        builder: (BuildContext context, Set<NeedFS> needs, Widget? child) {
          return ValueListenableBuilder<UserFS?>(
              valueListenable: LoggedUserService().userNotifier,
              builder: (BuildContext context, UserFS? user, Widget? child) {
                return Wrap(
                  spacing: ThemeCustom.spaceHorizontal,
                  runSpacing: ThemeCustom.spaceVertical,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  alignment: WrapAlignment.center,
                  runAlignment: WrapAlignment.center,
                  children: [Text("${localizedText(context).coveredNeeds(2)}:"), ...needsWidgets(needs, user!.unmetNeeds)],
                );
              });
        });
  }

  List<Widget> needsWidgets(Set<NeedFS> needsSet, Set<String> unmetNeeds) {
    needsSet.removeWhere((need) => need.id == null); // Remove needs without id (they are not valid)
    List<NeedFS> needs = needsSet.toList();
    needs.sort((a, b) => a.name.compareTo(b.name));

    return needs.map((need) {
      return FilterChip(
        selected: !unmetNeeds.contains(need.id),
        label: Text(need.name),
        onSelected: (bool state) {
          // Update in database
          UserRepository().updateCoveredNeeds(needId: need.id!, isCovered: state);

          // Ask in the user if want to change the active thing if the need of the active thing is not covered
          if (!state) {
            ThingFS? activeThing = LoggedUserService().thingsNotifier.value.firstWhereOrNull((thing) => thing.id == LoggedUserService().userNotifier.value!.activeThing);
            if (activeThing?.needs.contains(need.id) ?? false) {
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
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
              ));
            }
          }
        },
      );
    }).toList();
  }
}
