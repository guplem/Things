import "package:flutter/material.dart";
import "package:things/feature/search/section/model/search_filter.dart";
import "package:things/flutter_essentials/library.dart";

class FilterCard extends StatelessWidget {
  const FilterCard({super.key, required this.filter, this.onTap});

  final ValueNotifier<SearchFilter> filter;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<SearchFilter>(
      valueListenable: filter,
      builder: (BuildContext context, SearchFilter section, Widget? child) {
        return FilterChip(
          selected: section.enabled,
          onSelected: onTap != null ? (bool value) => onTap!() : null,
          label: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              section.nameBuildFunction(context),
              Gap.horizontal(),
              Text("(${section.displayedNumber})", style: Theme.of(context).textTheme.labelMedium),
            ],
          ),
        );
      },
    );
  }
}
