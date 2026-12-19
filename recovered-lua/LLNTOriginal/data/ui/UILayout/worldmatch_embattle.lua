--[[
	布阵
--]]
local tabBtnTB = {}
local tabTeamBtnTB = {}
local heroWidgetTB = {} --英雄动画
local teamWidgetTB = {} --队伍

local emptyIcon4
local emptyLock4

local curTeamType = _G._WorldTeamType_Attack --当前队伍类型  攻击/防守
local curTeamIndex = 0 --当前队伍下标 从0开始

local heroLockLayout = nil
local heroOpenLayout = nil

function init()
	local rootNode = this:getLayout();
	
	for i=1,2 do
		tabBtnTB[i] = {}
		tabBtnTB[i].tabBtnTxt = _G.CTypeCast:findImageView(rootNode, "tabBtnTxt"..i);
		tabBtnTB[i].tabBtn = _G.CTypeCast:findButton(rootNode, "tabBtn_"..i);
	end

	for i=1,3 do
		tabTeamBtnTB[i] = {}
		tabTeamBtnTB[i].teamTabImg = _G.CTypeCast:findImageView(rootNode, "teamTabImg_"..i);
		tabTeamBtnTB[i].teamTabTxt = _G.CTypeCast:findText(rootNode, "txtteam"..i);
		tabTeamBtnTB[i].teamTabNum = _G.CTypeCast:findText(rootNode, "txtteamnum"..i);

		tabTeamBtnTB[i].teamTabTxt:setString(_G.TextManager():getText2("worldmatch_dui", i))
	end
	
	for i=1,4 do
		heroWidgetTB[i] = {}
		heroWidgetTB[i].heropower = _G.CTypeCast:findTextBMFont(rootNode, "heropower"..i);
		heroWidgetTB[i].herospine = _G.CTypeCast:findLayout(rootNode, "herospine"..i);
		heroWidgetTB[i].modBg = _G.CTypeCast:findImageView(rootNode, "curModBg"..i);
	end

	for i=1,4 do
		teamWidgetTB[i] = {}
		teamWidgetTB[i].teambg = _G.CTypeCast:findImageView(rootNode, "teambg"..i);
		teamWidgetTB[i].teamicon = _G.CTypeCast:findImageView(rootNode, "teamicon"..i);
		teamWidgetTB[i].teamkuan = _G.CTypeCast:findImageView(rootNode, "teamkuan"..i);
		teamWidgetTB[i].hasTeam = _G.CTypeCast:findImageView(rootNode, "hasTeam"..i);
		teamWidgetTB[i].emptyBg = _G.CTypeCast:findButton(rootNode, "emptyBg_"..i);
		teamWidgetTB[i].teamLv = _G.CTypeCast:findText(rootNode, "teamLv"..i);
		--teamWidgetTB[i].emptyBg:setScale(0.8)
		
		teamWidgetTB[i].hasTeam:setVisible(false)
		local txtpos = _G.CTypeCast:findText(rootNode, "txtpos"..i);
		txtpos:setString(_G.TextManager():getText2("jbs10",i))
	end

	emptyIcon4 = _G.CTypeCast:findImageView(rootNode, "emptyIcon4");
	emptyLock4 = _G.CTypeCast:findImageView(rootNode, "emptyLock4");
	local txttip = _G.CTypeCast:findText(rootNode, "txttip");
	txttip:setString(_G.TextManager():getText("worldmatch_embattletip"))
	
	heroLockLayout = _G.CTypeCast:findLayout(rootNode,"heroLayout4_suo")
	heroOpenLayout = _G.CTypeCast:findLayout(rootNode,"heroLayout4_open")
	local heroLockTip = _G.CTypeCast:findText(rootNode,"heroLayout4_suo_lv")
	heroLockTip:setString("".._G.WM_EMBATTLE_FOURTH_OPENLV.._G.TextManager():getText("jssgw_openlv"))
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)
	if _ue == _G.UE_SHOW then
		onClickTabBtn(1)
		if _arg0 == 1 then
			_G.sendC2SCmd("championships:cancelFormationRedPoint")
		end
		this:show();
	elseif _ue == _G.UE_UPDATE then
		if _arg0 == "worldmatch_teamChange" then
			updateTeamHeroMsg()
		elseif _arg0 == "worldmatch_friendChange" then
			updateTeamHeroMsg()
		end
	elseif _ue == _G.UE_HIDE then
		this:hide();
	end

