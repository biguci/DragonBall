
--[[
	不显示英雄加成属性界面有：
	1.背包
	2.英雄图鉴
	3.扭蛋许愿值查看英雄
	4.扭蛋产出英雄（查看）
	5.关卡章节宝箱 获得新英雄

--]]

local propItemLayout = nil;
local ballList = {};
local skillList = {};
local friendsList = {};
local rebirthList = {};

--=========================
local curShowType = "";
local curHeroId = "";
local curHeroProp = nil;
local curHeroBasicProp = nil;
local curHeroStarLv = 1;

local skillDataList = nil;
local rebirthDataList = nil;

local newRoleName = nil;
local richRoleZhuan = nil;
local isOther = false;
local _jsonstr = nil;
local phyAttack = nil;
local hpMax = nil;
local phyArmor = nil;

local magicArmor = nil;
local phyIgnore = nil;
local magicIgnore = nil;
local moveSpeed = nil;
local attackSpeed = nil;
local mpMax = nil;
local critRate = nil;
local tenacity = nil;
local dodgeRate = nil;
local hit = nil;
local suckHp = nil;
local rebound = nil;

local character_txt = nil
local character_desc_layout = nil
local c_attributeDes_txt1 = nil
local c_attributeDes_txt2 = nil
local c_attributeDes_txt3 = nil

local m_crystal_icon_tab = {}
local mAction = nil
local mActions = {}

local mWorldTeamType = _G._WorldTeamType_None  --全国锦标赛阵容
local mWorldTeamTypeStr = ""

function init()
	local thisLayout = this:getLayout();
	
	local layer = _G.UIManager():getUIViewByName("Item_xiangqing2_shuxing"):getLayout():findChildByName("itemLayout");
	propItemLayout = _G.CTypeCast:cast_Layout(layer);
	
	ballList[0] = ball1;
	ballList[1] = ball2;
	ballList[2] = ball3;
	ballList[3] = ball4;
	ballList[4] = ball5;
	ballList[5] = ball6;
	ballList[6] = ball7;
	
	for i = 0, 4 do
		skillList[i] = _G.CTypeCast:findImageView(thisLayout, "skill_"..(i + 1));
	end
	
	for i=0, 2 do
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
	zizhi_txt:setString(_G.TextManager():getText("zizhi"))
	
	newRoleName = _G.RichText:create(roleName);
	local roleZhuan = _G.CTypeCast:findText(thisLayout, "roleZhuan");
	richRoleZhuan = _G.RichText:create(roleZhuan);
	richRoleZhuan:setString("")

	character_txt =  _G.CTypeCast:findText(thisLayout,"character_txt")
	c_attributeDes_txt1 =  _G.CTypeCast:findText(thisLayout,"c_attributeDes_txt1")
	c_attributeDes_txt2 =  _G.CTypeCast:findText(thisLayout,"c_attributeDes_txt2")
	c_attributeDes_txt3 =  _G.CTypeCast:findText(thisLayout,"c_attributeDes_txt3")
	character_desc_layout =  _G.CTypeCast:findLayout(thisLayout,"character_desc_layout")
	character_desc_layout:setVisible(false)
	
	local action = this:getActionTimeline();
	mAction = action:clone();
	for i = 1,3 do
		m_crystal_icon_tab[i] = _G.CTypeCast:findImageView(thisLayout,"crystal_icon"..i)
		mActions[i] = action:clone();
		m_crystal_icon_tab[i]:runAction(mActions[i]);
	end
	
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2, _arg3)

	if _ue == _G.UE_SHOW then
		this:show();
		curShowType = _arg0;
		_G.print("curShowType:"..curShowType)
		_jsonstr = _arg0;
		_G.print("=======_arg0:".._arg0.."    _arg1:".._arg1);
		mWorldTeamType = _G._WorldTeamType_None
		mWorldTeamTypeStr = ""
		if curShowType == "singleHero" then
			curHeroId = _arg1;
			isOther = false;
			
			--全国锦标赛跳转过来
			if _arg2 == "isWorldAttact" then
				mWorldTeamType = _G._WorldTeamType_Attack
				mWorldTeamTypeStr = _arg2
			elseif _arg2 == "isWorldDefend" then
				mWorldTeamType = _G._WorldTeamTypes_Defend
				mWorldTeamTypeStr = _arg2
			else
				mWorldTeamType = _G._WorldTeamType_None
				mWorldTeamTypeStr = ""
			end
		elseif curShowType == "templateHero" then 
			curHeroId = _arg1;
			curHeroStarLv = _arg2;
			isOther = false;
			if _arg3 == 0 then
				richRoleZhuan:setVisible(false)
			else
				richRoleZhuan:setVisible(true)
			end
		else 
			_G.print("this is other player's hero and templateHeroId is " .. _arg1);
			curShowType = "templateHero";
			isOther = true;
			curHeroId = _arg1;
			curHeroStarLv = _arg2;
			
		end
		initData();
	elseif _ue == _G.UE_HIDE then
		this:hide();
		this:removeUserString("notShowProp")
	elseif _ue == _G.UE_RECEIVE_BROADCAST then
		
	end

