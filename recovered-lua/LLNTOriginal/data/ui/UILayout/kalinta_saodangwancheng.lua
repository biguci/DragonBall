


function init()
	local rootNode = this:getLayout();
	local layer = _G.UIManager():getUIViewByName("Item_jiangli"):getLayout():findChildByName("itemlayout");
	ItemLayout = _G.CTypeCast:cast_Layout(layer);
	saodang_closeBtn = _G.CTypeCast:findButton(rootNode, "saodang_closeBtn");
	klt_saodang_list =  _G.CTypeCast:findListView(rootNode, "klt_saodang_list");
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
	local awards = content["awards"]
	for k, v in _G.pairs(awards) do 
		klt_saodang_list:removeAllItems();
		local newLayout =  ItemLayout:clone();
		klt_saodang_list:pushBackCustomItem(newLayout);
		item_background =_G.CTypeCast:findImageView(newLayout, "item_background");
		jianli_item_icon=_G.CTypeCast:findImageView(newLayout, "jianli_item_icon");
		item_kuang=_G.CTypeCast:findImageView(newLayout, "item_kuang");
		jiangli_item_num=_G.CTypeCast:findText(newLayout, "jiangli_item_num");
		local itype = v["t"]
		local inum = v["v"]
			
		if itype == 0 then      
			jianli_item_icon:loadTexture("5044");
			jiangli_item_num:setString("x"..inum)
		elseif	itype == 1 then     --钻石
			local itemId = 8719 
			local itemBase = _G.ItemTable():getItemById(itemId);
			local startLv = itemBase.startLv;
			local kuangIcon = _G.getPinjieColor(startLv);
			local bgIcon = _G.getPinjieBackground(startLv);
			item_background:loadTexture(bgIcon)
			jianli_item_icon:loadTexture("5030");
			item_kuang:loadTexture(kuangIcon);
			jiangli_item_num:setString("x"..inum)
		elseif	itype == 4 then
			local itemId = v["id"]
			local itemBase = _G.ItemTable():getItemById(itemId);
			local photoId = itemBase.photoId;
			local startLv = v["s"];
			local kuangIcon = _G.getPinjieColor(startLv);
			local bgIcon = _G.getPinjieBackground(startLv);
			item_background:loadTexture(bgIcon)
			jianli_item_icon:loadTexture(photoId);
			item_kuang:loadTexture(kuangIcon);
			jiangli_item_num:setString("x"..inum)	
		elseif itype == 8 then --徽章
			
			local itemId = 8721
			newLayout:setUserString("itemId",itemId)
			local itemBase = _G.ItemTable():getItemById(itemId);
			local startLv = itemBase.startLv;
			local kuangIcon = _G.getPinjieColor(startLv);
			local bgIcon = _G.getPinjieBackground(startLv);
			item_background:loadTexture(bgIcon)
			jianli_item_icon:loadTexture("5203");
			item_kuang:loadTexture(kuangIcon);
			jiangli_item_num:setString("x"..inum)
		end	


	end	
end

function onClick(_sender)
	local name = _sender:getName();
	if name == "saodang_closeBtn" then 
		this:hide();

	end	
end

function Join_onClick(_sender, _curIndex, _touchSender)
	--_sender 对应list , _touchSender 对应点中的控件 
	local _curId = klt_saodang_list:getItem(_curIndex);
	_G.print(_curIndex);
	local id =_curId:getUserString("itemId");
	_G.UIManager():FireEvent1s(_G.UE_SHOW, id, "tanchu_tips");
	
end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	local name = _sender:getName();
	--if name == "richangrenwu_list" then
	--	selectItem(_curIndex);
	--	Jiangli_onClick( _sender, _curIndex, _touchSender);
	if name == "klt_saodang_list" then 
		_G.print("klt_saodang_list");
		selectItem(_curIndex);
		Join_onClick( _sender, _curIndex, _touchSender);

	end
end

function selectItem(_row)
	
		if _row >= klt_saodang_list:getItemCount() or _row < 0 then
			return;
		end
		local item = klt_saodang_list:getItem(_row);

end	