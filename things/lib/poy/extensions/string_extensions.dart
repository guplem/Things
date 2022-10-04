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

  String? capitalize() {
    if (this == null) { return null; }
    return "${this![0].toUpperCase()}${this!.substring(1).toLowerCase()}";
  }

  bool isNullOrEmpty() {
    return this == null || this!.isEmpty || this == "";
  }

}