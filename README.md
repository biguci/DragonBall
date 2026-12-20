# DragonBall — port iOS offline

Bản test0.3 bổ sung buff, lá chắn, hồi sinh, phân thân, biến hình Buu, chiêu cuối theo nhịp và đạn bay. Kho có889 bản ghi; đã thêm ghép mảnh, kẹo tướng, thẻ tiến giai, khảm và nâng tinh hoa. Đây là bản port thử còn thiếu cơ chế gốc; chưa phải game đã phục hồi hoàn chỉnh.

Hướng dẫn thao tác, kiểm tra, phần còn thiếu và build: [OFFLINE_PREVIEW.md](OFFLINE_PREVIEW.md).

![Battle render từ project thật](reports/offline-battle-0.2.png)
![Shop giữ giá gốc](reports/offline-shop-0.2.png)

## Source và bằng chứng

APK nguồn `DRAGONBALL.apk`: 492.466.263 byte, Unity `6000.6.7f1`, metadata `108`; SHA-256 `9f7f585c19892f271f5a7881ffbe71dc401f242952a719e9a0c93fd506d7fc9c`. APK không được đưa vào Git.

- `RecoveredUnity/Assets/Scripts/Battle`: port campaign dùng schema Unit, Lua công thức, stage/wave/monster/skill/effect thật và settlement đã khôi phục. Đây không phải toàn bộ body native của OriginalBattle.
- `Scripts/Rendering`: renderer Spine bones/mesh/FFD/IK, effect group/quad/particles/mesh/Spine/trail, tra cứu sprite qua index gốc. Runtime Spine upstream giữ nguyên; [license và provenance](THIRD_PARTY.md).
- `Scripts/OfflinePreview`: UI thử, campaign entry/reward/save, shop32, inventory/equipment và xem ngoại hình. Không thay thế đầy đủ OriginalOnlyNavigation.
- OriginalState: 288 field/53 member; 219 kiểm tra core, 137 kiểm tra Unity integration. OriginalGameData/Custom92/LimitedPartner và config có source runtime; không dùng DLL metadata làm implementation.
- Thêm OriginalCombatData, OriginalNativeCommands141, OriginalSkillMesh15, OriginalProgression13 theo bằng chứng ARM64; 25 kiểm tra parsing/progression/mesh mới đạt.
- TTRTSession/Config/Res dùng save và Resources offline; không có luồng đăng nhập/mạng. Đủ 8.771 đường dẫn Resources đã xuất, 263 Lua gốc và MoonSharp thực.
- Review đầy đủ tại `reports/source-review.json`; full-game preflight còn 25 lớp thiếu và luôn giữ `all_gameplay_bodies_reviewed=false`.

## IPA0.3 đã build

[Actions50602697862](https://github.com/biguci/DragonBall/actions/runs/50602697862) đã thành công. IPA `DragonBall-Offline-Preview-0.3-landscape-unsigned.ipa` (150.332.040byte) đã được tải về Downloads trên máy test. SHA-256 `65875303113735e980654e980897770a78d613922c74878ba718abfaaba19d8b`. ARM64/iPhoneOS, iOS15+, version0.3/build3, landscape; CRC, hash, summary macOS và metadata đều khớp export. [Bằng chứng](reports/ipa-preview-0.3-verification.json). File unsigned, cần ký trước khi cài; chưa test iPhone thật. Source runtime của IPA: `8728ddcc84123177e48dde14d44db38f5b9fc6d8`.

## Xác minh

0.3 thêm31 kiểm tra chiến đấu chuyên biệt và16 kiểm tra vật phẩm. Unity thật đạt198 kiểm tra nội dung, 87 trận fixture/86 nhân vật, sáu loại effect; Play Mode16 đạt. Spine241 file/1.209 animation có hình học hữu hạn. Các kết quả này không thay cho test iPhone hoặc xác nhận tất cả cơ chế gốc.

```powershell
./Verification/run_checks.ps1
python tools/preflight_ios.py
./tools/build_offline_preview.ps1 -BuildProject E:/DragonBallBuildTools/OfflinePreviewBuild
```

Báo cáo: `reports/unity-offline-content-audit.json`, `reports/unity-offline-preview-smoke.json`, `reports/preview-0.2-source-snapshot.json`. [Actions 0.2](https://github.com/biguci/DragonBall/actions/runs/50589465666) đã thành công. IPA `DragonBall-Offline-Preview-0.2-landscape-unsigned.ipa` (150.275.545 byte) đã tải về Downloads và xác minh ARM64/iPhoneOS, hướng ngang, CRC, hash, metadata khớp bản xuất0.2. Báo cáo: `reports/ipa-preview-0.2-verification.json`. Bản0.1 đã giao được giữ riêng tại `reports/ipa-preview-0.1-verification.json` (State/UI, chưa Battle).

IPA được đóng gói unsigned và cần ký trước khi cài iPhone. Chưa test trên thiết bị thật.
