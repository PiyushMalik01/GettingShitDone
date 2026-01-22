enum UserRole {
  owner,
  staff;

  String get displayName {
    switch (this) {
      case UserRole.owner:
        return 'Owner';
      case UserRole.staff:
        return 'Staff';
    }
  }
}
