import "package:flutter/material.dart";
import "package:things/feature/auth/logged_user_provider.dart";
import "package:things/feature/user/model/user_fs.dart";
import "package:things/theme/theme_custom.dart";

class UserIcon extends StatelessWidget {
  final UserFS user;
  final Function? onPressed;
  final bool showTooltip;

  const UserIcon({Key? key, required this.user, this.onPressed, this.showTooltip = true}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    bool isLoggedUser = (user.id == LoggedUserProvider.instance.user.id);
    return MouseRegion(
      cursor: onPressed == null ? SystemMouseCursors.basic : SystemMouseCursors.click, // To disable clicking on the widget with the same effect as if the widget underneath was clicked
      child: GestureDetector(
        onTap: onPressed == null ? () {} : () => onPressed!(), // To disable clicking on the widget with the same effect as if the widget underneath was clicked
        child: Tooltip(
          message: showTooltip ? user.displayName ?? "" : "",
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Theme.of(context).colorScheme.surfaceVariant,
              border: Border.all(
                color: !isLoggedUser ? Color(user.colorSelected) : ThemeCustom.colorScheme(context).primary,
                width: 2.5,
              ),
            ),
            child: CircleAvatar(
              backgroundColor: user.photoURL != null ? ThemeCustom.colorScheme(context).surfaceVariant : ThemeCustom.colorScheme(context).primary,
              backgroundImage: user.photoURL == null ? null : Image.network(user.photoURL!, fit: BoxFit.fill).image,
              child: user.photoURL == null ? Icon(Icons.person_rounded, color: ThemeCustom.colorScheme(context).onPrimary) : const SizedBox.shrink(),
            ),
          ),
        ),
      ),
    );
  }
}
