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

  @override
  void initState() {
    super.initState();
    dependencies = widget.initialValue;
  }

  @override
  void didUpdateWidget(covariant DependenciesRequiredEditor oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.initialValue != widget.initialValue) {
      dependencies = widget.initialValue;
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
                            completionCriteria: // TODO: Allow user to select this
                                FinishedStatus.fullyFinished,
                          );
                        }).toSet();
                        setState(() {
                          dependencies = newDependencies;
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
              onDelete: () {
                dependencies = dependencies!.where((element) => element != dependency).toSet();
                widget.onUpdate(dependencies!);
              },
            );
          }),
      ],
    );
  }
}
