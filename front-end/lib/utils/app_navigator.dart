import 'package:flutter/material.dart';
import 'package:management/screens/service/models/service_model.dart';

/// Navigation Helper - Centralized navigation functions
class AppNavigator {
  // ================= AUTH =================
  static void toSignIn(BuildContext context) {
    Navigator.pushReplacementNamed(context, '/');
  }

  static void toForgotPassword(BuildContext context) {
    Navigator.pushNamed(context, '/forgot-password');
  }

  static void toOTPVerification(BuildContext context, String phoneNumber) {
    Navigator.pushNamed(context, '/otp-verification', arguments: phoneNumber);
  }

  static void toHome(BuildContext context) {
    Navigator.pushReplacementNamed(context, '/home');
  }

  // ================= DASHBOARD & REPORTS =================
  static void toDashboard(BuildContext context) {
    Navigator.pushNamed(context, '/dashboard');
  }

  static void toSalaryReport(BuildContext context) {
    Navigator.pushNamed(context, '/salary-report');
  }

  static void toPerformanceReport(BuildContext context) {
    Navigator.pushNamed(context, '/performance-report');
  }

  static void toInventoryReport(BuildContext context) {
    Navigator.pushNamed(context, '/inventory-report');
  }

  static void toFinancialReport(BuildContext context) {
    Navigator.pushNamed(context, '/financial-report');
  }

  // ================= BOOKINGS =================
  static void toBookingCalendar(BuildContext context) {
    Navigator.pushNamed(context, '/booking-calendar');
  }

  static void toAppointment(BuildContext context) {
    Navigator.pushNamed(context, '/appointment');
  }

  static void toAppointmentDetail(BuildContext context,
      {String? appointmentId}) {
    Navigator.pushNamed(
      context,
      '/appointment-detail',
      arguments: appointmentId,
    );
  }

  // ================= CUSTOMERS =================
  static void toCustomers(BuildContext context) {
    Navigator.pushNamed(context, '/customer_list');
  }

  static void toCustomerDetail(BuildContext context, {String? customerId}) {
    Navigator.pushNamed(context, '/customer-detail', arguments: customerId);
  }

  static void toCustomerMedicalRecord(BuildContext context,
      {String? customerId}) {
    Navigator.pushNamed(
      context,
      '/customer-medical-record',
      arguments: customerId,
    );
  }

  static void toTreatmentPlan(BuildContext context, {String? customerId}) {
    Navigator.pushNamed(context, '/treatment-plan', arguments: customerId);
  }

  static void toWarrantyManagement(BuildContext context) {
    Navigator.pushNamed(context, '/warranty-management');
  }

  // ================= FINANCE =================
  static void toPayment(BuildContext context) {
    Navigator.pushNamed(context, '/payment');
  }

  static void toAttendance(BuildContext context) {
    Navigator.pushNamed(context, '/attendance');
  }

  static void toCashFund(BuildContext context) {
    Navigator.pushNamed(context, '/cash-fund');
  }

  static void toSalaryDetail(BuildContext context) {
    Navigator.pushNamed(context, '/salary-detail');
  }

  static void toApprovalManagement(BuildContext context) {
    Navigator.pushNamed(context, '/approval-management');
  }

  // ================= INVENTORY =================
  static void toInventory(BuildContext context) {
    Navigator.pushNamed(context, '/inventory');
  }

  static void toInventoryImport(BuildContext context) {
    Navigator.pushNamed(context, '/inventory-import');
  }

  static void toInventoryAlert(BuildContext context) {
    Navigator.pushNamed(context, '/inventory-alert');
  }

  // ================= CATALOG =================
  static void toCatalogServiceList(BuildContext context) {
    Navigator.pushNamed(context, '/catalog-service-list');
  }

  static void toCatalogServiceDetail(BuildContext context, {Service? service}) {
    Navigator.pushNamed(
      context,
      '/catalog-service-detail',
      arguments: service,
    );
  }

  static void toCatalogRoomList(BuildContext context) {
    Navigator.pushNamed(context, '/catalog-room-list');
  }

  static void toCatalogResourceList(BuildContext context) {
    Navigator.pushNamed(context, '/catalog-resource-list');
  }

  static void toCatalogResourceDetail(BuildContext context,
      {String? resourceId}) {
    Navigator.pushNamed(
      context,
      '/catalog-resource-detail',
      arguments: resourceId,
    );
  }

  // ================= PROFILE =================
  static void toProfile(BuildContext context) {
    Navigator.pushNamed(context, '/profile');
  }

  static void toProfileInfo(BuildContext context) {
    Navigator.pushNamed(context, '/profile-info');
  }

  static void toEditProfile(BuildContext context) {
    Navigator.pushNamed(context, '/edit-profile');
  }

  // ================= ADMIN =================
  static void toSystemConfig(BuildContext context) {
    Navigator.pushNamed(context, '/system-config');
  }

  // ================= COMMON =================
  static void back(BuildContext context) {
    Navigator.pop(context);
  }

  static Future<T?> showBottomSheet<T>(
    BuildContext context,
    Widget child, {
    bool isScrollControlled = true,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: isScrollControlled,
      backgroundColor: Colors.transparent,
      builder: (context) => child,
    );
  }
}
