# Catalog 12.81

Thay renderer Gift thường và Gift Plus bằng `anime-pixel-legends/src/Prompt.luau`, đổi tên ScreenGui cho Blox Catalog. Giữ bảng chọn người nhận và trạng thái Processing của Blox Fruits. Hộp thoại thường có lựa chọn Plus; lựa chọn này cập nhật giảm giá mô phỏng và tạo lại báo giá, không trừ tiền. Bảng Plus có giá gốc gạch ngang, số tiền tiết kiệm, chi tiết Subtotal/Savings/Total và thông báo hoàn tất. Các guard chống Buy sớm, báo giá thay đổi và trừ tiền hai lần được giữ.

Spinner dùng đúng ID skin đã chọn. Kết quả ngẫu nhiên và quà mốc cùng nằm trong danh sách thưởng. Sau khi đóng Spinner, thông báo game liệt kê tổng số từng skin, gồm cả quà mốc, một lần. Chỉ chuẩn bị màn model cho độ hiếm Rare/Legendary/Mythical; Common/Uncommon giữ thẻ kết quả. Model nguồn có ItemId khác skin được từ chối.

Nối model đã chuẩn hóa của Catalog vào `__ReplicatedSpinnerInstances` theo DebugLabel gốc. Bản sao chỉ chứa tài nguyên trình bày, có PrimaryPart và __Size, không sửa nguồn. Adapter giới hạn trong phiên Spinner mô phỏng giải quyết lazy require ở PreviewModel; đóng hoặc lỗi khôi phục các phương thức gốc và dọn bản sao.

Đã kiểm tra:

- 7 bộ Luau: NativeGacha, NativeGachaCheckout, NativeShop, SessionSettings, SpinProgress, SpinReveal, RobloxPrompt.
- 9 kiểm tra Python về tạo danh mục và đóng gói.
- Trong game, skin Werewolf (Tiger) đã có model lưu: hiện model, tên, tia sáng gốc; đóng màn thưởng hiện đúng tên và `(1x)`. Đây là kiểm tra renderer, không phải kiểm chứng model Winter.
- Gift mẫu Toxic Bundle: giao diện thường 4,999; Plus 4,500, tiết kiệm 499; hoàn tất đúng một lần. Mẫu không gọi mua thật, không thay số dư hoặc kho đang lưu.
- Pool đang lưu vẫn đúng 8 skin Winter: Bluesteel Rocket, Requiem Eagle, Moonstone Ice, Sundown Dark, Daydream Portal, Snow Leopard Tiger, Ravenous Venom, Frostbound.

**Phần chưa hoàn thành:** phiên game và kho nguồn chưa có model vật lý của năm skin Winter cần màn nổi bật: Sundown Dark, Daydream Portal, Snow Leopard Tiger, Ravenous Venom, Frostbound. Hiện các skin này có đúng dữ liệu/icon/kết quả/thông báo, nhưng chưa có màn model 3D tương ứng. Không dùng model Werewolf hay trái gốc để thay thế. Khi có Tool hoặc bản preview thật của đúng skin, watcher/model archive hiện tại có thể lưu nguồn cho renderer. Model trái Dragon (North) gốc cũng vẫn thiếu như bản 12.80.

Mọi báo giá, số dư, gift và phần thưởng trong Catalog là mô phỏng cục bộ. Mã phát hành gồm `client.lua`, `load.lua`, các module và bản đóng gói Studio; xem phần chưa hoàn thành ở trên trước khi kiểm tra màn model Winter.
