local mState = false;
local mCurHeroId = "";
local mClickIndex = 0;
local itemTab = {};
local iffenjie = true;
local mClickIndex1 = 0;
local mClickIndex2 = 0;
local mType = 0;
local iftuihua = true;
local startLv = 0;

local Panel_1 = nil;
local leftLayoutTab = {}

function init()
	local rootNode = this:getLayout();
	for i = 1, 3 do
		itemTab[i] = {};
		itemTab[i][0] = _G.CTypeCast:findImageView(rootNode, "item_bg"..i);
		itemTab[i][1] = _G.CTypeCast:findImageView(rootNode, "item_icon"..i);
		itemTab[i][2] = _G.CTypeCast:findImageView(rootNode, "item_kuang"..i);
		itemTab[i][3] = _G.CTypeCast:findText(rootNode, "item_num"..i);
	end
	fenjie_back_Btn = _G.CTypeCast:findButton(rootNode, "fenjie_back_Btn");
	fenjie_guize_Btn = _G.CTypeCast:findButton(rootNode, "fenjie_guize_Btn");
	fenjie_additem_Btn = _G.CTypeCast:findButton(rootNode, "fenjie_additem_Btn");
	hz_shop_btn = _G.CTypeCast:findButton(rootNode, "hz_shop_btn");
	hz_nums = _G.CTypeCast:findText(rootNode, "hz_nums");
	tuihua_additem_Btn = _G.CTypeCast:findButton(rootNode, "tuihua_additem_Btn");
	fenjie_Btn = _G.CTypeCast:findButton(rootNode, "fenjie_Btn");
	fenjie_img = _G.CTypeCast:findImageView(rootNode, "fenjie_img");
	caijie_tips = _G.CTypeCast:findText(rootNode, "caijie_tips");
	add_hero2 = _G.CTypeCast:findLayout(rootNode, "add_hero2");
	hero_bg =_G.CTypeCast:findImageView(rootNode, "hero_bg");
	hero_icon = _G.CTypeCast:findImageView(rootNode, "hero_icon");
	hero_kuang = _G.CTypeCast:findImageView(rootNode, "hero_kuang");
	zhuansheng_lv = _G.CTypeCast:findText(rootNode, "zhuansheng_lv");
	add_hero1 = _G.CTypeCast:findButton(rootNode, "add_hero1");
	jiahao1 = _G.CTypeCast:findImageView(rootNode, "jiahao1");
	hecheng_Btn = _G.CTypeCast:findButton(rootNode, "hecheng_Btn");
	compose_tanchukuang = _G.CTypeCast:findLayout(rootNode, "compose_tanchukuang");
	compose_tips = _G.CTypeCast:findText(rootNode, "compose_tips");
	compose_check = _G.CTypeCast:findCheckBox(rootNode, "compose_check");
	compose_ok = _G.CTypeCast:findButton(rootNode, "compose_ok");
	compose_cancel = _G.CTypeCast:findButton(rootNode, "compose_cancel");
	compose_content = _G.CTypeCast:findText(rootNode, "compose_content");
	hz_shop_txt = _G.CTypeCast:findText(rootNode, "hz_shop_txt");
	tuihua_txt = _G.CTypeCast:findText(rootNode, "tuihua_txt");
	fenjie_txt = _G.CTypeCast:findText(rootNode, "fenjie_txt");
	strengelv_txt = _G.CTypeCast:findText(rootNode, "strengelv_txt");

	hz_shop_txt:setString(_G.TextManager():getText("hz_shop"))
	tuihua_txt:setString(_G.TextManager():getText("hero_vestigial"))
	fenjie_txt:setString(_G.TextManager():getText("heroreduce"))
	compose_content:setString(_G.TextManager():getText("denglu_check"))

	Image_146 = _G.CTypeCast:findImageView(rootNode,"Image_146")
	Image_98 = _G.CTypeCast:findImageView(rootNode,"Image_98")
	Image_98_0 = _G.CTypeCast:findImageView(rootNode,"Image_98_0")
	Button11 = _G.CTypeCast:findButton(rootNode,"Button11")
	hecheng_Btn = _G.CTypeCast:findButton(rootNode,"hecheng_Btn")
	leftLayoutTab[1] = Image_146
	leftLayoutTab[2] = Image_98
	leftLayoutTab[3] = Image_98_0
	leftLayoutTab[4] = Button11
	leftLayoutTab[5] = hecheng_Btn
	if this:isShow() == false then
		_G.IphoneXHandleLeft(leftLayoutTab,-44)
	end
	
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)

	if _ue == _G.UE_SHOW then
		compose_tanchukuang:setVisible(false);
		local type1 = _arg0
		if type1 == "open" then
			mCurHeroId = "";
			this:show();
			fenjie_img:loadTexture("8168")
			 mClickIndex = 0;
			 mClickIndex1 = 0;
			 mClickIndex2 = 0;
			 mType = 0;
			 caijie_tips:setString(_G.TextManager():getText("addhero"));
			 add_hero1:setVisible(true);
			 _G.SuperTools():removeWidgetEffect(hero_kuang);
			 for i=1,3 do 
			 	itemTab[i][0]:loadTexture("5253")
			 	itemTab[i][1]:setVisible(false)
			 	itemTab[i][2]:loadTexture("5260")
			 	itemTab[i][3]:setVisible(false)
			 end	
			 strengelv_txt:setVisible(false);
			 update_hz_nums();
		else
			mCurHeroId = type1;
			hcfj_hero_update();
		end	 
	elseif _ue == _G.UE_HIDE then
		this:hide();
	elseif _ue == _G.UE_RECEIVE_BROADCAST then
	
	--elseif _ue == _G.UE_FIRST_OPEN then
			--iffenjie = true;
		--	iftuihua = true;
	end

