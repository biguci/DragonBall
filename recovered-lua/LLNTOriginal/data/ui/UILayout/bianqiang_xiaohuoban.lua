
local teamItemEmptyIconList = {};
local teamItemEntryList = {};
local friendsItemLayout = nil;
local friendsListData = {};
local memberSelectBoxList = {};
local friendItemList = {};

local lastSeatIndex = -1;
local curSeatIndex = -1;
local lastHeroId = "";
local curHeroId = "";
local curHeroProp = nil;
local curHeroBasicProp = nil;

function init()
	local layer = _G.UIManager():getUIViewByName("Item_bianqiang_xiaohuoban"):getLayout():findChildByName("itemLayout");
	local layer_button = _G.CTypeCast:cast_Button(layer);
	layer_button:setScaleValueOnClick(1.03);
	friendsItemLayout = layer;--_G.CTypeCast:cast_Layout(layer);
	
	local thisLayout = this:getLayout();
	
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

	--	fName1 fProp1 friendItem1
	for i = 0, 3 do
		friendsListData[i] = {};
		friendsListData[i][0] = thisLayout:findChildByName("friendItem"..(i + 1));
		friendsListData[i][1] = _G.CTypeCast:findText(thisLayout, "fName"..(i + 1));
		friendsListData[i][2] = _G.CTypeCast:findImageView(thisLayout, "fIcon"..(i + 1));
		friendsListData[i][3] = _G.CTypeCast:findText(thisLayout, "fProp"..(i + 1));
		friendsListData[i][4] = _G.CTypeCast:findImageView(thisLayout, "fCBg"..(i + 1));
		
		friendItemList[i] = _G.CTypeCast:findLayout(thisLayout, "friendItem"..(i + 1));
	end
	xhb_tips_txt = _G.CTypeCast:findText(thisLayout, "xhb_tips_txt");
	hp_txt = _G.CTypeCast:findText(thisLayout, "hp_txt");
	attack_txt = _G.CTypeCast:findText(thisLayout, "attack_txt");
	nums_up_txt1 = _G.CTypeCast:findText(thisLayout, "nums_up_txt1");
	nums_up_txt2 = _G.CTypeCast:findText(thisLayout, "nums_up_txt2");
--	local pos = btn_replace:getPosition();
--	btn_replace:setUserString("originalX", pos.x);
--	btn_replace:setUserString("originalY", pos.y);
	xhb_tips_txt:setString(_G.TextManager():getText("xhb_tips_txt"));
	hp_txt:setString(_G.TextManager():getText("shengming"));
	attack_txt:setString(_G.TextManager():getText("gongji"));
	nums_up_txt1:setString(_G.TextManager():getText("add_up"));
	nums_up_txt2:setString(_G.TextManager():getText("add_up"));
	btn_member_entry:setVisible(false);
	
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)

	if _ue == _G.UE_SHOW then
		this:show();
		if _arg0 == nil then
			_arg0 = 0;
		end
--		curSeatIndex = _arg0;
		initData(_arg0);
		huoban_redpoint_deal();
	elseif _ue == _G.UE_HIDE then
		this:hide();
		_G.SuperTools():removeAllSpine(heroIcon);
		_G.SuperTools():removeWidgetEffect(heroAuras);
	elseif _ue == _G.UE_UPDATE then
		if _arg0 == "newMember" or _arg0 == "replaceMember" then
			curSeatIndex = _G.tonumber(_arg1);
			updateCurHero(curSeatIndex);
		elseif _arg0 == "updateFriends" then
			updateCurHero(curSeatIndex);
			updateFriendsList();
		elseif _arg0 == "Team_Change" then
			_G.print("========Team_Change=====flag:".._arg1);--_arg1 == 0 操作失败
			if _arg1 == 0 then
				_G.MsgBox():addConfirmAgain2("", _G.TextManager():getText("operateTeamFailed"), "", "");
				_G.TeamManager():restoreTeam();
				initData();
			end	
		elseif _arg0 == "changeTeamMember" then
			initData(_arg1);
		elseif _arg0 == "updateCurHeroStrengthen" then
			_G.TeamManager():updatePartnerOfHero();
			updateCurHero(curSeatIndex);
			updateFriendsList();
--			return;
		end
		huoban_redpoint_deal();
	elseif _ue == _G.UE_RECEIVE_BROADCAST then
		
	end

