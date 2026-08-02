import 'dart:io'; void main() { var f = File('pubspec.yaml'); var c = f.readAsBytesSync(); var o = c.where((b) => b != 0).toList(); f.writeAsBytesSync(o); }
