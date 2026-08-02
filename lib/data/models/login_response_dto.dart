import 'dart:convert';
import '../../domain/entities/user_entity.dart';

class LoginResponseDto {
  final bool status;
  final String accessToken;
  final int expiresIn;
  final String? message;

  LoginResponseDto({
    required this.status,
    required this.accessToken,
    required this.expiresIn,
    this.message,
  });

  factory LoginResponseDto.fromJson(Map<String, dynamic> json) {
    return LoginResponseDto(
      status: json['success'] ?? json['status'] ?? false,
      accessToken: json['accessToken'] ?? json['data']?['access_token'] ?? '',
      expiresIn: json['expires_in'] ?? json['data']?['expires_in'] ?? 0,
      message: json['message'],
    );
  }

  UserEntity toEntity() {
    String name = 'Unknown User';
    String username = '';
    String id = '';

    try {
      final parts = accessToken.split('.');
      if (parts.length == 3) {
        final payload = parts[1];
        final normalized = base64Url.normalize(payload);
        final resp = utf8.decode(base64Url.decode(normalized));
        final payloadMap = jsonDecode(resp);
        name =
            payloadMap['fullname'] ?? payloadMap['username'] ?? 'Unknown User';
        username = payloadMap['username'] ?? '';
        id = payloadMap['employee_id'] ?? payloadMap['sub'] ?? '';
      }
    } catch (e) {
      // Failed to decode JWT
    }

    return UserEntity(id: id, name: name, username: username, token: accessToken);
  }
}
