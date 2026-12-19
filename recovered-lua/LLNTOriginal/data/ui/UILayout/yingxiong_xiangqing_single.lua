

local ballList = {};
local teamItemEmptyIconList = {};
local teamItemEntryList = {};
local friendsList = {};
local equipmentEmptyIconList = {};
local equipmentEntryList = {};
local memberSelectBoxList = {};
local friendItemList = {};
local skillList = {};
local mSuitEffectTab = {};
local lastSeatIndex = -1;
local curSeatIndex = -1;
local lastHeroId = "";
local curHeroId = "";
local curHeroProp = nil;
local curHeroBasicProp = nil;
local mHeadRedPoint = {};
local btn_back;

local newRoleName = nil;

local red_flag = 0;
local red_flag_zjm = 0;

local showFightCount = 0;	--判断是否需要show战斗力的tips
local equipmentUpdateCount = 0;--一键装备刷新优化

local isFromYZWDH = false  --是否从宇宙武道会跳转过来

local m_crystal_icon_tab = {}
local mAction = nil
local mActions = {}

local character_txt = nil
local character_desc_layout = nil
local c_attributeDes_txt1 = nil
local c_attributeDes_txt2 = nil
local c_attributeDes_txt3 = nil

local m_crystal_icon_tab = {}
local mAction = nil
local mActions = {}
local isSingleHero = false

local isSingleHero = true
local mWorldTeamType = _G._WorldTeamType_None  --全国锦标赛阵容
local mWorldTeamTypeStr = ""
local rolezhuanjie = nil

function init()
	local thisLayout = this:getLayout();

	for i = 0, 6 do
		ballList[i] = _G.CTypeCast:findImageView(thisLayout, "ball"..(i + 1));
	end
	
--	fName1 fIcon1 fProp1 friendItem1
	for i = 0, 3 do
		friendsList[i] = {};
		friendsList[i][0] = thisLayout:findChildByName("friendItem"..(i + 1));
		friendsList[i][1] = _G.CTypeCast:findText(thisLayout, "fName"..(i + 1));
		friendsList[i][2] = _G.CTypeCast:findImageView(thisLayout, "fIcon"..(i + 1));
		friendsList[i][3] = _G.CTypeCast:findText(thisLayout, "fProp"..(i + 1));
		friendsList[i][4] = _G.CTypeCast:findImageView(thisLayout, "fCBg"..(i + 1));
		
		friendItemList[i] = _G.CTypeCast:findLayout(thisLayout, "friendItem"..(i + 1));
	end
	
	for i = 0, 4 do
		teamItemEmptyIconList[i] = {};
		teamItemEmptyIconList[i][0] = _G.CTypeCast:findButton(thisLayout, "btn_member_"..(i + 1));
		teamItemEmptyIconList[i][1] = _G.CTypeCast:findImageView(thisLayout, "memberEmpty_"..(i + 1));
		
		memberSelectBoxList[i] = _G.CTypeCast:findImageView(thisLayout, "memberSelectBox_"..(i + 1));
		
		teamItemEntryList[i] = {};
		teamItemEntryList[i][-1] = _G.CTypeCast:findButton(thisLayout, "btn_member_entry_"..(i + 1));
		teamItemEntryList[i][0] = _G.CTypeCast:findImageView(thisLayout, "memberBg_"..(i + 1));
		teamItemEntryList[i][1] = _G.CTypeCast:findImageView(thisLayout, "memberIcon_"..(i + 1));
		teamItemEntryList[i][2] = _G.CTypeCast:findImageView(thisLayout, "memberBorder_"..(i + 1));
		teamItemEntryList[i][3] = _G.CTypeCast:findTextBMFont(thisLayout, "memberLv_"..(i + 1));
		
		local pos = teamItemEntryList[i][-1]:getPosition();
		teamItemEntryList[i][-1]:setUserString("originalX", pos.x);
		teamItemEntryList[i][-1]:setUserString("originalY", pos.y);
	end
	
	for i = 0, 5 do
		equipmentEmptyIconList[i] = _G.CTypeCast:findButton(thisLayout, "btn_item_"..(i + 1));
		
		equipmentEntryList[i] = {};
		equipmentEntryList[i][-1] = _G.CTypeCast:findButton(thisLayout, "btn_item_entry_"..(i + 1));
		equipmentEntryList[i][0] = _G.CTypeCast:findImageView(thisLayout, "itemBg_"..(i + 1));
		equipmentEntryList[i][1] = _G.CTypeCast:findImageView(thisLayout, "itemIcon_"..(i + 1));
		equipmentEntryList[i][2] = _G.CTypeCast:findImageView(thisLayout, "itemBorder_"..(i + 1));
		equipmentEntryList[i][3] = _G.CTypeCast:findTextBMFont(thisLayout, "itemLv_"..(i + 1));
		equipmentEntryList[i][4] = _G.CTypeCast:findImageView(thisLayout, "strengthenLvBg_"..(i + 1));
		equipmentEntryList[i][5] = _G.CTypeCast:findText(thisLayout, "strengthenLv_"..(i + 1));
	end
	
	mSuitEffectTab[0] = "40013"
	mSuitEffectTab[1] = "40021"
	mSuitEffectTab[2] = "40022"
	mSuitEffectTab[3] = "40022"

	roleName = _G.CTypeCast:findText(thisLayout, "roleName");
	newRoleName = _G.RichText:create(roleName);

	mHeadRedPoint[0] = _G.CTypeCast:findImageView(thisLayout, "hero_redPoint_1");
	mHeadRedPoint[1] = _G.CTypeCast:findImageView(thisLayout, "hero_redPoint_2");
	mHeadRedPoint[2] = _G.CTypeCast:findImageView(thisLayout, "hero_redPoint_3");
	mHeadRedPoint[3] = _G.CTypeCast:findImageView(thisLayout, "hero_redPoint_4");
	mHeadRedPoint[4] = _G.CTypeCast:findImageView(thisLayout, "hero_redPoint_5");
	mHeadRedPoint[5] = _G.CTypeCast:findImageView(thisLayout, "btn_upgradeLv_redpoint");			--升级红点
	mHeadRedPoint[6] = _G.CTypeCast:findImageView(thisLayout, "btn_upgradestart_redpoint");		--升阶红点
	mHeadRedPoint[7] = _G.CTypeCast:findImageView(thisLayout, "btn_autoEquip_redpoint");			--一键装备红点
	mHeadRedPoint[8] = _G.CTypeCast:findImageView(thisLayout, "btn_autoStrengthen_redpoint");		--一键强化红点

	for i=0,#mHeadRedPoint do 
		mHeadRedPoint[i]:setVisible(false);
	end
	
	for i = 0, 4 do
		skillList[i] = _G.CTypeCast:findImageView(thisLayout, "btn_skill_"..(i + 1));
	end
	
	btn_replace = _G.CTypeCast:findButton(thisLayout, "btn_replace");

	zihzi_txt = _G.CTypeCast:findText(thisLayout, "zihzi_txt");
	power_txt = _G.CTypeCast:findText(thisLayout, "power_txt");
	skill_txt = _G.CTypeCast:findText(thisLayout, "skill_txt");

	zihzi_txt:setString(_G.TextManager():getText("zizhi"))
	power_txt:setString(_G.TextManager():getText("power"))
	skill_txt:setString(_G.TextManager():getText("skill"))
	
	local pos = btn_replace:getPosition();
	btn_replace:setUserString("originalX", pos.x);
	btn_replace:setUserString("originalY", pos.y);
	
	btn_member_entry = _G.CTypeCast:findButton(thisLayout, "btn_member_entry");
	btn_member_entry:setVisible(false);

	btn_back = _G.CTypeCast:findButton(thisLayout, "btn_back");

	look_detail_txt = _G.CTypeCast:findText(thisLayout, "look_detail_txt");
	look_detail_txt:setString(_G.TextManager():getText("look_detail"))
	rolezhuanjie = _G.CTypeCast:findText(thisLayout,"rolezhuanjie")
	RoleZhuanJie = _G.RichText:create(rolezhuanjie);
	
	--local Text_47 = _G.CTypeCast:findText(thisLayout, "Text_47");
	--Text_47:setString(_G.TextManager():getText("guanqiabtn_team_txt"));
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

