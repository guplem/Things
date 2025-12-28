import "package:auto_route/auto_route.dart";
import "package:flutter/material.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/global/widgets/library.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/module/need/data/need_fs.dart";
import "package:things/module/need/data/need_repository.dart";
import "package:things/router/app_router.dart";
import "package:things/router/app_router.gr.dart";
import "package:things/theme/app_icons.dart";
import "package:things/theme/theme_custom.dart";

@RoutePage()
class NeedPage extends StatefulWidget {
  const NeedPage({@PathParam("needId") required this.needId, super.key});

  final String needId;

  @override
  State<NeedPage> createState() => _NeedPageState();
}

class _NeedPageState extends State<NeedPage> {
  // ALL THE VALUES OF THE NEED THAT WILL BE EDITED AND LATER, SAVED:
  // These values don't need ValueNotifiers since they don't directly trigger rebuilds
  String? name;

  // PAGE CONFIGURATION VARIABLES
  final ValueNotifier<bool> savingNotifier = ValueNotifier<bool>(false);
  final ValueNotifier<String?> forbidingSaveErrorNotifier = ValueNotifier<String?>(null);

  @override
  void dispose() {
    savingNotifier.dispose();
    forbidingSaveErrorNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<NeedFS?>(
      valueListenable: NeedRepository().get([widget.needId]).first,
      // savedNeed represents the need that is present/saved in the database
      builder: (BuildContext context, NeedFS? savedNeed, Widget? child) {
        // Every time the savedNeed changes, the forbidingSaveError will be updated
        setForbidingSaveErrorsFor(savedNeed);

        return ValueListenableBuilder<bool>(
          valueListenable: savingNotifier,
          builder: (context, saving, _) {
            return ValueListenableBuilder(
              valueListenable: forbidingSaveErrorNotifier,
              builder: (context, forbiddingSaveError, child) {
                return SaveBeforeExitWarning(
                  showWarning: _hasModifications(savedNeed) && !saving,
                  allowSave: forbiddingSaveError == null,
                  onSave: () => _save(savedNeed),
                  currentRouteName: NeedRoute.name,
                  scaffold: child!,
                );
              },
              child: ScaffoldCustom.scrollable(
                pageTitle: "${localizedText(context).need(1)} ${localizedText(context).details}",
                appBar: AppBar(
                  leading: const AppBarBackButton(),
                  title: Text("${localizedText(context).need(1)} ${localizedText(context).details}"),
                  actions: [
                    if (savedNeed != null)
                      IconButton(
                        tooltip: localizedText(context).delete,
                        icon: const Icon(AppIcons.delete),
                        onPressed: () {
                          showDialog(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: Text(localizedText(context).warning),
                              content: Text(localizedText(context).deleteWarning(savedNeed.nameFormatted)),
                              actions: [
                                TextButton(onPressed: () => AppRouter().maybePop(), child: Text(localizedText(context).cancel)),
                                FilledButton(onPressed: () => _delete(), child: Text(localizedText(context).delete)),
                              ],
                            ),
                          );
                        },
                      ),
                  ],
                ),
                floatingActionButton: ValueListenableBuilder(
                  valueListenable: forbidingSaveErrorNotifier,
                  builder: (context, forbidingSaveError, _) {
                    return FloatingButtonVisibility(
                      visible: forbidingSaveError == null,
                      child: FloatingActionButton.extended(
                        enableFeedback: !saving,
                        onPressed: saving ? null : () => _save(savedNeed).then((_) => AppRouter().maybePopOnNextFrame()),
                        tooltip: localizedText(context).saveTheFem(localizedText(context).need(1).toLowerCase()),
                        label: Row(
                          children: [
                            const Icon(AppIcons.save),
                            Text("  ${localizedText(context).save} "),
                          ], // Spaces for proper positioning of icon-text inside the button
                        ),
                      ),
                    );
                  },
                ),
                bodyBuilder: (BuildContext context, ScrollController scrollController) {
                  return SingleChildScrollView(
                    controller: scrollController,
                    child: SmartPaddingCenterColumn(
                      child: Column(
                        children: [
                          const Gap.vertical(),
                          DataWidget.inCard(
                            title: null,
                            editor: TextFormFieldCustom(
                              initialValue: savedNeed?.name,
                              onUpdate: (text) {
                                name = text;
                                setForbidingSaveErrorsFor(savedNeed);
                              },
                              label: localizedText(context).name,
                            ),
                          ),
                          const Gap.vertical(),
                          const Gap.vertical(),
                          ValueListenableBuilder(
                            valueListenable: forbidingSaveErrorNotifier,
                            builder: (context, forbidingSaveError, _) {
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  if (forbidingSaveError != null)
                                    Text(
                                      forbidingSaveError,
                                      style: ThemeCustom.textTheme(context).bodySmall?.copyWith(color: ThemeCustom.colorScheme(context).error),
                                    ),
                                  if (forbidingSaveError != null) const Gap.vertical(),
                                  FilledButton(
                                    onPressed: saving || forbidingSaveError != null
                                        ? null
                                        : () => _save(savedNeed).then((_) => AppRouter().maybePopOnNextFrame()),
                                    child: Text(localizedText(context).saveTheFem(localizedText(context).need(1).toLowerCase())),
                                  ),
                                ],
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            );
          },
        );
      },
    );
  }

  // ----------------------------------- //
  // -------------- LOGIC -------------- //
  // ----------------------------------- //

  NeedFS _getUpdated(NeedFS savedNeed) => savedNeed.copyWith(name: name ?? savedNeed.name);

  bool _hasModifications(NeedFS? savedNeed) => savedNeed != null && savedNeed != _getUpdated(savedNeed);

  /// Saves the need with the modifications to the database
  Future<void> _save(NeedFS? savedNeed) async {
    if (savedNeed == null) {
      Debug.logError("Trying to update a need that is null, this probably means that no check for allowed saving was done");
      return;
    }

    Debug.logWarningIf(
      setForbidingSaveErrorsFor(savedNeed) != null,
      "Trying to save a need not allowed to be saved because of: ${forbidingSaveErrorNotifier.value}",
    );

    savingNotifier.value = true;

    NeedFS newNeed = _getUpdated(savedNeed);
    await NeedRepository().set(objects: {newNeed});

    // No need to set the savingNotifier to false, since the page will be popped. Setting it to false makes the "SaveBeforeExitWarning" to be shown
    // savingNotifier.value = false;
  }

  void _delete() {
    NeedRepository().deleteHard(documentIds: {widget.needId});
    AppRouter().replaceAll([const HubRoute()]);
  }

  // Add this method to validate fields
  String? setForbidingSaveErrorsFor(NeedFS? savedNeed) {
    String? invalidationErrors;

    if (savedNeed == null) invalidationErrors ??= localizedText(context).loading(localizedText(context).need(1));
    if (!_hasModifications(savedNeed)) invalidationErrors ??= localizedText(context).nothingToSave;
    invalidationErrors ??= _getUpdated(savedNeed!).getInvalidErrors(context);

    forbidingSaveErrorNotifier.value = invalidationErrors;
    return invalidationErrors;
  }
}
