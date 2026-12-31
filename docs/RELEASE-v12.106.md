# Catalog 12.106

- Give hiển thị icon và tên từng quà Premium / Permanent bằng đúng sprite / tọa độ atlas của Inventory. Bỏ mục Discounted Permanent Dragon (mục nâng cấp nội bộ, không phải lựa chọn quà riêng).
- Bản sao bỏ cửa chọn Titles và bảng Danh hiệu bạn 1/2, gồm các ô màu / vai trò / độ cao / cỡ chữ của danh hiệu. Tên người, tên nhóm và bảng People vẫn chỉnh riêng.
- Gom đặt / làm mới và xem / điều khiển thành hai hàng. Thông số mỗi bạn có các mục Nhóm Hải tặc và People mở riêng; trường bị ẩn không để lại khoảng trống. Đổi phe, chọn tộc và chọn mức bounty áp dụng ngay; vẫn có Lưu & áp dụng.
- Màu nút phe và tên trên đầu lấy từ Teams của game. Hải quân dùng biểu tượng phe, không lấy ảnh nhóm Hải tặc đã lưu. Nhóm, ảnh và Crew Bounty chỉ xuất hiện khi chọn Hải tặc.
- Dark Blade đơn dùng vị trí trên lưng cho cả Apply và Trade, giữ hai hoạt ảnh kiếm gốc. Triple Dark Blade giữ nguyên vị trí bên hông và sáu hoạt ảnh đã có.
- Apply bạn 1/2 mang theo trạng thái Lightning đang áp dụng: Blue / Purple. Hiệu ứng bốn quả cầu dùng Passive gốc của game, với palette và vòng đời riêng cho bản sao. Không sửa palette của người chơi; xóa / thay bản sao sẽ dọn hiệu ứng.

## Chromatic: đã kiểm tra và phần còn thiếu

Giữ nguyên Spinner, PreviewModel, tên, màu rarity, tia sáng, Next và dãy kết quả do bộ hiển thị gốc của game tạo. Không tự dựng UI Chromatic hay model thay thế.

Đã kiểm tra đủ tám mốc: Bluesteel Rocket 4, Requiem Eagle 6, Moonstone Ice 18, Sundown Dark 25, Daydream Portal 75, Snow Leopard Tiger 100, Ravenous Venom 125, Frostbound North Dragon 175; phần thưởng cộng đúng và quay vòng sau 175.

**Chưa hoàn tất màn 3D cho bảy skin ngoài Daydream Portal.** Trong phiên và thư viện cục bộ đã kiểm tra, chưa có model vật lý gốc của các skin này. Các rig biến hình / hiệu ứng chiến đấu không được dùng thay model trái. Script ghi tên model còn thiếu ở trạng thái sau lượt quay; model gốc được game cung cấp sau này vẫn có thể được cơ chế capture hiện có lưu lại. Không thực hiện mua lượt quay hay gọi remote cấp phần thưởng để lấy model.

## Kiểm tra

9 kiểm tra Python build/package và 12 bộ kiểm tra Luau liên quan đã qua: GivePanel, CompanionProfiles, TripleHipMount, CloneGear, CompanionLightning, SpinReveal, SpinProgress, NativeGacha, GiftRecipients, SessionSettings, ReceivedGifts, TradeActor. Đã nạp 12.106 và xem trực tiếp icon Premium / Permanent, bố cục thông số bản sao và việc gỡ các bảng Danh hiệu. Các thay đổi chỉ hiển thị cục bộ.
