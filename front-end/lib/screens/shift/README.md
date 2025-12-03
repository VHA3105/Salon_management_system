# Hệ Thống Quản Lý Xếp Ca - Salon Management System

## 📋 Tổng Quan Chức Năng

### 1. **Quản Lý Ca Làm Việc** (Shift Management)

Cho phép quản lý toàn bộ các ca làm việc trong salon.

#### Tính Năng Chính:

- ✅ **CRUD Ca Làm Việc**: Thêm, sửa, xóa ca
- 🔍 **Tìm Kiếm & Lọc**: Tìm kiếm theo tên, lọc theo loại (thường/tăng ca)
- 📊 **Thống Kê**: Hiển thị tổng số ca, tăng ca, tổng giờ làm
- 🎨 **Mã Màu**: Mỗi ca có màu riêng để dễ phân biệt
- 📱 **Xem Chi Tiết**: Hiển thị danh sách nhân viên được xếp cho từng ca
- 🔄 **Sắp Xếp**: Sắp xếp theo giờ bắt đầu hoặc tên

#### Dữ Liệu Ca Làm Việc:

```dart
class Shift {
  int? id;                    // ID ca
  String name;               // Tên ca (VD: "Ca Sáng")
  TimeOfDay startTime;       // Giờ bắt đầu
  TimeOfDay endTime;         // Giờ kết thúc
  int breakMinutes;          // Thời gian nghỉ (phút)
  bool isOvertime;           // Có phải tăng ca không
  Color? color;              // Màu sắc
}
```

#### Màn Hình:

- **ShiftListScreen**: Danh sách tất cả ca làm việc
- **ShiftFormScreen**: Thêm/sửa ca làm việc
- **Chi tiết ca**: Hiển thị thông tin chi tiết và nhân viên được xếp

---

### 2. **Xếp Ca Nhân Viên** (Shift Assignment)

Cho phép xếp nhân viên vào các ca làm việc và quản lý trạng thái attendance.

#### Tính Năng Chính:

- ✅ **Xếp Nhân Viên**: Gán nhân viên vào ca
- ✅ **Check In/Out**: Ghi nhập, ghi xuất giờ
- ✅ **Đánh Dấu Vắng**: Ghi chép nhân viên vắng mặt
- 📅 **Quản Lý Theo Ngày**: Xem phân công từng ngày
- 📊 **Thống Kê Trạng Thái**: Tổng phân công, đã vào, hoàn tất, vắng
- 🔄 **Lọc Theo Trạng Thái**: Xem phân công theo trạng thái

#### Trạng Thái Phân Công:

```
- scheduled: Đã lên lịch (chưa vào làm)
- checked_in: Đã vào làm
- completed: Đã hoàn tất ca
- absent: Vắng mặt
```

#### Dữ Liệu Nhân Viên:

```dart
class Employee {
  int id;
  String name;              // Tên nhân viên
  String role;              // Chức vụ (Thợ tóc, Nail Artist, etc)
  String avatar;            // Ảnh đại diện
}
```

#### Dữ Liệu Phân Công Ca:

```dart
class ShiftAssignment {
  int id;
  Shift shift;              // Ca làm việc
  Employee employee;        // Nhân viên
  DateTime date;            // Ngày làm
  TimeOfDay? checkIn;       // Giờ vào làm
  TimeOfDay? checkOut;      // Giờ tan ca
  String status;            // Trạng thái
}
```

#### Màn Hình:

- **ShiftAssignmentScreen**: Danh sách phân công theo ngày
- **ShiftAssignmentDetailScreen**: Xếp nhân viên vào ca

---

## 🏗️ Cấu Trúc Thư Mục

```
lib/screens/shift/
├── models/
│   └── shift_model.dart              # Models: Shift, Employee, ShiftAssignment
├── provider/
│   ├── shift_provider.dart           # Provider quản lý ca làm việc
│   └── shift_assignment_provider.dart # Provider quản lý xếp ca
├── shift_list_screen.dart            # Màn hình danh sách ca
├── shift_form_screen.dart            # Màn hình thêm/sửa ca
├── shift_assignment_screen.dart      # Màn hình xếp ca (danh sách)
├── shift_assignment_detail_screen.dart # Màn hình xếp chi tiết
└── shift_management_config.dart      # Cấu hình routes và providers
```

---

## 🚀 Hướng Dẫn Sử Dụng

### Cấu Hình trong main.dart:

```dart
import 'package:provider/provider.dart';
import 'screens/shift/shift_management_config.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: ShiftManagementConfig.providers,
      child: MaterialApp(
        title: 'Salon Management',
        theme: ThemeData(primarySwatch: Colors.blue),
        routes: ShiftManagementConfig.routes,
        initialRoute: ShiftManagementConfig.initialRoute,
      ),
    );
  }
}
```

### Chuyển hướng giữa các màn hình:

```dart
// Đi tới danh sách ca
Navigator.pushNamed(context, '/shift-list');

// Thêm ca mới
Navigator.pushNamed(context, '/shift-form');

// Sửa ca
Navigator.pushNamed(
  context,
  '/shift-form',
  arguments: shift, // truyền object Shift
);

// Xem danh sách phân công
Navigator.pushNamed(context, '/shift-assignment');

// Xếp nhân viên vào ca (có thể truyền shift hoặc không)
Navigator.pushNamed(context, '/shift-assignment-detail');

// Xếp nhân viên vào ca cụ thể
Navigator.pushNamed(
  context,
  '/shift-assignment-detail',
  arguments: shift,
);
```