function onLuaEvent(_ue, _arg0, _arg1, _arg2)

	if _ue == _G.UE_SHOW then
		_G.SuperTools():setDelayTimeForBtn(btn_back, 0.5);
		checkNewGuildDetail();--强撸节点
		this:show();
		
		if _arg0 ~= nil and _arg0 == "yzwdh" then
			isFromYZWDH = true
		else
			isFromYZWDH = false
		end
		
		if _arg0 ~= nil and _arg0 == "single_hero" then --单个精灵设置  --来自精灵界面
			curHeroId = _arg1
			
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
			
		else
			mWorldTeamType = _G._WorldTeamType_None
			mWorldTeamTypeStr = ""
		end
		
		initData();
	elseif _ue == _G.UE_HIDE then
		this:hide();
		_G.SuperTools():removeAllSpine(roleIcon);
		
	elseif _ue == _G.UE_UPDATE then
		_G.SuperTools():setDelayTimeForBtn(btn_back, 0.5);
		if _arg0 ~= nil then _G.print("======= UE_UPDATE _arg0:".._arg0);end
		
		if _arg0 == 11 then		--脱装备
			_G.print("========11===equipmentUpdateCount:"..equipmentUpdateCount);
			if equipmentUpdateCount <= 0 then
			
				if isSingleHero then
					_G.UIManager():FireEvent1s(_G.UE_UPDATE,"unDress","zhujiemian_hero")
				end
				
				updateCurHero(curSeatIndex);
				return;
			else
				equipmentUpdateCount = equipmentUpdateCount - 1;
				return;
			end
		elseif _arg0 == 12 then	--穿装备
			_G.print("========12===equipmentUpdateCount:"..equipmentUpdateCount);
			if equipmentUpdateCount <= 0 then
				if isSingleHero then
					_G.UIManager():FireEvent1s(_G.UE_UPDATE,"unDress","zhujiemian_hero")
				end
				updateCurHero(curSeatIndex);
				return;
			else
				equipmentUpdateCount = equipmentUpdateCount - 1;
				return;
			end
		end
		if _arg0 == "newMember" or _arg0 == "replaceMember" then
			curSeatIndex = _G.tonumber(_arg1);
			updateCurHero(curSeatIndex);
			updateTeamMember();
			
			if isSingleHero then
				_G.UIManager():FireEvent1s(_G.UE_UPDATE,"teamChange","zhujiemian_hero")
			end
			return;
		elseif _arg0 == "Team_Change" then
			_G.print("========Team_Change=====flag:".._arg1);--_arg1 == 0 操作失败
			if _arg1 == 0 then
				_G.MsgBox():addConfirmAgain2("", _G.TextManager():getText("operateTeamFailed"), "", "");
				_G.TeamManager():restoreTeam();
				initData();
				return;
			end	
			_G.TeamManager():updatePartnerOfHero();
		elseif _arg0 == "heroEquipForge" then 
			updateCurHero(curSeatIndex);
			if isSingleHero then
				_G.UIManager():FireEvent1s(_G.UE_UPDATE,"heroEquipForge","zhujiemian_hero")
			end
			return;
		elseif _arg0 == "updateCurHeroLv" then 
			updateCurHero(curSeatIndex);
			return;
		elseif _arg0 == "updateCurHeroStrengthen" then 	
			updateCurHero(curSeatIndex);
			if isSingleHero then
				_G.UIManager():FireEvent1s(_G.UE_UPDATE,"updateCurHeroStrengthen","zhujiemian_hero")
			end
			return;
		elseif _arg0 == "bianqiang_xiaohuoban" then 	
			curSeatIndex = _G.tonumber(_arg1);
			updateCurHero(curSeatIndex);
			updateTeamMember();
			if isSingleHero then
				_G.UIManager():FireEvent1s(_G.UE_UPDATE,"bianqiang_xiaohuoban","zhujiemian_hero")
			end
			return;
		elseif _arg0 == "changeTeamMember" then
			initData(_arg1);
		elseif _arg0 == "characterChange" then
		updateCurHero(curSeatIndex);
			setCharacterMsg()
			_G.UIManager():FireEvent(_G.UE_UPDATE,"tanchukuang_character")
		elseif _arg0 == "crystal_equip_change" then
			updateCurHero(curSeatIndex)
		end
		
	elseif _ue == _G.UE_RECEIVE_BROADCAST then

	elseif _ue == _G.UE_REAPOINT_UPDATE then
		if (this:isShow() == false) then 
			_G.print("=========updateCallHeroMap begin red point");
			--_G.TeamManager():updateCallHeroMap();
			--_G.TeamManager():updatePartnerOfHero();
			--_G.TeamManager():setCallMapType(_G._CMType_ChangeTeam);
			_G.print("=========updateCallHeroMap end red point");
			updateTeamMember();
			
			if red_flag_zjm > 0 then
				_G.UIManager():FireEvent2f(_G.UE_REAPOINT_UPDATE, 14, 1, "main"); 
				_G.UIManager():FireEvent1f(_G.UE_REAPOINT_UPDATE,  1, "guanqia_page");
			else
				_G.UIManager():FireEvent2f(_G.UE_REAPOINT_UPDATE, 14, 0, "main");
				_G.UIManager():FireEvent1f(_G.UE_REAPOINT_UPDATE,  0, "guanqia_page");
			end
		end
	end

