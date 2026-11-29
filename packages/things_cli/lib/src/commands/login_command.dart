import "package:things_cli/src/auth/firebase_auth_client.dart";
import "package:things_cli/src/cli_exception.dart";
import "package:things_cli/src/commands/things_command.dart";
import "package:things_cli/src/config/credentials.dart";

class LoginCommand extends ThingsCommand {
  LoginCommand(super.context, {required super.jsonMode}) {
    argParser
      ..addOption("instance", valueHelp: "URL", help: "The web address of the Things instance, for example https://things.example.com.")
      ..addOption("project-id", help: "The Firebase project id. Use it with --api-key when the site does not serve /__/firebase/init.json.")
      ..addOption("api-key", help: "The Firebase web API key of the instance. Use it with --project-id.")
      ..addOption("email", help: "The email of your account. Without it, the CLI asks for it.")
      ..addFlag("password-stdin", negatable: false, help: "Read the password from stdin instead of asking for it.");
  }

  @override
  String get name => "login";

  // Never loads the person's Things, so it needs no zone. Login reads no Thing.
  @override
  bool get needsTimeZone => false;

  @override
  String get description =>
      "Log in with your email and password. The CLI keeps a login token, never the password.\n"
      "The first time, pass --instance with the web address of your Things site.";

  @override
  Future<CommandOutput> execute() async {
    final Credentials? previous = _previousCredentials();
    final _Instance instance = await _resolveInstance(previous);
    final bool passwordFromStdin = argResults!.flag("password-stdin");
    final String email = _readEmail(passwordFromStdin: passwordFromStdin);
    final String password = await _readPassword(passwordFromStdin: passwordFromStdin);

    final SignInResult signIn = await authClient.signInWithPassword(apiKey: instance.apiKey, email: email, password: password);
    final Credentials credentials = Credentials(
      instanceUrl: instance.url,
      projectId: instance.projectId,
      apiKey: instance.apiKey,
      uid: signIn.uid,
      email: signIn.email,
      refreshToken: signIn.refreshToken,
      idToken: signIn.idToken,
      idTokenExpiresAt: signIn.idTokenExpiresAt,
    );
    credentialsStore.save(credentials);
    return CommandOutput(
      json: identityJson(credentials),
      text: "Logged in as ${credentials.email} on ${credentials.instanceUrl ?? credentials.projectId}.",
    );
  }

  // A damaged file must not block a new login, which replaces it.
  Credentials? _previousCredentials() {
    try {
      return credentialsStore.load();
    } on CliException {
      return null;
    }
  }

  Future<_Instance> _resolveInstance(Credentials? previous) async {
    final String? projectId = argResults!.option("project-id");
    final String? apiKey = argResults!.option("api-key");
    final String? instanceOption = argResults!.option("instance");
    if ((projectId == null) != (apiKey == null)) {
      throw const CliException(ErrorCode.usage, "Pass --project-id and --api-key together.", exitCode: 64);
    }

    final String? url = instanceOption == null ? null : _parseInstanceUrl(instanceOption).origin;
    if (projectId != null && apiKey != null) return _Instance(url: url, projectId: projectId, apiKey: apiKey);
    if (url != null) {
      final InstanceConfig config = await authClient.fetchInstanceConfig(Uri.parse(url));
      return _Instance(url: url, projectId: config.projectId, apiKey: config.apiKey);
    }
    if (previous != null) return _Instance(url: previous.instanceUrl, projectId: previous.projectId, apiKey: previous.apiKey);
    throw const CliException(
      ErrorCode.usage,
      "Pass --instance with the web address of your Things site, or --project-id and --api-key.",
      exitCode: 64,
    );
  }

  Uri _parseInstanceUrl(String raw) {
    final Uri? uri = Uri.tryParse(raw.contains("://") ? raw : "https://$raw");
    if (uri == null || (uri.scheme != "https" && uri.scheme != "http") || uri.host.isEmpty) {
      throw const CliException(ErrorCode.usage, "--instance must be a web address, for example https://things.example.com.", exitCode: 64);
    }
    // The fetched config decides which Firebase project receives the password, so a network attacker must not be able to change it.
    // Plain http stays allowed for a local emulator only.
    if (uri.scheme == "http" && uri.host != "localhost" && uri.host != "127.0.0.1") {
      throw const CliException(
        ErrorCode.usage,
        "--instance must use https: the config that it serves decides where your password goes. Plain http works only for localhost.",
        exitCode: 64,
      );
    }
    return uri;
  }

  String _readEmail({required bool passwordFromStdin}) {
    final String? option = argResults!.option("email");
    if (option != null && option.isNotEmpty) return option;
    // With --password-stdin, stdin carries the password, so it cannot also answer a question.
    if (passwordFromStdin || !context.terminal.hasTerminal) {
      throw const CliException(ErrorCode.emailRequired, "Pass --email.");
    }
    final String email = context.terminal.prompt("Email: ")?.trim() ?? "";
    if (email.isEmpty) throw const CliException(ErrorCode.emailRequired, "An email is required.");
    return email;
  }

  Future<String> _readPassword({required bool passwordFromStdin}) async {
    String? password;
    if (passwordFromStdin) {
      // Remove only the line break that `echo` or a here-string adds. Other whitespace can be part of the password.
      password = (await context.terminal.readAllStdin()).replaceFirst(RegExp(r"\r?\n$"), "");
    } else if (context.terminal.hasTerminal) {
      password = context.terminal.prompt("Password: ", hidden: true);
    } else {
      throw const CliException(ErrorCode.passwordRequired, "There is no terminal to ask for the password. Use --password-stdin.");
    }
    if (password == null || password.isEmpty) throw const CliException(ErrorCode.passwordRequired, "A password is required.");
    return password;
  }
}

class _Instance {
  const _Instance({required this.url, required this.projectId, required this.apiKey});

  final String? url;
  final String projectId;
  final String apiKey;
}
