local heroList
local heroTableView
local heroItemLayout
local useType = "";
local curTeamSeat = -1;  

local size = -1
local lineNum = 3

local curTeamType = _G._WorldTeamType_Attack --当前队伍类型  攻击/防守
local curCallMapType = _G._CMType_None --精灵获取类型
local curTeamIndex = "0"  --第几队
local curSeatHeroId = "" --当前选择位置的上阵精灵id

function init()
	local rootNode = this:getLayout();
	
	local layer = _G.UIManager():getUIViewByName("Item_worldmatch_shangzhenxuanze"):getLayout():findChildByName("itemLayout");
	heroItemLayout = _G.CTypeCast:cast_Layout(layer);
	
	heroList = _G.CTypeCast:findListView(rootNode, "heroList");
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2, _arg3)
	if _ue == _G.UE_SHOW then
		this:show()
		_G.print("--onLuaEvent--_arg0, _arg1, _arg2---", _arg0, _arg1, _arg2)
		useType = _arg0;
		--队伍上下阵
		if useType == "embattle" then
			curTeamSeat = _arg1;
			curTeamIndex = _arg3
			if _arg2 == "1" then
				curTeamType = _G._WorldTeamType_Attack
				curCallMapType = _G._CMType_WorldTeamAttact
			elseif _arg2 == "2" then
				curTeamType = _G._WorldTeamTypes_Defend
				curCallMapType = _G._CMType_WorldTeamDefend
			end
			
			--上下阵选择界面前 一定要调用这个设置当前队伍和座位
			_G.SuperTools():setValue("_CMType_ChangeWorldTeam", curTeamIndex..":"..curTeamSeat);
			curSeatHeroId = _G.WorldTeamManager():getWorldTeamHeroId(curTeamType,_G.tonumber(curTeamIndex),curTeamSeat)
			--_G.print("curSeatHeroId : "..curSeatHeroId.."  curTeamIndex : "..curTeamIndex.."  curTeamSeat : "..curTeamSeat)
		--助威
		elseif "newFriend" == useType then
			curCallMapType = _G._CMType_WorldTeamFriends
			curTeamSeat = _arg1;
		end
		
		initData();
	elseif _ue == _G.UE_HIDE then
		this:hide();
	end

end

function onLoadJson(_result, _jsonString)
	if(_jsonString == nil) then
		return;
	end
	_G.print("worldmatch shangzhenxuanze jsonString:" .. _jsonString);
	local content = _G.cjson.decode(_jsonString);
	initData()
end

function initData()
	
	_G.TeamManager():updateCallHeroMap(); 
	_G.WorldTeamManager():updateCurTeamTypeAndIndex(curTeamType,curTeamIndex)
	_G.TeamManager():setCallMapType(curCallMapType);
	size = _G.TeamManager():getHeroToCallSize();
	_G.print("initData size:", size);
	heroList:removeAllChildren();
	heroTableView = _G.CustomTableView:create(heroList, _G.math.ceil(size / lineNum), heroItemLayout, lineNum); 
	heroTableView:scrollToTop(heroList)
end

function onClick(_sender)
	local name = _sender:getName();
	if name == "btn_back" then
		this:hide()
	end
end

function setTableViewCell(_layout, _row)
	for i = 0, 2 do
		local index = _row * lineNum + i;
		local item = _layout:getChildByName(""..i);
		item = _G.CTypeCast:cast_Layout(item);
		
		--_G.print("size : "..size.."   index : "..index)
		if index < size then 		
			heroDataParse(index, item);
		else
			item:setVisible(false);
		end
	end
end


