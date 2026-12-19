local heroItem = nil
local heroList = nil
local heroNameRichText = nil;
local richRoleZhuan = nil;
local txtshengjie = nil
local fightPower = nil
local roleIntelligence = nil
local hero_zizhi_txt = nil
local hero_skill_txt = nil
local look_detail_txt = nil
local mHeroLv = nil
local heroTypeIcon = nil
local heroSpine = nil
local heroStarTab = {}
local skillList = {};
local btnskill = {};
local character_desc_layout = nil;
local character_txt = nil
local c_attributeDes_txt1 = nil
local c_attributeDes_txt2 = nil
local c_attributeDes_txt3 = nil
local m_crystal_icon_tab = {}
local mAction = nil
local mActions = {}
local levelUpRedPoint = nil
local strengthenRedPoint = nil
local equipRedPoint = nil
local runeRedPoint = nil
local crystalRedPoint = nil
local curHeroNum = nil
local maxHeroNum = nil
local hero_capacity_txt = nil

local curSelctHeroId = ""
local rowItemCount = 3
local heroTableView = nil
local mCurIndex = -1
local mCurItem = nil
local mHeroDataTab = {}
local zhuanStr = nil
local jiestr = nil
local curHeroProp = nil

local mWorldTeamType = _G._WorldTeamType_None  --全国锦标赛阵容
local mWorldTeamTypeStr = ""

function init()
	local rootNode = this:getLayout();
	heroList = _G.CTypeCast:findListView(rootNode, "heroList");
	
	local layer = _G.UIManager():getUIViewByName("Item_beibao_yingxiong"):getLayout():findChildByName("itemLayout");
	heroItem = _G.CTypeCast:cast_Layout(layer);
	
	zhuanStr = _G.TextManager():getText("z")
	jiestr = _G.TextManager():getText("jie")

	txtshengjie = _G.CTypeCast:findImageView(rootNode, "txtshengjie");
	fightPower = _G.CTypeCast:findTextBMFont(rootNode, "fightPower");
	roleIntelligence = _G.CTypeCast:findTextBMFont(rootNode, "roleIntelligence");
	hero_zizhi_txt = _G.CTypeCast:findText(rootNode, "hero_zizhi_txt");
	hero_skill_txt = _G.CTypeCast:findText(rootNode, "hero_skill_txt");
	look_detail_txt = _G.CTypeCast:findText(rootNode, "look_detail_txt");
	mHeroLv = _G.CTypeCast:findTextBMFont(rootNode, "cHeroLv");
	local heroName = _G.CTypeCast:findText(rootNode, "heroName");
	heroNameRichText = _G.RichText:create(heroName, true);

	local roleZhuan = _G.CTypeCast:findText(rootNode, "roleZhuan");
	richRoleZhuan = _G.RichText:create(roleZhuan);
	richRoleZhuan:setString("")

	hero_zizhi_txt:setString(_G.TextManager():getText("zizhi"))
	hero_skill_txt:setString(_G.TextManager():getText("skill"))
	look_detail_txt:setString(_G.TextManager():getText("look_detail"))
	
	for i=1, 7 do
		heroStarTab[i-1] = _G.CTypeCast:findImageView(rootNode, "heroStarIcon"..i);
	end
	for i = 0, 4 do
		skillList[i] = _G.CTypeCast:findImageView(rootNode, "btn_skill_"..(i + 1));
		btnskill[i] = _G.CTypeCast:findImageView(rootNode, "btn_skill_"..(i + 1));
	end
	
	heroTypeIcon = _G.CTypeCast:findImageView(rootNode, "heroTypeIcon");
	heroSpine = _G.CTypeCast:findLayout(rootNode, "heroSpine");
	character_desc_layout = _G.CTypeCast:findLayout(rootNode, "character_desc_layout");
	character_txt =  _G.CTypeCast:findText(rootNode,"character_txt")
	c_attributeDes_txt1 =  _G.CTypeCast:findText(rootNode,"c_attributeDes_txt1")
	c_attributeDes_txt2 =  _G.CTypeCast:findText(rootNode,"c_attributeDes_txt2")
	c_attributeDes_txt3 =  _G.CTypeCast:findText(rootNode,"c_attributeDes_txt3")
	
	local action = this:getActionTimeline();
	mAction = action:clone();
	for i = 1,3 do
		m_crystal_icon_tab[i] = _G.CTypeCast:findImageView(rootNode,"crystal_icon"..i)
		mActions[i] = action:clone();
		m_crystal_icon_tab[i]:runAction(mActions[i]);
	end
	
	levelUpRedPoint = _G.CTypeCast:findImageView(rootNode,"levelUpRedPoint")
	strengthenRedPoint = _G.CTypeCast:findImageView(rootNode,"strengthenRedPoint")
	equipRedPoint = _G.CTypeCast:findImageView(rootNode,"equipRedPoint")
	runeRedPoint = _G.CTypeCast:findImageView(rootNode,"runeRedPoint")
	crystalRedPoint = _G.CTypeCast:findImageView(rootNode,"crystalRedPoint")
	curHeroNum = _G.CTypeCast:findText(rootNode,"curHeroNum")
	maxHeroNum = _G.CTypeCast:findText(rootNode,"maxHeroNum")
	hero_capacity_txt = _G.CTypeCast:findText(rootNode,"hero_capacity_txt")
	local hero_power_txt = _G.CTypeCast:findText(rootNode,"hero_power_txt")

	hero_capacity_txt:setString(_G.TextManager():getText("hero_num_txt"))
	hero_power_txt:setString(_G.TextManager():getText("power"))
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)
	if _ue == _G.UE_SHOW then
		if _arg0 ~= nil then
			curSelctHeroId = _arg0
		else
			curSelctHeroId = ""
		end
		--全国锦标赛阵容
		
		if _arg1 == "isWorldAttact" then
			mWorldTeamType = _G._WorldTeamType_Attack
			mWorldTeamTypeStr = _arg1
		elseif _arg1 == "isWorldDefend" then
			mWorldTeamType = _G._WorldTeamTypes_Defend
			mWorldTeamTypeStr = _arg1
		else
			mWorldTeamType = _G._WorldTeamType_None
			mWorldTeamTypeStr = ""
		end
		
		initData()
		this:show()
	elseif _ue == _G.UE_UPDATE then
		if _arg0 == "characterChange" then
			setCharacterMsg()
		_G.UIManager():FireEvent(_G.UE_UPDATE,"tanchukuang_character")
		elseif _arg0 == "unDress" then  --脱装备
			updateLeftPanel(curSelctHeroId)
		elseif _arg0 == "dress" then  --穿装备
			updateLeftPanel(curSelctHeroId)
		elseif _arg0 == "crystal_guanzhu_success" then
			updateLeftPanel(curSelctHeroId)
			setCrystalMsg()
		elseif _arg0 == "crystal_equip_change" then
			updateLeftPanel(curSelctHeroId)
			setCrystalMsg()
		elseif _arg0 == "crystal_juling_upgrade" then
			updateLeftPanel(curSelctHeroId)
			setCrystalMsg()
		elseif _arg0 == "shengjieUpdate" then --升阶数据更新
			updateLeftPanel(curSelctHeroId)
			initHeroList()
		elseif _arg0 == "updateCurHeroLv" then --升级
			updateLeftPanel(curSelctHeroId)
			initHeroList()
		elseif _arg0 == "shangdian" then --商店购买返回
			updateLeftPanel(curSelctHeroId)
		elseif _arg0 == "bianqiang_xiaohuoban" then
			updateLeftPanel(curSelctHeroId)
		elseif _arg0 == "updateCurHeroStrengthen" then
			updateLeftPanel(curSelctHeroId)
		elseif _arg0 == "heroEquipForge" then
			updateLeftPanel(curSelctHeroId)
		elseif _arg0 == "runeUpdate" then
			updateLeftPanel(curSelctHeroId)
		elseif _arg0 == "worldmatch_friendChange" then
			local power = getFightPower(_G.HeroManager():getHeroFromCallMap(curSelctHeroId))
			fightPower:setString(""..power)
		end
	elseif _G.UE_RUNE_UPDATE == _ue then
		checkRuneRedPoint()
	end
