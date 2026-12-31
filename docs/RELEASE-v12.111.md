# Catalog 12.111

- Avatar → Bản sao → Thông số bạn 1/2 → Last Seen mở bộ chọn riêng theo kiểu bảng Titles: tìm tên/ID, lọc Sea 1, Sea 2, Sea 3, Thử thách và Khác/sự kiện, phân trang, đánh dấu đang chọn và đặt lại Unknown.
- Danh sách đọc trực tiếp IslandLocationLookup.IdToValue của game. Phiên đã kiểm tra có 72 mục, gồm Unknown. Các khu vực mới/chưa phân loại ở nhóm Khác/sự kiện; không đoán tên địa điểm hoặc tạo ID mới.
- Lưu lastSeenLocation độc lập cho bạn 1/2. Cấu hình cũ tiếp tục Unknown cho tới khi chọn. ID không còn tồn tại chuyển về Unknown khi tải cấu hình; API từ chối ID không hợp lệ khi áp dụng.
- Chỉ đưa LastLocation và quyền hiển thị LocationVisible vào dữ liệu xem Player Profile gốc. Đổi địa điểm cập nhật ngay khi Profile đang mở. Không đổi Titles, tên nhóm, thông tin trên đầu, hàng People hoặc vị trí thực tế của bản sao. Không bật Join Server hay giả trạng thái online.
- Giữ loading gốc, V4, 14/14 súng, 42/42 kiếm, fighting style hồ sơ, Bounty/Honor độc lập, bộ chọn 216 Titles và các sửa đổi trước.

## Xác nhận

9 kiểm tra build Python và 11 bộ Luau đã qua. Đã thử lọc/tìm/chọn/đặt lại trong bảng Last Seen, lưu và tải lại hai bạn với hai địa điểm khác nhau, hủy ID thiếu trong lookup, kiểm tra dọn GUI khi đóng controller. Trong phiên game thật đã xác nhận Player Profile gốc hiện Castle on the Sea, đổi sang Café cập nhật ngay, đặt lại Unknown và giữ nguyên thông tin đầu/People. Đã xem trực tiếp giao diện bộ chọn phân nhóm.

Thay đổi chỉ dành cho hồ sơ hiển thị cục bộ. Các giới hạn model Chromatic và icon skill thiếu nguồn gốc của 12.110 vẫn giữ nguyên.
