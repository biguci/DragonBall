local curFriendUid = -1
local curFriendName = ""

local blackname

function init()
	local rootNode = this:getLayout();

	local txttitle = _G.CTypeCast:findText(rootNode, "txttitle");
	blackname = _G.CTypeCast:findText(rootNode, "blackname");
	local txttips = _G.CTypeCast:findText(rootNode, "txttips");
	local btn_ok_txt = _G.CTypeCast:findText(rootNode, "btn_ok_txt");
	local btn_cancel_txt = _G.CTypeCast:findText(rootNode, "btn_cancel_txt");

	txttitle:setString(_G.TextManager():getText("shuru15"));
	txttips:setString(_G.TextManager():getText("shuru16"));
	btn_ok_txt:setString(_G.TextManager():getText("queding"));
	btn_cancel_txt:setString(_G.TextManager():getText("shuru17"));
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)
	if _ue == _G.UE_SHOW then
		_G.print("-- _arg0, _arg1--", _arg0, _arg1)
		curFriendUid = _arg0;
		curFriendName = _arg1;
		this:show();
		blackname:setString(curFriendName)
	elseif _ue == _G.UE_HIDE then
		this:hide();
	end
end

function onClick(_sender)
	local name = _sender:getName();
	if name == "btn_ok" then
		_G.sendC2SCmd("friend:removeBlackNameList:"..curFriendUid..":1");
	end
	this:hide();
end
