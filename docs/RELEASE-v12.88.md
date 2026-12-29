# Catalog 12.88

Frostbound có ba thao tác riêng: Skin/On bật hoặc tắt skin Permanent, Equip đi theo luồng cầm fruit physical, Preview mở cảnh xem thử. Skin Permanent dùng hotbar và bảng skill native, kèm animation đánh, giữ/nhả chiêu và chuyển dạng trong map. Thân hiển thị đồng bộ animation di chuyển của avatar gốc. Trạng thái Lightning trước đó được tạm ngưng khi áp dụng Frostbound và khôi phục khi bỏ skin.

Skin tải tài nguyên Dragon2 qua preview native nếu phiên mới chưa có các module FX. Sửa payload Height của chiêu X và tùy chọn xuất model không tương thích Madium. Bản cập nhật là mô phỏng cục bộ; không cấp quyền sở hữu hay sát thương server.

Đã chạy live 10 trường hợp animation: M1/Z/X/C/F/V dạng người và Z/X/C/F dạng North. Các lượt này ghi nhận track animation tiến thời gian và Motor6D/Bone chuyển động. Đã kiểm tra vòng đời Equip/Unequip, đổi dạng và khôi phục trạng thái cũ trước phần bổ sung animation; các bộ NativeAbilities, SessionSettings và 12 bộ Shop/Gift/Spin cũng đã qua. Build và 9 kiểm tra Python đã qua sau thay đổi cuối.

Lượt ghi di chuyển xác nhận animation chạy đồng bộ với nguồn. Q/lướt riêng và khả năng cầm model fruit physical Frostbound vẫn chưa xác nhận đầy đủ. Bản này giữ nút Equip và báo lỗi từ luồng model hiện có nếu thiếu nguồn; không thay model khác để giả là Frostbound. Không coi các mục này đã hoàn tất chỉ vì nút đã hiện.