end

function onLoadJson(_result, _jsonString)

end

function onClick(_sender)
	local name = _sender:getName();
	if name == "btn_back" then
		this:hide();
		_G.SuperTools():removeAllSpine(heroIcon);
		_G.SuperTools():removeWidgetEffect(heroAuras);
		huoban_redpoint_deal();
		
		-- if this:getUserString("srcUIName", true) == "yingxiong_xiangqing" then
		-- 	_G.UIManager():FireEvent(_G.UE_UPDATE, "yingxiong_xiangqing");
		-- 	return;
		-- end

		local srcUIName = this:getUserString("SrcUIName", true);
		if(srcUIName ~= nil) then
			if(srcUIName == "huodong_qitiankuanghuan") then
				_G.UIManager():FireEvent2s(_G.UE_UPDATE_DATA, srcUIName);  --update,qitian记录点击的日和组
			elseif(srcUIName == "yingxiong_xiangqing") then
				_G.UIManager():FireEvent2s(_G.UE_UPDATE, this:getName(), curSeatIndex, srcUIName);
			else
				_G.UIManager():FireEvent(_G.UE_SHOW, srcUIName);  --战斗结束将所有ui关闭，所以这里用show，不是update
			end
		end	
	end
	
--[[	
	if _G.SuperTools():hasTag(name, "btn_member") == true or _G.SuperTools():hasTag(name, "btn_member_entry") == true then
		local index = _G.SuperTools():getNumByWidgetName(name, "_") - 1;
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
	end
--]]
	
end

function onTouch(_sender, _type)
	local name = _sender:getName();
	--0 begin  1 move  2 end  3 cancel
	local ret = manegerMoveBtn(_sender, _type, 0,0,0,0);
	if ret == 1 then
		if _G.SuperTools():hasTag(name, "btn_member") == true or _G.SuperTools():hasTag(name, "btn_member_entry") == true then
			local index = _G.SuperTools():getNumByWidgetName(name, "_") - 1;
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
		end
	end
end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	--_sender 对应list , _touchSender 对应点中的控件 
	local name = _sender:getName();
	if name == "friendsList" then
		local indexStr = _touchSender:getUserString("MyIndex");
		selectItem(_curIndex, _G.tonumber(indexStr));
	end
	
end

function initData(_selectIndex)
	_G.TeamManager():updateCallHeroMap();
	_G.TeamManager():updatePartnerOfHero();
	_G.TeamManager():setCallMapType(_G._CMType_ChangeTeam);
	if checkTeamStatus() == false then
		return;
	end
	lastSeatIndex = -1;
	curSeatIndex = 0;
	if _selectIndex ~= nil then
		curSeatIndex = _selectIndex;
	end
	lastHeroId = "";
	curHeroId = "";
	updateCurHero(curSeatIndex);
	updateFriendsList();
end

--设置当前选择角色
function setCurHero(_index)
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
	
	if curHeroId ~= heroId then
		lastHeroId = curHeroId;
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
	
	local curHeroFinalProp = _G.HeroManager():getHeroFromCallMap(curHeroId):getFightDataForView(true);
	local fightPower = curHeroFinalProp.fightPower;
	--重新刷新变基础值
	curHeroFinalProp = _G.HeroManager():getHeroFromCallMap(curHeroId):getBasicDataForView();
	
	local hpMax = curHeroFinalProp.hpMax;
	local phyAttack = curHeroFinalProp.phyAttack;
	
	if lastSeatIndex == _curSeatIndex then
		local lastStr = heroFight:getStringValue();
		if lastStr ~= (""..fightPower) then
			local ret = _G.tonumber(fightPower) - _G.tonumber(lastStr);
			if ret > 0 then
				_G.SuperTools():createGradientTips(heroFight, "+"..ret, 0, -140);
			elseif ret < 0 then
				_G.SuperTools():createGradientTips(heroFight, ""..ret, 0, -140);
			end
		end
	end
	
	local curRebirthLv = curHeroProp:getRebirthLv();
	
	if lastHeroId ~= curHeroId then
		_G.SuperTools():removeAllSpine(heroIcon);
		_G.SuperTools():displaySpine(heroIcon, curHeroBasicProp.animationId, "idle");
		
		_G.SuperTools():removeWidgetEffect(heroAuras);
		if curRebirthLv > 0 then
			--先根据等级获取应读buff下标
			local data = _G.RebirthTable():getItemByLv(curRebirthLv);
			_G.print("----!!!!!!!!!!!!!!!!!!!!!--->data.buffState:"..data.buffState);
			if data.buffState > 0 then
				_G.print("----!!!!!!!!!!!!!!!!!!!!!--->curHeroBasicProp.rebirthBuffEffect:"..curHeroBasicProp.rebirthBuffEffect);
				local buffId = _G.SuperTools():splitString(curHeroBasicProp.rebirthBuffEffect, ";", data.buffState - 1);
				_G.print("----!!!!!!!!!!!!!!!!!!!!!--->buffId:"..buffId);
				local bData = _G.BufferTable():getItemById(buffId);
				_G.SuperTools():playUiEffectNode(bData.effIdsStr, heroAuras);
			end
		end
	end
	
