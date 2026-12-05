# Catalog 12.68

- Skull Guitar preview dùng chuyển động `Motor6D.Transform` của khớp gắn đàn gốc. Nếu không có Tool thật đã stream, preview tạo khớp cùng tên và cấu trúc để animation native điều khiển.
- Tắt ParticleEmitter/Beam/Trail/Light bật sẵn trong template khi đàn ở trạng thái chờ, khớp cây thật đã đối chiếu. Không đổi dữ liệu model nguồn hoặc mã M1/Z/X.
- Clone Spawn luôn dùng Draco vàng viền xanh theo bảng màu `DracoWings.Green` của game. Kiếm vẫn chọn Dark Blade V1 hoặc Midnight Blade; gun vẫn là Skull Guitar.
- Phần chọn tộc của người chơi và clone dùng chung hàm áp màu hiện có.

## Kiểm chứng

Đối chiếu trực tiếp với Skull Guitar thật ở ba thời điểm của animation cầm: sai lệch vị trí dưới 0,002 stud và không lệch góc. Kiểm tra nhánh không có Tool thật, Equip qua callback UI, hiệu ứng chờ và màu cánh của cả hai lựa chọn kiếm. Các kiểm tra module và build qua; xem `data/revision68-check-2026-12-05.json`.

Chưa kiểm tra trên máy thứ hai hoặc toàn bộ đường đi tới ghế của Clone Spawn trong lượt này.
