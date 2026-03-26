class ProfileResponse {
  final bool successful;
  final String message;
  final UserData? data;
  final int statusCode;

  ProfileResponse({
    required this.successful,
    required this.message,
    this.data,
    required this.statusCode,
  });

  factory ProfileResponse.fromJson(Map<String, dynamic> json) {
    return ProfileResponse(
      successful: json['successful'] as bool,
      message: json['message'] as String,
      data: json['data'] != null ? UserData.fromJson(json['data']) : null,
      statusCode: json['status_code'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'successful': successful,
      'message': message,
      'data': data?.toJson(),
      'status_code': statusCode,
    };
  }
}

class UserData {
  final User? user;

  UserData({this.user});

  factory UserData.fromJson(Map<String, dynamic> json) {
    return UserData(
      user: json['user'] != null ? User.fromJson(json['user']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user': user?.toJson(),
    };
  }
}

class User {
  final String firstName;
  final String lastName;
  final String email;
  final String? image;

  User({
    required this.firstName,
    required this.lastName,
    required this.email,
    this.image,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      firstName: json['first_name'] as String,
      lastName: json['last_name'] as String,
      email: json['email'] as String,
      image: json['image'] as String?, 
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'first_name': firstName,
      'last_name': lastName,
      'email': email,
      'image': image,
    };
  }
}
