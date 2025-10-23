# Vai trò và chức năng

### TÓM TẮT VAI TRÒ CHÍNH

ADMIN: Có toàn quyền Cấu hình hệ thống (Giá, Tỷ lệ hoa hồng, Nhân sự), quyền Kiểm duyệt/Phê duyệt và truy cập Báo cáo Quản trị toàn diện.
LỄ TÂN: Có quyền truy cập các chức năng giao dịch và vận hành hàng ngày (Booking, Check-in, Thanh toán, Nhập kho). Quyền truy cập thông tin chuyên môn (Hồ sơ Kỹ thuật) bị hạn chế.
KỸ THUẬT VIÊN: Chỉ có quyền truy cập vào các chức năng liên quan trực tiếp đến nghiệp vụ chuyên môn của mình (Xem/Cập nhật Hồ sơ Kỹ thuật, Check-out dịch vụ, Chấm công, Báo cáo Hoa hồng cá nhân).

### CHỨC NĂNG HỆ THỐNG PHÂN LOẠI THEO TỪNG MODULE

1. MODULE HỒ SƠ CÁ NHÂN & QUẢN TRỊ
   Hồ sơ cá nhân: Cho phép nhân viên có thể cập nhập thông tin cá nhân
   Truy cập Lịch/Hồ sơ Giới hạn: Cho phép KTV xem lịch hẹn đã đặt và hồ sơ dịch vụ của những khách hàng đã book KTV.
   Xem Bảng lương Cá nhân: Lễ tân/KTV có thể truy cập Bảng lương và Hoa hồng; Chi tiết bảng lương của các tháng trước.
   Lịch sử: Ghi lại lịch sử thay đổi đối với các trường dữ liệu nhạy cảm (giá, hồ sơ, hoa hồng).
2. MODULE QUẢN LÝ KHÁCH HÀNG & LIỆU TRÌNH
   Hồ sơ Kỹ thuật: Cho phép Lễ tân và KTV tải lên ảnh/video hồ sơ hợp đồng dịch vụ, tiến trình điều trị và ghi chú vật tư tiêu hao đã sử dụng.
   Quản lý Liệu trình Tự động: Tự động trừ buổi sau Check-out. Hệ thống tính toán và đề xuất ngày dự kiến cho buổi tiếp theo nếu đã hết liệu trình thì cảnh báo vào buổi cuối liệu trình.
   Cảnh báo Ưu tiên: Hiển thị cảnh báo màu đỏ/nổi bật về tiền sử dị ứng/chống chỉ định ngay khi truy cập hồ sơ khách hàng.
   Quản lý Bảo hành: Tự động theo dõi ngày hết hạn bảo hành của dịch vụ và cảnh báo khi khách liên hệ yêu cầu dặm lại.
3. MODULE VẬN HÀNH & BOOKING (Lịch hẹn & Tài nguyên)
   Đặt lịch: Tạo lịch hẹn và kiểm tra đồng thời 4 yếu tố: Chuyên viên, Phòng, Thiết bị và Thời gian Chuyển tiếp (Buffer Time).
   Quản lý Buffer Time: Cho phép Admin cấu hình thời gian chuyển tiếp bắt buộc cho từng dịch vụ để đảm bảo vệ sinh, chuẩn bị.
   Check-in/Check-out Dịch vụ: Cập nhật trạng thái lịch hẹn. Hành động Check-out kích hoạt các logic tự động khác (trừ buổi, trừ kho).
   Xử lý Hủy & No-Show: Cập nhật trạng thái lịch, ghi nhận lý do và cho phép áp dụng phí phạt theo quy định trên hợp đồng.
   Thông báo Nhắc nhở: Cơ chế tự động gửi thông báo nhắc nhở qua kênh cấu hình hoặc thông báo đẩy.
4. MODULE TÀI CHÍNH, NHÂN SỰ & CHẤM CÔNG
   Chấm công (Check-in/out Giờ làm): Ghi nhận thời gian Check-in/Check-out thực tế. Hệ thống tính Tổng giờ làm việc và đánh dấu đi trễ/sớm.
   Phê duyệt Bất thường: Cho phép Admin phê duyệt nghỉ phép hoặc điều chỉnh các trường hợp đi trễ/về sớm của nhân viên.
   Tính Hoa hồng Tự động: Thuật toán tính hoa hồng trên Doanh thu (thực thu) sau khi đã trừ đi giảm giá/voucher.
   Thanh toán & Chia Thanh toán: Ghi nhận giao dịch, hỗ trợ nhiều hình thức. Ràng buộc chia thanh toán theo quy tắc (ví dụ: chỉ 2 lần cho hóa đơn trên 4 triệu).
   Quản lý Quỹ Tiền mặt: Chức năng ghi nhận Số dư quỹ đầu ngày và tổng kết cuối ca/ngày của Lễ tân.
