# My Account Feature - Implementation Summary

## Overview

Developed a comprehensive "My Account" feature that allows users to edit their personal information, bank details, and password in the salon management system.

## Files Created/Modified

### 1. **Account Service** (`lib/services/account_service.dart`)

- **UserAccount Model**: Data class for managing user profile information
- **AccountService**: Singleton service for handling account operations
  - `getCurrentUser()`: Retrieve current user data
  - `updateProfile()`: Update user personal and bank information
  - `updatePassword()`: Change account password
  - `uploadAvatar()`: Handle avatar upload

### 2. **My Account Screen** (`lib/screens/profile/my_account.dart`)

Comprehensive screen with two tabs:

#### Tab 1: General Information

- **Profile Picture Section**
  - Display current avatar with edit option
  - Bottom sheet for photo options (camera, gallery, delete)
- **Personal Information Form**

  - Name (required, 2-100 characters)
  - Email (required, valid email format)
  - Phone (required, 10-digit Vietnamese format)
  - Address (required, min 5 characters)
  - ID Number/CCCD (required, 12 digits)
  - Save changes button with loading state

- **Bank Information Form**
  - Bank Name (required)
  - Account Number (required, 9-19 digits)
  - Account Holder (required)
  - Save changes button

#### Tab 2: Change Password

- Password strength indicator (info box)
- Old Password Field (required, password visibility toggle)
- New Password Field (required, strong password validation)
  - Must have: 8+ chars, uppercase, lowercase, digit, special char
  - Must differ from old password
  - Password visibility toggle
- Confirm Password Field (required, must match new password)
- Update button with loading state

### 3. **Form Validators** (`lib/utils/form_validators.dart`)

Comprehensive validation utilities:

- `validateEmail()`: Email format validation
- `validatePhone()`: Vietnamese phone number validation
- `validateName()`: Name length and format validation
- `validateAddress()`: Address validation
- `validateIdNumber()`: CCCD format validation (12 digits)
- `validateBankName()`: Bank name validation
- `validateBankAccount()`: Account number validation (9-19 digits)
- `validateAccountHolder()`: Account holder name validation
- `validatePassword()`: Strong password validation
- `validateOldPassword()`: Old password validation
- `validatePasswordConfirm()`: Password match confirmation
- `isStrongPassword()`: Check password strength
- `getPasswordStrength()`: Calculate password strength score (0-4)

### 4. **Profile Page Integration** (`lib/screens/profile/profile_page.dart`)

Updated "My Account" menu item to navigate to the new screen:

```dart
ListItemCard(
  leading: const Icon(Icons.account_circle_outlined,
      color: AppTheme.primaryColor),
  title: 'My Account',
  onTap: () {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const MyAccountScreen()),
    );
  },
),
```

## Features

### Form Validation

- Real-time form validation on all fields
- Specific error messages in Vietnamese
- Password strength requirements clearly communicated
- Confirmation validation for password changes

### User Experience

- Tab-based organization (General Info vs Password)
- Loading states during API calls
- Success/error notifications via SnackBar
- Password visibility toggles for better UX
- Editable profile picture with options
- Responsive form layout

### Data Management

- Singleton AccountService for consistent data management
- UserAccount model with copyWith method for immutability
- State management through StatefulWidget

### API Integration Points

The service includes TODO placeholders for API integration:

- `updateProfile()`: PUT request to `/api/users/{id}`
- `updatePassword()`: POST request to `/api/users/{id}/change-password`
- `uploadAvatar()`: Multipart file upload

## Usage

1. Navigate to Profile screen
2. Click on "My Account" menu item
3. Edit information in desired tab
4. General Information Tab:
   - Modify personal details
   - Update bank information
   - Change profile picture
   - Click "Lưu thay đổi" to save
5. Change Password Tab:
   - Enter current password
   - Enter new strong password
   - Confirm new password
   - Click "Cập nhật mật khẩu"

## Future Enhancements

- Integrate with actual API endpoints
- Add image picker for avatar upload
- Implement camera functionality
- Add success confirmation before password change
- Store data in local storage (SharedPreferences/Hive)
- Add profile picture caching
