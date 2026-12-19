local fUuid = -1
local txtdesc

function init()
	local rootNode = this:getLayout();
	
	local txttitle = _G.CTypeCast:findText(rootNode, "txttitle");
	txtdesc = _G.CTypeCast:findText(rootNode, "txtdesc");
	txttitle:setString(_G.TextManager():getText("shangchu"));
	-- local txt_btn_no = _G.CTypeCast:findText(rootNode, "txt_btn_no");
	-- local txt_btn_ok = _G.CTypeCast:findText(rootNode, "txt_btn_ok");
	-- txt_btn_no:setString(_G.TextManager():getText("haoyoutanchuangburenxin"));
	-- txt_btn_ok:setString(_G.TextManager():getText("haoyoutanchuangyoujin"));
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)
	if _ue == _G.UE_SHOW then
		fUuid = _arg0;
		this:show();
		txtdesc:setString(_G.TextManager():getText("shifoushanchu").._arg1);
	elseif _ue == _G.UE_HIDE then
		this:hide();
	end
end

function onLoadJson(_result, _jsonString)

end

function onClick(_sender)
	local name = _sender:getName();
	if name == "btn_no" then
		this:hide();
	elseif name == "btn_ok" then
		_G.sendC2SCmd("friend:delFriend:"..fUuid..":1");
		_G.FriendManager():deleteFriendInfoByUuid(fUuid)
		_G.FriendManager():deleteConversationByConversationId(fUuid)
		this:hide();
	end
end


