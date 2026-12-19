


function init()
	local rootNode = this:getLayout();
	local layer = _G.UIManager():getUIViewByName("Item_lianmeng_chengyuanguanli"):getLayout():findChildByName("itemlayout");
	ItemLayout = _G.CTypeCast:cast_Layout(layer);
	member_gl_close = _G.CTypeCast:findButton(rootNode, "member_gl_close");
	member_list = _G.CTypeCast:findListView(rootNode, "member_list");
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
	_G.UIManager():FireEvent(_G.UE_HIDE, "tanchu_caidanlan");
	member_list_init(content);
	this:show();
end

function onClick(_sender)
	local name = _sender:getName();
	if name == "member_gl_close" then
		this:hide();
	end	
end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	--_sender 对应list , _touchSender 对应点中的控件 

end

function member_list_init(content)
	member_list:removeAllItems();
	local list = content["list"];
	for k,v in _G.pairs(list) do 
		local newLayout = ItemLayout:clone();
		member_list:pushBackCustomItem(newLayout);
		local uid = v["uid"];
		local name = v["name"];
		local lv = v["lv"];
		local icon = v["icon"];
		local iconFrame = v["iconFrame"];
		local power = v["power"];
		local devote = v["devote"];
		local devoteLv = v["devoteLv"];
		local online = v["online"];
		local vipLv = v["vipLv"];


		member_icon = _G.CTypeCast:findImageView(newLayout, "member_icon");
		member_lv = _G.CTypeCast:findTextBMFont(newLayout, "member_lv");
		member_name = _G.CTypeCast:findText(newLayout, "member_name");
		member_viplv = _G.CTypeCast:findTextBMFont(newLayout, "member_viplv");
		member_status = _G.CTypeCast:findText(newLayout, "member_status");
		member_guanli_btn = _G.CTypeCast:findButton(newLayout, "member_guanli_btn");

		newLayout:setUserString("uid",uid);
		newLayout:setUserString("power",power);
		member_icon:loadTexture(icon);
		member_lv:setString("LV"..lv);
		member_name:setString(name);
		member_viplv:setString("VIP"..vipLv);
		if power == 0 then 
			member_status:setString(_G.TextManager():getText("member2"));
		elseif power == 10 then 
			member_status:setString(_G.TextManager():getText("fit_leader"));
		elseif power == 20 then 
			member_status:setString(_G.TextManager():getText("leader"));
			member_guanli_btn:setVisible(false);
		end	
	end	


end	


function shenhe_onClick(_sender, _curIndex, _touchSender)
	--_sender 对应list , _touchSender 对应点中的控件 
	local _curId = member_list:getItem(_curIndex);
	_G.print(_curIndex);
	local uid =_curId:getUserString("uid");
	local power = _curId:getUserString("power");
	_G.UIManager():FireEvent2s(_G.UE_SHOW,uid , power, "tanchu_caidanlan");
	
end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	local name = _sender:getName();
	--if name == "richangrenwu_list" then
	--	selectItem(_curIndex);
	--	Jiangli_onClick( _sender, _curIndex, _touchSender);
	if name == "member_list" then 
		selectItem(_curIndex);
		shenhe_onClick( _sender, _curIndex, _touchSender);

	end
end

function selectItem(_row)
	
		if _row >= member_list:getItemCount() or _row < 0 then
			return;
		end
		local item = member_list:getItem(_row);

end