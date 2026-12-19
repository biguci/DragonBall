--[[
	助威
--]]
local friendsItemLayout
local friendsList
local lineNum = 3

function init()
	local rootNode = this:getLayout();
	local layer = _G.UIManager():getUIViewByName("Item_worldmatch_cheer"):getLayout():findChildByName("itemLayout");
	friendsItemLayout = layer;

	friendsList = _G.CTypeCast:findListView(rootNode, "friendsList")
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)
	if _ue == _G.UE_SHOW then
		updateFriendsList()
		this:show();
	elseif _ue == _G.UE_UPDATE then
		if _arg0 == "worldmatch_friendChange" then
			_G.UIManager():FireEvent1s(_G.UE_UPDATE,"worldmatch_friendChange","worldmatch_embattle");
			_G.UIManager():FireEvent1s(_G.UE_UPDATE,"worldmatch_friendChange","yingxiong_xiangqing");
			_G.UIManager():FireEvent1s(_G.UE_UPDATE_DATA,"worldmatch_friendChange","zhujiemian_hero");
			updateFriendsList()
		end
	elseif _ue == _G.UE_HIDE then
		this:hide();
	end

end

function onLoadJson(_result, _jsonString)
	if(_jsonString == nil) then
		return;
	end
	_G.print("cheer jsonString:" .. _jsonString);
	local content = _G.cjson.decode(_jsonString);
	
end

function onClick(_sender)
	local name = _sender:getName();
	_G.print("cheer onClick name:  ", name)
	if name == "btnClose" then
		this:hide()
	end
end


--刷新小伙伴列表
function updateFriendsList()
	friendsList:removeAllItems();
	-- local size = _G.TeamManager():getFriendsCapacity2();
	local size = 9
	local limitSize = isOpenNum();
	for i = 0, size - 1 do
		local row = i / 3;--行
		local col = _G.SuperTools():rem(i, lineNum);--列
		local needItem = nil;
		if col == 0 then
			local newLayout = _G.SuperTools():buildArrangeLayout(friendsItemLayout, 3, lineNum);
			friendsList:pushBackCustomItem(newLayout);
			needItem = newLayout:getChildByName("0");
		else
			needItem = friendsList:getItem(row):getChildByName(""..col);
		end
		local fBg =_G.CTypeCast:findImageView(needItem, "fBg");
		local fIcon =_G.CTypeCast:findImageView(needItem, "fIcon");
		-- local fBorder =_G.CTypeCast:findImageView(needItem, "fBorder");
		local entry =_G.CTypeCast:findButton(needItem, "entry");
		local emptyBg =_G.CTypeCast:findButton(needItem, "emptyBg");
		local emptyLock =_G.CTypeCast:findImageView(needItem, "emptyLock");
		local emptyIcon =_G.CTypeCast:findImageView(needItem, "emptyIcon");
		local emptyred =_G.CTypeCast:findImageView(needItem, "emptyred");
		local fAttack_Up = _G.CTypeCast:findText(needItem, "fAttack_Up");
		local fHp_Up = _G.CTypeCast:findText(needItem, "fHp_Up");
		local fName = _G.CTypeCast:findText(needItem, "fName");
		local propName1 = _G.CTypeCast:findText(needItem, "propName1");
		local propName2 = _G.CTypeCast:findText(needItem, "propName2");
		local txtnohero = _G.CTypeCast:findText(needItem, "txtnohero");
		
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
			emptyred:setVisible(false);
			fAttack_Up:setString("");
			fHp_Up:setString("");
			txtnohero:setString(_G.TextManager():getText("level1").. _G.WM_CHEER_OPENLV .._G.TextManager():getText("fuwen_unlock"));
			propName1:setVisible(false);
			propName2:setVisible(false);
			fName:setVisible(false)
		else	--已开放的
			local fId = _G.WorldTeamManager():getFriendIdByIndex(i);
			if fId ~= "" then	--不为空
				local heroProp = _G.HeroManager():getHeroFromCallMap(fId):getProperty();
				local heroBasicProp = heroProp:getHeroData();
				if heroProp ~= nil then
					setBallNum(ballList, heroProp:getStar());
					
					local rebirthLv = heroProp:getRebirthLv();
					local strengtrhenLv = heroProp:getStrengthenLv();
					local showLv2,color2,name2 = _G.getHeroShowStrengthenLvAndColor(strengtrhenLv)
					local showLv,color,name = _G.getHeroShowStrengthenLvAndColor2(strengtrhenLv)
					local msgStr = " ";
					if rebirthLv > 0 then
						msgStr = rebirthLv.._G.TextManager():getText("z");
					end
					if strengtrhenLv > 0 then
						msgStr = msgStr.." "..strengtrhenLv.._G.JIESTR;
					end
					
					fName:setVisible(true)
					txtnohero:setVisible(false)
					fName:setString(""..heroBasicProp.name.." "..msgStr);
				end
				
				emptyBg:setVisible(false);
				fIcon:loadTexture(""..heroBasicProp.photoId);
				fBg:loadTexture("".._G.itemBackgroundMap[heroProp:getStar()]);
				-- fBorder:loadTexture("".._G.itemKuangMap[heroProp:getStar()]);
				
				local str1, str2 = getBuffData(heroProp);
				fAttack_Up:setString(str1);
				fHp_Up:setString(str2);
			else		--为空
				emptyLock:setVisible(false);
				fAttack_Up:setString("+0%");
				fHp_Up:setString("+0%");
				txtnohero:setString(_G.TextManager():getText("xhb_nohero"));
				fName:setVisible(false)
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

	end
	-- ===== TU CHAT CAO: Tieu Dong Ban cong 30% thay vi 20% (buff x 1.5) =====
	-- Cung mot khoi nhu bianqiang_xiaohuoban.lua. `getBuffData` co o 5 FILE khac nhau,
	-- va cac man chon tieu dong ban dung BAN RIENG cua no -> va mot file la chua du
	-- (nguoi choi van thay 20%).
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


--判断当前小伙伴开放个数
function isOpenNum()
	local roleLv = _G.UserManager():getLevel();
	if roleLv < _G.WM_CHEER_OPENLV then
		return 6;
	else
		return 9;
	end
end

function setBallNum(_list, _num)
	for i = 0, #_list do
		if i < _num then
			_list[i]:loadTexture("5005");
		else
			_list[i]:loadTexture("5006");
		end
	end
end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	local name = _sender:getName();
	if name == "friendsList" then
		local indexStr = _touchSender:getUserString("MyIndex");
		selectItem(_curIndex, _G.tonumber(indexStr));
	end
end

function selectItem(_row, _col)
	local index = _row * 3 + _col;
	_G.print("====_row:".._row.."   _col:".._col.."   index:"..index);
	if index >= isOpenNum() then
		--未开放返回
		local openLv = _G.WM_CHEER_OPENLV;
		_G.MsgBox():addConfirmAgain2("", _G.TextManager():getText2("Tips", openLv), "", "");
		return;
	end
	--跳转去选择小伙伴
	_G.UIManager():getUIViewByName("worldmatch_shangzhenxuanze"):setUserString("SrcUIName", this:getName());
	_G.UIManager():FireEvent2s(_G.UE_SHOW, "newFriend", ""..index, "worldmatch_shangzhenxuanze");
end