5. MODULE QUẢN LÝ KHO
   Nhập Kho & Ngày nhập kho: Tạo Phiếu Nhập Kho (tên sản phẩm, số lượng, giá vốn,). Ghi nhận ngày nhập kho cho từng lô hàng.
   Trừ Kho Tiêu hao Tự động: Tự động giảm tồn kho dựa trên số lượng vật tư KTV ghi nhận tại thời điểm Check-out dịch vụ.
   Trừ Kho Sản Phẩm: Tự động giảm tồn kho sản phẩm khi giao dịch được hoàn tất (Lễ tân) và được lễ tân xuất cho từng khách hàng.
   Cảnh báo Tồn kho & Hạn: Cảnh báo khi tồn kho dưới Ngưỡng Tối Thiểu và cảnh báo khi sản phẩm sắp hết hạn.
6. MODULE BÁO CÁO & PHÂN TÍCH
   Báo cáo Lương Tổng hợp: Tổng hợp Lương Cứng (từ chấm công) và Hoa hồng đổi với KTV, tổng hợp giờ làm thực tế đối với lễ tân để xuất Bảng kê Lương chi tiết theo tháng/kỳ.
   Báo cáo Hiệu suất Dịch vụ: Thống kê Doanh thu theo Chuyên viên, Tỷ lệ khách quay lại/hủy lịch, Báo cáo Tiêu hao vật tư theo dịch vụ kèm theo chi tiết cho khách nào nếu cần.
   Báo cáo Nhập-Xuất-Tồn Kho (NXT)Báo cáo chi tiết Tồn đầu kỳ, Nhập, Xuất, Tồn cuối kỳ trong một khoảng thời gian.
   Báo cáo Tài chính Tổng hợp: Thống kê Doanh thu theo thời gian, theo Nguồn Khách hàng, Báo cáo Thu/Chi.

---

# PHÂN TÍCH CHI TIẾT CÁC MÀN HÌNH

## **1️⃣ MODULE HỒ SƠ CÁ NHÂN & QUẢN TRỊ**

### **1\. Trang Hồ sơ cá nhân**

- **Dành cho:** Tất cả

- **Thành phần:**

  - Avatar + Tên + Chức vụ

  - Thông tin cá nhân (SĐT, email, ngày sinh, địa chỉ, CCCD, tài khoản ngân hàng)

  - Nút "Cập nhật thông tin"

  - Lịch sử cập nhật (nếu có thay đổi nhạy cảm)

### **2\. Trang Quản trị nhân sự (Admin-only)**

- **Thành phần:**

  - Danh sách nhân viên (tên, vai trò, trạng thái hoạt động)

  - Nút thêm / sửa / vô hiệu hóa tài khoản

  - Bộ lọc: theo vai trò, trạng thái

  - Thanh tìm kiếm nhân viên

### **3\. Trang Cấu hình hệ thống (Admin-only)**

- **Thành phần:**

  - Các tab:

    - Giá dịch vụ

    - Tỷ lệ hoa hồng

    - Buffer time

  - Form nhập và nút "Lưu thay đổi"

### **4\. Trang Bảng lương cá nhân**

- **Dành cho:** Lễ tân / KTV

- **Thành phần:**

  - Dropdown chọn tháng

  - Bảng chi tiết: ngày công, giờ làm, hoa hồng, tổng lương

  - Nút "Xem lịch sử chi trả"

---

## **2️⃣ MODULE KHÁCH HÀNG & LIỆU TRÌNH**

### **1\. Trang Danh sách khách hàng**

- **Dành cho:** Lễ tân / KTV

- **Thành phần:**

  - Danh sách khách hàng (tên, SĐT, tình trạng, liệu trình còn lại)

  - Thanh tìm kiếm

  - Bộ lọc: theo trạng thái (đang điều trị, hết liệu trình, bảo hành)

  - Nút "Thêm khách hàng mới"

### **2\. Trang Hồ sơ kỹ thuật khách hàng**

- **Dành cho:** Lễ tân / KTV

- **Thành phần:**

  - Thông tin cá nhân khách hàng

  - Tiền sử dị ứng / cảnh báo đỏ nổi bật

  - Lịch sử dịch vụ (ngày, loại dịch vụ, tiến trình)

  - Upload ảnh/video điều trị

  - Ghi chú vật tư tiêu hao (text field + dropdown sản phẩm)

### **3\. Trang Quản lý liệu trình**

- **Thành phần:**

  - Số buổi đã sử dụng / tổng buổi

  - Tự động trừ sau check-out

  - Dự kiến buổi tiếp theo (hiển thị đề xuất ngày)

  - Cảnh báo "Hết liệu trình"

### **4\. Trang Bảo hành dịch vụ**

- **Thành phần:**

  - Danh sách dịch vụ còn trong hạn bảo hành

  - Cột: Khách hàng -- Dịch vụ -- Ngày hết hạn -- Trạng thái yêu cầu

  - Cảnh báo khi sắp hết hạn (màu vàng/đỏ)

