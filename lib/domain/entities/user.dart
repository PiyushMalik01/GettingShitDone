/// User entity
class User {
  final String id;
  final String name;
  final String email;
  final String? tagline;
  final DateTime joinDate;
  final String? avatarUrl;

  const User({
    required this.id,
    required this.name,
    required this.email,
    this.tagline,
    required this.joinDate,
    this.avatarUrl,
  });

  String get initials {
    final parts = name.split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name.substring(0, 1).toUpperCase();
  }

  int get daysSinceJoining {
    return DateTime.now().difference(joinDate).inDays;
  }

  String get memberSince {
    final year = joinDate.year;
    final month = _getMonthName(joinDate.month);
    return '$month $year';
  }

  String _getMonthName(int month) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return months[month - 1];
  }

  User copyWith({
    String? id,
    String? name,
    String? email,
    String? tagline,
    DateTime? joinDate,
    String? avatarUrl,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      tagline: tagline ?? this.tagline,
      joinDate: joinDate ?? this.joinDate,
      avatarUrl: avatarUrl ?? this.avatarUrl,
    );
  }
}
