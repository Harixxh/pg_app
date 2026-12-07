class UserEducation {
  final String college;
  final String course;
  final String year;

  UserEducation({this.college = '', this.course = '', this.year = ''});

  factory UserEducation.fromJson(Map<String, dynamic>? json) {
    if (json == null) return UserEducation();
    return UserEducation(
      college: json['college'] ?? '',
      course: json['course'] ?? '',
      year: json['year'] ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'college': college,
        'course': course,
        'year': year,
      };
}

class UserEmployment {
  final int experienceYears;
  final String company;

  UserEmployment({this.experienceYears = 0, this.company = ''});

  factory UserEmployment.fromJson(Map<String, dynamic>? json) {
    if (json == null) return UserEmployment();
    return UserEmployment(
      experienceYears: (json['experienceYears'] ?? 0) is int
          ? (json['experienceYears'] ?? 0)
          : int.tryParse('${json['experienceYears']}') ?? 0,
      company: json['company'] ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'experienceYears': experienceYears,
        'company': company,
      };
}

class AppUser {
  final String id;
  final String role;
  final String email;
  final String name;
  final DateTime? dob;
  final String address;
  final String phone;
  final String gender;
  final String occupation;
  final UserEducation education;
  final UserEmployment employment;
  final List<String> favourites;
  final String? pgId;

  AppUser({
    required this.id,
    required this.role,
    required this.email,
    this.name = '',
    this.dob,
    this.address = '',
    this.phone = '',
    this.gender = 'Male',
    this.occupation = 'Studying',
    UserEducation? education,
    UserEmployment? employment,
    this.favourites = const [],
    this.pgId,
  })  : education = education ?? UserEducation(),
        employment = employment ?? UserEmployment();

  factory AppUser.fromJson(Map<String, dynamic> json, {String? roleOverride}) {
    final role = roleOverride ?? json['role'] ?? 'user';
    String? pgId;
    if (json['pg'] is Map<String, dynamic>) {
      pgId = json['pg']['_id'];
    } else if (json['pg'] is String) {
      pgId = json['pg'];
    }

    return AppUser(
      id: json['_id'] ?? '',
      role: role,
      email: json['email'] ?? '',
      name: json['name'] ?? '',
      dob: json['dob'] != null ? DateTime.tryParse(json['dob'].toString()) : null,
      address: json['address'] ?? '',
      phone: json['phone'] ?? '',
      gender: json['gender'] ?? 'Male',
      occupation: json['occupation'] ?? 'Studying',
      education: UserEducation.fromJson(json['education']),
      employment: UserEmployment.fromJson(json['employment']),
      favourites: (json['favourites'] as List<dynamic>? ?? [])
          .map((e) => e is Map ? e['_id'].toString() : e.toString())
          .toList(),
      pgId: pgId,
    );
  }
}
