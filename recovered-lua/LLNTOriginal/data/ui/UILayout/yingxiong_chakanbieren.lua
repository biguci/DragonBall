local json = nil;
local index = 0;
local userLv = 0
local actor
local ballList = {};

local equip_panel = {};

local teamItemEntryList = {};
local friendsList = {};
local memberSelectBoxList = {};
local equipmentEntryList = {};
local partnerBuffTab = {};
local heroId;
local starLv;
local roleName = nil;
local newRoleName = nil;
local heroTable;
local mSuitEffectTab = {};
local curHeroProp = nil;
local skillList = {};
local heroStrength = nil;
local skillDataList = nil;
local openType = 0;

function init()
	local thisLayout = this:getLayout();

	ballList[1] = _G.CTypeCast:findImageView(thisLayout, "ball1");
	ballList[2] = _G.CTypeCast:findImageView(thisLayout, "ball2");
	ballList[3] = _G.CTypeCast:findImageView(thisLayout, "ball3");
	ballList[4] = _G.CTypeCast:findImageView(thisLayout, "ball4");
	ballList[5] = _G.CTypeCast:findImageView(thisLayout, "ball5");
	ballList[6] = _G.CTypeCast:findImageView(thisLayout, "ball6");
	ballList[7] = _G.CTypeCast:findImageView(thisLayout, "ball7");
	btn_lookDetail = _G.CTypeCast:findButton(thisLayout, "btn_lookDetail");	
	btn_back = _G.CTypeCast:findButton(thisLayout, "btn_back");	
	tibu_txt = _G.CTypeCast:findImageView(thisLayout, "tibu_txt");	
	hero_jobIcon = _G.CTypeCast:findImageView(thisLayout, "hero_jobIcon");	
	roleLv = _G.CTypeCast:findText(thisLayout, "roleLv");
	roleName = _G.CTypeCast:findText(thisLayout, "roleName");
	roleIcon = _G.CTypeCast:findImageView(thisLayout, "roleIcon");	
	roleFight = _G.CTypeCast:findTextBMFont(thisLayout, "roleFight");	
	roleIntelligence = _G.CTypeCast:findTextBMFont(thisLayout, "roleIntelligence");	
	memberSelectBox_1 = _G.CTypeCast:findImageView(thisLayout, "memberSelectBox_1");	
	memberSelectBox_2 = _G.CTypeCast:findImageView(thisLayout, "memberSelectBox_2");	
	memberSelectBox_3 = _G.CTypeCast:findImageView(thisLayout, "memberSelectBox_3");	
	memberSelectBox_4 = _G.CTypeCast:findImageView(thisLayout, "memberSelectBox_4");	
	memberSelectBox_5 = _G.CTypeCast:findImageView(thisLayout, "memberSelectBox_5");	
	look_detail_txt = _G.CTypeCast:findText(thisLayout, "look_detail_txt");

	for i = 1, 4 do
		friendsList[i] = {};
		friendsList[i][0] = thisLayout:findChildByName("friendItem"..i);
		friendsList[i][1] = _G.CTypeCast:findText(thisLayout, "fName"..i);
		friendsList[i][2] = _G.CTypeCast:findImageView(thisLayout, "fIcon"..i);
		friendsList[i][3] = _G.CTypeCast:findText(thisLayout, "fProp"..i);
		friendsList[i][4] = _G.CTypeCast:findImageView(thisLayout, "fCBg"..i);
		--friendItemList[i] = _G.CTypeCast:findLayout(thisLayout, "friendItem"..(i + 1));
	end

	for i = 1, 5 do
		--teamItemEmptyIconList[i] = {};
		--teamItemEmptyIconList[i][0] = _G.CTypeCast:findButton(thisLayout, "btn_member_"..(i + 1));
		--teamItemEmptyIconList[i][1] = _G.CTypeCast:findImageView(thisLayout, "memberEmpty_"..(i + 1));
		
		memberSelectBoxList[i] = _G.CTypeCast:findImageView(thisLayout, "memberSelectBox_"..i);
		
		teamItemEntryList[i] = {};
		--teamItemEntryList[i][-1] = _G.CTypeCast:findImageView(thisLayout, "btn_member_entry_"..(i + 1));
		teamItemEntryList[i][0] = _G.CTypeCast:findImageView(thisLayout, "memberBg_"..i);
		teamItemEntryList[i][1] = _G.CTypeCast:findImageView(thisLayout, "memberIcon_"..i);
		teamItemEntryList[i][2] = _G.CTypeCast:findImageView(thisLayout, "memberBorder_"..i);
		teamItemEntryList[i][3] = _G.CTypeCast:findTextBMFont(thisLayout, "memberLv_"..i);
		teamItemEntryList[i][4] = _G.CTypeCast:findLayout(thisLayout, "member_panel"..i);
	end

	for i = 1, 6 do
		
		equipmentEntryList[i] = {};
		equipmentEntryList[i][0] = _G.CTypeCast:findLayout(thisLayout, "equip_panel"..i);
		equipmentEntryList[i][1] = _G.CTypeCast:findText(thisLayout, "equip_strenghLv"..i);
		equipmentEntryList[i][2] = _G.CTypeCast:findImageView(thisLayout, "itemIcon_"..i);
		equipmentEntryList[i][3] = _G.CTypeCast:findTextBMFont(thisLayout, "itemLv_"..i);
		equipmentEntryList[i][4] = _G.CTypeCast:findImageView(thisLayout, "strengthenLvBg"..i);
		equipmentEntryList[i][5] = _G.CTypeCast:findImageView(thisLayout, "itemBorder_"..i);
		equipmentEntryList[i][6] = _G.CTypeCast:findImageView(thisLayout, "itemBg_"..i);
	end


	for i = 0, 4 do
		skillList[i] = _G.CTypeCast:findImageView(thisLayout, "skill_"..(i + 1));
	end

	zizhi_txt = _G.CTypeCast:findText(thisLayout, "zizhi_txt");
	power_txt = _G.CTypeCast:findText(thisLayout, "power_txt");
	skill_txt = _G.CTypeCast:findText(thisLayout, "skill_txt");

	zizhi_txt:setString(_G.TextManager():getText("zizhi"))
	power_txt:setString(_G.TextManager():getText("power"))
	skill_txt:setString(_G.TextManager():getText("skill"))

	mSuitEffectTab[0] = "40013"
	mSuitEffectTab[1] = "40021"
	mSuitEffectTab[2] = "40022"
	mSuitEffectTab[3] = "40022"

	newRoleName = _G.RichText:create(roleName);

	look_detail_txt:setString(_G.TextManager():getText("look_detail"))
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)
	-- _G.print("=======json====="..json)
	-- _G.print("=======index====="..index)
	-- _G.print("=======userLv====="..userLv)
	if _ue == _G.UE_SHOW then  --晓峰用的
		json = _arg0;
		index = _arg1;
		userLv = _arg2;  --没用到就删了哦~  @jt
		this:show();
		onLoadJson(0,json) 
	elseif _ue == _G.UE_HIDE then
		this:hide();
	elseif _ue == _G.UE_SHOW2 then  --队伍信息->英雄信息  @杰涛 
		if(_arg0 == nil or _arg1 == nil or _arg2 == nil) then return end
		local id = _arg0;
		local openType = _arg1;
		index  = _arg2;
		_G.print("=======id====="..id);  --武道会中的uuid， 竞技场中的rank  sbk   据点id+“#”+uuid
		_G.print("=======index====="..index);
		_G.print("=======openType====="..openType);  --0 武道会  1 竞技场  2 沙巴克（跨服）
		_G.sendC2SCmd("uiInfo:openPlayerTeamDetail:" .. openType .. ":" .. id);
	end
