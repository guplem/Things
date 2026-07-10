import "package:flutter_test/flutter_test.dart";
// Import the extension file directly, not the flutter_essentials barrel: this is
// a pure-Dart date test and must not pull in widget code.
import "package:things/flutter_essentials/utils/extensions/datetime.dart";

void main() {
  // 2024-01-01 is a Monday, so the week of Wednesday 2024-01-03 runs from
  // Monday 2024-01-01 00:00:00.000000 to Sunday 2024-01-07 23:59:59.999999.
  group("isSameWeek", () {
    test("exact first moment of the week is inside the week", () {
      expect(DateTime(2024, 1, 3).isSameWeek(DateTime(2024, 1, 1)), isTrue);
    });

    test("last moment of the week is inside the week", () {
      expect(DateTime(2024, 1, 3).isSameWeek(DateTime(2024, 1, 7, 23, 59, 59, 999, 999)), isTrue);
    });

    test("mid-week date is inside the week", () {
      expect(DateTime(2024, 1, 3).isSameWeek(DateTime(2024, 1, 5, 12)), isTrue);
    });

    test("last moment of the previous week is outside the week", () {
      expect(DateTime(2024, 1, 3).isSameWeek(DateTime(2023, 12, 31, 23, 59, 59, 999, 999)), isFalse);
    });

    test("first moment of the next week is outside the week", () {
      expect(DateTime(2024, 1, 3).isSameWeek(DateTime(2024, 1, 8)), isFalse);
    });

    test("same instant is inside the week", () {
      expect(DateTime(2024, 1, 3, 10).isSameWeek(DateTime(2024, 1, 3, 10)), isTrue);
    });
  });
}
