# Quick Start Guide - Triển khai các màn hình còn lại

## 🎯 Các bước thực hiện

### BƯỚC 1: Cập nhật edit_profile_info.dart

Mở file: `lib/screens/profile/edit_profile_info.dart`

Thay thế toàn bộ nội dung bằng pattern sau:

```dart
import 'package:flutter/material.dart';
import '../../utils/app_theme.dart';
import '../../utils/constants.dart';
import '../../widgets/widgets.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({Key? key}) : super(key: key);

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController(text: 'Annette Black');
  final TextEditingController _emailController = TextEditingController(text: 'annette@gmail.com');
  final TextEditingController _phoneController = TextEditingController(text: '0901234567');
  final TextEditingController _addressController = TextEditingController(text: 'New York, NVC');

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
          'Edit Profile',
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

              // Form Fields
              CustomTextField(
                controller: _nameController,
                labelText: 'Họ và tên',
                prefixIcon: Icons.person,
              ),
              const SizedBox(height: 16),

              CustomTextField(
                controller: _emailController,
                labelText: 'Email',
                prefixIcon: Icons.email,
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 16),

              CustomTextField(
                controller: _phoneController,
                labelText: 'Số điện thoại',
                prefixIcon: Icons.phone,
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 16),

              CustomTextField(
                controller: _addressController,
                labelText: 'Địa chỉ',
                prefixIcon: Icons.location_on,
                maxLines: 2,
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
              },
              padding: const EdgeInsets.all(8),
              constraints: const BoxConstraints(),
            ),
          ),
        ),
      ],
    );
  }
}
```

### BƯỚC 2: Tạo Template cho màn hình mới

Khi tạo màn hình mới, copy template này:

```dart
import 'package:flutter/material.dart';
import '../../utils/app_theme.dart';
import '../../utils/constants.dart';
import '../../widgets/widgets.dart';

class NewScreen extends StatefulWidget {
  const NewScreen({Key? key}) : super(key: key);

  @override
  State<NewScreen> createState() => _NewScreenState();
}

class _NewScreenState extends State<NewScreen> {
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
          'Screen Title',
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Your content here
            CustomCard(
              child: Column(
                children: [
                  const Text('Title', style: AppTheme.headlineSmall),
                  const Divider(),
                  // Content
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
```

---

## 🔧 Common Patterns

### 1. List Screen Pattern

```dart
// Search + Filter
CustomTextField(
  controller: _searchController,
  hintText: 'Tìm kiếm...',
  prefixIcon: Icons.search,
)

// List Items
ListView.builder(
  itemCount: items.length,
  itemBuilder: (context, index) {
    return ListItemCard(
      title: items[index].name,
      subtitle: items[index].detail,
      onTap: () {
        // Navigate to detail
      },
    );
  },
)

// FAB
floatingActionButton: CustomButton(
  text: 'Thêm mới',
  icon: Icons.add,
  onPressed: () {},
)
```

### 2. Detail Screen Pattern

```dart
CustomCard(
  child: Column(
    children: [
      const Text('Thông tin', style: AppTheme.headlineSmall),
      const Divider(),
      const InfoRow(label: 'Label 1', value: 'Value 1'),
      const InfoRow(label: 'Label 2', value: 'Value 2'),
    ],
  ),
)
```

### 3. Form Screen Pattern

```dart
Form(
  key: _formKey,
  child: Column(
    children: [
      CustomTextField(
        controller: controller,
        labelText: 'Label',
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Vui lòng nhập thông tin';
          }
          return null;
        },
      ),
      // More fields...
      CustomButton(
        text: 'Submit',
        onPressed: () {
          if (_formKey.currentState!.validate()) {
            // Process form
          }
        },
      ),
    ],
  ),
)
```

---

## 📋 Checklist khi tạo màn hình mới

- [ ] Import đúng packages (utils, widgets)
- [ ] Sử dụng AppTheme.scaffoldBackground
- [ ] AppBar theo template (transparent, black icons)
- [ ] Sử dụng CustomCard cho các sections
- [ ] Sử dụng CustomButton cho actions
- [ ] Sử dụng CustomTextField cho inputs
- [ ] Padding sử dụng AppConstants
- [ ] Text styles sử dụng AppTheme
- [ ] StatusBadge cho trạng thái
- [ ] InfoRow cho display data
- [ ] Có xử lý loading/error states

---

## 🎨 Color Usage

```dart
// Background
AppTheme.scaffoldBackground

// Cards
AppTheme.cardBackground

// Text
AppTheme.textPrimary
AppTheme.textSecondary

// Status
AppTheme.successColor  // Green - cho success, active
AppTheme.warningColor  // Amber - cho warning, pending
AppTheme.errorColor    // Red - cho error, cancelled
AppTheme.infoColor     // Blue - cho info

// Primary
AppTheme.primaryColor  // Deep Purple - buttons, highlights
```

---

## 🚀 Workflow làm việc đề xuất

1. **Tạo file mới** trong folder tương ứng
2. **Copy template** từ Quick Start Guide
3. **Thay đổi class name** và title
4. **Thêm state variables** nếu cần
5. **Build UI** theo design trong document.md
6. **Thêm logic** xử lý
7. **Test** trên simulator
8. **Review** code và optimize

---

## 📖 Tham khảo

- **Màn hình mẫu tốt nhất**:

  - `appointment_detail.dart` - Complex workflow
  - `customer_list.dart` - List with filter
  - `payment.dart` - Form với calculation
  - `dashboard.dart` - Statistics cards

- **Widgets hay dùng**:
  - CustomCard - Cho tất cả content containers
  - CustomButton - Cho tất cả actions
  - CustomTextField - Cho tất cả inputs
  - InfoRow - Cho display data
  - StatusBadge - Cho status display

---

**Happy Coding! 🎉**
