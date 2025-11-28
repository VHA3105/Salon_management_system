// 🟣 Flutter core
export 'package:flutter/material.dart';
export 'package:provider/provider.dart';

// 🟣 Theme
export 'utils/app_theme.dart';

// 🟩 Register Screens
export 'screens/auth/sign_in.dart';
export 'screens/auth/forgot_password.dart';
export 'screens/auth/otp_verification.dart';

// 🟩 Reports
export 'screens/reports/dashboard.dart';
export 'screens/reports/salary_report.dart';
export 'screens/reports/performance_report.dart';
export 'screens/reports/inventory_report.dart';
export 'screens/reports/financial_report.dart';

// 🟩 Bookings
export 'screens/appointments/booking_calendar.dart';
export 'screens/appointments/appointment.dart';
export 'screens/appointments/appointment_detail.dart';
export 'screens/appointments/appointment_provider.dart';
export 'screens/appointments/models/appointment_model.dart';
export 'screens/appointments/services/appointment_service.dart';

// 🟩 Customers
export 'screens/customers/customer_list.dart';
export 'screens/customers/customer_detail.dart';
export 'screens/customers/customer_medical_record.dart';
export 'screens/customers/treatment_plan.dart';
export 'screens/customers/warranty_management.dart';
export 'screens/customers/models/customer_model.dart';
export 'screens/customers/providers/customer_provider.dart';

// 🟩 Finance
export 'screens/finance/payment.dart';
export 'screens/finance/attendance.dart';
export 'screens/finance/cash_fund.dart';
export 'screens/finance/salary_detail.dart';
export 'screens/finance/approval_management.dart';

// 🟩 Inventory
export 'screens/inventory/inventory_list.dart';
export 'screens/inventory/inventory_import.dart';
export 'screens/inventory/inventory_alert.dart';

// 🟩 Profile
export 'screens/profile/profile_page.dart' hide ProfilePicture;
export 'screens/profile/profile_info.dart';
export 'screens/profile/edit_profile_info.dart';

// 🟩 Admin
export 'screens/admin/system_config.dart';

// 🟣 Catalog (Danh mục)
export 'screens/catalog/catalog_dashboard.dart';
export 'screens/catalog/views/service/service_list.dart';
export 'screens/catalog/views/service/service_detail.dart';
export 'screens/catalog/providers/service_provider.dart';
export 'screens/catalog/models/service_model.dart';

// 🟢 Resource (Phòng)
export 'screens/catalog/views/resource/resources_list_screen.dart';
export 'screens/catalog/views/resource/resource_detail_screen.dart';
export 'screens/catalog/providers/resource_provider.dart';
