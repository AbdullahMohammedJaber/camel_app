import 'package:camel_market/util/constants/app_strings.dart';

class LiveCommentModel {
  final String userName;
  final String message;
  final DateTime createdAt;

  const LiveCommentModel({
    required this.userName,
    required this.message,
    required this.createdAt,
  });

  factory LiveCommentModel.fromJson(Map<String, dynamic> json) {
    return LiveCommentModel(
      userName: _readString(json, const [
        'userName',
        'username',
        'user_name',
        'user name',
        'name',
        'fullName',
        'displayName',
        'senderName',
        'customerName',
        'user',
      ], fallback: AppStrings.user),
      message: _readString(json, const [
        'message',
        'comment',
        'text',
        'content',
      ]),
      createdAt: _readDate(json),
    );
  }

  factory LiveCommentModel.fromSignalRArguments(List<Object?> arguments) {
    if (arguments.isEmpty) {
      return LiveCommentModel(
        userName: AppStrings.user,
        message: '',
        createdAt: DateTime.now(),
      );
    }

    if (arguments.length == 1) {
      return LiveCommentModel.fromSignalR(arguments.first);
    }

    Map? mapPayload;
    for (final argument in arguments) {
      if (argument is Map) {
        mapPayload = argument;
        break;
      }
    }
    if (mapPayload != null) {
      final parsed = LiveCommentModel.fromJson(
        Map<String, dynamic>.from(mapPayload),
      );
      final fallbackUserName = _firstPlainArgument(arguments);

      return LiveCommentModel(
        userName:
            parsed.userName == AppStrings.user && fallbackUserName.isNotEmpty
                ? fallbackUserName
                : parsed.userName,
        message: parsed.message,
        createdAt: parsed.createdAt,
      );
    }

    return LiveCommentModel(
      userName: _cleanText(arguments[0], fallback: AppStrings.user),
      message: _cleanText(arguments[1]),
      createdAt: DateTime.now(),
    );
  }

  factory LiveCommentModel.fromSignalR(dynamic data) {
    if (data is Map) {
      return LiveCommentModel.fromJson(Map<String, dynamic>.from(data));
    }

    if (data is List) {
      return LiveCommentModel.fromSignalRArguments(data.cast<Object?>());
    }

    return LiveCommentModel(
      userName: AppStrings.user,
      message: _cleanText(data),
      createdAt: DateTime.now(),
    );
  }

  static String _readString(
    Map<String, dynamic> json,
    List<String> keys, {
    String fallback = '',
  }) {
    for (final key in keys) {
      if (json.containsKey(key)) {
        return _cleanText(json[key], fallback: fallback);
      }
    }

    final normalizedKeys = {
      for (final entry in json.entries) _normalizeKey(entry.key): entry.value,
    };

    for (final key in keys) {
      final value = normalizedKeys[_normalizeKey(key)];
      if (value != null) {
        return _cleanText(value, fallback: fallback);
      }
    }

    return fallback;
  }

  static DateTime _readDate(Map<String, dynamic> json) {
    final value = _readString(json, const [
      'createdAt',
      'created_at',
      'date',
      'time',
    ]);

    if (value.isEmpty) return DateTime.now();

    return DateTime.tryParse(value) ?? DateTime.now();
  }

  static String _cleanText(Object? value, {String fallback = ''}) {
    if (value == null) return fallback;
    final text = value.toString().trim();
    return text.isEmpty ? fallback : text;
  }

  static String _firstPlainArgument(List<Object?> arguments) {
    for (final argument in arguments) {
      if (argument is Map || argument is List) continue;
      final value = _cleanText(argument);
      if (value.isNotEmpty) return value;
    }
    return '';
  }

  static String _normalizeKey(Object? key) {
    return key.toString().toLowerCase().replaceAll(RegExp(r'[\s_\-]'), '');
  }
}
