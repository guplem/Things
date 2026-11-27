import "package:flutter/material.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/module/user/data/user_repository.dart";

/// Explains why a verified email is needed and offers to send the verification email of Firebase Auth.
class VerifyEmailNotice extends StatelessWidget {
  final String message;

  const VerifyEmailNotice({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16.0),
      child: Column(
        children: [
          Text(message, textAlign: TextAlign.center),
          const Gap.vertical(),
          FilledButton.tonal(
            onPressed: () async {
              bool sent = true;
              try {
                await UserRepository().sendEmailVerification();
              } catch (error) {
                // For example "too-many-requests" when the person taps again too soon.
                Debug.logError("Failed to send the verification email: $error");
                sent = false;
              }
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(sent ? localizedText(context).verificationEmailSent : localizedText(context).couldNotSendVerificationEmail),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            child: Text(localizedText(context).sendVerificationEmail),
          ),
        ],
      ),
    );
  }
}
