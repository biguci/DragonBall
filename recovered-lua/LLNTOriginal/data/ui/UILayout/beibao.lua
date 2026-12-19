
local mSelectedHeroId;
local mSelectedEquipId;
local mType;
local mPart;
local mCurState;
local rightLoadDataFunc = {};
local rightDataParseFunc = {};
local mAllDataTab = {};
local mCurItem = nil;
local mCurBagId = -1;
local mUseNum = 1;            -- so luong DANG CHON de dung (o +/- tab Dao Cu)
local mCurIndex = -1;

local rightBtnPanel;
local rightBtnTab = {};
local rightBtnText = {};
local rightTextSelected = {};
local rightTextNormal = {};
local rightBtnNormal = {};
local rightBtnPress = {};
local leftLayoutTab = {};
--local listViewTab = {};
local heroStarTab = {};
local equipStarTab = {};
local runeStarTab = {};
local equipAttributeTab = {};
local suitNameTab = {};
local skillList = {};
local mMainStarTab = {}
local mMainCrystalInfoTab = {}  --纯晶信息

local equipItem;
local heroItem;
local propsItem;
local runeItem;

local rowItemCount = 3; -- 列表中每行的item数
local itemInterval = 3; -- 每个item的间隔

local curHeroIdFromSelectEquip = "";	--当前来至选择装备的角色id
local curPartFromSelectEquip = -1;		--当前来至选择装备的角色id的装备part
local hasEquip = false;                --当前来至选择装备的角色是否已穿这个part的装备
local lastEquipItem = nil;
local lastEquipIndex = -1;
local xqsw_num = 0; 
local fromIndex = -1;  --1:符文界面   2：熔炉
local ronglu_heroId = nil    --熔炉过来的英雄id
local ronglu_equipId = nil	--熔炉过来的装备id	
local lastAnimId = 0;   --记录上一个英雄动画的id, 用于释放spine动画

local suitAttributeRichText = nil;
local heroNameRichText = nil;
local curTableView = nil;
local curList = nil;

local fw_shengji_redpoint;

local rightLayoutTab = {}
local beibao_rightBtnPanel = nil
local Image_5 = nil

local cj_shuxing_bg_tab = {}

local crystalLv = nil

function init()
	
	local rootNode = this:getLayout();
	
	rightBtnTab[_G.BAG_STATE.EQUIP] = _G.CTypeCast:findButton(rootNode, "beibao_equipBtn");
	rightBtnTab[_G.BAG_STATE.PROPS] = _G.CTypeCast:findButton(rootNode, "beibao_propsBtn");
	rightBtnTab[_G.BAG_STATE.HERO] = _G.CTypeCast:findButton(rootNode, "beibao_heroBtn");
	rightBtnTab[_G.BAG_STATE.RUNE] = _G.CTypeCast:findButton(rootNode, "beibao_runeBtn");
	rightBtnTab[_G.BAG_STATE.CRYSTAL] = _G.CTypeCast:findButton(rootNode, "beibao_chunjingBtn");
	
	rightBtnText[_G.BAG_STATE.EQUIP] = _G.CTypeCast:findImageView(rightBtnTab[_G.BAG_STATE.EQUIP], "beibao_equipText");
	rightBtnText[_G.BAG_STATE.PROPS] = _G.CTypeCast:findImageView(rightBtnTab[_G.BAG_STATE.PROPS], "beibao_propsText");
	rightBtnText[_G.BAG_STATE.HERO] = _G.CTypeCast:findImageView(rightBtnTab[_G.BAG_STATE.HERO], "beibao_heroText");
	rightBtnText[_G.BAG_STATE.RUNE] = _G.CTypeCast:findImageView(rightBtnTab[_G.BAG_STATE.RUNE], "beibao_runeText");
	rightBtnText[_G.BAG_STATE.CRYSTAL] = _G.CTypeCast:findImageView(rootNode, "beibao_chunjingText");
	--rightBtnText[_G.BAG_STATE.EQUIP]:setString(_G.TextManager():getText("beibaoEQUIP"));
	--rightBtnText[_G.BAG_STATE.PROPS]:setString(_G.TextManager():getText("beibaoPROPS"));
	--rightBtnText[_G.BAG_STATE.HERO]:setString(_G.TextManager():getText("beibaohero"));
	--rightBtnText[_G.BAG_STATE.RUNE]:setString(_G.TextManager():getText("beibaoRUNE"));
	--rightBtnText[_G.BAG_STATE.CRYSTAL]:setString(_G.TextManager():getText("beibaoCrystal"));
	--rightBtnIcon[_G.BAG_STATE.CRYSTAL] = _G.CTypeCast:findImageView(rightBtnLayout, "chunjingbtnicon");
	
	--[[rightTextSelected[_G.BAG_STATE.EQUIP] = 8027;
	rightTextSelected[_G.BAG_STATE.PROPS] = 8029;
	rightTextSelected[_G.BAG_STATE.HERO] = 8031;
	rightTextSelected[_G.BAG_STATE.RUNE] = 8197;
	
	rightTextNormal[_G.BAG_STATE.EQUIP] = 8026;
	rightTextNormal[_G.BAG_STATE.PROPS] = 8028;
	rightTextNormal[_G.BAG_STATE.HERO] = 8030;
	rightTextNormal[_G.BAG_STATE.RUNE] = 8198;]]
	
	rightBtnNormal[_G.BAG_STATE.EQUIP] = 10033;
	rightBtnNormal[_G.BAG_STATE.PROPS] = 10242;
	rightBtnNormal[_G.BAG_STATE.HERO] = 10033;
	rightBtnNormal[_G.BAG_STATE.RUNE] = 10242;
	rightBtnNormal[_G.BAG_STATE.CRYSTAL] = 10033;
	
	rightBtnPress[_G.BAG_STATE.EQUIP] = 10243;
	rightBtnPress[_G.BAG_STATE.PROPS] = 10034;
	rightBtnPress[_G.BAG_STATE.HERO] = 10243;
	rightBtnPress[_G.BAG_STATE.RUNE] = 10034;
	rightBtnPress[_G.BAG_STATE.CRYSTAL] = 10243;
	
	rightLoadDataFunc[_G.BAG_STATE.EQUIP] = beibao_right_loadData_equip;
	rightLoadDataFunc[_G.BAG_STATE.PROPS] = beibao_right_loadData_props;
	rightLoadDataFunc[_G.BAG_STATE.HERO] = beibao_right_loadData_hero;
	rightLoadDataFunc[_G.BAG_STATE.RUNE] = beibao_right_loadData_rune;
	--rightBtnNormal[_G.BAG_STATE.CRYSTAL] = _G.CTypeCast:findImageView(rightBtnLayout, "chunjing_normal");
	rightLoadDataFunc[_G.BAG_STATE.CRYSTAL] = beibao_right_loadData_crystal;
	
	rightDataParseFunc[_G.BAG_STATE.EQUIP] = beibao_right_dataParse_equip;
	rightDataParseFunc[_G.BAG_STATE.PROPS] = beibao_right_dataParse_props;
	rightDataParseFunc[_G.BAG_STATE.HERO] = beibao_right_dataParse_hero;
	rightDataParseFunc[_G.BAG_STATE.RUNE] = beibao_right_dataParse_rune;
	--rightBtnSel[_G.BAG_STATE.CRYSTAL] = _G.CTypeCast:findImageView(rightBtnLayout, "chunjing_sel");
	rightDataParseFunc[_G.BAG_STATE.CRYSTAL] = beibao_right_dataParse_crystal;
	
	curList = zhuangbeiList;
	
	leftLayoutTab[_G.BAG_STATE.EQUIP] = zhuangbeiLayout;
	leftLayoutTab[_G.BAG_STATE.PROPS] = daojuLayout;
	leftLayoutTab[_G.BAG_STATE.HERO]  = yingxiongLayout;
	leftLayoutTab[_G.BAG_STATE.RUNE]  = fuwenLayout;
	leftLayoutTab[_G.BAG_STATE.CRYSTAL]  = chunJingLayout;
	
	mMainCrystalInfoTab.lv = _G.CTypeCast:findText(rootNode,"crystalLv")
	for i = 1,7 do
		mMainStarTab[i] = _G.CTypeCast:findImageView(rootNode,"crystalStarIcon"..i)
	end
	
	
	local layer = _G.UIManager():getUIViewByName("Item_beibao_zhuangbei"):getLayout():findChildByName("itemLayout");
	equipItem = _G.CTypeCast:cast_Layout(layer);
	
	layer = _G.UIManager():getUIViewByName("Item_beibao_yingxiong"):getLayout():findChildByName("itemLayout");
	heroItem = _G.CTypeCast:cast_Layout(layer);
	local heroText = _G.CTypeCast:findText(heroItem, "name");
	_G.RichText:create(heroText, true);  --创建英雄名字富文本 控件名为name_richText
	
	layer = _G.UIManager():getUIViewByName("Item_beibao_daoju"):getLayout():findChildByName("itemLayout");
	propsItem = _G.CTypeCast:cast_Layout(layer);

	-- layer = _G.UIManager():getUIViewByName("Item_beibao_rune"):getLayout():findChildByName("itemLayout");
	-- runeItem = _G.CTypeCast:cast_Layout(layer);
	
	runeItem = equipItem;
	
	for i=1, 7 do
		heroStarTab[i-1] = _G.CTypeCast:findImageView(rootNode, "heroStarIcon"..i);
		equipStarTab[i-1] = _G.CTypeCast:findImageView(rootNode, "equipStarIcon"..i);
		runeStarTab[i-1] = _G.CTypeCast:findImageView(rootNode, "runeStarIcon"..i);
	end
	
	for i=1, 5 do 
		equipAttributeTab[i] = _G.CTypeCast:findImageView(rootNode, "equipAttribute"..i);
	end
	for i = 0, 4 do
		skillList[i] = _G.CTypeCast:findImageView(rootNode, "btn_skill_"..(i + 1));
	end
	
	suitAttributeRichText = _G.RichText:create(suitAttributeText);
	heroNameRichText = _G.RichText:create(heroName);

	local pos = beibao_heroLevelUpBtn:getPosition();
	beibao_heroLevelUpBtn:setUserString("originalX", pos.x);
	beibao_heroLevelUpBtn:setUserString("originalY", pos.y);

	fw_shengji_redpoint = _G.CTypeCast:findImageView(rootNode, "fw_shengji_redpoint");

	bag_capacity_txt = _G.CTypeCast:findText(rootNode, "bag_capacity_txt");
	sell_item_txt = _G.CTypeCast:findText(rootNode, "sell_item_txt");
	hero_zizhi_txt = _G.CTypeCast:findText(rootNode, "hero_zizhi_txt");
	hero_power_txt = _G.CTypeCast:findText(rootNode, "hero_power_txt");
	hero_skill_txt = _G.CTypeCast:findText(rootNode, "hero_skill_txt");
	look_detail_txt = _G.CTypeCast:findText(rootNode, "look_detail_txt");
	equip_set_txt = _G.CTypeCast:findText(rootNode, "equip_set_txt"); 
	equip_unset_txt = _G.CTypeCast:findText(rootNode, "equip_unset_txt");
	crystalLv = _G.CTypeCast:findText(rootNode, "crystalLv");

	bag_capacity_txt:setString(_G.TextManager():getText("bag_capacity"))
	sell_item_txt:setString(_G.TextManager():getText("sell_item"))
	hero_zizhi_txt:setString(_G.TextManager():getText("zizhi"))
	hero_power_txt:setString(_G.TextManager():getText("power"))
	hero_skill_txt:setString(_G.TextManager():getText("skill"))
	look_detail_txt:setString(_G.TextManager():getText("look_detail"))
	equip_set_txt:setString(_G.TextManager():getText("equiped"))  
	equip_unset_txt:setString(_G.TextManager():getText("disboard"))
	
	Image_5 = _G.CTypeCast:findImageView(rootNode, "Image_5");
	beibao_rightBtnPanel = _G.CTypeCast:findImageView(rootNode, "beibao_rightBtnPanel");
	rightLayoutTab[1] = beibao_rightBtnPanel
	rightLayoutTab[2] = Image_5
	_G.IphoneXHandleRight(rightLayoutTab)
	
	for i = 1,3 do
		cj_shuxing_bg_tab[i] = {}
		cj_shuxing_bg_tab[i].bg = _G.CTypeCast:findImageView(rootNode,"cj_shuxing_bg"..i)
		cj_shuxing_bg_tab[i].name = _G.CTypeCast:findText(rootNode,"cj_shuxing_name"..i)
		cj_shuxing_bg_tab[i].value = _G.CTypeCast:findText(rootNode,"cj_shuxing_value"..i)
	end
	
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2, _arg3)

	if _ue == _G.UE_SHOW then
		this:show();
		_G.print("beibao show");
		local type1 = _arg0;
		local heroId = _arg1;
		local equipId = _arg2;
		local part = _arg3;
		
		--没到开放符文的等级，隐藏符文按钮
		if _G.UserManager():getLevel() < _G.SYS_OPENLV_RUNE then 
			beibao_runeBtn:setVisible(false);
		else
			beibao_runeBtn:setVisible(true);
		end
		--没到开放纯晶的等级，隐藏符文按钮
		if _G.UserManager():getLevel() < _G.SYS_OPENLV_CRYSTAL then 
			beibao_chunjingBtn:setVisible(false);
		else
			beibao_chunjingBtn:setVisible(true);
		end
		--根据是否有宝箱显示或隐藏红点
		beibao_props_redpoint:setVisible(_G.BagManager():isExistBox());
		
		beibao_open_state(type1, heroId, equipId, part);
		--背包状态切换
		if type1 == _G.OPEN_BAG_TYPE.NORMAL_OPEN then
			-- DA BO tab Anh Hung trong tui do thuong
			rightBtnTab[_G.BAG_STATE.HERO]:setVisible(false);
			if _arg1 == nil then 
				beibao_right_btns_state_change(_G.BAG_STATE.PROPS, true);
			else 
				beibao_right_btns_state_change(_G.tonumber(_arg1), true);
			end

		elseif type1 ==  _G.OPEN_BAG_TYPE.HERO_SELECT_EQUIP then 
			beibao_right_btns_state_change(_G.BAG_STATE.EQUIP, true);
			
		elseif type1 ==  _G.OPEN_BAG_TYPE.XINGQIUSHUOWEI_OPEN then 
			beibao_right_btns_state_change(_G.BAG_STATE.HERO, true);
			
		elseif type1 ==  _G.OPEN_BAG_TYPE.RUNE_OPEN then
			beibao_right_btns_state_change(_G.BAG_STATE.RUNE, true);
			
		elseif type1 == _G.OPEN_BAG_TYPE.RONGLU_HERO then 
			ronglu_heroId = heroId
			beibao_right_btns_state_change(_G.BAG_STATE.HERO, true);

		elseif type1 == _G.OPEN_BAG_TYPE.FENJIE_HERO  or type1 == _G.OPEN_BAG_TYPE.REDUCE_HERO or type1 == _G.OPEN_BAG_TYPE.REBIRTH_HERO then
			beibao_right_btns_state_change(_G.BAG_STATE.HERO, true);

		elseif type1 == _G.OPEN_BAG_TYPE.RONGLU_EQUIP then 
			ronglu_equipId = equipId
			beibao_right_btns_state_change(_G.BAG_STATE.EQUIP, true);

		elseif type1 == _G.OPEN_BAG_TYPE.RONGLU_CARD then          --新加狗粮
			ronglu_equipId = equipId
			beibao_right_btns_state_change(_G.BAG_STATE.PROPS, true);	
			
		elseif type1 == _G.OPEN_BAG_TYPE.RONGLU_RUNE then 
			ronglu_equipId = equipId
			beibao_right_btns_state_change(_G.BAG_STATE.RUNE, true);
			
		elseif type1 == _G.OPEN_BAG_TYPE.STRENGTHEN_OPEN then 
			mSelectedEquipId = equipId;
			beibao_right_btns_state_change(_G.BAG_STATE.EQUIP, true);
		end
		
	elseif _ue == _G.UE_HIDE then
		this:hide();
	elseif _ue == _G.UE_UPDATE then 
		if this:isShow() == false then 
			return;
		end
		
		local tag = _G.tostring(_arg0);
		if tag == "use_sell_item" then --背包使用出售物品导致item数量改变时更新
			if mType == _G.OPEN_BAG_TYPE.NORMAL_OPEN or mType == _G.OPEN_BAG_TYPE.RUNE_OPEN then 
				local itemId = _G.tonumber(_arg1);
				local useNum = _G.tonumber(_arg2);
		
				beibao_item_update(itemId, useNum);
			end
		elseif tag == "updateCurHeroStrengthen" then --升阶返回背包
			if mType == _G.OPEN_BAG_TYPE.NORMAL_OPEN and mCurState == _G.BAG_STATE.HERO  then 
				beibao_right_btns_state_change(_G.BAG_STATE.HERO, true);
			end
		elseif tag == "updateHeroLv" then --吃经验药水刷新角色等级
			heroLv:setString("LV ".._arg1);
			local heroLvText = _G.CTypeCast:findTextBMFont(mCurItem, "heroLv");
			heroLvText:setString("LV ".._arg1);
		end
	elseif _ue == _G.UE_RECEIVE_BROADCAST then
		
	end
