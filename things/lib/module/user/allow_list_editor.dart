import "package:flutter/material.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/module/user/data/user_repository.dart";
import "package:things/module/user/verify_email_notice.dart";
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
  // firestore.rules accept an entry only from a verified email, because the entry shows that email to the allowed person.
  late final Future<bool> _emailVerified = UserRepository().loggedUserEmailIsVerified().catchError((Object _) => false);

  @override
  void dispose() {
    _emailController.dispose();
    _error.dispose();
    super.dispose();
  }

  Future<void> _add(BuildContext context) async {
    final String invalidEmail = localizedText(context).invalidEmail;
    final String saveFailed = localizedText(context).couldNotSaveChange;
    String? error;
    try {
      error = await UserRepository().addToAllowList(_emailController.text) ? null : invalidEmail;
    } catch (e) {
      Debug.logError("Failed to add an email to the allow-list: $e");
      error = saveFailed;
    }
    if (!mounted) return;
    _error.value = error;
    if (error == null) _emailController.clear();
  }

  Future<void> _remove(BuildContext context, String email) async {
    final String saveFailed = localizedText(context).couldNotSaveChange;
    try {
      await UserRepository().removeFromAllowList(email);
    } catch (e) {
      Debug.logError("Failed to remove an email from the allow-list: $e");
      if (mounted) _error.value = saveFailed;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(localizedText(context).allowListTitle, style: ThemeCustom.textTheme(context).bodyMedium),
        Text(localizedText(context).allowListDescription, style: ThemeCustom.textTheme(context).bodySmall),
        const Gap.vertical(),
        FutureBuilder<bool>(
          future: _emailVerified,
          builder: (BuildContext context, AsyncSnapshot<bool> snapshot) {
            if (!snapshot.hasData) return const SizedBox.shrink();
            if (!snapshot.data!) return VerifyEmailNotice(message: localizedText(context).verifyEmailToEditAllowList);
            return ValueListenableBuilder<String?>(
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
                      onDeleted: () => _remove(context, email),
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
