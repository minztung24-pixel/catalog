# Catalog 12.110

- View Profile mở trạng thái loading sẵn có của game trước khi hiện thông tin. Tải trước icon/nền/mesh của hồ sơ, có hủy khi đóng hoặc chuyển hồ sơ; không dựng màn Profile khác và không thay remote GetPlayerProfileData.
- Thông tin tộc của bản sao trong Profile hiện V4. Đây là cấp tiến triển hiển thị cục bộ; giữ model cánh đã có, không cấp tiến triển hay kích hoạt Awakening trên server.
- Kho cấu hình gồm đủ 42 kiếm và 14 súng, không chỉ đếm sáu món Showcase. Bộ đếm gốc hiện 42/42 và 14/14. Sáu món Showcase vẫn chọn độc lập như trước.
- Trong Thông số bạn có mục Skill hồ sơ. Chọn fighting style sẽ cập nhật ô trang bị tương ứng của View Profile, lưu riêng bạn 1/2. Có Godhuman, Sanguine Art và các fighting style khác trong ItemConfig. Lựa chọn này không tự thực thi chiêu.
- Tách hai ô Bounty Hải tặc và Honor Hải quân. People dùng Bounty khi là Pirates, Honor khi là Marines. Player Profile luôn hiện cả hai; đổi phe hoặc bấm preset không ghi đè chỉ số của phe còn lại. Trung lập giữ chỉ số riêng. Cấu hình cũ được chuyển sang trường đúng theo phe, giữ nguyên giá trị cũ.
- Visual Skills và danh sách skill hồ sơ đọc sprite/atlas từ ItemConfig/ImageUtil/Spritesheets của phiên game hiện tại, có fallback bộ icon đã lưu. Skill chưa có icon gốc được ghi rõ thay vì dùng dấu hỏi hoặc ghép icon không liên quan.
- Giữ bộ chọn 216 Titles, nút Xóa bạn 1/2, Apply, hai màu Draco, Lightning riêng từng bản sao, vị trí Dark Blade/Triple và các sửa đổi Gift/Trade trước.

## Kiểm tra

9 kiểm tra Python build và 10 bộ Luau đã qua. Đã thử View Profile từ People, quan sát loading gốc, đóng giữa lúc tải, thay fighting style, đổi phe với Bounty 50M và Honor 12,345,678, kiểm tra dữ liệu lẫn chữ hiển thị V4/14/14/42/42. Cache tên được khôi phục khi đóng. Cấu hình thử được trả về sau kiểm tra.

## Giới hạn còn lại

Trong phiên game đã kiểm tra, Primordial Reign (1263), rip kamui (1191), amaterasu (1175), arena kamui (1235) và một số ability/admin ability chưa cung cấp icon trong nguồn gốc đang tải. Không tự vẽ icon thay thế. Bảy model skin Chromatic ngoài Daydream Portal vẫn chưa có nguồn model gốc; không coi phần này đã hoàn tất.

Toàn bộ thay đổi là hiển thị/cấu hình cục bộ, không sửa kho vật phẩm hay thông số tài khoản trên server.