end

function onClick(_sender)
	local name = _sender:getName();
	if name == "hero_backBtn" then
		this:close()
		_G.UIManager():FireEvent(_G.UE_SHOW, "main");
	elseif name == "beibao_heroDetailBtn" then
		if curSelctHeroId ~= "" then
			_G.UIManager():getUIViewByName("yingxiong_xiangqing2"):setUserString("notShowProp", "false");
			_G.UIManager():FireEvent3s(_G.UE_SHOW, "singleHero", curSelctHeroId, mWorldTeamTypeStr,"yingxiong_xiangqing2");
		end
	elseif _G.SuperTools():hasTag(name, "btn_skill") == true then  
		local index = _G.SuperTools():getNumByWidgetName(name, "_") - 1;
		local skillId = btnskill[index]:getUserString("skillId");
		_G.UIManager():FireEvent2s(_G.UE_SHOW, curSelctHeroId, _G.tonumber(skillId), "Tips_jineng");
	elseif "character_change" == name then
		_G.UIManager():FireEvent1s(_G.UE_SHOW, curSelctHeroId, "tanchukuang_character");
	elseif "character_desc_layout" == name then
		character_desc_layout:setVisible(false)
	elseif "character_layout" == name then
		if character_desc_layout:isVisible() then
			return
		end
		local curStrengtrhenLv = curHeroProp:getStrengthenLv();
		if curStrengtrhenLv < _G.SYS_OPENLV_HERO_CHARACTER and isHasCharacter() == false then
			return
		end
		character_desc_layout:setVisible(true)
	elseif "levelUpBtn" == name then
		_G.UIManager():FireEvent1s(_G.UE_SHOW, curSelctHeroId, "tanchu_shengji_jingyan");
	elseif "strengthenBtn" == name then
		if curHeroProp:getStrengthenLv() < _G.MAX_HERO_STRENGTHENLV then -- 小于最大等级才打开升阶界面
			_G.UIManager():getUIViewByName("yingxiong_shengjie"):setUserString("SrcUIName", this:getName());
			_G.UIManager():FireEvent2s(_G.UE_SHOW, curSelctHeroId, "single_hero","yingxiong_shengjie");
		else
			local strengthenLv = curHeroProp:getStrengthenLv() 
			local tips = _G.TextManager():getText("Tips_maxLevel")
			if strengthenLv >= 30 and strengthenLv < 40 then
				tips = _G.TextManager():getText("Tips_jixian")
			elseif strengthenLv >= 40 and strengthenLv < 50 then
				tips = _G.TextManager():getText("Tips_jiuji")
			end
			_G.MsgBox():addConfirmAgain2("", tips, "", "");
		end
	elseif "equipBtn" == name then
		_G.UIManager():FireEvent3s(_G.UE_SHOW, "single_hero",curSelctHeroId, mWorldTeamTypeStr,"yingxiong_xiangqing_single");
	elseif "runeBtn" == name then
		local lv =  _G.UserManager():getLevel();
		if(lv<_G.SYS_OPENLV_RUNE) then
			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText2("Tips",_G.SYS_OPENLV_RUNE), "", "", "tanchukuang");
			return;
		end
		--_G.UIManager():getUIViewByName("bianqiang_fuwen"):setUserString("SrcUIName", this:getName());
		_G.UIManager():FireEvent2s(_G.UE_SHOW, "single_hero",curSelctHeroId, "bianqiang_fuwen_single");
	elseif "crystalBtn" == name then
		local lv =  _G.UserManager():getLevel();
		if(lv<_G.SYS_OPENLV_CRYSTAL) then
		 	_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText2("Tips",_G.SYS_OPENLV_CRYSTAL), "", "", "tanchukuang");
		 	return;
		 end
		 _G.UIManager():FireEvent1f3s(_G.UE_SHOW, 1, "single_hero",curSelctHeroId,mWorldTeamTypeStr,"zhujiemian_crysta_single")
	end