function heroDataParse(index, needItem)
	needItem:setVisible(true);
	local heroProp = _G.TeamManager():getHeroPropFromCallMap(index);
	local heroBasicProp = heroProp:getHeroData();
	
	local heroId = heroProp:getInstanceId();
	local controlHero = _G.TeamManager():getHeroFromCallMap(heroId)
	local shareId = heroBasicProp.id
	local temp_teamIndex = _G.WorldTeamManager():getWorldTeamIndex(heroId,curTeamType)
	
	--更新当前精灵的战力数据
	if temp_teamIndex ~= -1 then
		_G.WorldTeamManager():updateCurTeamTypeAndIndex(curTeamType,temp_teamIndex)
	end
	
	local fightdata = controlHero:getFightDataForWorldMacth(true,curTeamType,true)
	--_G.WorldTeamManager():updateCurTeamTypeAndIndex(curTeamType,curTeamIndex)
	
	local heroIcon = _G.CTypeCast:findImageView(needItem, "heroIcon");
	heroIcon:loadTexture(""..heroBasicProp.photoId);
	local heroBackground = _G.CTypeCast:findImageView(needItem, "heroBackground");
	local heroKuan = _G.CTypeCast:findImageView(needItem, "heroKuang");
	heroBackground:loadTexture(_G.getPinjieBackground(heroProp:getStar()));
	heroKuan:loadTexture(_G.itemKuangMap[heroProp:getStar()]);
	local heroName = _G.CTypeCast:findText(needItem, "heroName");
	heroName:setString(heroBasicProp.name);
	local teamnum = _G.CTypeCast:findText(needItem, "teamnum");
	
	local heroLv = _G.CTypeCast:findText(needItem, "heroLv");
	--local heroLv2 = _G.CTypeCast:findText(needItem, "heroLv2");
	--heroLv2 = _G.RichText:create(heroLv2);
	-- local newHeroLv = _G.CTypeCast:findRichText(needItem, "heroLv_richText");
	local msgStr = "lv"..heroProp:getLevel();
	local msgStr2 = "";
	local heroRebirthLv = heroProp:getRebirthLv();
	local heroStrengthenLv = heroProp:getStrengthenLv();

	if heroRebirthLv > 0 then
		msgStr2 = ""..heroRebirthLv.._G.TextManager():getText("zhuan");
	end
	
	if heroStrengthenLv > 0 then
		msgStr2 = msgStr2.." "..heroStrengthenLv.._G.JIESTR;
	end
	heroLv:setString(msgStr.." "..msgStr2);

	local heroJob = _G.CTypeCast:findImageView(needItem, "heroJob");
	heroJob:loadTexture(""..heroBasicProp.jobIcon);
		
	local ballList = {};
	for i = 0, 6 do
		ballList[i] = _G.CTypeCast:findImageView(needItem, "ball"..(i + 1));
	end
	setBallNum(ballList, heroProp:getStar());
		
	--if true then
		local noProp = needItem:findChildByName("noProp");
		local prop = needItem:findChildByName("prop");
		prop:setVisible(false)
		local percentage1 = _G.CTypeCast:findText(needItem, "percentage1");
		local percentage2 = _G.CTypeCast:findText(needItem, "percentage2");
			
		local btn_left = _G.CTypeCast:findButton(needItem, "btn_left");
		local btn_right = _G.CTypeCast:findButton(needItem, "btn_right");
		btn_left:setSwallowTouches(false);
		btn_right:setSwallowTouches(false);
		local leftIcon = _G.CTypeCast:findText(needItem, "leftIcon");
		local rightIcon = _G.CTypeCast:findText(needItem, "rightIcon");

		local szxz_attack_txt = _G.CTypeCast:findText(needItem, "szxz_attack_txt");
		local szxz_hp_txt = _G.CTypeCast:findText(needItem, "szxz_hp_txt");
		local szxz_noprop_txt = _G.CTypeCast:findText(needItem, "szxz_noprop_txt");
		
		local propImage = _G.CTypeCast:findImageView(needItem,"propImage")
		local hpImage = _G.CTypeCast:findImageView(needItem,"hpImage")
		local hpProgress = _G.CTypeCast:findLoadingBar(needItem,"hpProgress")
		local curModBg = _G.CTypeCast:findImageView(needItem,"curModBg")
		curModBg:setVisible(false)
		hpImage:setVisible(false)
		propImage:setVisible(true)	
		szxz_attack_txt:setString(_G.TextManager():getText("gongji"))
		szxz_hp_txt:setString(_G.TextManager():getText("shengming"))
		
		local zhanli = " "..fightdata.fightPower
		szxz_noprop_txt:setString(_G.TextManager():getText("zhandouli")..zhanli)
			
		if useType == "embattle" then 
			local worldTeamIndex = _G.WorldTeamManager():getWorldTeamIndex(heroId,curTeamType);
			if worldTeamIndex == -1 then
				
				if curSeatHeroId ~= "" then
					leftIcon:setString(_G.TextManager():getText("yingxiong_xiangqingtxtreplace"));
				else
					leftIcon:setString(_G.TextManager():getText("tanchu_shangzhenxuanze_yxhbcenterIcon2"));
				end
				teamnum:setVisible(false)
			else
				teamnum:setVisible(true)
				
				local ShowWorldTeamIndex = _G.tostring(worldTeamIndex + 1)
				local teamTxt = _G.TextManager():getText2("worldmatch_hero_team",ShowWorldTeamIndex)
				teamnum:setString(teamTxt)
				leftIcon:setString(_G.TextManager():getText("tanchu_shangzhenxuanze_yxhbcenterIcon1"));
			end
			
			rightIcon:setString(_G.TextManager():getText("tchcjjd_tips1"));
			noProp:setVisible(true);
			prop:setVisible(not noProp:isVisible());	
			
		elseif useType == "newFriend" then   
			teamnum:setVisible(false)
			local isExistInFriend = _G.WorldTeamManager():isExistInFriends(heroId);
			leftIcon:setString(_G.TextManager():getText("tanchu_shangzhenxuanze_yxhbleftIcon1"));
			if isExistInFriend == false then
				rightIcon:setString(_G.TextManager():getText("tanchu_shangzhenxuanze_yxhbrightIcon"));
			else
				rightIcon:setString(_G.TextManager():getText("tanchu_shangzhenxuanze_yxhbleftIcon2"));
			end
			
			noProp:setVisible(false);
			prop:setVisible(not noProp:isVisible());
			local str1, str2 = getBuffData(heroProp);
			percentage1:setString(str1);
			percentage2:setString(str2);	
		end
	--end		
