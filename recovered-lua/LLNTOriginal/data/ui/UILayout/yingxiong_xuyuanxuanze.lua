
local heroItemLayout = nil;
local propItemLayout = nil;
local ballList = {};
local skillList = {};
local rebirthList = {};
local friendsList = {};

--===========================
local curHeroTId = 0;
local curHeroProp = nil;
local curHeroBasicProp = nil;

local skillDataList = nil;
local wishingList = nil;

function init()
	local thisLayout = this:getLayout();
	
	propList = _G.CTypeCast:findListView(thisLayout, "propList");
	roleIcon = _G.CTypeCast:findImageView(thisLayout, "roleIcon");
	heroJob = _G.CTypeCast:findImageView(thisLayout, "heroJob");
	roleName = _G.CTypeCast:findText(thisLayout, "roleName");
	wishingProcess = _G.CTypeCast:findLoadingBar(thisLayout, "wishingProcess");
	wishingText = _G.CTypeCast:findText(thisLayout, "wishingText");
	roleIntelligence = _G.CTypeCast:findTextBMFont(thisLayout, "roleIntelligence");
	btn_back = _G.CTypeCast:findButton(thisLayout, "btn_back");
	heroList = _G.CTypeCast:findListView(thisLayout, "heroList");
	xyxz_txt = _G.CTypeCast:findText(thisLayout, "xyxz_txt");
	
	local layer = _G.UIManager():getUIViewByName("Item_xuyuan_yingxiong"):getLayout():findChildByName("itemLayout");
	heroItemLayout = _G.CTypeCast:cast_Layout(layer);
	
	local layer = _G.UIManager():getUIViewByName("Item_xiangqing2_shuxing"):getLayout():findChildByName("itemLayout");
	propItemLayout = _G.CTypeCast:cast_Layout(layer);
	
	for i = 0, 6 do
		ballList[i] = _G.CTypeCast:findImageView(thisLayout, "ball"..(i + 1));
	end
	
	for i = 0, 4 do
		skillList[i] = _G.CTypeCast:findImageView(thisLayout, "skill_"..(i + 1));
	end
	
	for i = 0, 1 do
		rebirthList[i] = _G.CTypeCast:findImageView(thisLayout, "zhuanskill_"..(i + 1));
	end
	
	for i = 0, 3 do
		friendsList[i] = {};
		friendsList[i][-1] = _G.CTypeCast:findLayout(thisLayout, "friend"..(i + 1));
		friendsList[i][0] = _G.CTypeCast:findImageView(thisLayout, "fBg"..(i + 1));
		friendsList[i][1] = _G.CTypeCast:findImageView(thisLayout, "fIcon"..(i + 1));
		friendsList[i][2] = _G.CTypeCast:findImageView(thisLayout, "fBorder"..(i + 1));
		friendsList[i][3] = _G.CTypeCast:findImageView(thisLayout, "fCBg"..(i + 1));
	end

	zizhi_txt = _G.CTypeCast:findText(thisLayout, "zizhi_txt");
	zizhi_txt:setString(_G.TextManager():getText("zizhi"));
	xyxz_txt:setString(_G.TextManager():getText("xyxz_tips"))

end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)

	if _ue == _G.UE_SHOW then
		this:show();
		initData();
		
	elseif _ue == _G.UE_HIDE then
		this:hide();
		_G.SuperTools():removeAllSpine(roleIcon);
	elseif _ue == _G.UE_RECEIVE_BROADCAST then
		
	end

end

function onLoadJson(_result, _jsonString)

end

function onClick(_sender)
	local name = _sender:getName();
	_G.print("===========name:"..name);
	if name == "btn_back" then
		this:hide();
		_G.SuperTools():removeAllSpine(roleIcon);
		local srcUIName = this:getUserString("SrcUIName", true);
		if srcUIName ~= nil and srcUIName ~= "" then	-- man khac dung lam BO CHON TUONG (vd nha may dung hop)
			_G.UIManager():FireEvent2s(_G.UE_UPDATE, "chooseHero", ""..curHeroTId, srcUIName);
			return
		end
		_G.ConfigManager():setLastWishingHeroTId(curHeroTId);
		--刷新一下
		_G.UIManager():FireEvent1s(_G.UE_UPDATE, "changeWishingHeroTId", "bianqiang_niudan");
		
	elseif _G.SuperTools():hasTag(name, "zhuanskill") == true then 
		local index = _G.SuperTools():getNumByWidgetName(name, "_") - 1;
		local id = rebirthList[index]:getUserString("skillId");
		_G.UIManager():FireEvent1s(_G.UE_SHOW, _G.tonumber(id), "Tips_jineng");
	elseif _G.SuperTools():hasTag(name, "skill") == true then
		local index = _G.SuperTools():getNumByWidgetName(name, "_") - 1;
		local id = skillList[index]:getUserString("skillId");
		_G.UIManager():FireEvent1s(_G.UE_SHOW, _G.tonumber(id), "Tips_jineng");
	end

