import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/user.dart';
import 'package:http_parser/http_parser.dart';
import 'package:mime/mime.dart';

class ApiService {
  static const String baseUrl = 'http://localhost:3000/users';

  static Future<List<User>> getUsers() async {
    final response = await http.get(Uri.parse(baseUrl));
    if (response.statusCode == 200) {
      final List data = json.decode(response.body);
      return data.map((json) => User.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load users');
    }
  }

  static Future<User> addUser(User user, File? imageFile) async {
    var request = http.MultipartRequest('POST', Uri.parse(baseUrl));
    request.fields['username'] = user.username;
    request.fields['email'] = user.email;
    request.fields['password'] = user.password;

    if (imageFile != null) {
      final mimeType = lookupMimeType(imageFile.path)?.split('/');
      request.files.add(await http.MultipartFile.fromPath(
        'image',
        imageFile.path,
        contentType: MediaType(mimeType![0], mimeType[1]),
      ));
    }

    final response = await request.send();
    if (response.statusCode == 201) {
      final respStr = await response.stream.bytesToString();
      return User.fromJson(json.decode(respStr));
    } else {
      throw Exception('Failed to add user');
    }
  }

  static Future<User> updateUser(User user, File? imageFile) async {
    var request = http.MultipartRequest('PUT', Uri.parse('$baseUrl/${user.id}'));
    request.fields['username'] = user.username;
    request.fields['email'] = user.email;
    request.fields['password'] = user.password;

    if (imageFile != null) {
      final mimeType = lookupMimeType(imageFile.path)?.split('/');
      request.files.add(await http.MultipartFile.fromPath(
        'image',
        imageFile.path,
        contentType: MediaType(mimeType![0], mimeType[1]),
      ));
    }

    final response = await request.send();
    if (response.statusCode == 200) {
      final respStr = await response.stream.bytesToString();
      return User.fromJson(json.decode(respStr));
    } else {
      throw Exception('Failed to update user');
    }
  }

  static Future<void> deleteUser(String id) async {
    final response = await http.delete(Uri.parse('$baseUrl/$id'));
    if (response.statusCode != 200) {
      throw Exception('Failed to delete user');
    }
  }
}