end

function onLoadJson(_result, _jsonString)

end

function onClick(_sender)
	local name = _sender:getName();
	_G.print("=============name:"..name);
	if name == "btn_back" then
		this:hide();
		local srcUIName = this:getUserString("SrcUIName", true);
		_G.print("srcUIName:" .. srcUIName);
		if(srcUIName ~= nil) then
			if(srcUIName == "huodong_qitiankuanghuan") then
				_G.UIManager():FireEvent(_G.UE_UPDATE_DATA, srcUIName);  --update,qitian记录点击的日和组
			else
				_G.UIManager():FireEvent(_G.UE_SHOW, srcUIName);  --战斗结束将所有ui关闭，所以这里用show，不是update
			end
		end

		if red_flag_zjm > 0 then
			_G.UIManager():FireEvent2f(_G.UE_REAPOINT_UPDATE, 14, 1, "main");
			_G.UIManager():FireEvent1f(_G.UE_REAPOINT_UPDATE,  1, "guanqia_page");
		else
			_G.UIManager():FireEvent2f(_G.UE_REAPOINT_UPDATE, 14, 0, "main");
			_G.UIManager():FireEvent1f(_G.UE_REAPOINT_UPDATE,  0, "guanqia_page");
		end

		_G.SuperTools():removeAllSpine(roleIcon);
	elseif name == "btn_lookDetail" then
		_G.UIManager():FireEvent3s(_G.UE_SHOW, "singleHero",curHeroId,mWorldTeamTypeStr, "yingxiong_xiangqing2");
	elseif name == "btn_replace" then	
		_G.UIManager():getUIViewByName("tanchu_shangzhenxuanze_yxhb"):setUserString("SrcUIName", this:getName());
		if isFromYZWDH then
			_G.UIManager():FireEvent3s(_G.UE_SHOW, "replaceMember", ""..curSeatIndex, "yzwdh", "tanchu_shangzhenxuanze_yxhb");
			return
		end
		_G.UIManager():FireEvent2s(_G.UE_SHOW, "replaceMember", ""..curSeatIndex, "tanchu_shangzhenxuanze_yxhb");
	elseif name == "btn_upgradeLv" then		
		_G.UIManager():FireEvent1s(_G.UE_SHOW, curHeroId, "tanchu_shengji_jingyan");
	elseif name == "btn_upgradeClass" then	
		if curHeroProp:getStrengthenLv() < _G.MAX_HERO_STRENGTHENLV then -- 小于最大等级才打开升阶界面
			_G.UIManager():getUIViewByName("yingxiong_shengjie"):setUserString("SrcUIName", this:getName());
			_G.UIManager():FireEvent1s(_G.UE_SHOW, curHeroId, "yingxiong_shengjie");
		else
			_G.MsgBox():addConfirmAgain2("", _G.TextManager():getText("Tips_maxLevel"), "", "");
		end
	elseif name == "btn_autoEquip" then	
		autoEquip();
	elseif name == "btn_autoStrengthen" then	
		autoStrengthen();
	elseif name == "btn_lookMyFriends" then
		local teamLv = _G.UserManager():getLevel();
		if teamLv < _G.SYS_OPENLV_PARTNER then
			--未达到开放等级
			_G.MsgBox():addConfirmAgain2("", _G.TextManager():getText2("Tips", _G.SYS_OPENLV_PARTNER..""), "", "");
			return;
		end
		
		_G.UIManager():getUIViewByName("bianqiang_xiaohuoban"):setUserString("SrcUIName", this:getName());
		_G.UIManager():FireEvent1f(_G.UE_SHOW, curSeatIndex,"bianqiang_xiaohuoban");
	end
	
	--btn_item_1 btn_item_2 btn_item_3 btn_item_4 btn_item_5 btn_item_6
	if _G.SuperTools():hasTag(name, "btn_item") == true or _G.SuperTools():hasTag(name, "btn_item_entry") == true then  
		local index = _G.SuperTools():getNumByWidgetName(name, "_") - 1;
--		_G.print("=============index:"..index);
		--跳去装备 0 1  2 3  4 5
		_G.UIManager():FireEvent1f2s(_G.UE_SHOW, _G.OPEN_BAG_TYPE.HERO_SELECT_EQUIP, curHeroId, index, "beibao");
	elseif _G.SuperTools():hasTag(name, "btn_skill") == true then  
		local index = _G.SuperTools():getNumByWidgetName(name, "_") - 1;
		local skillId = skillList[index]:getUserString("skillId");
		_G.UIManager():FireEvent2s(_G.UE_SHOW, curHeroId, _G.tonumber(skillId), "Tips_jineng");
