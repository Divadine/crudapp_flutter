class User {
  int? id;
  String firstName;
  String lastName;
  String phone;
  String password;
  String gender;
  String state;
  String city;
  String dob;
  String? profilePic;

  User({
    this.id,
    required this.firstName,
    required this.lastName,
    required this.phone,
    required this.password,
    required this.gender,
    required this.state,
    required this.city,
    required this.dob,
    this.profilePic,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'firstName': firstName,
      'lastName': lastName,
      'phone': phone,
      'password': password,
      'gender': gender,
      'state': state,
      'city': city,
      'dob': dob,
      'profilePic': profilePic,
    };
  }

  factory User.fromMap(Map<String, dynamic> map) => User(
    id: map['id'],
    firstName: map['firstName'],
    lastName: map['lastName'],
    phone: map['phone'],
    password: map['password'],
    gender: map['gender'],
    state: map['state'],
    city: map['city'],
    dob: map['dob'],
    profilePic: map['profilePic'],
  );
}
