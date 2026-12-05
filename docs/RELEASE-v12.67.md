# Catalog 12.67

- Dragon (East) nằm trong Fruits. Quan hệ với Dragon gốc vẫn được giữ cho Permanent/Trade.
- 49 model Fruit/Skin đã xác minh nằm trong `assets/fruits/`, tải riêng từng trái từ GitHub rồi giữ cache trên máy. Không tải toàn bộ thư viện lúc khởi động.
- Lưu và khôi phục thêm tộc, màu cánh Draco, ô điều khiển và ô trạng thái cùng cài đặt Avatar hiện có. Bản sao dự phòng giữ cài đặt khi file chính hỏng.
- Avatar → Hiệu ứng → Trạng thái có ô mã cấu hình và nút **Xuất mã / Nhập mã**. Xuất trên máy cũ, dán rồi nhập trên máy mới và chạy lại script. Mỗi máy vẫn cần cài `potassium_autoexec.luau` một lần.
- Loader giữ cache bản đã biên dịch được để bỏ lượt tải client lớn khi chạy lại. Autoexec dùng loader này; khôi phục đợi nhân vật sẵn sàng.
- Clone Spawn chọn độc lập Draco/Shark, luôn đeo Skull Guitar và chọn Dark Blade V1/Midnight Blade. Không tiếp tục đồng bộ trang bị từ nhân vật người chơi.
- Ẩn phụ kiện tộc cũ trên cả nhân vật, model Avatar và model combat khi đổi tộc.
- Dark Blade V1/V3 hiển thị Mastery 563 và một sao trong kho, đồng thời Tool preview có Level 563. Gỡ preview trả lại dữ liệu thật và giữ cập nhật mới từ server.
- Dáng giữ Skull Guitar dùng animation native với ưu tiên trên chuyển động avatar; không đổi M1/Z/X.
- Sửa Equip bị lỗi `ColorMap` ở callback UI bằng các thuộc tính SurfaceAppearance Content được phép đọc trên client.

## Kiểm chứng

Build và 9 bài kiểm tra Python thành công. Đã kiểm tra các module Luau, nạp 49 model với cache trống, cache nóng không tải lại, dựng bốn tổ hợp trang bị clone, Equip V1/V3 và Guitar từ callback UI, dọn Shark → Draco và vòng xuất/nhập cấu hình. Kết quả tổng hợp: `data/revision67-check-2026-12-05.json`.

## Giới hạn

Chỉ là hiển thị cục bộ, không cấp vật phẩm hoặc thay đổi tiến trình thật. Chưa có mẫu đã xác minh cho Magnet thường và Dragon (East); việc phân loại lại không tạo thêm model. Chưa thử trên máy vật lý thứ hai hoặc đăng nhập lại để đo thời gian autoexec. Chưa kiểm tra toàn bộ đường đi tới ghế của Clone Spawn trong lượt này.
