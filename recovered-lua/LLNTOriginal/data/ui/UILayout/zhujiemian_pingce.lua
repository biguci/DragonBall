
--5518 S 5519 SS 5520 SSS 5521 A 5522 B 5523 C
local iconTable = {};

local item_lineData = {};
local item_profile = {};

function init()
	local thisLayout = this:getLayout();
	local tempItemData = {};
	tempItemData[0] = _G.CTypeCast:findLayout(thisLayout, "itemData_1");
	tempItemData[1] = _G.CTypeCast:findLayout(thisLayout, "itemData_2");
	tempItemData[2] = _G.CTypeCast:findLayout(thisLayout, "itemData_3");
	itemData_3 = _G.CTypeCast:findLayout(thisLayout, "itemData_3");

	btn_back = _G.CTypeCast:findButton(thisLayout, "btn_back");
	btn_tips = _G.CTypeCast:findImageView(thisLayout, "btn_tips");
	title_content = _G.CTypeCast:findText(thisLayout, "title_content"); 
	item_btn_1_1 = _G.CTypeCast:findButton(thisLayout, "item_btn_1_1");
	item_btn_1_2 = _G.CTypeCast:findButton(thisLayout, "item_btn_1_2");
	item_btn_2_1 = _G.CTypeCast:findButton(thisLayout, "item_btn_2_1");
	item_btn_2_2 = _G.CTypeCast:findButton(thisLayout, "item_btn_2_2");
	pc_scroll = _G.CTypeCast:findScrollView(thisLayout, "pc_scroll");
	pingce_txt1 = _G.CTypeCast:findText(thisLayout, "pingce_txt1");
	pingce_txt2 = _G.CTypeCast:findText(thisLayout, "pingce_txt2");
	pingce_txt3 = _G.CTypeCast:findText(thisLayout, "pingce_txt3");
	pingce_txt4 = _G.CTypeCast:findText(thisLayout, "pingce_txt4");
	pingce_txt5 = _G.CTypeCast:findText(thisLayout, "pingce_txt5");
	pingce_txt6 = _G.CTypeCast:findText(thisLayout, "pingce_txt6");
	pingce_txt7 = _G.CTypeCast:findText(thisLayout, "pingce_txt7");
	pingce_txt8 = _G.CTypeCast:findText(thisLayout, "pingce_txt8");
	pingce_txt9 = _G.CTypeCast:findText(thisLayout, "pingce_txt9");

	pingce_txt1:setString(_G.TextManager():getText("pingce_txt1"))
	pingce_txt2:setString(_G.TextManager():getText("pingce_txt2"))
	pingce_txt3:setString(_G.TextManager():getText("pingce_txt3"))
	pingce_txt4:setString(_G.TextManager():getText("pingce_txt1"))
	pingce_txt5:setString(_G.TextManager():getText("pingce_txt4"))
	pingce_txt6:setString(_G.TextManager():getText("pingce_txt3"))
	pingce_txt7:setString(_G.TextManager():getText("pingce_txt5"))
	pingce_txt8:setString(_G.TextManager():getText("pingce_txt6"))
	pingce_txt9:setString(_G.TextManager():getText("pingce_txt3"))

	for i = 0, 2 do
		item_lineData[i] = {};
		for j = 0, 2 do
			item_lineData[i][j] = {};
			item_lineData[i][j][0] = _G.CTypeCast:findLoadingBar(tempItemData[i], "item_bar_"..(i + 1).."_"..(j + 1));
			item_lineData[i][j][1] = _G.CTypeCast:findText(tempItemData[i], "item_lv_"..(i + 1).."_"..(j + 1));
			item_lineData[i][j][2] = "";
		end
		item_profile[i] = _G.CTypeCast:findImageView(tempItemData[i], "item_icon_"..(i + 1));
	end
	
	for i = 0, 5 do
		iconTable[i] = {};
	end
	iconTable[0][0] = "C";iconTable[0][1] = 5523;
	iconTable[1][0] = "B";iconTable[1][1] = 5522;
	iconTable[2][0] = "A";iconTable[2][1] = 5521;
	iconTable[3][0] = "S";iconTable[3][1] = 5518;
	iconTable[4][0] = "SS";iconTable[4][1] = 5519;
	iconTable[5][0] = "SSS";iconTable[5][1] = 5520;
	
	
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)

	if _ue == _G.UE_SHOW then
		this:show();
		initData();
		
	elseif _ue == _G.UE_HIDE then
		this:close();
		
	elseif _ue == _G.UE_UPDATE then
		initData();
		
	elseif _ue == _G.UE_RECEIVE_BROADCAST then
		
	end

end

function onLoadJson(_result, _jsonString)

end

function onClick(_sender)
	local name = _sender:getName();
	if name == "btn_back" then
		this:close();
	elseif _G.SuperTools():hasTag(name, "item_btn_") == true then	
		local t = _G.SuperTools():splitString(name, "_", 2);
		local index = _G.SuperTools():splitString(name, "_", 3);
		jumpToUI(t, index);
	end
end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	--_sender 对应list , _touchSender 对应点中的控件 

end

