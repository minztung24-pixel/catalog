# Catalog 12.107

- People sử dụng dữ liệu nối vào PlayerList và popup hồ sơ sẵn có của game. Hàng bản sao được xếp theo Bounty/Honor và cộng tổng đúng phe; tên đầy đủ, username và avatar lấy từ tài khoản đã xác minh. Biểu tượng sao băng dùng sprite Star gốc.
- Mỗi bạn có nút Tích xanh BẬT/TẮT, sử dụng ảnh VerifiedBadgeNameIcon có sẵn trong Roblox. Đây là hiển thị cục bộ của bản sao.
- Trong Thông số bạn → People có ô Level nhập số nguyên từ 1 đến 1000000 và danh sách nền hồ sơ có ảnh xem trước. Danh sách đọc trực tiếp ProfileBackgrounds của game (23 nền trong phiên kiểm tra); Level và BackgroundIndex được truyền cho popup gốc. Lựa chọn lưu riêng cho bạn 1/2.
- Lightning có lựa chọn riêng Tắt / Blue / Purple cho từng bạn, được lưu cùng thông số bản sao. Apply không còn lấy skin từ trái hoặc hiệu ứng người chơi đang trang bị. Passive gốc có palette và vòng đời riêng.
- Giữ Apply và thêm Xóa bạn 1 / Xóa bạn 2. Xóa chỉ dọn bản sao và tác vụ tải của bạn đó, giữ username và cấu hình để Apply lại; bạn còn lại được giữ nguyên.
- Các nút View Profile / Examine của popup dùng đúng tài khoản đã xác minh. Friend Request / Block không thực hiện hành động tài khoản cho một bản sao cục bộ; người thật trong danh sách vẫn dùng luồng gốc.

## Kiểm tra

9 kiểm tra build Python và 14 bộ Luau đã qua. Đã thử Xóa/Apply lại với Purple Lightning, giữ cấu hình và bản sao còn lại, tên đầy đủ, thứ tự native People, sao băng, tích xanh, Level 2810 và nền Christmas Night. Popup gốc có đủ Level / Bounty / Crew; ảnh Background đúng tài nguyên do ProfileBackgrounds cung cấp.

Các tính năng mô phỏng chỉ hiển thị trên máy chạy script. Haki V2 vẫn được gỡ. Chromatic tiếp tục dùng bộ hiển thị gốc; giới hạn thiếu model vật lý gốc cho bảy skin ngoài Daydream Portal của 12.106 vẫn còn, không dựng UI hay model thay thế.
