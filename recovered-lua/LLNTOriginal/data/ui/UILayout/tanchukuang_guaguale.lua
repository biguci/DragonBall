local cb_never
local txtcontent
local mBoxIdx = 1
local isNeverTip  --1选中，0未选中
function init()
	local rootNode = this:getLayout();
	isNeverTip = false

	txtcontent = _G.CTypeCast:findText(rootNode, "content");
	cb_never = _G.CTypeCast:findCheckBox(rootNode, "cb_never");

	btn_cancel_txt = _G.CTypeCast:findText(rootNode, "btn_cancel_txt");
	btn_ok_txt = _G.CTypeCast:findText(rootNode, "btn_ok_txt");

	local never_tip = _G.CTypeCast:findText(rootNode, "never_tip");
	cb_never:setSelectedState(false);

	btn_cancel_txt:setString(_G.TextManager():getText("tanchu_shezhi_bianjimingzitxtno"))
	btn_ok_txt:setString(_G.TextManager():getText("tanchu_shezhi_bianjimingzitxtyes"))
	never_tip:setString(_G.TextManager():getText("denglu_check"))
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2, _arg3)
	if _ue == _G.UE_SHOW then
		this:show();
	elseif _ue == _G.UE_HIDE then
		this:close();
	end
end

function onLoadJson(_result, _jsonString)
	if(_jsonString == nil) then
		return;
	end
	_G.print("tanchukuan guaguale   _jsonString: ".._jsonString);

	local content = _G.cjson.decode(_jsonString);
	mBoxIdx = content.index
	txtcontent:setString(content["content"])
	this:show()
end

function onClick(_sender)
	local name = _sender:getName();
	if name == "btn_cancel" then	
		this:close();
	elseif name == "btn_ok" then
		if isNeverTip then
			_G.sendC2SCmd("ccl:drawcard:"..mBoxIdx..":1:1");
		else
			_G.sendC2SCmd("ccl:drawcard:"..mBoxIdx..":1")
		end

		this:close();
	end
end

function onTouch(_sender, _type)
	local name = _sender:getName();
	if _type == 2 then
		if name == "cb_never" then
			local state = cb_never:getSelectedState();
			isNeverTip = state
		end
	end
end