--[[		
	elseif _G.SuperTools():hasTag(name, "btn_member") == true or _G.SuperTools():hasTag(name, "btn_member_entry") == true then
		local index = _G.SuperTools():getNumByWidgetName(name, "_") - 1;
		_G.print("=============index:"..index);
		if index < _G.TeamManager():getMemberNum() then
			--该位置有人,点击无效
			curSeatIndex = index;
			updateCurHero(curSeatIndex);
			return;
		end
		--判断是否解锁
		local teamLv = _G.UserManager():getLevel();
		if teamLv < _G.TeamSeatUnlockLvMap[index] then
			local str = _G.TeamSeatUnlockLvMap[index].."";
			_G.MsgBox():addConfirmAgain2("", _G.TextManager():getText2("Tips", str), "", "");
			return;
		end
		_G.UIManager():getUIViewByName("tanchu_shangzhenxuanze_yxhb"):setUserString("SrcUIName", this:getName());
		_G.UIManager():FireEvent2s(_G.UE_SHOW, "newMember", ""..index, "tanchu_shangzhenxuanze_yxhb");
--]]	
	elseif "character_layout" == name then
		if character_desc_layout:isVisible() then
			return
		end
		local curStrengtrhenLv = curHeroProp:getStrengthenLv();
		if curStrengtrhenLv < _G.SYS_OPENLV_HERO_CHARACTER or isHasCharacter() == false then
			return
		end
		character_desc_layout:setVisible(true)
		--不自动消失
		--_G.MyTimer():registerAgent("hideCharacterDes", "hideCharacterDes", this:getName(), 1.5, 1, false); 
	elseif "character_change" == name then
		_G.UIManager():FireEvent1s(_G.UE_SHOW, curHeroId, "tanchukuang_character");
	elseif "character_desc_layout" == name then
		character_desc_layout:setVisible(false)

	end
end

function onTouch(_sender, _type)
	local name = _sender:getName();
--	_G.print("=============name:"..name);
	--0 begin  1 move  2 end  3 cancel
	local ret = manegerMoveBtn(_sender, _type, 0,0,0,0);
	if ret == 1 then
		if _G.SuperTools():hasTag(name, "btn_member") == true or _G.SuperTools():hasTag(name, "btn_member_entry") == true then
			local index = _G.SuperTools():getNumByWidgetName(name, "_") - 1;
			_G.print("=============index:"..index);
			if index < _G.TeamManager():getMemberNum() then
				--该位置有人,点击无效
				curSeatIndex = index;
				updateCurHero(curSeatIndex);
				return;
			end
			--判断是否解锁
			local teamLv = _G.UserManager():getLevel();
			if teamLv < _G.TeamSeatUnlockLvMap[index] then
				local str = _G.TeamSeatUnlockLvMap[index].."";
				_G.MsgBox():addConfirmAgain2("", _G.TextManager():getText2("Tips", str), "", "");
				return;
			end
			_G.UIManager():getUIViewByName("tanchu_shangzhenxuanze_yxhb"):setUserString("SrcUIName", this:getName());
			if isFromYZWDH then
				_G.UIManager():FireEvent3s(_G.UE_SHOW, "newMember", ""..index, "yzwdh", "tanchu_shangzhenxuanze_yxhb");
				return
			end
			_G.UIManager():FireEvent2s(_G.UE_SHOW, "newMember", ""..index, "tanchu_shangzhenxuanze_yxhb");
		end
	end
end

function initData(_seatIndex)
	if isSingleHero == false then
	checkUpgradeClass();

	_G.print("=========updateCallHeroMap begin");
	_G.TeamManager():updateCallHeroMap();
	_G.TeamManager():updatePartnerOfHero();
	_G.TeamManager():setCallMapType(_G._CMType_ChangeTeam);
	_G.print("=========updateCallHeroMap end");
	if checkTeamStatus() == false then
		return;
	end
	lastSeatIndex = -1;
	curSeatIndex = 0;
	if _seatIndex ~= nil then
		curSeatIndex = _seatIndex;
	end
	lastHeroId = "";
	curHeroId = "";
	updateCurHero(curSeatIndex);
	else
		lastSeatIndex = 1;
		curSeatIndex = 1;
		updateCurHero(curSeatIndex);
	end
end

--设置当前选择角色
function setCurHero(_index)
	if isSingleHero then
		curHeroProp = _G.HeroManager():getHeroFromCallMap(curHeroId):getProperty();
		curHeroBasicProp = curHeroProp:getHeroData();
		return true
	end
	local heroId =  _G.TeamManager():getHeroIdByIndex(_index);
	if heroId == "" then
		return false;
	end
	
	for i = 0, #memberSelectBoxList do
		if i ~= _index then
			memberSelectBoxList[i]:setVisible(false);
		else
			memberSelectBoxList[i]:setVisible(true);
		end
	end
	
	lastHeroId = curHeroId;
	if curHeroId ~= heroId then
		curHeroId = heroId;
		curHeroProp = _G.HeroManager():getHeroFromCallMap(curHeroId):getProperty();
		curHeroBasicProp = curHeroProp:getHeroData();
	end
	
	return true;
end

--刷新当前角色信息
function updateCurHero(_curSeatIndex)
	if setCurHero(_curSeatIndex) == false then
		return false;
	end

	if isSingleHero == false then
	updateTeamMember();  --右边的头像要单独刷新
	end
	redPoint_check(curHeroId); --刷新信息同时刷新下红点
	_G.print("curHeroId.."..curHeroId)
	--_G.SuperTools():removeUIEffect("yingxiong_xiangqing");
	local fightPower = getFightPower(_G.HeroManager():getHeroFromCallMap(curHeroId));
	if lastSeatIndex == _curSeatIndex then
		if lastHeroId == curHeroId then
			local lastStr = roleFight:getStringValue();
			if lastStr ~= (""..fightPower) then
				local ret = _G.tonumber(fightPower) - _G.tonumber(lastStr);
				if ret > 0 then
					_G.SuperTools():createGradientTips(roleFight, "+"..ret, 180, 180);
				elseif ret < 0 then
					_G.SuperTools():createGradientTips(roleFight, ""..ret, 180, 180);
				end
			end
		end
	end
	roleFight:setString(fightPower);
	
	if lastHeroId ~= curHeroId or isSingleHero then
		_G.SuperTools():removeAllSpine(roleIcon);
		_G.SuperTools():displaySpine(roleIcon, curHeroBasicProp.cardSpineId);
		
		setBallNum(curHeroProp:getStar());
		roleJob:loadTexture(""..curHeroBasicProp.jobIcon);
	end
	
	local curRebirthLv = curHeroProp:getRebirthLv();
	local curStrengtrhenLv = curHeroProp:getStrengthenLv();
	
	local msgStr = " ";
	if curRebirthLv > 0 then
		msgStr = msgStr..curRebirthLv.. _G.TextManager():getText("z");
	end
	if curStrengtrhenLv > 0 then
		msgStr = msgStr.."+"..curStrengtrhenLv;
	end
	
	newRoleName:setString(curHeroBasicProp.name);
	RoleZhuanJie:setString("#26fef1"..msgStr)
	roleLv:setString("LV "..curHeroProp:getLevel());
	roleIntelligence:setString(""..curHeroBasicProp.intelligence);
	
	updateFriends();
	updateEquipment();
	updateSkill();
	lastSeatIndex = _curSeatIndex;
	setCharacterMsg()
	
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
	return true;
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

