local isMetrial = false;
local mType = 1
local mMetrialMax = 5
local isStar = false;
local mCurrClickItem

local mFirstSelected = true
local mFuseHeroStr = ""
local mFuseHeroTid = ""
local mMetrialTab = {}
local mAddItemBtnTab = {}

local mClickEquipIndex = 0;
local mClickHeroIndex = 0;
local mClickRuneIndex = 0;
local mItemIconTab = {}
local mItemBgTab = {}
local mItemKuangTab = {}
local mItemAddBtn = {}
local effectTab = {}
local mBtnIndex = 0;

local sender = nil

local currStartLv = 0
local ifequipTips = true
local ifheroTips = true
local ifruneTips = true

local ronglu_back_btn = nil;
local hcrl_moneyPanel = nil;
local hcrl_costMoney = nil;
local hcrl_equipSuitPanel = nil;
local hcrl_costRMB = nil;
local hcrl_equipSuitSelect = nil;
local hcrl_importEquip_btn = nil;
local hcrl_importRune_btn =nil;
local hcrl_runeRedPoint = nil;
local hcrl_importCard_btn = nil;
local hcrl_importHero_btn = nil;
local ronglu_willgive_txt = nil;
local thenhcrl_addItemBtn11 = nil;
local thenhcrl_addItemBtn22 = nil;
local thenhcrl_addItemBtn33 = nil;
local thenhcrl_addItemBtn44 = nil;
local thenhcrl_addItemBtn55 = nil;
local hecheng_item_panel = nil;
local hecheng_item_kuan = nil;
local hcrl_itembg6 = nil;
local hcrl_itemIcon6 = nil;
local hcrl_itemkuang6 = nil;
local hecheng_Btn = nil;
local ronglu_hecheng = nil;
local ronglu_fenjie_btn =  nil;
local select_type_panel = nil;
local select_type_hero = nil;
local select_type_equip = nil;
local ronglu_guize_Btn = nil;
local compose_tanchukuang = nil;
local compose_tips = nil;
local compose_check = nil;
local compose_ok = nil;
local compose_cancel = nil;

local add_item_Panel4 = nil;
local add_item_Panel5 = nil;

local equip_name = {}

local leftLayoutTab = {}