--	heroIcon:loadTexture(""..curHeroBasicProp.animationId);
	
	heroName:setString(""..curHeroBasicProp.name);
	heroFight:setString(fightPower);
	heroHp:setString(_G.math.floor(hpMax));
	heroAttack:setString(_G.math.floor(phyAttack));
	heroHp_Up:setString("+0%");
	heroAttack_Up:setString("+0%");
	
--	setBallNum(curHeroProp:getStar());
	updateTeamMember();
	updateFriends();
--	updateEquipment();

	lastSeatIndex = _curSeatIndex;
	return true;
end

--判断当前小伙伴开放个数
function isOpenNum()
	local roleLv = _G.UserManager():getLevel();
	local count = 8;
	for i = 0, #_G.PARTENER_MAP do
		if roleLv < _G.PARTENER_MAP[i] then
			count = count - 1;
		end
	end
	return count;
end

--刷新小伙伴列表
function updateFriendsList()
	friendsList:removeAllItems();
	local size = _G.TeamManager():getFriendsCapacity();
	local limitSize = isOpenNum();
	for i = 0, size - 1 do
		local row = i / 2;--行
		local col = _G.SuperTools():rem(i, 2);--列
		local needItem = nil;
		if col == 0 then
			local newLayout = _G.SuperTools():buildArrangeLayout(friendsItemLayout, 2, 2);
			friendsList:pushBackCustomItem(newLayout);
			needItem = newLayout:getChildByName("0");
		else
			needItem = friendsList:getItem(row):getChildByName(""..col);
		end
		
		--fBg fIcon fAttack_Up fHp_Up fName (ball1-ball7)
		local fBg =_G.CTypeCast:findImageView(needItem, "fBg");
		local fIcon =_G.CTypeCast:findImageView(needItem, "fIcon");
		local fBorder =_G.CTypeCast:findImageView(needItem, "fBorder");
		local entry =_G.CTypeCast:findButton(needItem, "entry");
		local emptyBg =_G.CTypeCast:findButton(needItem, "emptyBg");
		local emptyLock =_G.CTypeCast:findImageView(needItem, "emptyLock");
		local emptyIcon =_G.CTypeCast:findImageView(needItem, "emptyIcon");
		local fAttack_Up = _G.CTypeCast:findText(needItem, "fAttack_Up");
		local fHp_Up = _G.CTypeCast:findText(needItem, "fHp_Up");
		local fName = _G.CTypeCast:findText(needItem, "fName");
		local propName1 = _G.CTypeCast:findText(needItem, "propName1");
		local propName2 = _G.CTypeCast:findText(needItem, "propName2");

		propName1:setString(_G.TextManager():getText("gongji"))
		propName2:setString(_G.TextManager():getText("shengming"))
		local ballList = {};
		for i = 0, 6 do
			ballList[i] = _G.CTypeCast:findImageView(needItem, "ball"..(i + 1));
		end
		if i > limitSize - 1 then	--未开放的
			local color = needItem:getColor();
			color.r = 101;
			color.b = 101;
			color.g = 101;
			_G.SuperTools():batchSetColor(needItem, color);
			setBallNum(ballList, 0);
			emptyIcon:setVisible(false);
			fAttack_Up:setString("");
			fHp_Up:setString("");
			fName:setString(_G.TextManager():getText("level1").. _G.PARTENER_MAP[i] .._G.TextManager():getText("fuwen_unlock"));
			propName1:setVisible(false);
			propName2:setVisible(false);
		else	--已开放的
			local fId = _G.TeamManager():getFriendIdByIndex(i);
	
			if fId ~= "" then	--不为空
				local heroProp = _G.HeroManager():getHeroFromCallMap(fId):getProperty();
				local heroBasicProp = heroProp:getHeroData();
				if heroProp ~= nil then
					setBallNum(ballList, heroProp:getStar());
					
					local rebirthLv = heroProp:getRebirthLv();
					local strengtrhenLv = heroProp:getStrengthenLv();
					
					local msgStr = " ";
					if rebirthLv > 0 then
						msgStr = msgStr..rebirthLv.._G.TextManager():getText("z");
					end
					if strengtrhenLv > 0 then
						msgStr = msgStr.."+"..strengtrhenLv;
					end
					
					newRoleName = _G.RichText:create(fName);
					newRoleName:setString(heroBasicProp.name.."#26fef1"..msgStr);
