# Hướng dẫn Hoàn thiện Ứng dụng Management App

## ✅ ĐÃ HOÀN THÀNH

### 1. Hệ thống Theme và Widgets Tái Sử Dụng

- ✅ `lib/utils/app_theme.dart` - Theme chung cho toàn bộ app
- ✅ `lib/utils/constants.dart` - Constants và configurations
- ✅ `lib/widgets/custom_text_field.dart` - Text field component
- ✅ `lib/widgets/custom_button.dart` - Button components
- ✅ `lib/widgets/custom_card.dart` - Card components
- ✅ `lib/widgets/custom_dropdown.dart` - Dropdown components
- ✅ `lib/widgets/common_widgets.dart` - Loading, Empty State, Error State, Badges

### 2. Màn hình Profile (Đã cập nhật theo template bookings)

- ✅ `lib/screens/profile/profile_page.dart` - Trang profile chính
- ✅ `lib/screens/profile/profile_info.dart` - Thông tin chi tiết profile
- ⏳ `lib/screens/profile/edit_profile_info.dart` - Cần cập nhật

### 3. Màn hình Bookings (Template chủ đạo)

- ✅ `lib/screens/bookings/booking_calendar.dart`
- ✅ `lib/screens/bookings/appointment.dart`

---

## 📝 CẦN LÀM TIẾP

### A. Hoàn thiện Module Booking

File: `lib/screens/bookings/appointment_detail.dart`

```dart
// Màn hình chi tiết lịch hẹn với các nút check-in/check-out/cancel
// Sử dụng CustomCard, CustomButton từ widgets
```

### B. Cập nhật Module Register/Auth

Cần cập nhật các file sau theo template bookings:

- `lib/screens/register/sign_in.dart`
- `lib/screens/register/forgot_password.dart`
- `lib/screens/register/otp_verification.dart`

**Template**: Sử dụng CustomTextField, CustomButton, AppTheme

### C. Module Quản lý Khách hàng (customers/)

Files cần tạo:

1. `customer_list.dart` - Danh sách khách hàng
2. `customer_detail.dart` - Chi tiết khách hàng
3. `customer_medical_record.dart` - Hồ sơ kỹ thuật
4. `treatment_plan.dart` - Quản lý liệu trình
5. `warranty_management.dart` - Quản lý bảo hành

### D. Module Tài chính & Nhân sự (finance/)

Files cần tạo:

1. `attendance.dart` - Chấm công
2. `payment.dart` - Thanh toán
3. `cash_fund.dart` - Quản lý quỹ
4. `salary_detail.dart` - Bảng lương chi tiết
5. `approval_management.dart` - Phê duyệt bất thường

### E. Module Kho (inventory/)

Files cần tạo:

1. `inventory_list.dart` - Danh sách kho
2. `inventory_import.dart` - Nhập kho
3. `inventory_alert.dart` - Cảnh báo kho

### F. Module Báo cáo (reports/)

Files cần tạo:

1. `dashboard.dart` - Tổng quan
2. `salary_report.dart` - Báo cáo lương
3. `performance_report.dart` - Báo cáo hiệu suất
4. `inventory_report.dart` - Báo cáo kho
5. `financial_report.dart` - Báo cáo tài chính

---

## 🎨 HƯỚNG DẪN SỬ DỤNG TEMPLATE

### 1. Structure cơ bản của một màn hình:

```dart
import 'package:flutter/material.dart';
import '../../utils/app_theme.dart';
import '../../utils/constants.dart';
import '../../widgets/custom_card.dart';
import '../../widgets/custom_button.dart';

class ExampleScreen extends StatefulWidget {
  const ExampleScreen({Key? key}) : super(key: key);

  @override
  State<ExampleScreen> createState() => _ExampleScreenState();
}

class _ExampleScreenState extends State<ExampleScreen> {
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
          children: [
            // Your content here
          ],
        ),
      ),
    );
  }
}
```

### 2. Sử dụng Custom Widgets:

```dart
// Text Field
CustomTextField(
  labelText: 'Label',
  hintText: 'Placeholder',
  prefixIcon: Icons.search,
  controller: controller,
)

// Button
CustomButton(
  text: 'Button Text',
  icon: Icons.add,
  onPressed: () {},
)

// Card
CustomCard(
  child: Column(
    children: [
      // content
    ],
  ),
)

// List Item
ListItemCard(
  title: 'Title',
  subtitle: 'Subtitle',
  onTap: () {},
)

// Info Row
InfoRow(
  label: 'Label',
  value: 'Value',
  icon: Icons.info,
)
```

### 3. Màu sắc và Style:

```dart
// Colors
AppTheme.primaryColor
AppTheme.scaffoldBackground
AppTheme.cardBackground
AppTheme.textPrimary
AppTheme.textSecondary
AppTheme.successColor
AppTheme.warningColor
AppTheme.errorColor

// Text Styles
AppTheme.headlineLarge
AppTheme.headlineMedium
AppTheme.bodyLarge
AppTheme.bodyMedium
AppTheme.labelLarge
```

---

## 📋 CHECKLIST HOÀN THÀNH

- [x] Setup theme và constants
- [x] Tạo custom widgets
- [x] Cập nhật profile screens
- [ ] Cập nhật register/auth screens
- [ ] Tạo appointment detail screen
- [ ] Tạo customer management screens
- [ ] Tạo finance screens
- [ ] Tạo inventory screens
- [ ] Tạo report screens

---

## 🚀 BƯỚC TIẾP THEO

1. Hoàn thiện `edit_profile_info.dart`
2. Cập nhật các màn hình register/auth
3. Tạo `appointment_detail.dart`
4. Tạo các màn hình customer management
5. Tạo các màn hình finance
6. Tạo các màn hình inventory
7. Tạo các màn hình reports

## ⚠️ LƯU Ý

- Tất cả màn hình phải sử dụng AppTheme và AppConstants
- Sử dụng custom widgets thay vì tạo mới
- Giữ consistent với template bookings
- Màu chủ đạo: Deep Purple (#673AB7)
- Background: Light Purple (#F0EFFF)