end

function exit()
	iffenjie = true;
	iftuihua = true;
end	

function update_hz_nums()
	local nums = 0;
	_G.BagManager():calculateAllItem(_G.ITEM_TYPE_CONSUME)
	local size = _G.BagManager():getItemByTypeSize();
	for i=0,size-1 do
		local itemSt = _G.BagManager():getItemByIndex(i);--获取背包列表中的物品信息	
		local itemBase = itemSt.baseData           --获取物品基础属性
		local itemId = itemBase.id;
		if itemId == 8897 then -- -- 是英雄徽章		
			nums = nums + itemSt.num;
			--break;
		end			
	end 
	hz_nums:setString(nums);
end	

function onLoadJson(_result, _jsonString)
	_G.print("json------".._jsonString)
	local content = _G.cjson.decode(_jsonString);
	local resp = content["resp"];
	if resp == 0 then
		mState = false;
		local reward = content["reward"];	
		
		local isShowCoin = false -- 是否显示金币
		
		for k,v in _G.pairs(reward) do
			local t= v["t"];
			local itemId;
			if t == 4 then
				itemId = v["id"]
				local num = v["v"]
				if itemId == 8167 and num == 0 then
					isShowCoin = true
					break
				end
				
			end
		end
		
		if #reward < 4 then
			isShowCoin = true
		end
		local index = 0
		for k,v in _G.pairs(reward) do 
			local t= v["t"];
			local itemId;
			local heroId;
			if t==5 then 
				index = index + 1
				heroId = v["v"]
				local num = v["n"]
				local star = v["s"]
				local heroData = _G.HeroTable():getItemById(heroId);
				local photoId = heroData.photoId;
				local bgIcon = _G.getPinjieBackground(star);
				local kuangIcon = _G.getPinjieColor(star);
				itemTab[index][1]:setVisible(true);
	   			itemTab[index][3]:setVisible(true);
	   			itemTab[index][1]:loadTexture(photoId);
	   			itemTab[index][1]:setUserString("id",heroId);
	   			itemTab[index][1]:setUserString("star",star);
	   			itemTab[index][0]:loadTexture(bgIcon);
	   			itemTab[index][2]:loadTexture(kuangIcon);
	   			itemTab[index][3]:setString("x"..num)

			else
				if t==0 then
					itemId = 8717;
				elseif t==1	then
					itemId = 8719;
				elseif t==4 then
					itemId = v["id"]
				end
				if isShowCoin == false and t == 0 then
				
				else
					index = index + 1
					local num = v["v"];
					local itemBase = _G.ItemTable():getItemById(itemId);
					local photoId = itemBase.photoId;
					local starLv = itemBase.startLv;
		  			local kuangIcon = _G.getPinjieColor(starLv);
		   			local bgIcon = _G.getPinjieBackground(starLv);
		   			itemTab[index][1]:setVisible(true);
		   			itemTab[index][3]:setVisible(true);
		   			itemTab[index][1]:loadTexture(photoId);
		   			itemTab[index][1]:setUserString("id",itemId);
		   			itemTab[index][0]:loadTexture(bgIcon);
		   			itemTab[index][2]:loadTexture(kuangIcon);
		   			itemTab[index][3]:setString("x"..num)
				end
			end
			if index >= 3 then
				break
			end
   		end	
   		add_hero1:setVisible(false);
	elseif resp == 1 then                 --分解成功
		_G.SuperTools():playUiEffectNode(40036, hero_icon, this:getName());
		_G.SuperTools():removeWidgetEffect(hero_kuang);
		add_hero1:setVisible(true);
		mCurHeroId = "";
		update_hz_nums();
		end	
	end

