

function init()
	local rootNode = this:getLayout();
	
	
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)
	if _ue == _G.UE_SHOW then
		this:show();
	elseif _ue == _G.UE_HIDE then
		this:hide();
	end

end

function onLoadJson(_result, _jsonString)
	if(_jsonString == nil) then
		return;
	end
	_G.print("declaration jsonString:" .. _jsonString);
	local content = _G.cjson.decode(_jsonString);
	
end

function onClick(_sender)
	local name = _sender:getName();

end
