import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The member's profile — name, phone, photo, giving name. Stored only on this
/// device (SharedPreferences + a local avatar file). No account, no cloud sync.
class LocalProfile {
  LocalProfile({
    this.name = '',
    this.phone = '',
    this.email = '',
    this.givingName = '',
    this.photoPath,
    this.joinedYear,
  });

  String name;
  String phone;
  String email;
  String givingName;
  String? photoPath;
  int? joinedYear;

  bool get isComplete => name.trim().isNotEmpty;
  File? get photo => photoPath == null ? null : File(photoPath!);
}

class ProfileService extends ChangeNotifier {
  ProfileService._(this._prefs) {
    _profile = LocalProfile(
      name: _prefs.getString('profile_name') ?? '',
      phone: _prefs.getString('profile_phone') ?? '',
      email: _prefs.getString('profile_email') ?? '',
      givingName: _prefs.getString('profile_giving_name') ?? '',
      photoPath: _prefs.getString('profile_photo'),
      joinedYear: _prefs.getInt('profile_joined_year'),
    );
  }

  final SharedPreferences _prefs;
  late LocalProfile _profile;

  LocalProfile get profile => _profile;

  static Future<ProfileService> create() async =>
      ProfileService._(await SharedPreferences.getInstance());

  Future<void> save({
    String? name,
    String? phone,
    String? email,
    String? givingName,
    int? joinedYear,
  }) async {
    _profile
      ..name = name ?? _profile.name
      ..phone = phone ?? _profile.phone
      ..email = email ?? _profile.email
      ..givingName = givingName ?? _profile.givingName
      ..joinedYear = joinedYear ?? _profile.joinedYear;
    await _prefs.setString('profile_name', _profile.name);
    await _prefs.setString('profile_phone', _profile.phone);
    await _prefs.setString('profile_email', _profile.email);
    await _prefs.setString('profile_giving_name', _profile.givingName);
    if (_profile.joinedYear != null) {
      await _prefs.setInt('profile_joined_year', _profile.joinedYear!);
    }
    notifyListeners();
  }

  /// Copies a picked image into the app's documents dir and records the path.
  Future<void> setPhoto(String sourcePath) async {
    final dir = await getApplicationDocumentsDirectory();
    final ext =
        p.extension(sourcePath).isEmpty ? '.jpg' : p.extension(sourcePath);
    final dest = File(p.join(dir.path, 'profile_avatar$ext'));
    await File(sourcePath).copy(dest.path);
    _profile.photoPath = dest.path;
    await _prefs.setString('profile_photo', dest.path);
    notifyListeners();
  }

  Future<void> clearPhoto() async {
    try {
      if (_profile.photoPath != null) File(_profile.photoPath!).deleteSync();
    } catch (_) {}
    _profile.photoPath = null;
    await _prefs.remove('profile_photo');
    notifyListeners();
  }
}
