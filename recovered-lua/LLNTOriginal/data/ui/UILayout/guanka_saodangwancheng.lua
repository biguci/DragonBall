local mRewardItemLayout; 


function init()
	local layer = _G.UIManager():getUIViewByName("Item_jiesuan_saodangwancheng"):getLayout():findChildByName("itemLayout");
	mRewardItemLayout = _G.CTypeCast:cast_Layout(layer);	
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2, _arg3)
	if _ue == _G.UE_SHOW then
		this:show();
	end
end

function onLoadJson(_result, _jsonString)
	local content = _G.cjson.decode(_jsonString);
	if content == nil then
		return;
	end

	_G.print("--- saodang wancheng - ".._jsonString);
	this:show();
end

function onClick(_sender)
	local name = _sender:getName();
	if(name == "saodang_ok") then
		this:hide();
	end
end