end

function onLoadJson(_result, _jsonString)
	if(_jsonString == nil) then
		return;
	end
	_G.print("embattle jsonString:" .. _jsonString);
	local content = _G.cjson.decode(_jsonString);
	
end

function onClick(_sender)
	local name = _sender:getName();
	if _G.SuperTools():hasTag(name, "tabBtn") then  
		local index = _G.SuperTools():getNumByWidgetName(name, "_");
		onClickTabBtn(index)
		return
	end

	if _G.SuperTools():hasTag(name, "teamTabBtn") then  
		local index = _G.SuperTools():getNumByWidgetName(name, "_");
		onClickTabTeamBtn(index)
		return
	end

	if _G.SuperTools():hasTag(name, "emptyBg") or _G.SuperTools():hasTag(name, "teambg") then  
		local index = _G.SuperTools():getNumByWidgetName(name, "_");
		if _G.SuperTools():hasTag(name, "teambg") then
			index = _G.SuperTools():getNumByWidgetName(name, "eambg");
		end
		onClickEmptyBtn(index)
		return
	end

	if name == "btnannounce" then
		_G.UIManager():FireEvent(_G.UE_SHOW, "worldmatch_announce");
	elseif name == "btnclose" then
		_G.UIManager():FireEvent1f(_G.UE_UPDATE, 2, "worldmatch_main");
		this:hide()
	elseif name == "btncheer" then
		_G.UIManager():FireEvent(_G.UE_SHOW, "worldmatch_cheer");
	elseif name == "btnsave" then

	end
end

local tabBtnSelImg = {}
local tabBtnNorImg = {}
tabBtnSelImg[1] = "20197"
tabBtnSelImg[2] = "20192"
tabBtnNorImg[1] = "20196"
tabBtnNorImg[2] = "20191"
function onClickTabBtn(idx)
	for k,v in _G.pairs(tabBtnTB) do
		if idx == k then
			v.tabBtn:setEnabled(false)
			v.tabBtnTxt:loadTexture(tabBtnSelImg[k]);
		else
			v.tabBtn:setEnabled(true)
			v.tabBtnTxt:loadTexture(tabBtnNorImg[k]);
		end
	end
	
	if idx == 1 then
		curTeamType = _G._WorldTeamType_Attack
	elseif idx == 2 then
		curTeamType = _G._WorldTeamTypes_Defend
	end
	
	onClickTabTeamBtn(1)
end

local teamTabSelImg = {}
teamTabSelImg[1] = "10309"
teamTabSelImg[2] = "10310"
teamTabSelImg[3] = "10311"

local selColor = _G.SuperTools():createColor4B("F69701")
local norColor = _G.SuperTools():createColor4B("FFFFFF")
function onClickTabTeamBtn(idx)
	for k,v in _G.pairs(tabTeamBtnTB) do
		if idx == k then
			v.teamTabImg:loadTexture(teamTabSelImg[k])
			v.teamTabTxt:setTextColor(selColor);
			v.teamTabNum:setTextColor(selColor);
			--v.teamTabImg:setSize(156,118)
		else
			v.teamTabImg:loadTexture(10308)
			v.teamTabTxt:setTextColor(norColor);
			v.teamTabNum:setTextColor(norColor);
			--v.teamTabImg:setSize(156,118)
		end
	end
	
	curTeamIndex = idx - 1
	updateTeamHeroMsg()
end