--刷新队伍伙伴头像
function updateTeamMember()
	--TeamSeatUnlockLvMap 开放等级
	red_flag_zjm = 0
	local teamLv = _G.UserManager():getLevel();
	local num = _G.TeamManager():getMemberNum();
	local size = _G.TeamManager():getTeamCapacity();
	if isShow() == true then
		for i = 0, #teamItemEmptyIconList do
			if teamLv >= _G.TeamSeatUnlockLvMap[i] then
				--已开放
				if i < num then
					local heroId = _G.TeamManager():getHeroIdByIndex(i);
					if heroId ~= "" then
						local heroProp = _G.HeroManager():getHeroFromCallMap(heroId):getProperty();
						local heroBasicProp = heroProp:getHeroData();
						--空图标隐藏
						teamItemEmptyIconList[i][0]:setVisible(false);
						teamItemEmptyIconList[i][0]:setTouchEnabled(false);
						--英雄实体图标显现
						teamItemEntryList[i][-1]:setVisible(true);
						teamItemEntryList[i][1]:loadTexture(""..heroBasicProp.photoId);
						teamItemEntryList[i][0]:loadTexture("".._G.itemBackgroundMap[heroProp:getStar()]);
						teamItemEntryList[i][2]:loadTexture("".._G.itemKuangMap[heroProp:getStar()]);
						teamItemEntryList[i][3]:setString("LV "..heroProp:getLevel());
						
						redPoint_check(heroId);
						if red_flag > 0 then  
							if isShow() then mHeadRedPoint[i]:setVisible(true); end
							red_flag_zjm = red_flag_zjm + 1;
						else 
							if isShow() then mHeadRedPoint[i]:setVisible(false); end
						end
					end
				else
					--为空
					--空图标显现
					teamItemEmptyIconList[i][0]:setVisible(true);
					teamItemEmptyIconList[i][0]:setTouchEnabled(true);
					--英雄实体图标隐藏
					teamItemEntryList[i][-1]:setVisible(false);
					if isShow() then mHeadRedPoint[i]:setVisible(true); end
					red_flag_zjm = red_flag_zjm + 1;
				end
				teamItemEmptyIconList[i][1]:loadTexture("5073");
			else
				--未开放	图标id 5072
				--空图标显现
				teamItemEmptyIconList[i][0]:setVisible(true);
				teamItemEmptyIconList[i][0]:setTouchEnabled(true);
				teamItemEmptyIconList[i][1]:loadTexture("5072");
				--英雄实体图标隐藏
				teamItemEntryList[i][-1]:setVisible(false);
				if isShow() then mHeadRedPoint[i]:setVisible(false); end
			end
		end
	else
		for i = 0, size - 1 do
			if i < num then
				local heroId = _G.TeamManager():getHeroIdByIndex(i);
				if heroId ~= "" then
					redPoint_check(heroId);
					if red_flag > 0 then  
						red_flag_zjm = red_flag_zjm + 1
					end
				end	
			else
				if(teamLv >= _G.TeamSeatUnlockLvMap[i]) then
					red_flag_zjm = red_flag_zjm + 1;
				end
			end
		end
	end
end

--刷新羁绊
function updateFriends()

	if isSingleHero then
	
		btn_lookMyFriends:setVisible(false)
		_G.TeamManager():setPartnerStatus(curHeroId);
		local size = _G.TeamManager():getPartnerSize();
		for i = 0, size - 1 do
			local heroId = _G.TeamManager():getPartnerHeroId(i);
			local data = _G.HeroTable():getItemById(heroId);
			friendsList[i][0]:setVisible(true);
			friendsList[i][1]:setString(data.name);
			friendsList[i][2]:loadTexture(data.headIcon);
			friendsList[i][3]:setString("");
			friendsList[i][4]:loadTexture(_G.heroBackgroundMap[data.defaultStar]);
			_G.SuperTools():batchSetColor(friendsList[i][4], _G.MyColor3B.GRAY3);
		end
		end
end

--刷新装备
function updateEquipment()
--	local heroProp = _G.HeroManager():getHeroPropFromCallMap(0):getProperty();
		_G.SuperTools():removeUIEffect("yingxiong_xiangqing");   --用这个方法好像不太正常，不知道为啥
	--[[for i = 0,5 do
		_G.SuperTools():removeWidgetEffect(equipmentEntryList[i][2])
	end	]] 
	--_G.SuperTools():removeAllEffNode();
	local tmpSuitTab = {}
	local size = curHeroProp:getHeroEquipVecSize();
	for i = 0, #equipmentEmptyIconList do	
		local equipId = curHeroProp:getHeroEquipByPart(i).mEquipId;
		if equipId ~= "" then
			local entityProp = _G.BagManager():getItemByBagId(equipId);
			local entityBasicProp = entityProp.baseData;
			local suitId = entityBasicProp.suitId;
			if suitId > 0 then
				local suitEquips = tmpSuitTab[suitId]
				if suitEquips ~= nil then -- 存在

					local equipsInfo = {}
					equipsInfo[1] = i -- 索引
					equipsInfo[2] = equipId -- id
					_G.table.insert(suitEquips, equipsInfo)
					tmpSuitTab[suitId] = suitEquips

				else
					suitEquips = {}

					local equipsInfo = {}
					equipsInfo[1] = i -- 索引
					equipsInfo[2] = equipId -- id

					_G.table.insert(suitEquips, equipsInfo)
					tmpSuitTab[suitId] = suitEquips
				end
			end
			equipmentEntryList[i][1]:loadTexture(""..entityBasicProp.photoId);
			equipmentEntryList[i][0]:loadTexture("".._G.itemBackgroundMap[entityBasicProp.startLv]);
			equipmentEntryList[i][2]:loadTexture("".._G.itemKuangMap[entityBasicProp.startLv]);
			equipmentEntryList[i][3]:setString("LV "..entityProp.forgeLv);
			equipmentEmptyIconList[i]:setVisible(false);
			equipmentEntryList[i][-1]:setVisible(true);
			if entityProp.strengthenLv <= 0 then
				equipmentEntryList[i][4]:setVisible(false);	
				equipmentEntryList[i][5]:setVisible(false);
			elseif entityProp.strengthenLv < _G.MAX_STRENGTHEN_EQUIPMENT then
				equipmentEntryList[i][4]:setVisible(true);
				equipmentEntryList[i][5]:setVisible(true);
				equipmentEntryList[i][5]:setString("+"..entityProp.strengthenLv);
			else
				equipmentEntryList[i][4]:setVisible(true);
				equipmentEntryList[i][5]:setVisible(true);
				equipmentEntryList[i][5]:setString(_G.TextManager():getText("perfect"));
			end
			
		else
			equipmentEmptyIconList[i]:setVisible(true);
			equipmentEntryList[i][-1]:setVisible(false);
		end	
	end

	-- 套装特效处理
	local suitIndex = 0
	for k,v in _G.pairs(tmpSuitTab) do
		
		if _G.table.maxn(v) >= 2 then -- 2件以上就需要显示特效
			for a,b in _G.pairs(v) do
				local index = b[1]
				_G.print("index------------------"..b[1])
				--displayEffect(equipBtn[index], mSuitEffectTab[suitIndex])
				_G.print("have suit-------"..a)

				_G.SuperTools():playUiEffectNode(mSuitEffectTab[suitIndex],equipmentEntryList[index][2],"yingxiong_xiangqing");				
			end
			suitIndex = suitIndex + 1
		end
	end

