import "dart:math";

extension IterableExtensions<E> on Iterable<E> {
  /// Returns the first element matching [test], or null if none found.
  E? firstWhereOrNull(bool Function(E) test) {
    for (E element in this) {
      if (test(element)) return element;
    }
    return null;
  }

  /// Returns the first element or null if empty.
  E? get firstOrNull {
    for (E element in this) {
      return element;
    }
    return null;
  }

  /// Returns the last element or null if empty.
  E? get lastOrNull {
    if (isNotEmpty) {
      return elementAt(length - 1);
    }
    return null;
  }

  /// Returns a random element from the iterable.
  ///
  /// Throws [StateError] if the iterable is empty.
  E get randomElement {
    return elementAt(Random().nextInt(length));
  }

  /// Returns a random element or null if the iterable is empty.
  E? get randomElementOrNull {
    if (isEmpty) return null;
    return elementAt(Random().nextInt(length));
  }

  /// Returns true if all elements satisfy [test].
  ///
  /// Returns true for empty iterables.
  bool all(bool Function(E) test) {
    for (E element in this) {
      if (!test(element)) return false;
    }
    return true;
  }

  /// Returns true if any element in [other] is contained in this iterable.
  bool containsAny(Iterable<E> other) {
    for (E element in other) {
      if (contains(element)) return true;
    }
    return false;
  }

  /// Returns the count of elements matching [test].
  int count(bool Function(E) test) {
    return where(test).length;
  }

  /// Returns the element at [index] or null if out of bounds.
  E? elementAtOrNull(int index) {
    if (index < 0 || index >= length) return null;
    try {
      return elementAt(index);
    } catch (_) {
      return null;
    }
  }

  /// Returns the index of the first element matching [test], or null if not found.
  int? indexWhereOrNull(bool Function(E element) test) {
    int index = 0;
    for (E element in this) {
      if (test(element)) return index;
      index++;
    }
    return null;
  }

  /// Joins up to [quantity] elements with [separator].
  ///
  /// Example:
  /// ```dart
  /// ["a", "b", "c", "d"].joinElements(2, "-")  // Returns "a-b"
  /// ```
  String joinElements(int quantity, [String separator = ""]) {
    return take(quantity).join(separator);
  }

  /// Returns a prettified JSON-like string representation.
  String get jsonPrettified => "[\n${map((E e) => "  $e").join(",\n")}\n]";
}

extension NullableIterableExtensions<E> on Iterable<E?> {
  /// Filters out null values and returns an iterable of non-null elements.
  Iterable<E> whereNotNull() {
    return where((E? e) => e != null).map((E? e) => e!);
  }
}
