# Catalog 12.100

- Give tạo quà người khác gửi cho mình, gồm Chromatic Box x1/x3/x10 và các sản phẩm Premium/Permanent trong catalog.
- Gifts chỉ hiện quà chưa nhận. Nhận thành công chuyển đúng dòng sang History / Claimed Gifts; giữ đúng người gửi, vật phẩm và lời nhắn. Quà gửi đi chỉ nằm trong lịch sử riêng của script.
- Bộ đếm native cập nhật banner Shop và badge Menu/Shop, dùng 99+ từ 100 quà. Giữ số quà thật có sẵn và phục hồi bộ đếm khi đóng Catalog. Tối đa 1000 quà chờ cục bộ.
- Haki quan sát V2: phím E hoặc Avatar > trạng thái > Haki quan sát V2. Hiện HP, năng lượng nếu game cung cấp, icon/tên trang bị bên dưới; hỗ trợ người chơi, NPC và bản sao. Chỉ đọc dữ liệu đã được game sao chép xuống client và trang bị đã cấu hình cho bản sao.
- Cấu hình riêng bạn 1/2: bounty 10M, 20M, 30M, 40M Admin, 50M Admin; tên nhóm; ảnh nhóm; xem trước; lưu và áp dụng. Nhập ID ảnh Roblox hoặc tên file PNG/JPG trong Workspace của trình chạy. Tên nhóm hỗ trợ tiếng Việt, không cắt hỏng UTF-8.
- Buy Permanent Fruit Shop mở checkout cục bộ đúng vật phẩm/giá và số dư Catalog. Nếu chưa bật Balance/Apply số dư, báo yêu cầu áp dụng; không gọi đường thanh toán thật từ nút này khi Catalog đang hoạt động. Với Permanent đã sở hữu, vẫn giữ thao tác Equip gốc.

Các thay đổi là hiển thị/mô phỏng cục bộ; mức Admin không cấp quyền quản trị. Nút Save không tải file ảnh từ máy lên Roblox.

Kiểm tra: 9 Python build checks và 14 nhóm Luau, gồm Give/History, giới hạn 99+, Premium claim, lưu cấu hình nhóm, Haki clone, checkout và hồi quy kiếm/va chạm. Đã thử native Shop banner 101 quà, nhận quà chuyển History, Buy Permanent Blade trừ đúng 100/thêm một vật phẩm, và bản sao 50M + logo/tên nhóm + Haki trên phiên game thực. Dữ liệu thử đã được khôi phục.

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/minztung24-pixel/catalog/main/load.lua?v=12.100"))()
```
