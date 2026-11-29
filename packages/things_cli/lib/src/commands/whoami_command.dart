import "package:things_cli/src/commands/things_command.dart";
import "package:things_cli/src/config/credentials.dart";

class WhoamiCommand extends ThingsCommand {
  WhoamiCommand(super.context, {required super.jsonMode});

  @override
  String get name => "whoami";

  @override
  String get description => "Show the account and the instance of the stored login. It does not contact the server.";

  @override
  Future<CommandOutput> execute() async {
    final Credentials credentials = session.credentials;
    final DateTime now = context.now();
    return CommandOutput(
      json: <String, Object?>{...identityJson(credentials), ...timeZoneJson(now)},
      text: [
        "${credentials.email} (${credentials.uid})",
        "Project: ${credentials.projectId}",
        if (credentials.instanceUrl != null) "Instance: ${credentials.instanceUrl}",
        "Time zone: ${now.timeZoneName} (UTC${now.timeZoneOffset.isNegative ? "-" : "+"}${minutesText(now.timeZoneOffset.inMinutes.abs())})",
      ].join("\n"),
    );
  }
}

String minutesText(int minutes) => "${(minutes ~/ 60).toString().padLeft(2, "0")}:${(minutes % 60).toString().padLeft(2, "0")}";
