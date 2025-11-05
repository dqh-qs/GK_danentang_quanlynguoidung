class User {
  String? id;
  String username;
  String email;
  String password;
  String? image;

  User({this.id, required this.username, required this.email, required this.password, this.image});

  factory User.fromJson(Map<String, dynamic> json) => User(
        id: json['_id'],
        username: json['username'],
        email: json['email'],
        password: json['password'],
        image: json['image'],
      );

  Map<String, dynamic> toJson() => {
        'username': username,
        'email': email,
        'password': password,
        'image': image,
      };
}
