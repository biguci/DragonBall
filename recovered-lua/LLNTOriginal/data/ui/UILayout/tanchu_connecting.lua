

local action = nil;
function init()
	action = this:getActionTimeline();
	local node = this:getLayout();
--	node:runAction(action);
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)

	if _ue == _G.UE_SHOW then
		this:show();
		initData();
	elseif _ue == _G.UE_HIDE then
		this:hide();
		release();
	elseif _ue == _G.UE_RECEIVE_BROADCAST then
		
	end

end

function onLoadJson(_result, _jsonString)
	
end

function onClick(_sender)
	local name = _sender:getName();
	
end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	--_sender 对应list , _touchSender 对应点中的控件 

end

function initData()
--	msgContent:setString(_content);
--	action:setAnimationEndCallFunc("animation0", this:getName(), "123");
	action:play("animation0", true);
end

function release()
	action:stop();
end