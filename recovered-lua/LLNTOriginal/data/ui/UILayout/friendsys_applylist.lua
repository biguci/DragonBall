local friendsys_applylist 
local applyItemLayout
local mTableView = nil;
local applyData = {}
local txtapplynum

function init()
	local rootNode = this:getLayout();
	friendsys_applylist = _G.CTypeCast:findListView(rootNode, "friendsys_applylist")

	local layer = _G.UIManager():getUIViewByName("Item_friendsys_applylist"):getLayout():findChildByName("itemLayout");
	applyItemLayout = _G.CTypeCast:cast_Layout(layer);

	local btn_laba = _G.CTypeCast:findButton(rootNode, "btn_laba");
	btn_laba:setPositionXY(1016, 675)
	txtapplynum = _G.CTypeCast:findText(rootNode, "txtapplynum");
	local applynum = _G.FriendManager():getFriendApplyNum()
	txtapplynum:setVisible(applynum > 0);
	txtapplynum:setString(applynum);

	local txt_cancel = _G.CTypeCast:findText(applyItemLayout, "txt_cancel");
	local txt_ok = _G.CTypeCast:findText(applyItemLayout, "txt_ok");
	txt_cancel:setString(_G.TextManager():getText("reject"));
	txt_ok:setString(_G.TextManager():getText("haoyouyanzhengtongyi"));
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)
	if _ue == _G.UE_SHOW then
		this:show();
		_G.sendC2SCmd("friend:openApply");
	elseif _ue == _G.UE_HIDE then
		this:hide();
	elseif _ue == _G.UE_RECEIVE_BROADCAST then
		
	elseif(_ue == _G.UE_UPDATE) then
		
	end

end

function onLoadJson(_result, _jsonString)
	if _jsonString == nil then return end
	_G.print("--- _jsonString--- ", _jsonString);
	local content = _G.cjson.decode(_jsonString);
	applyData = content.messages
	friendsys_applylist:removeAllItems();
	friendsys_applylist:jumpToTop();
	if #applyData > 0 then
		mTableView = _G.CustomTableView:create(friendsys_applylist, #content.messages, applyItemLayout, 1);
	end
end

function onClick(_sender)
	local name = _sender:getName();
	if name == "btn_laba" then
		this:hide();
	end
end

function CustomTableViewCell_onTouch(_touchWidget, _index, _itemLayout)
	local applyid = _itemLayout:getUserString("applyid");
	local name = _touchWidget:getName();
	if name == "btn_cancel" then
		_G.sendC2SCmd("friend:addFriResult:"..applyid..":0");
	elseif name == "btn_ok" then
		_G.sendC2SCmd("friend:addFriResult:"..applyid..":1");
		--_G.UIManager():FireEvent1s(_G.UE_UPDATE,"type_showList_main","friendsys")
		--this:close();
	end
end

function setTableViewCell(_layout, _index)
	local _index = _index + 1;
	_layout:setUserString("applyid", applyData[_index].msgUuid)
	local btnhead = _layout:findChildByName("btn_head");
	local headpic = _layout:findChildByName("headpic");
	local txtlv = _layout:findChildByName("txt_lv");
	local txtname = _layout:findChildByName("txt_name");
	local txtpower = _layout:findChildByName("txt_power");
	local txtapplyinfo = _layout:findChildByName("txt_applyinfo");

	btnhead  = _G.CTypeCast:cast_Button(btnhead);
	headpic  = _G.CTypeCast:cast_ImageView(headpic);
	txtlv  = _G.CTypeCast:cast_Text(txtlv);
	txtname  = _G.CTypeCast:cast_Text(txtname);
	txtpower  = _G.CTypeCast:cast_Text(txtpower);
	txtapplyinfo  = _G.CTypeCast:cast_Text(txtapplyinfo);
	btnhead:setScale(0.7)

	btnhead:loadTextureNormal(applyData[_index].iconFrame)
	btnhead:loadTexturePressed(applyData[_index].iconFrame)
	headpic:loadTexture(applyData[_index].icon)
	txtlv:setString("LV"..applyData[_index].lv)
	txtname:setString(applyData[_index].msgName)
	txtpower:setString(applyData[_index].gsPoint)
	if applyData[_index].script == "" then
		txtapplyinfo:setString(_G.TextManager():getText("xinxi_tips"))
	else
		txtapplyinfo:setString(applyData[_index].script)
	end
	
end