---

## 📊 Các Provider Chính

### ShiftProvider

Quản lý danh sách ca làm việc.

```dart
// Lấy danh sách ca
List<Shift> get shifts

// Thêm ca
void addShift(Shift shift)

// Cập nhật ca
void updateShift(Shift shift)

// Xóa ca
void deleteShift(int id)

// Lọc ca theo tìm kiếm
List<Shift> getFilteredShifts()

// Lấy ca theo loại
List<Shift> get regularShifts      // Ca thường
List<Shift> get overtimeShifts     // Ca tăng ca

// Sắp xếp
void sortByStartTime()
void sortByName()

// Thống kê
int get totalShifts
int get totalOvertimeShifts
double get totalWorkingHours
```

### ShiftAssignmentProvider

Quản lý phân công ca cho nhân viên.

```dart
// Lấy danh sách phân công
List<ShiftAssignment> get assignments

// Thêm phân công
void addAssignment(ShiftAssignment assignment)

// Cập nhật phân công
void updateAssignment(ShiftAssignment assignment)

// Xóa phân công
void deleteAssignment(int id)

// Lấy phân công theo:
List<ShiftAssignment> getAssignmentsByDate(DateTime date)
List<ShiftAssignment> getAssignmentsByEmployee(int employeeId)
List<ShiftAssignment> getAssignmentsByShift(int shiftId)

// Check In/Out
void checkIn(int assignmentId)
void checkOut(int assignmentId)
void markAbsent(int assignmentId)

// Thống kê
int get totalAssignments
int getCompletedCount()
int getCheckedInCount()
int getScheduledCount()
int getAbsentCount()

// Sắp xếp
void sortByDate()
void sortByEmployee()
void sortByShift()
```

---

## 💾 Dữ Liệu Mẫu

### Ca Làm Việc Mẫu:

```
1. Ca Sáng: 8:00 - 12:00 (4 giờ) - Thường
2. Ca Chiều: 13:00 - 17:00 (3.5 giờ) - Thường
3. Ca Tối: 18:00 - 22:00 (3.5 giờ) - Thường
4. Ca Tăng Ca 1: 22:00 - 1:00 (2.75 giờ) - Tăng ca
5. Ca Cuối Tuần: 9:00 - 18:00 (8 giờ) - Tăng ca
```

### Nhân Viên Mẫu:

```
1. Nguyễn Văn A - Thợ tóc
2. Trần Thị B - Nail Artist
3. Lê Văn C - Spa Therapist
4. Phạm Thị D - Thợ tóc
5. Hoàng Văn E - Nail Artist
```

---

## 🔄 Luồng Tương Tác Giữa Hai Chức Năng

```
┌─────────────────────────────────┐
│  Quản Lý Ca Làm Việc             │
├─────────────────────────────────┤
│ • Tạo/Sửa/Xóa ca               │
│ • Xem danh sách ca              │
│ • Xem chi tiết ca + nhân viên   │
└─────────────────────────────────┘
          ↓ (Click "Xếp nhân viên")
┌─────────────────────────────────┐
│  Xếp Ca Nhân Viên                │
├─────────────────────────────────┤
│ • Chọn ca từ danh sách          │
│ • Chọn ngày                      │
│ • Gán nhân viên vào ca          │
│ • Quản lý trạng thái            │
└─────────────────────────────────┘
          ↓ (Cập nhật dữ liệu)
┌─────────────────────────────────┐
│  ShiftAssignmentProvider         │
│  ↓                              │
│  Lưu phân công ca               │
└─────────────────────────────────┘
          ↓ (Hiển thị lại)
┌─────────────────────────────────┐
│  Quản Lý Ca (Chi tiết)          │
│  • Cập nhật số nhân viên        │
│  • Cập nhật trạng thái          │
└─────────────────────────────────┘
```

---

## 🎯 Các Tính Năng Nổi Bật

✨ **Giao Diện Thân Thiện**

- Dễ sử dụng, trực quan
- Có màu sắc phân biệt rõ ràng
- Responsive layout

🔐 **Quản Lý Dữ Liệu Tốt**

- State management với Provider
- Dữ liệu lưu trữ trong memory (có thể mở rộng thành database)
- Tìm kiếm và lọc hiệu quả

📈 **Thống Kê Chi Tiết**

- Hiển thị tổng quan
- Lọc theo nhiều tiêu chí
- Sắp xếp linh hoạt

🔄 **Tương Tác Mượt Mà**

- Hai chức năng hoạt động độc lập nhưng kết nối chặt chẽ
- Cập nhật real-time
- Xóa/sửa tự động cập nhật UI

---

## 🛠️ Mở Rộng Tương Lai

- 💾 Lưu dữ liệu vào Backend API
- 📱 Thêm thông báo (notifications)
- 📊 Báo cáo chi tiết hơn
- ⏰ Quản lý overtime
- 💰 Tính toán lương
- 📧 Gửi thông báo cho nhân viên
- 📆 Lập lịch tự động

---

## 📝 Ghi Chú

- Tất cả nhân viên mẫu sử dụng avatar từ `ui-avatars.com`
- Có thể thay đổi font, màu sắc dễ dàng
- Code có comment chi tiết
- Follow best practices Flutter/Dart

---

**Phát triển bởi: [Your Name]**  
**Ngày cập nhật: 3/12/2025**
