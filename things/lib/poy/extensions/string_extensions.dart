// extension StringExtensions on String {
//
//     String capitalize() {
//       return "${this[0].toUpperCase()}${this.substring(1).toLowerCase()}";
//     }
//
//     bool isNullOrEmpty() {
//       return this == null || this.isEmpty || this == "";
//     }
//
// }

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

  bool get isNullOrEmpty {
    return this == null || this!.isEmpty || this == "";
  }
}