class User {
  final int? id;
  final String username;
  final String email;
  final String? password;
  final String status;
  final DateTime? createTime;

  User({
    this.id,
    required this.username,
    required this.email,
    this.password,
    this.status = 'Hoạt động',
    this.createTime,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    final idVal = json['UserID'] ?? json['id'] ?? json['userId'];
    final int? id = idVal == null ? null : int.tryParse(idVal.toString());

    final rawCreate = json['CreateTime'] ?? json['create_time'] ?? json['createTime'];
    DateTime? createTime;
    if (rawCreate != null) {
      try {
        createTime = DateTime.parse(rawCreate.toString());
      } catch (_) {
        createTime = null;
      }
    }

    return User(
      id: id,
      username: (json['UserName'] ?? json['username'] ?? '').toString(),
      email: (json['Email'] ?? json['email'] ?? '').toString(),
      password: (json['Password'] ?? json['password'])?.toString(),
      status: (json['Status'] ?? json['status'] ?? 'Hoạt động').toString(),
      createTime: createTime,
    );
  }

  Map<String, dynamic> toJson({bool forBackend = true}) {
    final map = <String, dynamic>{
      if (forBackend && id != null) 'UserID': id,
      'UserName': username,
      'Email': email,
      'Status': status,
      if (password != null) 'Password': password,
      if (createTime != null) 'CreateTime': createTime!.toIso8601String(),
    };
    return map;
  }

  User copyWith({
    int? id,
    String? username,
    String? email,
    String? password,
    String? status,
    DateTime? createTime,
  }) {
    return User(
      id: id ?? this.id,
      username: username ?? this.username,
      email: email ?? this.email,
      password: password ?? this.password,
      status: status ?? this.status,
      createTime: createTime ?? this.createTime,
    );
  }

  @override
  String toString() =>
      'User(id: $id, username: $username, email: $email, status: $status, createTime: $createTime)';
}
