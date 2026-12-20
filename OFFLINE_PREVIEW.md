# Offline Preview 0.2 — Battle

Bản thử offline màn hình ngang, dùng scene riêng `Assets/Scenes/OfflinePreview.unity`. Đây là bản port chơi thử, chưa phải full game khôi phục nguyên bản. Giữ nguyên hai save profile của 0.1.

## Chơi thử

1. Trong **Đội hình**, chọn nhân vật đã sở hữu, chọn vị trí rồi bấm **Thực hiện** để xếp đội.
2. Mở **Màn chơi**, chọn màn 2000 hoặc màn đã mở, bấm **Thực hiện**. Vào trận tốn thể lực; đội tự di chuyển và ra đòn. Nút chân dung yêu cầu kỹ năng nộ; có thể bật/tắt tự dùng nộ.
3. Sau kết quả thắng, nhận một sao hoàn thành, vàng và EXP đội từ bản ghi màn; tiến trình lưu cục bộ. Bấm **Thoát trận** để về menu.
4. **Shop**: chọn món rồi **Thực hiện** để mua một món. Bảng 32 món giữ giá/cấp mở/giới hạn gốc. Làm mới lúc 0h, 9h, 12h, 18h, 21h theo giờ máy.
5. **Kho**: chọn chế độ sở hữu/tất cả để xem 874 món. Chọn nhân vật trong Đội hình trước khi dùng bình EXP hoặc mặc đồ. Chọn vật phẩm rồi **Thực hiện** để dùng/mặc/tháo. Có bình EXP, thể lực, năng lượng mạo hiểm, viên trang bị, túi phù văn/tinh hoa, kẹo anh hùng 8780–8782 và sáu vị trí trang bị. Món chưa có thao tác được giữ lại, không trừ khỏi kho.
6. **Ngoại hình**: chọn nhân vật để xem mô hình Spine và toàn bộ tên animation có trong asset, gồm idle/move/skill/damage/die/victory nếu nhân vật có. Đây là màn xem mô hình; chưa phải hệ thống sở hữu trang phục.

## Kiểm tra thực tế

- Unity 6000.6.7f1: 198 kiểm tra nội dung/giao dịch, 87 trận fixture (86 nhân vật ở cấp 60 và trận campaign seed), sáu loại nút hiệu ứng; exit 0. Fixture cấp 60 dùng save riêng và không tăng cấp hồ sơ chơi.
- Play Mode thật: 16 kiểm tra, bao gồm mở shop, vào đánh, thắng, lưu sao và quay lại menu; exit 0.
- Spine: đọc đủ 241 file và lấy mẫu 1.209 animation, 399.271 đỉnh hữu hạn, không lỗi. Runtime upstream và license ghi tại `THIRD_PARTY.md`.
- Kiểm tra C# độc lập: MoonSharp21, slot15, pure54, settlement24, summon27 và combat content25 đạt. State integration137 vẫn được yêu cầu trước export.
- Ảnh render Editor: `reports/offline-battle-0.2.png`, `reports/offline-shop-0.2.png`, `reports/offline-appearance-0.2.png`. Chưa quan sát trên iPhone thật.

## Phần còn thiếu

Chưa đủ toàn bộ hành vi kỹ năng/buff/phân thân/projectile gốc, trình diễn ultimate riêng của custom hero, dữ liệu hạt cfg152, UI Navigation gốc, các tab shop còn lại, tất cả thao tác vật phẩm đặc biệt và cách chấm thêm sao gốc. Fixture hiện gặp các lệnh chưa xử lý `atkcount`, `bullettime`, `dmgcount`, `dmgcountaddhp`, `dmgrebound`, `actorclone`. Bộ dữ liệu còn tham chiếu một số hiệu ứng/texture không tìm thấy trong Resources đã xuất; không thay chúng bằng hiệu ứng giả.

Có đủ danh mục 874 món không đồng nghĩa mọi món đã dùng được. 86 trận fixture đạt không chứng minh mọi màn hay mọi cơ chế đã đúng. Full-game preflight vẫn chặn vì 25 lớp tham chiếu còn thiếu và review gameplay chưa hoàn tất.

## Build

Unity Windows cần license hợp lệ và iOS Build Support. Mac Actions chỉ biên dịch Xcode, không chuyển license Windows.

```powershell
./tools/build_offline_preview.ps1 -BuildProject E:/DragonBallBuildTools/OfflinePreviewBuild
python tools/publish_xcode_export.py E:/DragonBallBuildTools/OfflinePreviewBuild/OfflinePreviewXcode --preview-report E:/DragonBallBuildTools/OfflinePreviewBuild/offline-preview-export.json --output E:/DragonBallBuildTools/OfflinePreviewBuild/Xcode-preview-0.2-input.zip
```

Script chạy content audit, Play Mode và State integration trước export. Actions `build-xcode-export.yml` xác minh manifest/SHA-256, biên dịch ARM64 iPhoneOS và đóng gói `DragonBall-Offline-Preview-0.2-landscape-unsigned.ipa`. IPA unsigned cần ký bằng Sideloadly/AltStore trước khi cài. Không có chứng chỉ Apple trong repo.
