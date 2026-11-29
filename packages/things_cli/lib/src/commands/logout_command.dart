import "package:things_cli/src/commands/things_command.dart";

class LogoutCommand extends ThingsCommand {
  LogoutCommand(super.context, {required super.jsonMode});

  @override
  String get name => "logout";

  // Never loads the person's Things, so it needs no zone. Logout reads no Thing.
  @override
  bool get needsTimeZone => false;

  @override
  String get description => "Delete the stored login from this computer.";

  @override
  Future<CommandOutput> execute() async {
    final bool wasLoggedIn = credentialsStore.delete();
    return CommandOutput(
      json: <String, Object?>{"loggedOut": true, "wasLoggedIn": wasLoggedIn},
      text: wasLoggedIn ? "Logged out." : "You were not logged in.",
    );
  }
}
