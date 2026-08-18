import 'package:flutter/foundation.dart';

class BarcodeUtils {
  /// Chuẩn hóa barcode, đặc biệt xử lý prefix `]C1` (GS1-128) do một số
  /// Android scanner tự động thêm vào, để kết quả đồng nhất với iOS.
  static String normalizeBarcode(String? value) {
    if (value == null) return '';

    var code = value.trim();

    if (kDebugMode) {
      debugPrint('Barcode rawValue: "$value"');
      debugPrint('Barcode raw length: ${value.length}');
      debugPrint('Barcode raw codeUnits: ${value.codeUnits}');
      
      if (code.codeUnits.contains(29)) {
        debugPrint('Barcode contains ASCII 29 (Group Separator).');
      }
    }

    if (code.startsWith(']C1')) {
      code = code.substring(3);
    }

    if (kDebugMode) {
      debugPrint('Barcode normalized: "$code"');
      debugPrint('Barcode normalized length: ${code.length}');
    }

    return code;
  }
}