function init()
	local rootNode = this:getLayout();
	ronglu_back_btn = _G.CTypeCast:findButton(rootNode,"ronglu_back_btn");
	hcrl_moneyPanel = _G.CTypeCast:findLayout(rootNode, "hcrl_moneyPanel");
	hcrl_costMoney = _G.CTypeCast:findText(rootNode, "hcrl_costMoney");
	hcrl_equipSuitPanel = _G.CTypeCast:findLayout(rootNode, "hcrl_equipSuitPanel");
	hcrl_costRMB = _G.CTypeCast:findText(rootNode, "hcrl_costRMB");
	hcrl_equipSuitSelect = _G.CTypeCast:findCheckBox(rootNode, "hcrl_equipSuitSelect");
	hcrl_importEquip_btn = _G.CTypeCast:findButton(rootNode, "hcrl_importEquip_btn");
	hcrl_importRune_btn = _G.CTypeCast:findButton(rootNode, "hcrl_importRune_btn");
	hcrl_runeRedPoint = _G.CTypeCast:findImageView(rootNode, "hcrl_runeRedPoint");
	hcrl_importCard_btn = _G.CTypeCast:findButton(rootNode, "hcrl_importCard_btn");
	hcrl_importHero_btn = _G.CTypeCast:findButton(rootNode, "hcrl_importHero_btn");
	-- 4 nut import (Tuong / The / Trang bi / Phu van) phai xep thanh 1 cot KHONG chong len nhau.
	-- Layout goc chi co 2 nut visible (y 396 / 478), 2 nut an nam o y 508 / 554 -> khi bat len
	-- bi de len nhau ("lo nut"). Day lai 4 vi tri cach deu 100px, nam tren 2 panel money/suit.
	hcrl_importHero_btn:setVisible(true);	-- tab TUONG (ban TQ co, layout de visible=0)
	hcrl_importCard_btn:setVisible(true);	-- tab The Tien Giai (layout cung de visible=0)
	hcrl_importHero_btn:setPositionXY(224, 630);
	hcrl_importCard_btn:setPositionXY(224, 530);
	hcrl_importEquip_btn:setPositionXY(224, 430);
	hcrl_importRune_btn:setPositionXY(224, 330);
	ronglu_willgive_txt = _G.CTypeCast:findText(rootNode, "ronglu_willgive_txt");
	thenhcrl_addItemBtn11 = _G.CTypeCast:findButton(rootNode, "thenhcrl_addItemBtn11");
	thenhcrl_addItemBtn22 = _G.CTypeCast:findButton(rootNode, "thenhcrl_addItemBtn22");
	thenhcrl_addItemBtn33 = _G.CTypeCast:findButton(rootNode, "thenhcrl_addItemBtn33");
	thenhcrl_addItemBtn44 = _G.CTypeCast:findButton(rootNode, "thenhcrl_addItemBtn44");
	thenhcrl_addItemBtn55 = _G.CTypeCast:findButton(rootNode, "thenhcrl_addItemBtn55");
	hecheng_item_panel = _G.CTypeCast:findLayout(rootNode, "hecheng_item_panel");
	hecheng_item_kuan = _G.CTypeCast:findImageView(rootNode, "hecheng_item_kuan");
	hcrl_itembg6 = _G.CTypeCast:findImageView(rootNode, "hcrl_itembg6");
	hcrl_itemIcon6 = _G.CTypeCast:findImageView(rootNode, "hcrl_itemIcon6");
	hcrl_itemkuang6 = _G.CTypeCast:findImageView(rootNode, "hcrl_itemkuang6");
	hecheng_Btn = _G.CTypeCast:findButton(rootNode, "hecheng_Btn");
	ronglu_hecheng = _G.CTypeCast:findButton(rootNode, "ronglu_hecheng");
	ronglu_fenjie_btn =  _G.CTypeCast:findButton(rootNode, "ronglu_fenjie_btn");
	select_type_panel = _G.CTypeCast:findLayout(rootNode, "select_type_panel");
	select_type_hero = _G.CTypeCast:findButton(rootNode, "select_type_hero");
	select_type_equip = _G.CTypeCast:findButton(rootNode, "select_type_equip");
	ronglu_guize_Btn = _G.CTypeCast:findButton(rootNode, "ronglu_guize_Btn");
	compose_tanchukuang = _G.CTypeCast:findLayout(rootNode, "compose_tanchukuang");
	compose_tips = _G.CTypeCast:findText(rootNode, "compose_tips");
	compose_check = _G.CTypeCast:findCheckBox(rootNode, "compose_check");
	compose_ok = _G.CTypeCast:findButton(rootNode, "compose_ok");
	compose_cancel = _G.CTypeCast:findButton(rootNode, "compose_cancel");
	content_check_txt = _G.CTypeCast:findText(rootNode, "content_check_txt");

	add_item_Panel4 = _G.CTypeCast:findLayout(rootNode, "add_item_Panel4");
	add_item_Panel5 = _G.CTypeCast:findLayout(rootNode, "add_item_Panel5");

	for i = 1, 5 do
		mItemIconTab[i-1] = _G.CTypeCast:findImageView(rootNode, "hcrl_itemIcon"..i);
		mItemBgTab[i-1] = _G.CTypeCast:findImageView(rootNode, "hcrl_itembg"..i);
		mItemKuangTab[i-1] = _G.CTypeCast:findImageView(rootNode, "hcrl_itemkuang"..i);
		mAddItemBtnTab[i-1] = _G.CTypeCast:findButton(rootNode, "thenhcrl_addItemBtn"..i);
		equip_name[i-1] = _G.CTypeCast:findText(rootNode, "equip_name"..i);
	end

	
	
	effectTab[0] = 40018
	effectTab[1] = 40031
	effectTab[2] = 40033
	effectTab[3] = 40030
	effectTab[4] = 40032

	hcrl_costRMB:setText("0");
	hcrl_equipSuitSelect:setSelectedState(false)

	content_check_txt:setString(_G.TextManager():getText("denglu_check"))

	Image_146 = _G.CTypeCast:findImageView(rootNode,"Image_146")
	ronglu_hecheng = _G.CTypeCast:findButton(rootNode,"ronglu_hecheng")
	ronglu_fenjie_btn = _G.CTypeCast:findButton(rootNode,"ronglu_fenjie_btn")
	leftLayoutTab[1] = Image_146
	leftLayoutTab[2] = ronglu_hecheng
	leftLayoutTab[3] = ronglu_fenjie_btn
	if this:isShow() == false then
		_G.IphoneXHandleLeft(leftLayoutTab,44)
	end
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)
	if _ue == _G.UE_SHOW then
		local type1 = _arg0
		_G.print(_arg0)
		_G.print(type1)
		if type1 == "open" then		
			this:show();
			ronglu_check_fuwenRedPoint();
			hcrl_init(false)
			mType = 1
			mClickEquipIndex = 1;
			mClickHeroIndex = 2;
			mClickRuneIndex = 0;
			isMetrial = false;
			hecheng_item_panel:setVisible(false)
			hcrl_moneyPanel:setVisible(true);
			hcrl_equipSuitPanel:setVisible(false);
			add_item_Panel4:setVisible(true);  --将符文取消的两个框复原
			add_item_Panel5:setVisible(true);
			hcrl_costMoney:setText("0");
			sender = "hcrl_importEquip_btn"
			addItem_icon_reset()
			_G.BagManager():resetRonglu();
			_G.HeroManager():resetRonglu();
			select_type_panel:setVisible(false)
			ronglu_willgive_txt:setString("Nhập anh hùng");	-- theo yeu cau (truoc: 'Nhập nguyên liệu')
			compose_tanchukuang:setVisible(false);
			for i=0,4 do 
				equip_name[i]:setVisible(false);
			end	
			
		else
			local id = type1
			local startLv = 0
			local strengthenLv = 0
			_G.print("id..................."..id)

			if mType == 1 or mType == 3 or mType == 2 then -- 装备和符文
				_G.print("mBtnIndex=========="..mBtnIndex)
				_G.BagManager():addRonglu(id, mBtnIndex) -- 加进熔炉
				local item = _G.BagManager():getItemByBagId(id)
				startLv = item.baseData.startLv;
				strengthenLv = item.strengthenLv;
			else
				_G.HeroManager():addRonglu(id, mBtnIndex) -- 加进熔炉
				local heroSt = _G.HeroManager():getHero(id):getProperty()
				startLv = heroSt:getStar()
				strengthenLv = heroSt:getStrengthenLv();
			end
			local itemData = {}
			itemData[1] = id
			itemData[2] = startLv
			itemData[3] = strengthenLv
			mMetrialTab[mBtnIndex] = itemData
			_G.print(mBtnIndex.."    "..mMetrialTab[mBtnIndex][1])
			hcrl_one_metrial_deal(mBtnIndex, mMetrialTab[mBtnIndex][1])
	
		end
		
	elseif _ue == _G.UE_HIDE then
		
		this:hide();
	elseif _ue == _G.UE_RECEIVE_BROADCAST then
		
	elseif _ue == _G.UE_UPDATE then
		local id = _arg0
		if id == "pickList" then	-- server tra danh sach tuong sao+1 -> mo man CHON TUONG
			ronglu_hero_open_picker(_arg1)
			return
		elseif id == "chooseHero" then	-- man chon tuong tra ve tpId -> HOI XAC NHAN (de co duong huy)
			mFuseHeroTid = _arg1
			if mFuseHeroStr ~= nil and mFuseHeroStr ~= "" and mFuseHeroTid ~= nil and mFuseHeroTid ~= "" then
				local destStartLv = 1
				if mMetrialTab[0] ~= nil and mMetrialTab[0] ~= -1 then
					destStartLv = mMetrialTab[0][2] + 1
				end
				compose_check:setSelectedState(false);
				compose_tips:setString(_G.TextManager():getText2("hecheng_tips2", destStartLv));
				compose_tanchukuang:setVisible(true);
			end
			return
		end
		if id == nil then return end	-- refresh suong (khong co id) thi bo qua, tranh loi noi chuoi
		_G.print("id........"..id)
		if id ~= nil and id ~= "0" and id ~= "2" then
			hcrl_init(true, id)
		elseif id == "0" then
--			local content = "合成失败"
--			toastMgr:addConfirmAgain2("aaa", content, "", "", 1);    --二次确认框
		end	
	elseif(_ue ==_G.UE_REAPOINT_UPDATE) then
		ronglu_check_fuwenRedPoint();
	--elseif(_ue == _G.UE_FIRST_OPEN) then
	--	ifequipTips = true
	--	ifheroTips = true
	--	ifruneTips = true 
	
	end

end

function exit()
	ifequipTips = true
	ifheroTips = true
	ifruneTips = true 
end	

function onLoadJson(_result, _jsonString)

end