end

--检测队伍是否至少有一人
function checkTeamStatus()
	local size = _G.TeamManager():getHeroToCallSize();
	local num = _G.TeamManager():getMemberNum();
	if size <= 0 then
		--local heroProp = _G.HeroManager():getHeroPropFromCallMap(i);
--		_G.MsgBox():addConfirmAgain2("", _G.TextManager():getText("TeamError"), "", "");
		return false;
	end
	if num <= 0 then
		local heroProp = _G.TeamManager():getHeroPropFromCallMap(0);
		_G.TeamManager():joinTeam(heroProp:getInstanceId());
		local msg = "player:switchTeamMember:"..heroProp:getInstanceId()..":".. 0;
		_G.print("===========checkTeamStatus====msg:"..msg);
		_G.sendC2SCmd(msg);
	end
	return true;
end

--===========================================================
--一键装备
function autoEquip()
	--[[
		1.如果没穿装备，从包裹里找最好的装备穿上
		2.如果穿了装备，包裹里有更好的装备，穿上
		装备好坏对比优先级为：星级＞阶数＞等级
	]]--
	--curHeroId
	if isShow() then mHeadRedPoint[7]:setVisible(false); end

	_G.print("================autoEquip");
	local table_part = {};
	_G.BagManager():calculateAllItem(_G.ITEM_TYPE_EQUIP);
	for i = 0, 5 do
		table_part[i] = nil;
		--用table记录每一个部分的装备
		_G.BagManager():calculateHeroEquip(i);
		local size = _G.BagManager():getItemByTypeSize();
		if size > 0 then
			local count = 0;
			for j = 0, size - 1 do
				local itemSt = _G.BagManager():getItemByIndex(j);
				if itemSt.heroIdStr == "" or itemSt.heroIdStr == curHeroId then		--等于空或者等于当前角色id
					if count == 0 then
						table_part[i] = {};
					end
					table_part[i][count] = itemSt;
					count = count + 1;
				end
			end
			
			table_part[i] = autoEquip_Sort(table_part[i]);
		end
	end
	--选数组第一件装备穿上
	--计算不刷新的次数
	equipmentUpdateCount = -1;
	for i = 0, 5 do
		if table_part[i] ~= nil and #table_part[i] >= 0 then
			if table_part[i][0].heroIdStr ~= curHeroId then
				equipmentUpdateCount = equipmentUpdateCount + 1;
				--还要算上脱装备的计数
				local equipId = curHeroProp:getHeroEquipByPart(i).mEquipId;
				if equipId ~= "" then
					equipmentUpdateCount = equipmentUpdateCount + 1;
				end
			end	
		end
	end
	
	for i = 0, 5 do
		if table_part[i] ~= nil and #table_part[i] >= 0 then
			if table_part[i][0].heroIdStr ~= curHeroId then
				local msg = "hero:attachEquip:"..curHeroId..":"..table_part[i][0].bagId;
				_G.sendC2SCmd(msg);
			end	
		end
	end
end
--挑选最厉害的装备放index(0)位
function autoEquip_Sort(partList)
	if partList == nil then
		return partList;
	end
	if #partList <= 0 then return partList end	--只有一个就不用比较了
	for i = 1, #partList do
		local flag, retItem =  autoEquip_Compare(partList[0], partList[i], partList[0].baseData.startLv, partList[i].baseData.startLv);
		if flag == false then	
--[[		
			flag, retItem = autoEquip_Compare(partList[0], partList[i], partList[0].strengthenLv, partList[i].strengthenLv);
			if flag == false then
				flag, retItem = autoEquip_Compare(partList[0], partList[i], partList[0].forgeLv, partList[i].forgeLv);
				if flag == true then
					partList[0] = retItem;
				end
			else
				partList[0] = retItem;
			end
--]]			
		else
			partList[0] = retItem;
		end
	end
	return partList;
end
function autoEquip_Compare(preItem, nextItem, preArg, nextArg)
	if preArg < nextArg then
		return true, nextItem;
	elseif preArg > nextArg then
		return true, preItem;
	end
	return false, preItem;
end

--技能刷新
function updateSkill()
	local size = curHeroProp:getSkillVecSize();
		local count = 0;
		local tempTable = {};
		for i = 0, size - 1 do
			local skillData = curHeroProp:getSkillInfo(i);
			local skill = _G.SkillTable():getItemById(skillData.mSkillId);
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

--升阶开放检测(7级开放)
function checkUpgradeClass()
	local teamLv = _G.UserManager():getLevel();
	if teamLv >= _G.OPENLV_HERO_UPGRADE_STRENGTHENLV then
		local x = btn_replace:getUserString("originalX");
		local y = btn_replace:getUserString("originalY");
		btn_replace:setPositionXY(_G.tonumber(x), _G.tonumber(y));
		btn_upgradeClass:setVisible(true);
	else
		btn_upgradeClass:setVisible(false);
		local _x = btn_replace:getUserString("originalX");
		local _y = btn_replace:getUserString("originalY");
		local pos = btn_upgradeClass:getPosition();
		local x = (pos.x + _x)/2;local y = (pos.y + _y)/2;
		btn_replace:setPositionXY(_G.tonumber(x), _G.tonumber(y));
	end
	
