import 'dart:convert';

import 'package:http/http.dart' as http;

import '../contract/services.dart';
import '../models/doctor.dart';

const String _doctorsUrl = 'https://api.npoint.io/d5efefdc4ac87721263d';

class HttpDoctorApi implements DoctorApi {
  HttpDoctorApi({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  @override
  Future<List<Doctor>> fetchDoctors() async {
    final response = await _client.get(Uri.parse(_doctorsUrl));
    if (response.statusCode != 200) {
      throw Exception('Request failed with status ${response.statusCode}');
    }
    final data = jsonDecode(response.body) as List<dynamic>;
    return data
        .map((item) => Doctor.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}