end

function onLoadJson(_result, _jsonString)

end

function onClick(_sender)
	local name = _sender:getName();
	_G.print("click "..name);
	
	if name == "beibao_equipBtn" then
		beibao_right_btns_state_change(_G.BAG_STATE.EQUIP);
	elseif name == "beibao_propsBtn" then 
		beibao_right_btns_state_change(_G.BAG_STATE.PROPS);
	elseif name == "beibao_heroBtn" then 
		-- DA BO tab Anh Hung trong tui do thuong
		return
	elseif name == "beibao_runeBtn" then
		beibao_right_btns_state_change(_G.BAG_STATE.RUNE);
	elseif name == "beibao_chunjingBtn" then
		beibao_right_btns_state_change(_G.BAG_STATE.CRYSTAL);	
	elseif name == "beibao_backBtn" then
		_G.UIManager():FireEvent(_G.UE_SHOW, "main");
		xqsw_num = 0;
		_G.SuperTools():removeSpine(heroSpine, ""..lastAnimId);    --释放之前的spine动画
		curList:removeAllChildren();
		local srcUIName = this:getUserString("SrcUIName", true);
		_G.print("srcUIName:" .. srcUIName);
		if(srcUIName ~= nil) then
			if(srcUIName == "Item_yunyinghuodong_guaguale") then
				_G.UIManager():FireEvent1f(_G.UE_SHOW, _G.YUNYINGHUODONG_GUAGUALEPOS, "huodong_yunyinghuodong");
			else
				_G.UIManager():FireEvent(_G.UE_UPDATE, srcUIName);
			end
		end
		this:hide();
	elseif name == "beibao_cj_sellBtn" then 
			beibao_props_sell();
		local srcUIName = this:getUserString("SrcUIName");
		_G.print("srcUIName:" .. srcUIName);
		if(srcUIName ~= nil) then
			_G.UIManager():FireEvent(_G.UE_UPDATE, srcUIName);
		end
	elseif name == "beibao_sellBtn" then 
		beibao_props_sell();
	elseif name == "beibao_rune_sellBtn" then 
		beibao_props_sell();
	elseif name == "beibao_useBtn" then 
		beibao_props_use();
	elseif name == "beibao_equipReplaceBtn" then
		--此入口作废
	elseif name == "beibao_useSubBtn" then
		beibao_useNum_set(-1);
	elseif name == "beibao_useSub10Btn" then
		beibao_useNum_set(-10);
	elseif name == "beibao_useAddBtn" then
		beibao_useNum_set(1);
	elseif name == "beibao_useAdd10Btn" then
		beibao_useNum_set(10);
	elseif name == "beibao_useTenBtn" then
		_G.SuperTools():setDelayTimeForBtn(beibao_useTenBtn, 0.5); 
		beibao_props_useTen();
	elseif name == "beibao_runeLevelUpBtn" then
		beibao_rune_levelUp();
	elseif name == "beibao_runeComposeBtn" then
		beibao_rune_compose();
	elseif name == "beibao_runeFangruBtn" then  --替换
		beibao_rune_replace(1);
	elseif name == "beibao_runeUnloadBtn"  then  --卸下
		beibao_rune_replace(2);
	elseif name == "beibao_heroselect_Btn" then 
		if mType == _G.OPEN_BAG_TYPE.XINGQIUSHUOWEI_OPEN then
			beibao_xingqiushouwei_select();
			_G.SuperTools():removeSpine(heroSpine, ""..lastAnimId);    --释放之前的spine动画
		--elseif mType == _G.OPEN_BAG_TYPE.RONGLU_CARD then
		--	beibao_rongluhero_select();
			--_G.SuperTools():removeSpine(heroSpine, ""..lastAnimId);    --释放之前的spine动画
		elseif mType == _G.OPEN_BAG_TYPE.RONGLU_HERO then	-- chon TUONG LIEU cho nha may dung hop
			beibao_rongluhero_select();
			_G.SuperTools():removeSpine(heroSpine, ""..lastAnimId);
		elseif mType == _G.OPEN_BAG_TYPE.FENJIE_HERO or mType == _G.OPEN_BAG_TYPE.REDUCE_HERO or mType == _G.OPEN_BAG_TYPE.REBIRTH_HERO then
			beibao_fenjiehero_select();
			_G.SuperTools():removeSpine(heroSpine, ""..lastAnimId);    --释放之前的spine动画	
		end	
	elseif name == "beibao_equipselct_Btn"	then
		if mType == _G.OPEN_BAG_TYPE.RONGLU_EQUIP then 
			beibao_rongluequip_select();
		elseif mType == _G.OPEN_BAG_TYPE.STRENGTHEN_OPEN then
			beibao_strengthen_select();
		end
	elseif name == "beibao_cardselect_Btn" then
		beibao_rongluhero_select();
	elseif name == "beibao_runeselect_Btn"	then
		_G.print("beibao_rongluequip_select")
		beibao_ronglurune_select();
	elseif name == "beibao_heroDetailBtn" then 
		beibao_hero_detail();
	elseif name == "beibao_equipForgeBtn" then 
		beibao_equip_forge();
	elseif name == "beibao_equipStrengthenBtn" then
		beibao_equip_strengthen();
	elseif name == "beibao_heroLevelUpBtn" then
	--	local bagId = mCurItem:getUserString("bagId");
		local bagId = mCurBagId;
		if bagId ~= nil then 
			local controlHero = _G.HeroManager():getHeroFromCallMap(bagId);
			local heroProp = controlHero:getProperty();
			_G.UIManager():getUIViewByName("tanchu_shengji_jingyan"):setUserString("SrcUIName", this:getName());
			_G.UIManager():FireEvent1s(_G.UE_SHOW, heroProp:getInstanceId(), "tanchu_shengji_jingyan");
		end
	elseif name == "beibao_heroStrengthenBtn" then
	--	local bagId = mCurItem:getUserString("bagId");
		local bagId = mCurBagId;
		if bagId ~= nil then 
			local controlHero = _G.HeroManager():getHeroFromCallMap(bagId);
			local heroProp = controlHero:getProperty();
			if heroProp:getStrengthenLv() < _G.MAX_HERO_STRENGTHENLV then -- 小于最大等级才打开升阶界面
				_G.UIManager():getUIViewByName("yingxiong_shengjie"):setUserString("SrcUIName", this:getName());
				_G.UIManager():FireEvent1s(_G.UE_SHOW, heroProp:getInstanceId(), "yingxiong_shengjie");
			else
				_G.MsgBox():addConfirmAgain2("", _G.TextManager():getText("Tips_maxLevel"), "", "");
			end
		end	
	elseif name == "beibao_equip_Btn" then 
		beibao_select_equip();
	elseif name == "beibao_uploadEquip_Btn" then 
		beibao_upload_equip();
	elseif _G.SuperTools():hasTag(name, "btn_skill") == true then  
		local index = _G.SuperTools():getNumByWidgetName(name, "_") - 1;
		local skillId = skillList[index]:getUserString("skillId");
		_G.UIManager():FireEvent2s(_G.UE_SHOW, mCurBagId, _G.tonumber(skillId), "Tips_jineng");
	end	
end

function updateChunJingRightInfo(_showGradientTips)
	local heroProp = _G.HeroManager():getHeroFromCallMap(mMainSelHeroId):getProperty();
	local crystalSize = heroProp:getEquipCrystalSize();
		if crystalSize <= 0 then
		mMainCrystalInfoTab.lv:setString("LV--")
		end
		
		for i = 1,7 do
			if i <= 4 then
				mMainStarTab[i]:loadTexture(5005)
			else
			mMainStarTab[i]:loadTexture(5006)
			end
		end
	
	setEquipCrystalInfo(1)
	
end

function setEquipCrystalInfo(_index)
	local heroProp = _G.HeroManager():getHeroFromCallMap(mMainSelHeroId):getProperty();
	local heroCrystal_St = heroProp:getHeroCrystalByPart(_index)
	local crystalBagId = heroCrystal_St.mCrystalShareId
	local itemSt = _G.BagManager():getItemByBagId(crystalBagId)
	local crystalLv = itemSt.forgeLv;
	mMainCrystalInfoTab.lv:setString("Lv "..crystalLv)
		for i = 1,7 do
			if i <= 4 then
				mMainStarTab[i]:loadTexture(5005)
			else
			mMainStarTab[i]:loadTexture(5006)
		end
	end
end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	local name = _sender:getName();
	_G.print("---------sender "..name);
	_G.print("---------touchSender ".._touchSender:getName());
--	beibao_ItemOnClicked(_touchSender);
end

--根据打开状态改变相应控件显示
function beibao_open_state(type1, heroId, equipId, part)
	
	mType = _G.tonumber(type1);
	_G.print("---------mType "..mType);
	--选择装备时需要把list缩短，这里把它复原
	local size = curList:getSize();
	curList:setSize(size.width, 636);
	
	if type1 == _G.OPEN_BAG_TYPE.NORMAL_OPEN then
		_G.print("NORMAL_OPEN");	
		beibao_rightBtnPanel:setVisible(true);
		
		beibao_equipForgeBtn:setVisible(true);
		beibao_equipStrengthenBtn:setVisible(true);
		beibao_useTenBtn:setVisible(true);
		beibao_sellBtn:setVisible(true);
		beibao_equipselct_Btn:setVisible(false);
		beibao_equip_Btn:setVisible(false);
		beibao_uploadEquip_Btn:setVisible(false);
		
		beibao_heroLevelUpBtn:setVisible(true)
		beibao_heroStrengthenBtn:setVisible(true)
		beibao_heroselect_Btn:setVisible(false)	
		beibao_cardselect_Btn:setVisible(false);
		beibao_runeLevelUpBtn:setVisible(true);
		beibao_runeComposeBtn:setVisible(true);	
		beibao_runeUnloadBtn:setVisible(false);
		beibao_rune_sellBtn:setVisible(true);
		beibao_runeFangruBtn:setVisible(false);
		beibao_runeselect_Btn:setVisible(false);
	elseif type1 == _G.OPEN_BAG_TYPE.HERO_SELECT_EQUIP then
		_G.print("HERO_SELECT_EQUIP");
		curHeroIdFromSelectEquip = heroId;
		curPartFromSelectEquip = equipId;--equipId实际传过来是partid
		hasEquip = false;
		
		beibao_rightBtnPanel:setVisible(false);	
		beibao_equipForgeBtn:setVisible(true);
		beibao_equipStrengthenBtn:setVisible(true);
		beibao_equipselct_Btn:setVisible(false);	
		beibao_equip_Btn:setVisible(false);
		beibao_uploadEquip_Btn:setVisible(false);
		
		--选择装备时需要把list缩短
		local size = curList:getSize();
		curList:setSize(size.width, 556);
	elseif type1 == _G.OPEN_BAG_TYPE.XINGQIUSHUOWEI_OPEN then
		_G.print("XINGQIUSHUOWEI_OPEN");
		beibao_rightBtnPanel:setVisible(false);
		beibao_heroLevelUpBtn:setVisible(false)
		beibao_heroStrengthenBtn:setVisible(false)
		beibao_heroselect_Btn:setVisible(true)	
		
	elseif type1 == _G.OPEN_BAG_TYPE.RUNE_OPEN then
		_G.print("fuck you ! rune open!!!!");
		beibao_rightBtnPanel:setVisible(false);
		mPart = _G.tonumber(part);
		mSelectedEquipId = _G.tostring(equipId);
		
		beibao_runeLevelUpBtn:setVisible(false);
		beibao_runeComposeBtn:setVisible(false);
		beibao_runeUnloadBtn:setVisible(true);
		beibao_rune_sellBtn:setVisible(false);
		beibao_runeFangruBtn:setVisible(true);
		beibao_runeselect_Btn:setVisible(false);
		
	elseif type1 == _G.OPEN_BAG_TYPE.RONGLU_CARD then
		_G.print("RONGLU_CARD");
		beibao_rightBtnPanel:setVisible(false);		
		beibao_heroLevelUpBtn:setVisible(false);
		beibao_heroStrengthenBtn:setVisible(false);
		beibao_useTenBtn:setVisible(false);
		beibao_sellBtn:setVisible(false);
		beibao_cardselect_Btn:setVisible(true);
	elseif type1 == _G.OPEN_BAG_TYPE.FENJIE_HERO  or type1 == _G.OPEN_BAG_TYPE.REDUCE_HERO or type1 == _G.OPEN_BAG_TYPE.REBIRTH_HERO or type1 == _G.OPEN_BAG_TYPE.RONGLU_HERO then
		_G.print("FENJIE_HERO");
		beibao_rightBtnPanel:setVisible(false);		
		beibao_heroLevelUpBtn:setVisible(false);
		beibao_heroStrengthenBtn:setVisible(false);
		beibao_heroselect_Btn:setVisible(true);		
	
	elseif type1 == _G.OPEN_BAG_TYPE.RONGLU_EQUIP then
		_G.print("RONGLU_EQUIP")
		beibao_rightBtnPanel:setVisible(false);		
		beibao_equipForgeBtn:setVisible(false)
		beibao_equipStrengthenBtn:setVisible(false)
		beibao_equipselct_Btn:setVisible(true)	
		beibao_equip_Btn:setVisible(false);
		beibao_uploadEquip_Btn:setVisible(false);
		
	elseif type1 == _G.OPEN_BAG_TYPE.RONGLU_RUNE then
		_G.print("RONGLU_RUNE")
		beibao_rightBtnPanel:setVisible(false);	
		beibao_runeLevelUpBtn:setVisible(false);
		beibao_runeComposeBtn:setVisible(false);
		beibao_runeUnloadBtn:setVisible(false);
		beibao_rune_sellBtn:setVisible(true);
		beibao_runeFangruBtn:setVisible(false);
		beibao_runeselect_Btn:setVisible(true);
		
	elseif type1 == _G.OPEN_BAG_TYPE.STRENGTHEN_OPEN then 
		_G.print("STRENGTHEN_OPEN")
		beibao_rightBtnPanel:setVisible(false);		
		beibao_equipForgeBtn:setVisible(false)
		beibao_equipStrengthenBtn:setVisible(false)
		beibao_equipselct_Btn:setVisible(true);
		beibao_equip_Btn:setVisible(false);
		beibao_uploadEquip_Btn:setVisible(false);
		
	end