end

--===========================================================

--一键强化
function autoStrengthen()
	_G.print("=====autoStrengthen");
--[[	
	local size = _G.HeroManager():getHeroToCallSize();
	for i = 0, size - 1 do
		local data = _G.HeroManager():getHeroPropFromCallMap(i);
		local heroProp = data:getProperty();
		local id = heroProp:getInstanceId();
		if _G.TeamManager():isExistInTeam(id) == false and _G.TeamManager():isExistInFriends(id) == false and id ~= curHeroId then
			curSelectHeroId = heroProp:getInstanceId();
			local msg = "cmd:upgradeStrength:"..curHeroId..":"..curSelectHeroId;
			_G.print("===========msg:"..msg);
			_G.sendC2SCmd(msg);
			return;
		end
	end
	--]]
	
	local size = curHeroProp:getHeroEquipVecSize();
	for i=0, size-1 do
		local heroEquipSt = curHeroProp:getHeroEquip(i)
		local equipId = heroEquipSt.mEquipId;
		if equipId ~= "" then 
			local msg = "equip:allEquipForge:"..curHeroId;
			_G.sendC2SCmd(msg);
			_G.print("--- msg:"..msg);
			break;
		end
	end
end

--红点
function redPoint_check(_heroId, _isSelect)
	red_flag = 0;
	local rHeroProp = _G.HeroManager():getHeroFromCallMap(_heroId):getProperty();
	local rHeroBasicProp = rHeroProp:getHeroData();
	
	--升级红点处理
	local heroLv = rHeroProp:getLevel();
	local teamLv = _G.UserManager():getLevel();
	if heroLv < teamLv then
		if isShow() then mHeadRedPoint[5]:setVisible(true); end
		red_flag = red_flag + 1;
	else
		if isShow() then mHeadRedPoint[5]:setVisible(false); end
	end
	
	--升阶红点处理
	if teamLv >= _G.OPENLV_HERO_UPGRADE_STRENGTHENLV then
		local heroTable = {};
		local count = 0;
		local size = _G.HeroManager():getHeroToCallSize();

		local sucaiAddExp = 0;
		local strengtrhenExp = rHeroProp:getStrengthenExp();
		local star = rHeroProp:getStar();
		local strengthenLv = rHeroProp:getStrengthenLv();
		local strengthenLimit = rHeroProp:getStrengthenLimit();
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
--					if itemBase.startLv == rHeroProp:getStar() then		--	(丢,又改成不同星了)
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
					if heroProp:getStar() == rHeroProp:getStar() then			--同星(已经可以吃任意星级了,妈蛋，又改成同星了)
						if _G.TeamManager():isExistInTeam(id) == false and _G.TeamManager():isExistInFriends(id) == false and heroProp:getRebirthLv() == 0 then
							isShowRed_ShengJie = true;
							break;
						end
					end
				end
			end
			if isShow() then mHeadRedPoint[6]:setVisible(isShowRed_ShengJie); end
			
		else
			if isShow() then mHeadRedPoint[6]:setVisible(isShowRed_ShengJie); end
		end
		if isShowRed_ShengJie == true then
			red_flag = red_flag + 1;
		end
	end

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
				if itemSt.heroIdStr == "" or itemSt.heroIdStr == _heroId then		--等于空或者等于当前角色id
					if count == 0 then
						table_part[i] = {};
					end
					table_part[i][count] = itemSt;
					count = count + 1;
				end
			end
			table_part[i] = autoEquip_Sort(table_part[i]);
		end
	end
	
	local red_flagBack = 0;
	for i = 0, 5 do
		if table_part[i] ~= nil and #table_part[i] >= 0 then
			if table_part[i][0].heroIdStr ~= _heroId then
				if isShow() then mHeadRedPoint[7]:setVisible(true); end
				red_flag = red_flag + 1;
				red_flagBack = red_flagBack + 1;
				break;
			end	
		end
		if isShow() then mHeadRedPoint[7]:setVisible(false); end
	end
	--如果装备都有,就不提示了
	local equipCount = 0;
	for i = 0, #equipmentEmptyIconList do	
		local equipId = rHeroProp:getHeroEquipByPart(i).mEquipId;
		if equipId == "" then
			equipCount = equipCount + 1;
		end
	end	
	if equipCount == 0 then
		if isShow() then mHeadRedPoint[7]:setVisible(false); end
		red_flag = red_flag - red_flagBack;
	end
	
	--一键强化
	local size = rHeroProp:getHeroEquipVecSize();
	for i=0, size-1 do
		local heroEquipSt = rHeroProp:getHeroEquip(i)
		local equipId = heroEquipSt.mEquipId;
		if equipId ~= "" then 
			local itemSt = _G.BagManager():getItemByBagId(equipId);
			local Level = itemSt.forgeLv; -- 等级
			if teamLv > Level then
				if isShow() then mHeadRedPoint[8]:setVisible(true); end
				red_flag = red_flag + 1;
				break;
			end
		end
		if isShow() then mHeadRedPoint[8]:setVisible(false); end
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

--========实现拖动按钮,队伍成员交换========
local scopeLeft = 0;
local scopeW = 0;
local scopeTop = 0;
local scopeH = 0;
local beginLeft = 0;
local beginTop = 0;
local deviationValue = 7;	--偏离值，move超过这个范围就是创建分身
local deviationValue2 = -25;	--偏离值，移动的图标在这个偏离值内即可切换队员
local DoubleWidget = nil;
function manegerMoveBtn(_wid, _type, _scopeLeft, _scopeW, _scopeTop, _scopeH)
	--0 begin  1 move  2 end  3 cancel
	if _wid == nil then return -1 end
	if _type == 0 then
		local pos = _wid:getTouchBeganPosition();
		_G.print("===begin===left:"..pos.x.."  top:"..pos.y);
		local worldPos = _wid:getWorldPosition();
		_G.print("===begin===worldPos.x:"..worldPos.x.."  worldPos.y:"..worldPos.y);
		beginLeft = pos.x;
		beginTop = pos.y;
		local parent = _wid:getParent();
		specialPanel:setPosition(parent:getPosition());
		
	elseif _type == 1 then
		local pos = _wid:getTouchMovePosition();