end

function initData()
	mCurItem = nil
	mCurIndex = -1
	curHeroProp = nil
	--Left_none:setVisible(true)
	--leftLayout:setVisible(false)
	character_desc_layout:setVisible(false)
	
	--checkRedPoint()
	initHeroList()
end

function initHeroList()
	heroList:removeAllChildren();
	_G.HeroManager():allHero();
	local size = _G.HeroManager():getHeroPropertySize();
	local tmpIndex = 1;
	local mHeroTempDataTab = {}
	mHeroDataTab = {}
	
	for i=0,size-1 do
		local heroSt = _G.HeroManager():getHeroPropertyByIndex(i);
		local heroId = heroSt:getInstanceId();
		local isKeepMine = heroSt:getKeepMine();	
		local starlv = heroSt:getStar();
		local rebirthLv = heroSt:getRebirthLv();
		local strengthenLv = heroSt:getStrengthenLv();

		local itemData = {}
		itemData.index = i; -- 索引
		itemData.heroId = heroId; -- id
		itemData.selected = false; -- 是否选中
		itemData.starlv = starlv   --星级
		itemData.rebirthLv = rebirthLv;  --转生等级
		itemData.strengthenLv = strengthenLv;  --转生等级

		if heroId == curSelctHeroId then
			itemData.selected = true
		end
		
		_G.table.insert(mHeroTempDataTab, itemData)
	end
	
	
		local inTeamTab = {};
		local inFriendTab = {};
		local outTeamTab = {};
		local keepMine = {};

		-- 将守矿、上阵英雄分离
		for k,v in _G.pairs(mHeroTempDataTab) do
			local isInTeamFlag = false
			local isInTeamFlag2 = false;
			
			if mWorldTeamType == _G._WorldTeamType_Attack or mWorldTeamType == _G._WorldTeamTypes_Defend then
				--_G.print("k ============== "..k)
				--_G.print("v.heroId ============== "..v.heroId)
				isInTeamFlag = _G.WorldTeamManager():isExistInWorldTeam(v.heroId,mWorldTeamType)
				isInTeamFlag2 = _G.WorldTeamManager():isExistInFriends(v.heroId)
			else
				isInTeamFlag = _G.TeamManager():isExistInTeam(v.heroId);
				isInTeamFlag2 = _G.TeamManager():isExistInFriends(v.heroId);
			end
			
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
			mHeroDataTab[tmpIndex] = v;
			mHeroDataTab[tmpIndex].index = tmpIndex;
			tmpIndex = tmpIndex + 1;
		end
		
		for k,v in _G.pairs(inFriendTab) do
			mHeroDataTab[tmpIndex] = v;
			mHeroDataTab[tmpIndex].index = tmpIndex;
			tmpIndex = tmpIndex + 1;
		end
		
		for k,v in _G.pairs(keepMine) do
			mHeroDataTab[tmpIndex] = v;
			mHeroDataTab[tmpIndex].index = tmpIndex;
			tmpIndex = tmpIndex + 1;
		end

		for k,v in _G.pairs(outTeamTab) do
			mHeroDataTab[tmpIndex] = v;
			mHeroDataTab[tmpIndex].index = tmpIndex;
			tmpIndex = tmpIndex + 1;
		end
	
	local heroText = _G.CTypeCast:findText(heroItem, "name");
	if heroText:findChildByName("name_richText") == nil then
		_G.RichText:create(heroText, true);  --创建英雄名字富文本 控件名为name_richText
	end

	curHeroNum:setString(#mHeroDataTab)
	
	
	if mHeroDataTab[1] ~= nil then 
		
		local colNum = _G.math.ceil((#mHeroDataTab)/ rowItemCount); 
		--table作为child被add到listview上，pushbackCustomItem参数是widget
		heroTableView = _G.CustomTableView:create(heroList, colNum, heroItem, rowItemCount); 
	end
end

function setTableViewCell(_layout, _row)
	
	--_G.print("row = ".._row);
	--_G.print("layout name = ".._layout:getName());
	
	--[[
	--一开始将当前选择设为第一个
	if mCurIndex == -1 and _row == 0 then 
		local item = _layout:getChildByName("0");
		item = _G.CTypeCast:cast_Layout(item);
		mCurItem = item;
	end
	]]
	
	for i=0, rowItemCount-1 do
		local index = _row * rowItemCount + i;
		local item = _layout:getChildByName(""..i);
		item = _G.CTypeCast:cast_Layout(item);
		
		_G.print("index = "..index);
		if index < #mHeroDataTab then 		
			heroDataParse(mHeroDataTab[index + 1], item);
		else
			item:setVisible(false);
		end
	end
end

--英雄解析
function heroDataParse( _itemData, needItem)
	local index = _itemData.index;
	local heroId = _itemData.heroId;
	local selected = _itemData.selected;
	local isKeepMine = _itemData.keepMine;

	local controlHero = _G.HeroManager():getHeroFromCallMap(heroId);
	local heroSt = controlHero:getProperty();
	local heroIdClientId = heroSt:getHeroId();
	
	local heroData = heroSt:getHeroData();
	local subSpineId = heroSt:getUseSubSpineId();		 
	local photoId = heroData.photoId;
	local heroName = heroData.name;
	local starLv = heroSt:getStar();
	local rebirthLV = heroSt:getRebirthLv();
	local kuangIcon = _G.getPinjieColor(starLv);
	local bgIcon = _G.getPinjieBackground(starLv);
    local pinjie = heroSt:getPinjie();
    local heroType = heroData.type;-- 英雄类型
    local heroLv = heroSt:getLevel();   --
	local strengthenLv = heroSt:getStrengthenLv();
	
	
	local photoImage = _G.CTypeCast:findImageView(needItem, "photo");
	local kuangImage = _G.CTypeCast:findImageView(needItem, "kuang");
	local heroLvText = _G.CTypeCast:findTextBMFont(needItem, "heroLv");
	local selectImage = _G.CTypeCast:findImageView(needItem, "selected");
	local selectKuang = _G.CTypeCast:findImageView(needItem, "selectedKuang");
	local isInTeamImage = _G.CTypeCast:findImageView(needItem, "isInTeam");
	local strengthenLvText = _G.CTypeCast:findTextBMFont(needItem, "strengthenLv");
	local strengthenLvBg = _G.CTypeCast:findImageView(needItem, "strengthenLvBg");
	local bgImage = _G.CTypeCast:findImageView(needItem, "background");
	local nameText = _G.CTypeCast:findText(needItem, "name");
	local teamCount = _G.CTypeCast:findText(needItem, "teamCount");
	
	nameText:setText(heroName);
	photoImage:loadTexture(photoId);	
	bgImage:loadTexture(bgIcon);
	kuangImage:loadTexture(kuangIcon);
	heroLvText:setText("LV ".. heroLv);
	strengthenLvText:setText("+"..strengthenLv);
	strengthenLvBg:setVisible(false)
		
	--local showLv,color,name = _G.getHeroShowStrengthenLvAndColor2(strengthenLv)
	--strengthenLv2:setTextColor(color);
	if rebirthLV == 0 and showLv == 0 then
		--strengthenLv2:setString("");
		nameText:setText(heroName);
	else
		--strengthenLv2:setString(rebirthLV..zhuanStr..name..showLv..jiestr)
		nameText:setText(heroName.."\n"..rebirthLV..zhuanStr.." "..strengthenLv..jiestr);
	end
	
	local isInTeam = _G.TeamManager():isExistInTeam(heroId);
	local isInFriend =  _G.TeamManager():isExistInFriends(heroId);
	if isInTeam == true then
		isInTeamImage:setVisible(true);
		isInTeamImage:loadTexture(8016); --已上阵
	elseif isInFriend == true then 
		isInTeamImage:setVisible(true);
		isInTeamImage:loadTexture(8408); --小伙伴
	else 
		isInTeamImage:setVisible(false);
	end
	
	teamCount:setVisible(false);
	if mWorldTeamType == _G._WorldTeamType_Attack or mWorldTeamType == _G._WorldTeamTypes_Defend  then
		isInTeamImage:setVisible(false);
		
		local teamIndex = _G.WorldTeamManager():getWorldTeamIndex(heroId,mWorldTeamType)
		
		if teamIndex ~= -1 then
			local ShowWorldTeamIndex = _G.tostring(teamIndex + 1)
			local teamTxt = _G.TextManager():getText2("worldmatch_hero_team",ShowWorldTeamIndex)
			teamCount:setString(teamTxt)
			teamCount:setVisible(true);
		end
	end
	
	if selected == true then 
		selectImage:setVisible(false);
		selectKuang:setVisible(true);
		mCurItem = needItem
	else	
		selectImage:setVisible(false);
		selectKuang:setVisible(false);
	end
	if strengthenLv > 0 then
		strengthenLvBg:setVisible(true);
	else
		strengthenLvBg:setVisible(false);
	end
	
	needItem:setUserString("heroId", heroId);
	needItem:setVisible(true);
	
	if curSelctHeroId == "" then
		curSelctHeroId = heroId
		hero_ItemOnClicked(0, needItem);
	elseif curSelctHeroId == heroId then
		hero_ItemOnClicked(index - 1, needItem);
	end
end

function CustomTableViewCell_onTouch(_touchWidget, _row, _itemLayout)
	
	local col = _touchWidget:getUserString("MyIndex"); --名字就是列
	_G.print("row: " .. _row);
	_G.print("col: " .. col);
	
	local index = _row * rowItemCount + _G.tonumber(col);
	hero_ItemOnClicked(index, _itemLayout);
end

function hero_ItemOnClicked(_index, _itemLayout)
	--如果点击物品为空，隐藏左侧界面并返回
	if _index == -1 then 
		return;
	end
	
	local index = _index + 1
	if mCurIndex == index then 
		return;
	end
	
	curSelctHeroId = mHeroDataTab[index].heroId;
	_G.print("-------last index "..mCurIndex);
	_G.print("--------index ".._index);
	if mCurIndex ~= -1 and mCurItem ~= nil then 	
		mHeroDataTab[mCurIndex].selected = false;
		local selectImage = _G.CTypeCast:findImageView(mCurItem, "selected");
		local selectKuang = _G.CTypeCast:findImageView(mCurItem, "selectedKuang");
		selectImage:setVisible(false);
		selectKuang:setVisible(false);
	end
	
	if _index ~= -1 then
		mHeroDataTab[index].selected = true;
		updateLeftPanel(mHeroDataTab[index].heroId);
		
		local selectImage = _G.CTypeCast:findImageView(_itemLayout, "selected");
		local selectKuang = _G.CTypeCast:findImageView(_itemLayout, "selectedKuang");
		selectImage:setVisible(false);
		selectKuang:setVisible(true);		
	end
	
	mCurIndex = index;
	mCurItem = _itemLayout;
	
	setCharacterMsg()
	setCrystalMsg()
end

function updateLeftPanel(_heroId)
		
		curHeroProp = nil
		
		local controlHero = _G.HeroManager():getHeroFromCallMap(_heroId);
		local heroSt = controlHero:getProperty();
		curHeroProp = heroSt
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
		local hasAddfightData= nil;	--加装备buff的数据
		
		
		local power = getFightPower(controlHero);	--战斗力
	
		local msgStr = "";
		if rebirthLV > 0 then 
			msgStr = msgStr .. rebirthLV .. _G.TextManager():getText("z")
		end

		if strengthenLv > 0 then 
			--local showLv,color,strname = _G.getHeroShowStrengthenLvAndColor(strengthenLv)
			--local showLv2,color2,strname2 = _G.getHeroShowStrengthenLvAndColor2(strengthenLv)
			msgStr = msgStr.."+"..strengthenLv;
		end		
		heroNameRichText:setText(name)
		richRoleZhuan:setString("#26fef1"..msgStr)
		if strengthenLv < 20 then
			--txtshengjie:setString(_G.TextManager():getText("beibaoshengjie"));
		elseif strengthenLv < 30 and strengthenLv >= 20 then
			--txtshengjie:setString(_G.TextManager():getText("jixian"));
		elseif strengthenLv < 40 and strengthenLv >= 30 then
			--txtshengjie:setString(_G.TextManager():getText("jiuji"));
		elseif strengthenLv < 50 and strengthenLv >= 40 then
			--txtshengjie:setString(_G.TextManager():getText("shen"));
		end
		
		fightPower:setText(power);
		mHeroLv:setString("LV "..level);
		roleIntelligence:setText(""..heroData.intelligence);
		heroTypeIcon:loadTexture(jobIcon);
		setBallNum(starLv);
		--显示技能
		updateSkill(_heroId);
		checkRedPoint()
		--播放英雄spine动画
		_G.SuperTools():removeAllSpine(heroSpine);    --先释放之前的spine动画
		local animationId = heroData.cardSpineId;
		_G.SuperTools():displaySpine(heroSpine, ""..animationId,"action0",1.0,_G.SPINE_SHOW_YINGXING_XIANGQING,true);
		
end

--技能刷新
function updateSkill(_heroId)
	local controlHero = _G.HeroManager():getHeroFromCallMap(_heroId);
	local heroSt = controlHero:getProperty();
	local size = curHeroProp:getSkillVecSize();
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
				btnskill[count]:setUserString("skillId", skillData.mSkillId);
				local lockImage = _G.CTypeCast:findImageView(btnskill[count], "lock");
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

--当前精灵是否已经获取性格
function isHasCharacter()
	local character_lv = curHeroProp:getCharacterLv()
	local character_type = curHeroProp:getCharacterType()
	local character_data = _G.CharacterTable():getCharacterDataByTypeAndLv(character_type,character_lv)
	if character_data == nil then
		return false
	end
	return true
end

function setCharacterMsg()
	local curStrengtrhenLv = curHeroProp:getStrengthenLv();
	if curStrengtrhenLv < _G.SYS_OPENLV_HERO_CHARACTER then
		local text1 = _G.TextManager():getText("xinggexitong_tips6")
		character_txt:setText(text1..":??")
	else
		local character_lv = curHeroProp:getCharacterLv()
		local character_type = curHeroProp:getCharacterType()
		local character_data = _G.CharacterTable():getCharacterDataByTypeAndLv(character_type,character_lv)
		local next_character_data = _G.CharacterTable():getCharacterDataByTypeAndLv(character_type,character_lv + 1)
		
		if isHasCharacter() == false then
			local text1 = _G.TextManager():getText("xinggexitong_tips6")
			character_txt:setText(text1..":??")
			return
		end
		
		local text1 = _G.TextManager():getText("xinggexitong_tips6")
		local text2 = _G.TextManager():getText("xinggexitong_tips7")
		local text3 = _G.TextManager():getText("xinggexitong_tips8")
		local text4 = _G.TextManager():getText("xinggexitong_tips9")
		
		character_txt:setText(text1..":"..character_data.name.. "  Lv"..character_lv)
		c_attributeDes_txt1:setText(text2..character_data.name.. "Lv"..character_lv.."("..character_data.qualityDes..")")
		c_attributeDes_txt2:setText(text3..":"..character_data.attributeDes)
		local prop_msg = getCharacterPropMsg(character_data.attributeDes)
		local desStr = ""
		
		if prop_msg ~= nil  then
			for i = 1,#prop_msg do
				if i ~= 1 then
					desStr = desStr..","
				end
				desStr = desStr..prop_msg[i].name..":"..prop_msg[i].value
			end
		else
			desStr = _G.TextManager():getText("xinggexitong_tips28") 
		end

		c_attributeDes_txt2:setText(text3..":"..desStr)
		
		if next_character_data == nil then
			c_attributeDes_txt3:setText(text4.."??")
		else
			local next_prop_msg = getCharacterPropMsg(next_character_data.attributeDes)
			local n_desStr = ""
		
			if next_prop_msg ~= nil  then
				for i = 1,#next_prop_msg do
					if i ~= 1 then
						n_desStr = n_desStr..","
					end
					n_desStr = n_desStr..next_prop_msg[i].name..":"..next_prop_msg[i].value
				end
			else
				n_desStr = _G.TextManager():getText("xinggexitong_tips28") 
			end
			c_attributeDes_txt3:setText(text4..":"..n_desStr)
		end
	end
	
	local fightPower1 = getFightPower(_G.HeroManager():getHeroFromCallMap(curSelctHeroId))
	
	fightPower:setString(""..fightPower1);
end

function hideCharacterDes()
	character_desc_layout:setVisible(false)
end

function getCharacterPropMsg(_attributeDes)
	if _attributeDes == nil or _attributeDes == "none" then
		return nil
	end
	
	local prop = {}
	local attributeDes_tab = _G.split(_attributeDes,";")
	for i = 1 ,#attributeDes_tab do
		local des_tab = _G.split(attributeDes_tab[i],":")
		prop[i] = {}
		
		local textName = des_tab[1]
		local xcValue0 = _G.string.gsub(des_tab[2],"%%","")
		local xcValue = _G.tonumber(xcValue0)
		
		local sign = ""
		if xcValue > 0 then
			sign = "+"
		end
		
		if textName == "textName" or textName == "fantan" or textName == "baoji" or textName == "renxing" or textName == "shanbi" or textName == "mingzhong" or textName == "xixue" then
			prop[i].value = sign.._G.string.format("%.2f",xcValue).."%"
			--显示整数
			if textName == "fantan" or textName == "renxing" or textName == "shanbi" or textName == "xixue" or textName == "mingzhong" then
				prop[i].value = sign.._G.math.ceil(xcValue).."%"
			end
		else
			prop[i].value = sign.._G.string.format("%.2f",xcValue)
			--生命 攻击 能量 显示整数
			if textName == "shengming" or textName == "nengliangshangxian" or textName == "gongji" then
				prop[i].value = sign.._G.math.ceil(xcValue)
			end
		end
		
		prop[i].name = _G.TextManager():getText(textName)
		
		prop[i].icon = des_tab[3]
	end
	return prop
end

function setCrystalMsg()

	for i = 1,3 do
		m_crystal_icon_tab[i]:setVisible(false)
	end
	local crystalEquipSize = curHeroProp:getEquipCrystalSize()
	for i = 1,crystalEquipSize do
		if mActions[i]:isPlaying() == false then
			mActions[i]:play("crystalFloat1", true);
		end
		
		m_crystal_icon_tab[i]:setVisible(true)
		local heroCrystal_St = curHeroProp:getHeroCrystalByPart(i)
		local crystalBagId = heroCrystal_St.mCrystalShareId
		_G.BagManager():calculateAllItem(_G.ITEM_TYPE_CRYSTAL)
		local itemSt = _G.BagManager():getItemByBagId(crystalBagId)
		local itemBase = itemSt.baseData;--获取物品基础属性
		local photoId = itemBase.photoId;
		m_crystal_icon_tab[i]:loadTexture(photoId)
	end
end

--所有的红点检查
function checkRedPoint()
	checkLevelRedPoint()
	checkShengJieRedPoint()
	checkEquipRedPoint()
	checkCrystalRedPoint()
	checkRuneRedPoint()
end

--升级红点
function checkLevelRedPoint()
		--升级红点处理
		
	if curHeroProp == nil then
		levelUpRedPoint:setVisible(false)
		return
	end
	
	local heroLv = curHeroProp:getLevel();
	local teamLv = _G.UserManager():getLevel();
	
	
	local isExistExp = isExistExpItem()
	
	if heroLv < teamLv and isExistExp then
		levelUpRedPoint:setVisible(true)
	else
		levelUpRedPoint:setVisible(false)
	end
end

--是否存在升级物品
function isExistExpItem()
	local isExist = false;
	local size = _G.BagManager():getBagSize();
	for i = 0, size - 1 do
		local data = _G.BagManager():getBagItemByIndex(i);		
		local baseData = data.baseData;
		if baseData.category1 == 1 then	--消耗品
			if baseData.category2 == 103 then	--经验药水
				isExist = true;
				break
			end
		end
	end
	return isExist
end

--升阶红点
function checkShengJieRedPoint()

	if curHeroProp == nil then
		strengthenRedPoint:setVisible(false)
		return
	end
	
	local heroLv = curHeroProp:getLevel();
	local teamLv = _G.UserManager():getLevel();
	--升阶红点处理
	if teamLv >= _G.OPENLV_HERO_UPGRADE_STRENGTHENLV then
		local heroTable = {};
		local count = 0;
		local size = _G.HeroManager():getHeroToCallSize();

		local sucaiAddExp = 0;
		local strengtrhenExp = curHeroProp:getStrengthenExp();
		local star = curHeroProp:getStar();
		local strengthenLv = curHeroProp:getStrengthenLv();
		local strengthenLimit = curHeroProp:getStrengthenLimit();
		local expData = nil;
		local nextExp = 0;
		
		local isShowRed_ShengJie = false;
		expData = _G.StrengthenCostTable():getStrengthenCostData(star, strengthenLv + 1);
		nextExp = expData.strengthenExp;
		local needExp = nextExp - strengtrhenExp;
		
		if strengthenLv < _G.MAX_HERO_STRENGTHENLV then  --满阶直接红点隐藏  不考虑金钱因素
			if strengthenLv < strengthenLimit then		--还可以再吃经验升阶
				local count = 0;
				_G.BagManager():calculateAllItem(_G.ITEM_TYPE_CONSUME);
				local size = _G.BagManager():getItemByTypeSize();
				for i = 0, size - 1 do 
					local data = _G.BagManager():getItemByIndex(i);
					local itemBase = data.baseData;
					local num = data.num;	
					local secCat = itemBase.category2;
--					if itemBase.startLv == curHeroProp:getStar() then		--	(丢,又改成不同星了)
						if secCat == 128 then --选出所有英雄碎片
							local addExp, coin = calculatePieceProp(data, num);
							sucaiAddExp = sucaiAddExp + addExp; 
							if needExp <= sucaiAddExp then
								isShowRed_ShengJie = true;
								break;
							end
						end
--					end
				end
			end
			
			if isShowRed_ShengJie == false and strengthenLv >= _G.MAX_HERO_STRENGTHENLV_CRITICALPOINT and 
			strengthenLimit >= _G.MAX_HERO_STRENGTHENLV_CRITICALPOINT and strengthenLimit < _G.MAX_HERO_STRENGTHENLV then	--如果isShowRed_ShengJie = true 就不用浪费时间判断了
				--突破20阶
				local size = _G.HeroManager():getHeroToCallSize();
				for i = 0, size - 1 do
					local data = _G.HeroManager():getHeroPropFromCallMap(i);
					local heroProp = data:getProperty();
					local id = heroProp:getInstanceId();
					if (strengthenLimit < 20 and {heroProp:getStar() == curHeroProp:getStar()} or {heroProp:getHeroId() == curHeroProp:getHeroId()})[1] then			--同名
						if _G.TeamManager():isExistInTeam(id) == false and _G.TeamManager():isExistInFriends(id) == false and heroProp:getRebirthLv() == 0 then
							isShowRed_ShengJie = true;
							break;
						end
					end
				end
			end
			strengthenRedPoint:setVisible(isShowRed_ShengJie);
			
		else
			strengthenRedPoint:setVisible(isShowRed_ShengJie)
		end

	end
end

function calculatePieceProp(_data, _num)
	local itemBase = _data.baseData;
	local starLv = itemBase.startLv;
	
	local expValue = 0;
	local costCoin = 0;
	if _data.baseData.category2 == 128 then
		local singleExpValue = _G.StarUpCostTable():getItemById(_data.baseData.startLv).m_upgradeHeroStrengthExp;
		local singleCostCoin = _G.StarUpCostTable():getItemById(starLv).m_heroUpClassCost;
		expValue = singleExpValue * _num;
		costCoin = singleCostCoin * _num;
	end
	
	return expValue, costCoin;
end

--装备红点 ps 一键强化 和 一键装备 满足一个都显示
function checkEquipRedPoint()
	if curHeroProp == nil then
		equipRedPoint:setVisible(false)
		return
	end
	local teamLv = _G.UserManager():getLevel();
	--一键装备红点处理
	local table_part = {};
	_G.BagManager():calculateAllItem(_G.ITEM_TYPE_EQUIP);
	for i = 0, 5 do
		table_part[i] = nil;
		_G.BagManager():calculateHeroEquip(i);
		local size = _G.BagManager():getItemByTypeSize();
		if size > 0 then
			local count = 0;
			for j = 0, size - 1 do
				local itemSt = _G.BagManager():getItemByIndex(j);
				if itemSt.heroIdStr == "" or itemSt.heroIdStr == curSelctHeroId then		--等于空或者等于当前角色id
					if count == 0 then
						table_part[i] = {};
					end
					table_part[i][count] = itemSt;
					count = count + 1;
					_G.print("count L: "..count)
					_G.print("itemSt.heroIdStr: "..itemSt.heroIdStr)
					_G.print("curSelctHeroId: "..curSelctHeroId)
				end
			end
		end
	end
	
	for i = 0, 5 do
		if table_part[i] ~= nil and #table_part[i] >= 0 then
			if table_part[i][0].heroIdStr ~= curSelctHeroId then
				equipRedPoint:setVisible(true)
				return;
			end	
		end
		equipRedPoint:setVisible(false);
	end
	--如果装备都有,就不提示了
	local equipCount = 0;
	for i = 0, 5 do	
		local equipId = curHeroProp:getHeroEquipByPart(i).mEquipId;
		if equipId == "" then
			equipCount = equipCount + 1;
		end
	end	
	if equipCount == 0 then
		equipRedPoint:setVisible(false)
	end
	
	--一键强化
	local size = curHeroProp:getHeroEquipVecSize();
	for i=0, size-1 do
		local heroEquipSt = curHeroProp:getHeroEquip(i)
		local equipId = heroEquipSt.mEquipId;
		if equipId ~= "" then 
			local itemSt = _G.BagManager():getItemByBagId(equipId);
			local Level = itemSt.forgeLv; -- 等级
			if teamLv > Level then
				if isEnoughMoneyToStrengthen(itemSt) then 
					equipRedPoint:setVisible(true); 
					return
				end
				
			end
		end
		equipRedPoint:setVisible(false)
	end
end

-- 是否够金币去强化
function isEnoughMoneyToStrengthen(_entityProp)

	local entityBasicProp = _entityProp.baseData;
	
	local expData = _G.ExpTable():getExpDataByLv(_entityProp.forgeLv + 1);
    equipCost = expData.equipCost;
	
	local money = _G.UserManager():getMoney()
	_G.print("costCoin : "..equipCost .. "  money:"..money)
	if money >= equipCost then
		return true
	end
	return false
end

function checkRuneRedPoint()
	if curHeroProp == nil then
		runeRedPoint:setVisible(false)
		return
	end
	
	local attrStr = _G.BagManager():getOneRune(curSelctHeroId);
	if attrStr == "0" 	then
		runeRedPoint:setVisible(false)
	else
		runeRedPoint:setVisible(true)
	end
end

function checkCrystalRedPoint()
	if curHeroProp == nil then
		crystalRedPoint:setVisible(false)
		return
	end
	
	crystalRedPoint:setVisible(false)
	
	_G.BagManager():calculateAllItem(_G.ITEM_TYPE_CRYSTAL);
	local size = _G.BagManager():getItemByTypeSize()
	
	--没有纯晶
	if size <= 0 then
		crystalRedPoint:setVisible(false)
		return
	end
	
	
	local equipCrystalSize = curHeroProp:getEquipCrystalSize()
	local equipCrystalTab = {}; --装备纯晶的品阶 类型
	
	--_G.print("equipCrystalSize : "..equipCrystalSize)
	
	for i = 1,equipCrystalSize do
		local heroCrystal_St = curHeroProp:getHeroCrystalByPart(i)
		local crystalBagId = heroCrystal_St.mCrystalShareId
		local itemSt = _G.BagManager():getItemByBagId(crystalBagId)
		local itemBase = itemSt.baseData;--获取物品基础属性
		local crystalLv = itemSt.forgeLv;
		local crystalOrder = itemBase.crystalOrder;
		local crystalType = itemBase.crystalAttributeType;
		
		local itemData = {}
		itemData.order = crystalOrder
		itemData.type = crystalType
		
		_G.table.insert(equipCrystalTab, itemData)
	end
		
	local heroData = curHeroProp:getHeroData();
	local jobIcon = heroData.jobIcon;
	local jobType = 0;
	if jobIcon == 40514 then  --物理
		jobType = 0
	elseif jobIcon == 40513 then --魔法
		jobType = 1
	end
		
	--纯晶信息
	for i=0,size-1 do
		local itemSt = _G.BagManager():getItemByIndex(i);--获取背包列表中的物品信息	
		local itemId = itemSt.bagId;
		local heroIdStr = itemSt.heroIdStr;
		local crystalOrder = itemSt.baseData.crystalOrder;
		local crystalType = itemSt.baseData.crystalAttributeType;
		
		if (heroIdStr == "" or heroIdStr == "-1") then
			--没有装备纯晶 纯晶类型和精灵类型一致
			if equipCrystalSize <= 0 then
				if jobType == crystalType then
					crystalRedPoint:setVisible(true)
					return
				end
			else
				for k,v in _G.pairs(equipCrystalTab) do
					if v.order < crystalOrder and v.type == crystalType then
						crystalRedPoint:setVisible(true)
						return
					end
				end
			end
		end
	end
end

function getFightPower(_controlHero)
	local hasAddfightData
	if mWorldTeamType == _G._WorldTeamType_Attack or mWorldTeamType == _G._WorldTeamTypes_Defend  then
		
		local heroProp = _controlHero:getProperty()
		local heroId = heroProp:getInstanceId();
		local temp_teamIndex = _G.WorldTeamManager():getWorldTeamIndex(heroId,mWorldTeamType)
		--更新当前精灵的战力数据
		if temp_teamIndex ~= -1 then
			_G.WorldTeamManager():updateCurTeamTypeAndIndex(mWorldTeamType,temp_teamIndex)
		end
		hasAddfightData = _controlHero:getFightDataForWorldMacth(true,mWorldTeamType,true)
	else
		hasAddfightData = _controlHero:getFightDataForView(true);	--加装备buff的数据
	end
		
	local power = hasAddfightData.fightPower;	--战斗力
	
	return power
end

--设置龙珠星级
function setBallNum(_num)
	for i = 0, #heroStarTab do
		if i < _num then
			heroStarTab[i]:loadTexture("5005");
		else
			heroStarTab[i]:loadTexture("5006");
		end
	end
end