# Catalog 12.80 — bản cục bộ

Danh mục được xuất lại từ ItemConfig của Blox Fruits, place 7449423635, version 478: 471 mục thay cho 440. Có Dragon (North), các skin Chromatic Winter mới và các bundle mới. Danh mục Permanent vẫn gồm 46 mục theo dữ liệu game; không tạo mã Permanent chưa có trong ItemConfig.

Equip/Preview nhận controller ToolSkills.Fruit và ToolBackpack mới, đồng thời giữ adapter cho giao diện cũ. Ô hotbar nhận icon ở cây giao diện React mới. Sanguine Art đã hiện bảng skill gốc gồm ba kỹ năng trong kiểm tra trực tiếp; preview Permanent Lightning cũng đã qua kiểm tra.

Gift đọc được cả `Gifting [username] <product> Fruit Skin` và `Storing <product>`, mở bộ chọn người nhận của game và dùng hàng đợi thông báo mới khi đường Notification cũ không chạy. Checkout giữ kiểm tra chờ Buy, số dư, người nhận và giá; hủy hoặc thay đổi lựa chọn không trừ tiền. Tự mua hộp Chromatic Winter sẽ xếp lượt quay sau khi đóng thông báo mua xong. Gift sang người khác chỉ là mô phỏng thông báo và bản ghi cục bộ.

Tab **Shop Spin** thay **Gift Perm**, gom các nút Open Shop/Open Spin, số dư hiển thị, Plus 10%, x1/x3/x10, chỉnh tỷ lệ và reset. Bộ chỉnh tỷ lệ có tìm fruit/skin, khôi phục mặc định và chuẩn hóa tổng về 100%. Tổng tỷ lệ phải bằng 100%; mục 0% không được chọn. Tỷ lệ được lưu cùng thiết lập. UI quay dùng Spinner có sẵn của game. Bộ nhận nút mua khớp ItemConfig id của giao diện React mới và chỉ nhận hộp Winter; không gán pool Winter cho hộp Magnet. Không gọi API mua hoặc quay thưởng trên server. Số dư, kết quả và vật phẩm được thêm đều là mô phỏng trên client.

Tổng lượt quay được lưu cùng phiên và đồng bộ vào bộ đếm Bonus trên UI Winter. Các mốc 4, 6, 18, 25, 75, 100, 125, 175 cộng vật phẩm tương ứng, mỗi mốc một lần trong một chu kỳ. Phần thưởng mốc được cộng thêm vào kết quả ngẫu nhiên; một lượt x10 có thể vượt nhiều mốc. `Reset milestones` đưa tiến độ về 0 và giữ vật phẩm. Không cho reset khi đang xác nhận hoặc đang quay. Các nhãn tiến độ và tỷ lệ gốc được khôi phục khi tắt mô phỏng hoặc đóng Catalog.

Kiểm chứng đã thực hiện:

- 9 bài kiểm tra Python cho bộ tạo dữ liệu và đóng gói đều qua.
- Năm bộ Luau `NativeGacha`, `NativeGachaCheckout`, `NativeShop`, `SessionSettings`, `SpinProgress` đều qua trong fixture tạm tại Studio; không lưu thay đổi vào place. Có kiểm tra hoàn tác khi thêm vật phẩm thất bại, lưu tiến độ, tránh nhận trùng mốc và khôi phục nhãn native.
- Kiểm tra trực tiếp trước khi đổi phiên: bảng Sanguine Art có ba skill, preview Permanent Lightning hoạt động, thông báo gốc hiển thị, Spinner chạy một lượt và trả kết quả cục bộ. Môi trường hàm native được khôi phục sau lời gọi trình bày.
- Đã kiểm tra trực tiếp đủ x1/x3/x10 bằng Spinner gốc sau khi thêm mốc thưởng: đúng 1/3/10 kết quả ngẫu nhiên và cộng thêm đúng quà khi vượt mốc 4 hoặc 6.
- Kiểm tra trực tiếp 3→4: nhãn game đổi 3/4→4/4, nhận một kết quả ngẫu nhiên và một quà mốc. Reset đổi về 0/4, giữ cả hai vật phẩm; reset khi đang quay bị chặn.
- Đã kiểm tra sáu nút mua Winter trên Shop và màn hình preview: bản mô phỏng tạm thay nút gốc trong lúc bật. Checkout x3 đọc đúng giá 575, giảm Plus còn 518, chỉ trừ một lần; Buy sớm bị chặn. Mua xong và đóng xác nhận mở Spinner gốc.
- Kiểm tra bằng chuột thật: tab Shop Spin hiện đầy đủ điều khiển, bảng chỉnh tỷ lệ mở được và tìm Frostbound lọc đúng skin.

Model cầm tay Dragon (North) **chưa được bổ sung**. Phiên đang mở không có Tool thật hoặc bản preview vật lý mang ItemId 1777; người dùng xác nhận chưa có trái thật. Tài nguyên biến hình North Dragon không thay thế cho model trái cầm tay. Những mục thiếu nguồn vẫn hiện `No model`. Bộ 53 model đã đóng gói trước đó được giữ nguyên.

Chưa đẩy bản này lên GitHub. Dùng `client.lua` để xem bản mã đầy đủ tại workspace; `load.lua` đã chuẩn bị tên cache 12.80 cho lần phát hành tiếp theo.
