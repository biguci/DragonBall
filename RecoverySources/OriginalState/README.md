# OriginalState đã tích hợp

Source canonical đã chuyển vào `RecoveredUnity/Assets/Scripts/Assembly-CSharp/StateRecovery`.
Đủ 53 member native của lớp gốc và 288 field đối chiếu metadata. Ba dependency
OriginalGameData, OriginalLimitedPartner15 và TTRTSession đã có source runtime thật.
TTRTSession là port offline: giữ save/profile keys, thay hàng đợi mạng bằng thông báo lưu cục bộ.

`Verification/check_state_core.ps1`: 219 kiểm tra lõi đạt. Unity 6000.6.7f1 đã
chạy 137 kiểm tra tích hợp với Resources thật, gồm seed release, hero, save roundtrip,
state cache, session và lifecycle triệu hồi. Xem `reports/unity-offline-state-audit.json`.

`tools/audit_state_sources.py` vẫn đối chiếu tên/kiểu/visibility/static của field,
53 member, literal và native hash. Contract compile dùng metadata DLL chỉ là kiểm tra API;
DLL đó không được đưa vào runtime hay dùng làm implementation.

State tích hợp không đồng nghĩa Battle và Navigation đã phục hồi đủ. Bản thử riêng
được mô tả tại `OFFLINE_PREVIEW.md`.