function onClick(_sender)
	local name = _sender:getName();
	if name == "fenjie_back_Btn" then 
		--this:hide(0);
		this:close();
		_G.SuperTools():removeWidgetEffect(hero_kuang);
	elseif name == "hecheng_Btn" then 
		_G.UIManager():FireEvent1s(_G.UE_SHOW,"open", "zhujiemian_ronglu_hecheng");
		_G.IphoneXHandleLeft(leftLayoutTab,44)
		this:hide();
		_G.SuperTools():removeWidgetEffect(hero_kuang);
	elseif name == "fenjie_additem_Btn" then
		local mLv = _G.UserManager():getLevel();
		if mLv < 36 then
			_G.UIManager():FireEvent3s(_G.UE_SHOW,_G.TextManager():getText("fenjie_unlock"), "", "", "tanchukuang");
		else
			mType = 1;
			strengelv_txt:setVisible(false);
			fenjie_img:loadTexture("8149")
			add_hero();
		end	
	elseif name == "auto_fenjie_Btn" then
		-- TU PHAN GIAI het tuong 3/4/5 sao dang ranh. Hop xac nhan phai do CLIENT mo
		-- (server goc khong bao gio mo tanchukuang); nut OK se gui "hero:autoSplit:1".
		_G.UIManager():FireEvent3s(_G.UE_SHOW,
			"Tự phân giải toàn bộ tướng 3-5 sao đang rảnh? (tướng trong đội hình, tiểu đồng đội hoặc đã thăng giai được giữ lại)", "", "hero:autoSplit:1", "tanchukuang");
	elseif name == "fenjie_Btn" then
		fenjie_hero();	
	elseif name == "add_hero1" then
		if mType == 0 then
			_G.UIManager():FireEvent1f2s(_G.UE_SHOW, _G.OPEN_BAG_TYPE.REDUCE_HERO,"","","beibao");	
		elseif mType == 1 then
			_G.UIManager():FireEvent1f2s(_G.UE_SHOW, _G.OPEN_BAG_TYPE.FENJIE_HERO,"","","beibao");	
		elseif mType == 2 then
			_G.UIManager():FireEvent1f2s(_G.UE_SHOW, _G.OPEN_BAG_TYPE.REBIRTH_HERO,"","","beibao");	
		end	
	elseif name == "add_hero2" then 
		if mType == 0 then
			_G.UIManager():FireEvent1f2s(_G.UE_SHOW, _G.OPEN_BAG_TYPE.REDUCE_HERO,"","","beibao");	
		elseif mType == 1 then
			_G.UIManager():FireEvent1f2s(_G.UE_SHOW, _G.OPEN_BAG_TYPE.FENJIE_HERO,"","","beibao");	
		elseif mType == 2 then
			_G.UIManager():FireEvent1f2s(_G.UE_SHOW, _G.OPEN_BAG_TYPE.REBIRTH_HERO,"","","beibao");		
		end		
	elseif name == "fenjie_guize_Btn" then
		_G.UIManager():FireEvent1s(_G.UE_SHOW,"ronglu_fenjie","tanchu_zuiqiangwangzhe_guizeshuoming");	

	elseif name == "hz_shop_btn" then
		_G.UIManager():FireEvent1f(_G.UE_SHOW,8,"zhujiemian_shangdian");		
	elseif name == "compose_ok" then
		if mType == 0 then
			if isShowRefluchKuang() then
				_G.UIManager():FireEvent2s(_G.UE_SHOW, mCurHeroId, "tuihua","tanchukuang_character_reflush");
			else
				local msg = "hero:reduceStrength:"..mCurHeroId..":1";
				_G.sendC2SCmd(msg);
			end
		elseif mType == 1 then	
			local msg = "hero:splitHero:"..mCurHeroId..":1";
			_G.sendC2SCmd(msg);
		end	
		compose_tanchukuang:setVisible(false);
	elseif name == "compose_cancel" then
		compose_tanchukuang:setVisible(false);
		iffenjie = true;
	elseif name == "tuihua_additem_Btn" then
		mType = 0;
		strengelv_txt:setVisible(false);
		fenjie_img:loadTexture("8168")
		add_hero();
	elseif name == "chongsheng_additem_Btn"	then
		mType = 2;
		
		fenjie_img:loadTexture("8598")
		add_hero();	
	end	
	for i=1,3 do 
		if (name =="item_icon"..i) then
			if i==1 then
				if mType == 0 or mType == 2 then
					local heroId = itemTab[i][1]:getUserString("id");
					local star = itemTab[i][1]:getUserString("star");
					_G.UIManager():FireEvent2f(_G.UE_SHOW, heroId, star,"tanchu_tips");
					return;
				end
			end		
			local itemId = itemTab[i][1]:getUserString("id");
			_G.UIManager():FireEvent1s(_G.UE_SHOW, itemId, "tanchu_tips");
		end	
	end