--					fName:setString(""..heroBasicProp.name);
				end
				
				emptyBg:setVisible(false);
				fIcon:loadTexture(""..heroBasicProp.photoId);
				fBg:loadTexture("".._G.itemBackgroundMap[heroProp:getStar()]);
				fBorder:loadTexture("".._G.itemKuangMap[heroProp:getStar()]);
				
				local str1, str2 = getBuffData(heroProp);
				fAttack_Up:setString(str1);
				fHp_Up:setString(str2);
			else		--为空
				emptyLock:setVisible(false);
				fAttack_Up:setString("+0%");
				fHp_Up:setString("+0%");
				fName:setString(_G.TextManager():getText("xhb_nohero"));
				setBallNum(ballList, 0);
			end
		end
		needItem:setVisible(true);
	end
	friendsList:jumpToTop();
end

--获取buff数据
function getBuffData(_heroProp)
	local attack_up = "0%";
	local hp_up = "0%";
	if _heroProp ~= nil then
		local str = _heroProp:getStar().."_".._heroProp:getStrengthenLv();
		local pData = _G.PartnerTable():getItemByName(str);
		local bData = _G.BufferTable():getItemById(pData.buffId);
		local size = _G.SuperTools():splitStringSize(bData.attributeStr, ";");
		_G.print("====id:".._heroProp:getInstanceId());
		_G.print("====bData.attributeStr:"..bData.attributeStr);
		for i = 0, size - 1 do
			local itemStr = _G.SuperTools():splitString(bData.attributeStr, ";", i);
			if _G.SuperTools():splitString(itemStr, ",", 0) == "attack" then
				attack_up = _G.SuperTools():splitString(itemStr, ",", 1);
			elseif _G.SuperTools():splitString(itemStr, ",", 0) == "hpmaxadd" then
				hp_up = _G.SuperTools():splitString(itemStr, ",", 1);
			end
		end
		
		local rebirthLv = _heroProp:getRebirthLv();
		if rebirthLv > 0 then
			local rebirthData = _G.RebirthTable():getItemByLv(rebirthLv);
			if rebirthData ~= nil then
				local buffTmp = _G.BufferTable():getItemById(rebirthData.extraBuff);
				if buffTmp ~= nil then
					local tempAttackUp, tempHpUp = resolveBuffData(buffTmp.attributeStr);
					attack_up = (_G.tonumber(_G.SuperTools():splitString(attack_up, "%", 0)) + tempAttackUp * 100) .. "%";
					hp_up = (_G.tonumber(_G.SuperTools():splitString(hp_up, "%", 0)) + tempHpUp * 100) .. "%";
				end
			end
		end
		--[[
		if rebirthLv == 1 then
			attack_up = (_G.tonumber(_G.SuperTools():splitString(attack_up, "%", 0)) + 0.1 * 100) .. "%";
			hp_up = (_G.tonumber(_G.SuperTools():splitString(hp_up, "%", 0)) + 0.1 * 100) .. "%";
		elseif rebirthLv == 2 then
			attack_up = (_G.tonumber(_G.SuperTools():splitString(attack_up, "%", 0)) + 0.3 * 100) .. "%";
			hp_up = (_G.tonumber(_G.SuperTools():splitString(hp_up, "%", 0)) + 0.3 * 100) .. "%";
		end
		--]]
	end
	-- ===== TU CHAT CAO: Tieu Dong Ban cong 30% thay vi 20% (buff x 1.5) =====
	-- Khong phu thuoc 1 ten truong duy nhat: thu LAY TU CHAT bang nhieu cach, va con
	-- DANH SACH ID tuong tu chat >= 43 lam phuong an chac chan (id lay tu hero.json).
	if _heroProp ~= nil then
		local TU_CHAT_CAO_IDS = {[10075]=true,[110075]=true,[210075]=true,[10077]=true,[10079]=true};
		local cao = false;
		local ok, hd = _G.pcall(function() return _heroProp:getHeroData(); end);
		if ok and hd ~= nil then
			local tc = _G.tonumber(hd.intelligence);
			if tc ~= nil and tc >= 43 then cao = true; end
			local hid = _G.tonumber(hd.id);
			if hid ~= nil and TU_CHAT_CAO_IDS[hid] then cao = true; end
		end
		if not cao then
			local ok2, hid2 = _G.pcall(function() return _heroProp:getHeroId(); end);
			if ok2 and hid2 ~= nil and TU_CHAT_CAO_IDS[_G.tonumber(hid2)] then cao = true; end
		end
		_G.print("=====TU_CHAT cao=" .. _G.tostring(cao));
		if cao then
			local a = _G.tonumber(_G.SuperTools():splitString(attack_up, "%", 0)) or 0;
			local h = _G.tonumber(_G.SuperTools():splitString(hp_up, "%", 0)) or 0;
			attack_up = _G.string.format("%.1f", a * 1.5) .. "%";
			hp_up = _G.string.format("%.1f", h * 1.5) .. "%";
		end
	end
	attack_up = "+"..attack_up;
	hp_up = "+"..hp_up;
	return attack_up, hp_up;
