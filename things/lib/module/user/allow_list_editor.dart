import "package:flutter/material.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/module/user/data/user_repository.dart";
import "package:things/theme/app_icons.dart";
import "package:things/theme/theme_custom.dart";

/// Edits the allow-list of the logged user: the emails of the people who may add the logged user to their groups.
class AllowListEditor extends StatefulWidget {
  const AllowListEditor({super.key});

  @override
  State<AllowListEditor> createState() => _AllowListEditorState();
}

class _AllowListEditorState extends State<AllowListEditor> {
  final TextEditingController _emailController = TextEditingController();
  final ValueNotifier<String?> _error = ValueNotifier<String?>(null);
  late final Stream<Set<String>> _allowList = UserRepository().allowListStream();

  @override
  void dispose() {
    _emailController.dispose();
    _error.dispose();
    super.dispose();
  }

  Future<void> _add(BuildContext context) async {
    final String invalidEmail = localizedText(context).invalidEmail;
    final bool added = await UserRepository().addToAllowList(_emailController.text);
    _error.value = added ? null : invalidEmail;
    if (added) _emailController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(localizedText(context).allowListTitle, style: ThemeCustom.textTheme(context).bodyMedium),
        Text(localizedText(context).allowListDescription, style: ThemeCustom.textTheme(context).bodySmall),
        const Gap.vertical(),
        ValueListenableBuilder<String?>(
          valueListenable: _error,
          builder: (BuildContext context, String? error, Widget? _) {
            return TextField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(
                labelText: localizedText(context).email,
                errorText: error,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(ThemeCustom.borderRadiusStandardValue)),
                contentPadding: const EdgeInsets.symmetric(vertical: 10.0, horizontal: 12.0),
                suffixIcon: IconButton(icon: const Icon(AppIcons.add), tooltip: localizedText(context).add, onPressed: () => _add(context)),
              ),
              onSubmitted: (_) => _add(context),
            );
          },
        ),
        const Gap.vertical(),
        StreamBuilder<Set<String>>(
          stream: _allowList,
          builder: (BuildContext context, AsyncSnapshot<Set<String>> snapshot) {
            final List<String> emails = (snapshot.data ?? <String>{}).toList()..sort();
            return Wrap(
              spacing: ThemeCustom.spaceHorizontal,
              runSpacing: ThemeCustom.spaceVertical,
              children: emails
                  .map(
                    (String email) => InputChip(
                      label: Text(email),
                      onDeleted: () => UserRepository().removeFromAllowList(email),
                      deleteButtonTooltipMessage: localizedText(context).remove,
                    ),
                  )
                  .toList(),
            );
          },
        ),
      ],
    );
  }
}
