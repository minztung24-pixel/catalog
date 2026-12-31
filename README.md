# Catalog

Bản **12.112** lưu và bổ sung hai model cầm tay từ phiên người dùng cung cấp: Frostbound và Dragon (North). Có tải model tự động qua Catalog, giữ rig/hiệu ứng và chuyển động. Dragon (North) giữ nguyên bản màu cam của script nguồn; chưa phải mẫu xanh-vàng trong icon. Giữ các tính năng 12.111. [Chi tiết](docs/RELEASE-v12.112.md).

Giao diện quản lý danh mục và xem trước hiển thị trên client.

## Chạy bản 12.106

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/minztung24-pixel/catalog/main/load.lua?v=12.106"))()
```

Loader lấy bản 12.106 từ GitHub và lưu cache riêng theo phiên bản khi trình chạy hỗ trợ đọc/ghi file. Có thể chạy trực tiếp `client.lua`.

P hoặc Hide · P ẩn hoàn toàn giao diện Catalog, không để lại nút nổi. Nhấn P lần nữa để hiện bảng. Tools quản lý các tiện ích. Trong Gift, bật ẩn người để ẩn danh sách Server; Global vẫn giữ kết quả tìm kiếm của hệ thống.

Các thay đổi về vật phẩm, ngoại hình, số dư và quà tặng là mô phỏng cục bộ. Chúng không cấp quyền sở hữu hay thực hiện giao dịch thật. 54 mẫu Fruit/Skin đã xác minh tải theo từng trái từ GitHub và lưu cache; các mẫu riêng chưa đóng gói vẫn cần file trên máy.

## Phát triển

Sửa module trong `catalog/`, sau đó build:

```sh
python tools/build_catalog.py
python -m unittest discover -s tests -p 'test_*.py'
```

`client.lua` là bản chạy độc lập. `load.lua` tải bản 12.106 từ GitHub hoặc dùng cache cùng phiên bản. Fruits, Fruit Skins physical và Permanent có nút Add/Equip riêng. Eat có animation và thông báo kích hoạt; Permanent xem trước dùng Mastery MAX. Bản 12.36 sửa lỗi model đang có bị báo No model khi Equip từ UI. Thêm Treasure Trade ở 12.37: dấu + hiện fruit đang có trong kho; đối phương điều khiển từ tab Trade. Bản 12.38 sửa nền ngoài, nhạc và viền theo nhạc; hiện danh sách fruit để Add vào offer trước khi Accept. Bản 12.39 tách Fruits/Skins, thêm Remove, đề xuất chỉ fruit thường, thông báo và bộ đếm lượt mô phỏng. Bản 12.40 đề xuất tổ hợp fruit thấp, thêm từng trái cách 0,75 giây, đồng bộ đồ mặc của bản sao và sửa body bạn 1/2. Bản 12.41 giữ Catalog hiện cạnh Trade, dùng đúng Display Name và thêm Clone Spawn chạy đến ghế đối diện rồi ngồi xuống trước khi mở Trade. Bản 12.42 mặc định giao diện gọn với nút Full/Mini và phím P; Cancel chỉ bỏ Ready, Hủy Trade riêng; clone đúng avatar, hiện thông tin và rời ghế sau khi trade xong. Bản 12.43 thêm đi lòng vòng sau trade, thông tin hai phe và chat cục bộ: mỗi trade thành công dùng đúng một dòng lưu theo thứ tự. Bản 12.44 sửa khoảng cách bảng tên, Display Name bị che và đoạn tới ghế/ngồi của clone. Bản 12.45 thêm Permanent/Premium vào Trade, tách quyền Permanent thật khỏi số lượng kho và giữ Tool/skill gốc. Chi tiết và giới hạn: [12.45](docs/RELEASE-v12.45.md).


Bản cục bộ 12.51 căn chân sau Apply và rig cáo Kitsune, gắn đuôi theo thân hiển thị và sửa camera physical Buddha/Kitsune. Mẫu tộc đã quét được giữ qua reload; chưa đủ model V4 của bảy tộc. Cách chạy, kiểm chứng và giới hạn: [12.51](docs/RELEASE-v12.51.md).

Bản cục bộ 12.52 thêm nút Skin cho Galaxy + Permanent Kitsune, ngoại hình Galaxy và M1/skill local; hotbar đổi đúng icon/tên skin. Cách dùng và kiểm chứng: [12.52](docs/RELEASE-v12.52.md).

Bản phát hành 12.53 sửa đúng icon đầu cáo Permanent Galaxy theo sprite khi trang bị, giữ riêng icon trái physical. [Chi tiết](docs/RELEASE-v12.53.md).

Bản 12.57 bổ sung preview Permanent Arcsteel Magnet, sửa V bay/đáp và chuyển động robot; sửa dáng, áo choàng, item và độ nảy thân sau Apply avatar. [Chi tiết và giới hạn](docs/RELEASE-v12.57.md).

Phiên bản GitHub hiện tại: **12.106**. Link `load.lua` ở trên tải bản này.

Bản **12.81** thay Gift thường/Plus bằng renderer từ Catalog Pixel Legends và thêm tổng kết nhận skin sau khi quay. Shop Spin giữ đúng pool tám skin Winter, x1/x3/x10 và mốc thưởng của 12.80. Renderer 3D đã chạy với skin có nguồn; **năm skin Winter Rare trở lên vẫn thiếu model vật lý**, chưa hoàn tất màn 3D tương ứng. [Kiểm chứng và phần còn thiếu](docs/RELEASE-v12.81.md).

Bản 12.63 sửa tab Avatar trống khi có cấu hình cũ, đồng bộ thân/kiếm Dark Blade sau Apply khi đi, nhảy và lướt; chuẩn hóa kích thước sừng Draco. Bao gồm Dark Blade V1/V3, M1/Z/X, haki, lớp bọc và hai màu cánh Draco của các bản 12.58–12.62. [Kiểm chứng và giới hạn](docs/RELEASE-v12.63.md).

Bản 12.64 sửa Dark Blade và Kitsune sau Apply, chồng tộc, T/J/E/R; thêm Godhuman và Skull Guitar M1/skill local, nhận diện Tool thật và lưu model riêng. [Kiểm chứng và giới hạn](docs/RELEASE-v12.64.md).

Bản 12.65 kèm model Draco/Skull Guitar/Dark Blade dùng độc lập, sửa Khôi phục tộc, chọn lại vũ khí và Apply; Dark Blade preview mastery 50. [Kiểm chứng và giới hạn](docs/RELEASE-v12.65.md).

Bản 12.66 sửa Add/Hotbar Dark Blade và Skull Guitar trên tài khoản mới: tải model từ nút giao diện và bổ sung metadata Skull Guitar khi chưa stream. [Kiểm chứng và giới hạn](docs/RELEASE-v12.66.md).

Bản 12.67 thêm model Fruit/Skin tải theo từng trái, xuất/nhập cấu hình, cache loader, trang bị clone độc lập, dọn Shark và Dark Blade 563 + 1 sao. [Cách dùng và kiểm chứng](docs/RELEASE-v12.67.md).

Bản 12.68 đối chiếu Skull Guitar thật để sửa khớp cầm và hiệu ứng chờ; Clone Spawn dùng Draco vàng viền xanh cố định. M1/Z/X giữ nguyên. [Kiểm chứng](docs/RELEASE-v12.68.md).

Bản 12.69 khôi phục hiệu ứng trên cây Skull Guitar khi cầm, giữ khớp cầm mới. [Chi tiết](docs/RELEASE-v12.69.md).

Bản 12.70 đồng bộ chuyển động Skull Guitar, khôi phục hiệu ứng clone và vòng hồi M1 trên ô đàn. [Chi tiết](docs/RELEASE-v12.70.md).

Bản 12.71 lưu Inventory/Visual/Balance, bỏ mục vũ khí Avatar, sửa tỷ lệ Plus/X, Skull Guitar, Galaxy Kitsune và tộc; thêm Lightning/Purple, Sanguine Art, CDK và Triple Dark Blade. [Kiểm chứng và giới hạn](docs/RELEASE-v12.71.md).

Bản 12.72 khôi phục Balance/Gift 12.70, đồng bộ aura, sửa CDK sau Apply và Lightning/Purple, bổ sung đủ ngoại hình Cyborg đang trang bị. [Kiểm chứng và giới hạn](docs/RELEASE-v12.72.md).

Bản 12.73 sửa màu aura Dark Blade/CDK, vị trí cất CDK, Sanguine M1/chuyển động, cánh Cyborg và các pha Lightning/Purple; kiểm tra bằng cách ẩn đồ thật và dùng bản lưu trên cùng tài khoản. [Kiểm chứng và giới hạn](docs/RELEASE-v12.73.md).

Bản 12.74 giữ bốn quả cầu Lightning/Purple khi đổi vũ khí, sửa C và Z/V giữ lâu theo mẫu thật; bổ sung vệt chém M1 CDK, nhả phím nhanh và đồng bộ hoạt ảnh vũ khí. [Kiểm chứng và giới hạn](docs/RELEASE-v12.74.md).

Bản 12.75 sửa di chuyển Lightning Z/F, giữ–thả Sanguine và X CDK; bổ sung các pha Kitsune/Galaxy, đầy đuôi để thử ngay và lựa chọn tộc/kiếm ngẫu nhiên cho clone. [Kiểm chứng và giới hạn](docs/RELEASE-v12.75.md).

Bản 12.76 sửa chuyển động/hiệu ứng Magnet và skin sau Apply, vũ khí theo cơ thể skill Lightning, dáng cầm V2/V3 và vị trí cất Dark Blade; bổ sung model Magnet tải theo từng trái. [Kiểm chứng và giới hạn](docs/RELEASE-v12.76.md).

Bản 12.77 sửa Dark Blade ngừng bám người khi cất, khôi phục vị trí cất cũ và đồng bộ kiếm ngay sau cơ thể hiển thị di chuyển. [Kiểm chứng](docs/RELEASE-v12.77.md).

Bản 12.78 lưu 53 model vật lý đang có (45 Fruit, 8 Fruit Skin), gồm Dragon East, Topaz Diamond và Hellfire Gas; tải lại từ GitHub theo từng mẫu. [Kiểm chứng lưu và nạp lại](docs/RELEASE-v12.78.md).

Bản 12.79: P/Hide · P ẩn hoàn toàn Catalog và hộp con; bỏ nút nổi Catalog · P. Chỉ P mở lại, thao tác Trade đang chờ không tự hiện lại bảng.

Bản 12.82 thêm mua thường qua checkout Catalog, Gift History lưu qua reload và Reset History. Chi tiết và giới hạn: [12.82](docs/RELEASE-v12.82.md).

Bản **12.83** thêm cảnh test Frostbound <Dragon (North)> trong Inventory và Added: M1, Z/X/C/V/F dùng rig, hoạt ảnh và hiệu ứng native; có UI skill, hồi chiêu, Fury và Back. **Trang bị Frostbound để dùng ngay trên nhân vật trong map như Purple Lightning chưa hoàn tất.** Model trái cầm tay và quyền sở hữu thật là phần riêng. [Kiểm chứng và cách dùng](docs/RELEASE-v12.83.md).

Bản **12.84** đồng bộ tám mốc spin giữa thẻ Shop và cửa sổ quay, kể cả khi mở lại hoặc Reset. [Chi tiết](docs/RELEASE-v12.84.md).

Bản **12.85** nhận thưởng mốc 175 rồi bắt đầu chu kỳ mới ở 0/175; lượt dư của gói x3/x10 được cộng sang chu kỳ tiếp theo. [Chi tiết](docs/RELEASE-v12.85.md).

Bản **12.86** sửa dòng tên chiêu Z/X của Dark Blade trong Inventory bằng giao diện gốc. [Chi tiết](docs/RELEASE-v12.86.md).

Bản **12.87** sửa Galaxy bị trống tên chiêu trong Inventory, hiện đúng bộ chiêu Empyrean và các mốc Mastery. [Chi tiết](docs/RELEASE-v12.87.md).

Bản **12.88** tách Skin/On, Equip fruit và Preview cho Frostbound; thêm động tác M1/skill, chuyển dạng và đồng bộ animation di chuyển với avatar gốc. [Kiểm chứng và giới hạn](docs/RELEASE-v12.88.md).

Bản **12.89** bổ sung model Daydream Portal thật: quay trúng hoặc đạt mốc 75 tự hiện màn thưởng 3D, chuyển động và hiệu ứng native. Đã kiểm tra trong Madium; bảy model trái Winter còn lại vẫn thiếu. [Kiểm chứng và giới hạn](docs/RELEASE-v12.89.md).

Bản **12.90** thêm **Avatar → Bản sao → Titles trong game · 216**: tìm kiếm, lọc Admin/Creator/có thể lấy/sự kiện, lưu riêng cho Bản sao và hai bạn. Ba tên STAR còn bị ẩn được ghi theo tài khoản chủ title. [Kiểm chứng và giới hạn](docs/RELEASE-v12.90.md).

Bản **12.91**: Give x1/x3/x10, Gifts/Claimed Gifts đúng luồng nhận và chỉ reset trong script; Apply bạn 1/2 độc lập với phe, Bounty/Honor và title riêng. [Chi tiết](docs/RELEASE-v12.91.md).