end

--解析buff数据
function resolveBuffData(_buffStr)
	--attack,1.5%,1;hpmaxadd,1.5%
	local attackUp = 0;
	local hpmaxaddUp = 0;
	local size = _G.SuperTools():splitStringSize(_buffStr, ";");
	for i = 0, size do
		local item = _G.SuperTools():splitString(_buffStr, ";", i);
		local flag = _G.SuperTools():splitString(item, ",", 0);
		local value = _G.SuperTools():splitString(item, ",", 1);
		if flag == "attack" then
			attackUp = _G.tonumber(_G.SuperTools():splitString(value, "%", 0)) / 100;
		elseif flag == "hpmaxadd" then
			hpmaxaddUp = _G.tonumber(_G.SuperTools():splitString(value, "%", 0)) / 100;
		end
	end
	_G.print("-------resolveBuffData----->attackUp:"..attackUp.."   hpmaxaddUp:"..hpmaxaddUp);
	return attackUp, hpmaxaddUp;
end

--刷新队伍伙伴头像
function updateTeamMember()
	local teamLv = _G.UserManager():getLevel();
	local num = _G.TeamManager():getMemberNum();

	for i = 0, #teamItemEmptyIconList do
		if teamLv >= _G.TeamSeatUnlockLvMap[i] then
			--已开放
			if i < num then
				local heroId = _G.TeamManager():getHeroIdByIndex(i);
				local curHeroProp = _G.HeroManager():getHeroFromCallMap(heroId):getProperty();
				local heroBasicProp = curHeroProp:getHeroData();
				
				teamItemEmptyIconList[i][0]:setVisible(false);
				teamItemEmptyIconList[i][0]:setTouchEnabled(false);
				
				teamItemEntryList[i][-1]:setVisible(true);
				teamItemEntryList[i][1]:loadTexture(""..heroBasicProp.photoId);
				teamItemEntryList[i][0]:loadTexture("".._G.itemBackgroundMap[curHeroProp:getStar()]);
				teamItemEntryList[i][2]:loadTexture("".._G.itemKuangMap[curHeroProp:getStar()]);
				teamItemEntryList[i][3]:setString("LV "..curHeroProp:getLevel());
			else
				teamItemEmptyIconList[i][0]:setVisible(true);
				teamItemEmptyIconList[i][0]:setTouchEnabled(true);
				
				teamItemEntryList[i][-1]:setVisible(false);
			end
			teamItemEmptyIconList[i][1]:loadTexture("5073");
		else
			--未开放	图标id 5072
			teamItemEmptyIconList[i][1]:loadTexture("5072");
			teamItemEntryList[i][-1]:setVisible(false);
		end
	end
