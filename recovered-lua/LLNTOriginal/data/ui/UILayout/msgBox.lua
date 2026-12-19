

local action = nil;
function init()
	local thisLayout = this:getLayout();
	action = this:getActionTimeline();
	
	msgContent = _G.CTypeCast:findText(thisLayout, "msgContent");
	
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)

	if _ue == _G.UE_SHOW then
		initData(_arg0);
		this:show();
	elseif _ue == _G.UE_HIDE then
		this:hide();
	elseif _ue == _G.UE_RECEIVE_BROADCAST then
		
	end

end

function onLoadJson(_result, _jsonString)

end

function onClick(_sender)
	local name = _sender:getName();

end

--action回调接口
function ActionTimeLine_onFinished(_animationName, _key)
--	_G.print("==============_animationName:".._animationName.."   _key:".._key);
	
end

function initData(_content)
	msgContent:setString(_content);

	if this:isShow() == false then
		action:setAnimationEndCallFunc("beginAction", this:getName(), "123");
		action:play("beginAction", false);
	end
end