end

--切换背包状态
function beibao_right_btns_state_change(state, forceRefresh)	
	if forceRefresh ~= true then
		if state == mCurState then 
			return;
		end
	end
	_G.print("change state "..state);
	mCurState = state;
	mCurItem = nil;
	mCurBagId = -1;
	mCurIndex = -1;
	
	curList:removeAllChildren(); 
	
	for loop =1, #rightBtnTab do
		if mCurState == loop then
		--	listViewTab[loop]:setVisible(true);
			rightBtnText[loop]:loadTexture(rightTextSelected[loop]);
			rightLoadDataFunc[loop]();       --调用相应的加载函数加载右侧物品数据
			rightBtnTab[loop]:loadTextureNormal(rightBtnPress[loop]);    
			rightBtnTab[loop]:loadTexturePressed(rightBtnNormal[loop]);   
			rightBtnTab[loop]:restoreLastContentSize();       --加载图片后，图片大小会变成原图大小，需要重新设置成原来的大小
		--	listViewTab[loop]:scrollToTop(0, false);
		else
		--	listViewTab[loop]:setVisible(false);
			rightBtnText[loop]:loadTexture(rightTextNormal[loop]);
			rightBtnTab[loop]:loadTextureNormal(rightBtnNormal[loop]);   
			rightBtnTab[loop]:loadTexturePressed(rightBtnPress[loop]); 
			rightBtnTab[loop]:restoreLastContentSize();       --加载图片后，图片大小会变成原图大小，需要重新设置成原来的大小
		end
	
	end
	
	--英雄穿装备，初始化英雄所穿的上件装备信息
	if mType == _G.OPEN_BAG_TYPE.HERO_SELECT_EQUIP then 
		if hasEquip == true then 
			lastEquipIndex = 0;
			lastEquipItem = mCurItem;
		else
			lastEquipIndex = -1;
			lastEquipItem = nil;
		end
	end
	
	-- 当列表为空或者英雄没穿装备时，不自动选择第一个
	if mAllDataTab[0] ~= nil and not(mType == _G.OPEN_BAG_TYPE.HERO_SELECT_EQUIP and hasEquip == false) then   
		-- local firstItem = listViewTab[mCurState]:getItem(0):getChildByName("0");
		beibao_ItemOnClicked(0, mCurItem);
	else
		beibao_ItemOnClicked(-1);
	end
end

