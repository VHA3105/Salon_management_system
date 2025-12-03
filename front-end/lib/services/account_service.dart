/// Model for user account data
class UserAccount {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String address;
  final String cccd;
  final String bankName;
  final String bankAccount;
  final String bankAccountHolder;
  final String? avatarUrl;
  final String role;

  UserAccount({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.address,
    required this.cccd,
    required this.bankName,
    required this.bankAccount,
    required this.bankAccountHolder,
    this.avatarUrl,
    required this.role,
  });

  UserAccount copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    String? address,
    String? cccd,
    String? bankName,
    String? bankAccount,
    String? bankAccountHolder,
    String? avatarUrl,
    String? role,
  }) {
    return UserAccount(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      cccd: cccd ?? this.cccd,
      bankName: bankName ?? this.bankName,
      bankAccount: bankAccount ?? this.bankAccount,
      bankAccountHolder: bankAccountHolder ?? this.bankAccountHolder,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      role: role ?? this.role,
    );
  }
}

/// Service to handle account-related operations
class AccountService {
  static final AccountService _instance = AccountService._internal();

  // Simulated current user account (in real app, this would come from API/local storage)
  late UserAccount _currentUser;

  factory AccountService() {
    return _instance;
  }

  AccountService._internal() {
    _initializeUser();
  }

  void _initializeUser() {
    _currentUser = UserAccount(
      id: '001',
      name: 'Annette Black',
      email: 'annette@gmail.com',
      phone: '0901234567',
      address: 'New York, NYC',
      cccd: '001234567890',
      bankName: 'Vietcombank',
      bankAccount: '1234567890',
      bankAccountHolder: 'ANNETTE BLACK',
      role: 'Kỹ thuật viên',
    );
  }

  /// Get current user account
  UserAccount getCurrentUser() {
    return _currentUser;
  }

  /// Update user profile information
  Future<bool> updateProfile(UserAccount updatedUser) async {
    try {
      // TODO: Replace with actual API call
      // final response = await http.put(
      //   Uri.parse('/api/users/${updatedUser.id}'),
      //   body: jsonEncode(updatedUser),
      // );

      // Simulate API delay
      await Future.delayed(const Duration(seconds: 1));

      _currentUser = updatedUser;
      return true;
    } catch (e) {
      throw Exception('Failed to update profile: $e');
    }
  }

  /// Update password
  Future<bool> updatePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    try {
      // TODO: Replace with actual API call
      // final response = await http.post(
      //   Uri.parse('/api/users/${_currentUser.id}/change-password'),
      //   body: jsonEncode({
      //     'oldPassword': oldPassword,
      //     'newPassword': newPassword,
      //   }),
      // );

      // Simulate API delay
      await Future.delayed(const Duration(seconds: 1));

      return true;
    } catch (e) {
      throw Exception('Failed to update password: $e');
    }
  }

  /// Upload avatar
  Future<String> uploadAvatar(String filePath) async {
    try {
      // TODO: Replace with actual API call with file upload
      // final request = http.MultipartRequest('POST', Uri.parse('/api/upload/avatar'));
      // request.files.add(await http.MultipartFile.fromPath('file', filePath));
      // final response = await request.send();

      // Simulate API delay
      await Future.delayed(const Duration(seconds: 2));

      // Return the uploaded image URL
      return filePath; // In real app, this would be the server URL
    } catch (e) {
      throw Exception('Failed to upload avatar: $e');
    }
  }
}