function onClickEmptyBtn(idx)
	_G.print("--onClickEmptyBtn---idx---", idx)
	if idx == 4 then
		local playLv = _G.UserManager():getLevel();
		if playLv < _G.WM_EMBATTLE_FOURTH_OPENLV then
			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText2("jbs28", 70), "".._G.WM_EMBATTLE_FOURTH_OPENLV, "", "tanchukuang");
			return;
		end
	end
	_G.UIManager():getUIViewByName("worldmatch_shangzhenxuanze"):setUserString("SrcUIName", this:getName());
	
	local teamType = 2
	if curTeamType == _G._WorldTeamType_Attack then
		teamType = 1
	end
	_G.UIManager():FireEvent4s(_G.UE_SHOW, "embattle", ""..idx, ""..teamType, ""..curTeamIndex,"worldmatch_shangzhenxuanze");
end

--更新队伍信息
function updateTeamHeroMsg()

	
	for i=1,3 do
		local teamNum = _G.WorldTeamManager():getWorldTeamHeroCount(curTeamType,i - 1);
		local teamMax = _G.WORLDMACTH_TEAM_MAX;
		tabTeamBtnTB[i].teamTabNum:setString(teamNum.."/"..teamMax);
	end
	
	for i=1,4 do
		_G.SuperTools():removeAllSpine(heroWidgetTB[i].herospine)
		heroWidgetTB[i].heropower:setString("")
		heroWidgetTB[i].modBg:setVisible(false)
		teamWidgetTB[i].teambg:setVisible(false)
	end
	local playLv = _G.UserManager():getLevel();
	local openCount = (playLv < _G.WM_EMBATTLE_FOURTH_OPENLV) and 3 or 4 
	
	heroLockLayout:setVisible(playLv < _G.WM_EMBATTLE_FOURTH_OPENLV)
	emptyIcon4:setVisible(playLv >= _G.WM_EMBATTLE_FOURTH_OPENLV)
	emptyLock4:setVisible(playLv < _G.WM_EMBATTLE_FOURTH_OPENLV)
	heroOpenLayout:setVisible(playLv >= _G.WM_EMBATTLE_FOURTH_OPENLV)
	
	_G.WorldTeamManager():updateCurTeamTypeAndIndex(curTeamType,curTeamIndex)
	for i =1,openCount do
		local heroId = _G.WorldTeamManager():getWorldTeamHeroId(curTeamType,curTeamIndex,i)
		
		local controlHero = _G.HeroManager():getHeroFromCallMap(heroId)
		
		if controlHero ~= nil then
			local heroProp = controlHero:getProperty();
			local heroData = heroProp:getHeroData();
			
			local photoId = heroData.photoId
			local shareId = heroData.id
			local star = heroProp:getStar()
			local level = heroProp:getLevel()
			local animationId = heroData.animationId
			local txKuangId = _G.itemKuangMap[star];
			local bgId = _G.itemBackgroundMap[star];
			local fightdata = controlHero:getFightDataForWorldMacth(true,curTeamType,true)
			
			
			teamWidgetTB[i].teamkuan:loadTexture(txKuangId)
			teamWidgetTB[i].teambg:loadTexture(bgId)
			teamWidgetTB[i].teamicon:loadTexture(photoId)
			teamWidgetTB[i].emptyBg:setVisible(false)
			teamWidgetTB[i].teambg:setVisible(true)
			--teamWidgetTB[i].hasTeam:setVisible(true)
			teamWidgetTB[i].hasTeam:setVisible(false)
			teamWidgetTB[i].teamLv:setString("lv "..level)
			
			heroWidgetTB[i].heropower:setString(""..fightdata.fightPower)
			local modTxt,modTxtColor,modIcon = _G.getCurWorldmatchModTxtAndColor(""..shareId)
			--_G.Print("modIcon : "..modIcon.."  ,i : "..i)
			if modIcon ~= "" then
				heroWidgetTB[i].modBg:loadTexture(modIcon)
				heroWidgetTB[i].modBg:setVisible(true)
			end
			_G.SuperTools():displaySpine(heroWidgetTB[i].herospine, ""..animationId,"idle",0.8,_G.SPINE_SHOW_WORLDMATCH_EMBATTLE,true);
		else
			teamWidgetTB[i].emptyBg:setVisible(true)
			teamWidgetTB[i].hasTeam:setVisible(false)
			heroWidgetTB[i].heropower:setString("")
			teamWidgetTB[i].teambg:setVisible(false)
		end
		
	end
end
