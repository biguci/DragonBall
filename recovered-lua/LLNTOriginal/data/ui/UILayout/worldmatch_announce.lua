--[[
	玩家宣言
--]]
local TextField_change = nil;
local txttips
local maxLen = 30

function init()
	local rootNode = this:getLayout();
	TextField_change = _G.CTypeCast:findTextField(rootNode, "TextField_change");
	
	txttips = _G.CTypeCast:findText(rootNode, "txttips");
	local txtok = _G.CTypeCast:findText(rootNode, "txtok");
	local txtno = _G.CTypeCast:findText(rootNode, "txtno");
	local txttitle = _G.CTypeCast:findText(rootNode, "txttitle");

	local lbltips = _G.string.format("".._G.TextManager():getText("tipszi"), maxLen);
	txttips:setString(lbltips);
	txtok:setString(_G.TextManager():getText("querenfabu"))
	txtno:setString(_G.TextManager():getText("zanbubianji"))
	txttitle:setString(_G.TextManager():getText("worldmatch_announce_title"))
	
	TextField_change:setMaxLengthEnabled(true)
	TextField_change:setMaxLength(maxLen)
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)
	if _ue == _G.UE_SHOW then
		_G.sendC2SCmd("championships:openDeclaration");
		this:show();
	elseif _ue == _G.UE_HIDE then
		this:hide();
	end
end

function onLoadJson(_result, _jsonString)
	if(_jsonString == nil) then
		return;
	end
	_G.print("announce jsonString:" .. _jsonString);
	local content = _G.cjson.decode(_jsonString);
	TextField_change:setString(content.declaration)
end

function onClick(_sender)
	local name = _sender:getName();
	if name == "noBtn" then
		this:hide();
	elseif name == "okBtn" then
		local message = TextField_change:getString();
		TextField_change:setString("");
		local cmd = "championships:modifyDeclaration:"..message
		_G.sendC2SCmd(cmd);
		this:hide();
	end
end

function onEvent(_sender, eventType)
	local str = TextField_change:getString()
	local strLen = _G.getStringLen(str);
	if strLen <= maxLen then
		local lbltips = _G.string.format("".._G.TextManager():getText("tipszi"), maxLen-strLen);
		txttips:setString(lbltips)
	end
end