end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	--_sender 对应list , _touchSender 对应点中的控件 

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
		if mType == 0 then
			if iftuihua == true then 
				iftuihua = false
				compose_check:setSelectedState(true)
			else
				iftuihua = true
				compose_check:setSelectedState(false)
			end	
		elseif mType == 1 then	
			if iffenjie == true then 
				iffenjie = false
				compose_check:setSelectedState(true)
			else
				iffenjie = true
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

function fenjie_hero()
	_G.print("============="..mCurHeroId)
	if mCurHeroId == "" then 
		-- CHUA chon tuong: o tab PHAN GIAI (mType 1) thi coi nhu "TU PHAN GIAI" — server
		-- dem so tuong 3/4/5 sao ranh roi hien hop xac nhan (hero:autoSplit:0 -> :1).
		if mType == 1 then
			_G.sendC2SCmd("hero:autoSplit:0");
			return;
		end
		_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("addhero"), "", "", "tanchukuang");  --二次确认框
		hcfj_hello_update();
		return;
	end	
	
	local isDress , tips = isDressAndTips()
	if isDress then
		_G.UIManager():FireEvent3s(_G.UE_SHOW, tips, "", "", "tanchukuang");
		return
	end
	
	if mType == 0 then 
		if iftuihua == true then
			compose_check:setVisible(true);
			compose_content:setVisible(true);
			compose_tanchukuang:setVisible(true);
			compose_check:setSelectedState(false);
			compose_tips:setString(_G.TextManager():getText("recycle"));
		else
			if isShowRefluchKuang() then
				_G.UIManager():FireEvent2s(_G.UE_SHOW, mCurHeroId, "tuihua","tanchukuang_character_reflush");
			else
				local msg = "hero:reduceStrength:"..mCurHeroId..":1";
				_G.sendC2SCmd(msg);
			end
		end	
	elseif mType == 1 then 
		if startLv >=6 then
			compose_check:setVisible(false);
			compose_content:setVisible(false);
			compose_tanchukuang:setVisible(true);
			compose_tips:setString(_G.TextManager():getText("rareHero"));
		else	
			if iffenjie == true then
				compose_check:setVisible(true);
				compose_content:setVisible(true);
				compose_tanchukuang:setVisible(true);
				compose_check:setSelectedState(false);
				compose_tips:setString(_G.TextManager():getText("resolve"));
			else	
				local msg = "hero:splitHero:"..mCurHeroId..":1";
				_G.sendC2SCmd(msg);
			end	
		end	
	elseif mType == 2 then
			local msg = "hero:reduceRebirth:"..mCurHeroId..":1";
			_G.sendC2SCmd(msg);
	end	
