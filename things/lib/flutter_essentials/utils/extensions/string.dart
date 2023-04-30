extension StringNullableExtensions on String? {
  String? capitalizeFirstLetter() {
    if (this == null) {
      return null;
    }
    return "${this![0].toUpperCase()}${this!.substring(1).toLowerCase()}";
  }

  String? trimAndSetNullIfEmpty() {
    String? result = this?.trim();
    if (result.isNullOrEmpty) return null;
    return result;
  }

  String getOnlyDigits() {
    return (this ?? "").replaceAll(RegExp(r'[^0-9]'), '');
  }

  int getOnlyDigitsAsInteger() {
    return int.parse(getOnlyDigits().trimAndSetNullIfEmpty() ?? "0");
  }

  bool get isNullOrEmpty {
    return this == null || this!.isEmpty || this == "";
  }

}