end

--刷新羁绊
function updateFriends()
	local partnerPropTable = _G.TeamManager():getPartnerPropByHeroId(curHeroId);
	if partnerPropTable ~= nil then
		local size = partnerPropTable:getDataSize();
		for i = 0, size - 1 do
			local data = partnerPropTable:getData(i);
			friendsListData[i][0]:setVisible(true);
			friendsListData[i][1]:setString(data.buffData.name);
			friendsListData[i][2]:loadTexture(data.partner.headIcon);
			friendsListData[i][3]:setString(data.buffData.description);
			friendsListData[i][4]:loadTexture(_G.heroBackgroundMap[1]);
			--判断羁绊是否存在,不存在蒙灰,存在就叠加属性
			if data.isExist == false then
--				_G.SuperTools():batchSetColor(friendsListData[i][2], _G.MyColor3B.GRAY);
				--边框用表里默认星级数据
				friendsListData[i][4]:loadTexture(_G.heroBackgroundMap[data.partner.defaultStar]);
				_G.SuperTools():batchSetColor(friendsListData[i][4], _G.MyColor3B.GRAY2);
			else
--				_G.SuperTools():batchSetColor(friendsListData[i][2], _G.Color3B.WHITE);
				local heroProp = _G.HeroManager():getHeroFromCallMap(data.partnerInstanceId):getProperty();
				friendsListData[i][4]:loadTexture(_G.heroBackgroundMap[heroProp:getStar()]);
				_G.SuperTools():batchSetColor(friendsListData[i][4], _G.Color3B.WHITE);
			end
		end
		
		local hpMaxUpSum = partnerPropTable.hpMaxUp;
		local attackUpSum = partnerPropTable.attackUp;
		
		--联盟属性叠加
		local haloLv = _G.UserManager():getHaloLv();
		if haloLv > 0 then
			local haloData = _G.UnionHaloTable():getItemByLv(haloLv);
			if haloData ~= nil then
				hpMaxUpSum = hpMaxUpSum + (haloData.hpUp / 100);
				attackUpSum = attackUpSum + (haloData.phyAttackUp / 100);
			end
		end
		
		--队伍成员转生光环叠加(已跪)
		local rebirthAttackUp = 0;
		local rebirthHpUp = 0;
		local teamNum = _G.TeamManager():getMemberNum();
		for index = 0, teamNum - 1 do
			local instanceId = _G.TeamManager():getHeroIdByIndex(index);
			local hero = _G.HeroManager():getHeroFromCallMap(instanceId);
			if hero ~= nil then				
				local heroProperty = hero:getProperty();
				local rebirthLv = heroProperty:getRebirthLv();
				if rebirthLv > 0 then
					--先根据转生等级判断光环等级
					local data = _G.RebirthTable():getItemByLv(rebirthLv);
					if data ~= nil then
						local rebirthBuff = heroProperty:getFightDataBase().rebirthBuff;
						local buffSize = _G.SuperTools():splitStringSize(rebirthBuff, ";");
						for i = 0, data.buffState - 1 do
							if i < buffSize then
								local bufferId = _G.SuperTools():splitString(rebirthBuff, ";", i);
								local buffTmp = _G.BufferTable():getItemById(bufferId);
								if buffTmp ~= nil then
									local tempAttackUp, tempHpUp = resolveBuffData(buffTmp.attributeStr);
									rebirthAttackUp = rebirthAttackUp + tempAttackUp;
									rebirthHpUp = rebirthHpUp + tempHpUp;
								end
							end
						end
					end
				end
			end
		end
		_G.print("=================rebirthHpUp:"..rebirthHpUp);
		_G.print("=================rebirthAttackUp:"..rebirthAttackUp);
		
		hpMaxUpSum = hpMaxUpSum + rebirthHpUp;
		attackUpSum = attackUpSum + rebirthAttackUp;
		
		--叠加属性
		_G.print("=================heroHp_Up:"..hpMaxUpSum);
		_G.print("=================heroAttack_Up:"..attackUpSum);
		heroHp_Up:setString("+".._G.string.format("%.1f", hpMaxUpSum * 100).."%");
		heroAttack_Up:setString("+".._G.string.format("%.1f", attackUpSum * 100).."%");
	end
