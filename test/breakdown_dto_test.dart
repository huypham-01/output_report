import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:output_report/data/models/breakdown_list_dto.dart';

void main() {
  const jsonString = '''
{
    "status": "success",
    "data": [
        {
            "uuid": "58066b1f-2683-40ba-8b1d-1013ae792c95",
            "machine_id": "VP04008",
            "equipment_uuid": "51522369-ab2f-4fd5-8e6d-888f2878f0c7",
            "shift": "day",
            "status": "on_wait",
            "description": "",
            "created_at": "2026-10-19 16:45:59",
            "updated_at": null,
            "issue_code": null,
            "issue_vi": null,
            "issue_cn": null,
            "issue_label": "",
            "issue_codes": null,
            "family": "Flexible",
            "category": "blister",
            "reported_by_name": "Huỳnh Gia Bảo",
            "reported_by_employee_id": "T00005036",
            "maintenance_uuid": null,
            "note": null,
            "fixed_at": null,
            "method_code": null,
            "method_vi": null,
            "method_cn": null,
            "method_label": "",
            "method_codes": null,
            "fixed_by_name": null,
            "fixed_by_employee_id": null,
            "reporter_id": "9d7eef64-5aea-47fe-b725-39f4ad1d5035",
            "fixer_id": null
        },
        {
            "uuid": "fd5260ec-c0c9-46f2-90e6-f0ab0b92c70c",
            "machine_id": "VT02059",
            "equipment_uuid": "58bba2a3-ebbe-467a-8007-fa5bdd6beb76",
            "shift": "day",
            "status": "fixed",
            "description": "",
            "created_at": "2026-10-19 16:44:37",
            "updated_at": "2026-10-19 16:59:26",
            "issue_code": "VT27",
            "issue_vi": "Đóng số",
            "issue_cn": "批号字模",
            "issue_label": "Đóng số / 批号字模",
            "issue_codes": "VT27",
            "family": "Arjun",
            "category": "tuft",
            "reported_by_name": "Đoàn Văn Khánh Duy",
            "reported_by_employee_id": "T00005262",
            "maintenance_uuid": "b3dd1d9e-1578-4e85-8516-4ebea3becdae",
            "note": "",
            "fixed_at": "2026-10-19 16:59:26",
            "method_code": "MT01",
            "method_vi": "Điều chỉnh tham số",
            "method_cn": "参数调整",
            "method_label": "Điều chỉnh tham số / 参数调整",
            "method_codes": "MT01",
            "fixed_by_name": "Nguyễn Thanh Nguyên",
            "fixed_by_employee_id": "V202600133",
            "reporter_id": "820b15b8-538b-4ed5-b972-a3799eed800a",
            "fixer_id": "d7b5d7f1-b0f1-434f-ba03-201514f4751c"
        }
    ],
    "total_items": 199,
    "total_pages": 20,
    "page": 1,
    "limit": 10
}
''';

  test('BreakdownListResponse parses backend payload correctly', () {
    final Map<String, dynamic> json = jsonDecode(jsonString);
    final response = BreakdownListResponse.fromJson(json);

    expect(response.success, isTrue);
    expect(response.total, equals(199));
    expect(response.totalPages, equals(20));
    expect(response.page, equals(1));
    expect(response.limit, equals(10));
    expect(response.data.length, equals(2));

    // Item 1: on_wait
    final item1 = response.data[0];
    expect(item1.machineId, equals('VP04008'));
    expect(item1.displayMachineName, equals('VP04008'));
    expect(item1.status, equals('on_wait'));
    expect(item1.isPending, isTrue);
    expect(item1.isRepaired, isFalse);
    expect(item1.family, equals('Flexible'));
    expect(item1.category, equals('blister'));
    expect(item1.displayReporter, equals('Huỳnh Gia Bảo (T00005036)'));

    // Item 2: fixed
    final item2 = response.data[1];
    expect(item2.machineId, equals('VT02059'));
    expect(item2.displayMachineName, equals('VT02059'));
    expect(item2.status, equals('fixed'));
    expect(item2.isPending, isFalse);
    expect(item2.isRepaired, isTrue);
    expect(item2.displayIssue, equals('Đóng số / 批号字模'));
    expect(item2.displayMethod, equals('Điều chỉnh tham số / 参数调整'));
    expect(item2.displayFixer, equals('Nguyễn Thanh Nguyên (V202600133)'));
  });
}