-- Mo man CHON TUONG MUON NHAN (tai su dung yingxiong_xuyuanxuanze cua gacha).
-- idStr = "tpId,tpId,..." do server gui (moi tuong co sao = sao lieu + 1).
function ronglu_hero_open_picker(idStr)
	if idStr == nil or idStr == "" then return end
	local t = _G.UIManager():getUIViewByName("yingxiong_xuyuanxuanze");
	if t == nil then return end
	local ids = _G.split(idStr, ",")
	local n = 0
	for i = 1, #ids do
		if ids[i] ~= nil and ids[i] ~= "" then
			n = n + 1
			t:setUserString("wishingList_"..n, ids[i]..";1;1");	-- "tpId;cur;max" (max phai khac 0)
		end
	end
	if n == 0 then return end
	t:setUserString("wishingListSize", ""..n);
	t:setUserString("SrcUIName", "zhujiemian_ronglu_hecheng");
	_G.UIManager():FireEvent(_G.UE_SHOW, "yingxiong_xuyuanxuanze");
end

function addItem_icon_reset()
		for i = 0, 4 do
			--mItemIconTab[i]:loadTexture("5073")
			mAddItemBtnTab[i]:setVisible(true)
			equip_name[i]:setVisible(false);

		end 
end

function onClick(_sender)
	local name = _sender:getName();
	if name == "ronglu_back_btn" then 
		--this:hide();
		this:close();
		_G.SuperTools():removeUIEffect("zhujiemian_ronglu_hecheng");
		local srcUIName = this:getUserString("SrcUIName", true);
		_G.print("srcUIName:" .. srcUIName);
		if(srcUIName ~= nil) then
			if(srcUIName == "huodong_qitiankuanghuan") then
				_G.UIManager():FireEvent(_G.UE_UPDATE_DATA, srcUIName);  --update,qitian记录点击的日和组
			elseif srcUIName == "Item_yunyinghuodong_guaguale" then
				_G.UIManager():FireEvent1f(_G.UE_SHOW, _G.YUNYINGHUODONG_GUAGUALEPOS, "huodong_yunyinghuodong");
			else
				_G.UIManager():FireEvent(_G.UE_SHOW, srcUIName);  --战斗结束将所有ui关闭，所以这里用show，不是update
			end
		end
		--hcrl_init(false);
		_G.BagManager():resetRonglu();
		_G.HeroManager():resetRonglu();
		_G.UIManager():FireEvent(_G.UE_UPDATE,"main");
	elseif name == "ronglu_fenjie_btn" then
		_G.UIManager():FireEvent1s(_G.UE_SHOW, "open","zhujiemian_ronglu_fenjie");
		this:hide();	
		_G.IphoneXHandleLeft(leftLayoutTab,-44)
	elseif name == "ronglu_guize_Btn" then
			_G.UIManager():FireEvent1s(_G.UE_SHOW,"ronglu_hecheng","tanchu_zuiqiangwangzhe_guizeshuoming");
	elseif name == "hcrl_importRune_btn" then   --符文
		sender = "hcrl_importRune_btn"
		hcrl_import_btn_onClick(sender)

	elseif name == "hcrl_importEquip_btn" then   --装备
		sender = "hcrl_importEquip_btn"
		hcrl_import_btn_onClick(sender)
		
	elseif name == "hcrl_importCard_btn" then   --狗粮
		sender = "hcrl_importCard_btn"
		hcrl_import_btn_onClick(sender)

	elseif name == "hcrl_importHero_btn" then   -- tuong (dung hop tuong)
		sender = "hcrl_importHero_btn"
		hcrl_import_btn_onClick(sender)

	elseif name == "thenhcrl_addItemBtn11" then
		local add_item = mAddItemBtnTab[0]
		mBtnIndex = 0
		hcrl_addItem_onClicked(add_item)
	elseif name == "thenhcrl_addItemBtn22" then
		local add_item = mAddItemBtnTab[1]
		mBtnIndex = 1
		hcrl_addItem_onClicked(add_item)
	elseif name == "thenhcrl_addItemBtn33" then
		local add_item = mAddItemBtnTab[2]
		mBtnIndex = 2
		hcrl_addItem_onClicked(add_item)
	elseif name == "thenhcrl_addItemBtn44" then
		local add_item = mAddItemBtnTab[3]
		mBtnIndex = 3
		hcrl_addItem_onClicked(add_item)
	elseif name == "thenhcrl_addItemBtn55" then	
		local add_item = mAddItemBtnTab[4]
		mBtnIndex = 4
		hcrl_addItem_onClicked(add_item)
	elseif name == "auto_hecheng_Btn" then
		-- TU DUNG HOP day chuyen. Tab TUONG (mType 4) hop tuong 3->4->5->6 sao; cac tab
		-- khac hop TRANG BI (5 mon cung sao -> 1 mon sao cao hon). Hop xac nhan do CLIENT
		-- mo, nut OK gui lenh ":1" (server goc khong mo tanchukuang bao gio).
		if mType == 4 then
			_G.UIManager():FireEvent3s(_G.UE_SHOW,
				"Tự dung hợp dây chuyền 3-4-5-6 sao từ số tướng đang rảnh? (tướng trong đội hình, tiểu đồng đội hoặc đã thăng giai được giữ lại)", "", "hero:autoCompose:1", "tanchukuang");
		else
			_G.UIManager():FireEvent3s(_G.UE_SHOW,
				"Tự dung hợp trang bị: cứ 5 món cùng sao thành 1 món sao cao hơn, chỉ dùng đồ rời chưa đúc/tinh luyện. Làm luôn?", "", "hero:autoComposeEquip:1", "tanchukuang");
		end
	elseif name == "hecheng_Btn" then
		hcrl_luck2_onClicked()
	elseif name == "select_type_equip" then
		_G.UIManager():FireEvent1f2s(_G.UE_SHOW, _G.OPEN_BAG_TYPE.RONGLU_EQUIP,"","","beibao");
		mType = 1
		select_type_panel:setVisible(false)
	elseif name == "select_type_hero" then
		_G.UIManager():FireEvent1f2s(_G.UE_SHOW, _G.OPEN_BAG_TYPE.RONGLU_HERO,"","","beibao");
		mType = 2
		select_type_panel:setVisible(false)
	elseif name == "hcrl_itemIcon6" then
		ronglu_item_tips(_sender)	
	elseif name == "compose_cancel" then
		compose_tanchukuang:setVisible(false);
		if mType == 1 then
			ifequipTips = true;
		elseif mType == 2 then
			ifheroTips = true;
		elseif mType == 3 then
			ifruneTips = true;
		end
	elseif name == "compose_ok" then
		local metrialStr = hcrl_five_metrial_str()
		local nums = 0;
		local bool = hcrl_equipSuitSelect:getSelectedState();
		if bool == true then
			nums = 1;
		end
		local msg = ""
		if mType == 1 then -- 装备
			msg = "equip:composeEquip:"..metrialStr..":"..nums;
		elseif mType == 2 then --英雄
			msg = "item:composeUpgradeHeroStrengthCard:"..metrialStr
		elseif mType == 3 then --符文
			msg = "item:composeRune:"..metrialStr
			ronglu_check_fuwenRedPoint(); --@jt
		elseif mType == 4 then	-- DUNG HOP TUONG (da chon tuong muon nhan)
			msg = "hero:composeHero:"..mFuseHeroStr..":"..mFuseHeroTid
			mFuseHeroStr = ""
		end
		if msg == "" then return end	-- khong co lenh thi dung gui chuoi rong
		_G.print("-------  msg:"..msg)
		_G.CPacketManager:sendC2SCmd(msg);
		compose_tanchukuang:setVisible(false);
	end	

