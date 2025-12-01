import 'package:flutter/material.dart';
import '../../utils/app_theme.dart';
import '../../utils/constants.dart';
import '../../widgets/widgets.dart';

class EditProfileInfoScreen extends StatefulWidget {
  const EditProfileInfoScreen({Key? key}) : super(key: key);

  @override
  State<EditProfileInfoScreen> createState() => _EditProfileInfoScreenState();
}

class _EditProfileInfoScreenState extends State<EditProfileInfoScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController =
      TextEditingController(text: 'Annette Black');
  final TextEditingController _emailController =
      TextEditingController(text: 'annette@gmail.com');
  final TextEditingController _phoneController =
      TextEditingController(text: '0901234567');
  final TextEditingController _addressController =
      TextEditingController(text: 'New York, NVC');
  final TextEditingController _cccdController =
      TextEditingController(text: '001234567890');
  final TextEditingController _bankNameController =
      TextEditingController(text: 'Vietcombank');
  final TextEditingController _bankAccountController =
      TextEditingController(text: '1234567890');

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
          'Chỉnh sửa thông tin',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
        centerTitle: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppConstants.paddingMedium),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // Profile Picture
              const ProfilePictureEdit(),
              const SizedBox(height: 24),

              // Personal Information Section
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Thông tin cá nhân',
                  style: AppTheme.headlineSmall,
                ),
              ),
              const SizedBox(height: 16),

              CustomTextField(
                controller: _nameController,
                labelText: 'Họ và tên',
                prefixIcon: Icons.person,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Vui lòng nhập họ tên';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              CustomTextField(
                controller: _emailController,
                labelText: 'Email',
                prefixIcon: Icons.email,
                keyboardType: TextInputType.emailAddress,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Vui lòng nhập email';
                  }
                  if (!value.contains('@')) {
                    return 'Email không hợp lệ';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              CustomTextField(
                controller: _phoneController,
                labelText: 'Số điện thoại',
                prefixIcon: Icons.phone,
                keyboardType: TextInputType.phone,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Vui lòng nhập số điện thoại';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              CustomTextField(
                controller: _addressController,
                labelText: 'Địa chỉ',
                prefixIcon: Icons.location_on,
                maxLines: 2,
              ),
              const SizedBox(height: 16),

              CustomTextField(
                controller: _cccdController,
                labelText: 'Số CCCD',
                prefixIcon: Icons.badge,
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 24),

              // Bank Information Section
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Thông tin ngân hàng',
                  style: AppTheme.headlineSmall,
                ),
              ),
              const SizedBox(height: 16),

              CustomTextField(
                controller: _bankNameController,
                labelText: 'Ngân hàng',
                prefixIcon: Icons.account_balance,
              ),
              const SizedBox(height: 16),

              CustomTextField(
                controller: _bankAccountController,
                labelText: 'Số tài khoản',
                prefixIcon: Icons.credit_card,
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 32),

              // Buttons
              Row(
                children: [
                  Expanded(
                    child: CustomButton(
                      text: 'Hủy',
                      isOutlined: true,
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: CustomButton(
                      text: 'Lưu',
                      icon: Icons.save,
                      onPressed: _saveProfile,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  void _saveProfile() {
    if (_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Cập nhật thành công!'),
          backgroundColor: AppTheme.successColor,
        ),
      );
      Navigator.pop(context);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _cccdController.dispose();
    _bankNameController.dispose();
    _bankAccountController.dispose();
    super.dispose();
  }
}

class ProfilePictureEdit extends StatelessWidget {
  const ProfilePictureEdit({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: AppTheme.primaryLight, width: 3),
          ),
          child: const CircleAvatar(
            radius: 50,
            backgroundImage: NetworkImage(AppConstants.defaultAvatar),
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
              icon: const Icon(Icons.camera_alt, color: Colors.white, size: 18),
              onPressed: () {
                // Handle photo upload
                _showPhotoOptions(context);
              },
              padding: const EdgeInsets.all(8),
              constraints: const BoxConstraints(),
            ),
          ),
        ),
      ],
    );
  }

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
                  // Open camera
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library,
                    color: AppTheme.primaryColor),
                title: const Text('Chọn từ thư viện'),
                onTap: () {
                  Navigator.pop(context);
                  // Open gallery
                },
              ),
              if (true) // if has photo
                ListTile(
                  leading: const Icon(Icons.delete, color: AppTheme.errorColor),
                  title: const Text('Xóa ảnh'),
                  onTap: () {
                    Navigator.pop(context);
                    // Remove photo
                  },
                ),
            ],
          ),
        );
      },
    );
  }
}