end	

-- 退化 是否要弹出二次确认框
function isShowRefluchKuang()
	local curHeroProp = _G.HeroManager():getHeroFromCallMap(mCurHeroId):getProperty();
	local character_lv = curHeroProp:getCharacterLv()
	local character_type = curHeroProp:getCharacterType()
	local character_data = _G.CharacterTable():getCharacterDataByTypeAndLv(character_type,character_lv)
	
	if character_data ~= nil and (character_data.qualityId >= 3 or character_lv >= 6) then
		return true
	end
	return false
end

function removeEffect()
	_G.SuperTools():removeWidgetEffect(jiahao1);

end

function add_hero()
	if mType == 0 then
		_G.HeroManager():tuiHuaHero();
	elseif mType == 1 then
		_G.HeroManager():fenJieHero();
	elseif mType == 2 then
		_G.HeroManager():rebornHero();
	end	
	local size = _G.HeroManager():getHeroPropertySize();
	_G.print("zhuansheng hero size=====:"..size);
	if size >0 then
		if mType == 0 then 
			if mClickIndex1 <= 0 then
				mClickIndex1 = size;
			end
			_G.print("mClickIndex....."..mClickIndex1)
			 heroSt = _G.HeroManager():getHeroPropertyByIndex(mClickIndex1-1);
			 mClickIndex1 = mClickIndex1-1;
		elseif mType == 1 then
			if mClickIndex <= 0 then
				mClickIndex = size;
			end
			_G.print("mClickIndex....."..mClickIndex)
			 heroSt = _G.HeroManager():getHeroPropertyByIndex(mClickIndex-1);
			 mClickIndex = mClickIndex -1;
		elseif mType == 2 then
			if mClickIndex2 <= 0 then
				mClickIndex2 = size;
			end
			_G.print("mClickIndex....."..mClickIndex2)
			 heroSt = _G.HeroManager():getHeroPropertyByIndex(mClickIndex2-1);
			 mClickIndex2 = mClickIndex2 -1;	

		end	
		mCurHeroId = heroSt:getHeroIdStr();
		add_hero1:setVisible(false);
		hcfj_hero_update();
	else
		_G.SuperTools():removeWidgetEffect(hero_kuang);
		if mType == 0 then
			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("nohero2"), "", "", "tanchukuang");  --二次确认框
		elseif mType == 1 then
			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("nohero1"), "", "", "tanchukuang");  --二次确认框
		elseif mType ==2 then 
			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("nohero3"), "", "", "tanchukuang");  --二次确认框
		end	
		hcfj_hello_update();
	end

end	


function hcfj_hello_update()

	caijie_tips:setString(_G.TextManager():getText("addhero"));
	add_hero1:setVisible(true);
	for i=1,3 do 
	 	itemTab[i][0]:loadTexture("5253")
	 	itemTab[i][1]:setVisible(false)
	 	itemTab[i][2]:loadTexture("5260")
	 	itemTab[i][3]:setVisible(false)
	end
	strengelv_txt:setVisible(false);
end	

