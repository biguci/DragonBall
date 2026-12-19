local TextField_input
local messageInfo = {}
local curFriendUid = -1
local clickRandom = 1

function init()
	local rootNode = this:getLayout();
	messageInfo[1] = _G.TextManager():getText("haoyouxitongtips1")
	messageInfo[2] = _G.TextManager():getText("haoyouxitongtips2")
	messageInfo[3] = _G.TextManager():getText("haoyouxitongtips3")
	messageInfo[4] = _G.TextManager():getText("haoyouxitongtips4")
	messageInfo[5] = _G.TextManager():getText("haoyouxitongtips5")

	TextField_input = _G.CTypeCast:findTextField(rootNode, "TextField_input");
	TextField_input:setPlaceHolder(_G.TextManager():getText("shuru1"));
	TextField_input:setString("")

	local txt_btn_no = _G.CTypeCast:findText(rootNode, "txt_btn_no");
	local txt_btn_ok = _G.CTypeCast:findText(rootNode, "txt_btn_ok");

	txt_btn_no:setString(_G.TextManager():getText("tanchu_shezhi_bianjimingzitxtno"))
	txt_btn_ok:setString(_G.TextManager():getText("tanchu_shezhi_bianjimingzitxtyes"))
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)
	if _ue == _G.UE_SHOW then
		this:show();
		curFriendUid = _arg0;
	elseif _ue == _G.UE_HIDE then
		this:hide();
	end
end

function onClick(_sender)
	local name = _sender:getName();
	if name == "btn_rand" then
		if #messageInfo < clickRandom then
			clickRandom = 1;
		end
		TextField_input:setString(messageInfo[clickRandom]);
		clickRandom = clickRandom + 1
	elseif name == "btn_no" then
		this:hide();
	elseif name == "btn_ok" then
		local message = TextField_input:getString();
		_G.sendC2SCmd("friend:addFriend:"..curFriendUid..":"..message);
		this:hide();
	end
end
