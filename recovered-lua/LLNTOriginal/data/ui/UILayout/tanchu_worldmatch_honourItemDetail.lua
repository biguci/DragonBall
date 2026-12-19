--[[
	排行榜玩家的防守阵容
--]]
local rootNode
local playeruuid
function init()
	rootNode = this:getLayout();

	local txttitle = _G.CTypeCast:findText(rootNode, "txttitle");
	local txtlianmeng = _G.CTypeCast:findText(rootNode, "txtlianmeng");

	txttitle:setString(_G.TextManager():getText("team_info"))
	txtlianmeng:setString(_G.TextManager():getText("team_tong"))
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)
	if _ue == _G.UE_SHOW then
		_G.sendC2SCmd("championships:rankPkTeamInfo:".._arg0)
		this:show();
	elseif _ue == _G.UE_HIDE then
		this:hide();
	end

end

function onLoadJson(_result, _jsonString)
	if(_jsonString == nil) then
		return;
	end
	_G.print("honourItemDetail jsonString:" .. _jsonString);
	local content = _G.cjson.decode(_jsonString);
	playeruuid = content.uuid
	showTeam(content)
end

function showTeam(data)
	local head_kuan = _G.CTypeCast:findImageView(rootNode, "head_kuan");
	local head_icon = _G.CTypeCast:findImageView(rootNode, "head_icon");
	local head_name = _G.CTypeCast:findText(rootNode, "head_name");
	local head_lv = _G.CTypeCast:findText(rootNode, "head_lv");
	local lianmeng_name = _G.CTypeCast:findText(rootNode, "lianmeng_name");
	head_kuan:loadTexture(data.iconFrame)
	head_icon:loadTexture(data.icon)
	head_name:setString(data.name)
	head_lv:setString("lv"..data.lv)
	local color1 = _G.SuperTools():createColor4B("7F7F7F")  --无联盟
	local color2 = _G.SuperTools():createColor4B("00FF00")	--有联盟

	if data.tongName == "" then
		lianmeng_name:setString(_G.TextManager():getText("none"))
		lianmeng_name:setTextColor(color1)
	else
		lianmeng_name:setString(data.tongName)
		lianmeng_name:setTextColor(color2)
	end
	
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

	for k,v in _G.pairs(data.heros) do
		local iconId = _G.HeroTable():getItemById(v.heroId).photoId;
		-- _G.print("---heroId, iconId--",v.heroId, iconId)
		heroTB[k].btnhero:setVisible(true)
		heroTB[k].btnhero:loadTexture(_G.itemBackgroundMap[v.star])
		heroTB[k].heroicon:loadTexture(iconId)
		heroTB[k].herokuan:loadTexture(_G.itemKuangMap[v.star])
		heroTB[k].herolv:setString("LV"..v.lv)
		heroTB[k].heroicon:setVisible(true)
		heroTB[k].herolv:setVisible(true)
		-- heroTB[k].btnhero:setUserString("uuid", v.)
	end
end

function onClick(_sender)
	local name = _sender:getName();
	_G.print("honourItemDetail name: ", name) 
	if _G.SuperTools():hasTag(name, "btnhero") then 
		local index = _G.SuperTools():getNumByWidgetName(name, "_");
		if index > 4 then
			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("jbs27"), "", "", "tanchukuang");
		else
			_G.sendC2SCmd("championships:heroTeamInfo:"..playeruuid..":"..index)
		end
		return
	end

	if name == "btnclose" then
	 	this:hide()
	end
end