end

function CustomTableViewCell_onTouch(_touchWidget, _row, _itemLayout, _touchType)
	local col = _touchWidget:getUserString("MyIndex");
	local index = _row * 3 + _G.tonumber(col);
	selectItem(_row, _G.tonumber(col), _touchWidget, _itemLayout);
end

function selectItem(_row, _col, _touchSender, _itemLayout)
	local name = _touchSender:getName();
	local index = _row * 3 + _col;
	local heroProp = _G.TeamManager():getHeroPropFromCallMap(index);
	local heroId = heroProp:getInstanceId();
	_G.print("selectItem--name--useType, _row,  _col:  ", name, useType, _row,  _col);
	lastIndex = index;
	lastHeroItem = _itemLayout;
	if useType == "embattle" then
		if name == "btn_left" then	--上/下阵
			changeTeam(heroId)
			closeUI();
		elseif name == "btn_right" then	--查看
			if curTeamType == _G._WorldTeamType_Attack then
				_G.UIManager():FireEvent2s(_G.UE_SHOW,heroId,"isWorldAttact","zhujiemian_hero")
			elseif curTeamType == _G._WorldTeamTypes_Defend then
				_G.UIManager():FireEvent2s(_G.UE_SHOW,heroId,"isWorldDefend","zhujiemian_hero")
			end
			closeUI();
		end
	elseif useType == "newFriend" then
		if name == "btn_left" then	--升阶
			local uiName = this:getUserString("SrcUIName", true);
			_G.UIManager():getUIViewByName("yingxiong_shengjie"):setUserString("SrcUIName", uiName);
			_G.UIManager():FireEvent1s(_G.UE_SHOW, heroId, "yingxiong_shengjie");
		elseif name == "btn_right" then	--放入/卸载
			changeFriends(heroId)
		end
	end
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

function closeUI()
	heroList:removeAllChildren();
	this:hide();
	_G.UIManager():FireEvent1s(_G.UE_UPDATE, "removeListItem", this:getName());
end

--上下阵
function changeTeam(_heroId)

	local isExistInTeam = _G.WorldTeamManager():isExistInWorldTeam(_heroId,curTeamType)
	local seat = curTeamSeat
	local teamIndex = curTeamIndex
	if isExistInTeam then
		seat = _G.WorldTeamManager():getWorldTeamPos(_heroId,curTeamType)
		teamIndex = _G.WorldTeamManager():getWorldTeamIndex(_heroId,curTeamType)
	end
	
	local cmd = "championships:modifyFormation:"
	if curTeamType == _G._WorldTeamType_Attack then
		cmd = cmd.."0:"..teamIndex..":"..seat..":".._heroId
	else
		cmd = cmd.."1:"..teamIndex..":"..seat..":".._heroId
	end
	if isExistInTeam then
		cmd = cmd..":-1" --下阵
	else
		cmd = cmd..":0" --上阵
	end
	_G.print("curTeamSeat : "..curTeamSeat)
	_G.print("changeTeam : "..cmd)
	_G.sendC2SCmd(cmd)
	
	closeUI()
	
end
--小伙伴
function changeFriends(_heroId)
	local isExistInFriend = _G.WorldTeamManager():isExistInFriends(_heroId)
	local cmd = "championships:switchSupportMember:"
	if isExistInFriend then
		--卸下
		cmd = cmd.._heroId..":-1"
	else
		--放入
		cmd = cmd.._heroId..":"..curTeamSeat..":0"
	end
	
	_G.print("changeFriends : "..cmd)
	_G.sendC2SCmd(cmd)
	
	closeUI()
end





