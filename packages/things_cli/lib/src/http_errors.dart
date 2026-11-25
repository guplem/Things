import "dart:convert";

import "package:http/http.dart" as http;
import "package:things_cli/src/cli_exception.dart";

/// Runs [request] and turns a connection failure into a [CliException] with the code `network`.
///
/// The message names only [service]: the text of an [http.ClientException] contains the request URL.
Future<http.Response> sendOrNetworkError(String service, Future<http.Response> Function() request) async {
  try {
    return await request();
  } on http.ClientException {
    throw CliException(ErrorCode.network, "Cannot reach $service. Check the network connection and try again.");
  }
}

/// Returns the `error` object of a Google API error body, or an empty map if the body has none.
Map<String, Object?> googleApiError(http.Response response) {
  try {
    final Object? body = jsonDecode(response.body);
    if (body is Map<String, Object?> && body["error"] is Map<String, Object?>) return body["error"]! as Map<String, Object?>;
  } on FormatException {
    // A body that is not JSON carries no error details.
  }
  return <String, Object?>{};
}
