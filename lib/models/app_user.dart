class AppUser {
  final String id;
  final String name;
  final String email;
  final bool isPremium;
  final String languageCode;

  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    this.isPremium = false,
    this.languageCode = 'en',
  });
}
