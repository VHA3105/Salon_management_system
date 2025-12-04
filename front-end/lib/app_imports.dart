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
// 🟩 Home Screen
//   reports & dashboard
export 'screens/home/home_screen.dart';
export 'screens/reports/report_list_screen.dart';
// 🟩 Bookings
export 'screens/appointments/booking_calendar.dart';
export 'screens/appointments/appointment.dart';
export 'screens/appointments/appointment_provider.dart';
export 'screens/appointments/models/appointment_model.dart';
export 'screens/appointments/appointment_service.dart';
export 'screens/appointments/appointment_detail.dart';

export 'screens/Cash/cash_fund_detail.dart';
export 'screens/Cash/cash_fund_model.dart';
export 'screens/Cash/cash_fund_provider.dart';
export 'screens/Cash/cash_fund_service.dart';
export 'screens/Cash/cash_fund.dart';
export 'screens/Cash/cash_main_screen.dart';
export 'screens/Cash/cash_model.dart';
export 'screens/Cash/cash_provider.dart';
export 'screens/Cash/receive_payment_screen.dart';
export 'screens/Cash/give_change_screen.dart';
export 'screens/Cash/withdraw_money_screen.dart';
export 'screens/Cash/deposit_money_screen.dart';

// 🟩 Customers
export 'screens/customers/customer_list.dart';
export 'screens/customers/customer_detail.dart';
export 'screens/customers/customer_medical_record.dart';
export 'screens/customers/treatment_plan.dart';
export 'screens/customers/warranty_management.dart';
export 'screens/customers/models/customer_model.dart';
export 'screens/customers/providers/customer_provider.dart';

// 🟩 Payments
export 'screens/payments/payment_model.dart';
export 'screens/payments/payment_service.dart';
export 'screens/payments/payment_detail_screen.dart';

// 🟩 Bills
export 'screens/Bills/billListScreen.dart';
export 'screens/Bills/bill_service.dart';

// 🟩 Shifts
export 'screens/shift/shift_list_screen.dart';
export 'screens/shift/shift_form_screen.dart';
export 'screens/shift/models/shift_model.dart';
export 'screens/shift/services/shift_service.dart';

export 'screens/shift/shift_assignment_screen.dart';
export 'screens/shift/shift_assignment_detail_screen.dart';
export 'screens/shift/provider/shift_provider.dart';
export 'screens/shift/provider/shift_assignment_provider.dart';

// 🟩 Finance
export 'screens/finance/attendance.dart';
export 'screens/finance/salary_detail.dart';
export 'screens/finance/approval_management.dart';
// New salary module
export 'screens/salary/provider/salary_provider.dart';
export 'screens/salary/provider/salary_config_provider.dart';
export 'screens/salary/SalaryModuleScreen.dart';
export 'screens/salary/SalaryConfigScreen.dart';

// 🟩 Inventory
export 'screens/inventory/inventory_list.dart';
export 'screens/inventory/inventory_import.dart';
export 'screens/inventory/inventory_alert.dart';

// 🟩 Profile
export 'screens/profile/profile_page.dart';

export 'screens/profile/edit_profile_info.dart';

// 🟩 Admin
export 'screens/admin/system_config.dart';

// 🟣 Catalog (Danh mục)
export 'screens/service/catalog_dashboard.dart';
export 'screens/service/service_list.dart';
export 'screens/service/service_detail.dart';
export 'screens/service/service_provider.dart';
export 'screens/service/models/service_model.dart';

// 🟢 Resource (Phòng)
export 'screens/resource/resources_list_screen.dart';
export 'screens/resource/resource_detail_screen.dart';
export 'screens/resource/resource_provider.dart';
