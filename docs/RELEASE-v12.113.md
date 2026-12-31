# Catalog 12.113

- Đóng gói thêm Bluesteel Rocket (1746), Requiem Eagle (495), Moonstone Ice (1749), Sundown Dark (1752), Snow Leopard Tiger (1743), Ravenous Venom (1769). Pool Winter đủ 8 mẫu khi tính Daydream Portal (1764) và Frostbound (1771) đã có. Tất cả lấy từ model người dùng cung cấp trong phiên đang mở.
- Giữ nguyên archive Daydream đã xác minh. Lưu lại Frostbound và North với trạng thái hiệu ứng được bảo toàn. Template nguồn tạm tắt ParticleEmitter trong kho và dùng HybridTemplateEffectEnabled để bật lại; bản trước bỏ mất cờ này khi xuất. Metadata mới lưu riêng trạng thái boolean, khôi phục thành BloxCatalogEffectEnabled và chỉ áp dụng trên bản sao Catalog.
- Bật hiệu ứng khi cầm/xem thưởng, trả trạng thái cũ khi dừng hoặc đóng. Không bật bừa các emitter chỉ dành cho animation marker. Frostbound giữ đủ 16 emitter và 12 beam; North giữ 19 emitter.
- Màn nhận thưởng dựng lại tư thế từ joint/rigid-constraint trước khi đo bounds; proxy part lưu tại gốc tọa độ không còn kéo kích thước Bluesteel lên hàng trăm stud. Chuẩn hóa hướng từ RootPart, giữ một gốc neo để Motor6D tiếp tục hoạt động, phát idle có sẵn trên bản sao.
- Dùng model đã chuẩn bị cho chính lượt quay khi native replicator còn giữ bản sao cũ. Dọn motion, renderer wrapper và bản sao khi đóng lượt quay. Cache model có revision 113 để thay bản lưu cũ bị mất cờ hiệu ứng mà không xóa kho hoặc cấu hình.

## Kiểm chứng

9 kiểm tra build Python và 8 bộ kiểm tra Luau đã qua. Đã thử tải mới/cache trống, mở lại cache và thay capture Frostbound cũ; đối chiếu dữ liệu visual/rig cho 8 skin Winter cùng North. Các assertion Studio về metadata, bật/tắt hiệu ứng, nguồn không đổi, hướng và tư thế rig đã qua. Phiên thử Studio đã dọn và trả về Edit.

## Giới hạn nguồn

Moonstone và Requiem trong nguồn được cung cấp không có clip idle; giữ đúng model/hiệu ứng sẵn có, không ghép clip của rig khác. North vẫn là biến thể cam từ nguồn, chưa xác minh khớp mẫu xanh-vàng trong icon. Asset tham chiếu cần tải được từ Roblox; Studio có cảnh báo thiếu một số texture dù mô hình hiển thị trong phiên game đã kiểm tra. Thay đổi và phần thưởng là mô phỏng cục bộ.