end

function onTouch(_sender, _type)
	local name = _sender:getName();

	if _type == 0 then 	 --BEGAN
		_G.print("_type...".._type)
		--checkBox(name)
	elseif _type == 2 then 
		_G.print("_type...".._type)
		checkBox(name)
	elseif _type == 3 then 
		_G.print("_type...".._type)
		checkBox_Cancle(name)
	end

end

function checkBox( name )
	if name == "compose_check" then
		_G.print("is here")
		if mType == 1 then
			_G.print("right====================================================")
			if ifequipTips == true then 
				ifequipTips = false
				compose_check:setSelectedState(true)
			else
				ifequipTips = true
				compose_check:setSelectedState(false)
			end		
			
		elseif mType == 2 then
			if ifheroTips == true then 
				ifheroTips = false
				compose_check:setSelectedState(true)
			else
				ifheroTips = true
				compose_check:setSelectedState(false)
			end	
		elseif mType == 3 then
			if ifruneTips == true then 
				ifruneTips = false
				compose_check:setSelectedState(true)
			else
				ifruneTips = true
				compose_check:setSelectedState(false)
			end	

		end	
	end	
end	




function checkBox_Cancle(name)
	if name == "compose_check" then
		local ifsele = compose_check:getSelectedState()
		_G.print(ifsele)
		if ifsele == true then
			compose_check:setSelectedState(false)
		elseif	ifsele == false then 
			compose_check:setSelectedState(true)
		end	
	end	