end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	--_sender 对应list , _touchSender 对应点中的控件 
	local name = _sender:getName();
	_G.print("======_lastIndex:".._lastIndex.."   _curIndex:".._curIndex);
	if name == "heroList" then
		curHeroTId = wishingList[_curIndex + 1][0];
		updateHero();
		local lastItem = _sender:getItem(_lastIndex);
		if lastItem ~= nil then
			local memberSelectBox = _G.CTypeCast:findImageView(lastItem, "memberSelectBox");
			local selected = _G.CTypeCast:findImageView(lastItem, "selected");
			memberSelectBox:setVisible(false);
			selected:setVisible(false);
		end
		local curItem = _sender:getItem(_curIndex);
		if curItem ~= nil then
			local memberSelectBox = _G.CTypeCast:findImageView(curItem, "memberSelectBox");
			local selected = _G.CTypeCast:findImageView(curItem, "selected");
			memberSelectBox:setVisible(true);
			selected:setVisible(true);
		end
	end
	
end

function initData()
	wishingList = {};
	local size = _G.tonumber(this:getUserString("wishingListSize", true));
	for i = 1, size do
		wishingList[i] = {};
		local itemData = this:getUserString("wishingList_"..i, true);	--true 取完就干掉
		wishingList[i][0] = _G.SuperTools():splitString(itemData, ";", 0);
		wishingList[i][1] = _G.SuperTools():splitString(itemData, ";", 1);
		wishingList[i][2] = _G.SuperTools():splitString(itemData, ";", 2);
	end
	
	curHeroTId = wishingList[1][0];
	local value = _G.ConfigManager():getLastWishingHeroTId();
	local index = 0;
	for i = 1, #wishingList do
		if _G.tonumber(wishingList[i][0]) == value then
			curHeroTId = wishingList[i][0];
			index = i - 1;
		end
	end
	
	updateHeroList(index);
	updateHero();
	local src = this:getUserString("SrcUIName");	-- xem (khong lay) de biet dang lam BO CHON hay man uoc nguyen
	local asPicker = (src ~= nil and src ~= "");
	wishingProcess:setVisible(asPicker == false);
	wishingText:setVisible(asPicker == false);
	xyxz_txt:setVisible(asPicker == false);
end

function updateHero()
	
	curHeroBasicProp = _G.HeroTable():getItemById(curHeroTId);
	if curHeroBasicProp == nil then return end
	
	curHeroProp = _G.HeroManager():getDisplayHero(curHeroTId, curHeroBasicProp.defaultStar):getProperty();
	
	_G.SuperTools():removeAllSpine(roleIcon);
	_G.SuperTools():displaySpine(roleIcon, curHeroBasicProp.cardSpineId, "action0", 0.7);
	
	roleName:setString(curHeroBasicProp.name);
	heroJob:loadTexture(""..curHeroBasicProp.jobIcon);
	setBallNum(curHeroBasicProp.defaultStar);
	roleIntelligence:setString(""..curHeroBasicProp.intelligence);
	
	for i = 1, #wishingList do
		if wishingList[i][0] == curHeroTId then
			wishingProcess:setPercent(wishingList[i][1] / wishingList[i][2] * 100);
			wishingText:setString(wishingList[i][1].."/"..wishingList[i][2]);
		end
	end
	
	updateSkill();
	updateFriends();
	updatePropList();
end

