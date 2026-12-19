local txttitle = nil
local fuuid = ""
local fname = ""
local friendType = 0
local txttitle = nil
function init()
	local rootNode = this:getLayout();
	txttitle = _G.CTypeCast:findText(rootNode, "txttitle");
	local txt_btn_no = _G.CTypeCast:findText(rootNode, "txt_btn_no");
	local txt_btn_ok = _G.CTypeCast:findText(rootNode, "txt_btn_ok");
	txt_btn_no:setString(_G.TextManager():getText("zhujiemian_lianmeng_chengyuanselect_txt2"));
	txt_btn_ok:setString(_G.TextManager():getText("queding"));
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)
	if _ue == _G.UE_SHOW then
		this:show();
		
		fuuid = _arg0
		fname = _arg1
		friendType = _arg2
		local txtplay = _G.TextManager():getText("player")
		if friendType == 0 then
			txttitle:setString(txtplay..fname.._G.TextManager():getText("shuru20"))
		elseif friendType == 1 then
			txttitle:setString(txtplay..fname.._G.TextManager():getText("tip"))
		end
		
	elseif _ue == _G.UE_HIDE then
		this:hide();
	elseif _ue == _G.UE_UPDATE then
	end
end

function onLoadJson(_result,_jsonString)
	if(_jsonString == nil) then
		return;
	end
end

function onClick(_sender)
	local name = _sender:getName();
	if name == "btn_ok" then
		local msg = ""
		if friendType == 0 then
			msg = "friend:heartFriend:"..fuuid..":1"
		else
			msg = "friend:heartFriend:"..fuuid..":0"
		end
		_G.sendC2SCmd(msg);
		this:hide()
		
	elseif name == "btn_no" then
		this:hide()
	end
end