/// A step of the build failed. The message says which and why.
class BuildException implements Exception {
  BuildException(this.message);

  final String message;

  @override
  String toString() => message;
}