end	
function hcrl_import_btn_onClick(sender)
    if sender == "hcrl_importEquip_btn" then
		mFirstSelected = false
		add_item_Panel5:setVisible(true);  
		add_item_Panel4:setVisible(true);
		hcrl_equipSuitPanel:setVisible(true);
		hcrl_moneyPanel:setVisible(true);
		hcrl_five_metrial_reset()
		hecheng_item_panel:setVisible(false)
		addItem_icon_reset()
		mAllDataTab = {}
		mType = 1
		mMetrialMax = 5;
		_G.BagManager():resetRonglu();	
		if mClickEquipIndex >= 6 then 
			mClickEquipIndex = 1;
		end
		mClickEquipIndex = mClickEquipIndex + 1;--加1		
		_G.print("mClickEquipIndex......."..mClickEquipIndex)
		_G.BagManager():rongluEquip()
		local size = _G.BagManager():getItemByTypeSize()
		_G.print("size.."..size)
		for i=0,size-1 do
			local item = _G.BagManager():getItemByIndex(i)
			local itemData = {}
			itemData[1] = item.bagId -- id
			itemData[2] = item.baseData.startLv -- 星级
			itemData[3] = item.strengthenLv -- 精炼强化等级

			mAllDataTab[i+1] = itemData
		end
		
		
	elseif sender == "hcrl_importCard_btn" then
		mFirstSelected = false
		add_item_Panel5:setVisible(true);  
		add_item_Panel4:setVisible(true);
		hcrl_equipSuitPanel:setVisible(false);
		hcrl_moneyPanel:setVisible(false);
		hecheng_item_panel:setVisible(false)
		hcrl_five_metrial_reset()
		addItem_icon_reset()
		mAllDataTab = {}
		mType = 2
		mMetrialMax = 5;
		_G.BagManager():resetRonglu()
		if mClickHeroIndex >= 6 then 
			mClickHeroIndex = 2;
		end
		mClickHeroIndex = mClickHeroIndex + 1;--加1	
		_G.print("mClickHeroIndex......."..mClickHeroIndex)
		_G.BagManager():calculateAllItem(_G.ITEM_TYPE_CONSUME)
		local size = _G.BagManager():getItemByTypeSize()
		local index = 1;
		for i=0,size-1 do
			local itemSt = _G.BagManager():getItemByIndex(i)
			local itemBase = itemSt.baseData
			local itemId = itemBase.id
			
			--_G.print("符文属性2 = "..secCat.."  "..heroId);
			if  (itemId == 8005) or (itemId == 8006) or (itemId == 8007) or (itemId == 8008)  then
				local itemData = {}
				itemData[1] = itemSt.bagId -- id
				itemData[2] = itemSt.baseData.startLv -- 星级
				itemData[3] = itemSt.strengthenLv -- 星级
				
				mAllDataTab[index] = itemData
				index = index + 1;
			end
		end
		_G.print("card = "..#mAllDataTab);

		
	elseif sender == "hcrl_importHero_btn" then	-- TUONG: 5 tuong cung sao -> 1 tuong sao+1
		mFirstSelected = false
		add_item_Panel5:setVisible(true);
		add_item_Panel4:setVisible(true);
		hcrl_equipSuitPanel:setVisible(false);
		hcrl_moneyPanel:setVisible(true);
		hecheng_item_panel:setVisible(false)
		hcrl_five_metrial_reset()
		addItem_icon_reset()
		mAllDataTab = {}
		mType = 4
		mMetrialMax = 5;
		_G.HeroManager():resetRonglu();
		if mClickHeroIndex >= 6 then
			mClickHeroIndex = 0;
		end
		mClickHeroIndex = mClickHeroIndex + 1;
		_G.HeroManager():allHero();
		local size = _G.HeroManager():getHeroPropertySize()
		local index = 1;
		for i = 0, size - 1 do
			local heroSt = _G.HeroManager():getHeroPropertyByIndex(i);
			local hid = heroSt:getInstanceId();
			local km = heroSt:getKeepMine();
			local busy = (_G.TeamManager():isExistInTeam(hid) == true) or (_G.TeamManager():isExistInFriends(hid) == true) or (km == true) or (km == 1);
			if heroSt:getStar() < 7 and busy == false then
				local itemData = {}
				itemData[1] = hid
				itemData[2] = heroSt:getStar()
				itemData[3] = heroSt:getStrengthenLv()
				mAllDataTab[index] = itemData
				index = index + 1;
			end
		end
		_G.print("hero = "..#mAllDataTab);

	elseif sender == "hcrl_importRune_btn" then
		mFirstSelected = false
		--add_item_Panel5:setVisible(false);  
		--add_item_Panel4:setVisible(false);
		hcrl_equipSuitPanel:setVisible(false);
		hcrl_moneyPanel:setVisible(false);
		hecheng_item_panel:setVisible(false)
		hcrl_five_metrial_reset()
		addItem_icon_reset()
		mAllDataTab = {}
		mMetrialMax = 5;
		mType = 3;
		_G.BagManager():resetRonglu();

		if mClickRuneIndex >= 6 then 
			mClickRuneIndex = 0;
		end
		mClickRuneIndex = mClickRuneIndex + 1;--加1	

		_G.BagManager():calculateAllItem(_G.ITEM_TYPE_RUNE)
		local size = _G.BagManager():getItemByTypeSize()
		local index = 1;
		for i=0,size-1 do
			local itemSt = _G.BagManager():getItemByIndex(i)
			local itemBase = itemSt.baseData
			local secCat = itemBase.category2
			local heroId = (itemSt.heroIdStr ~= "" and itemSt.heroIdStr ~= "-1") and 1 or -1
			if heroId == nil then
				heroId = -1;
			end 
			--_G.print("符文属性2 = "..secCat.."  "..heroId);
			if (secCat == 203) and _G.tonumber(heroId)<=0 then
				local itemData = {}
				itemData[1] = itemSt.bagId -- id
				itemData[2] = itemSt.baseData.startLv -- 星级
				itemData[3] = itemSt.strengthenLv -- 星级
				
				mAllDataTab[index] = itemData
				index = index + 1;
			end
		end
		_G.print("fuwenlong = "..#mAllDataTab);
	end

	-- 开始查找同星级 mMetrialMax 3或5 个材料
		local tabSize = #mAllDataTab
		if tabSize < mMetrialMax-1 then
			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("nomaterial"), "", "", "tanchukuang");  --二次确认框
			for i=0,4 do
				_G.SuperTools():removeWidgetEffect(mItemKuangTab[i])
				equip_name[i]:setVisible(false);
			end	
			return;
		end
		local item = mAllDataTab[tabSize]
		local currStartLv = 0
		if mType == 2 or mType == 4 then	
			currStartLv = mClickHeroIndex;
		elseif mType == 1 then 
			currStartLv = mClickEquipIndex;
		elseif mType == 3 then
			currStartLv = mClickRuneIndex;
		end

		if true == hcrl_ffive_metrial(item,currStartLv) then
			return;
		end 

		if isMetrial == true then -- 有满足过前面星级材料需求 再检索一次
			if mType == 2 or mType == 4 then	
				mClickHeroIndex = 3;
				currStartLv = 3;
			elseif mType == 1 then
				mClickEquipIndex = 2;
				currStartLv = 2;
			elseif mType == 3 then
				mClickRuneIndex = 1;
				currStartLv = 1;
			end
		tabSize = #mAllDataTab
		
		local item = mAllDataTab[tabSize]
		isMetrial = false;
		if true == hcrl_ffive_metrial(item,currStartLv) then 
			return;
		end  
	end

		-- 跑到这里肯定不足5个或3个
		hcrl_five_metrial_reset()
		local content = _G.TextManager():getText("material5");
		if mType == 3 then
			content = _G.TextManager():getText("material5");
		end
		for i=0,4 do
			_G.SuperTools():removeWidgetEffect(mItemKuangTab[i])
			equip_name[i]:setVisible(false);
		end	
		hcrl_costMoney:setString("0");
		hcrl_costRMB:setString("0");
		_G.UIManager():FireEvent3s(_G.UE_SHOW, content, "", "", "tanchukuang");  --二次确认框
		ronglu_willgive_txt:setText(_G.TextManager():getText("nomaterial"))
		mClickHeroIndex = 3;
end	




-- 幸运熔炉 
function hcrl_luck2_onClicked( ... )
	-- body
	local flag = hcrl_five_metrial_full_check()
	if not flag then
		if mType == 4 then
			-- TAB TUONG, chua xep du 5 o: coi nhu "TU DUNG HOP" — server tinh so tuong
			-- 3/4/5 sao ranh va hien hop xac nhan (hero:autoCompose:0 -> :1), khoi phai
			-- xep tay tung bo 5 con.
			_G.sendC2SCmd("hero:autoCompose:0");
			return
		end
		if mType == 1 then
			-- TAB TRANG BI, chua xep du 5 o: TU DUNG HOP TRANG BI day chuyen
			-- (5 mon cung sao -> 1 mon sao cao hon), chi dung do roi chua dau tu.
			_G.sendC2SCmd("hero:autoComposeEquip:0");
			return
		end
		if mType == 2 then
			hcrl_import_btn_onClick(sender);
		elseif mType == 3 then
			hcrl_import_btn_onClick(sender);
		end
		-- local content = "材料不足5个"
		-- toastMgr:addConfirmAgain2("aaa", content, "", "", 1);    --二次确认框
		return
	end

	local myMoney = _G.UserManager():getMoney()
	if myMoney < mUpgradeCost and (mType == 1 or mType == 4) then
		
		local content = _G.TextManager():getText("nomoney")
		_G.UIManager():FireEvent3s(_G.UE_SHOW, content, "", "goldFinger:openUi", "tanchukuang");  --二次确认框
		return;
	end

	if mType == 4 then	-- tab TUONG: tuong ra NGAU NHIEN (khong cho chon nua)
		-- Truoc day goi `hero:composeHeroList` de mo man CHON TUONG. User chot bo chon,
		-- nen hoi xac nhan luon roi gui `hero:composeHero` voi tpId RONG = server random.
		mFuseHeroStr = hcrl_five_metrial_str()
		mFuseHeroTid = ""
		local destStartLv = 1
		if mMetrialTab[0] ~= nil and mMetrialTab[0] ~= -1 then
			destStartLv = mMetrialTab[0][2] + 1
		end
		compose_check:setSelectedState(false);
		compose_tips:setString(_G.TextManager():getText2("hecheng_tips2", destStartLv));
		compose_tanchukuang:setVisible(true);
		return
	end

	local metrialStr = hcrl_five_metrial_str()
	
	local nums = 0;
	local bool = hcrl_equipSuitSelect:getSelectedState();
	if bool == true then
		nums = 1;
	end
	local composestar = mMetrialTab[0][2] + 1;

	if composestar >=6 then 
		_G.print(ifequipTips)
		_G.print(ifheroTips)
		_G.print(ifruneTips)
		if mType == 1 then
			if ifequipTips == false then
				_G.CPacketManager:sendC2SCmd("equip:composeEquip:"..metrialStr..":"..nums);
			else
				compose_tanchukuang:setVisible(true);
				compose_check:setSelectedState(false);
				compose_tips:setString(_G.TextManager():getText2("hecheng_tips1",composestar));
			end	
		end
		if mType ==2 then
			if ifheroTips == false then
				_G.CPacketManager:sendC2SCmd("item:composeUpgradeHeroStrengthCard:"..metrialStr);
			else
				compose_tanchukuang:setVisible(true);
				compose_check:setSelectedState(false);
				compose_tips:setString(_G.TextManager():getText2("hecheng_tips2",composestar));
			end	
		end
		if mType == 3 then
			if ifruneTips == false then
				_G.CPacketManager:sendC2SCmd("item:composeRune:"..metrialStr);
			else
				compose_tanchukuang:setVisible(true);
				compose_check:setSelectedState(false);
				compose_tips:setString(_G.TextManager():getText2("hecheng_tips3",composestar));
			end	
		end
	else
		local msg = ""
		if mType == 1 then -- 装备
			msg = "equip:composeEquip:"..metrialStr..":"..nums;
		elseif mType == 2 then --英雄
			msg = "item:composeUpgradeHeroStrengthCard:"..metrialStr
		elseif mType == 3 then --符文
			msg = "item:composeRune:"..metrialStr
			ronglu_check_fuwenRedPoint(); --@jt
		elseif mType == 4 then	-- DUNG HOP TUONG (da chon tuong muon nhan)
			msg = "hero:composeHero:"..mFuseHeroStr..":"..mFuseHeroTid
			mFuseHeroStr = ""
		end
		if msg == "" then return end	-- khong co lenh thi dung gui chuoi rong
		_G.print("-------  msg:"..msg)
		_G.CPacketManager:sendC2SCmd(msg);
	end	

end	

function hcrl_five_metrial_str( ... )
	-- body
	local metrialStr = ""
	for i=0,#mMetrialTab do
		if i > 0 then
			metrialStr = metrialStr .."_"
		end
		metrialStr = metrialStr..mMetrialTab[i][1]
	end
	return metrialStr
end

-- 点击加装备
function hcrl_addItem_onClicked( sender )
	-- body
		--_G.print("add_item......."..sender)
	if mFirstSelected == true then
		mCurrClickItem = sender
		--local content = "确定:选择英雄\n取消:选择装备"
		--local content = "请选择放入材料类型";
		--_G.UIManager():FireEvent3s(_G.UE_SHOW, content, "hero", "equip", "tanchukuang");  --二次确认框
		--select_type_panel:setVisible(true)
		mType = 1;
		mFirstSelected = false;
		--return;
	end

	-- 只要存在一个id 其余都要求这个id同星级
	local destId = ""
	for i=0,#mMetrialTab do
		if mMetrialTab[i] ~= -1 then
			local _destId = mMetrialTab[i][1]
			destId = destId.."-".._destId
			_G.print("destId............"..destId)
		end
	end

	for i=0,#mAddItemBtnTab do
		_G.print(mAddItemBtnTab[i])
		if mAddItemBtnTab[i] == sender then
			mBtnIndex = i;
			if mType == 1 then
				_G.UIManager():FireEvent1f2s(_G.UE_SHOW, _G.OPEN_BAG_TYPE.RONGLU_EQUIP,"",destId,"beibao");
			elseif mType == 2 then
				_G.print("add_hero.......")
				_G.UIManager():FireEvent1f2s(_G.UE_SHOW, _G.OPEN_BAG_TYPE.RONGLU_CARD,"",destId,"beibao");
			elseif mType == 3 then
				_G.UIManager():FireEvent1f2s(_G.UE_SHOW, _G.OPEN_BAG_TYPE.RONGLU_RUNE,"",destId,"beibao");
			elseif mType == 4 then	-- TUONG: destId vao _arg1 (beibao doc ronglu_heroId tu arg1)
				_G.UIManager():FireEvent1f2s(_G.UE_SHOW, _G.OPEN_BAG_TYPE.RONGLU_HERO,destId,"","beibao");
			end
			break
		end
	end
end

function hcrl_five_metrial_reset( ... )
	-- body
	for i=0,mMetrialMax-1 do
		mMetrialTab[i] = -1
	end
end


-- 检测材料方法
function hcrl_ffive_metrial(item,currStartLv)
	_G.print("-------currStartLv:"..currStartLv)
	local tmpTab = {}
	local startLv = 0
	local tmpTabCount = 0
	local tabSize = #mAllDataTab	
	
	if currStartLv < item[2] then -- 过滤掉 从当前第一个数据的星级开始
		currStartLv = item[2];	
		if mType == 1 then
			mClickEquipIndex = currStartLv;
		elseif mType == 2 or mType == 4 then
			mClickHeroIndex = currStartLv;
		elseif mType == 3 then
			mClickRuneIndex = currStartLv;
		end
	end
	
	local tempCount = 0;	
	local tempStartLv = currStartLv;
	
	while(item ~= nil) do
		
		--_G.print("startLv2 = "..item[2].."  "..currStartLv.."   "..mClickHeroIndex);
		if item[2] == tempStartLv and isMetrial == false then -- 星级相同
			tempCount = tempCount + 1;
			if tempCount >= mMetrialMax-1 then -- 找齐5个
				isMetrial = true;	
				_G.print("manzhutianjian.......");		
			end
		else 
			if item[2] > currStartLv then -- 记录xx星级最多个数
				tempCount = 0;
				tempStartLv = item[2];
			end
		end
		
		_G.print("item[2].........."..item[2].."   "..currStartLv)
		if item[2] == currStartLv then -- 星级相同
			tmpTab[tmpTabCount] = mAllDataTab[tabSize]
			tmpTabCount = tmpTabCount + 1
			--this:showLog(" tmpTabCount = "..tmpTabCount.."   "..mMetrialMax)
			if _G.table.maxn(tmpTab) >= mMetrialMax-1 then -- 找齐5个

				-- 判断是否是最高星级装备 时则不给放入
				_G.print("currStartLv.........."..currStartLv)
				_G.print("MAX_STAR_LV..........".._G.MAX_STAR_LV)
				if currStartLv >= _G.MAX_STAR_LV then
				--   hcrl_hello_effect(7)
					return;
				else
					hcrl_five_metrial_deal(tmpTab)
				end
				
				return true
			end

		else -- 星级不同，清空容器，重新堆叠
			if  item[2] >= currStartLv then --and maxCount < count  then -- 记录xx星级最多个数
				
				tmpTab = {}
				tmpTabCount = 0				
				currStartLv = item[2]	
				startLv = item[2]
				
				if mType == 2 or mType == 4 then	
					mClickHeroIndex = currStartLv
				elseif mType == 1 then 
					mClickEquipIndex = currStartLv
				elseif mType == 3 then
					mClickRuneIndex = currStartLv;
				end				

				tmpTab[tmpTabCount] = mAllDataTab[tabSize]
				tmpTabCount = tmpTabCount + 1
			end
			
		end

		tabSize = tabSize - 1
		item = mAllDataTab[tabSize]		
	end
	
	return  false;
end

-- 找到5个材料处理
function hcrl_five_metrial_deal( _metrialTab )
	-- body
	mMetrialTab = _metrialTab
	_G.print("_metrialTab............"..#_metrialTab)
	for i=0,#_metrialTab do
		hcrl_one_metrial_deal(i, _metrialTab[i][1])
		if mType == 1 or mType == 3 or mType == 2  then -- 加进c++容器中
			_G.BagManager():addRonglu(_metrialTab[i][1], i)
		else
			_G.HeroManager():addRonglu(_metrialTab[i][1], i)
		end
	end
end


function hcrl_one_metrial_deal( index,id )
	-- body
	local startLv = 1
	isStar = false;
	_G.print(" id = "..id.."  "..mBtnIndex);
	if mType == 1 or mType == 3 or mType == 2 then -- 装备
		local item = _G.BagManager():getItemByBagId(id)
		_G.print(item)
		local itemBase = item.baseData;--获取物品基础属性
		local photoId = itemBase.photoId;
		local name = itemBase.name;
		local strengthenLv = item.strengthenLv;
		--local kuangIcon = getItemFrame(itemBase)	
		startLv = itemBase.startLv;	
		local mitembgId = _G.getPinjieBackground(startLv);
		local mitemkuangId = _G.getPinjieColor(startLv);
	--	mItemWidgetTab[index]:setVisible(true)
		mItemIconTab[index]:loadTexture(photoId)
		mItemBgTab[index]:loadTexture(mitembgId)
		mItemKuangTab[index]:loadTexture(mitemkuangId)
		mAddItemBtnTab[index]:setVisible(false)
		_G.SuperTools():playUiEffectNode(effectTab[index], mItemKuangTab[index],"zhujiemian_ronglu_hecheng");
		if mType == 1 then 
			equip_name[index]:setVisible(true);
			equip_name[index]:setString(name.."+"..strengthenLv)
		else
			equip_name[index]:setVisible(false);
		end	
	else
		local controlHero = _G.HeroManager():getHero(id);
	    local heroSt = controlHero:getProperty();
	  -- local subSpineId = heroSt:getUseSubSpineId()
	    local heroData = heroSt:getHeroData()
		local photoId = heroData.photoId
		startLv = heroSt:getStar()
		--local pinjie = heroSt:getPinjie();
		--local rebirthLv = heroSt:getRebirthLv();
		--local pinjieIcon = getPinjieColor(startLv+rebirthLv)
		local mitembgId = _G.getPinjieBackground(startLv);
		local mitemkuangId = _G.getPinjieColor(startLv);
		--mItemWidgetTab[index]:setVisible(true)
		mItemIconTab[index]:loadTexture(photoId)
		mItemBgTab[index]:loadTexture(mitembgId)
		mItemKuangTab[index]:loadTexture(mitemkuangId)
		mAddItemBtnTab[index]:setVisible(false)
		_G.SuperTools():playUiEffectNode(effectTab[index], mItemKuangTab[index],"zhujiemian_ronglu_hecheng");
	end
	
	if startLv >= 5 then
		isStar = true;
	end

	-- 设置消耗金币
	hcrl_calculator_CostMoney(startLv)



	-- 提示判断
	local flag = hcrl_five_metrial_full_check()
	if flag then
		local destStartLv = mMetrialTab[0][2] + 1
		local destStrengthenLv = 0
		for i=0,#mMetrialTab do
			destStrengthenLv = destStrengthenLv + mMetrialTab[i][3]
		end
		destStrengthenLv = _G.math.floor(destStrengthenLv / 5)

		if mType == 1 then

			ronglu_willgive_txt:setText(destStartLv.._G.TextManager():getText("equip2")..destStrengthenLv)
		elseif mType == 2 or mType == 4 then
			ronglu_willgive_txt:setText(destStartLv.._G.TextManager():getText("hero"))
		elseif mType == 3 then
			ronglu_willgive_txt:setText(destStartLv.._G.TextManager():getText("rune2")..destStrengthenLv)
		end
	end
end


-- 0 英雄 1装备 ，星级
function hcrl_calculator_CostMoney( startLv )
	-- body
	local cost = 0
	local rmb = 0
	local costData = _G.StarUpCostTable():getItemById(startLv)
	if mType == 1 then -- 装备
		cost = costData.m_equipRebuildCost
		rmb = costData.m_itemEquipOrienCost
		_G.print("cost1......"..cost)
	
		--cost = costData.m_heroRebuildCost
		--_G.print("cost2......"..cost)
	elseif mType == 4 then	-- TUONG: dung lai gia goc ban TQ (dong tren truoc kia bi comment)
		cost = costData.m_heroRebuildCost
	end
	
	mUpgradeCost = cost
	local myMoney = _G.UserManager():getMoney()
	local myRmb = _G.UserManager():getRmb()
	_G.print("------ cost:"..cost..", myMoney:"..myMoney)
	if myMoney < cost then
		hcrl_costMoney:setColor(_G.Color3B.RED);
	else
		hcrl_costMoney:setColor(_G.Color3B.WHITE);
	end
	if myRmb < rmb then
		hcrl_costRMB:setColor(_G.Color3B.RED);
	else
		hcrl_costRMB:setColor(_G.Color3B.WHITE);
	end	
	hcrl_costMoney:setText(cost)
	hcrl_costRMB:setText(rmb)
end


function hcrl_five_metrial_full_check( ... )
	-- body
	for i=0,mMetrialMax-1 do
		if mMetrialTab[i] == -1 then
			return false
		end
	end

	return true
end



function hcrl_init( flag, id )
	-- body
	mUpgradeCost = 0
	

	--for i=0,#mItemWidgetTab do
	--	mItemWidgetTab[i]:setVisible(false)
	--end

	--local myMoney = userMgr:getMoney(); --玩家金币
	--hcrl_myMoney:setCaption(MyGUI.UString(myMoney))
	--hcrl_data_deal();
	--hcrl_costMoney:setCaption(MyGUI.UString(0))
	hecheng_item_panel:setVisible(true)
	if flag ~= true then
		hecheng_item_panel:setVisible(false)
		mFirstSelected = true
		hcrl_five_metrial_reset()
		mAllDataTab = {}

	else -- 合成成功		
		
		--hcrl_five_metrial_reset:setVisible(true)
		hcrl_five_metrial_reset() -- 重置lua容器
		_G.print("------ hecheng:"..id)
		--local effId = "40285";
		--if mType == 3 then
		--	effId = "40340";
		--end
		--displayEffect(hcrl_itemWidgetBoss, ""..effId)
		--hcrl_itemWidgetBoss.__UserData__:setUserString("EffectHide", "asd")
		if mType == 1 or mType == 3 or mType == 2 then -- 装备
			_G.BagManager():resetRonglu();	 -- c++容器重置
			local item = _G.BagManager():getItemByBagId(id)
			local itemBase =item.baseData;--获取物品基础属性
			local itemId = itemBase.id
			local photoId = itemBase.photoId;
			--local kuangIcon = getItemFrame(itemBase)	
			local startLv = itemBase.startLv;			
			local mitembgId = _G.getPinjieBackground(startLv);
			local mitemkuangId = _G.getPinjieColor(startLv);
			hcrl_itemIcon6:loadTexture(photoId)
			hcrl_itembg6:loadTexture(mitembgId)
			hcrl_itemkuang6:loadTexture(mitemkuangId)
			--hcrl_itemIconBoss:setItemResource(0)
			--hcrl_itemIconBoss:setItemResource(kuangIcon)
			_G.SuperTools():removeWidgetEffect(hcrl_itemkuang6)
			_G.SuperTools():playUiEffectNode(40034, hcrl_itemkuang6,"zhujiemian_ronglu_hecheng");
			for i=0,4 do
				_G.SuperTools():removeWidgetEffect(mItemKuangTab[i])
			end	
			--hcrl_itemKuangBoss.__UserData__:setUserString("DataStr", "2-"..itemId)			
			hcrl_itemIcon6:setUserString("id",itemId)
			if mType == 1 then
				mClickEquipIndex = mClickEquipIndex - 1; --合成成功就减一
			elseif mType == 3 then
				mClickRuneIndex = mClickRuneIndex - 1;
			elseif mType == 2 then	
				mClickHeroIndex = mClickHeroIndex - 1;	
			end
			addItem_icon_reset()
		else
			mClickHeroIndex = mClickHeroIndex - 1;				
					
			_G.HeroManager():resetRonglu() -- c++容器重置

			local controlHero = _G.HeroManager():getHero(id);
	   		local heroSt = controlHero:getProperty();
	  
	    	local heroData = heroSt:getHeroData()
			local photoId = heroData.photoId
			local heroId = heroData.id
			startLv = heroSt:getStar()
			hcrl_itemIcon6:setUserString("id",id)
		--	local pinjie = heroSt:getPinjie();
		--	local xingji = heroSt:getStartLv() -- 星级
		--	local rebirthLv = heroSt:getRebirthLv();
		--	local pinjieIcon = getPinjieColor(xingji+rebirthLv)

			-- hcrl_itemIconBoss:setItemResource(pinjieIcon)
			-- hcrl_itemKuangBoss:setImageResource(0)
			-- hcrl_itemKuangBoss:setImageResource(photoId)
			local mitembgId = _G.getPinjieBackground(startLv);
			local mitemkuangId = _G.getPinjieColor(startLv);
			hcrl_itemIcon6:loadTexture(photoId)
			hcrl_itembg6:loadTexture(mitembgId)
			hcrl_itemkuang6:loadTexture(mitemkuangId)
			_G.SuperTools():removeWidgetEffect(hcrl_itemkuang6)
			_G.SuperTools():playUiEffectNode(40034, hcrl_itemkuang6,"zhujiemian_ronglu_hecheng");
			for i=0,4 do
				_G.SuperTools():removeWidgetEffect(mItemKuangTab[i])
			end	
		--	hcrl_itemIconBoss:setItemResource(0)
		--	hcrl_itemIconBoss:setItemResource(pinjieIcon)
			addItem_icon_reset()
		end

	end
end

function ronglu_item_tips(_sender)
 	-- body
 	local id = _sender:getUserString("id");
	_G.print("=========== id:"..id);
	if mType == 1 or mType == 3 or mType == 2 then 
	    _G.UIManager():FireEvent1s(_G.UE_SHOW, id, "tanchu_tips");
	else
		_G.UIManager():FireEvent2s(_G.UE_SHOW, "singleHero", id, "yingxiong_xiangqing2");    
	end    
end 

function ronglu_check_fuwenRedPoint()
	_G.print("===========ronglu check redPoint================");

	_G.BagManager():calculateAllItem(_G.ITEM_TYPE_RUNE)
	local size = _G.BagManager():getItemByTypeSize()
	local itemStarLvNum = {};
	for i=1, 7 do
		itemStarLvNum[i] = 0;
	end

	_G.print("rune size:" .. size);
	for i=0,size-1 do
		local itemSt = _G.BagManager():getItemByIndex(i)
		local itemBase = itemSt.baseData
		local secCat = itemBase.category2
		local heroId = (itemSt.heroIdStr ~= "" and itemSt.heroIdStr ~= "-1") and 1 or -1
		if heroId == nil then
			heroId = -1;
		end 
		--_G.print("符文属性2 = "..secCat.."  "..heroId);
		if (secCat == 203) and _G.tonumber(heroId)<=0 then  --子目录为2且无英雄装配
			local sl = itemBase.startLv;
			if(sl >= 1 and sl < 7) then
				itemStarLvNum[sl] = itemStarLvNum[sl] + 1;
			end
		end
	end

	for i=1, 6 do
		if(itemStarLvNum[i] >= 20) then
			if this:isShow() == true then
				hcrl_runeRedPoint:setVisible(true);
			end
			
			_G.UIManager():FireEvent2f(_G.UE_REAPOINT_UPDATE, 25, 1, "main"); 
			_G.print("starLv:" .. i .. " has 20!!!");
			return;
		end
	end
	if this:isShow() == true then
		hcrl_runeRedPoint:setVisible(false);
	end
	
	_G.UIManager():FireEvent2f(_G.UE_REAPOINT_UPDATE, 25, 0, "main"); 
end