end

function memberSelectBox_cancel()
	for i=1,5 do 
		memberSelectBoxList[i]:setVisible(false);
	end	
end	

function onLoadJson(_result, _jsonString)
	_G.print("_jsonString:" .. _jsonString);
	local content = _G.cjson.decode(_jsonString);
    actor = content["actor"]
	if content.position then
		index = content.position;
	end
    if(actor == "" and openType == 2) then  --查看玩家信息时，据点易手，数据获取失败
    	_G.UIManager(_G.UE_HIDE, "tanchu_yingxiongbang");
    	_G.UIManager(_G.UE_HIDE, "tanchu_hongchoujun_judian");
    	_G.UIManager(_G.UE_UPDATE, "fuben_hongchoujunyaosai");
    	if(this:isShow()) then this:hide() end
    	return
    end
    memberSelectBox_cancel()
	memberSelectBoxList[index]:setVisible(true)
	tibu_txt:setVisible(true)
    if #actor < 5 then 
    	tibu_txt:setVisible(false)
    end	
   
    for i= #actor +1,5 do 
    	teamItemEntryList[i][4]:setVisible(false);
    end	

    for k,v in _G.pairs(actor) do 
    	local heroId = v["tpId"]
    	local starLv = v["star"]
    	local lv = v["lv"]
    	local herodata = _G.HeroTable():getItemById(heroId)
    	local photoId = herodata.photoId;
    	local kuangIcon = _G.getPinjieColor(starLv);
  	 	local bgIcon = _G.getPinjieBackground(starLv);
  	 	teamItemEntryList[k][4]:setVisible(true);
  	 	teamItemEntryList[k][3]:setString("LV"..lv)
  	 	teamItemEntryList[k][1]:loadTexture(photoId)
  	 	teamItemEntryList[k][0]:loadTexture(bgIcon)
  	 	teamItemEntryList[k][2]:loadTexture(kuangIcon)
    end	
    hero_info_deal(index)
