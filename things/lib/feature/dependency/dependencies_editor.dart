import "package:flutter/material.dart";
import "package:things/custom_widgets/data_widget.dart";
import "package:things/feature/dependency/dependency_preview.dart";
import "package:things/feature/dependency/model/dependency_fs.dart";
import "package:things/feature/thing/model/thing_fs.dart";
import "package:things/feature/thing/model/thing_reference.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/feature/thing/things_selector.dart";
import "package:things/flutter_essentials/library.dart";

class DependenciesEditor extends DataWidget {
  const DependenciesEditor(
      {required List<DependencyFS>? initialValue, required this.manages, required this.thingId, required this.groupId, required Function(List<DependencyFS> selected) onUpdate, Key? key})
      : super(key: key, onUpdate: onUpdate, initialValue: initialValue);

  final String? thingId, groupId;
  final DependencyManagement manages;

  @override
  State<DependenciesEditor> createState() => _DependenciesAreaState();
}

class _DependenciesAreaState extends State<DependenciesEditor> {
  List<DependencyFS>? dependencies;

  @override
  void initState() {
    super.initState();
    dependencies = widget.initialValue;
  }

  @override
  void didUpdateWidget(covariant DependenciesEditor oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.initialValue != widget.initialValue) {
      dependencies = widget.initialValue;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(children: [
          Text(widget.manages == DependencyManagement.required ? localizedText(context).addRequirement : localizedText(context).setAsDependency),
          IconButton(
            onPressed: dependencies == null || widget.thingId == null || widget.groupId == null
                ? null
                : () => DataWidget.inPopup(
                      context,
                      title: localizedText(context).selectSomething(localizedText(context).thing(2)),
                      editor: ThingsSelector(
                        groupOfSearch: widget.groupId!,
                        excludeFromResults: {widget.thingId!},
                        initialValue: dependencies!.map((e) => e.required).toSet(),
                        onUpdate: (Set<ThingFS> selectedThings) {
                          List<DependencyFS> newDependencies = selectedThings
                              .map((ThingFS e) => DependencyFS(
                                    dependent: ThingReference(
                                      thingId: widget.manages == DependencyManagement.dependents ? e.id! : widget.thingId!,
                                      groupId: widget.manages == DependencyManagement.dependents ? e.groupId : widget.groupId!,
                                    ),
                                    required: ThingReference(
                                      thingId: widget.manages == DependencyManagement.dependents ? widget.thingId! : e.id!,
                                      groupId: widget.manages == DependencyManagement.dependents ? widget.groupId! : e.groupId,
                                    ),
                                  ))
                              .toList();
                          setState(() {
                            dependencies = newDependencies;
                            widget.onUpdate(newDependencies);
                          });
                        },
                      ),
                    ),
            icon: const Icon(Icons.add_rounded),
          )
        ]),
        if (!(dependencies != null && widget.thingId != null && widget.groupId != null))
          ShimmerEffect.lines(
            enabled: true,
            lines: 1,
            linesHeight: 50,
            randomWidth: false,
            fullyRoundedBorder: false,
          ),
        if (dependencies != null && widget.thingId != null && widget.groupId != null)
          ...(dependencies ?? []).map((DependencyFS dependency) {
            return DependencyPreview(
              thingToDisplay: widget.manages == DependencyManagement.dependents ? dependency.dependent : dependency.required,
              onDelete: () {
                dependencies = dependencies!.where((element) => element != dependency).toList();
                widget.onUpdate(dependencies);
              },
            );
          }).toList(),
      ],
    );
  }
}
