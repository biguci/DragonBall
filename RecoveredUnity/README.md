# Project đang khôi phục — chưa chạy được game

Editor gốc: **6000.6.7f1**. Scene đã xuất:
`Assets/Scenes/LLNT_ORIGINAL_CLEAN_V14_1.unity`.

`Assets/Scripts/Assembly-CSharp` chứa tám lớp đã khôi phục và kiểm tra riêng:
OriginalBattleLua15, OriginalCombatRules, OriginalLayout, OriginalNode,
OriginalMailAttachment14, OriginalSummon141, PetOwn15, RuneLv15.
MoonSharp 2.0.0.0 thật nằm trong `Assets/Plugins`.

Scene còn tham chiếu component `OriginalOnlyNavigation` chưa khôi phục. Project chưa
có đủ gameplay và Resources. `Assets/Editor/BuildIos.cs` sẽ từ chối xuất scene nếu còn
missing script; không tạo IPA từ một scene trống để báo thành công.

Chạy `python tools/preflight_ios.py` từ repo để xem danh sách thiếu có thể kiểm chứng.
Hiện có 46 lớp được MonoScript tham chiếu và 8.723 đường dẫn Resources chưa khôi phục.
Không đưa các script rỗng trong `.local/scene-export22` hoặc DLL metadata vào `Assets`.

TextAsset runtime `originalcombatlua/battle_skill` có hit floor 60%; file Lua nguyên bản
trong `LLNTOriginal` có ngưỡng 10%. Phải giữ bản runtime khi port.