function hcfj_hero_update()
	local controlHero = _G.HeroManager():getHero(mCurHeroId);
	    local heroSt = controlHero:getProperty();
	  -- local subSpineId = heroSt:getUseSubSpineId()
	    local heroData = heroSt:getHeroData()
		local photoId = heroData.photoId
		startLv = heroSt:getStar()
		local rebirthLv = heroSt:getRebirthLv();
		local StrengthenLv = heroSt:getStrengthenLv();
		--local pinjie = heroSt:getPinjie();
		--local rebirthLv = heroSt:getRebirthLv();
		--local pinjieIcon = getPinjieColor(startLv+rebirthLv)
		local mitembgId = _G.getPinjieBackground(startLv);
		local mitemkuangId = _G.getPinjieColor(startLv);
		--mItemWidgetTab[index]:setVisible(true)
		hero_icon:loadTexture(photoId)
		hero_bg:loadTexture(mitembgId)
		hero_kuang:loadTexture(mitemkuangId)
	--	zhuansheng_lv:setString(rebirthLv.._G.TextManager():getText("zhuang"));
		zhuansheng_lv:setString("+"..StrengthenLv);
		--_G.SuperTools():playUiEffectNode(40036, hero_kuang, this:getName());
		
		_G.SuperTools():playUiEffectNode(40019, hero_kuang, this:getName());
		if mType == 0 then
			caijie_tips:setString(_G.TextManager():getText("material2"))
			local msg = "hero:reduceStrength:"..mCurHeroId..":0";
			_G.sendC2SCmd(msg);
		elseif mType == 1 then
			caijie_tips:setString(_G.TextManager():getText("material"))
			local msg = "hero:splitHero:"..mCurHeroId..":0";
			_G.sendC2SCmd(msg);
		elseif mType == 2 then
			strengelv_txt:setVisible(true);
			strengelv_txt:setString("+"..StrengthenLv)
			caijie_tips:setString(_G.TextManager():getText("material3"))
			local msg = "hero:reduceRebirth:"..mCurHeroId..":0";
			_G.sendC2SCmd(msg);	
		end	
end	

-- 退化 是否要弹出二次确认框
function isShowRefluchKuang()
	local curHeroProp = _G.HeroManager():getHeroFromCallMap(mCurHeroId):getProperty();
	local character_lv = curHeroProp:getCharacterLv()
	local character_type = curHeroProp:getCharacterType()
	local character_data = _G.CharacterTable():getCharacterDataByTypeAndLv(character_type,character_lv)
	
	if character_data ~= nil and (character_data.qualityId >= 3 or character_lv >= 6) then
		return true
	end
	return false
end

--当前精灵是否穿戴有 装备 符文 纯晶
function isDressAndTips()
	local curHeroProp = _G.HeroManager():getHeroFromCallMap(mCurHeroId):getProperty();
	local crystalEquipSize = curHeroProp:getEquipCrystalSize()
	
	local tipsKey = "hero_rebirth_dress_tip"
	if mType == 0 then
		tipsKey = "hero_tuihua_dress_tip"
	elseif mType == 1 then
		tipsKey = "hero_fenjie_dress_tip"
	elseif mType == 2 then
		tipsKey = "hero_rebirth_dress_tip"
	end
	
	if crystalEquipSize > 0 then
		local dressName = _G.TextManager():getText("hero_dress_crystal")
		local tips = _G.TextManager():getText2(tipsKey,dressName)
		return true , tips
	end
	
	local size = curHeroProp:getHeroEquipVecSize();
	for i = 0,size - 1 do
		local equipId = curHeroProp:getHeroEquipByPart(i).mEquipId;
		if equipId ~= "" then
			local dressName = _G.TextManager():getText("hero_dress_equip")
			local tips = _G.TextManager():getText2(tipsKey,dressName)
			return true , tips
		end
	end
	
	local runeStr = curHeroProp:getRuneStr()
	--_G.print("runeStr[1] : "..runeStr)
	local runeData = _G.split(runeStr,";");
	for i,v in _G.pairs(runeData) do
		local tab = _G.split(v,"_");
		if tab[1] ~= "0" and tab[1] ~= "" then
			local dressName = _G.TextManager():getText("hero_dress_rune")
			local tips = _G.TextManager():getText2(tipsKey,dressName)
			return true , tips
		end
	end
	
	return false,""
end