--		_G.print("===move===left:"..pos.x.."  top:"..pos.y);
		if DoubleWidget == nil then
			if _G.math.abs(pos.x - beginLeft) > deviationValue or _G.math.abs(pos.y - beginTop) > deviationValue then
				--创建分身,设置属性
				for i = 0, #teamItemEntryList do
					if teamItemEntryList[i][-1]:getName() == _wid:getName() then
						_G.print("============create new widget");
						
						local pos = _wid:getPosition();
						btn_member_entry:setUserString("originalX", pos.x);
						btn_member_entry:setUserString("originalY", pos.y);
						btn_member_entry:setUserString("targetName", _wid:getName());		
								
						DoubleWidget = btn_member_entry;
						DoubleWidget:setPosition(pos);
						DoubleWidget:setVisible(true);
						
						memberBg:loadTexture(teamItemEntryList[i][0]:getRendererNormal():getSrcFileName());
						memberIcon:loadTexture(teamItemEntryList[i][1]:getRendererNormal():getSrcFileName());
						memberBorder:loadTexture(teamItemEntryList[i][2]:getRendererNormal():getSrcFileName());
						memberLv:setString(teamItemEntryList[i][3]:getStringValue());
						
					end
				end
			end
		end
		if DoubleWidget ~= nil then
			local size = DoubleWidget:getContentSize();
			DoubleWidget:setPositionXY(pos.x - beginLeft + size.width/4*3, pos.y - beginTop + size.height/4*3);
			local pos2 = DoubleWidget:getWorldPosition();
			_G.print("===DoubleWidget===x:"..pos2.x.."  y:"..pos2.y);
		end
	elseif _type == 2 then
		if DoubleWidget ~= nil then
			changeTeamMember();
			_G.print("============delete new widget");
			local x = DoubleWidget:getUserString("originalX");
			local y = DoubleWidget:getUserString("originalY");
			DoubleWidget:setPositionXY(_G.tonumber(x), _G.tonumber(y));
			DoubleWidget:setVisible(false);
			DoubleWidget = nil;
		else
			return 1;
		end
	elseif _type == 3 then
		if DoubleWidget ~= nil then
			changeTeamMember();
			_G.print("============delete new widget");
			local x = DoubleWidget:getUserString("originalX");
			local y = DoubleWidget:getUserString("originalY");
			DoubleWidget:setPositionXY(_G.tonumber(x), _G.tonumber(y));
			DoubleWidget:setVisible(false);
			DoubleWidget = nil;
		else
			return 1;
		end
	end
	return 0;
end

--交换小伙伴(重叠面积超过1/3即可 l = left, b = bottom)
function changeTeamMember()
	local DPos = DoubleWidget:getWorldPosition();
	local DSize = DoubleWidget:getContentSize();
	local centerX = DPos.x + DSize.width/2;
	local centerY = DPos.y + DSize.height/2;
	
	local targetName = DoubleWidget:getUserString("targetName");
	for i = 0, #teamItemEntryList do
		if teamItemEntryList[i][-1]:isVisible() == true and teamItemEntryList[i][-1]:getName() ~= targetName then	--确认存在卡牌
			local worldPos = teamItemEntryList[i][-1]:getWorldPosition();
			local size = teamItemEntryList[i][-1]:getContentSize();
			local newX = worldPos.x - deviationValue2;
			local newY = worldPos.y - deviationValue2;
			local newW = size.width + deviationValue2*2;
			local newH = size.height + deviationValue2*2;
			
			if centerX > newX and centerX < (newX + newW) then
				if centerY > newY and centerY < (newY + newH) then
					--符合条件,更换位置
					local index = _G.SuperTools():getNumByWidgetName(targetName, "_") - 1;
					local heroId = _G.TeamManager():getHeroIdByIndex(index);
					if _G.TeamManager():switchLocation(index, i) == true then
						_G.UIManager():FireEvent1s1f(_G.UE_UPDATE, "changeTeamMember", i, "yingxiong_xiangqing");
						local msg = "player:switchTeamMember:"..heroId..":"..i;
						_G.sendC2SCmd(msg);
						_G.print("===========change successful!");
					else
						_G.print("===========change fail!");
					end
				end
			end
		end
	end
end

--避免新手问题,要强撸
function checkNewGuildDetail()
	_G.ThirdPlatformManager():debug("=======begin========checkNewGuildDetail");
	local ret = _G.GuideManager():isFinishAllGuide();
	if ret == true then return end
	local data = _G.GuideManager():isNeedNextStep();
	if data ~= nil and data.widgetName == btn_member_2:getName() then
		local num = _G.TeamManager():getMemberNum();
		local sum = _G.TeamManager():getTeamCapacity();
		_G.ThirdPlatformManager():debug("===============MemberNum:"..num);
		if num > 1 then
			--大于1多余的全部下架
			for i = 1, sum - 1 do
				local heroId = _G.TeamManager():getHeroIdByIndex(1);--每次都第二位
				if heroId ~= "" then
					_G.TeamManager():quitTeam(heroId);
					local msg = "player:switchTeamMember:"..heroId..":-1";
					_G.print("===============msg:"..msg);
					_G.sendC2SCmd(msg);
				end
			end
		end
	end
	_G.ThirdPlatformManager():debug("=======end========checkNewGuildDetail");
end

--当前窗口是否显示/隐藏
function isShow()
	return this:isShow();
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
	
	local curHeroFinalProp = _G.HeroManager():getHeroFromCallMap(curHeroId):getFightDataForView(true);
	local fightPower = curHeroFinalProp.fightPower;
	roleFight:setString(fightPower);
end

function exit()
	_G.print("xiangqing_exit")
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
function getPartnerProp(_HeroId)
	local partnerPropTable = nil
		
	if mWorldTeamType == _G._WorldTeamType_Attack or mWorldTeamType == _G._WorldTeamTypes_Defend  then
		-- mWorldTeamType,0 这两个参数没用到随便传
		partnerPropTable = _G.WorldTeamManager():getPartnerPropByHeroId(_HeroId,mWorldTeamType,0)
	else
		_G.TeamManager():updatePartnerOfHero();
		partnerPropTable = _G.TeamManager():getPartnerPropByHeroId(_HeroId);
	end
	return partnerPropTable;
end