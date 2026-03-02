class User {
  final int userId;
  final String userName;
  final bool isOnline;
  final String? fcmToken;

  User({
    required this.userId,
    required this.userName,
    required this.isOnline,
    this.fcmToken,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      userId: json['userId'] ?? 0,
      userName: json['userName'] ?? 'Unknown',
      isOnline: json['isOnline'] ?? false,
      fcmToken: json['fcmToken'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'userName': userName,
      'isOnline': isOnline,
      'fcmToken': fcmToken,
    };
  }
}
