import 'package:flutter/material.dart';
import '../../utils/app_theme.dart';
import '../../utils/constants.dart';
import '../../widgets/custom_card.dart';

class FAQItem {
  final String category;
  final String question;
  final String answer;
  final IconData icon;

  FAQItem({
    required this.category,
    required this.question,
    required this.answer,
    required this.icon,
  });
}

class HelpCenterScreen extends StatefulWidget {
  const HelpCenterScreen({super.key});

  @override
  State<HelpCenterScreen> createState() => _HelpCenterScreenState();
}

class _HelpCenterScreenState extends State<HelpCenterScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  int? _expandedIndex;

  late final List<FAQItem> faqItems;

  @override
  void initState() {
    super.initState();
    _initializeFAQ();
  }

  void _initializeFAQ() {
    faqItems = [
      // Account & Login Section
      FAQItem(
        category: 'Tài khoản & Đăng nhập',
        question: 'Tôi quên mật khẩu. Tôi phải làm gì?',
        answer:
            'Bạn có thể đặt lại mật khẩu bằng cách:\n\n1. Trên màn hình đăng nhập, nhấp vào "Quên mật khẩu?"\n2. Nhập email hoặc số điện thoại đã đăng ký\n3. Kiểm tra email để nhận liên kết đặt lại mật khẩu\n4. Tạo mật khẩu mới an toàn (tối thiểu 8 ký tự, kết hợp chữ hoa, chữ thường, số và ký tự đặc biệt)\n5. Đăng nhập với mật khẩu mới',
        icon: Icons.lock_outlined,
      ),
      FAQItem(
        category: 'Tài khoản & Đăng nhập',
        question: 'Làm cách nào để cập nhật thông tin hồ sơ của tôi?',
        answer:
            'Để cập nhật thông tin hồ sơ:\n\n1. Nhấp vào "Hồ sơ" ở menu chính\n2. Chọn "Tài khoản của tôi"\n3. Nhấp vào nút "Chỉnh sửa" để sửa thông tin cá nhân\n4. Cập nhật các trường cần thiết (tên, email, số điện thoại, địa chỉ, CCCD)\n5. Nhấp vào "Lưu" để cập nhật\n\nBạn cũng có thể cập nhật thông tin ngân hàng để nhận lương.',
        icon: Icons.person_outlined,
      ),
      FAQItem(
        category: 'Tài khoản & Đăng nhập',
        question: 'Tôi có thể thay đổi số điện thoại hoặc email không?',
        answer:
            'Có, bạn có thể thay đổi thông tin liên hệ:\n\n1. Vào "Hồ sơ" → "Tài khoản của tôi"\n2. Chọn tab "Thông tin chung"\n3. Nhấp "Chỉnh sửa" để sửa email hoặc số điện thoại\n4. Xác minh thay đổi mới (bạn sẽ nhận mã xác nhận)\n5. Nhập mã xác nhận và hoàn tất\n\nLưu ý: Bạn phải có quyền truy cập vào số điện thoại hoặc email mới để xác minh.',
        icon: Icons.phone_outlined,
      ),
      FAQItem(
        category: 'Tài khoản & Đăng nhập',
        question: 'Làm cách nào để đổi mật khẩu của tôi?',
        answer:
            'Để đổi mật khẩu:\n\n1. Vào "Hồ sơ" → "Tài khoản của tôi"\n2. Chọn tab "Đổi mật khẩu"\n3. Nhập mật khẩu hiện tại\n4. Nhập mật khẩu mới (tối thiểu 8 ký tự)\n5. Xác nhận mật khẩu mới\n6. Nhấp "Cập nhật mật khẩu"\n\nMật khẩu mới phải chứa ít nhất một chữ hoa, một chữ thường, một số và một ký tự đặc biệt.',
        icon: Icons.vpn_key_outlined,
      ),

      // Appointments & Bookings Section
      FAQItem(
        category: 'Lịch hẹn & Đặt lịch',
        question: 'Làm cách nào để đặt lịch hẹn cho khách hàng?',
        answer:
            'Để đặt lịch hẹn:\n\n1. Trên màn hình chính, chọn "Lịch hẹn" hoặc "Đặt lịch mới"\n2. Chọn khách hàng từ danh sách (hoặc tạo khách hàng mới)\n3. Chọn dịch vụ cần thực hiện\n4. Chọn nhân viên thực hiện (nếu có)\n5. Chọn ngày và giờ hẹn\n6. Thêm ghi chú nếu cần\n7. Nhấp "Xác nhận" để hoàn tất đặt lịch\n\nKhách hàng sẽ nhận được thông báo về lịch hẹn qua SMS hoặc email.',
        icon: Icons.calendar_today_outlined,
      ),
      FAQItem(
        category: 'Lịch hẹn & Đặt lịch',
        question: 'Tôi có thể hủy hoặc dời lịch hẹn không?',
        answer:
            'Có, bạn có thể quản lý lịch hẹn:\n\n1. Vào "Lịch hẹn" và tìm lịch cần sửa\n2. Nhấp vào lịch hẹn để xem chi tiết\n3. Chọn "Chỉnh sửa" để dời ngày/giờ\n4. Chọn "Hủy" để hủy lịch (sẽ có thông báo cho khách)\n5. Hoặc "Tái lên lịch" để đặt lại\n\nLưu ý: Hủy lịch trước 2 giờ là tốt nhất để tránh phí hủy.',
        icon: Icons.edit_calendar_outlined,
      ),
      FAQItem(
        category: 'Lịch hẹn & Đặt lịch',
        question: 'Làm cách nào để xem lịch của nhân viên?',
        answer:
            'Để xem lịch nhân viên:\n\n1. Vào "Lịch biểu" hoặc "Lịch của tôi"\n2. Chọn ngày để xem các lịch hẹn\n3. Bạn có thể lướt qua các ngày để xem lịch toàn bộ\n4. Nhấp vào một lịch hẹn để xem chi tiết khách hàng và dịch vụ\n5. Sử dụng chế độ "Tuần" hoặc "Tháng" để có cái nhìn tổng quát\n\nBạn cũng có thể xem lịch của các nhân viên khác nếu bạn là quản lý.',
        icon: Icons.schedule_outlined,
      ),
      FAQItem(
        category: 'Lịch hẹn & Đặt lịch',
        question: 'Tôi có thể chấm công trực tiếp trên ứng dụng không?',
        answer:
            'Có, bạn có thể chấm công qua ứng dụng:\n\n1. Mở ứng dụng và vào "Chấm công" hoặc "Check-in"\n2. Chọn "Bắt đầu ca làm việc" khi bạn đến nơi làm việc\n3. Ứng dụng sẽ ghi lại thời gian và vị trí\n4. Khi kết thúc ca làm việc, chọn "Kết thúc ca làm việc"\n5. Xem lịch sử chấm công trong "Lịch biểu của tôi"\n\nCác quản lý có thể xem lịch chấm công của tất cả nhân viên.',
        icon: Icons.access_time_outlined,
      ),

      // Services & Treatment Section
      FAQItem(
        category: 'Dịch vụ & Liệu trình',
        question: 'Làm cách nào để xem danh sách tất cả các dịch vụ?',
        answer:
            'Để xem các dịch vụ:\n\n1. Trên màn hình chính, chọn "Dịch vụ"\n2. Bạn sẽ thấy tất cả các dịch vụ hiện có\n3. Nhấp vào một dịch vụ để xem chi tiết:\n   - Mô tả dịch vụ\n   - Giá dịch vụ\n   - Thời gian thực hiện\n   - Nhân viên có thể thực hiện\n4. Sử dụng tìm kiếm để tìm dịch vụ cụ thể\n5. Sắp xếp theo danh mục hoặc giá\n\nNếu bạn là quản lý, bạn có thể thêm dịch vụ mới.',
        icon: Icons.spa_outlined,
      ),
      FAQItem(
        category: 'Dịch vụ & Liệu trình',
        question: 'Khách hàng có thể mua liệu trình dài hạn không?',
        answer:
            'Có, ứng dụng hỗ trợ các gói liệu trình:\n\n1. Khi đặt lịch, chọn "Gói dịch vụ" thay vì "Dịch vụ lẻ"\n2. Chọn gói phù hợp (ví dụ: 10 buổi, 20 buổi)\n3. Giá gói thường rẻ hơn nếu mua lẻ\n4. Hệ thống sẽ theo dõi số buổi còn lại\n5. Khách sẽ nhận thông báo khi gần hết buổi\n\nBạn có thể xem tiến độ gói của khách trong "Lịch sử điều trị".',
        icon: Icons.card_giftcard_outlined,
      ),
      FAQItem(
        category: 'Dịch vụ & Liệu trình',
        question: 'Làm cách nào để ghi nhận kết quả điều trị?',
        answer:
            'Để ghi nhận kết quả điều trị:\n\n1. Sau khi hoàn thành dịch vụ, nhấp vào lịch hẹn\n2. Chọn "Hoàn thành" hoặc "Kết thúc dịch vụ"\n3. Nhập ghi chú về kết quả:\n   - Mô tả tình trạng da/tóc sau điều trị\n   - Hướng dẫn chăm sóc sau\n   - Lịch tái khám được đề xuất\n4. Có thể chèn ảnh trước/sau (nếu khách đồng ý)\n5. Lưu lại để hệ thống tự động gửi hóa đơn\n\nKhách sẽ thấy lịch sử điều trị trong hồ sơ của họ.',
        icon: Icons.assessment_outlined,
      ),

      // Payments & Billing Section
      FAQItem(
        category: 'Thanh toán & Hóa đơn',
        question: 'Những phương thức thanh toán nào được hỗ trợ?',
        answer:
            'Ứng dụng hỗ trợ nhiều phương thức thanh toán:\n\n1. Tiền mặt - Ghi nhận khi khách thanh toán trực tiếp\n2. Chuyển khoản ngân hàng - QR code và thông tin tài khoản có sẵn\n3. Thẻ tín dụng/Ghi nợ - Kết nối với cổng thanh toán\n4. Ví điện tử (Momo, ZaloPay, v.v.)\n5. Quý khách có thể thanh toán sau (ghi nợ) - được phê duyệt bởi quản lý\n\nCác nhân viên có thể kiểm tra phương thức thanh toán yêu thích của từng khách.',
        icon: Icons.payment_outlined,
      ),
      FAQItem(
        category: 'Thanh toán & Hóa đơn',
        question: 'Tôi có thể xem hóa đơn của mình ở đâu?',
        answer:
            'Để xem hóa đơn:\n\n1. Vào "Hóa đơn" hoặc "Quản lý thanh toán" từ menu chính\n2. Bạn sẽ thấy danh sách hóa đơn theo ngày\n3. Nhấp vào hóa đơn để xem chi tiết:\n   - Dịch vụ được cung cấp\n   - Giá cả\n   - Hóa đơn của khách\n   - Trạng thái thanh toán\n4. Sử dụng bộ lọc theo ngày, trạng thái, khách hàng\n5. Xuất hóa đơn dưới dạng PDF để lưu hoặc gửi\n\nCác quản lý có thể xem hóa đơn của toàn bộ salon.',
        icon: Icons.receipt_long_outlined,
      ),
      FAQItem(
        category: 'Thanh toán & Hóa đơn',
        question: 'Làm cách nào để giải quyết khách hàng quên thanh toán?',
        answer:
            'Để quản lý thanh toán chậm:\n\n1. Vào "Hóa đơn" tìm hóa đơn chưa thanh toán\n2. Nhấp vào hóa đơn và chọn "Gửi nhắc nhở"\n3. Ứng dụng sẽ gửi SMS/email nhắc nhở khách\n4. Bạn có thể ghi chú về thoả thuận thanh toán\n5. Khi khách thanh toán, nhấp "Đánh dấu đã thanh toán"\n6. Nếu cần, tạo phí trễ hạn hoặc hóa đơn bổ sung\n\nCác quản lý có thể cấu hình chính sách tín dụng cho khách hàng.',
        icon: Icons.warning_outlined,
      ),

      // Commission & Salary Section
      FAQItem(
        category: 'Hoa hồng & Lương',
        question: 'Làm cách nào để kiểm tra hoa hồng của tôi?',
        answer:
            'Để xem hoa hồng:\n\n1. Vào "Hồ sơ" → "Lương & Hoa hồng"\n2. Bạn sẽ thấy hoa hồng theo tháng\n3. Chi tiết gồm:\n   - Số dịch vụ đã thực hiện\n   - Giá trị doanh số\n   - Phần trăm hoa hồng\n   - Số tiền hoa hồng\n4. Nhấp vào tháng để xem chi tiết từng dịch vụ\n5. Sử dụng bộ lọc để xem theo khoảng thời gian\n\nHoa hồng được tính toán tự động dựa trên giá dịch vụ và chính sách của salon.',
        icon: Icons.trending_up_outlined,
      ),
      FAQItem(
        category: 'Hoa hồng & Lương',
        question: 'Khi nào tôi nhận được lương và hoa hồng?',
        answer:
            'Lịch trình thanh toán:\n\n1. Lương cơ bản: Trả vào ngày 1 hàng tháng\n2. Hoa hồng: Trả vào ngày 5 hàng tháng (cho doanh số tháng trước)\n3. Bạn có thể xem "Sổ lương" để xem các khoản sắp nhận\n4. Nếu nghỉ phép hoặc vắng mặt, lương sẽ điều chỉnh\n5. Chỉ tiêu hàng tháng phải đạt được để nhận hoa hồng đầy đủ\n\nNhân viên có thể xem lịch sử thanh toán trong "Bảng lương".',
        icon: Icons.account_balance_wallet_outlined,
      ),
      FAQItem(
        category: 'Hoa hồng & Lương',
        question: 'Làm cách nào để kiểm tra bảng lương hàng tháng?',
        answer:
            'Để xem bảng lương:\n\n1. Vào "Hồ sơ" → "Lương & Hoa hồng"\n2. Chọn "Xem bảng lương" hoặc "Lịch sử lương"\n3. Chọn tháng/năm để xem bảng lương chi tiết\n4. Bảng lương sẽ hiển thị:\n   - Lương cơ bản\n   - Phụ cấp (nếu có)\n   - Khấu trừ (bảo hiểm, thuế)\n   - Hoa hồng\n   - Tổng nhận\n5. Bạn có thể tải bảng lương dưới dạng PDF\n\nNếu có thắc mắc về bảng lương, liên hệ với quản lý kế toán.',
        icon: Icons.description_outlined,
      ),

      // Customers & Management Section
      FAQItem(
        category: 'Khách hàng & Quản lý',
        question: 'Làm cách nào để thêm khách hàng mới?',
        answer:
            'Để thêm khách hàng:\n\n1. Vào "Khách hàng" từ menu chính\n2. Nhấp vào "Thêm khách hàng mới" hoặc nút "+"\n3. Nhập thông tin:\n   - Họ tên\n   - Số điện thoại\n   - Email (nếu có)\n   - Địa chỉ\n   - Ngày sinh (tùy chọn)\n4. Chọn loại khách (thường xuyên/lần đầu)\n5. Có thể thêm ghi chú về sở thích/dị ứng\n6. Nhấp "Lưu" để thêm khách vào hệ thống\n\nKhách sẽ tự động nhận số điện thoại xác nhận từ salon.',
        icon: Icons.person_add_outlined,
      ),
      FAQItem(
        category: 'Khách hàng & Quản lý',
        question: 'Làm cách nào để xem lịch sử dịch vụ của khách?',
        answer:
            'Để xem lịch sử khách:\n\n1. Vào "Khách hàng" và tìm khách cần xem\n2. Nhấp vào hồ sơ khách để mở chi tiết\n3. Chọn tab "Lịch sử dịch vụ" hoặc "Lịch sử điều trị"\n4. Bạn sẽ thấy:\n   - Tất cả các dịch vụ đã nhận\n   - Ngày thực hiện\n   - Nhân viên thực hiện\n   - Giá trị doanh số\n   - Kết quả điều trị\n5. Sử dụng bộ lọc theo dạng dịch vụ hoặc khoảng thời gian\n6. Có thể xuất báo cáo lịch sử\n\nĐiều này giúp xây dựng quan hệ khách hàng tốt.',
        icon: Icons.history_outlined,
      ),
      FAQItem(
        category: 'Khách hàng & Quản lý',
        question: 'Làm cách nào để gửi tin nhắn/khuyến mãi cho khách?',
        answer:
            'Để liên hệ khách hàng:\n\n1. Vào "Khách hàng" chọn khách cần liên hệ\n2. Nhấp vào nút "Gửi tin nhắn" hoặc "SMS"\n3. Soạn tin nhắn (ví dụ: lời mời khuyến mãi, nhắc nhở lịch hẹn)\n4. Bạn có thể chọn:\n   - Gửi SMS (không giới hạn)\n   - Gửi Email\n   - Gửi Zalo (nếu quản lý được thiết lập)\n5. Chọn nhóm khách để gửi hàng loạt\n6. Đặt lịch gửi hoặc gửi ngay\n\nLưu ý: Hãy tôn trọng quyền riêng tư khách hàng.',
        icon: Icons.message_outlined,
      ),

      // Attendance & Leave Section
      FAQItem(
        category: 'Chấm công & Nghỉ phép',
        question: 'Làm cách nào để đăng ký nghỉ phép?',
        answer:
            'Để đăng ký nghỉ phép:\n\n1. Vào "Hồ sơ" → "Đơn nghỉ phép" hoặc "Quản lý nghỉ"\n2. Nhấp vào "Tạo đơn nghỉ mới"\n3. Chọn loại nghỉ:\n   - Nghỉ phép năm\n   - Nghỉ bệnh\n   - Nghỉ không lương\n   - Nghỉ đột xuất\n4. Chọn ngày bắt đầu và kết thúc\n5. Nhập lý do (tùy chọn)\n6. Chèn tài liệu chứng minh (nếu cần)\n7. Gửi đơn cho quản lý phê duyệt\n8. Bạn sẽ nhận thông báo khi đơn được duyệt/từ chối\n\nNhân viên có thể xem tóm tắt ngày nghỉ còn lại trong năm.',
        icon: Icons.event_busy_outlined,
      ),
      FAQItem(
        category: 'Chấm công & Nghỉ phép',
        question: 'Nếu tôi quên chấm công thì sao?',
        answer:
            'Nếu quên chấm công:\n\n1. Vào "Chấm công" hoặc "Lịch làm việc"\n2. Tìm ngày quên chấm công\n3. Nhấp vào ngày và chọn "Điều chỉnh" hoặc "Thêm chấm công"\n4. Nhập giờ vào/ra chính xác\n5. Nhập lý do tại sao quên chấm\n6. Gửi yêu cầu điều chỉnh cho quản lý\n7. Quản lý sẽ kiểm tra và phê duyệt\n\nLưu ý: Điều chỉnh chấm công chỉ có hiệu lực nếu được quản lý phê duyệt.',
        icon: Icons.edit_outlined,
      ),

      // Technical & Other Section
      FAQItem(
        category: 'Vấn đề kỹ thuật',
        question:
            'Ứng dụng đôi khi bị lag hoặc không tải được. Tôi phải làm gì?',
        answer:
            'Để khắc phục vấn đề kỹ thuật:\n\n1. Kiểm tra kết nối Internet (WiFi hoặc 4G)\n2. Tắt/bật lại ứng dụng\n3. Xóa bộ nhớ đệm:\n   - Vào Cài đặt thiết bị → Ứng dụng → Salon Manager → Xóa bộ nhớ đệm\n4. Cập nhật ứng dụng lên phiên bản mới nhất\n5. Khởi động lại điện thoại\n6. Nếu vấn đề vẫn tiếp tục, gỡ cài đặt và cài lại ứng dụng\n7. Liên hệ hỗ trợ kỹ thuật nếu lỗi vẫn không khắc phục\n\nCác vấn đề thường gặp được sửa sau khi cập nhật ứng dụng.',
        icon: Icons.bug_report_outlined,
      ),
      FAQItem(
        category: 'Vấn đề kỹ thuật',
        question: 'Tôi bị mất kết nối. Dữ liệu của tôi có an toàn không?',
        answer:
            'Dữ liệu của bạn hoàn toàn an toàn:\n\n1. Tất cả dữ liệu được lưu trữ trên cloud an toàn\n2. Ứng dụng sử dụng mã hóa end-to-end\n3. Mất kết nối không ảnh hưởng đến dữ liệu\n4. Khi kết nối lại, ứng dụng sẽ tự động đồng bộ\n5. Không cần lo lắng về mất mát thông tin\n\nNếu kết nối không được khôi phục sau 30 phút, hãy liên hệ hỗ trợ.',
        icon: Icons.security_outlined,
      ),
      FAQItem(
        category: 'Vấn đề kỹ thuật',
        question: 'Tôi có thể sao lưu dữ liệu của mình không?',
        answer:
            'Ứng dụng tự động sao lưu:\n\n1. Tất cả dữ liệu được sao lưu tự động hàng ngày\n2. Bạn không cần thực hiện thủ công\n3. Để xuất dữ liệu cá nhân:\n   - Vào "Cài đặt" → "Dữ liệu" → "Xuất dữ liệu"\n   - Chọn loại dữ liệu (lương, dịch vụ, khách hàng)\n   - Chọn khoảng thời gian\n   - Tải xuống dưới dạng Excel hoặc PDF\n4. Dữ liệu được mã hóa khi tải xuống\n5. Các quản lý có thể xuất dữ liệu toàn salon\n\nNếu cần khôi phục dữ liệu, liên hệ với hỗ trợ.',
        icon: Icons.backup_outlined,
      ),
      FAQItem(
        category: 'Vấn đề kỹ thuật',
        question: 'Tôi quên tên đăng nhập. Tôi phải làm gì?',
        answer:
            'Nếu quên tên đăng nhập:\n\n1. Trên màn hình đăng nhập, chọn "Quên thông tin đăng nhập?"\n2. Nhập số điện thoại hoặc email đã đăng ký\n3. Bạn sẽ nhận được tin nhắn xác nhận\n4. Tên đăng nhập sẽ được gửi qua email hoặc SMS\n5. Sau đó, bạn có thể đặt lại mật khẩu nếu cần\n\nLưu ý: Tên đăng nhập thường là số điện thoại hoặc email của bạn.',
        icon: Icons.help_outline,
      ),
    ];
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filteredFAQ = _searchQuery.isEmpty
        ? faqItems
        : faqItems
            .where((item) =>
                item.question
                    .toLowerCase()
                    .contains(_searchQuery.toLowerCase()) ||
                item.answer
                    .toLowerCase()
                    .contains(_searchQuery.toLowerCase()) ||
                item.category
                    .toLowerCase()
                    .contains(_searchQuery.toLowerCase()))
            .toList();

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
          'Trung tâm trợ giúp',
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
            // Search Bar
            TextField(
              controller: _searchController,
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
              decoration: InputDecoration(
                hintText: 'Tìm kiếm câu hỏi thường gặp...',
                prefixIcon: const Icon(Icons.search, color: AppTheme.textHint),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: AppTheme.borderColor),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: AppTheme.borderColor),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide:
                      const BorderSide(color: AppTheme.primaryColor, width: 2),
                ),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Help Intro Card
            CustomCard(
              color: AppTheme.primaryLight.withOpacity(0.3),
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color: AppTheme.primaryColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.all(12),
                        child: const Icon(
                          Icons.help_outline,
                          color: AppTheme.primaryColor,
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Cần hỗ trợ?',
                              style: AppTheme.headlineSmall,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Tìm câu trả lời cho câu hỏi của bạn',
                              style: AppTheme.bodySmall.copyWith(
                                color: AppTheme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _buildContactButton(
                          icon: Icons.phone_outlined,
                          label: 'Gọi',
                          onTap: () {
                            // Phone contact
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildContactButton(
                          icon: Icons.mail_outline,
                          label: 'Email',
                          onTap: () {
                            // Email contact
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildContactButton(
                          icon: Icons.chat_bubble_outline,
                          label: 'Chat',
                          onTap: () {
                            // Chat support
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // FAQ Count
            Text(
              'Tìm thấy ${filteredFAQ.length} câu hỏi',
              style: AppTheme.bodySmall.copyWith(
                color: AppTheme.textSecondary,
              ),
            ),
            const SizedBox(height: 12),

            // FAQ Items
            if (filteredFAQ.isEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 32),
                  child: Column(
                    children: [
                      Icon(
                        Icons.search_off,
                        size: 48,
                        color: AppTheme.textHint,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Không tìm thấy câu hỏi nào phù hợp',
                        style: AppTheme.bodyMedium.copyWith(
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: filteredFAQ.length,
                itemBuilder: (context, index) {
                  final faq = filteredFAQ[index];
                  final isExpanded = _expandedIndex == index;

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: CustomCard(
                      child: Column(
                        children: [
                          GestureDetector(
                            onTap: () {
                              setState(() {
                                _expandedIndex = isExpanded ? null : index;
                              });
                            },
                            child: Container(
                              color: Colors.transparent,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              child: Row(
                                children: [
                                  Container(
                                    decoration: BoxDecoration(
                                      color: AppTheme.primaryLight
                                          .withOpacity(0.3),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    padding: const EdgeInsets.all(8),
                                    child: Icon(
                                      faq.icon,
                                      color: AppTheme.primaryColor,
                                      size: 20,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          faq.category,
                                          style: AppTheme.bodySmall.copyWith(
                                            color: AppTheme.primaryColor,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          faq.question,
                                          style: AppTheme.bodyMedium.copyWith(
                                            fontWeight: FontWeight.w600,
                                          ),
                                          maxLines: isExpanded ? null : 2,
                                          overflow: isExpanded
                                              ? TextOverflow.visible
                                              : TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Icon(
                                    isExpanded
                                        ? Icons.expand_less
                                        : Icons.expand_more,
                                    color: AppTheme.primaryColor,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          if (isExpanded) ...[
                            const Divider(),
                            const SizedBox(height: 12),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                faq.answer,
                                style: AppTheme.bodyMedium.copyWith(
                                  color: AppTheme.textSecondary,
                                  height: 1.6,
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                TextButton.icon(
                                  onPressed: () {
                                    _showFeedback(context);
                                  },
                                  icon: const Icon(Icons.thumb_up_outlined,
                                      size: 16),
                                  label: const Text('Hữu ích'),
                                ),
                                const SizedBox(width: 8),
                                TextButton.icon(
                                  onPressed: () {
                                    _showFeedback(context, isHelpful: false);
                                  },
                                  icon: const Icon(Icons.thumb_down_outlined,
                                      size: 16),
                                  label: const Text('Không hữu ích'),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  );
                },
              ),

            const SizedBox(height: 24),

            // Contact Support Section
            CustomCard(
              color: AppTheme.primaryColor.withOpacity(0.05),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Không tìm thấy câu trả lời?',
                    style: AppTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Liên hệ với đội hỗ trợ của chúng tôi',
                    style: AppTheme.bodyMedium.copyWith(
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: AppTheme.borderColor),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildSupportItem(
                          icon: Icons.phone_outlined,
                          title: 'Hotline',
                          subtitle: '1900 1234 (8:00 - 17:00)',
                        ),
                        const SizedBox(height: 16),
                        _buildSupportItem(
                          icon: Icons.email_outlined,
                          title: 'Email',
                          subtitle: 'support@salonmanager.com',
                        ),
                        const SizedBox(height: 16),
                        _buildSupportItem(
                          icon: Icons.access_time_outlined,
                          title: 'Live Chat',
                          subtitle: 'Sẵn sàng hỗ trợ 24/7',
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildContactButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            children: [
              Icon(icon, color: AppTheme.primaryColor, size: 20),
              const SizedBox(height: 4),
              Text(
                label,
                style: AppTheme.bodySmall.copyWith(
                  color: AppTheme.primaryColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSupportItem({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Row(
      children: [
        Icon(icon, color: AppTheme.primaryColor, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTheme.bodyMedium.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: AppTheme.bodySmall.copyWith(
                  color: AppTheme.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _showFeedback(BuildContext context, {bool isHelpful = true}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isHelpful
              ? 'Cảm ơn bạn đã cho biết câu hỏi này hữu ích!'
              : 'Chúng tôi sẽ cải thiện nội dung trợ giúp',
        ),
        backgroundColor:
            isHelpful ? AppTheme.successColor : AppTheme.warningColor,
        duration: const Duration(seconds: 2),
      ),
    );
  }
}
