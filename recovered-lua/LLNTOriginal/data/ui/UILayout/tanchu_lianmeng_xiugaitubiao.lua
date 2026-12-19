
local mCurItem = nil;
local jsonstr = nil;
function init()
	local rootNode = this:getLayout();
	local layer = _G.UIManager():getUIViewByName("Item_lianmeng_xuantubiao"):getLayout():findChildByName("itemlayout");
	ItemLayout = _G.CTypeCast:cast_Layout(layer);

	xgtb_ok_Btn = _G.CTypeCast:findButton(rootNode, "xgtb_ok_Btn");
	change_tubiao_close = _G.CTypeCast:findButton(rootNode, "change_tubiao_close");
	icon_list = _G.CTypeCast:findListView(rootNode, "icon_list");

end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)

	if _ue == _G.UE_SHOW then
		this:show();
		jsonstr = _arg0;
		icon_list_init();
		mCurItem = nil;
	elseif _ue == _G.UE_HIDE then
		this:hide();
	elseif _ue == _G.UE_RECEIVE_BROADCAST then
	
	

	end

end

function onLoadJson(_result, _jsonString)

end

function onClick(_sender)
	local name = _sender:getName();
	if name == "change_tubiao_close" then 
		--this:hide();
		this:close();
	elseif name == "xgtb_ok_Btn" then 
		tubiao_change();
	end	
end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	--_sender 对应list , _touchSender 对应点中的控件 

end

function icon_list_init()
	if jsonstr == "" then 
		return;
	end	
	local content = _G.cjson.decode(jsonstr);
	local iconTab = content["icons"]
	icon_list:removeAllItems();
	for i=0,#iconTab-1 do 
		local row = i / 5;
		local col = _G.SuperTools():rem(i, 5);
		local needItem = nil;
		local newLayout = nil;
		if col == 0 then
		    newLayout =  _G.SuperTools():buildArrangeLayout(ItemLayout,5,5);
			icon_list:pushBackCustomItem(newLayout);	
			--newLayout:setUserString("qiandaoid", ""..i);				
			needItem = newLayout:getChildByName("0");
		else

			needItem = icon_list:getItem(row):getChildByName(""..col);
			needItem:setVisible(true);
		end	
		needItem:setUserString("iconid",iconTab[i+1])
		tubiao_icon = _G.CTypeCast:findImageView(needItem, "tubiao_icon");
		touxiang_select = _G.CTypeCast:findImageView(needItem, "touxiang_select");
		touxiang_select:setVisible(false);
		tubiao_icon:loadTexture(iconTab[i+1]);

	end
end	

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)		
	--_sender 对应list , _touchSender 对应点中的控件 
	
	local name = _sender:getName();
	if name == "icon_list" then
		selectItem(_curIndex);
		Tubiao_onClick( _sender, _curIndex, _touchSender);
	end
end

function Tubiao_onClick( _sender , _curIndex , _touchSender)
	if mCurItem == _touchSender then 
		return;
	end
	
	if mCurItem ~= nil then 
		local touxiang_select = _G.CTypeCast:findImageView(mCurItem, "touxiang_select");
		touxiang_select:setVisible(false);
	end
		
	if _sender ~= nil then 
		local touxiang_select = _G.CTypeCast:findImageView(_touchSender, "touxiang_select");
		touxiang_select:setVisible(true);		
	end
		
	mCurItem = _touchSender;

	local _curId = icon_list:getItem(_curIndex);
	
	
end		

function selectItem(_row)
	if _row >= icon_list:getItemCount() or _row < 0 then
		return;
	end
	local item = icon_list:getItem(_row);
--    renwu_itemicon =_G.CTypeCast:findImageView(item, "renwu_itemicon");
	
end

function tubiao_change()
	if mCurItem ~= nil then 
		local iconid = mCurItem:getUserString("iconid");
		if iconid ~= nil then
			_G.UIManager():FireEvent1s(_G.UE_SHOW, iconid, "tanchu_lianmeng_shezhi");
			this:hide();
		else
			this:hide();	
		end	
	else 
	    this:hide();	
	end

end	