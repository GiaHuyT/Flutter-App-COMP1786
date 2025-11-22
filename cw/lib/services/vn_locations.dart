import 'dart:convert';
import 'package:http/http.dart' as http;

class Province {
  final int code;
  final String name;
  Province({required this.code, required this.name});
}

class District {
  final int code;
  final String name;
  District({required this.code, required this.name});
}

class Ward {
  final int code;
  final String name;
  Ward({required this.code, required this.name});
}

class VnLocationsService {
  static const base = 'https://provinces.open-api.vn/api';

  static Future<List<Province>> fetchProvinces() async {
    final resp = await http.get(Uri.parse('$base/p'));
    final list = jsonDecode(utf8.decode(resp.bodyBytes)) as List;
    return list.map((e) => Province(code: e['code'] as int, name: e['name'] as String)).toList();
  }

  static Future<List<District>> fetchDistricts(int provinceCode) async {
    final resp = await http.get(Uri.parse('$base/p/$provinceCode?depth=2'));
    final obj = jsonDecode(utf8.decode(resp.bodyBytes)) as Map<String, dynamic>;
    final list = obj['districts'] as List<dynamic>;
    return list.map((e) => District(code: e['code'] as int, name: e['name'] as String)).toList();
  }

  static Future<List<Ward>> fetchWards(int districtCode) async {
    final resp = await http.get(Uri.parse('$base/d/$districtCode?depth=2'));
    final obj = jsonDecode(utf8.decode(resp.bodyBytes)) as Map<String, dynamic>;
    final list = obj['wards'] as List<dynamic>;
    return list.map((e) => Ward(code: e['code'] as int, name: e['name'] as String)).toList();
  }
}