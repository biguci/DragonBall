# Offline Preview0.3 — Buff, phân thân và vật phẩm

Bản thử offline màn hình ngang, dùng scene riêng `Assets/Scenes/OfflinePreview.unity`. Đây là bản port chơi thử, chưa phải full game khôi phục nguyên bản. Giữ nguyên hai save profile của 0.1.

## Chơi thử

1. Trong **Đội hình**, chọn nhân vật đã sở hữu, chọn vị trí rồi bấm **Thực hiện** để xếp đội.
2. Mở **Màn chơi**, chọn màn 2000 hoặc màn đã mở, bấm **Thực hiện**. Vào trận tốn thể lực; đội tự di chuyển và ra đòn. Nút chân dung yêu cầu kỹ năng nộ; có thể bật/tắt tự dùng nộ.
3. Sau kết quả thắng, nhận một sao hoàn thành, vàng và EXP đội từ bản ghi màn; tiến trình lưu cục bộ. Bấm **Thoát trận** để về menu.
4. **Shop**: chọn món rồi **Thực hiện** để mua một món. Bảng 32 món giữ giá/cấp mở/giới hạn gốc. Làm mới lúc 0h, 9h, 12h, 18h, 21h theo giờ máy.
5. **Kho**: chọn chế độ sở hữu/tất cả để xem889 bản ghi. Chọn nhân vật trong Đội hình trước khi dùng bình EXP hoặc mặc đồ. Chọn vật phẩm rồi **Thực hiện** để dùng/mặc/tháo. Có bình EXP, thể lực, năng lượng mạo hiểm, viên trang bị, túi phù văn/tinh hoa, kẹo anh hùng với80 ánh xạ ID gốc, ghép mảnh đủ số lượng, thẻ tiến giai và sáu vị trí trang bị. Nút **Ô khảm** chọn ô1–15 (ô13–15 dành cho tinh hoa), sau đó chọn món và **Thực hiện** để khảm/tháo; tinh thể dùng ô theo modulo3. Nút **Dùng món chọn nâng tinh hoa** tiêu một nguyên liệu theo bảng EXP gốc. Món chưa có thao tác được giữ lại, không trừ khỏi kho.
6. **Ngoại hình**: chọn nhân vật để xem mô hình Spine và toàn bộ tên animation có trong asset, gồm idle/move/skill/damage/die/victory nếu nhân vật có. Đây là màn xem mô hình; chưa phải hệ thống sở hữu trang phục.

## Kiểm tra thực tế

- Unity 6000.6.7f1: 198 kiểm tra nội dung/giao dịch, 87 trận fixture (86 nhân vật ở cấp 60 và trận campaign seed), sáu loại nút hiệu ứng; exit 0. Fixture cấp 60 dùng save riêng và không tăng cấp hồ sơ chơi.
- Play Mode thật: 16 kiểm tra, bao gồm mở shop, vào đánh, thắng, lưu sao và quay lại menu; exit 0.
- Spine: đọc đủ 241 file và lấy mẫu 1.209 animation, 399.271 đỉnh hữu hạn, không lỗi. Runtime upstream và license ghi tại `THIRD_PARTY.md`.
- Kiểm tra C# độc lập: MoonSharp21, slot15, pure54, settlement24, summon27 và combat content25 đạt. State integration137 vẫn được yêu cầu trước export.
- Ảnh render Editor: `reports/offline-battle-0.2.png`, `reports/offline-shop-0.2.png`, `reports/offline-appearance-0.2.png`. Chưa quan sát trên iPhone thật.

## Phần còn thiếu

Bản0.3 đã xử lý các lệnh từng xuất hiện trong fixture0.2: `atkcount`, `bullettime`, `dmgcount`, `dmgcountaddhp`, `dmgrebound`, `actorclone`. Buff làm mới thời hạn không cộng dồn chỉ số; lần định kỳ tại đúng thời điểm hết hạn vẫn chạy. Thêm lá chắn có dung lượng dùng qua nhiều đòn, giảm sát thương, hồi sinh có giới hạn, biến hình Buu và hoàn trả mô hình khi hết buff. Phân thân dùng định nghĩa nhân vật ẩn có thật và nhận70% HP/công của chủ. Chiêu cuối Vegito có ba lần đánh và spotlight tạm dừng đồng hồ; đạn dùng bone đầu/cuối và tốc độ từ dữ liệu.

Vẫn thiếu một số lệnh buff/kỹ năng chuyên biệt, đầy đủ thông số hạt cfg152, UI Navigation gốc, tab shop khác, thao tác chế tạo/nâng cấp chuyên biệt và chấm thêm sao gốc. Texture `a` chưa có trong Resources và một số tham chiếu FX thiếu. Không dùng hiệu ứng thay thế để che dữ liệu thiếu. Có889 bản ghi gồm15 mục chỉ có tên/ảnh trong index; số này không đồng nghĩa889 món đã dùng được.86 trận fixture không chứng minh mọi màn hay cơ chế đã đúng. Full-game preflight vẫn chặn vì25 lớp tham chiếu và review gameplay còn thiếu.

31 kiểm tra chiến đấu chuyên biệt bao gồm mốc hết hạn buff, counter, hồi sinh, lá chắn, biến hình, ba nhịp ultimate, dừng đồng hồ, đạn bay, kỹ năng/đời sống/phần trăm chỉ số và giới hạn40 phân thân.16 kiểm tra vật phẩm gồm ánh xạ kẹo, ghép mảnh, VIP EXP, quà capsule, thẻ tiến giai/thiếu vàng, loại ô khảm, chống trùng tinh hoa, EXP tinh hoa và lưu/đọc. Các fixture dùng save riêng.

## Build

Unity Windows cần license hợp lệ và iOS Build Support. Mac Actions chỉ biên dịch Xcode, không chuyển license Windows.

```powershell
./tools/build_offline_preview.ps1 -BuildProject E:/DragonBallBuildTools/OfflinePreviewBuild
python tools/publish_xcode_export.py E:/DragonBallBuildTools/OfflinePreviewBuild/OfflinePreviewXcode --preview-report E:/DragonBallBuildTools/OfflinePreviewBuild/offline-preview-export.json --output E:/DragonBallBuildTools/OfflinePreviewBuild/Xcode-preview-0.3-input.zip
```

Script chạy advanced combat, inventory, content audit, Play Mode và State integration trước export. Actions `build-xcode-export.yml` xác minh manifest/SHA-256, biên dịch ARM64 iPhoneOS và đóng gói `DragonBall-Offline-Preview-0.3-landscape-unsigned.ipa`. IPA unsigned cần ký bằng Sideloadly/AltStore trước khi cài. Không có chứng chỉ Apple trong repo.

## Kết quả build0.3

Unity export thành công,121.153s/0errors/exit0. Mac [Actions50602697862](https://github.com/biguci/DragonBall/actions/runs/50602697862), job156141009160 thành công; log có `BUILD SUCCEEDED`. Gói IPA150.332.040byte đã tải vào `C:/Users/AdminT/Downloads/DragonBall-Offline-Preview-0.3-landscape-unsigned.ipa`, kèm `.ipa.sha256` và `DragonBall-Offline-Preview-0.3-HUONG-DAN-TEST.txt`. Metadata SHA256 `910c130ee7078fd9109d7eedf5c420aa9f7d31eb0f92e3dbde7a5eaf9a4aaa81` khớp export; hash IPA `65875303113735e980654e980897770a78d613922c74878ba718abfaaba19d8b`. Chưa ký và chưa quan sát trên iPhone. Các phần còn thiếu bên trên vẫn giữ nguyên.
