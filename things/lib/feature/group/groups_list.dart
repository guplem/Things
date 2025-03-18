import "package:flutter/material.dart";
import "package:things/feature/group/data/group_repository.dart";
import "package:things/feature/group/group_preview.dart";
import "package:things/feature/group/data/group_fs.dart";

class GroupsList extends StatefulWidget {
  const GroupsList(this.scrollController, {super.key});

  final ScrollController? scrollController;

  @override
  State<GroupsList> createState() => _GroupsListState();
}

class _GroupsListState extends State<GroupsList> {
  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = widget.scrollController ?? ScrollController();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Set<ValueNotifier<GroupFS>>>(
      valueListenable: GroupRepository().getAllLoaded,
      builder: (BuildContext context, groups, child) {
        final List<String> groupsList = groups.map((notifier) => notifier.value.id ?? "").toList();

        return ListView.builder(
          itemCount: groupsList.length,
          controller: _scrollController,
          itemBuilder: (context, index) {
            final groupId = groupsList[index];
            return GroupPreview(groupId: groupId);
          },
        );
      },
    );
  }
}
