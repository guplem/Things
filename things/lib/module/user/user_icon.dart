import "package:flutter/material.dart";
import "package:things/module/auth/logged_user_service.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/module/user/data/user_fs.dart";
import "package:things/module/user/data/user_repository.dart";
import "package:things/theme/app_icons.dart";
import "package:things/theme/theme_custom.dart";

class UserIcon extends StatelessWidget {
  final UserFS user;
  final Function? onPressed;
  final bool showTooltip;

  const UserIcon({super.key, required this.user, this.onPressed, this.showTooltip = true});

  @override
  Widget build(BuildContext context) {
    bool isLoggedUser = (user.id == LoggedUserService().userNotifier.value!.id);
    return MouseRegion(
      cursor: onPressed == null
          ? SystemMouseCursors.basic
          : SystemMouseCursors.click, // To disable clicking on the widget with the same effect as if the widget underneath was clicked
      child: GestureDetector(
        onTap: onPressed == null
            ? () {}
            : () => onPressed!(), // To disable clicking on the widget with the same effect as if the widget underneath was clicked
        child: Tooltip(
          message: !showTooltip
              ? ""
              : user.displayName ?? (UserRepository().hasNoPublicProfile(user.id) ? localizedText(context).memberWithoutProfile : ""),
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              border: Border.all(color: !isLoggedUser ? Color(user.colorSelected) : ThemeCustom.colorScheme(context).primary, width: 2.5),
            ),
            child: CircleAvatar(
              backgroundColor: user.photoURL != null
                  ? ThemeCustom.colorScheme(context).surfaceContainerHighest
                  : ThemeCustom.colorScheme(context).primary,
              backgroundImage: user.photoURL == null ? null : Image.network(user.photoURL!, fit: BoxFit.fill).image,
              child: user.photoURL == null ? Icon(AppIcons.user, color: ThemeCustom.colorScheme(context).onPrimary) : const SizedBox.shrink(),
            ),
          ),
        ),
      ),
    );
  }
}
