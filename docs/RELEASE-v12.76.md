# Catalog 12.76

Magnet và Arcsteel Magnet vật lý dùng vòng hoạt ảnh cùng controller hiệu ứng gốc. Khói bám xương Exhaust theo công thức của `Util.RigidConstraintFix`; bản lưu skin bỏ weld ghim khói vào Handle. Khi Apply ngoại hình, phần hiển thị giữ các lần bật/tắt emitter từ controller gốc thay vì ép `Enabled=false` rồi giữ một trạng thái cũ.

Kiếm và Skull Guitar đang cất nhận đúng cơ thể hiển thị của skill Lightning dù tên model đổi theo từng lần cast. Những cơ thể cũ không còn gắn với Tool đang cầm được bỏ qua. V2/V3 Dark Blade dùng joint cầm đã quan sát trong game, chuẩn hóa theo kích thước HumanoidRootPart; V1 giữ attachment cũ. Góc cất dự phòng được chỉnh dốc xuống lưng.

Magnet vật lý được đóng gói để tải theo từng trái từ GitHub và cache trên máy, nâng số mẫu đã đóng gói lên 50.

Balance/Gift 12.70, thiết lập Auto Execute và các skill khác được giữ nguyên.

## Giới hạn

- Chưa tìm được model Dragon East vật lý đủ xác minh là bản gốc. Mục này tiếp tục báo thiếu model; không gán Dragon cũ, West hay mẫu chalice thay thế.
- Joint cầm Dark Blade được đo từ vũ khí thật; vị trí cất dự phòng vẫn dựa vào attachment lưng, chưa có dummy cất gốc để xác nhận hoàn toàn. Joint native đã stream được ưu tiên.
- Các phép kiểm tra hoạt ảnh, hiệu ứng và vòng đời không cấp quyền sở hữu, sát thương hay giao dịch trên server.

Kết quả kiểm chứng nằm trong [revision76-check-2026-12-13.json](../data/revision76-check-2026-12-13.json).
