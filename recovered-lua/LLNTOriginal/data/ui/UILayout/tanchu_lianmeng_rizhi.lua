


function init()
	local rootNode = this:getLayout();
	local layer = _G.UIManager():getUIViewByName("Item_lianmeng_rizhi"):getLayout():findChildByName("itemlayout");
	ItemLayout = _G.CTypeCast:cast_Layout(layer);

	lm_rizhi_close = _G.CTypeCast:findButton(rootNode, "lm_rizhi_close");
	lm_rizhi_list = _G.CTypeCast:findListView(rootNode, "lm_rizhi_list");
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
	_G.print(_jsonString)
	this:show();
	local content = _G.cjson.decode(_jsonString);	
	local list = content["list"];
	event_init(list);
	
end

function event_init(list)

	lm_rizhi_list:removeAllItems();
	for k,v in _G.pairs(list) do 
		local newLayout = ItemLayout:clone();
		lm_rizhi_list:pushBackCustomItem(newLayout);
		local d = v["d"];
		local c = v["c"];
		--str = str.."#fae7bf ▲   ["..d.."]     "..c.."\r";
		rizhi_time = _G.CTypeCast:findText(newLayout, "rizhi_time");
		rizhi_event = _G.CTypeCast:findText(newLayout, "rizhi_event");
		rizhi_event_RichText = _G.RichText:create(rizhi_event);
		rizhi_time:setString(d);
		rizhi_event_RichText:setString(c);

	end

end


function onClick(_sender)
	local name = _sender:getName();
	if name == "lm_rizhi_close" then 
		this:hide();

	end	
end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	--_sender 对应list , _touchSender 对应点中的控件 

end