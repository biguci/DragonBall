local TextField_change = nil;

function init()
	local rootNode = this:getLayout();
	TextField_change = _G.CTypeCast:findTextField(rootNode, "TextField_change");
	
	local txttips = _G.CTypeCast:findText(rootNode, "txttips");
	local txtok = _G.CTypeCast:findText(rootNode, "txtok");
	local txtno = _G.CTypeCast:findText(rootNode, "txtno");

	local lbltips = _G.string.format("".._G.TextManager():getText("tipszi"), 30);
	txttips:setString(lbltips);
	txtok:setString(_G.TextManager():getText("querenfabu"))
	txtno:setString(_G.TextManager():getText("zanbubianji"))
	
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)
	if _ue == _G.UE_SHOW then
		this:show();
		if _arg0 ~= "" then
			TextField_change:setString(_arg0)
		else
			TextField_change:setPlaceHolder(_G.TextManager():getText("qingshuruqianming"));
		end
	elseif _ue == _G.UE_HIDE then
		this:hide();
	end
end

function onLoadJson(_result, _jsonString)

end

function onClick(_sender)
	local name = _sender:getName();
	if name == "noBtn" then
		this:hide();
	elseif name == "okBtn" then
		local message = TextField_change:getString();
		TextField_change:setString("");
		local cmd = "friend:signature:"..message
		_G.sendC2SCmd(cmd);
		this:hide();
	end
end


