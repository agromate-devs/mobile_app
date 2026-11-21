class UserProfile {
  final String _username;
  final String _email;
  final String _profileImage;

  UserProfile(this._username, this._email, this._profileImage);

  String get username => _username;

  String get email => _email;

  String get profileImage => _profileImage;

  static UserProfile fromJson(dynamic json) {
    return UserProfile(
      json['username'] as String,
      json['email'] as String,
      json['profileImage'] as String? ?? '',
    );
  }
}
