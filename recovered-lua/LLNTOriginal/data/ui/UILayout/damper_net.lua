


function init()
	emptyPlane:setAutoScale(false);--无需自动缩放
	
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)

	if _ue == _G.UE_SHOW then
		this:show();
		playEffect(true);
	elseif _ue == _G.UE_HIDE then
		this:hide();
		playEffect(false);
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

function playEffect(_flag)
	if _flag == true then
		_G.SuperTools():playUiEffectNode(40071, img_effect);
	else
		_G.SuperTools():removeWidgetEffect(img_effect);
	end
end