# Catalog 12.112

- Bổ sung model trái vật lý Frostbound (1771, skin 1780) và Dragon (North) (1777) từ các Tool đã có trong phiên người dùng cung cấp. Không dùng model rồng biến hình thay cho trái cầm tay; không tạo thêm Permanent hay thay ID moveset.
- Lưu RBXM kèm metadata JSON trong assets/fruits. Bộ tải FruitArchive hiện có tải theo từng trái, khôi phục chính xác dữ liệu rig/visual, xác minh kích thước và kiểm tra cấu trúc trước khi sử dụng. Không cần chạy lại script nguồn để lấy model khi có Catalog và các Roblox asset tham chiếu tải được.
- Mỗi trái có 7 MeshParts, 16 Bones, 7 Motor6Ds, 12 Beams và animation Idle. Frostbound giữ 7 SurfaceAppearances cùng 16 ParticleEmitters; North giữ 19 ParticleEmitters. Dùng animation có sẵn trong model (96835061819522), đã kiểm tra track dài 4 giây và đang phát khi cầm.
- Các bản lưu chỉ có visual/rig; loại code, remotes, sounds, interaction prompts, tag và giá trị runtime theo sanitizer hiện có. Không sửa Tool/template nguồn.
- Không thay đổi clone, Profile, Last Seen, Gifts, Titles hay các tính năng của 12.111. Các model Chromatic khác chưa được bổ sung trong đợt này.

## Giới hạn nguồn North

Tool mà script nguồn gắn tên Dragon (North)/ItemId 1777 có màu cam và dùng hình học cùng họ Frostbound, khác mẫu xanh-vàng trong icon người dùng gửi. Đã kiểm tra lại sau khi người dùng chọn/cầm North trong script nguồn: vẫn là model cam. Bản cập nhật giữ nguyên model được cung cấp, không tô lại hay khẳng định đây là model North gốc đúng thiết kế của game.

## Kiểm tra

9 kiểm tra build Python đã qua. 3 bộ Luau FruitArchive, FruitModels và NorthFruitPortable đã qua: lưu/tải lại, so sánh metadata visual/rig, tải mới không có capture index và không đọc Tool trong phiên, tái sử dụng cache sau khi tạo lại loader, từ chối download thiếu byte. Đã thử equip từng bản lưu trên tay nhân vật: có joint nối tay, đủ mesh/hiệu ứng và trạng thái animation Ready với track đang chạy. Bản thử được dọn và khôi phục Tool đang cầm ban đầu.
