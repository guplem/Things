import "package:things_cli/src/commands/things_command.dart";
import "package:things_cli/src/config/credentials.dart";
import "package:things_cli/src/time/run_zone.dart";

class WhoamiCommand extends ThingsCommand {
  WhoamiCommand(super.context, {required super.jsonMode});

  @override
  String get name => "whoami";

  // Never loads the person's Things, so it needs no zone. whoami reads no Thing; it shows the zone of --tz when there is one.
  @override
  bool get needsTimeZone => false;

  @override
  String get description => "Show the account and the instance of the stored login. It does not contact the server.";

  @override
  Future<CommandOutput> execute() async {
    final Credentials credentials = session.credentials;
    final DateTime now = context.now();
    // whoami works with no zone: it is how a person checks which zone the other commands would use.
    final RunZone? runZone = optionalZone;
    final int? offset = runZone?.utcOffsetMinutesAt(now);
    return CommandOutput(
      json: <String, Object?>{...identityJson(credentials), ...timeZoneJson(runZone, now)},
      text: [
        "${credentials.email} (${credentials.uid})",
        "Project: ${credentials.projectId}",
        if (credentials.instanceUrl != null) "Instance: ${credentials.instanceUrl}",
        runZone == null
            ? "Time zone: no time zone set. Pass --tz <zone>, for example --tz Europe/Madrid."
            : "Time zone: ${runZone.name} (UTC${offset!.isNegative ? "-" : "+"}${minutesText(offset.abs())})",
      ].join("\n"),
    );
  }
}

String minutesText(int minutes) => "${(minutes ~/ 60).toString().padLeft(2, "0")}:${(minutes % 60).toString().padLeft(2, "0")}";