function updateHeroList(_index)

	if _index == nil then _index = 0 end
	if _index > #wishingList or _index < 0 then _index = 0 end
	
	heroList:removeAllItems();
	for i = 0, #wishingList - 1 do
		local needItem = heroItemLayout:clone();
		heroList:pushBackCustomItem(needItem);
		
		local memberSelectBox = _G.CTypeCast:findImageView(needItem, "memberSelectBox");
		local selected = _G.CTypeCast:findImageView(needItem, "selected");
		local memberBg = _G.CTypeCast:findImageView(needItem, "memberBg");
		local memberIcon = _G.CTypeCast:findImageView(needItem, "memberIcon");
		local memberBorder = _G.CTypeCast:findImageView(needItem, "memberBorder");
		memberSelectBox:setVisible(false);
		selected:setVisible(false);
		
		local id = wishingList[i + 1][0];
		heroBasicProp = _G.HeroTable():getItemById(id);

		memberBg:loadTexture("".._G.itemBackgroundMap[heroBasicProp.defaultStar]);
		memberIcon:loadTexture(""..heroBasicProp.photoId);
		memberBorder:loadTexture("".._G.itemKuangMap[heroBasicProp.defaultStar]);
		
		if i == _index then
			memberSelectBox:setVisible(true);
			selected:setVisible(true);
			heroList:setLastSelectedIndex(i);
		else	
			memberSelectBox:setVisible(false);
			selected:setVisible(false);
		end
		needItem:setVisible(true);
	end
	heroList:jumpToTop();
	
end

--设置龙珠星级
function setBallNum(_num)
	for i = 0, #ballList do
		if i < _num then
			ballList[i]:loadTexture("5005");
		else
			ballList[i]:loadTexture("5006");
		end
	end
end


function updateSkill()
	local size = curHeroProp:getSkillVecSize();

	local count = 0;
	for i = 0, size - 1 do
		local skillData = curHeroProp:getSkillInfo(i);
		local skill = _G.SkillTable():getItemById(skillData.mSkillId);

		if skill.icon > 0 then
			if count <= #skillList then
				skillList[count]:loadTexture(""..skill.icon);
				skillList[count]:setUserString("skillId", skillData.mSkillId);
				count = count + 1;
			end
		end
	end
	
	local rebirthStr = curHeroBasicProp.rebirthBuff;
	local rebirthTab = _G.split(rebirthStr,";");
	
	local rebirthLv = curHeroProp:getRebirthLv();
	for i = 1,#rebirthTab do
		if rebirthList[i - 1] == nil then break end	-- chi co 2 o zhuanskill, tuong nhieu buff hon se nil
		local skill = _G.SkillTable():getItemById(_G.tonumber(rebirthTab[i]));
		if skill.icon > 0 then
			rebirthList[i - 1]:loadTexture(""..skill.icon);
			rebirthList[i - 1]:setUserString("skillId", _G.tonumber(rebirthTab[i]));
		end
	end
end

function updateFriends()	
	_G.TeamManager():setPartnerStatus2(curHeroTId);
	local size = _G.TeamManager():getPartnerSize();
	for i = 0, size - 1 do
		if friendsList[i] == nil then break end	-- chi co 4 o friend
		local heroId = _G.TeamManager():getPartnerHeroId(i);
		local data = _G.HeroTable():getItemById(heroId);
		friendsList[i][1]:loadTexture(data.headIcon);
		friendsList[i][0]:loadTexture(_G.getPinjieBackground(1));
		friendsList[i][2]:loadTexture(_G.getPinjieColor(1));
--		friendsList[i][3]:loadTexture(_G.heroBackgroundMap[1]);
		friendsList[i][3]:loadTexture(_G.heroBackgroundMap[data.defaultStar]);
		--判断小伙伴是否存在,不存在蒙灰(这里只蒙灰)
		--_G.SuperTools():batchSetColor(friendsList[i][1], _G.MyColor3B.GRAY);
	end
end

