import "dart:core";

import "package:json_annotation/json_annotation.dart";

const String english = "en";
const String catalan = "ca";
const String galician = "gl";
const String basque = "eu";
const String spanish = "es";

enum TimePeriod {
  @JsonValue(0)
  minute,
  @JsonValue(1)
  hour,
  @JsonValue(2)
  day,
  @JsonValue(3)
  week,
  @JsonValue(4)
  month,
  @JsonValue(5)
  year,
  @JsonValue(-1)
  total,
  @JsonValue(-2)
  anyTime,
}