end

--检测队伍是否至少有一人
function checkTeamStatus()
	local size = _G.TeamManager():getHeroToCallSize();
	local num = _G.TeamManager():getMemberNum();
	if size <= 0 then
		_G.MsgBox():addConfirmAgain2("", _G.TextManager():getText("TeamError"), "", "");
		return false;
	end
	if num <= 0 then
		local heroProp = _G.TeamManager():getHeroPropFromCallMap(0);
		_G.TeamManager():joinTeam(heroProp:getInstanceId());
	end
	return true;
end  

--设置龙珠数量
function setBallNum(_list, _num)
	for i = 0, #_list do
		if i < _num then
			_list[i]:loadTexture("5005");
		else
			_list[i]:loadTexture("5006");
		end
	end
end

function selectItem(_row, _col)
	local index = _row * 2 + _col;
--	_G.print("====_row:".._row.."   _col:".._col.."   index:"..index);
	if index >= isOpenNum() then
		--未开放返回
		local openLv = _G.PARTENER_MAP[index].."";
		_G.MsgBox():addConfirmAgain2("", _G.TextManager():getText2("Tips", openLv), "", "");
		return;
	end
	--跳转去选择小伙伴
	_G.UIManager():getUIViewByName("tanchu_shangzhenxuanze_yxhb"):setUserString("SrcUIName", this:getName());
	_G.UIManager():FireEvent2s(_G.UE_SHOW, "newFriend", ""..index, "tanchu_shangzhenxuanze_yxhb");
end

function huoban_redpoint_deal()
	local mPartnerSize = _G.TeamManager():getFriendsSize();		--小伙伴上阵数
	local mPartnerTotal = isOpenNum();										--小伙伴总槽数
	if mPartnerTotal - mPartnerSize > 0 then
		_G.UIManager():FireEvent2f(_G.UE_REAPOINT_UPDATE, 12, 1, "main");
	else
		_G.UIManager():FireEvent2f(_G.UE_REAPOINT_UPDATE, 12, 0, "main");
	end
end


--========实现拖动按钮,队伍成员交换========
local scopeLeft = 0;
local scopeW = 0;
local scopeTop = 0;
local scopeH = 0;
local beginLeft = 0;
local beginTop = 0;
local deviationValue = 7;--偏离值，move超过这个范围就是就是创建分身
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
			_G.print("============delete new widget");
			changeTeamMember();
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
			_G.print("============delete new widget");
			changeTeamMember();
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
	
	_G.print("======DPos.x:"..DPos.x.."  DPos.y:"..DPos.y);
	_G.print("======centerX:"..centerX.."  centerY:"..centerY);
	
	local targetName = DoubleWidget:getUserString("targetName");
	for i = 0, #teamItemEntryList do
		if teamItemEntryList[i][-1]:isVisible() == true and teamItemEntryList[i][-1]:getName() ~= targetName then	--确认存在卡牌
			local worldPos = teamItemEntryList[i][-1]:getWorldPosition();
			local size = teamItemEntryList[i][-1]:getContentSize();
			local newX = worldPos.x - deviationValue2;
			local newY = worldPos.y - deviationValue2;
			local newW = size.width + deviationValue2*2;
			local newH = size.height + deviationValue2*2;
			
			_G.print("====i:"..i.."===worldPos.x:"..worldPos.x.."  worldPos.y:"..worldPos.y);
			_G.print("====i:"..i.."===newX:"..newX.."  (newX + newW):"..(newX + newW).."  newY:"..newY.."  (newY + newH):"..(newY + newH));
			
			if centerX > newX and centerX < (newX + newW) then
				if centerY > newY and centerY < (newY + newH) then
					--符合条件,更换位置
					local index = _G.SuperTools():getNumByWidgetName(targetName, "_") - 1;
					_G.print("==========targetName:"..targetName);
					local heroId = _G.TeamManager():getHeroIdByIndex(index);
					if _G.TeamManager():switchLocation(index, i) == true then
						_G.UIManager():FireEvent1s1f(_G.UE_UPDATE, "changeTeamMember", i, "bianqiang_xiaohuoban");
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