end

function onLoadJson(_result, _jsonString)

end

function onClick(_sender)
	local name = _sender:getName();
	_G.print("===========name:"..name);
	if name == "btn_back" or name == "btn_empty" then
		this:hide();
		this:removeUserString("notShowProp")
	elseif _G.SuperTools():hasTag(name, "zhuanskill") == true then 
		local index = _G.SuperTools():getNumByWidgetName(name, "_") - 1;
		if rebirthDataList ~= nil and (index < 0 or index > #rebirthDataList) then
			return;
		end
		if curShowType == "templateHero" then --模板
			if isOther == true then 
				_G.UIManager():FireEvent4s(_G.UE_SHOW, rebirthLv_other,rebirthDataList[_G.tonumber(index)],_G.tostring((index+1)*10),"zhuanskill" ,"Tips_jineng");
			else	
				_G.print("is right ==================================1")
				_G.UIManager():FireEvent1s(_G.UE_SHOW, rebirthDataList[_G.tonumber(index)], "Tips_jineng");
			end
		else
			_G.UIManager():FireEvent3s(_G.UE_SHOW, curHeroId, rebirthDataList[_G.tonumber(index)], _G.tostring((index+1)*10), "Tips_jineng");
		end
	elseif _G.SuperTools():hasTag(name, "skill") == true then
		local index = _G.SuperTools():getNumByWidgetName(name, "_") - 1;
--		_G.print("===index:"..index);
		if skillDataList ~= nil and (index < 0 or index > #skillDataList) then
			return;
		end
		if curShowType == "templateHero" then --模板
			if isOther == true then 
				_G.UIManager():FireEvent4s(_G.UE_SHOW, heroStrength_other,skillDataList[_G.tonumber(index)],"","skill", "Tips_jineng");
			else	
				_G.print("is right ==================================2")
				_G.UIManager():FireEvent1s(_G.UE_SHOW, skillDataList[_G.tonumber(index)], "Tips_jineng");
			end
		else
			_G.UIManager():FireEvent2s(_G.UE_SHOW, curHeroId, skillDataList[_G.tonumber(index)], "Tips_jineng");
		end
		elseif "character_layout" == name then
		if character_desc_layout:isVisible() then
			return
		end
		local curStrengtrhenLv = curHeroProp:getStrengthenLv();
		if curStrengtrhenLv < _G.SYS_OPENLV_HERO_CHARACTER or isHasCharacter() == false then
			return
		end
		character_desc_layout:setVisible(true)
	elseif "character_desc_layout" == name then
		character_desc_layout:setVisible(false)
	end
end

function initData()
--	_G.TeamManager():updateCallHeroMap();
--	_G.TeamManager():updatePartnerOfHero();

	if curShowType == "singleHero" then
		curHeroProp = _G.HeroManager():getHeroFromCallMap(curHeroId):getProperty();
		curHeroBasicProp = curHeroProp:getHeroData();
		
		_G.SuperTools():removeAllSpine(roleIcon);
		_G.SuperTools():displaySpine(roleIcon, curHeroBasicProp.cardSpineId, "action0", 0.7);
		
		local curRebirthLv = curHeroProp:getRebirthLv();
		local curStrengtrhenLv = curHeroProp:getStrengthenLv();
		
		local msgStr = "";
		if curRebirthLv > 0 then
			msgStr = msgStr..curRebirthLv.. _G.TextManager():getText("z");
		end
		if curStrengtrhenLv > 0 then
			msgStr = msgStr.."+"..curStrengtrhenLv;
		end
		
		newRoleName:setString(curHeroBasicProp.name);
		richRoleZhuan:setString("#26fef1"..msgStr);
		heroJob:loadTexture(""..curHeroBasicProp.jobIcon);
		roleIntelligence:setString(""..curHeroBasicProp.intelligence);
		setBallNum(curHeroProp:getStar());
	elseif curShowType == "templateHero" then 
		if isOther == true then
			local content = _G.cjson.decode(_jsonstr);
			heroStrength_other = content["heroStrength"]
			local shuxing = content["shuxing"]
			rebirthLv_other = shuxing[1]["rebirthLv"]
		end	
		curHeroProp = _G.HeroManager():getDisplayHero(curHeroId, curHeroStarLv):getProperty();
		curHeroBasicProp = curHeroProp:getHeroData();
		
		_G.SuperTools():removeAllSpine(roleIcon);
		_G.SuperTools():displaySpine(roleIcon, curHeroBasicProp.cardSpineId, "action0", 0.7);
		
		local curRebirthLv = curHeroProp:getRebirthLv();
		local curStrengtrhenLv = curHeroProp:getStrengthenLv();
		
		if isOther == true then
			local msgStr = " ";
			if rebirthLv_other > 0 then
				msgStr = msgStr..rebirthLv_other.. _G.TextManager():getText("z");
			end
			if heroStrength_other > 0 then
				msgStr = msgStr.."+"..heroStrength_other;
			end
			newRoleName:setString(curHeroBasicProp.name);
			richRoleZhuan:setString("#26fef1"..msgStr);
		else	
			newRoleName:setString(curHeroBasicProp.name);
		end	
		heroJob:loadTexture(""..curHeroBasicProp.jobIcon);
		roleIntelligence:setString(""..curHeroBasicProp.intelligence);
		setBallNum(curHeroProp:getStar());
	end
	skillDataList = nil;
	updateSkill();
	updateFriends();
	updatePropList();
	setCharacterMsg()
	
	for i = 1,3 do
		m_crystal_icon_tab[i]:setVisible(false)
	end
	local crystalEquipSize = curHeroProp:getEquipCrystalSize()
	for i = 1,crystalEquipSize do
		if mActions[i]:isPlaying() == false then
			mActions[i]:play("crystal_float", true);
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
	if curShowType == "singleHero" or curShowType == "qitianRewardHero" or curShowType == "templateHero" then
--		propList:removeAllItems();
		local size = curHeroProp:getSkillVecSize();
		_G.print("===size:"..size);
		local count = 0;
		local tempTable = {};
		for i = 0, size - 1 do
			local skillData = curHeroProp:getSkillInfo(i);
			local skill = _G.SkillTable():getItemById(skillData.mSkillId);
			_G.print("==========skill.icon:"..skill.icon);
			if skill.icon > 0 then
				if count <= #skillList then
					skillList[count]:loadTexture(""..skill.icon);
					tempTable[count] = skillData.mSkillId;
					local lockImage = _G.CTypeCast:findImageView(skillList[count], "lock");
					if skillData.mLearnFlag == 0 then
						--_G.SuperTools():batchSetColor(skillList[count], _G.Color3B.GRAY2);
						lockImage:setVisible(true);
					else
						--_G.SuperTools():batchSetColor(skillList[count], _G.Color3B.WHITE);
						lockImage:setVisible(false);
					end
					count = count + 1;
				end
			end
		end
		if isOther == true then 
			local compare = 0;
			for i=0,4 do 
				 local lockImage = _G.CTypeCast:findImageView(skillList[i], "lock");
				 lockImage:setVisible(false);
				 if heroStrength_other < compare then
				 	lockImage:setVisible(true);
				 end	
				 compare = compare+5;
			end

		end	
		if count > 0 then
			skillDataList = tempTable; 
		end
		
		count = 0;
		tempTable = {};
		local rebirthStr = curHeroBasicProp.rebirthBuff;
		_G.Print("===============rebirthStr:"..rebirthStr);
		local rebirthTab = _G.split(rebirthStr,";");
		if isOther == true then 
			 rebirthLv = rebirthLv_other;
		else	
			 rebirthLv = curHeroProp:getRebirthLv();
		end	
		_G.print("rebirthLv = "..rebirthLv);
		for i=1,#rebirthTab do
			local skill = _G.SkillTable():getItemById(_G.tonumber(rebirthTab[i]));
			if skill.icon > 0 then
				rebirthList[i-1]:loadTexture(""..skill.icon);
				tempTable[count] = rebirthTab[i];
				local lockImage = _G.CTypeCast:findImageView(rebirthList[i-1], "lock");
				if (rebirthLv/10) >= i then
					lockImage:setVisible(false);
				else
					lockImage:setVisible(true);
				end
				count = count + 1;
			end
		end
		if count > 0 then
			rebirthDataList = tempTable;
		end

	end
end

function updateFriends()	
	if curShowType == "singleHero" or curShowType == "qitianRewardHero" then
		local partnerPropTable = getPartnerProp(curHeroId);
		if partnerPropTable ~= nil then
			local size = partnerPropTable:getDataSize();
			for i = 0, size - 1 do
				local data = partnerPropTable:getData(i);
				friendsList[i][1]:loadTexture(data.partner.headIcon);
				friendsList[i][0]:loadTexture(_G.getPinjieBackground(1));
				friendsList[i][2]:loadTexture(_G.getPinjieColor(1));
--				friendsList[i][3]:loadTexture(_G.heroBackgroundMap[1]);
				friendsList[i][3]:loadTexture(_G.heroBackgroundMap[data.partner.defaultStar]);
				--判断小伙伴是否存在,不存在蒙灰
				if data.isExist == false then
					_G.SuperTools():batchSetColor(friendsList[i][-1], _G.MyColor3B.GRAY2);
				else
					_G.SuperTools():batchSetColor(friendsList[i][-1], _G.Color3B.WHITE);
					_G.print("===============data.partnerInstanceId:"..data.partnerInstanceId);
					if data.partnerInstanceId ~= nil then
						local heroProp = _G.HeroManager():getHeroFromCallMap(data.partnerInstanceId):getProperty();
						friendsList[i][0]:loadTexture(_G.getPinjieBackground(heroProp:getStar()));
						friendsList[i][2]:loadTexture(_G.getPinjieColor(heroProp:getStar()));
						friendsList[i][3]:loadTexture(_G.heroBackgroundMap[heroProp:getStar()]);
					else

					end
				end
			end
		else
			_G.TeamManager():setPartnerStatus(curHeroId);
			local size = _G.TeamManager():getPartnerSize();
			for i = 0, size - 1 do
				local heroId = _G.TeamManager():getPartnerHeroId(i);
				local data = _G.HeroTable():getItemById(heroId);
				friendsList[i][1]:loadTexture(data.headIcon);
				friendsList[i][0]:loadTexture(_G.getPinjieBackground(1));
				friendsList[i][2]:loadTexture(_G.getPinjieColor(1));
--				friendsList[i][3]:loadTexture(_G.heroBackgroundMap[1]);
				friendsList[i][3]:loadTexture(_G.heroBackgroundMap[data.defaultStar]);
				--判断小伙伴是否存在,不存在蒙灰(这里只蒙灰)
				_G.SuperTools():batchSetColor(friendsList[i][-1], _G.MyColor3B.GRAY2);
			end
		end
	
	elseif curShowType == "templateHero" then 
		if isOther == true then
			local content = _G.cjson.decode(_jsonstr);
			local partnerBuffTab = content["partnerBuff"]
			_G.TeamManager():setPartnerStatus2(curHeroId,false);
			local size = _G.TeamManager():getPartnerSize();
			_G.print("size==============="..size)
			for i = 0, size-1  do 
				local heroId = _G.TeamManager():getPartnerHeroId(i);
				local buffId = _G.TeamManager():getPartnerBuff(i)
				local buffdesc = _G.BufferTable():getItemById(buffId).description;
				local data = _G.HeroTable():getItemById(heroId);
				local defaultStar = data.defaultStar;
				friendsList[i][1]:loadTexture(data.headIcon);
				friendsList[i][0]:loadTexture(_G.getPinjieBackground(1));
				friendsList[i][2]:loadTexture(_G.getPinjieColor(1));
				friendsList[i][3]:loadTexture(_G.heroBackgroundMap[defaultStar])
				_G.SuperTools():batchSetColor(friendsList[i][3], _G.Color3B.WHITE);
				_G.SuperTools():batchSetColor(friendsList[i][-1], _G.Color3B.WHITE);
				--判断小伙伴是否存在,不存在蒙灰(这里只蒙灰)
				--_G.SuperTools():batchSetColor(friendsList[i][1], _G.MyColor3B.GRAY);
					
			end
		    local xhbHero = {};
			local xhbBuff = {};
			local xhbBuffState = {};
			local buffTab = {};
			if partnerBuffTab ~= nil then
				for k,v in _G.pairs(partnerBuffTab) do
					buffTab[k] = v["buff"];
				end
			end
			local partnerDefaultBuff = _G.TeamManager():getHeroTempletePartnerDefaultBuff(curHeroId,8);		
			local defaultBuffTab = _G.split(partnerDefaultBuff,"|");
			for k,v in _G.pairs(defaultBuffTab) do
				local tab = _G.split(v,"_");
				if tab[2] ~= nil then
					xhbBuffState[k] = 0;
					for j,b in _G.pairs(buffTab) do			
						local buffId = b;					
						if tab[2]+0 == buffId+0 then	
							if k < 5 then
								xhbBuffState[k] = 1;
								break;
							else
								local heroData = _G.HeroTable():getItemById(tab[1]+0);
								local srcHeroId = heroData.srcHero;
							
								for m,n in _G.pairs(xhbHero) do 
									
									if n+0 == srcHeroId+0 then
									
										xhbBuff[k-4] = tab[2];
										xhbHero[k-4] = tab[1];
										xhbBuffState[k-4] = 1;	
										break;
									end
								end
							end
						end					
					end
					
					if k < 5 then
						xhbBuff[k] = tab[2];
						xhbHero[k] = tab[1];
					end
				end
			end

			for k=1,#xhbBuff do

				if xhbBuffState[k] == 1 then

					_G.SuperTools():batchSetColor(friendsList[k-1][1], _G.Color3B.WHITE);
				else
					_G.SuperTools():batchSetColor(friendsList[k-1][1], _G.MyColor3B.GRAY);
					
				end
			end

		else	
			_G.TeamManager():setPartnerStatus2(curHeroId);
			local size = _G.TeamManager():getPartnerSize();
			for i = 0, size - 1 do
				local heroId = _G.TeamManager():getPartnerHeroId(i);
				local data = _G.HeroTable():getItemById(heroId);
				friendsList[i][1]:loadTexture(data.headIcon);
				friendsList[i][0]:loadTexture(_G.getPinjieBackground(1));
				friendsList[i][2]:loadTexture(_G.getPinjieColor(1));
	--			friendsList[i][3]:loadTexture(_G.heroBackgroundMap[1]);
				friendsList[i][3]:loadTexture(_G.heroBackgroundMap[data.defaultStar]);
				--判断小伙伴是否存在,不存在蒙灰(这里只蒙灰)
				_G.SuperTools():batchSetColor(friendsList[i][-1], _G.MyColor3B.GRAY2);
			end
		end	
	end
end

function updatePropList()
	--判断是否属于上阵队伍中
	local isBelongToTeam = false;
	if curShowType == "singleHero" then
		if mWorldTeamType == _G._WorldTeamType_None then
			isBelongToTeam = _G.TeamManager():isExistInTeam(curHeroId);
		else
			isBelongToTeam = _G.WorldTeamManager():isExistInWorldTeam(curHeroId,mWorldTeamType)
		end
		_G.print("------> isBelongToTeam:".._G.btoa(isBelongToTeam));
	end
	isBelongToTeam = true;
	
	local xiulianInfoArry = {}
	for i=1,5 do
		local xiulianInfo = _G.TeamManager():getTeamXiulian(i-1);
		xiulianInfoArry[i] = {};
		xiulianInfoArry[i].attackLv = xiulianInfo.attackLv;
		xiulianInfoArry[i].attackExp = xiulianInfo.attackExp;
		xiulianInfoArry[i].hpLv = xiulianInfo.hpLv;
		xiulianInfoArry[i].hpExp = xiulianInfo.hpExp;
		_G.TeamManager():updateXiulian(i-1, 0,0,0,0);
	end

	

	
	local phyAttack2 = 0;
	local hpMax2 = 0;
	local phyArmor2 = 0;
	local magicArmor2 = 0;
	local phyIgnore2 = 0;
	local magicIgnore2 = 0;
	local moveSpeed2 = 0;
	local attackSpeed2 = 0;
	local mpMax2 = 0;
	local critRate2 = 0;
	local tenacity2 = 0;
	local dodgeRate2 = 0;
	local hit2 = 0;
	local suckHp2 = 0;
	local rebound2 = 0;
	
	if curShowType == "singleHero"  or curShowType == "qitianRewardHero" or curShowType == "templateHero" then
		propList:removeAllItems();
		local size = 15;
		local _table = {};
		for i = 0, size - 1 do
			_table[i] = {};
		end
		if isOther == true then
			

			--基础属性
			local curHeroFinalProp2 = nil;
			curHeroFinalProp2 = _G.HeroManager():getDisplayHero(curHeroId, curHeroStarLv):getBasicDataForView();
			
			phyAttack = curHeroFinalProp2.phyAttack;
			hpMax = curHeroFinalProp2.hpMax;
			phyArmor = curHeroFinalProp2.phyArmor;
			
			magicArmor = curHeroFinalProp2.magicArmor;
			phyIgnore = curHeroFinalProp2.phyIgnore;
			magicIgnore = curHeroFinalProp2.magicIgnore;
			moveSpeed = curHeroFinalProp2.moveSpeed;
			attackSpeed = curHeroFinalProp2.attackSpeed;
			mpMax = curHeroFinalProp2.mpMax;
			critRate = curHeroFinalProp2.critRate;
			tenacity = curHeroFinalProp2.tenacity;
			dodgeRate = curHeroFinalProp2.dodgeRate;
			hit = curHeroFinalProp2.hit;
			suckHp = curHeroFinalProp2.suckHp;
			rebound = curHeroFinalProp2.rebound;

			--- 特殊处理一下
			phyAttack = 0
			hpMax = 0
			phyArmor = 0
			
			magicArmor = 0
			phyIgnore = 0
			magicIgnore = 0
			moveSpeed = 0
			attackSpeed = 0
			mpMax = 0
			critRate = 0
			tenacity = 0
			dodgeRate = 0
			hit = 0
			suckHp = 0
			rebound = 0
			---------
			
			--还原修炼等级
			for i=1,5 do
				local attackLv = xiulianInfoArry[i].attackLv;
				local hpLv = xiulianInfoArry[i].hpLv;
				local attackExp = xiulianInfoArry[i].attackExp;
				local hpExp = xiulianInfoArry[i].hpExp;
				_G.TeamManager():updateXiulian(i-1, attackLv,attackExp,hpLv,hpExp);
			end

			_G.print("------->>> _jsonstr");
			_G.print(_jsonstr);
			local content = _G.cjson.decode(_jsonstr);
			local shuxing = content["shuxing"];
			local tpid = content["tpId"]
			local star = content["star"]
			local controlHero = _G.HeroManager():getDisplayHero(tpid,star);
			local noAddfightData = getFightData(controlHero,false)
			
			phyAttack2 = _G.tonumber(shuxing[1]["attack"]);
			_G.print("phyAttack"..phyAttack);
			hpMax2 = _G.tonumber(shuxing[1]["maxHp"]);
			_G.print("hpMax"..hpMax);
			phyArmor2 = _G.tonumber(shuxing[1]["phyarmor"]);
			_G.print("phyArmor"..phyArmor);
			magicArmor2 = _G.tonumber(shuxing[1]["magarmor"]);
			_G.print("magicArmor"..magicArmor);
			phyIgnore2 = _G.tonumber(shuxing[1]["phyignore"]);
			_G.print("phyIgnore"..phyIgnore);
			magicIgnore2 = _G.tonumber(shuxing[1]["magignore"]);
			_G.print("magicIgnore"..magicIgnore);
			moveSpeed2 = _G.tonumber(shuxing[1]["movespeed"]);
			_G.print("moveSpeed"..moveSpeed);
			attackSpeed2 = _G.tonumber(shuxing[1]["attackspeed"]);
			_G.print("attackSpeed"..attackSpeed);

			--能量上限
			mpMax2 = noAddfightData.mpMax;
			_G.print("mpMax"..mpMax);

			critRate2 = _G.tonumber(shuxing[1]["critrate"]);
			_G.print("critRate"..critRate);
			tenacity2 = _G.tonumber(shuxing[1]["tenacity"]);
			_G.print("tenacity"..tenacity);
			dodgeRate2 = _G.tonumber(shuxing[1]["heroScroe"]);
			_G.print("dodgeRate"..dodgeRate);
			hit2 = _G.tonumber(shuxing[1]["hit"]);
			_G.print("hit"..hit);
			 suckHp2 = _G.tonumber(shuxing[1]["suckHp"]);
			_G.print("suckHp"..suckHp);
			 rebound2 = _G.tonumber(shuxing[1]["rebound"]);
			_G.print("rebound"..rebound);
			
		else
			_G.print("------->>> is wrong,fuck");
			
			local curHeroFinalProp2 = nil;	
			if curShowType == "singleHero"  or curShowType == "qitianRewardHero" then 
				curHeroFinalProp2 = getFightBaseData(_G.HeroManager():getHeroFromCallMap(curHeroId));--getFightDataForView2(2);
			elseif(curShowType == "templateHero") then
				curHeroFinalProp2 = _G.HeroManager():getDisplayHero(curHeroId, curHeroStarLv):getBasicDataForView();
			end
			phyAttack2 = curHeroFinalProp2.phyAttack;
			hpMax2 = curHeroFinalProp2.hpMax;
			phyArmor2 = curHeroFinalProp2.phyArmor;
			
			magicArmor2 = curHeroFinalProp2.magicArmor;
			phyIgnore2 = curHeroFinalProp2.phyIgnore;
			magicIgnore2 = curHeroFinalProp2.magicIgnore;
			moveSpeed2 = curHeroFinalProp2.moveSpeed;
			attackSpeed2 = curHeroFinalProp2.attackSpeed;
			mpMax2 = curHeroFinalProp2.mpMax;
			critRate2 = curHeroFinalProp2.critRate;
			tenacity2 = curHeroFinalProp2.tenacity;
			dodgeRate2 = curHeroFinalProp2.dodgeRate;
			hit2 = curHeroFinalProp2.hit;
			suckHp2 = curHeroFinalProp2.suckHp;
			rebound2 = curHeroFinalProp2.rebound;

			for i=1,5 do
				local attackLv = xiulianInfoArry[i].attackLv;
				_G.print("attackLv:" .. i .. ":" .. attackLv);
				local hpLv = xiulianInfoArry[i].hpLv;
				local attackExp = xiulianInfoArry[i].attackExp;
				local hpExp = xiulianInfoArry[i].hpExp;
				_G.TeamManager():updateXiulian(i-1, attackLv,attackExp,hpLv,hpExp);
			end
			local curHeroFinalProp;
			if curShowType == "singleHero"  or curShowType == "qitianRewardHero" then
				curHeroFinalProp = getFightData(_G.HeroManager():getHeroFromCallMap(curHeroId),true);
			elseif curShowType == "templateHero" then 
				curHeroFinalProp = _G.HeroManager():getDisplayHero(curHeroId, curHeroStarLv):getFightDataForView(true);
			end
			 phyAttack = curHeroFinalProp.phyAttack;
			 hpMax = curHeroFinalProp.hpMax;
			 phyArmor = curHeroFinalProp.phyArmor;
			
			 magicArmor = curHeroFinalProp.magicArmor;
			 phyIgnore = curHeroFinalProp.phyIgnore;
			 magicIgnore = curHeroFinalProp.magicIgnore;
			 moveSpeed = curHeroFinalProp.moveSpeed;
			 attackSpeed = curHeroFinalProp.attackSpeed;
			 mpMax = curHeroFinalProp.mpMax;
			 critRate = curHeroFinalProp.critRate;
			 tenacity = curHeroFinalProp.tenacity;
			 dodgeRate = curHeroFinalProp.dodgeRate;
			 hit = curHeroFinalProp.hit;
			 suckHp = curHeroFinalProp.suckHp;
			 rebound = curHeroFinalProp.rebound;
		end
		
		_G.print("------------->phyAttack:"..phyAttack.."   phyAttack2:"..phyAttack2);
		_G.print("------------->hpMax:"..hpMax.."   hpMax2:"..hpMax2);
		_G.print("------------->phyArmor:"..phyArmor.."   phyArmor2:"..phyArmor2);
		_G.print("------------->magicArmor:"..magicArmor.."   magicArmor2:"..magicArmor2);
		_G.print("------------->phyIgnore:"..phyIgnore.."   phyIgnore2:"..phyIgnore2);
		_G.print("------------->magicIgnore:"..magicIgnore.."   magicIgnore2:"..magicIgnore2);
		_G.print("------------->moveSpeed:"..moveSpeed.."   moveSpeed2:"..moveSpeed2);
		_G.print("------------->attackSpeed:"..attackSpeed.."   attackSpeed2:"..attackSpeed2);
		_G.print("------------->mpMax:"..mpMax.."   mpMax2:"..mpMax2);
		_G.print("------------->critRate:"..critRate.."   critRate2:"..critRate2);
		_G.print("------------->tenacity:"..tenacity.."   tenacity2:"..tenacity2);
		_G.print("------------->dodgeRate:"..dodgeRate.."   dodgeRate2:"..dodgeRate2);
		_G.print("------------->hit:"..hit.."   hit2:"..hit2);
		_G.print("------------->suckHp:"..suckHp.."   suckHp2:"..suckHp2);
		_G.print("------------->rebound:"..rebound.."   rebound2:"..rebound2);
		
		--[[
			擦擦擦，老是忘，左边显示卡牌数据，右边加成显示非卡牌数据
			
		--]]
		
		_table[0][0] = _G.TextManager():getText("gongji");--"攻击";
		_table[0][1] = phyAttack2;
		_table[0][2] = phyAttack - phyAttack2;
		_table[0][3] = "5084"
		_table[1][0] = _G.TextManager():getText("shengming");--"生命";
		_table[1][1] = hpMax2;
		_table[1][2] = hpMax - hpMax2;
		_table[1][3] = "5083";
		_table[2][0] = _G.TextManager():getText("wulihujia");--"物理护甲";
		_table[2][1] = phyArmor2;
		_table[2][2] = phyArmor - phyArmor2;
		_table[2][3] = "5082";
		_table[3][0] = _G.TextManager():getText("mofakangxing");--"魔法抗性";
		_table[3][1] = magicArmor2;
		_table[3][2] = magicArmor - magicArmor2;
		_table[3][3] = "5366";
		_table[4][0] = _G.TextManager():getText("wulichuantou");--"物理穿透";
		_table[4][1] = phyIgnore2;
		_table[4][2] = phyIgnore - phyIgnore2;
		_table[4][3] = "5369";
		_table[5][0] = _G.TextManager():getText("mofachuantou");--"魔法穿透";
		_table[5][1] = magicIgnore2;
		_table[5][2] = magicIgnore - magicIgnore2;
		_table[5][3] = "5374";
		_table[6][0] = _G.TextManager():getText("yidongsudu");--"移动速度";
		_table[6][1] = moveSpeed2;
		_table[6][2] = moveSpeed - moveSpeed2;
		_table[6][3] = "5376";
		_table[7][0] = _G.TextManager():getText("gongjisudu");--"攻击速度";
		_table[7][1] = attackSpeed2;
		_table[7][2] = attackSpeed - attackSpeed2;
		_table[7][3] = "5367";
		_table[8][0] = _G.TextManager():getText("nengliangshangxian");--"能量上限";
		_table[8][1] = mpMax2;
		_table[8][2] = mpMax - mpMax2;
		_table[8][3] = "5368";
		_table[9][0] = _G.TextManager():getText("baoji");--"暴击";
		_table[9][1] = critRate2;
		_table[9][2] = critRate - critRate2;
		_table[9][3] = "5371";
		_table[10][0] = _G.TextManager():getText("renxing");--"韧性";
		_table[10][1] = tenacity2;
		_table[10][2] = tenacity - tenacity2;
		_table[10][3] = "5370";
		_table[11][0] = _G.TextManager():getText("shanbi");--"闪避";
		_table[11][1] = dodgeRate2;
		_table[11][2] = dodgeRate - dodgeRate2;
		_table[11][3] = "5370";
		_table[12][0] = _G.TextManager():getText("mingzhong");--"命中";
		_table[12][1] = hit2;
		_table[12][2] = hit - hit2;
		_table[12][3] = "5370";
		_table[13][0] = _G.TextManager():getText("xixue");--"吸血";
		_table[13][1] = suckHp2;
		_table[13][2] = suckHp - suckHp2;
		_table[13][3] = "5370";
		_table[14][0] = _G.TextManager():getText("fantan");--"反弹";
		_table[14][1] = rebound2;
		_table[14][2] = rebound - rebound2;
		_table[14][3] = "5370";
		
		local _table2 = {};
		--过滤值为0
		--临时增加判断值
		local notShowProp = this:getUserString("notShowProp")
		local count = 1;
		for i = 0, #_table do
			
			if _table[i][1] ~= 0 or _table[i][2] ~= 0 then
				if (curShowType == "templateHero" or (curShowType == "singleHero" and isBelongToTeam == false)) and notShowProp == "false" then
					if _table[i][1] == 0 and _table[i][2] ~= 0 then
						--模板模式下,基础值为0,附加值不为0,该属性不显示
					else
						--模板模式下,基础值不为0,附加值不为0,该附加值不显示
						_table2[count] = {};
						_table2[count][0] = _table[i][0];
						_table2[count][1] = _table[i][1];
						_table2[count][2] = _table[i][2];
						_table2[count][3] = _table[i][3];
						if _table[i][1] ~= 0 and _table[i][2] ~= 0 then
							_table2[count][2] = 0;
						end
						count = count + 1;
					end
				else
					_table2[count] = {};
					_table2[count][0] = _table[i][0];
					_table2[count][1] = _table[i][1];
					_table2[count][2] = _table[i][2];
					_table2[count][3] = _table[i][3];
					count = count + 1;
				end
			end
		end

		_G.print("====_table2...."..#_table2)
		for i = 1, #_table2 do
			local row = (i - 1) / 2;--行
			local col = _G.SuperTools():rem(i - 1, 2);--列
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
			propIcon:loadTexture(_table2[i][3]);
			--相关属性需要添加百分号
			local symbol = "+";
			local color = "#2bcc2b";--绿色
			if _table2[i][0] == _G.TextManager():getText("xixue") or _table2[i][0] == _G.TextManager():getText("fantan") or 
			_table2[i][0] == _G.TextManager():getText("baoji") or _table2[i][0] == _G.TextManager():getText("renxing") or 
			_table2[i][0] == _G.TextManager():getText("shanbi") or _table2[i][0] == _G.TextManager():getText("mingzhong") then
				if _table2[i][2] ~= 0 then
					if _table2[i][2] < 0 then
						symbol = "";
						color = "#ff0000";--红色
					end
					local newPropValue = _G.RichText:create(propValue, true);
					newPropValue:setString("".._G.math.ceil(_table2[i][1])..color..symbol.._G.math.ceil(_table2[i][2]));
					newPropValue:setString("".._G.math.ceil(_table2[i][1]).."%"..color..symbol..(_G.string.format("%.2f",_table2[i][2])).."%");
				else
					propValue:setString(_G.math.ceil(_table2[i][1]).."%");
				end
			else
				if _table2[i][2] ~= 0 then
					if _table2[i][2] < 0 then
						symbol = "";
						color = "#ff0000";--红色
					end
					local newPropValue = _G.RichText:create(propValue, true);
					newPropValue:setString("".._G.math.ceil(_table2[i][1])..color..symbol.._G.math.ceil(_table2[i][2]));
				else
					propValue:setString("".._G.math.ceil(_table2[i][1]));
				end
			end
		end
		propList:jumpToTop();
	end
end

function getPartnerProp(_HeroId)
	local partnerPropTable = nil
		
	if mWorldTeamType == _G._WorldTeamType_Attack or mWorldTeamType == _G._WorldTeamTypes_Defend  then
		-- mWorldTeamType,0 这两个参数没用到随便传
		local temp_teamIndex = _G.WorldTeamManager():getWorldTeamIndex(_HeroId,mWorldTeamType)
		--更新当前精灵的战力数据
		if temp_teamIndex ~= -1 then
			_G.WorldTeamManager():updateCurTeamTypeAndIndex(mWorldTeamType,temp_teamIndex)
		end
		partnerPropTable = _G.WorldTeamManager():getPartnerPropByHeroId(_HeroId,mWorldTeamType,0)
	else
		partnerPropTable = _G.TeamManager():getPartnerPropByHeroId(_HeroId);
	end
	return partnerPropTable;
end

function getFightData(_controlHero,_isLoadEquip)
	local hasAddfightData
	if mWorldTeamType == _G._WorldTeamType_Attack or mWorldTeamType == _G._WorldTeamTypes_Defend  then
		local heroProp = _controlHero:getProperty()
		local heroId = heroProp:getInstanceId();
		local temp_teamIndex = _G.WorldTeamManager():getWorldTeamIndex(heroId,mWorldTeamType)
		--更新当前精灵的战力数据
		if temp_teamIndex ~= -1 then
			_G.WorldTeamManager():updateCurTeamTypeAndIndex(mWorldTeamType,temp_teamIndex)
		end
		hasAddfightData = _controlHero:getFightDataForWorldMacth(_isLoadEquip,mWorldTeamType,true)
	else
		hasAddfightData = _controlHero:getFightDataForView(_isLoadEquip);
	end
		
	return hasAddfightData
end

function getFightBaseData(_controlHero)
	local hasAddfightData
	if mWorldTeamType == _G._WorldTeamType_Attack or mWorldTeamType == _G._WorldTeamTypes_Defend  then
		hasAddfightData = _controlHero:getBasicDataWorldMacth(mWorldTeamType,true)
	else
		hasAddfightData = _controlHero:getBasicDataForView();
	end
		
	return hasAddfightData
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
		
		character_txt:setText(text1..character_data.name.. " Lv"..character_lv)
		c_attributeDes_txt1:setText(text2..character_data.name.. "Lv"..character_lv.."("..character_data.qualityDes..")")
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