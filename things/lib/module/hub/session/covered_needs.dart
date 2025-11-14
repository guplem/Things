import "package:flutter/material.dart";
import "package:things/data/firestore_document.dart";
import "package:things/module/auth/logged_user_service.dart";
import "package:things/module/need/data/need_fs.dart";
import "package:things/module/need/data/need_repository.dart";
import "package:things/module/thing/data/thing_fs.dart";
import "package:things/module/thing/data/thing_repository.dart";
import "package:things/module/user/data/user_fs.dart";
import "package:things/module/user/data/user_repository.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/module/prioritization_algorithm.dart";
import "package:things/theme/theme_custom.dart";

class CoveredNeeds extends StatefulWidget {
  const CoveredNeeds({super.key});

  @override
  State<CoveredNeeds> createState() => _CoveredNeedsState();
}

class _CoveredNeedsState extends State<CoveredNeeds> {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: ThemeCustom.spaceVertical),
          child: Text(localizedText(context).metNeeds(2), style: ThemeCustom.textTheme(context).titleLarge),
        ),
        ValueListenableBuilder(
          valueListenable: NeedRepository().getAllLoaded,
          builder: (BuildContext context, Set<ValueNotifier<NeedFS?>> needs, Widget? child) {
            return ValueListenableBuilder<UserFS?>(
              valueListenable: LoggedUserService().userNotifier,
              builder: (BuildContext context, UserFS? user, Widget? child) {
                return Wrap(
                  spacing: ThemeCustom.spaceHorizontal * 0.5,
                  runSpacing: ThemeCustom.spaceVertical * 0.5,
                  children: needsWidgets(needs, user!.unmetNeeds),
                );
              },
            );
          },
        ),
      ],
    );
  }

  List<Widget> needsWidgets(Set<ValueNotifier<NeedFS?>> needNotifiers, Set<String> unmetNeeds) {
    List<ValueNotifier<NeedFS?>> needNotifiersSorted = needNotifiers.toList()
      ..sort((a, b) {
        if (a.value == null && b.value == null) return 0;
        if (a.value == null) return 1;
        if (b.value == null) return -1;
        return a.value!.name.compareTo(b.value!.name);
      });

    return needNotifiersSorted.map((needNotifier) {
      return ValueListenableBuilder(
        valueListenable: needNotifier,
        builder: (context, need, child) {
          return FilterChip(
            selected: !unmetNeeds.contains(need.idSafe),
            label: Text(need?.name ?? localizedText(context).loading(localizedText(context).need)),
            onSelected: (bool state) {
              // Update in database
              UserRepository().updateCoveredNeeds(needId: need.idSafe, isCovered: state);

              // Ask in the user if want to change the active thing if the need of the active thing is not covered
              if (!state) {
                ThingFS? activeThing = ThingRepository().rawData.firstWhereOrNull(
                  (thing) => thing.id == LoggedUserService().userNotifier.value!.activeThing,
                );
                if (activeThing?.needs.contains(need.idSafe) ?? false) {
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
        },
      );
    }).toList();
  }
}
