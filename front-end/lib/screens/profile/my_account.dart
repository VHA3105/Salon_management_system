import 'package:flutter/material.dart';
import '../../utils/app_theme.dart';
import '../../utils/constants.dart';
import '../../utils/form_validators.dart';
import '../../widgets/widgets.dart';
import '../../services/account_service.dart';

class MyAccountScreen extends StatefulWidget {
  const MyAccountScreen({Key? key}) : super(key: key);

  @override
  State<MyAccountScreen> createState() => _MyAccountScreenState();
}

class _MyAccountScreenState extends State<MyAccountScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final AccountService _accountService = AccountService();
  late UserAccount _currentUser;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _currentUser = _accountService.getCurrentUser();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.scaffoldBackground,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Tài khoản của tôi',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
        centerTitle: false,
      ),
      body: Column(
        children: [
          // Tab Bar
          Container(
            color: Colors.white,
            child: TabBar(
              controller: _tabController,
              labelColor: AppTheme.primaryColor,
              unselectedLabelColor: Colors.grey,
              indicatorColor: AppTheme.primaryColor,
              tabs: const [
                Tab(text: 'Thông tin chung'),
                Tab(text: 'Đổi mật khẩu'),
              ],
            ),
          ),
          // Tab Views
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildGeneralInfoTab(),
                _buildChangePasswordTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Build General Information Tab
  Widget _buildGeneralInfoTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppConstants.paddingMedium),
      child: Column(
        children: [
          // Profile Picture
          _buildProfilePictureSection(),
          const SizedBox(height: 24),

          // Personal Information Form
          _buildPersonalInformationForm(),
          const SizedBox(height: 24),

          // Bank Information Form
          _buildBankInformationForm(),
          const SizedBox(height: 32),

          // Save Button
          SizedBox(
            width: double.infinity,
            child: CustomButton(
              text: _isLoading ? 'Đang lưu...' : 'Lưu thay đổi',
              icon: Icons.save,
              onPressed: _isLoading ? null : _saveGeneralInfo,
            ),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  /// Build Change Password Tab
  Widget _buildChangePasswordTab() {
    return _ChangePasswordForm(
      accountService: _accountService,
    );
  }

  /// Profile Picture Section
  Widget _buildProfilePictureSection() {
    return Stack(
      children: [
        Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: AppTheme.primaryLight, width: 3),
          ),
          child: CircleAvatar(
            radius: 60,
            backgroundImage: _currentUser.avatarUrl != null
                ? NetworkImage(_currentUser.avatarUrl!)
                : const NetworkImage(AppConstants.defaultAvatar),
          ),
        ),
        Positioned(
          right: 0,
          bottom: 0,
          child: Container(
            decoration: BoxDecoration(
              color: AppTheme.primaryColor,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
            ),
            child: IconButton(
              icon: const Icon(Icons.camera_alt, color: Colors.white, size: 20),
              onPressed: () => _showPhotoOptions(context),
              padding: const EdgeInsets.all(8),
              constraints: const BoxConstraints(),
            ),
          ),
        ),
      ],
    );
  }

  /// Personal Information Form
  Widget _buildPersonalInformationForm() {
    final nameController = TextEditingController(text: _currentUser.name);
    final emailController = TextEditingController(text: _currentUser.email);
    final phoneController = TextEditingController(text: _currentUser.phone);
    final addressController = TextEditingController(text: _currentUser.address);
    final cccdController = TextEditingController(text: _currentUser.cccd);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Thông tin cá nhân',
          style: AppTheme.headlineSmall,
        ),
        const SizedBox(height: 16),
        CustomCard(
          child: Column(
            children: [
              CustomTextField(
                controller: nameController,
                labelText: 'Họ và tên',
                prefixIcon: Icons.person,
                validator: FormValidators.validateName,
                onChanged: (value) =>
                    _currentUser = _currentUser.copyWith(name: value),
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: emailController,
                labelText: 'Email',
                prefixIcon: Icons.email,
                keyboardType: TextInputType.emailAddress,
                validator: FormValidators.validateEmail,
                onChanged: (value) =>
                    _currentUser = _currentUser.copyWith(email: value),
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: phoneController,
                labelText: 'Số điện thoại',
                prefixIcon: Icons.phone,
                keyboardType: TextInputType.phone,
                validator: FormValidators.validatePhone,
                onChanged: (value) =>
                    _currentUser = _currentUser.copyWith(phone: value),
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: addressController,
                labelText: 'Địa chỉ',
                prefixIcon: Icons.location_on,
                maxLines: 2,
                validator: FormValidators.validateAddress,
                onChanged: (value) =>
                    _currentUser = _currentUser.copyWith(address: value),
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: cccdController,
                labelText: 'Số CCCD',
                prefixIcon: Icons.badge,
                keyboardType: TextInputType.number,
                validator: FormValidators.validateIdNumber,
                onChanged: (value) =>
                    _currentUser = _currentUser.copyWith(cccd: value),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Bank Information Form
  Widget _buildBankInformationForm() {
    final bankNameController =
        TextEditingController(text: _currentUser.bankName);
    final bankAccountController =
        TextEditingController(text: _currentUser.bankAccount);
    final bankAccountHolderController =
        TextEditingController(text: _currentUser.bankAccountHolder);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Thông tin ngân hàng',
          style: AppTheme.headlineSmall,
        ),
        const SizedBox(height: 16),
        CustomCard(
          child: Column(
            children: [
              CustomTextField(
                controller: bankNameController,
                labelText: 'Tên ngân hàng',
                prefixIcon: Icons.account_balance,
                validator: FormValidators.validateBankName,
                onChanged: (value) =>
                    _currentUser = _currentUser.copyWith(bankName: value),
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: bankAccountController,
                labelText: 'Số tài khoản',
                prefixIcon: Icons.credit_card,
                keyboardType: TextInputType.number,
                validator: FormValidators.validateBankAccount,
                onChanged: (value) =>
                    _currentUser = _currentUser.copyWith(bankAccount: value),
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: bankAccountHolderController,
                labelText: 'Chủ tài khoản',
                prefixIcon: Icons.person,
                validator: FormValidators.validateAccountHolder,
                onChanged: (value) => _currentUser =
                    _currentUser.copyWith(bankAccountHolder: value),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Show photo options bottom sheet
  void _showPhotoOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading:
                    const Icon(Icons.camera_alt, color: AppTheme.primaryColor),
                title: const Text('Chụp ảnh'),
                onTap: () {
                  Navigator.pop(context);
                  // TODO: Implement camera functionality
                  _showSnackBar('Tính năng chụp ảnh sẽ sớm có');
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library,
                    color: AppTheme.primaryColor),
                title: const Text('Chọn từ thư viện'),
                onTap: () {
                  Navigator.pop(context);
                  // TODO: Implement gallery functionality
                  _showSnackBar('Tính năng thư viện sẽ sớm có');
                },
              ),
              if (_currentUser.avatarUrl != null)
                ListTile(
                  leading: const Icon(Icons.delete, color: AppTheme.errorColor),
                  title: const Text('Xóa ảnh'),
                  onTap: () {
                    Navigator.pop(context);
                    setState(() {
                      _currentUser = _currentUser.copyWith(avatarUrl: null);
                    });
                    _showSnackBar('Ảnh đã được xóa');
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  /// Save general information
  Future<void> _saveGeneralInfo() async {
    setState(() => _isLoading = true);
    try {
      await _accountService.updateProfile(_currentUser);
      _showSnackBar('Cập nhật thành công!', isSuccess: true);
    } catch (e) {
      _showSnackBar('Lỗi: ${e.toString()}');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  /// Show snack bar message
  void _showSnackBar(String message, {bool isSuccess = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor:
            isSuccess ? AppTheme.successColor : AppTheme.errorColor,
      ),
    );
  }
}

/// Change Password Form Widget
class _ChangePasswordForm extends StatefulWidget {
  final AccountService accountService;

  const _ChangePasswordForm({Key? key, required this.accountService})
      : super(key: key);

  @override
  State<_ChangePasswordForm> createState() => _ChangePasswordFormState();
}

class _ChangePasswordFormState extends State<_ChangePasswordForm> {
  final _formKey = GlobalKey<FormState>();
  final _oldPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _isLoading = false;
  bool _showOldPassword = false;
  bool _showNewPassword = false;
  bool _showConfirmPassword = false;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppConstants.paddingMedium),
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            const SizedBox(height: 24),

            // Info box
            CustomCard(
              color: AppTheme.primaryLight.withOpacity(0.1),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.info, color: AppTheme.primaryColor),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Mật khẩu phải chứa ít nhất 8 ký tự, bao gồm chữ hoa, chữ thường, số và ký tự đặc biệt.',
                      style: AppTheme.bodyMedium.copyWith(
                        color: AppTheme.primaryDark,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Old Password Field
            CustomTextField(
              controller: _oldPasswordController,
              labelText: 'Mật khẩu hiện tại',
              prefixIcon: Icons.lock,
              obscureText: !_showOldPassword,
              suffixIcon: IconButton(
                icon: Icon(
                  _showOldPassword ? Icons.visibility : Icons.visibility_off,
                  color: AppTheme.textSecondary,
                ),
                onPressed: () {
                  setState(() => _showOldPassword = !_showOldPassword);
                },
              ),
              validator: FormValidators.validateOldPassword,
            ),
            const SizedBox(height: 16),

            // New Password Field
            CustomTextField(
              controller: _newPasswordController,
              labelText: 'Mật khẩu mới',
              prefixIcon: Icons.lock,
              obscureText: !_showNewPassword,
              suffixIcon: IconButton(
                icon: Icon(
                  _showNewPassword ? Icons.visibility : Icons.visibility_off,
                  color: AppTheme.textSecondary,
                ),
                onPressed: () {
                  setState(() => _showNewPassword = !_showNewPassword);
                },
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Vui lòng nhập mật khẩu mới';
                }
                if (value == _oldPasswordController.text) {
                  return 'Mật khẩu mới phải khác mật khẩu hiện tại';
                }
                return FormValidators.validatePassword(value);
              },
            ),
            const SizedBox(height: 16),

            // Confirm Password Field
            CustomTextField(
              controller: _confirmPasswordController,
              labelText: 'Xác nhận mật khẩu',
              prefixIcon: Icons.lock,
              obscureText: !_showConfirmPassword,
              suffixIcon: IconButton(
                icon: Icon(
                  _showConfirmPassword
                      ? Icons.visibility
                      : Icons.visibility_off,
                  color: AppTheme.textSecondary,
                ),
                onPressed: () {
                  setState(() => _showConfirmPassword = !_showConfirmPassword);
                },
              ),
              validator: (value) {
                return FormValidators.validatePasswordConfirm(
                  value,
                  _newPasswordController.text,
                );
              },
            ),
            const SizedBox(height: 32),

            // Update Button
            SizedBox(
              width: double.infinity,
              child: CustomButton(
                text: _isLoading ? 'Đang cập nhật...' : 'Cập nhật mật khẩu',
                icon: Icons.check_circle,
                onPressed: _isLoading ? null : _updatePassword,
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  /// Update password
  Future<void> _updatePassword() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isLoading = true);
    try {
      await widget.accountService.updatePassword(
        oldPassword: _oldPasswordController.text,
        newPassword: _newPasswordController.text,
      );

      _showSnackBar('Cập nhật mật khẩu thành công!', isSuccess: true);

      // Clear fields
      _oldPasswordController.clear();
      _newPasswordController.clear();
      _confirmPasswordController.clear();

      Future.delayed(const Duration(seconds: 2), () {
        Navigator.pop(context);
      });
    } catch (e) {
      _showSnackBar('Lỗi: ${e.toString()}');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  /// Show snack bar message
  void _showSnackBar(String message, {bool isSuccess = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor:
            isSuccess ? AppTheme.successColor : AppTheme.errorColor,
      ),
    );
  }

  @override
  void dispose() {
    _oldPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }
}
