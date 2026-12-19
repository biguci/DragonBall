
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

function onLoadJson(_jsonString)
	_G.print(_jsonString)
end

function onClick(_sender)
	local name = _sender:getName();
	_G.print("onClick:  ",name)
	
end
