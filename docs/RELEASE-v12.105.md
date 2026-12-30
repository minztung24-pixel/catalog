# Catalog 12.105

- Give có các vùng riêng cho xác minh, Gifts / History, chọn quà và quà chưa nhận. Danh sách quà cuộn trong khung, không đè nút hoặc cuộn camera. Loại bundle 2025 khỏi danh sách chọn quà Give.
- Sau khi xác minh username, Join Server thêm người đó vào danh sách Server trong Shop Gift. Leave Server bỏ người đó khỏi danh sách này.
- On Global là công tắc độc lập: bật để hiện thêm người đã xác minh trong Global với biểu tượng bạn bè của giao diện gốc; tắt để ẩn và bỏ chọn người đó. Tìm kiếm vẫn lọc đúng username / display name.
- Dùng dòng người nhận do giao diện Shop Gift gốc tạo: giữ avatar, tên, chọn người nhận và ô ghi chú. Không tạo dòng trùng với người đang có trong danh sách. Dòng đã thêm được giữ khi bật ẩn người Server thật.
- Lưu lựa chọn Server / Global theo từng username đã xác minh. Cấu hình cũ vẫn đọc được.

## Cách dùng

Give → nhập username → Xác minh → Join Server. Người đó chỉ hiện ở Server; bật On Global nếu muốn hiện thêm trong Global. Hai công tắc không thay đổi danh sách quà đã nhận / lịch sử.

Các thay đổi chỉ hiển thị cục bộ. Join Server không chuyển máy chủ và On Global không gửi yêu cầu kết bạn thật.

## Kiểm tra

9 kiểm tra Python build/package và 5 bộ kiểm tra Luau: GivePanel, GiftRecipients, SessionSettings, ReceivedGifts và GiftMask. Thử trực tiếp với Zenith_VFX đã xác nhận Server riêng, Global bật/tắt, biểu tượng bạn bè, avatar và thao tác chọn người nhận trong Shop Gift gốc; không thực hiện mua hoặc gửi quà. Đã kiểm tra cuộn Give và giữ nguyên bản sao đang có trong cảnh.
