import "package:flutter/material.dart";
import "package:things/global/widgets/data_widget.dart";
import "package:things/feature/dependency/data/dependency.dart";
import "package:things/feature/dependency/dependency_preview.dart";
import "package:things/feature/thing/data/thing_reference.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/feature/thing/things_selector.dart";
import "package:things/flutter_essentials/library.dart";

class DependenciesRequiredEditor extends DataWidget<Set<Dependency>?, Set<Dependency>> {
  const DependenciesRequiredEditor({
    required this.thingId,
    required this.groupId,
    required super.onUpdate,
    required super.initialValue,
    super.key,
  });

  final String? thingId, groupId;

  @override
  State<DependenciesRequiredEditor> createState() => _DependenciesAreaState();
}

class _DependenciesAreaState extends State<DependenciesRequiredEditor> {
  Set<Dependency>? dependencies;
  bool _hasUserEdited = false;

  @override
  void initState() {
    super.initState();
    dependencies = widget.initialValue != null ? Set<Dependency>.from(widget.initialValue!) : null;
  }

  @override
  void didUpdateWidget(covariant DependenciesRequiredEditor oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Only update if user hasn't edited and the initial value changed
    if (!_hasUserEdited && oldWidget.initialValue != widget.initialValue) {
      dependencies = widget.initialValue != null ? Set<Dependency>.from(widget.initialValue!) : null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        TextButton.icon(
          label: Text(
            localizedText(context).addRequirement,
            softWrap: true,
          ),
          onPressed: dependencies == null || widget.thingId == null || widget.groupId == null
              ? null
              : () => DataWidget.inPopup(
                    context,
                    title: localizedText(context).selectSomething(localizedText(context).thing(2)),
                    editor: ThingsSelector(
                      thingIdsToExcludeFromResults: {widget.thingId!},
                      initialValue: dependencies!.map((e) => e.thingReference).toSet(),
                      onUpdate: (selectedThings) {
                        Set<Dependency> newDependencies = selectedThings.map((ThingRef thing) {
                          return Dependency(
                            thingId: thing.thingId,
                            groupId: thing.groupId,
                            completionCriteria: FinishedStatus.temporallyFinished,
                          );
                        }).toSet();
                        setState(() {
                          dependencies = newDependencies;
                          _hasUserEdited = true;
                          widget.onUpdate(newDependencies);
                        });
                      },
                    ),
                  ),
          icon: const Icon(Icons.add_circle_rounded),
        ),
        if (!(dependencies != null && widget.thingId != null && widget.groupId != null))
          ShimmerEffect.lines(
            enabled: true,
            lines: 1,
            linesHeight: 50,
            randomWidth: false,
            fullyRoundedBorder: false,
          ),
        if (dependencies != null && widget.thingId != null && widget.groupId != null)
          ...(dependencies ?? {}).map((Dependency dependency) {
            return DependencyPreview(
              thingToDisplay: dependency.thingReference,
              completionCriteria: dependency.completionCriteria,
              onDelete: () {
                setState(() {
                  dependencies = dependencies!.where((element) => element != dependency).toSet();
                  _hasUserEdited = true;
                  widget.onUpdate(dependencies!);
                });
              },
              onChangeCompletionCriteria: (FinishedStatus newStatus) {
                Dependency newDependency = dependency.copyWith(completionCriteria: newStatus);
                dependencies = dependencies!.map((element) => element == dependency ? newDependency : element).toSet();
                _hasUserEdited = true;
                widget.onUpdate(dependencies!);
              },
            );
          }),
      ],
    );
  }
}