--道具加载
function beibao_right_loadData_props( ... )
	-- body
	_G.print("---- beibao_right_loadData_props");
	
		_G.BagManager():calculateAllItem(_G.ITEM_TYPE_CONSUME_NOT_FRAGMENT);
		local size = _G.BagManager():getItemByTypeSize()
		
		local equipHeroNums = _G.BagManager():getEquipHeroSize();--返回装备和道具的总长度
		
		local bagSize = _G.BagManager():getBagSize();
		beibao_showNum(bagSize);
		
		mAllDataTab = {};
	--	daojuList:removeAllItems();
		local tmpIndex = 0;	
	    local allConsumeTmpTab = {}; -- 临时容器

		for i=0,size-1 do
			local itemSt = _G.BagManager():getItemByIndex(i);--获取背包列表中的物品信息	
			local itemId = itemSt.bagId;
			local tempId = itemSt.id
			local starlv = itemSt.baseData.startLv;

			local itemData = {};
			itemData.index = i; -- 索引
			itemData.bagId = itemId; -- id
			itemData.selected = false; -- 是否选中
			itemData.starlv = starlv; -- 装备星级
			itemData.tempId = tempId; -- id

			_G.table.insert(allConsumeTmpTab, itemData)
			--mAllDataTab[i] = itemData;
		end

	if mType == _G.OPEN_BAG_TYPE.NORMAL_OPEN  then
		
		for k,v in _G.pairs(allConsumeTmpTab) do
			mAllDataTab[tmpIndex] = v;
			mAllDataTab[tmpIndex].index = tmpIndex;
			tmpIndex = tmpIndex + 1;
		end

	elseif mType == _G.OPEN_BAG_TYPE.RONGLU_CARD then
		local samestar = {}
		local star6 = {}
		local card = {}
		_G.print("ronglu_equipId......"..ronglu_equipId)
		if ronglu_equipId == "" then
			--选出升阶卡
			for k,v in _G.pairs(allConsumeTmpTab) do    
				if (v.tempId == 8005) or (v.tempId == 8006) or (v.tempId == 8007) or (v.tempId == 8008) then 
					_G.table.insert(card, v);
				end	
			end	
			-- 过滤7星
			for k,v in _G.pairs(card) do    
				if v.starlv < 7 then 
					_G.table.insert(star6, v);
				end	
			end	
		
			for k,v in _G.pairs(star6) do
				mAllDataTab[tmpIndex] = v;
				mAllDataTab[tmpIndex].index = tmpIndex;
				tmpIndex = tmpIndex + 1;
			end
		else
			local dataTab = _G.split(ronglu_equipId, "-")
			local itemSt = _G.BagManager():getItemByBagId(dataTab[2])
			local ronglu_startLv = itemSt.baseData.startLv;
			_G.print("ronglu_startLv........."..ronglu_startLv)
			--选出升阶卡
			for k,v in _G.pairs(allConsumeTmpTab) do    
				if (v.tempId == 8005) or (v.tempId == 8006) or (v.tempId == 8007) or (v.tempId == 8008) then 
					_G.table.insert(card, v);
				end	
			end	

			for k,v in _G.pairs(card) do 
				if v.starlv == ronglu_startLv then
					_G.table.insert(samestar,v)
				end	
			end	

			-- 把上次选择的去掉
			local diffId = {};
			for k,v in _G.pairs(dataTab) do
				for o,p in _G.pairs(samestar) do 					
					if p.bagId == dataTab[k] then
						_G.table.remove(samestar,o)
						break;
					end				
				end
			end

			for k,v in _G.pairs(samestar) do
				mAllDataTab[tmpIndex] = v;
				mAllDataTab[tmpIndex].index = tmpIndex;
				tmpIndex = tmpIndex + 1;
			end
		end	
	end	

	local layer = _G.UIManager():getUIViewByName("Item_beibao_daoju"):getLayout():findChildByName("itemLayout");
	propsItem = _G.CTypeCast:cast_Layout(layer);

	if mAllDataTab[0] ~= nil then 
		--mAllDataTab索引从0开始，#mAllDataTab + 1才是显示物品数
		local colNum = _G.math.ceil((#mAllDataTab + 1)/ rowItemCount); 
		--table作为child被add到listview上，pushbackCustomItem参数是widget
		curTableView = _G.CustomTableView:create(curList, colNum, propsItem, rowItemCount); 
	end

	
end

-- 道具解析
function beibao_right_dataParse_props( _itemData, needItem)

	-- body
	local index = _itemData.index;
	local bagId = _itemData.bagId;
	local selected = _itemData.selected;

	local itemSt = _G.BagManager():getItemByBagId(bagId);--获取背包列表中的物品信息		
	local itemId = itemSt.id;
	local itemBase = itemSt.baseData;--获取物品基础属性
	local num = itemSt.num;	
	local itemType = itemBase.type;
	local photoId = itemBase.photoId;
	local starLv = itemBase.startLv;
	local kuangIcon = _G.getPinjieColor(starLv);
	local bgIcon = _G.getPinjieBackground(starLv);
	local name = itemBase.name;
	
	local photoImage = _G.CTypeCast:findImageView(needItem, "photo");
	local selectImage = _G.CTypeCast:findImageView(needItem, "selected");
	local selectKuang = _G.CTypeCast:findImageView(needItem, "selectedKuang");
	local numText = _G.CTypeCast:findTextBMFont(needItem, "num");
	local kuangImage = _G.CTypeCast:findImageView(needItem, "kuang");
	local bgImage = _G.CTypeCast:findImageView(needItem, "background");
	local nameText = _G.CTypeCast:findText(needItem, "name");
	
	photoImage:loadTexture(photoId);	
	kuangImage:loadTexture(kuangIcon);
	bgImage:loadTexture(bgIcon);
	numText:setText("x"..num);
	nameText:setText(name);
	
	if (selected == true) then 
		selectImage:setVisible(false);
		selectKuang:setVisible(true);
	else	
		selectImage:setVisible(false);
		selectKuang:setVisible(false);
	end
	
	_G.print("numText = "..numText:getStringValue());
	
	needItem:setUserString("bagId", bagId);
	needItem:setVisible(true);
	
end

-- 纯晶解析
function beibao_right_dataParse_props( _itemData, needItem)

	-- body
	local index = _itemData.index;
	local bagId = _itemData.bagId;
	local selected = _itemData.selected;

	local itemSt = _G.BagManager():getItemByBagId(bagId);--获取背包列表中的物品信息		
	local itemId = itemSt.id;
	local itemBase = itemSt.baseData;--获取物品基础属性
	local num = itemSt.num;	
	local itemType = itemBase.type;
	local photoId = itemBase.photoId;
	local starLv = itemBase.startLv;
	local kuangIcon = _G.getPinjieColor(starLv);
	local bgIcon = _G.getPinjieBackground(starLv);
	local name = itemBase.name;
	
	local photoImage = _G.CTypeCast:findImageView(needItem, "photo");
	local selectImage = _G.CTypeCast:findImageView(needItem, "selected");
	local selectKuang = _G.CTypeCast:findImageView(needItem, "selectedKuang");
	local numText = _G.CTypeCast:findTextBMFont(needItem, "num");
	local kuangImage = _G.CTypeCast:findImageView(needItem, "kuang");
	local bgImage = _G.CTypeCast:findImageView(needItem, "background");
	local nameText = _G.CTypeCast:findText(needItem, "name");
	
	photoImage:loadTexture(photoId);	
	kuangImage:loadTexture(kuangIcon);
	bgImage:loadTexture(bgIcon);
	numText:setText("x"..num);
	nameText:setText(name);
	
	if (selected == true) then 
		selectImage:setVisible(false);
		selectKuang:setVisible(true);
	else	
		selectImage:setVisible(false);
		selectKuang:setVisible(false);
	end
	
	_G.print("numText = "..numText:getStringValue());
	
	needItem:setUserString("bagId", bagId);
	needItem:setVisible(true);
	
end

--装备加载
function beibao_right_loadData_equip( ... )
	
	_G.print("---- beibao_right_loadData_equip = "..mType.."   "..mCurState);
	local size = 0;
	local equipHeroNums = _G.BagManager():getEquipHeroSize();--返回装备和道具 符文的总长度
	
	if mType == _G.OPEN_BAG_TYPE.NORMAL_OPEN or mType == _G.OPEN_BAG_TYPE.RONGLU_EQUIP then 
		_G.BagManager():calculateAllItem(_G.ITEM_TYPE_EQUIP);
		size = _G.BagManager():getItemByTypeSize();
	elseif mType == _G.OPEN_BAG_TYPE.HERO_SELECT_EQUIP then 
		_G.print("===========curPartFromSelectEquip:"..curPartFromSelectEquip.."    curHeroIdFromSelectEquip:"..curHeroIdFromSelectEquip);
		_G.BagManager():calculateHeroEquip(curPartFromSelectEquip, curHeroIdFromSelectEquip);
		size = _G.BagManager():getItemByTypeSize();
	elseif mType == _G.OPEN_BAG_TYPE.STRENGTHEN_OPEN then 
		_G.BagManager():calculateDuanzao(mSelectedEquipId);
		size = _G.BagManager():getItemByTypeSize();
	end
	
	local bagSize = _G.BagManager():getBagSize();
	beibao_showNum(bagSize);
	
	local tmpIndex = 0;
	mAllDataTab = {};
    local allHeroTmpTab = {}; -- 临时容器
	
	for i=0,size-1 do
		local itemSt =  _G.BagManager():getItemByIndex(i);--获取背包列表中的物品信息	
		local itemId = itemSt.bagId;
		local heroId = itemSt.heroIdStr;
		local starlv = itemSt.baseData.startLv;

		local itemData = {}
		itemData.index = i; -- 索引
		itemData.bagId = itemId; -- id
		itemData.selected = false; -- 是否选中
		itemData.heroId = heroId; -- 英雄id
		itemData.starlv = starlv; -- 装备星级

		_G.table.insert(allHeroTmpTab, itemData)
	end	
	
	if mType == _G.OPEN_BAG_TYPE.NORMAL_OPEN  then
		local dressTab = {};
		local undressTab = {};

		-- 将已穿装备与未穿的分离
		for k,v in _G.pairs(allHeroTmpTab) do
			if mType == _G.OPEN_BAG_TYPE.NORMAL_OPEN and v.heroId ~= "" then
				_G.table.insert(dressTab, v);
			else
				_G.table.insert(undressTab, v);
			end
		end

		-- 重组并将已穿装备放在前面
		for k,v in _G.pairs(dressTab) do
			mAllDataTab[tmpIndex] = v;
			mAllDataTab[tmpIndex].index = tmpIndex;
			tmpIndex = tmpIndex + 1;
		end

		for k,v in _G.pairs(undressTab) do
			mAllDataTab[tmpIndex] = v;
			mAllDataTab[tmpIndex].index = tmpIndex;
			tmpIndex = tmpIndex + 1;
		end
	elseif mType == _G.OPEN_BAG_TYPE.RONGLU_EQUIP then               -- 熔炉装备选择 

		local dressTab = {};
		local undressTab = {};
		local samestar = {}
		local star6 = {}
		_G.print("ronglu_equipId......"..ronglu_equipId)
		if ronglu_equipId == "" then
			-- 过滤7星
			for k,v in _G.pairs(allHeroTmpTab) do    
				if v.starlv < 7 then 
					_G.table.insert(star6, v);
				end	
			end	

			-- 将已穿装备与未穿的分离
			for k,v in _G.pairs(star6) do
				if mType == _G.OPEN_BAG_TYPE.RONGLU_EQUIP and v.heroId ~= "" then
					_G.table.insert(dressTab, v);
				else
					_G.table.insert(undressTab, v);
				end
			end

			-- 重组 将已穿装备 过滤掉
			
			for k,v in _G.pairs(undressTab) do
				mAllDataTab[tmpIndex] = v;
				mAllDataTab[tmpIndex].index = tmpIndex;
				tmpIndex = tmpIndex + 1;
			end
		else	
			local dataTab = _G.split(ronglu_equipId, "-")
			local itemSt = _G.BagManager():getItemByBagId(dataTab[2])
			local ronglu_startLv = itemSt.baseData.startLv;
			_G.print("ronglu_startLv........."..ronglu_startLv)

			for k,v in _G.pairs(allHeroTmpTab) do 
				if v.starlv == ronglu_startLv then
					_G.table.insert(samestar,v)
				end	
			end	

			-- 将已穿装备与未穿的分离
			for k,v in _G.pairs(samestar) do
				if mType == _G.OPEN_BAG_TYPE.RONGLU_EQUIP and v.heroId ~= "" then
					_G.table.insert(dressTab, v);
				else
					_G.table.insert(undressTab, v);
				end
			end

			-- 把上次选择的去掉
			local diffId = {};
			for k,v in _G.pairs(dataTab) do
				for o,p in _G.pairs(undressTab) do 					
					if p.bagId == dataTab[k] then
						_G.table.remove(undressTab,o)
						break;
					end				
				end
			end

			-- 重组 将已穿装备 过滤掉
			for k,v in _G.pairs(undressTab) do
				mAllDataTab[tmpIndex] = v;
				mAllDataTab[tmpIndex].index = tmpIndex;
				tmpIndex = tmpIndex + 1;
			end

		end	
	elseif mType == _G.OPEN_BAG_TYPE.HERO_SELECT_EQUIP then
		local dressTab = {};
		local undressTab = {};

		-- 将已穿装备与未穿的分离
		for k,v in _G.pairs(allHeroTmpTab) do
			if mType == _G.OPEN_BAG_TYPE.HERO_SELECT_EQUIP and v.heroId ~= "" then
				_G.table.insert(dressTab, v);
			else
				_G.table.insert(undressTab, v);
			end
		end
		
		-- 重组并将已穿装备放在前面
		for k,v in _G.pairs(dressTab) do
			mAllDataTab[tmpIndex] = v;
			mAllDataTab[tmpIndex].index = tmpIndex;
				
			if v.heroId == curHeroIdFromSelectEquip then   --将当前英雄所穿的放在第一个
				mAllDataTab[tmpIndex], mAllDataTab[0] = mAllDataTab[0], mAllDataTab[tmpIndex];
				mAllDataTab[0].index = 0;
				mAllDataTab[tmpIndex].index = tmpIndex;
				hasEquip = true;
			end
			
			tmpIndex = tmpIndex + 1;
		end

		for k,v in _G.pairs(undressTab) do
			mAllDataTab[tmpIndex] = v;
			mAllDataTab[tmpIndex].index = tmpIndex;
			tmpIndex = tmpIndex + 1;
		end
	elseif mType == _G.OPEN_BAG_TYPE.STRENGTHEN_OPEN then 
		for k,v in _G.pairs(allHeroTmpTab) do
			mAllDataTab[tmpIndex] = v;
			mAllDataTab[tmpIndex].index = tmpIndex;
			tmpIndex = tmpIndex + 1;
		end
	end
	
	local layer = _G.UIManager():getUIViewByName("Item_beibao_zhuangbei"):getLayout():findChildByName("itemLayout");
	equipItem = _G.CTypeCast:cast_Layout(layer);

	if mAllDataTab[0] ~= nil then 
		--mAllDataTab索引从0开始，#mAllDataTab + 1才是显示物品数
		local colNum = _G.math.ceil((#mAllDataTab + 1)/ rowItemCount); 
		--table作为child被add到listview上，pushbackCustomItem参数是widget
		curTableView = _G.CustomTableView:create(curList, colNum, equipItem, rowItemCount); 
	end
end

--装备解析
function beibao_right_dataParse_equip( _itemData, needItem )
	
	local index = _itemData.index;
	local equipId = _itemData.bagId;
	local selected = _itemData.selected;
	local heroId = _itemData.heroId;

	local itemSt = _G.BagManager():getItemByBagId(equipId)
	local itemId = itemSt.id;
	local bagId = itemSt.bagId;
	local itemBase = itemSt.baseData;--获取物品基础属性
	local photoId = itemBase.photoId;
	local starLv = itemBase.startLv;
	local kuangIcon = _G.getPinjieColor(starLv);
	local bgIcon = _G.getPinjieBackground(starLv);
	local name = itemBase.name;	
	local forgeLv = itemSt.forgeLv; -- 煅造等级
	local strengthenLv = itemSt.strengthenLv; --精炼等级
	
	-- local needItem = nil;
	-- local lastLayout = zhuangbeiList:getItem(zhuangbeiList:getItemCount() - 1);
	-- if lastLayout ~= nil then
		-- for i=1, rowItemCount - 1 do
			-- local item = lastLayout:getChildByName(""..i);
			-- if item:getTag() == 0 then  
				-- needItem = item;
				-- break;
			-- end
			--item已满创建新的item
			-- if i == rowItemCount - 1 then	
				-- local newLayout = _G.SuperTools():buildArrangeLayout(equipItem, rowItemCount, itemInterval);
				-- zhuangbeiList:pushBackCustomItem(newLayout);
				-- needItem = newLayout:getChildByName("0");
			-- end
		-- end
	-- else
		-- local newLayout = _G.SuperTools():buildArrangeLayout(equipItem, rowItemCount, itemInterval);
		-- zhuangbeiList:pushBackCustomItem(newLayout);
		-- needItem = newLayout:getChildByName("0");
	-- end
	
	local photoImage = _G.CTypeCast:findImageView(needItem, "photo");
	local forgeLvText = _G.CTypeCast:findTextBMFont(needItem, "forgeLv");
	local selectImage = _G.CTypeCast:findImageView(needItem, "selected");
	local selectKuang = _G.CTypeCast:findImageView(needItem, "selectedKuang");
--	local equipedImage = _G.CTypeCast:findImageView(needItem, "equiped");
	local equipedHeroName = _G.CTypeCast:findText(needItem, "equipHeroName");
	local strengthenLvText = _G.CTypeCast:findTextBMFont(needItem, "strengthenLv");
	local strengthenLvBg = _G.CTypeCast:findWidget(needItem, "strengthenLvBg");
	local kuangImage = _G.CTypeCast:findImageView(needItem, "kuang");
	local bgImage = _G.CTypeCast:findImageView(needItem, "background");
	local nameText = _G.CTypeCast:findText(needItem, "name");
	
	photoImage:loadTexture(photoId);	
	kuangImage:loadTexture(kuangIcon);
	bgImage:loadTexture(bgIcon);
	forgeLvText:setText("LV ".. forgeLv);
	strengthenLvText:setText("+"..strengthenLv);
	nameText:setText(name);
	
	if heroId ~= "" then  --已有英雄装备显示xxx穿戴，没有则隐藏
	--	equipedImage:setVisible(true);
		equipedHeroName:setVisible(true);
		local controlHero = _G.HeroManager():getHeroFromCallMap(heroId);
		local heroSt = controlHero:getProperty();
		local heroData = heroSt:getHeroData();
		local name = heroData.name;
		equipedHeroName:setText(_G.TextManager():getText2("equiped_by", name));
		
		-- nameText:setText(name.."  ".._G.TextManager():getText("equiped"));
		-- nameText:setColor(_G.Color3B.GREEN);
		-- nameText:setFontSize(16);
	else 
		-- equipedImage:setVisible(false);	
		-- nameText:setText(name);
		-- nameText:setColor(_G.Color3B.WHITE);
		-- nameText:setFontSize(18);
		equipedHeroName:setVisible(false);
	end
	if selected == true then 
		selectImage:setVisible(false);
		selectKuang:setVisible(true);
	else	
		selectImage:setVisible(false);
		selectKuang:setVisible(false);
	end
	if strengthenLv > 0 then
		strengthenLvBg:setVisible(true);
	else
		strengthenLvBg:setVisible(false);
	end
	
	needItem:setUserString("bagId", bagId);
	needItem:setVisible(true);
end

--英雄加载
function beibao_right_loadData_hero( ... )
	_G.print("---- beibao_right_loadData_hero");

	local size = 0;
	if mType == _G.OPEN_BAG_TYPE.NORMAL_OPEN or mType == _G.OPEN_BAG_TYPE.XINGQIUSHUOWEI_OPEN or mType == _G.OPEN_BAG_TYPE.RONGLU_HERO or mType == _G.OPEN_BAG_TYPE.FENJIE_HERO or mType == _G.OPEN_BAG_TYPE.REDUCE_HERO or mType == _G.OPEN_BAG_TYPE.REBIRTH_HERO then
		_G.HeroManager():allHero();
    	size = _G.HeroManager():getHeroPropertySize();
	end
	
	beibao_showNum(size);
	
	mAllDataTab = {};
	local tmpIndex = 0;
	local tmpDataTab = {}
	
    for i=0,size-1 do
		local heroSt = _G.HeroManager():getHeroPropertyByIndex(i);
		local heroId = heroSt:getInstanceId();
		local isKeepMine = heroSt:getKeepMine();	
		local starlv = heroSt:getStar();
		local rebirthLv = heroSt:getRebirthLv();
		local strengthenLv = heroSt:getStrengthenLv();

		local itemData = {}
		itemData.index = i; -- 索引
		itemData.bagId = heroId; -- id
		itemData.selected = false; -- 是否选中
		itemData.keepMine = isKeepMine; -- 是否守矿中
		itemData.starlv = starlv   --星级
		itemData.rebirthLv = rebirthLv;  --转生等级
		itemData.strengthenLv = strengthenLv;  --转生等级

		_G.table.insert(tmpDataTab, itemData)
	end

	if mType == _G.OPEN_BAG_TYPE.NORMAL_OPEN then
		local inTeamTab = {};
		local inFriendTab = {};
		local outTeamTab = {};
		local keepMine = {};

		-- 将守矿、上阵英雄分离
		for k,v in _G.pairs(tmpDataTab) do
			local isInTeamFlag = _G.TeamManager():isExistInTeam(v.bagId);
			local isInTeamFlag2 = _G.TeamManager():isExistInFriends(v.bagId);
			if isInTeamFlag == true then
				_G.table.insert(inTeamTab, v)
			elseif isInTeamFlag2 == true then
				_G.table.insert(inFriendTab, v)
			else
				if v.keepMine == true then
					_G.table.insert(keepMine, v)
				else
					_G.table.insert(outTeamTab, v)
				end
			end
		end
		-- 重组
		for k,v in _G.pairs(inTeamTab) do
			mAllDataTab[tmpIndex] = v;
			mAllDataTab[tmpIndex].index = tmpIndex;
			tmpIndex = tmpIndex + 1;
		end
		
		for k,v in _G.pairs(inFriendTab) do
			mAllDataTab[tmpIndex] = v;
			mAllDataTab[tmpIndex].index = tmpIndex;
			tmpIndex = tmpIndex + 1;
		end
		
		for k,v in _G.pairs(keepMine) do
			mAllDataTab[tmpIndex] = v;
			mAllDataTab[tmpIndex].index = tmpIndex;
			tmpIndex = tmpIndex + 1;
		end

		for k,v in _G.pairs(outTeamTab) do
			mAllDataTab[tmpIndex] = v;
			mAllDataTab[tmpIndex].index = tmpIndex;
			tmpIndex = tmpIndex + 1;
		end
	
	elseif mType == _G.OPEN_BAG_TYPE.RONGLU_HERO then      --熔炉选择英雄
		local inTeamTab = {};
		local outTeamTab = {};
		local keepMine = {};
		local samestar = {};
		local star6 = {};

		if ronglu_heroId == "" then  
			--过滤掉6星,说是封测不让合出7星，以后再改回来                           
			for k,v in _G.pairs(tmpDataTab) do
				if v.starlv < 7 then 	-- da mo lai: cho hop len 7 sao (ban goc chan tam luc closed-beta)
					_G.table.insert(star6, v)
				end	

			end	
			
			for k,v in _G.pairs(star6) do
				local isInTeamFlag = _G.TeamManager():isExistInTeam(v.bagId);
				local isInTeamFlag2 = _G.TeamManager():isExistInFriends(v.bagId);
				if isInTeamFlag == true or isInTeamFlag2 == true then
					_G.table.insert(inTeamTab, v)
				else
					if v.keepMine == true then
						_G.table.insert(keepMine, v)
					else
						_G.table.insert(outTeamTab, v)
					end
				end
			end
			-- 重组，去掉上阵，守矿
			
			for k,v in _G.pairs(outTeamTab) do
				mAllDataTab[tmpIndex] = v;
				mAllDataTab[tmpIndex].index = tmpIndex;
				tmpIndex = tmpIndex + 1;
			end

		else					
			local dataTab = _G.split(ronglu_heroId, "-")

			local controlHero = _G.HeroManager():getHeroFromCallMap(dataTab[2]);
			local heroSt = controlHero:getProperty();
			local rongluherostar = heroSt:getStar();
			_G.print("herostar.............."..rongluherostar)
			for k,v in _G.pairs(dataTab) do
				_G.print(dataTab[k]);				
			end	
			for k,v in _G.pairs(tmpDataTab) do
				if v.starlv == rongluherostar then
					_G.table.insert(samestar,v)
				end	
			end	

			-- 将守矿、上阵英雄分离
			for k,v in _G.pairs(samestar) do
				local isInTeamFlag = _G.TeamManager():isExistInTeam(v.bagId);
				local isInTeamFlag2 = _G.TeamManager():isExistInFriends(v.bagId);
				if isInTeamFlag == true or isInTeamFlag2 == true then
					_G.table.insert(inTeamTab, v)
				else
					if v.keepMine == true then
						_G.table.insert(keepMine, v)
					else
						_G.table.insert(outTeamTab, v)
					end
				end
			end
			-- 把上次选择的去掉
			local diffId = {};
			for k,v in _G.pairs(dataTab) do
				for o,p in _G.pairs(outTeamTab) do 					
					if p.bagId == dataTab[k] then
						_G.table.remove(outTeamTab,o)
						break;
					end				
				end
			end

			for k,v in _G.pairs(outTeamTab) do
				mAllDataTab[tmpIndex] = v;
				mAllDataTab[tmpIndex].index = tmpIndex;
				tmpIndex = tmpIndex + 1;
			end

		end
	
	elseif mType == _G.OPEN_BAG_TYPE.FENJIE_HERO then      --分解选择英雄
		local inTeamTab = {};
		local outTeamTab = {};
		local keepMine = {};
		local rebirthTab = {};
		local strengthenTab = {};
		for k,v in _G.pairs(tmpDataTab) do
			local isInTeamFlag = _G.TeamManager():isExistInTeam(v.bagId);
			local isInTeamFlag2 = _G.TeamManager():isExistInFriends(v.bagId);
			if isInTeamFlag == true or isInTeamFlag2 == true then
				_G.table.insert(inTeamTab, v)
			else
				if v.keepMine == true then
					_G.table.insert(keepMine, v)
				else
					_G.table.insert(outTeamTab, v)
				end
			end
		end

		for k,v in _G.pairs(outTeamTab) do 
			if v.rebirthLv <1 then 
				_G.table.insert(rebirthTab, v)
			end	
		end	

		for k,v in _G.pairs(rebirthTab) do 
			if v.strengthenLv == 0 then
				_G.table.insert(strengthenTab, v)
			end	
		end	

		for k,v in _G.pairs(strengthenTab) do
			mAllDataTab[tmpIndex] = v;
			mAllDataTab[tmpIndex].index = tmpIndex;
			tmpIndex = tmpIndex + 1;
		end

	elseif mType == _G.OPEN_BAG_TYPE.REDUCE_HERO then               -- 退化选择英雄
		local inTeamTab = {};
		local outTeamTab = {};
		local keepMine = {};
		local rebirthTab = {};
		local strengthenTab = {};
		for k,v in _G.pairs(tmpDataTab) do
			local isInTeamFlag = _G.TeamManager():isExistInTeam(v.bagId);
			local isInTeamFlag2 = _G.TeamManager():isExistInFriends(v.bagId);
			if isInTeamFlag == true or isInTeamFlag2 == true then
				_G.table.insert(inTeamTab, v)
			else
				if v.keepMine == true then
					_G.table.insert(keepMine, v)
				else
					_G.table.insert(outTeamTab, v)
				end
			end
		end

		for k,v in _G.pairs(outTeamTab) do 
			if v.rebirthLv <1 then 
				_G.table.insert(rebirthTab, v)
			end	
		end	

		for k,v in _G.pairs(rebirthTab) do 
			if v.strengthenLv > 0 then
				_G.table.insert(strengthenTab, v)
			end	
		end	

		for k,v in _G.pairs(strengthenTab) do
			mAllDataTab[tmpIndex] = v;
			mAllDataTab[tmpIndex].index = tmpIndex;
			tmpIndex = tmpIndex + 1;
		end

	elseif mType == _G.OPEN_BAG_TYPE.REBIRTH_HERO then      --重生选择英雄
		local inTeamTab = {};
		local outTeamTab = {};
		local keepMine = {};
		local rebirthTab = {};
		for k,v in _G.pairs(tmpDataTab) do
			local isInTeamFlag = _G.TeamManager():isExistInTeam(v.bagId);
			local isInTeamFlag2 = _G.TeamManager():isExistInFriends(v.bagId);
			if isInTeamFlag == true or isInTeamFlag2 == true then
				_G.table.insert(inTeamTab, v)
			else
				if v.keepMine == true then
					_G.table.insert(keepMine, v)
				else
					_G.table.insert(outTeamTab, v)
				end
			end
		end

		for k,v in _G.pairs(outTeamTab) do 
			if v.rebirthLv >0 then 
				_G.table.insert(rebirthTab, v)
			end	
		end	
		for k,v in _G.pairs(rebirthTab) do
			mAllDataTab[tmpIndex] = v;
			mAllDataTab[tmpIndex].index = tmpIndex;
			tmpIndex = tmpIndex + 1;
		end


	elseif mType == _G.OPEN_BAG_TYPE.XINGQIUSHUOWEI_OPEN then
		local inTeamTab = {};
		local inFriendTab = {};
		local outTeamTab = {};
		local keepMine = {}; 
		-- 将守矿、英雄分离
		for k,v in _G.pairs(tmpDataTab) do

			if v.keepMine == true then
				_G.table.insert(keepMine, v)
			else
				local isInTeamFlag = _G.TeamManager():isExistInTeam(v.bagId);
				local isInTeamFlag2 = _G.TeamManager():isExistInFriends(v.bagId);
				if isInTeamFlag == true then
					_G.table.insert(inTeamTab, v)
				elseif isInTeamFlag2 == true then 
					_G.table.insert(inFriendTab, v)
				else
					_G.table.insert(outTeamTab, v)
				end
			end
		end
		-- 重组
		for k,v in _G.pairs(inTeamTab) do
			mAllDataTab[tmpIndex] = v;
			mAllDataTab[tmpIndex].index = tmpIndex;
			tmpIndex = tmpIndex + 1;
		end
		for k,v in _G.pairs(inFriendTab) do
			mAllDataTab[tmpIndex] = v;
			mAllDataTab[tmpIndex].index = tmpIndex;
			tmpIndex = tmpIndex + 1;
		end
		for k,v in _G.pairs(outTeamTab) do
			mAllDataTab[tmpIndex] = v;
			mAllDataTab[tmpIndex].index = tmpIndex;
			tmpIndex = tmpIndex + 1;
		end
	end
	
	local layer = _G.UIManager():getUIViewByName("Item_beibao_yingxiong"):getLayout():findChildByName("itemLayout");
	heroItem = _G.CTypeCast:cast_Layout(layer);
	local heroText = _G.CTypeCast:findText(heroItem, "name");
	if heroText:findChildByName("name_richText") == nil then  --yingxiong_shengjie也有用这个item,防止重复创建richtext
		_G.RichText:create(heroText, true);  --创建英雄名字富文本 控件名为name_richText
	end

	if mAllDataTab[0] ~= nil then 
		--mAllDataTab索引从0开始，#mAllDataTab + 1才是显示物品数
		local colNum = _G.math.ceil((#mAllDataTab + 1)/ rowItemCount); 
		--table作为child被add到listview上，pushbackCustomItem参数是widget
		curTableView = _G.CustomTableView:create(curList, colNum, heroItem, rowItemCount); 
	end
end

--英雄解析
function beibao_right_dataParse_hero( _itemData, needItem)
	local index = _itemData.index;
	local heroId = _itemData.bagId;
	local selected = _itemData.selected;
	local isKeepMine = _itemData.keepMine;

	local controlHero = _G.HeroManager():getHeroFromCallMap(heroId);
	local heroSt = controlHero:getProperty();
	local heroIdClientId = heroSt:getHeroId();
	
	local heroData = heroSt:getHeroData();
	local subSpineId = heroSt:getUseSubSpineId();		
--	local photoId = heroData:getPhotoId(subSpineId);   
	local photoId = heroData.photoId;
	local name = heroData.name;
	local starLv = heroSt:getStar();
	local rebirthLV = heroSt:getRebirthLv();
	local kuangIcon = _G.getPinjieColor(starLv);
	local bgIcon = _G.getPinjieBackground(starLv);
    local pinjie = heroSt:getPinjie();
    local heroType = heroData.type;-- 英雄类型
    local heroLv = heroSt:getLevel();   --
	local strengthenLv = heroSt:getStrengthenLv();
	
	local hasAddfightData = controlHero:getFightDataForView(true);	--加装备buff的数据
	local fightPower = hasAddfightData.fightPower;	--战斗力
	
	local photoImage = _G.CTypeCast:findImageView(needItem, "photo");
	local heroLvText = _G.CTypeCast:findTextBMFont(needItem, "heroLv");
	local selectImage = _G.CTypeCast:findImageView(needItem, "selected");
	local selectKuang = _G.CTypeCast:findImageView(needItem, "selectedKuang");
	local isInTeamImage = _G.CTypeCast:findImageView(needItem, "isInTeam");
	local strengthenLvText = _G.CTypeCast:findTextBMFont(needItem, "strengthenLv");
	local strengthenLvBg = _G.CTypeCast:findImageView(needItem, "strengthenLvBg");
	local kuangImage = _G.CTypeCast:findImageView(needItem, "kuang");
	local bgImage = _G.CTypeCast:findImageView(needItem, "background");
	--local nameText = _G.CTypeCast:findRichText(needItem, "name_richText");
	local nameText = _G.CTypeCast:findText(needItem, "name");
	--_G.RichText:create(nameText, true); 

	photoImage:loadTexture(photoId);	
	kuangImage:loadTexture(kuangIcon);
	bgImage:loadTexture(bgIcon);
	heroLvText:setText("LV ".. heroLv);
	strengthenLvText:setText("+"..strengthenLv);
	
	if rebirthLV > 0 then 
		name = name .. " "..rebirthLV .. _G.TextManager():getText("zhuang");
	end
	if strengthenLv > 0 then 
		name = name .. " +" .. strengthenLv;
	end
	nameText:setText(name);
	
	local isInTeam = _G.TeamManager():isExistInTeam(heroId);
	local isInFriend =  _G.TeamManager():isExistInFriends(heroId);
	local isInSkxld =  _G.TeamManager():isExistDispatchHero(heroId);
	if isInTeam == true then
		isInTeamImage:setVisible(true);
		isInTeamImage:loadTexture(8016); --已上阵
	elseif isInFriend == true then 
		isInTeamImage:setVisible(true);
		isInTeamImage:loadTexture(8408); --小伙伴
	elseif isInSkxld== true then
	    isInTeamImage:setVisible(true);
		isInTeamImage:loadTexture(40046); --小伙伴
    else	
		isInTeamImage:setVisible(false);
	end
	if selected == true then 
		selectImage:setVisible(false);
		selectKuang:setVisible(true);
	else	
		selectImage:setVisible(false);
		selectKuang:setVisible(false);
	end
	if strengthenLv > 0 then
		strengthenLvBg:setVisible(true);
	else
		strengthenLvBg:setVisible(false);
	end
	
--	needItem:setTag(1);
	needItem:setUserString("bagId", heroId);
	needItem:setVisible(true);
	
end

--符文加载
function beibao_right_loadData_rune( ... )
	
	_G.print("------- beibao_right_loadData_rune");
	local size = 0;
	
	if mType == _G.OPEN_BAG_TYPE.NORMAL_OPEN or mType == _G.OPEN_BAG_TYPE.RONGLU_RUNE then 
		_G.BagManager():calculateAllItem(_G.ITEM_TYPE_RUNE); 
		size = _G.BagManager():getItemByTypeSize();
	elseif mType == _G.OPEN_BAG_TYPE.RUNE_OPEN then
		local starLv = mPart;
		_G.print("mpart:"..mPart);
		_G.BagManager():fuwen(starLv,9);
		size = _G.BagManager():getItemByTypeSize();
	end
	
	local bagSize = _G.BagManager():getBagSize();
	beibao_showNum(bagSize);
	
	local tmpIndex = 0;
	mAllDataTab = {};
    local allHeroTmpTab = {}; -- 临时容器
--	fuwenList:removeAllItems();
	
	_G.print("rune size:" .. size);
	for i=0,size-1 do
		local itemSt =  _G.BagManager():getItemByIndex(i);--获取背包列表中的物品信息	
		local itemId = itemSt.bagId;
		local heroId = itemSt.heroIdStr;
		local itemBase = itemSt.baseData;--获取物品基础属性
		local starLv = itemBase.startLv;
		local secCat = itemBase.category2;
		local part = itemBase.part;--部位	

		local itemData = {}
		itemData.index = i; -- 索引
		itemData.bagId = itemId; -- bgid
		itemData.selected = false; -- 是否选中
		itemData.heroId = heroId; -- 英雄id
		itemData.starLv = starLv; -- 星级
		itemData.secCat = secCat --二级属性

		_G.table.insert(allHeroTmpTab, itemData)
	end	
		
	if mType == _G.OPEN_BAG_TYPE.NORMAL_OPEN or mType == _G.OPEN_BAG_TYPE.RUNE_OPEN then
		local dressTab = {}
		local undressTab = {}

		-- 分离
		for k,v in _G.pairs(allHeroTmpTab) do
			if mType == _G.OPEN_BAG_TYPE.NORMAL_OPEN or mType == _G.OPEN_BAG_TYPE.RUNE_OPEN then
				if v.heroId == nil or v.heroId == "" then
					v.heroId = "0";				end
			end
			
			if mType == _G.OPEN_BAG_TYPE.NORMAL_OPEN or mType == _G.OPEN_BAG_TYPE.RUNE_OPEN then
			
				if (v.heroId ~= "0" and v.heroId ~= "-1") then  --heroid>0 物品有所属英雄
					_G.table.insert(dressTab, v)
				else
					_G.table.insert(undressTab, v)
				end
			end
		end

		-- 重组
		for k,v in _G.pairs(dressTab) do
			mAllDataTab[tmpIndex] = v
			mAllDataTab[tmpIndex].index = tmpIndex;
			
			if mType == _G.OPEN_BAG_TYPE.RUNE_OPEN and v.bagId == mSelectedEquipId then --将当前英雄所穿的放在第一个
				mAllDataTab[tmpIndex], mAllDataTab[0] = mAllDataTab[0], mAllDataTab[tmpIndex];
				mAllDataTab[tmpIndex].index = tmpIndex;
				mAllDataTab[0].index = 0;
			end
			
			tmpIndex = tmpIndex + 1
		end
		_G.print("dressRuneNum:" .. tmpIndex);

		for k,v in _G.pairs(undressTab) do
			mAllDataTab[tmpIndex] = v
			mAllDataTab[tmpIndex].index = tmpIndex
			tmpIndex = tmpIndex + 1
		end
		_G.print("totalRuneNum" .. tmpIndex);
	end
	
	if mType == _G.OPEN_BAG_TYPE.RONGLU_RUNE then                       --熔炉选择符文
		local dressTab = {}
		local undressTab = {}
		local samestar = {}
		local star6 = {}
		_G.print("ronglu_equipId......"..ronglu_equipId)
		if ronglu_equipId == "" then
			-- 过滤7星
			for k,v in _G.pairs(allHeroTmpTab) do    
				if v.starLv < 7 then 
					_G.table.insert(star6, v);
				end	
			end	

			for k,v in _G.pairs(star6) do
				if mType == _G.OPEN_BAG_TYPE.RONGLU_RUNE  then
					if v.heroId == nil or v.heroId == "" then
						v.heroId = "0";
					end
				end
				
				if mType == _G.OPEN_BAG_TYPE.RONGLU_RUNE then
				
					if (v.heroId ~= "0" and v.heroId ~= "-1") then  --heroid>0 物品有所属英雄
						_G.table.insert(dressTab, v)
					else
						_G.table.insert(undressTab, v)
					end
				end
			end
			local isRuneTab = {}
			for k,v in _G.pairs(undressTab) do 
				if v.secCat == 203 then 
					_G.table.insert(isRuneTab, v)
				end	
			end	
		-- 重组

			for k,v in _G.pairs(isRuneTab) do
				mAllDataTab[tmpIndex] = v
				mAllDataTab[tmpIndex].index = tmpIndex
				tmpIndex = tmpIndex + 1
			end

		else
			local dataTab = _G.split(ronglu_equipId, "-")
			local itemSt = _G.BagManager():getItemByBagId(dataTab[2])
			local ronglu_startLv = itemSt.baseData.startLv;
			_G.print("ronglu_startLv........."..ronglu_startLv)
			for k,v in _G.pairs(allHeroTmpTab) do 
				if v.starLv == ronglu_startLv then
					_G.table.insert(samestar,v)
				end	
			end	

			for k,v in _G.pairs(samestar) do
				if mType == _G.OPEN_BAG_TYPE.RONGLU_RUNE  then
					if v.heroId == nil or v.heroId == "" then
						v.heroId = "0";
					end
				end
				
				if mType == _G.OPEN_BAG_TYPE.RONGLU_RUNE then
				
					if (v.heroId ~= "0" and v.heroId ~= "-1") then  --heroid>0 物品有所属英雄
						_G.table.insert(dressTab, v)
					else
						_G.table.insert(undressTab, v)
					end
				end
			end

			-- 把上次选择的去掉
			local diffId = {};
			for k,v in _G.pairs(dataTab) do
				for o,p in _G.pairs(undressTab) do 					
					if p.bagId == dataTab[k] then
						_G.table.remove(undressTab,o)
						break;
					end				
				end
			end

			local isRuneTab = {}
			for k,v in _G.pairs(undressTab) do 
				if v.secCat == 203 then 
					_G.table.insert(isRuneTab, v)
				end	
			end	
		-- 重组

			for k,v in _G.pairs(isRuneTab) do
				mAllDataTab[tmpIndex] = v
				mAllDataTab[tmpIndex].index = tmpIndex
				tmpIndex = tmpIndex + 1
			end

		end	
	end
	
	local layer = _G.UIManager():getUIViewByName("Item_beibao_zhuangbei"):getLayout():findChildByName("itemLayout");
	equipItem = _G.CTypeCast:cast_Layout(layer);

	if mAllDataTab[0] ~= nil then 
		--mAllDataTab索引从0开始，#mAllDataTab + 1才是显示物品数
		local colNum = _G.math.ceil((#mAllDataTab + 1)/ rowItemCount); 
		--table作为child被add到listview上，pushbackCustomItem参数是widget
		curTableView = _G.CustomTableView:create(curList, colNum, equipItem, rowItemCount); 
	end
end

--符文解析
function beibao_right_dataParse_rune( _itemData , needItem)
	_G.print("rune data parse");
	
	local index = _itemData.index;
	local equipId = _itemData.bagId;
	local selected = _itemData.selected;
	local heroId = _itemData.heroId;

	local itemSt = _G.BagManager():getItemByBagId(equipId)
	local itemId = itemSt.id;
	local bagId = itemSt.bagId;
	local itemBase = itemSt.baseData;--获取物品基础属性
	local num = itemSt.num;	
	local itemType = itemBase.type;
	local starLv = itemBase.startLv;
	local photoId = itemBase.photoId;	
	local kuangIcon = _G.getPinjieColor(starLv);
	local bgIcon = _G.getPinjieBackground(starLv);
	local name = itemBase.name;	
	local remark = itemBase.useRemark;
	local descr = itemBase.description;
	local salePrice = itemBase.outPrice;
	--local useLv = itemBase:getUseLv();
	local Level = itemSt.forgeLv; -- 等级
	local secCat = itemBase.category1;
	local secCat2 = itemBase.category2;
	
	local photoImage = _G.CTypeCast:findImageView(needItem, "photo");
	local LvText = _G.CTypeCast:findTextBMFont(needItem, "forgeLv");          
	local selectImage = _G.CTypeCast:findImageView(needItem, "selected");
	local selectKuang = _G.CTypeCast:findImageView(needItem, "selectedKuang")
--	local equipedImage = _G.CTypeCast:findImageView(needItem, "equiped");
	local equipedHeroName = _G.CTypeCast:findText(needItem, "equipHeroName");
	local strengthenLvBg = _G.CTypeCast:findWidget(needItem, "strengthenLvBg");
	local kuangImage = _G.CTypeCast:findImageView(needItem, "kuang");
	local bgImage = _G.CTypeCast:findImageView(needItem, "background");
	local nameText = _G.CTypeCast:findText(needItem, "name");
	
	photoImage:loadTexture(photoId);
	kuangImage:loadTexture(kuangIcon);
	bgImage:loadTexture(bgIcon);
	strengthenLvBg:setVisible(false);
	nameText:setText(name);
	
	if secCat2 == 204 then		--符文精华
		--显示等级
		LvText:setText("LV ".. Level);   --符文使用装备的item，显示数量和等级用的同一个控件
		LvText:setVisible(true);
	elseif secCat2 == 205 or secCat2 == 206	then	--精华碎片 或者 能量精华
		--显示数量
		LvText:setText("x"..num);        --符文使用装备的item，显示数量和等级用的同一个控件
		LvText:setVisible(true);
	else		--符文
		LvText:setVisible(false);
	end
	
	if selected == true then 
		selectImage:setVisible(false);
		selectKuang:setVisible(true);
	else	
		selectImage:setVisible(false);
		selectKuang:setVisible(false);
	end
	
	if heroId == "" then 
		heroId = "0";
	end
	if ((mType == _G.OPEN_BAG_TYPE.NORMAL_OPEN or mType == _G.OPEN_BAG_TYPE.RUNE_OPEN or mType == _G.OPEN_BAG_TYPE.RONGLU_RUNE) and (heroId ~= "0" and heroId ~= "-1") )then
		if heroId ~= "0" then  --已有英雄装备显示xxx穿戴，没有则隐藏
			equipedHeroName:setVisible(true);
			local controlHero = _G.HeroManager():getHeroFromCallMap(heroId);
			local heroSt = controlHero:getProperty();
			local heroData = heroSt:getHeroData();
			local name = heroData.name;
			equipedHeroName:setText(_G.TextManager():getText2("equiped_by", name));
		else 
			equipedHeroName:setVisible(false);
		end
	elseif heroId ~= "" then
		local controlHero = _G.HeroManager():getHeroFromCallMap(heroId);	
		if controlHero == nil then
		--	equipedImage:setVisible(false);
			equipedHeroName:setVisible(false);
		else			
		--	equipedImage:setVisible(true);
			equipedHeroName:setVisible(true);
			local heroSt = controlHero:getProperty();
			local heroData = heroSt:getHeroData();
			local heroName = heroData.name;
			equipedHeroName:setText(_G.TextManager():getText2("equiped_by", name));
		end
	else
		--equipedImage:setVisible(false);
		equipedHeroName:setVisible(false);
	end	

	
--	needItem:setTag(1);
	needItem:setUserString("bagId", bagId);
	needItem:setVisible(true);
end

function beibao_ItemOnClicked(_index, _itemLayout)
	--如果点击物品为空，隐藏左侧界面并返回
	if _index == -1 then 
		showLayout(nil);
		return;
	else 
		showLayout(leftLayoutTab[mCurState]);
	end
	
	if mCurIndex == _index then 
		return;
	end
	
	_G.print("-------last index "..mCurIndex);
	_G.print("--------index ".._index);
	if mCurIndex ~= -1 then 	
		mAllDataTab[mCurIndex].selected = false;
		local selectImage = _G.CTypeCast:findImageView(mCurItem, "selected");
		local selectKuang = _G.CTypeCast:findImageView(mCurItem, "selectedKuang");
		selectImage:setVisible(false);
		selectKuang:setVisible(false);
	end
	
	if _index ~= -1 then
		mAllDataTab[_index].selected = true;
		beibao_updateLeftPanel(mAllDataTab[_index].bagId);
		
		local selectImage = _G.CTypeCast:findImageView(_itemLayout, "selected");
		local selectKuang = _G.CTypeCast:findImageView(_itemLayout, "selectedKuang");
		selectImage:setVisible(false);
		selectKuang:setVisible(true);		
		-- if mType == _G.OPEN_BAG_TYPE.HERO_SELECT_EQUIP then 
			-- local equipedImage = _G.CTypeCast:findImageView(_itemLayout, "equiped");
			-- equipedImage:setVisible(true);
		-- end
		if mType == _G.OPEN_BAG_TYPE.HERO_SELECT_EQUIP then 
			if _index ~= lastEquipIndex then 
				beibao_equip_Btn:setVisible(true);
				beibao_uploadEquip_Btn:setVisible(false);
			else
				beibao_equip_Btn:setVisible(false);
				beibao_uploadEquip_Btn:setVisible(true);
			end
		end
		
		 if mType == _G.OPEN_BAG_TYPE.NORMAL_OPEN then
			
		 end
		
	end
	
	mCurIndex = _index;
	mCurBagId = mAllDataTab[_index].bagId;
	mCurItem = _itemLayout;
end

function beibao_showNum(size)
	curItemNum:setText(size);
end

function beibao_updateLeftPanel(bagId)
	
	if mCurState == _G.BAG_STATE.HERO then 
		local controlHero = _G.HeroManager():getHeroFromCallMap(bagId);
		local heroSt = controlHero:getProperty();
		local heroData = heroSt:getHeroData();
		local photoId = heroData.photoId;
		local pinjie = heroSt:getPinjie();
		local subSpineId = heroSt:getUseSubSpineId();
		local name = heroData.name;
		local heroNamePhoto = heroData.namePhotoId;
		local heroType = heroData.type;-- 英雄类型
		local jobIcon = heroData.jobIcon;
		local starLv = heroSt:getStar();
		local level = heroSt:getLevel();   
		local rebirthLV = heroSt:getRebirthLv();
		local strengthenLv = heroSt:getStrengthenLv();
		local hasAddfightData = controlHero:getFightDataForView(true);	--加装备buff的数据
		local power = hasAddfightData.fightPower;	--战斗力
		
	--	heroIcon:loadTexture(photoId);
	
		local rebirth_strength_lv = "#26fef1";
		if rebirthLV > 0 then 
			rebirth_strength_lv = rebirth_strength_lv .. rebirthLV .. _G.TextManager():getText("z")
		end
		if strengthenLv > 0 then 
			rebirth_strength_lv = rebirth_strength_lv .. "+" .. strengthenLv;
		end		
		_G.print(rebirth_strength_lv);
		heroNameRichText:setText(name .. " " .. rebirth_strength_lv)

		fightPower:setText(power);
		heroLv:setText("LV "..level);
		roleIntelligence:setText(""..heroData.intelligence);
		heroTypeIcon:loadTexture(jobIcon);
		_G.setBallStar(heroStarTab, starLv);
		--显示技能
		updateSkill(bagId);
		--播放英雄spine动画
		_G.SuperTools():removeSpine(heroSpine, ""..lastAnimId);    --先释放之前的spine动画
		local animationId = heroData.cardSpineId;
		lastAnimId = animationId;
		_G.SuperTools():displaySpine(heroSpine, ""..animationId);
	--	_G.SuperTools():displaySpine(heroSpine, ""..animationId, "idle", 1.0);
	--	升阶按钮显示
		checkUpgradeClass();
	elseif mCurState == _G.BAG_STATE.EQUIP then 
		local isShowRedPoint = _G.can_strengthen(bagId);  --装备精炼红点
		beibao_equipStrengthen_redPoint:setVisible(isShowRedPoint);

		local itemSt = _G.BagManager():getItemByBagId(bagId)
		local itemId = itemSt.id;
		local itemBase = itemSt.baseData;--获取物品基础属性
		local itemType = itemBase.type;
		local photoId = itemBase.photoId;	
		local name = itemBase.name;	
		local descr = itemBase.description;
		local salePrice = itemBase.outPrice;
		local starLv = itemBase.startLv;
		local forgeLv = itemSt.forgeLv; -- 煅造等级
		local strengthenLv = itemSt.strengthenLv; --精炼等级
		local attribute = itemBase.attribute;
		local suitId = itemBase.suitId;
		
		equipName:setText(name);
		equipLv:setText("LV "..forgeLv);
		equipDesc:setText(descr);
		equipIcon:loadTexture(photoId);
		
		if strengthenLv > 0 then
			equipStrengthenLv:setText("+"..strengthenLv);
			equipStrengthenLv:setVisible(true);
		else
			equipStrengthenLv:setVisible(false);
		end
		
		_G.setBallStar(equipStarTab, starLv);
		_G.equip_attribute_show(equipAttributeTab, attribute, bagId, forgeLv, strengthenLv);
	--	equip_suit_desc(suitId, bagId);
		local text = _G.equip_suit_text(suitId, bagId);
		suitAttributeRichText:setText(text);
		suitAttributeScroll:setInnerContainerSize(suitAttributeRichText:getContentSize());
		if (suitAttributeRichText:getContentSize().height < suitAttributeScroll:getInnerContainerSize().height) then 
			suitAttributeText:setPositionXY(0, suitAttributeScroll:getInnerContainerSize().height - suitAttributeRichText:getContentSize().height);
		else
			suitAttributeText:setPositionXY(0, 0);
		end
		suitAttributeScroll:scrollToTop(0, false);
		
	elseif mCurState == _G.BAG_STATE.PROPS then 
		local itemSt = _G.BagManager():getItemByBagId(bagId)
		local itemId = itemSt.id;
		local itemBase = itemSt.baseData;--获取物品基础属性
		local num = itemSt.num;	
		local itemType = itemBase.type;
		local photoId = itemBase.photoId;	
		local name = itemBase.name;	
		local remark = itemBase.useRemark;
		local descr = itemBase.description;
		local salePrice = itemBase.outPrice;
		local starLv = itemBase.startLv;
		local secCat2 = itemBase.category2;
		local useType = itemBase.useType;
		
		propsIcon:loadTexture(photoId);
		propsName:setText(name);
		propsDesc:setText(descr);
		propsRemark:setText(remark);
		costMoney:setText(salePrice);
		
		beibao_useNum_show(num, useType == 2);   -- o +/- cho mon dung truc tiep
		if useType == 0 then --不可使用物品
			beibao_detailBtn:setVisible(false);
			beibao_useBtn:setVisible(false);
			beibao_useTenBtn:setVisible(false);
			beibao_sellBtn:setPositionXY(246, 58);  --出售按钮挪到中间
		elseif useType == 2 and secCat2 == 120 then --宝箱
			beibao_detailBtn:setVisible(false);
			beibao_useBtn:setVisible(false);
			beibao_useTenBtn:setVisible(true);
			beibao_sellBtn:setPositionXY(385, 58);  --出售按钮挪到右边
		else 
			beibao_detailBtn:setVisible(false);
			beibao_useBtn:setVisible(true);
			beibao_useTenBtn:setVisible(false);
			beibao_sellBtn:setPositionXY(385, 58);  --出售按钮挪到右边
		end
		
	elseif mCurState == _G.BAG_STATE.RUNE then 
		local itemSt = _G.BagManager():getItemByBagId(bagId)
		local itemId = itemSt.id;
		local itemHeroId = itemSt.heroIdStr;
		local itemBase = itemSt.baseData;--获取物品基础属性
		local itemType = itemBase.type;
		local photoId = itemBase.photoId;	
		local name = itemBase.name;	
		local descr = itemBase.description;
		local starLv = itemBase.startLv;
		local Level = itemSt.forgeLv; -- 符文等级
		local runeCurExp = itemSt.strengthenLv; --符文当前经验	
		local attribute = itemBase.attribute;
		local secCat = itemBase.category1;
		local secCat2 = itemBase.category2;
		
		runeIcon:loadTexture(photoId);
		runeName:setText(name);
		runeDesc:setText(descr);
		_G.setBallStar(runeStarTab, starLv);
		
		local isEssence = 0;	

		if secCat2 == 204 then   --符文精华
			isEssence = 1;
			runeLv:setText("LV "..Level);
			runeLvPanel:setVisible(true);
			runeExpPanel:setVisible(true);
			beibao_runeLevelUpBtn:setVisible(true);
			beibao_runeComposeBtn:setVisible(false);
			
			local runeData = _G.RuneExpTable():getRuneData(starLv, Level);
			if(runeData == nil) then	-- level 0 / ngoai bang -> lay level 1, tranh index nil
				runeData = _G.RuneExpTable():getRuneData(starLv, 1);
			end
			local runeMaxExp = (runeData ~= nil and runeData.exp) or 1;
			if(runeMaxExp <= 0) then runeMaxExp = 1 end
			
			runeExp:setText(runeCurExp.."/"..runeMaxExp);
			runeLoadingBar:setPercent(runeCurExp * 100 / runeMaxExp );

			--
			fw_shengji_redpoint:setVisible(false);
			if(Level < _G.RUNE_LV_MAX) then --200级
				_G.BagManager():calculateAllItem(_G.ITEM_TYPE_RUNE);
				local size = _G.BagManager():getItemByTypeSize();
				local addExp= runeCurExp;
				for i=0,size-1 do
					local tempItemSt = _G.BagManager():getItemByIndex(i);--获取背包列表中的物品信息	
					local tempBagId = tempItemSt.bagId;
					local tempItemBase = tempItemSt.baseData;
					--local tempNum = tempItemSt.num;
					--local tempLv = tempItemSt.forgeLv;
					--local tempPhotoId = tempItemBase.photoId;
					--local tempStarLv = tempItemBase.startLv;
					-- local kuangIcon = _G.getPinjieColor(starLv);
					-- local bgIcon = _G.getPinjieBackground(starLv);
					local tempHeroId = tempItemSt.heroIdStr;
					local tempSecCat2 = tempItemBase.category2;
					local tempHolaExp = tempItemBase.holaExp;     --基础经验数值

					if(bagId ~= tempBagId and tempHolaExp > 0 and (tempHeroId == "" or tempHeroId== "0") and 
						(tempSecCat2 == 204 or tempSecCat2 == 205 or tempSecCat2 == 206)) then
						--canJinghuaLvUp = true;
						addExp = addExp + tempHolaExp;
						if(addExp >= runeMaxExp) then
							fw_shengji_redpoint:setVisible(true);
							break;
						end
					end
				end
			end
			
		elseif secCat2 == 205 then --符文精华碎片
			runeLvPanel:setVisible(false);
			runeExpPanel:setVisible(false);
			if (mType == _G.OPEN_BAG_TYPE.NORMAL_OPEN) then
				beibao_runeLevelUpBtn:setVisible(false);
				beibao_runeComposeBtn:setVisible(true);
			end
		else
			runeLvPanel:setVisible(false);
			runeExpPanel:setVisible(false);
			if (mType == _G.OPEN_BAG_TYPE.NORMAL_OPEN) then
				beibao_runeLevelUpBtn:setVisible(false);
				beibao_runeComposeBtn:setVisible(false);
			end
		end
		
		if secCat2 == 203 or secCat2 == 204 then --符文和符文精华 有加成属性的显示属性与描述
			local str = _G.attribute_text(attribute, bagId, Level, nil, 1, isEssence);
			runeAttribute:setText(str);
			runeDesc:setVisible(true);
		else                                     --其他的只显示描述
			runeAttribute:setText(descr);
			runeDesc:setVisible(false);
		end
		
		if(mType == _G.OPEN_BAG_TYPE.RUNE_OPEN) then
			if bagId == mSelectedEquipId then
				beibao_runeUnloadBtn:setVisible(true);
				beibao_runeFangruBtn:setVisible(false);
			else
				beibao_runeUnloadBtn:setVisible(false);
				beibao_runeFangruBtn:setVisible(true);
			end
		end
		
		elseif mCurState == _G.BAG_STATE.CRYSTAL then
		local itemSt = _G.BagManager():getItemByBagId(bagId)
		local itemId = itemSt.id;
		local chunjingLv = itemSt.forgeLv;--纯晶等级
		local itemHeroId = itemSt.heroId;
		local itemBase = itemSt.baseData;--获取物品基础属性
		local itemType = itemBase.type;
		local photoId = itemBase.photoId;	
		local name = itemBase.name;	
		local descr = itemBase.description;
		local salePrice = itemBase.outPrice;
		local pingjie = itemBase.startLv;
		
		chunjingName:setString(name)
		chunJingIcon:loadTexture(photoId)
		crystalLv:setString("Lv "..chunjingLv)
		chunJingRemarkDes:setString(descr)
		cj_costMoney:setString(salePrice)
		--cj_txtchushou:setString(_G.TextManager():getText("beibaochushou"))
		cj_sell_item_txt:setString(_G.TextManager():getText("sell_item"))
		
		setBallNum(pingjie);
		
		for i = 1,3 do
			cj_shuxing_bg_tab[i].bg:setVisible(false)
		end
		local crystalLvData = _G.CrystalLvTable():getCrystalLvDataByIdAndLv(itemId,chunjingLv)
		local skillId = crystalLvData:getSkillByIndex(0)
		local skill = _G.SkillTable():getItemById(skillId);
		_G.Print("skill.remark==========="..skill.remark);
		chunJingSkillRemark:setString(skill.remark)
		_G.print("itemId:"..itemId)
		_G.print("chunjingLv:"..chunjingLv)
		_G.print("crystalLvData.attributeStr:"..crystalLvData.attributeStr)
		if crystalLvData ~= nil then
			local attributeTab = _G.split(crystalLvData.attributeStr,";");
			for i = 1,#attributeTab do
				cj_shuxing_bg_tab[i].bg:setVisible(true)
				local txtName,value = _G.attribute_str_parse(attributeTab[i])
				cj_shuxing_bg_tab[i].name:setString(txtName)
				cj_shuxing_bg_tab[i].value:setString(value)
			end
		end
		
		if itemHeroId == "" then 
			itemHeroId = "0";
		end
		
		--背包界面显示出售按钮
		if mType == _G.OPEN_BAG_TYPE.NORMAL_OPEN then
			if ( _G.tonumber(itemHeroId)>0 )then
				local teamIndex = _G.string.sub(itemHeroId,1,1);
				local itemHeroId = _G.TeamManager():getHeroIdByIndex(teamIndex-1);
				if itemHeroId ~= "0" then  --已有英雄装备
					beibao_rune_sellBtn:setVisible(false);
				else 
					beibao_rune_sellBtn:setVisible(true);
				end
			elseif (mType == _G.OPEN_BAG_TYPE.NORMAL_OPEN ) and itemHeroId ~= "" then
				local controlHero = _G.HeroManager():getHeroFromCallMap(itemHeroId);	
				if controlHero == nil then
					beibao_rune_sellBtn:setVisible(true);
				else			
					beibao_rune_sellBtn:setVisible(false);
				end
			end	
		else
			beibao_rune_sellBtn:setVisible(false);
		end
		
	end
end

function setBallNum(_num)
	for i = 1, #mMainStarTab do
		if i <= _num then
			mMainStarTab[i]:loadTexture("5005");
		else
			mMainStarTab[i]:loadTexture("5006");
		end
	end
end

--技能刷新
function updateSkill(bagId)
	local controlHero = _G.HeroManager():getHeroFromCallMap(bagId);
	local heroSt = controlHero:getProperty();
	local size = heroSt:getSkillVecSize();
	_G.print("===size:"..size);
	local count = 0;
	local tempTable = {};
	for i = 0, size - 1 do
		local skillData = heroSt:getSkillInfo(i);
		local skill = _G.SkillTable():getItemById(skillData.mSkillId);
		_G.print("==========mSkillId:"..skillData.mSkillId.."   mLearnFlag:"..skillData.mLearnFlag);
		if skill.icon > 0 then
			if count <= #skillList then
				skillList[count]:loadTexture(""..skill.icon);
				skillList[count]:setUserString("skillId", skillData.mSkillId);
				local lockImage = _G.CTypeCast:findImageView(skillList[count], "lock");
				if skillData.mLearnFlag == 0 then
					lockImage:setVisible(true);
				else
					lockImage:setVisible(false);
				end
				count = count + 1;
			end
		end
	end
end


--使用道具
function beibao_props_use()
--	if mCurItem ~= nil then
		local bagId = mCurBagId;
		
		if bagId ~= -1 then 
			local item = _G.BagManager():getItemByBagId(bagId);
			
			if item == nil then  --物品已用完情况
				--_G.UIManager():FireEvent3s(_G.UE_SHOW, "物品已用完", "", "", "tanchukuang");
				_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("useOut"), "", "", "tanchukuang");
				return;
			end
			
			local itemBasic = item.baseData;
			
			local useType = itemBasic.useType;
			if useType == 0 then  --不可使用物品
				local secCat = itemBasic.category2;
				_G.print("type=0 secCat = "..secCat);
				-- 扫荡卷 兑换金币道具 不明物体 附魔粉 联盟币开装神石勇者扭蛋  转生材料
				if secCat == 101 or secCat == 104 or secCat == 401 or secCat == 102 or secCat == 115 or secCat == 122 then 
					--显示详情
				end	
			elseif useType == 1 then   --使用在英雄上的物品
				local secCat = itemBasic.category2;
				_G.print("type=1 secCat = "..secCat);	
				_G.UIManager():FireEvent3s(_G.UE_SHOW, "increaseExp", bagId, secCat, "tanchu_shangzhenxuanze_yxhb");
			elseif useType == 2 then   
				--判断是否到达使用等级
				local useLevel = itemBasic.useLv;
				local userLv = _G.UserManager():getLevel();
				_G.print("useLevel = "..useLevel.." userLv = "..userLv);
				if userLv >= useLevel then 
					local secCat = itemBasic.category2;
					local useNum = 1;
					if mUseNum > 1 and mUseNum <= item.num then useNum = mUseNum; end
				
					local msg = "item:use:"..bagId..":"..useNum..":-1";
					_G.sendC2SCmd(msg);
					_G.print("--- cmd:"..msg);		
				else
					--等级不足
					--_G.UIManager().FireEvent3s(_G.UE_SHOW, "等级不足", "", "", "tanchukuang");
					_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("notEnoughLevel"), "", "", "tanchukuang");
				end
			end	
		end
--	end
end

-- ===== O CHON SO LUONG DUNG (kieu cua hang) =====
-- Hien khi mon DUNG DUOC va dang co TREN 10 cai; mac dinh chon HET so mon dang
-- co de bam 1 lan la dung sach, khoi phai bam 'dung 10' nhieu lan.
function beibao_useNum_show(itemNum, usable)
	if beibao_useNumTxt == nil then return; end   -- layout cu chua co o +/- -> bo qua
	local hien = (usable == true) and (itemNum ~= nil) and (itemNum > 10);
	beibao_useSub10Btn:setVisible(hien);
	beibao_useSubBtn:setVisible(hien);
	beibao_useNumTxt:setVisible(hien);
	beibao_useAddBtn:setVisible(hien);
	beibao_useAdd10Btn:setVisible(hien);
	if hien then
		mUseNum = itemNum;
		beibao_useNumTxt:setText("" .. mUseNum);
	else
		mUseNum = 1;
	end
end

function beibao_useNum_set(dd)
	if beibao_useNumTxt == nil then return; end
	local item = _G.BagManager():getItemByBagId(mCurBagId);
	local maxN = 1;
	if item ~= nil then maxN = item.num; end
	mUseNum = mUseNum + dd;
	if mUseNum < 1 then mUseNum = 1; end
	if mUseNum > maxN then mUseNum = maxN; end
	beibao_useNumTxt:setText("" .. mUseNum);
end

--使用十次道具
function beibao_props_useTen()
--	if mCurItem ~= nil then
		local bagId = mCurBagId;
		
		if bagId ~= -1 then 
			local item = _G.BagManager():getItemByBagId(bagId);
			
			if item == nil then  --物品已用完情况
				--_G.UIManager():FireEvent3s(_G.UE_SHOW, "物品已用完", "", "", "tanchukuang");
				_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("useOut"), "", "", "tanchukuang");
				return;
			end
			
			local itemBasic = item.baseData;
			
			--判断是否到达使用等级
			local useLevel = itemBasic.useLv;
			local userLv = _G.UserManager():getLevel();
			_G.print("useLevel = "..useLevel.." userLv = "..userLv);
			if userLv >= useLevel then 
				local secCat = itemBasic.category2;
				local useNum = item.num;
				
				if useNum > 10 then 
					useNum = 10;
				end
				if mUseNum > 1 and mUseNum <= item.num then useNum = mUseNum; end
				
				local msg = "item:use:"..bagId..":"..useNum..":-1";
				_G.sendC2SCmd(msg);
				_G.print("--- cmd:"..msg);		
			else
				--等级不足
				--_G.UIManager().FireEvent3s(_G.UE_SHOW, "等级不足", "", "", "tanchukuang");
				_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("notEnoughLevel"), "", "", "tanchukuang");
			end
		end
--	end
end

--道具出售
function beibao_props_sell()
	if mCurBagId ~= -1 then 
		_G.UIManager():FireEvent1s(_G.UE_SHOW, mCurBagId, "tanchu_chushou");
	end
end

--星球守卫英雄选择
function beibao_xingqiushouwei_select()
	if mCurBagId ~= -1 then
		_G.UIManager():FireEvent1s(_G.UE_SHOW, mCurBagId,"zhujiemian_xingqiushouwei");
		this:hide();
	end
	
end

--熔炉选择英雄/狗粮
function beibao_rongluhero_select()
	if mCurBagId ~= -1 then
		_G.UIManager():FireEvent1s(_G.UE_SHOW, mCurBagId, "zhujiemian_ronglu_hecheng");
		this:hide();
	end
end

--分解选择英雄
function beibao_fenjiehero_select()

	if mCurBagId ~= -1 then
		_G.UIManager():FireEvent1s(_G.UE_SHOW, mCurBagId, "zhujiemian_ronglu_fenjie");
		this:hide();
	end
end

--熔炉选择装备
function beibao_rongluequip_select()
	if mCurBagId ~= -1 then
		_G.UIManager():FireEvent1s(_G.UE_SHOW, mCurBagId, "zhujiemian_ronglu_hecheng");
		this:hide();
	end
end

--熔炉选择符文
function beibao_ronglurune_select()	
	if mCurBagId ~= -1 then
		_G.UIManager():FireEvent1s(_G.UE_SHOW, mCurBagId, "zhujiemian_ronglu_hecheng");
		this:hide();
	end
end	

--符文精华升级
function beibao_rune_levelUp()
	if mCurBagId ~= -1 then
		_G.UIManager():FireEvent1s(_G.UE_SHOW, mCurBagId, "tanchu_fuwen_zengjiajingyan");
	end
end

--符文碎片合成
function beibao_rune_compose()
	if mCurBagId ~= -1 then
		local msg = "item:use:"..mCurBagId..":1:-1";
		_G.sendC2SCmd(msg);
		_G.print("use "..msg);
	end
end

function beibao_rune_replace(_flag)
	if mCurBagId ~= -1 then
		_G.print("bagId:" .. mCurBagId);
		this:hide();
		_G.UIManager():FireEvent1s1f(_G.UE_BEIBAO_EQUIP_REFINE_SELECT_RUNE, mCurBagId, _flag, "bianqiang_fuwen");
		_G.UIManager():FireEvent1s1f(_G.UE_BEIBAO_EQUIP_REFINE_SELECT_RUNE, mCurBagId, _flag, "bianqiang_fuwen_single");
		
	end
end

function beibao_hero_detail()
	if mCurBagId ~= -1 then
		_G.UIManager():getUIViewByName("yingxiong_xiangqing2"):setUserString("notShowProp", "false");
		_G.UIManager():FireEvent2s(_G.UE_SHOW, "singleHero", mCurBagId, "yingxiong_xiangqing2");
	end
end

function beibao_equip_forge()
	if mCurBagId ~= -1 then
		_G.UIManager():FireEvent2s1f(_G.UE_SHOW, "forge", mCurBagId, mType, "beibao_duanzaojinglian");
		this:hide();
	end
end

function beibao_equip_strengthen()
	if mCurBagId ~= -1 then
		_G.UIManager():FireEvent2s1f(_G.UE_SHOW, "strengthen", mCurBagId, mType, "beibao_duanzaojinglian");
		this:hide();
	end
end

--确定精炼材料
function beibao_strengthen_select()
	if mCurBagId ~= -1 then
		_G.UIManager():FireEvent2s(_G.UE_UPDATE, "select_material", mCurBagId, "beibao_duanzaojinglian");
		this:hide();
	end
end

--使用出售后更新背包物品item
function beibao_item_update(itemId, useNum)
	
	if mCurState == _G.BAG_STATE.PROPS or mCurState == _G.BAG_STATE.RUNE then   --出售或使用
	--	local bagId = mCurItem:getUserString("bagId");
		local item = _G.BagManager():getItemByBagId(mCurBagId);
		local itemUpdateSt = _G.ItemTable():getItemById(itemId);
		
		if item == nil then -- 出售完，强刷
			beibao_right_btns_state_change(mCurState, true);
			--使用完宝箱，更新背包红点
			beibao_props_redpoint:setVisible(_G.BagManager():isExistBox());
		else
			if mCurState == _G.BAG_STATE.RUNE and useNum == 9 then --符文精华升级 减少物品重刷背包
				beibao_right_btns_state_change(mCurState, true);		
				if mType ==  _G.OPEN_BAG_TYPE.RUNE_OPEN then 
					_G.UIManager():FireEvent1f(_G.UE_UPDATE, 0, "bianqiang_fuwen");
				end
			elseif mCurState == _G.BAG_STATE.RUNE and item.baseData.category2 == 205 and itemUpdateSt.category2 == 204 then --碎片合成符文精华 增加新物品重刷背包
				beibao_right_btns_state_change(mCurState, true);	
		--	elseif mCurState == _G.BAG_STATE.PROPS and item.baseData.category2 == 120 then  --开宝箱更新数量
			--	beibao_right_btns_state_change(mCurState, true);
		--		local bagSize = _G.BagManager():getBagSize();
		--		beibao_showNum(bagSize);
			else 
				if mCurState == _G.BAG_STATE.PROPS and item.baseData.category2 == 120 then --开宝箱更新物品数量
					local bagSize = _G.BagManager():getBagSize();
					beibao_showNum(bagSize);
				end
				--更新数量
				local textName;
				if mCurState == _G.BAG_STATE.PROPS then    --符文使用装备的item，显示数量和等级用的同一个控件forgeLv
					textName = "num";
				else 
					textName = "forgeLv";
				end
				local numText = _G.CTypeCast:findTextBMFont(mCurItem, textName);
				local num = item.num;
				numText:setText("x"..num);
			end
		end
	end
end

function beibao_select_equip()
	if mType == _G.OPEN_BAG_TYPE.HERO_SELECT_EQUIP then
		local msg = "hero:attachEquip:"..curHeroIdFromSelectEquip..":"..mCurBagId;
		_G.print("================msg:"..msg);
		_G.sendC2SCmd(msg);
		
--		_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("equipSuccess"), "", "", "tanchukuang");//pp说暂时屏蔽
		
		--当前选择装备显示当前英雄穿戴
		local equipedHeroName = _G.CTypeCast:findText(mCurItem, "equipHeroName");
		equipedHeroName:setVisible(true);
			
		local controlHero = _G.HeroManager():getHeroFromCallMap(curHeroIdFromSelectEquip);
		local heroSt = controlHero:getProperty();
		local heroData = heroSt:getHeroData();
		local name = heroData.name;
		equipedHeroName:setText(_G.TextManager():getText2("equiped_by", name));
		
		if lastEquipItem == nil then 		--如果之前并没有穿这个部位的装备，不做处理
			mAllDataTab[mCurIndex].heroId = curHeroIdFromSelectEquip;
			hasEquip = true;
			lastEquipItem = mCurItem;
			lastEquipIndex = mCurIndex;
			
			_G.print("no last");
		elseif mCurIndex ~= -1 then 
			equipedHeroName = _G.CTypeCast:findText(lastEquipItem, "equipHeroName");	
			
			if mAllDataTab[mCurIndex].heroId ~= "" then  --穿上有英雄的装备，修改英雄穿戴信息
				local controlHero = _G.HeroManager():getHeroFromCallMap(mAllDataTab[mCurIndex].heroId);
				local heroSt = controlHero:getProperty();
				local heroData = heroSt:getHeroData();
				local name = heroData.name;
				equipedHeroName:setText(_G.TextManager():getText2("equiped_by", name));
				_G.print("last has");
			else 				--穿上无英雄的装备，隐藏英雄穿戴信息
				equipedHeroName:setVisible(false);
				_G.print("last has not");
			end
			
			--交换装备的英雄id
			mAllDataTab[mCurIndex].heroId, mAllDataTab[lastEquipIndex].heroId = mAllDataTab[lastEquipIndex].heroId, mAllDataTab[mCurIndex].heroId;
			hasEquip = true;
			lastEquipItem = mCurItem;
			lastEquipIndex = mCurIndex;	
		end
		
		beibao_equip_Btn:setVisible(false);
		beibao_uploadEquip_Btn:setVisible(true);
	end
end

function beibao_upload_equip()
	if mType == _G.OPEN_BAG_TYPE.HERO_SELECT_EQUIP then
		local msg = "hero:unAttachEquip:"..curHeroIdFromSelectEquip..":"..curPartFromSelectEquip;
		_G.print("================msg:"..msg);
		_G.sendC2SCmd(msg);
		
		local equipedHeroName = _G.CTypeCast:findText(mCurItem, "equipHeroName");
		equipedHeroName:setVisible(false);
		
		mAllDataTab[mCurIndex].heroId = "";
		hasEquip = false;
		lastEquipItem = nil;
		lastEquipIndex = -1;	
		
		beibao_equip_Btn:setVisible(true);
		beibao_uploadEquip_Btn:setVisible(false);
	end
end

--展示左侧相应界面，隐藏其他界面
function showLayout( sender )
	
	for i,v in _G.pairs(leftLayoutTab) do
		local effect = nil;
		if i == _G.BAG_STATE.EQUIP then 
			effect = equipEffect;
		elseif i == _G.BAG_STATE.PROPS then 
			effect = propsEffect;
		elseif i == _G.BAG_STATE.RUNE then 
			effect = runeEffect;	
		elseif i == _G.BAG_STATE.CRYSTAL then 
			effect = chunJingEffect;
			effect:setPositionXY(190.77,447.18)
		end	
		
		if v == sender then
			v:setVisible(true);
			_G.SuperTools():playUiEffectNode(40042, effect);
			
		else 
			v:setVisible(false);
			_G.SuperTools():removeWidgetEffect(effect);
		end
	end
end

function setTableViewCell(_layout, _row)
	
	_G.print("row = ".._row);
	_G.print("layout name = ".._layout:getName());
	
		
	--一开始将当前选择设为第一个
	if mCurIndex == -1 and _row == 0 then 
		local item = _layout:getChildByName("0");
		item = _G.CTypeCast:cast_Layout(item);
		mCurItem = item;
	end
	
	for i=0, rowItemCount-1 do
		local index = _row * rowItemCount + i;
		local item = _layout:getChildByName(""..i);
		item = _G.CTypeCast:cast_Layout(item);
		
		if index <= #mAllDataTab then 		
			rightDataParseFunc[mCurState](mAllDataTab[index], item);
		else
			item:setVisible(false);
		end
	end
end

function beibao_right_dataParse_crystal( _itemData, needItem)
	-- body
	local index = _itemData.index;
	local bagId = _itemData.bagId;
	local selected = _itemData.selected;

	local itemSt = _G.BagManager():getItemByBagId(bagId);--获取背包列表中的物品信息		
	local itemId = itemSt.id;
	local heroIdStr = itemSt.heroIdStr;
	local itemBase = itemSt.baseData;--获取物品基础属性
	local crystalLv = itemSt.forgeLv;	
	local itemType = itemBase.type;
	local photoId = itemBase.photoId;
	local starLv = itemBase.startLv;
	local kuangIcon = _G.getPinjieColor(starLv);
	local bgIcon = _G.getPinjieBackground(starLv);
	local name = itemBase.name;
	local crystalAttributeType = itemBase.crystalAttributeType;
	
	local jobIconId = 5299
	if crystalAttributeType == 0 then  --物理
		jobIconId = 5299
	elseif crystalAttributeType == 1 then --魔法
		jobIconId = 5300
	end
	
	local photoImage = _G.CTypeCast:findImageView(needItem, "photo");
	local selectImage = _G.CTypeCast:findImageView(needItem, "selected");
	local selectKuang = _G.CTypeCast:findImageView(needItem, "selectedKuang");
	local numText = _G.CTypeCast:findText(needItem, "num");
	local kuangImage = _G.CTypeCast:findImageView(needItem, "kuang");
	local bgImage = _G.CTypeCast:findImageView(needItem, "background");
	local jobIcon = _G.CTypeCast:findImageView(needItem, "jobIcon");
	local nameText = _G.CTypeCast:findText(needItem, "name");
	local heroName = _G.CTypeCast:findText(needItem, "heroName");
	
	photoImage:loadTexture(photoId);	
	kuangImage:loadTexture(kuangIcon);
	bgImage:loadTexture(bgIcon);
	jobIcon:loadTexture(jobIconId);
	numText:setText("Lv"..crystalLv);
	nameText:setText(name);
	
	
	if (selected == true) then 
		selectImage:setVisible(false);
		selectKuang:setVisible(true);
	else	
		selectImage:setVisible(false);
		selectKuang:setVisible(false);
	end
	
	needItem:setUserString("bagId", bagId);
	needItem:setVisible(true);
	
	if heroIdStr == "" or heroIdStr == "-1" then
		heroName:setVisible(false)
	else
		local controlHero = _G.HeroManager():getHeroFromCallMap(heroIdStr);
		local heroSt = controlHero:getProperty();
		local heroData = heroSt:getHeroData();
		local name = heroData.name;
		heroName:setVisible(true)
		
		local crystal_dress = _G.TextManager():getText("crystal_dress")
		heroName:setString(name..crystal_dress)
	end
end

--纯晶加载
function beibao_right_loadData_crystal()
	-- body
	_G.print("---- beibao_right_loadData_crystal");
	
		_G.BagManager():calculateAllItem(_G.ITEM_TYPE_CRYSTAL);
		local size = _G.BagManager():getItemByTypeSize()
		local bagSize = _G.BagManager():getBagSize();
		beibao_showNum(bagSize);
		
		mAllDataTab = {};
		local tmpIndex = 0;	
	    local allConsumeTmpTab = {}; -- 临时容器

		for i=0,size-1 do
			local itemSt = _G.BagManager():getItemByIndex(i);--获取背包列表中的物品信息	
			local itemId = itemSt.bagId;
			local tempId = itemSt.id
			local crystalLv = itemSt.forgeLv
			local heroIdStr = itemSt.heroIdStr
			local starlv = itemSt.baseData.startLv;
			local crystalOrder = itemSt.baseData.crystalOrder;

			local itemData = {};
			itemData.index = i; -- 索引
			itemData.bagId = itemId; -- id
			itemData.selected = false; -- 是否选中
			itemData.starlv = starlv; -- 装备星级
			itemData.tempId = tempId; -- id
			itemData.crystalLv = crystalLv; -- 
			itemData.heroIdStr = heroIdStr; -- 
			itemData.crystalOrder = crystalOrder; -- 

			_G.table.insert(allConsumeTmpTab, itemData)

		end
		
		_G.table.sort(allConsumeTmpTab,table_sort_crystal)
		
		for k,v in _G.pairs(allConsumeTmpTab) do
			mAllDataTab[tmpIndex] = v;
			mAllDataTab[tmpIndex].index = tmpIndex;
			tmpIndex = tmpIndex + 1;
		end
	local layer = _G.UIManager():getUIViewByName("Item_beibao_crystal"):getLayout():findChildByName("itemLayout");
	propsItem = _G.CTypeCast:cast_Layout(layer);

	if mAllDataTab[0] ~= nil then 
		--mAllDataTab索引从0开始，#mAllDataTab + 1才是显示物品数
		local colNum = _G.math.ceil((#mAllDataTab + 1)/ rowItemCount); 
		curTableView = _G.CustomTableView:create(curList, colNum, propsItem, rowItemCount); 
	end
end

function table_sort_crystal(a,b)
	--[[
		1）佩戴中的优先于未佩戴的
		2）等级高的优先于等级低的
	]]
	
	if (a.heroIdStr ~= "" and a.heroIdStr ~= "-1") and (b.heroIdStr == "" or b.heroIdStr == "-1") then
		return true
	elseif (b.heroIdStr ~= "" and b.heroIdStr ~= "-1") and (a.heroIdStr == "" or a.heroIdStr == "-1") then
		return false
	else
		if a.crystalLv > b.crystalLv then
			return true
		elseif a.crystalLv < b.crystalLv then
			return false
		else
			return a.crystalOrder > b.crystalOrder
		end
	end
	
end

function CustomTableViewCell_onTouch(_touchWidget, _row, _itemLayout)
	
	local col = _touchWidget:getUserString("MyIndex"); --名字就是列
	_G.print("row: " .. _row);
	_G.print("col: " .. col);
	
	local index = _row * rowItemCount + _G.tonumber(col);
	beibao_ItemOnClicked(index, _itemLayout);
end

--升阶开放检测(7级开放)
function checkUpgradeClass()
	local teamLv = _G.UserManager():getLevel();
	if teamLv >= _G.OPENLV_HERO_UPGRADE_STRENGTHENLV then
		local x = beibao_heroLevelUpBtn:getUserString("originalX");
		local y = beibao_heroLevelUpBtn:getUserString("originalY");
		beibao_heroLevelUpBtn:setPositionXY(_G.tonumber(x), _G.tonumber(y));
		beibao_heroStrengthenBtn:setVisible(true);
		if mType == _G.OPEN_BAG_TYPE.FENJIE_HERO  or  mType == _G.OPEN_BAG_TYPE.REDUCE_HERO  or mType == _G.OPEN_BAG_TYPE.REBIRTH_HERO then
			beibao_heroStrengthenBtn:setVisible(false);
		end	
	else
		beibao_heroStrengthenBtn:setVisible(false);
		local pos = beibao_heroStrengthenBtn:getPosition();
		local oX = beibao_heroLevelUpBtn:getUserString("originalX");
		local oY = beibao_heroLevelUpBtn:getUserString("originalY");
		local x = (pos.x + oX) / 2;local y = (pos.y + oY)/2;
		beibao_heroLevelUpBtn:setPositionXY(_G.tonumber(x), _G.tonumber(y));
	end
	
end

function IphoneXHandle()
	
	if _G.ConfigManager():geIphoneX() == false then
		return
	end
	
	for k,v in _G.pairs(rightLayoutTab) do
		v:setPositionXY(v:getPosition().x - 44,v:getPosition().y);
	end
	
end

-- function equip_redPoint_right()  --右边栏红点  性能影响大，要遍历所有武器找匹配  注释掉，策划说要再打开使用
-- 	_G.BagManager():calculateAllItem(_G.ITEM_TYPE_CONSUME);
-- 	local size = _G.BagManager():getItemByTypeSize()
-- 	for i=0,size-1 do
-- 		local itemSt = _G.BagManager():getItemByIndex(i);--获取背包列表中的物品信息	
-- 		local itemId = itemSt.bagId;

-- 		local hasRedPoint = _G.can_strengthen(itemId);
-- 		if(hasRedPoint == true) then 
-- 			equip_redPoint:setVisible(true);
-- 			break;
-- 		else
			
-- 		end
-- 	end
-- 	equip_redPoint:setVisible(false);
-- end