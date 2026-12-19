--[[
	对手的防守阵容
--]]
local rootNode
local playuuid = 0

function init()
	rootNode = this:getLayout();

	local txttitle = _G.CTypeCast:findText(rootNode, "txttitle");
	local txttips = _G.CTypeCast:findText(rootNode, "txttips");

	txttips:setString(_G.TextManager():getText("jbs30"))
	
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)
	if _ue == _G.UE_SHOW then
		playuuid = _arg0
		_G.sendC2SCmd("championships:pkTeamInfo:".._arg0)
		this:show();
	elseif _ue == _G.UE_HIDE then
		this:hide();
	end

end

function onLoadJson(_result, _jsonString)
	if(_jsonString == nil) then
		return;
	end
	_G.print("opponentinfo jsonString:" .. _jsonString);
	local content = _G.cjson.decode(_jsonString);
	showTeam(content.heros)
end

function showTeam(data)
	local heroTB = {}
	for i=1,4 do
		heroTB[i] = {}
		heroTB[i].btnhero = _G.CTypeCast:findImageView(rootNode, "btnhero_"..i);
		heroTB[i].heroicon = _G.CTypeCast:findImageView(rootNode, "heroicon_"..i);
		heroTB[i].herokuan = _G.CTypeCast:findImageView(rootNode, "herokuan_"..i);
		heroTB[i].herolv = _G.CTypeCast:findTextBMFont(rootNode, "herolv_"..i);

		heroTB[i].btnhero:loadTexture(_G.itemBackgroundMap[1])
		heroTB[i].herokuan:loadTexture(_G.itemKuangMap[1])
		heroTB[i].herolv:setVisible(false)
		heroTB[i].heroicon:setVisible(false)
	end

	for k,v in _G.pairs(data) do
		local iconId = _G.HeroTable():getItemById(v.heroId).photoId;
		-- _G.print("---heroId, iconId--",v.heroId, iconId)
		heroTB[k].btnhero:loadTexture(_G.itemBackgroundMap[v.star])
		heroTB[k].heroicon:loadTexture(iconId)
		heroTB[k].herokuan:loadTexture(_G.itemKuangMap[v.star])
		heroTB[k].herolv:setString("LV"..v.lv)
		heroTB[k].heroicon:setVisible(true)
		heroTB[k].herolv:setVisible(true)
	end
end

function onClick(_sender)
	local name = _sender:getName();
	_G.print("opponentinfo name: ", name) 
	if _G.SuperTools():hasTag(name, "btnhero") then 
		local index = _G.SuperTools():getNumByWidgetName(name, "_");
		if index > 4 then
			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("jbs27"), "", "", "tanchukuang");
		else
			_G.sendC2SCmd("championships:heroTeamInfo:"..playuuid..":"..index)
		end
		return
	end

	if name == "btngo" then
		--今日挑战次数已无

		--进入战斗
		_G.battle_setFightType(14);
		_G.UIManager():addFightHideUI("worldmatch_main");
		_G.UIManager():addFightHideUI("main");
		this:hide()
		_G.sendC2SCmd("championships:fight:"..playuuid)
		_G.SuperTools():setDelayTimeForBtn(_sender)
	elseif name == "btnclose" then
	 	this:hide()
	end
end
