# Offline Preview 0.1

Bản thử độc lập để kiểm tra State, dữ liệu và giao diện cảm ứng ngang khi Battle còn đang phục hồi.
Hỗ trợ hai chiều màn hình ngang; tự chia cột theo vùng an toàn của màn hình.
Scene: `RecoveredUnity/Assets/Scenes/OfflinePreview.unity`. Không thay scene gốc hay bỏ cổng kiểm tra full game.

Có: 86 nhân vật với thẻ ảnh gốc, xem kho, xếp đội hình gồm nhân vật đã sở hữu,
lưu/đọc lại cục bộ, danh mục 4.069 màn, và triệu hồi có trọng số bằng fixture sự kiện
được đóng sẵn trong APK. Hồ sơ gốc và hồ sơ mẫu Lv10 có save key riêng. Hồ sơ mẫu
chỉ tăng cấp đội lên 10 khi tạo lần đầu để kiểm tra sự kiện; không sửa build profile gốc.

Chưa có: trận chiến, renderer Navigation/FX đầy đủ, chuyển đổi nhân vật trùng thành mảnh.
Các màn trong danh mục chưa có nút bắt đầu trận. Giao diện này là giao diện port thử,
không phải kết quả khôi phục đầy đủ `OriginalOnlyNavigation.BuildGrid`.

## Build Windows → Xcode → GitHub Actions

Unity cần được kích hoạt hợp lệ trên Windows và cài iOS Build Support. Mac runner
chỉ biên dịch Xcode, không nhập lại license Windows.

```powershell
./tools/build_offline_preview.ps1 -BuildProject E:/DragonBallBuildTools/OfflinePreviewBuild
python tools/publish_xcode_export.py E:/DragonBallBuildTools/OfflinePreviewBuild/OfflinePreviewXcode --preview-report E:/DragonBallBuildTools/OfflinePreviewBuild/offline-preview-export.json --output E:/DragonBallBuildTools/OfflinePreviewBuild/Xcode-preview-input.zip
```

Script chạy kiểm tra Play Mode và 137 kiểm tra tích hợp trước khi export. Actions
`build-xcode-export.yml` kiểm tra manifest, SHA-256 và tạo
`DragonBall-Offline-Preview-0.1-unsigned.ipa`. IPA cần được ký để cài lên thiết bị.
Không có chứng chỉ Apple trong repo. `tools/preflight_ios.py` vẫn chặn bản full game
khi các lớp còn thiếu; preview không được báo là bản game đã phục hồi hoàn chỉnh.
