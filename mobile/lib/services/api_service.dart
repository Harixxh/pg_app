import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import '../config/app_config.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;

  ApiException(this.message, [this.statusCode]);

  @override
  String toString() => message;
}

class ApiService {
  static String? _token;

  static void setToken(String? token) {
    _token = token;
  }

  static Map<String, String> _headers({bool json = true}) {
    final headers = <String, String>{};
    if (json) headers['Content-Type'] = 'application/json';
    if (_token != null && _token!.isNotEmpty) {
      headers['Authorization'] = 'Bearer $_token';
    }
    return headers;
  }

  static dynamic _handleResponse(http.Response res) {
    Map<String, dynamic> data = {};
    try {
      data = jsonDecode(res.body) as Map<String, dynamic>;
    } catch (_) {}

    if (res.statusCode >= 200 && res.statusCode < 300) {
      return data;
    }
    throw ApiException(
      data['message'] ?? 'Request failed (${res.statusCode})',
      res.statusCode,
    );
  }

  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
    required String role,
    String? fcmToken,
  }) async {
    final res = await http.post(
      Uri.parse('${AppConfig.baseUrl}/auth/login'),
      headers: _headers(),
      body: jsonEncode({
        'email': email,
        'password': password,
        'role': role,
        if (fcmToken != null) 'fcmToken': fcmToken,
      }),
    );
    return _handleResponse(res);
  }

  static Future<Map<String, dynamic>> signupUser(
      Map<String, dynamic> payload) async {
    final res = await http.post(
      Uri.parse('${AppConfig.baseUrl}/auth/signup'),
      headers: _headers(),
      body: jsonEncode({...payload, 'role': 'user'}),
    );
    return _handleResponse(res);
  }

  static Future<Map<String, dynamic>> signupOwnerWithPg({
    required Map<String, String> fields,
    required List<XFile> photos,
  }) async {
    final req = http.MultipartRequest(
      'POST',
      Uri.parse('${AppConfig.baseUrl}/auth/signup'),
    );
    req.fields.addAll({...fields, 'role': 'owner'});
    for (final file in photos) {
      final bytes = await file.readAsBytes();
      final fname = file.name.contains('.') ? file.name : '${file.name}.jpg';
      req.files.add(http.MultipartFile.fromBytes(
        'photos',
        bytes,
        filename: fname,
      ));
    }
    final streamed = await req.send();
    final res = await http.Response.fromStream(streamed);
    return _handleResponse(res);
  }

  static Future<Map<String, dynamic>> getMe() async {
    final res = await http.get(
      Uri.parse('${AppConfig.baseUrl}/users/me'),
      headers: _headers(),
    );
    return _handleResponse(res);
  }

  static Future<Map<String, dynamic>> updateMe(
      Map<String, dynamic> payload) async {
    final res = await http.put(
      Uri.parse('${AppConfig.baseUrl}/users/me'),
      headers: _headers(),
      body: jsonEncode(payload),
    );
    return _handleResponse(res);
  }

  static Future<Map<String, dynamic>> getNearbyPgs({
    required double lat,
    required double lng,
    double radiusKm = 10,
  }) async {
    final uri = Uri.parse('${AppConfig.baseUrl}/pgs/nearby').replace(
      queryParameters: {
        'lat': lat.toString(),
        'lng': lng.toString(),
        'radius': radiusKm.toString(),
      },
    );
    final res = await http.get(uri, headers: _headers());
    return _handleResponse(res);
  }

  static Future<Map<String, dynamic>> getAllPgs({
    String? gender,
    String? roomType,
    String? food,
    String? sharing,
    String? minRent,
    String? maxRent,
    String? q,
    String? sort,
  }) async {
    final params = <String, String>{};
    if (gender != null && gender.isNotEmpty) params['gender'] = gender;
    if (roomType != null && roomType.isNotEmpty) params['roomType'] = roomType;
    if (food != null && food.isNotEmpty) params['food'] = food;
    if (sharing != null && sharing.isNotEmpty) params['sharing'] = sharing;
    if (minRent != null && minRent.isNotEmpty) params['minRent'] = minRent;
    if (maxRent != null && maxRent.isNotEmpty) params['maxRent'] = maxRent;
    if (q != null && q.isNotEmpty) params['q'] = q;
    if (sort != null && sort.isNotEmpty) params['sort'] = sort;

    final uri = Uri.parse('${AppConfig.baseUrl}/pgs')
        .replace(queryParameters: params.isEmpty ? null : params);
    final res = await http.get(uri, headers: _headers());
    return _handleResponse(res);
  }

  static Future<Map<String, dynamic>> getPgOfTheWeek() async {
    final res = await http.get(
      Uri.parse('${AppConfig.baseUrl}/pgs/featured/week'),
      headers: _headers(),
    );
    return _handleResponse(res);
  }

  static Future<Map<String, dynamic>> getLatestPg() async {
    final res = await http.get(
      Uri.parse('${AppConfig.baseUrl}/pgs/latest'),
      headers: _headers(),
    );
    return _handleResponse(res);
  }

  static Future<Map<String, dynamic>> getPgById(String id) async {
    final res = await http.get(
      Uri.parse('${AppConfig.baseUrl}/pgs/$id'),
      headers: _headers(),
    );
    return _handleResponse(res);
  }

  static Future<Map<String, dynamic>> createPg({
    required Map<String, String> fields,
    required List<XFile> photos,
  }) async {
    final req = http.MultipartRequest(
      'POST',
      Uri.parse('${AppConfig.baseUrl}/pgs'),
    );
    req.headers.addAll(_headers(json: false));
    req.fields.addAll(fields);
    for (final file in photos) {
      final bytes = await file.readAsBytes();
      final fname = file.name.contains('.') ? file.name : '${file.name}.jpg';
      req.files.add(http.MultipartFile.fromBytes(
        'photos',
        bytes,
        filename: fname,
      ));
    }
    final streamed = await req.send();
    final res = await http.Response.fromStream(streamed);
    return _handleResponse(res);
  }

  static Future<Map<String, dynamic>> updatePg({
    required String pgId,
    required Map<String, String> fields,
    required List<XFile> newPhotos,
  }) async {
    final req = http.MultipartRequest(
      'PUT',
      Uri.parse('${AppConfig.baseUrl}/pgs/$pgId'),
    );
    req.headers.addAll(_headers(json: false));
    req.fields.addAll(fields);
    for (final file in newPhotos) {
      final bytes = await file.readAsBytes();
      final fname = file.name.contains('.') ? file.name : '${file.name}.jpg';
      req.files.add(http.MultipartFile.fromBytes(
        'photos',
        bytes,
        filename: fname,
      ));
    }
    final streamed = await req.send();
    final res = await http.Response.fromStream(streamed);
    return _handleResponse(res);
  }

  static Future<Map<String, dynamic>> deletePg(String pgId) async {
    final res = await http.delete(
      Uri.parse('${AppConfig.baseUrl}/pgs/$pgId'),
      headers: _headers(),
    );
    return _handleResponse(res);
  }

  static Future<Map<String, dynamic>> addReview({
    required String pgId,
    required int rating,
    required String comment,
  }) async {
    final res = await http.post(
      Uri.parse('${AppConfig.baseUrl}/pgs/$pgId/reviews'),
      headers: _headers(),
      body: jsonEncode({'rating': rating, 'comment': comment}),
    );
    return _handleResponse(res);
  }

  static Future<Map<String, dynamic>> getFavourites() async {
    final res = await http.get(
      Uri.parse('${AppConfig.baseUrl}/favourites'),
      headers: _headers(),
    );
    return _handleResponse(res);
  }

  static Future<Map<String, dynamic>> addFavourite(String pgId) async {
    final res = await http.post(
      Uri.parse('${AppConfig.baseUrl}/favourites/$pgId'),
      headers: _headers(),
    );
    return _handleResponse(res);
  }

  static Future<Map<String, dynamic>> removeFavourite(String pgId) async {
    final res = await http.delete(
      Uri.parse('${AppConfig.baseUrl}/favourites/$pgId'),
      headers: _headers(),
    );
    return _handleResponse(res);
  }

  static Future<Map<String, dynamic>> getOwnerFavouriteCount() async {
    final res = await http.get(
      Uri.parse('${AppConfig.baseUrl}/favourites/count'),
      headers: _headers(),
    );
    return _handleResponse(res);
  }
}
