# Catalog 12.114

- Sửa riêng Daydream Portal (1764) không hiện trong màn nhận thưởng của Catalog/Pixel Blox. Cache capture trên máy có các mảnh ở sai tọa độ, làm bounds màn thưởng phình tới khoảng 427 × 1570 × 181 stud; camera lùi xa đến mức không thấy model.
- Giữ nguyên binary Daydream đã xác minh, thêm revision 114 cho metadata và manifest. Loader bỏ qua capture cũ chưa có revision phù hợp, dùng cache riêng 1764-114 và không xóa bản lưu cũ.
- URL tải model/metadata nhận revision theo từng item. Daydream dùng v=114; các model revision 113 tiếp tục dùng v=113. Tránh nhận metadata cũ từ HTTP cache sau khi sửa manifest.
- Requiem Eagle (495) và Snow Leopard Tiger (1743) chưa có model thưởng đúng đã xác minh trong nguồn được cung cấp. Không dựng phần thưởng 3D của hai mẫu này; icon/kết quả, tỉ lệ quay và số lượng trong kho vẫn giữ nguyên. Các model khác và rig solver của 12.113 không đổi.
- Lightning có khóa hồi chiêu dùng chung cho phím và nút kỹ năng, thanh hồi cùng số giây trên UI hiện tại. X/C/V lấy dữ liệu cooldown có sẵn và hệ số preview; khi dữ liệu Z/F bằng 0, dùng thời gian preview Z=6s và F=3s để không dùng liên tục. Đây là thời gian mô phỏng cục bộ, không thay đổi cooldown server.
- Thu hồi UI override khi ngừng preview. Chỉ cập nhật nhãn khi số giây thay đổi để không dựng lại UI khi đang rảnh.

## Kiểm chứng

9 kiểm tra Python và 12 bộ Luau đã qua, gồm cache Daydream, model, reward selection, cooldown Lightning, vòng đời FX và chuyển động. Daydream hiện đủ 5 MeshPart trên viewport, bounds nhỏ hơn 10 stud và idle đang phát. Hai reward chưa đúng không gọi bộ nạp model và vẫn cộng kết quả cục bộ. Kiểm tra Lightning xác nhận từ chối dùng lại trước hạn, cho dùng sau hạn, hiển thị số giây/alpha và trả UI gốc khi đóng. Không có giao dịch hay cấp thưởng server trong thử nghiệm.