---

## **3️⃣ MODULE VẬN HÀNH & BOOKING**

### **1\. Trang Lịch hẹn (Booking Calendar)**

- **Dành cho:** Lễ tân / KTV

- **Thành phần:**

  - Lịch dạng **Calendar (tuần/ngày)**

  - Mỗi khung hiển thị: Tên khách -- Dịch vụ -- Chuyên viên -- Phòng

  - Bộ lọc: theo ngày, chuyên viên, phòng

  - Nút "Tạo lịch hẹn mới"

### **2\. Trang Tạo lịch hẹn**

- **Thành phần:**

  - Form gồm:

    - Khách hàng (dropdown hoặc tìm kiếm)

    - Dịch vụ

    - Chuyên viên

    - Phòng

    - Thời gian bắt đầu -- kết thúc

  - Hiển thị cảnh báo trùng lịch / buffer time

  - Nút "Xác nhận đặt lịch"

### **3\. Trang Chi tiết lịch hẹn**

- **Thành phần:**

  - Thông tin khách + dịch vụ

  - Nút: Check-in / Check-out / Hủy lịch / No-show

  - Ghi chú nội bộ

  - Hiển thị trạng thái lịch (màu sắc)

### **4\. Trang Quản lý thông báo**

- **Thành phần:**

  - Danh sách thông báo: nhắc lịch, quá hạn, hủy lịch

  - Cho phép chọn kênh gửi (push / SMS / zalo / email)

  - Lịch sử gửi

---

## **4️⃣ MODULE TÀI CHÍNH, NHÂN SỰ & CHẤM CÔNG**

### **1\. Trang Chấm công**

- **Dành cho:** Lễ tân / KTV

- **Thành phần:**

  - Nút "Check-in / Check-out"

  - Đồng hồ thời gian thực

  - Lịch sử chấm công (dạng timeline hoặc bảng)

  - Tính tổng giờ / đi trễ / về sớm

### **2\. Trang Phê duyệt bất thường**

- **Dành cho:** Admin

- **Thành phần:**

  - Danh sách yêu cầu nghỉ phép / trễ giờ

  - Thông tin: nhân viên, lý do, thời gian

  - Nút "Phê duyệt / Từ chối"

### **3\. Trang Thanh toán**

- **Dành cho:** Lễ tân

- **Thành phần:**

  - Danh sách hóa đơn đang chờ thanh toán

  - Form nhập số tiền / chọn phương thức (tiền mặt, chuyển khoản, thẻ)

  - Hỗ trợ chia thanh toán (ví dụ 2 phần)

  - Tổng kết sau ca

### **4\. Trang Quản lý quỹ tiền mặt**

- **Dành cho:** Lễ tân / Admin

- **Thành phần:**

  - Số dư đầu ngày

  - Giao dịch phát sinh trong ca

  - Số dư cuối ngày

  - Nút "Xuất báo cáo ca làm"

---

## **5️⃣ MODULE KHO**

### **1\. Trang Quản lý kho**

- **Dành cho:** Lễ tân / Admin

- **Thành phần:**

  - Danh sách sản phẩm (tên, mã, tồn kho, hạn sử dụng)

  - Bộ lọc theo nhóm sản phẩm

  - Thanh tìm kiếm

### **2\. Trang Nhập kho**

- **Thành phần:**

  - Form nhập: tên sản phẩm, số lượng, giá vốn, ngày nhập

  - Nút "Tạo phiếu nhập"

  - Danh sách phiếu nhập gần đây

### **3\. Trang Cảnh báo kho**

- **Thành phần:**

  - Danh sách sản phẩm sắp hết hạn hoặc dưới ngưỡng tồn tối thiểu

  - Hiển thị màu cảnh báo

---

## **6️⃣ MODULE BÁO CÁO & PHÂN TÍCH**

### **1\. Trang Báo cáo tổng quan (Dashboard)**

- **Dành cho:** Admin

- **Thành phần:**

  - Biểu đồ doanh thu theo thời gian

  - Tỷ lệ khách quay lại

  - Top dịch vụ bán chạy

  - Tổng hoa hồng chi trả

  - Tổng số khách / buổi điều trị / booking

### **2\. Trang Báo cáo chi tiết**

- Các tab:

  - **Báo cáo Lương tổng hợp**\
    → Bảng lương tất cả nhân viên, có lọc theo tháng

  - **Báo cáo Hiệu suất dịch vụ**\
    → Doanh thu theo chuyên viên, tỉ lệ hủy lịch

  - **Báo cáo Kho (NXT)**\
    → Tồn đầu kỳ / nhập / xuất / tồn cuối kỳ

  - **Báo cáo Tài chính tổng hợp**\
    → Biểu đồ thu/chi, nguồn khách hàng, chi tiết giao dịch