function updatePropList()
	
		propList:removeAllItems();
		local size = 15;
		local _table = {};
		for i = 0, size - 1 do
			_table[i] = {};
		end
		
		local curHeroFinalProp = _G.HeroManager():getDisplayHero(curHeroTId, curHeroBasicProp.defaultStar):getFightDataForView(true);
		
		local phyAttack = curHeroFinalProp.phyAttack;
		local hpMax = curHeroFinalProp.hpMax;
		local phyArmor = curHeroFinalProp.phyArmor;
		
		local magicArmor = curHeroFinalProp.magicArmor;
		local phyIgnore = curHeroFinalProp.phyIgnore;
		local magicIgnore = curHeroFinalProp.magicIgnore;
		local moveSpeed = curHeroFinalProp.moveSpeed;
		local attackSpeed = curHeroFinalProp.attackSpeed;
		local mpMax = curHeroFinalProp.mpMax;
		local critRate = curHeroFinalProp.critRate;
		local tenacity = curHeroFinalProp.tenacity;
		local dodgeRate = curHeroFinalProp.dodgeRate;
		local hit = curHeroFinalProp.hit;
		local suckHp = curHeroFinalProp.suckHp;
		local rebound = curHeroFinalProp.rebound;
		
		_table[0][0] = _G.TextManager():getText("gongji");--"攻击";
		_table[0][1] = phyAttack;
		_table[0][2] = "5084"
		_table[1][0] = _G.TextManager():getText("shengming");--"生命";
		_table[1][1] = hpMax;
		_table[1][2] = "5083";
		_table[2][0] = _G.TextManager():getText("wulihujia");--"物理护甲";
		_table[2][1] = phyArmor;
		_table[2][2] = "5082";
		_table[3][0] = _G.TextManager():getText("mofakangxing");--"魔法抗性";
		_table[3][1] = magicArmor;
		_table[3][2] = "5366";
		_table[4][0] = _G.TextManager():getText("wulichuantou");--"物理穿透";
		_table[4][1] = phyIgnore;
		_table[4][2] = "5369";
		_table[5][0] = _G.TextManager():getText("mofachuantou");--"魔法穿透";
		_table[5][1] = magicIgnore;
		_table[5][2] = "5374";
		_table[6][0] = _G.TextManager():getText("yidongsudu");--"移动速度";
		_table[6][1] = moveSpeed;
		_table[6][2] = "5376";
		_table[7][0] = _G.TextManager():getText("gongjisudu");--"攻击速度";
		_table[7][1] = attackSpeed;
		_table[7][2] = "5367";
		_table[8][0] = _G.TextManager():getText("nengliangshangxian");--"能量上限";
		_table[8][1] = mpMax;
		_table[8][2] = "5368";
		_table[9][0] = _G.TextManager():getText("baoji");--"暴击";
		_table[9][1] = critRate;
		_table[9][2] = "5371";
		_table[10][0] = _G.TextManager():getText("renxing");--"韧性";
		_table[10][1] = tenacity;
		_table[10][2] = "5370";
		_table[11][0] = _G.TextManager():getText("shanbi");--"闪避";
		_table[11][1] = dodgeRate;
		_table[11][2] = "5372";
		_table[12][0] = _G.TextManager():getText("mingzhong");--"命中";
		_table[12][1] = hit;
		_table[12][2] = "5377";
		_table[13][0] = _G.TextManager():getText("xixue");--"吸血";
		_table[13][1] = suckHp;
		_table[13][2] = "5375";
		_table[14][0] = _G.TextManager():getText("fantan");--"反弹";
		_table[14][1] = rebound;
		_table[14][2] = "5373";
		
		local _table2 = {};
		--过滤值为0
		local count = 0;
		for i = 0, #_table do
			if _table[i][1] ~= 0 then
				_table2[count] = {};
				_table2[count][0] = _table[i][0];
				_table2[count][1] = _table[i][1];
				_table2[count][2] = _table[i][2];
				count = count + 1;
			end
		end
		
		for i = 0, #_table2 do
			local row = i / 2;--行
			local col = _G.SuperTools():rem(i, 2);--列
			local needItem = nil;
			if col == 0 then
				local newLayout = _G.SuperTools():buildArrangeLayout(propItemLayout, 2, 5);
				propList:pushBackCustomItem(newLayout);
				needItem = newLayout:getChildByName("0");
			else
				needItem = propList:getItem(row):getChildByName(""..col);
			end
			needItem:setVisible(true);
			--propIcon propName propValue
			local propIcon = _G.CTypeCast:findImageView(needItem, "propIcon");
			local propName = _G.CTypeCast:findText(needItem, "propName");
			local propValue = _G.CTypeCast:findText(needItem, "propValue");
			propName:setString(_table2[i][0]);
			propIcon:loadTexture(_table2[i][2]);
			if _table2[i][0] == "吸血" or _table2[i][0] == "吸血" then
				propValue:setString(_table2[i][1].."%");
			else
				propValue:setString("".._G.math.floor(_table2[i][1]));
			end
		end
		propList:jumpToTop();
end