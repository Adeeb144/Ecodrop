// User session management class
class UserSession {
  static Map<String, dynamic>? currentUser;

  static String? get userId => currentUser?['id'];

  static String? get userName => currentUser?['name'];

  static String? get userEmail => currentUser?['email'];

  static String? get userTier => currentUser?['tier'];

  static int get userCredits => currentUser?['credits'] ?? 0;

  static void updateCredits(int credits) {
    if (currentUser != null) {
      currentUser!['credits'] = credits;
    }
  }

  static void clear() {
    currentUser = null;
  }

  static bool get isLoggedIn => currentUser != null;

  static void setUser(Map<String, dynamic> user) {
    currentUser = user;
  }
}