function initData()
--[[
	btn_tips
	title_content
	title_icon
	item_icon_1
	item_icon_2
	item_icon_3
英雄战力评测:	
1	基础战力 基础值+升级
2	进阶战力 纯升阶
装备战力评测:
3	基础战力 基础值+强化
4	强化战力 纯精炼
符文战力评测:
5	符文战力 基础值+升级
6	精华战力 基础值+升级
--]]
	local fightList = {};
	local teamSize = _G.TeamManager():getMemberNum();
	for i = 0, teamSize - 1 do
		local heroId = _G.TeamManager():getHeroIdByIndex(i);
		local heroProp = _G.HeroManager():getHeroFromCallMap(heroId):getProperty();
		local heroBasicProp = heroProp:getHeroData();
		fightList[i] = {};
--		英雄战力评测:	
--		1	基础战力
		local herFinalDataStr = _G.HeroManager():getHeroFromCallMap(heroId):getProfileDataForView();
		for j = 0, 5 do
			fightList[i][j] =  _G.SuperTools():splitString(herFinalDataStr, ",", j);
		end
	end
	
	local fightSum = {};
	for i = 0, 5 do
		fightSum[i] = 0;
	end
	_G.print("========#fightList:"..#fightList);
	for i = 0, #fightList do
		fightSum[0] = fightSum[0] + fightList[i][0];
		fightSum[1] = fightSum[1] + fightList[i][1];
		fightSum[2] = fightSum[2] + fightList[i][2];
		fightSum[3] = fightSum[3] + fightList[i][3];
		fightSum[4] = fightSum[4] + fightList[i][4];
		fightSum[5] = fightSum[5] + fightList[i][5];
	end
	
	for i = 0, #fightSum do
		_G.print("========fightSum:"..fightSum[i]);
	end
	
	local teamLv = _G.UserManager():getLevel();
	local ret = "";
	
	for i = 0, #item_lineData do
		local sumFight = 0;
		local sumMaxFight = 0;
		for j = 0, #item_lineData[i]-1 do
			local fight = fightSum[i*2+j];
			ret = _G.FightProfileTable():getItem3(i+1, j+1, teamLv, fight);
			_G.print("=====ret:"..ret);
			local maxFight, lvName = parseResult(ret);
--			_G.print("===teamLv:"..teamLv.." fight:"..fight.."  maxFight:"..maxFight.." lvName:"..lvName);
			sumFight = sumFight + _G.tonumber(fight);
			sumMaxFight = sumMaxFight + _G.tonumber(maxFight);
			item_lineData[i][j][0]:setPercent(fight/_G.tonumber(maxFight)*100);
			item_lineData[i][j][1]:setString(lvName.._G.TextManager():getText("Lv"));
			
			item_lineData[i][j][2] = lvName;
		end
		item_lineData[i][2][0]:setPercent(sumFight/sumMaxFight*100);
		ret = _G.FightProfileTable():getItem2(i+1, 2, sumFight/sumMaxFight);
		_G.print("===sumFight/sumMaxFight:"..sumFight/sumMaxFight.."   :"..ret);
		item_lineData[i][2][1]:setString(ret.._G.TextManager():getText("Lv"));
		item_lineData[i][2][2] = ret;
		
		local iconId = getIcon(ret);
		_G.print("====iconId:"..iconId);
		item_profile[i]:loadTexture(iconId);
	end
	
	pc_scroll:scrollToTop(0, false);
	
	local lineDataSize = _G.tonumber(#item_lineData);
	if teamLv >= _G.SYS_OPENLV_RUNE then
		itemData_3:setVisible(true);
	else
		itemData_3:setVisible(false);
		lineDataSize = lineDataSize - 1;
	end
	
	local tipStr = "";
	for i = 0, lineDataSize do
		_G.print("============item_lineData[i][2][2]:"..item_lineData[i][2][2]);
		if _G.SuperTools():isBelongStringSet(item_lineData[i][2][2], "B,C") == true then
			if tipStr ~= "" then
				tipStr = tipStr..",";
			end
			tipStr = tipStr.._G.TextManager():getText("s"..(i+1));
		end
	end
	if tipStr ~= "" then
		title_content:setString(_G.TextManager():getText2("power_up", tipStr));
	else
		title_content:setString(_G.TextManager():getText("power_top"));
	end
	
end

function getIcon(_key)
	local ret = iconTable[0][1];
	for i = 0, #iconTable do
		if _key == iconTable[i][0] then
			ret = iconTable[i][1];
		end
	end
	return ret;
end

--结算解析
function parseResult(_ret)
	local maxFight = _G.SuperTools():splitString(_ret, ",", 0);
	local lvName = _G.SuperTools():splitString(_ret, ",", 1);
	return maxFight, lvName;
end

--跳转到指定界面
function jumpToUI(_type, _index)
	_G.print("======jumpToUI _type:".._type.."  _index:".._index);
	local data = _G.FightProfileTable():getItem(_type, _index);
	if data ~= nil then
		_G.print("========targetUI:"..data.targetUI);
		_G.UIManager():getUIViewByName(data.targetUI):setUserString("SrcUIName", this:getName());
		if data.targetUI == "beibao" then
			_G.UIManager():FireEvent2f(_G.UE_SHOW, _G.OPEN_BAG_TYPE.NORMAL_OPEN, _G.BAG_STATE.EQUIP, data.targetUI);
		elseif data.targetUI == "yingxiong_shengjie" then
			local heroId = _G.TeamManager():getHeroIdByIndex(0);
			_G.UIManager():FireEvent1s(_G.UE_SHOW, heroId, data.targetUI);
		else
			_G.UIManager():FireEvent(_G.UE_SHOW, data.targetUI);
		end
	end
end

