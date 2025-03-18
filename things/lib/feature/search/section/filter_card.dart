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
          return CustomCard(
            elevation: section.enabled ? 2 : 0,
            color: null,
            onTap: onTap,
            child: Column(
              children: [
                Text(section.name(context)),
                Text(section.displayedNumber.toString()),
              ],
            ),
          );
        });
  }
}