end

function hero_info_deal(_index)
	heroTable = actor[_index]
	heroId = heroTable["tpId"]
	local heroLv = heroTable["lv"]
	starLv = heroTable["star"]
	heroStrength = heroTable["heroStrength"]
	local heroFight = heroTable["heroScroe"]
    partnerBuffTab = heroTable["partnerBuff"]
    local shuxing = heroTable["shuxing"]
    local rebirthLv = shuxing[1]["rebirthLv"]
    _G.print("rebirthLv"..rebirthLv)
	local herodata = _G.HeroTable():getItemById(heroId)
	local heroName = herodata.name;
	local jobIcon = herodata.jobIcon;
	local animationId = herodata.cardSpineId;
	local intelligence = herodata.intelligence;
	roleIntelligence:setString(intelligence);

	curHeroProp = _G.HeroManager():getDisplayHero(heroId, starLv):getProperty();
	 updateSkill();
	local equip = heroTable["equip"]
	 for i= 1,6 do
    	equipmentEntryList[i][1]:setVisible(true)
		equipmentEntryList[i][2]:setVisible(true)
		equipmentEntryList[i][3]:setVisible(true)
		equipmentEntryList[i][4]:setVisible(true)
		equipmentEntryList[i][5]:loadTexture("5260")
		equipmentEntryList[i][6]:loadTexture("5253")
    end	
	_G.print("equiplong..........."..#equip)
	for i= 1,6 do
    	equipmentEntryList[i][1]:setVisible(false)
		equipmentEntryList[i][2]:setVisible(false)
		equipmentEntryList[i][3]:setVisible(false)
		equipmentEntryList[i][4]:setVisible(false)
    end	
    _G.SuperTools():removeUIEffect("yingxiong_chakanbieren");
    local tmpSuitTab = {}
	for k,v in _G.pairs(equip) do
		equipmentEntryList[k][0]:setVisible(true)
		local equipId = v["equipId"]
		--_G.print("equipId..........."..equipId)
		local equipIcon = _G.ItemTable():getItemById(equipId).photoId;
		local equipPart = _G.ItemTable():getItemById(equipId).part;

		local starLv = _G.ItemTable():getItemById(equipId).startLv;
		local kuangIcon = _G.getPinjieColor(starLv);
 	 	local bgIcon = _G.getPinjieBackground(starLv);
		local equipLv = v["forge"]
		local equipstrenghLv = v["strength"]
		local suitId = _G.ItemTable():getItemById(equipId).suitId;
		--_G.print("suitId============================="..suitId)
		if suitId > 0 then
			local suitEquips = tmpSuitTab[suitId]
			if suitEquips ~= nil then -- 存在

				local equipsInfo = {}
				equipsInfo[1] = equipPart+1 -- 索引
				equipsInfo[2] = equipId -- id
				_G.table.insert(suitEquips, equipsInfo)
				tmpSuitTab[suitId] = suitEquips

			else
				suitEquips = {}

				local equipsInfo = {}
				equipsInfo[1] = equipPart+1 -- 索引
				equipsInfo[2] = equipId -- id

				_G.table.insert(suitEquips, equipsInfo)
				tmpSuitTab[suitId] = suitEquips
			end
		end
		equipmentEntryList[equipPart+1][1]:setVisible(true)
		equipmentEntryList[equipPart+1][2]:setVisible(true)
		equipmentEntryList[equipPart+1][3]:setVisible(true)
		equipmentEntryList[equipPart+1][4]:setVisible(true)
		if equipstrenghLv <=0 then 
			equipmentEntryList[equipPart+1][4]:setVisible(false)
			equipmentEntryList[equipPart+1][1]:setVisible(false);
		elseif (equipstrenghLv >0) and (equipstrenghLv <10) then
			equipmentEntryList[equipPart+1][1]:setString("+"..equipstrenghLv);
		elseif (equipstrenghLv >=10) then
			equipmentEntryList[equipPart+1][1]:setString(_G.TextManager():getText("perfect"));
		end	
		equipmentEntryList[equipPart+1][2]:loadTexture(equipIcon)
		equipmentEntryList[equipPart+1][3]:setString("LV"..equipLv)
		equipmentEntryList[equipPart+1][5]:loadTexture(kuangIcon)
		equipmentEntryList[equipPart+1][6]:loadTexture(bgIcon)
	end

	-- 套装特效处理
	local suitIndex = 0
	for k,v in _G.pairs(tmpSuitTab) do
		
		if _G.table.maxn(v) >= 2 then -- 2件以上就需要显示特效
			for a,b in _G.pairs(v) do
				local index = b[1]
				
				--displayEffect(equipBtn[index], mSuitEffectTab[suitIndex])
	
				_G.SuperTools():playUiEffectNode(mSuitEffectTab[suitIndex],equipmentEntryList[index][2],"yingxiong_chakanbieren");				
			end
			suitIndex = suitIndex + 1
		end
	end

    local equipsize = #equip;
    
	updateFriends(heroId)
    _G.SuperTools():removeAllSpine(roleIcon);
	_G.SuperTools():displaySpine(roleIcon, ""..animationId);   --播spine
	setBallNum(starLv)
	roleFight:setString(heroFight)
	hero_jobIcon:loadTexture(jobIcon)
	local msgStr = " ";
	if rebirthLv > 0 then
		msgStr = msgStr..rebirthLv.. _G.TextManager():getText("z");
	end
	if heroStrength > 0 then
		msgStr = msgStr.."+"..heroStrength;
	end
	newRoleName:setString(heroName.."#26fef1"..msgStr);
	
	roleLv:setString("Lv."..heroLv)
end	


--设置龙珠星级
function setBallNum(_num)
	for i = 1, #ballList do
		if i <= _num then
			ballList[i]:loadTexture("5005");
		else
			ballList[i]:loadTexture("5006");
		end
	end
end

function updateSkill()
--		propList:removeAllItems();
		local size = curHeroProp:getSkillVecSize();
		_G.print("===size:"..size);
		local count = 0;
		local tempTable = {};
		for i = 0, size - 1 do
			local skillData = curHeroProp:getSkillInfo(i);
			local skill = _G.SkillTable():getItemById(skillData.mSkillId);
			--_G.print("==========skill.icon:"..skill.icon);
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
		
			local compare = 0;
			for i=0,4 do 
				 local lockImage = _G.CTypeCast:findImageView(skillList[i], "lock");
				 lockImage:setVisible(false);
				 if heroStrength < compare then
				 	lockImage:setVisible(true);
				 end	
				 compare = compare+5;
			end

		
		if count > 0 then
			skillDataList = tempTable; 
		end

		this:show();
end

function updateFriends(curHeroId)
		
    _G.TeamManager():setPartnerStatus2(curHeroId,false);
	local size = _G.TeamManager():getPartnerSize();
	_G.print("size==============="..size)
	for i = 1, size  do 
		local heroId = _G.TeamManager():getPartnerHeroId(i-1);
		local buffId = _G.TeamManager():getPartnerBuff(i-1)
		local buffdesc = _G.BufferTable():getItemById(buffId).description;
		local data = _G.HeroTable():getItemById(heroId);
		local defaultStar = data.defaultStar;
		friendsList[i][2]:loadTexture(data.headIcon);
		friendsList[i][1]:setText(data.name);
		friendsList[i][3]:setText(buffdesc);
		friendsList[i][4]:loadTexture(_G.heroBackgroundMap[defaultStar])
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

			_G.SuperTools():batchSetColor(friendsList[k][2], _G.Color3B.WHITE);
		else

			_G.SuperTools():batchSetColor(friendsList[k][2], _G.MyColor3B.GRAY);
			
		end
	end
end


function onClick(_sender)
	local name = _sender:getName();
	if name == "btn_back" then 
		_G.SuperTools():removeAllSpine(roleIcon);
		this:close();
	elseif name == "btn_member_entry_1" then 		
		memberSelectBox_cancel()
		memberSelectBox_1:setVisible(true)
		hero_info_deal(1)
	elseif name == "btn_member_entry_2" then 
		
		memberSelectBox_cancel()
		memberSelectBox_2:setVisible(true)
		hero_info_deal(2)
	elseif name == "btn_member_entry_3" then 
		
		memberSelectBox_cancel()
		memberSelectBox_3:setVisible(true)
		hero_info_deal(3)
	elseif name == "btn_member_entry_4" then 
	
		memberSelectBox_cancel()
		memberSelectBox_4:setVisible(true)
		hero_info_deal(4)
	elseif name == "btn_member_entry_5" then 
	
		memberSelectBox_cancel()
		memberSelectBox_5:setVisible(true)
		hero_info_deal(5)					
	elseif name == "btn_lookDetail" then 
		_G.UIManager():getUIViewByName("yingxiong_xiangqing2"):setUserString("notShowProp", "false");
		_G.UIManager():FireEvent1s2f(_G.UE_SHOW,_G.cjson.encode(heroTable), heroId, starLv,"yingxiong_xiangqing2");

	elseif _G.SuperTools():hasTag(name, "skill") == true then  
		local index = _G.SuperTools():getNumByWidgetName(name, "_") - 1;
		--local skillId = skillList[index]:getUserString("skillId");
		--_G.UIManager():FireEvent2s(_G.UE_SHOW, curHeroId, _G.tonumber(skillId), "Tips_jineng");
		_G.UIManager():FireEvent4s(_G.UE_SHOW, heroStrength,skillDataList[_G.tonumber(index)],"","skill", "Tips_jineng");
	end	

end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	--_sender 对应list , _touchSender 对应点中的控件 

end