import "package:flutter/material.dart";
import "package:things/feature/search/section/model/search_filter.dart";
import "package:things/flutter_essentials/library.dart";

class FilterToggle extends StatelessWidget {
  const FilterToggle({super.key, required this.filter, this.onTap});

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
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              section.nameBuildFunction(context),
              // Flexible required to avoid weird overflow
              Flexible(
                flex: 100,
                child: Gap.horizontal(),
              ),
              Text(
                "(${section.displayedNumber})",
                style: Theme.of(context).textTheme.labelMedium,
              ),
              // Flexible required to avoid weird overflow
              Flexible(
                flex: 1,
                child: Gap.horizontal(),
              ),
            ],
          ),
        );
      },
    );
  }
}
