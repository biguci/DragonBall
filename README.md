# DragonBall — khôi phục project iOS offline

**Có bản thử offline màn hình ngang 0.1 với State, dữ liệu gốc, đội hình, kho và triệu hồi. Battle chưa đủ để chạy trận; đây chưa phải full game.**

Hướng dẫn bản thử và build: [OFFLINE_PREVIEW.md](OFFLINE_PREVIEW.md).
[Luồng build ngang](https://github.com/biguci/DragonBall/actions/runs/50583506222) đã thành công.
IPA ARM64/iPhoneOS đã tải về và xác minh byte/hash, metadata và hướng ngang; báo cáo tại
`reports/ipa-preview-0.1-verification.json`. File giao: `DragonBall-Offline-Preview-0.1-landscape-unsigned.ipa` (149.675.270 byte).
IPA unsigned cần được ký để cài lên iPhone. Chưa quan sát gameplay trên thiết bị thật.

![Giao diện ngang render từ project thật](reports/offline-preview-landscape.png)

## Source và dữ liệu

APK nguồn `DRAGONBALL.apk`, 492.466.263 byte, Unity `6000.6.7f1`, metadata `108`.
SHA-256: `9f7f585c19892f271f5a7881ffbe71dc401f242952a719e9a0c93fd506d7fc9c`.

- Source review hiện ghi 23 lớp đã phục hồi và ba lớp port offline; full-game preflight còn 31 lớp tham chiếu thiếu. `OriginalFxLib` mới có phần catalog kỹ năng.
- `OriginalState`: 53 member gốc, 288 field khớp metadata; source canonical ở `RecoveredUnity/Assets/Scripts/Assembly-CSharp/StateRecovery`.
- `OriginalGameData`, `OriginalCustom92`, `OriginalLimitedPartner15` và config: đã tích hợp source runtime thật. Đã đối chiếu 46 type/DTO con và 250 field với DLL metadata gốc.
- `TTRTSession`: giữ local profile/save keys, thay `TTRTNet.Queue` bằng sự kiện lưu cục bộ. `TTRTConfig` chọn hồ sơ zone offline; thay đổi static của Navigation theo zone còn chờ khôi phục Navigation.
- `TTRTRes`: đọc Resources đóng sẵn, không cần mạng. Không dùng DLL metadata làm implementation runtime.
- Đủ 8.771/8.771 Resources; 48 TextAsset runtime giữ byte gốc, 263 Lua nguyên bản, MoonSharp thật phiên bản assembly 2.0.0.0.
- Combat bridge, geometry, roles, settlement, mail, task, fusion và các DTO có source đã kiểm tra; danh sách và giới hạn tại `reports/source-review.json`.
- Scene gốc: `RecoveredUnity/Assets/Scenes/LLNT_ORIGINAL_CLEAN_V14_1.unity`. Scene thử riêng: `RecoveredUnity/Assets/Scenes/OfflinePreview.unity`.

Bản thử dùng 86 nhân vật và 4.069 màn thật trong dữ liệu. Hồ sơ mẫu sự kiện Lv10 có save key riêng,
cho phép kiểm tra fixture sự kiện đi kèm APK. Danh mục màn chưa bắt đầu được trận.
Giao diện thử là UI port riêng; không được coi là renderer gốc đã phục hồi.

## Kiểm tra đã chạy

```powershell
./Verification/run_checks.ps1
./Verification/check_state_core.ps1
./Verification/check_state_contract.ps1 -UnityEditorData E:/DragonBallBuildTools/Unity-6000.6.7f1/Editor/Data
./Verification/check_battle_ui_contract.ps1 -UnityEditorData E:/DragonBallBuildTools/Unity-6000.6.7f1/Editor/Data
python tools/audit_state_sources.py C:/path/to/DRAGONBALL.apk
python tools/preflight_ios.py
```

- MoonSharp 21, slot đội hình 15, toán/dữ liệu 54, settlement 24 và lifecycle triệu hồi 27 kiểm tra đạt.
- State core: 219 kiểm tra source thật đạt, không dùng dependency giả ở runtime.
- Unity thật: 137 kiểm tra tích hợp với Resources, seed release, hero, JSON save/đọc lại, session và sự kiện; 10 kiểm tra Play Mode trên giao diện thử đạt. Đã render và xem ảnh ngang 1280×720.
- Xuất Xcode ngang trên Unity Windows: exit 0, Succeeded, 0 lỗi, 80,569 giây. Info.plist chỉ khai báo hai chiều ngang.
- Audit trước đó tải được toàn bộ Resources, không sprite nào thiếu texture. Ba shader UI dựng lại từ variant GLES đã qua iOS/Metal; 20 entry point HLSL đạt.
- Full-game preflight vẫn exit 2: 31 lớp thiếu và toàn bộ gameplay chưa review đủ. Không bỏ cổng kiểm tra này để tạo preview.

Contract compile chỉ xác nhận API. Kiểm tra Unity/Play Mode và render Editor không chứng minh gameplay trên iPhone.
Báo cáo: `reports/unity-offline-state-audit.json`, `reports/unity-offline-preview-smoke.json`,
`reports/unity-offline-preview-export.json`, `reports/native-recovery/state-dependencies-review.json`.

## Phần còn khôi phục

`OriginalBattle` mới có Unit/schema và 14 member lõi, thiếu vòng trận, damage/skills và FX đầy đủ.
`OriginalOnlyNavigation.BuildGrid`, `KeepScroll113` và năm callback đã viết lại ở `RecoverySources`,
nhưng chưa tích hợp renderer gốc. Còn chuyển đổi tướng trùng và các hệ thống full-game khác.

Đã sửa lỗi ILSpy IndexOutOfRange ở Grid bằng patch delegate invoke/ARM64 tailcall;
ILSpy hiện exit 0 cho Navigation và Battle. Output tự dịch vẫn có diagnostic nên không đưa vào Assets.
Các source partial giữ ngoài runtime; kiểm tra contract không được báo là đã chạy gameplay.
Native index tại `reports/native-methods.json`, patch Cpp2IL tại `ci/cpp2il-fixes/metadata-slots.patch`.

## Build qua Windows và GitHub Actions

License hiện hoạt động trên Windows. macOS từng từ chối file đó với `Code 400: TimeStamp validation failed`.
Luồng dùng cho preview giữ Unity ở Windows và chỉ chạy Xcode trên Mac, không chuyển license.

```powershell
./tools/build_offline_preview.ps1 -BuildProject E:/DragonBallBuildTools/OfflinePreviewBuild
python tools/publish_xcode_export.py E:/DragonBallBuildTools/OfflinePreviewBuild/OfflinePreviewXcode --preview-report E:/DragonBallBuildTools/OfflinePreviewBuild/offline-preview-export.json --output E:/DragonBallBuildTools/OfflinePreviewBuild/Xcode-preview-input.zip
```

Workflow `build-xcode-export.yml` kiểm tra manifest/SHA-256/hướng ngang, chạy Xcode cho iPhoneOS,
kiểm tra bundle và đóng gói IPA unsigned. Cổng `restored-game` vẫn yêu cầu preflight/full source review.
Workflow cũ `ios-offline.yml` dùng cho kiểm tra C#/HLSL và readiness của full game; build Unity trên Mac cần license Mac phù hợp.

Run `50582362422` tạo được IPA preview dọc trước khi sửa bố cục; bản đó đã bị thay thế, không giao làm bản ngang.
`CapabilityOnly-NOT-DragonBall-unsigned.ipa` cũ chỉ có camera kiểm tra toolchain, không phải game và không được giao vào Downloads.

## Tái tạo và bằng chứng

AssetRipper 2.0.0 không đọc trực tiếp container generation 23. Normalization chuyển container sang 22 sau khi
đối chiếu toàn bộ object payload, type ID và external references; không đổi gameplay hay engine version.

```powershell
python tools/normalize_scene.py C:/path/to/DRAGONBALL.apk
python tools/export_reference.py .local/normalized-scene22 --assetripper .tools/assetripper/AssetRipper.GUI.Free.exe --output .local/scene-export22
python tools/promote_scene.py C:/path/to/DRAGONBALL.apk
```

Các lệnh này đã chạy exit 0. Export phải dùng thư mục mới/rỗng để bảo vệ project đã sửa.
`requirements.txt` ghi dependency phân tích; Cpp2IL base `e57e5d5f1ccf7e59ee8e6ef90c4d267a2ab84d5b`,
ILSpy `11.3.0.10298`, AssetRipper `2.0.0`. `THIRD_PARTY.md` ghi dependency MoonSharp.
APK, IPA, license, công cụ và cache không nằm trong Git.
