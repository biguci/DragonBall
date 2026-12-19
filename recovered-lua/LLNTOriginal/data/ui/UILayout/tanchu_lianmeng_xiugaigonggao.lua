


function init()
	local rootNode = this:getLayout();
	gonggao_ok = _G.CTypeCast:findButton(rootNode, "gonggao_ok");
	gonggao_close = _G.CTypeCast:findButton(rootNode, "gonggao_close");
	gonggao_str = _G.CTypeCast:findTextField(rootNode, "gonggao_str");

	tong_gonggao_tips = _G.CTypeCast:findText(rootNode, "tong_gonggao_tips");

	tong_gonggao_tips:setString(_G.TextManager():getText("can_input"))
	gonggao_str:setPlaceHolder(_G.TextManager():getText("xiugai_gonggao"))
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)

	if _ue == _G.UE_SHOW then
		this:show();
	elseif _ue == _G.UE_HIDE then
		this:hide();
	elseif _ue == _G.UE_RECEIVE_BROADCAST then
		
	end

end

function onLoadJson(_result, _jsonString)
	_G.print(_jsonString);
	local content = _G.cjson.decode(_jsonString);
	local purpose = content["purpose"];
	gonggao_str:setString(purpose);
	this:show();
end

function onClick(_sender)
	local name = _sender:getName();

	if name == "gonggao_close" then 
		this:close();
	--	this:hide();
	elseif name == "gonggao_ok" then 
		local inputStr = gonggao_str:getString();
		if inputStr =="" then 
			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("gonggao"), "", "", "tanchukuang");
		else
			local msg = "tong:modifyPurpose:"..inputStr;
			_G.sendC2SCmd(msg);
		end	
	end	
end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	--_sender 对应list , _touchSender 对应点中的控件 

end