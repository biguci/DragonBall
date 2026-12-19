


function init()
	local rootNode = this:getLayout();
	local layer = _G.UIManager():getUIViewByName("Item_lianmeng_shenqingshenhe"):getLayout():findChildByName("itemlayout");
	ItemLayout = _G.CTypeCast:cast_Layout(layer);
	member_nums = _G.CTypeCast:findText(rootNode, "member_nums");
	shenqin_nums = _G.CTypeCast:findText(rootNode, "shenqin_nums");
	shenhe_close = _G.CTypeCast:findButton(rootNode, "shenhe_close");
	shenqin_list = _G.CTypeCast:findListView(rootNode, "shenqin_list");
	tong_member_txt = _G.CTypeCast:findText(rootNode, "tong_member_txt");
	apply_nums = _G.CTypeCast:findText(rootNode, "apply_nums");

	tong_member_txt:setString(_G.TextManager():getText("tong_member"))
	apply_nums:setString(_G.TextManager():getText("apply_nums"))
	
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
	this:show();
	local content = _G.cjson.decode(_jsonString);
	local mbSize = content["mbSize"];
	local maxMbSize = content["maxMbSize"];
	local applySize = content["applySize"];
	local maxApplySize = content["maxApplySize"];
	local list = content["list"];

	role_list_init(list);
	member_nums:setString(mbSize.."/"..maxMbSize);
	shenqin_nums:setString(applySize.."/"..maxApplySize);
	
	if applySize == 0 then  --审核完所有成员，取消红点
		_G.UIManager():FireEvent2f(_G.UE_REAPOINT_UPDATE, 1, 0, "tanchu_lianmeng_guanli");
		_G.UIManager():FireEvent2f(_G.UE_REAPOINT_UPDATE, 1, 0, "zhujiemian_lianmeng_xiangqing");
	end
end

function onClick(_sender)
	local name = _sender:getName();
	if name == "shenhe_close" then 
		this:hide();
		this:close();
	end	
end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	--_sender 对应list , _touchSender 对应点中的控件 

end

function role_list_init(list)

	shenqin_list:removeAllItems();
	for k,v in _G.pairs(list) do
		local newLayout = ItemLayout:clone();
		shenqin_list:pushBackCustomItem(newLayout);
		local uid = v["uid"];
		local name = v["name"];
		local lv = v["lv"];
		local icon = v["icon"];
		local iconFrame = v["iconFrame"];
		local vipLv = v["vipLv"];
		local online = v["online"];

		role_icon = _G.CTypeCast:findImageView(newLayout, "role_icon");
		role_lv = _G.CTypeCast:findTextBMFont(newLayout, "role_lv");
		role_name = _G.CTypeCast:findText(newLayout, "role_name");
		role_viplv = _G.CTypeCast:findTextBMFont(newLayout, "role_viplv");
		refuse_btn = _G.CTypeCast:findButton(newLayout, "refuse_btn");
		accept_btn = _G.CTypeCast:findButton(newLayout, "accept_btn");
		newLayout:setUserString("uid",uid)
		role_icon:loadTexture(icon)
		role_lv:setString("LV"..lv)
		role_name:setString(name)
		role_viplv:setString("VIP"..vipLv)


	end	

end	


function shenhe_onClick(_sender, _curIndex, _touchSender)
	--_sender 对应list , _touchSender 对应点中的控件 
	local _curId = shenqin_list:getItem(_curIndex);
	_G.print(_curIndex);
	local uid =_curId:getUserString("uid");
	local btn = _touchSender:getName();
	local msg = "";
	if btn == "accept_btn" then 
		msg = "tong:auditMemberApply:"..uid..":1"
	elseif btn == "refuse_btn" then
		msg = "tong:auditMemberApply:"..uid..":0"
	end	
	_G.sendC2SCmd(msg);
end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	local name = _sender:getName();
	--if name == "richangrenwu_list" then
	--	selectItem(_curIndex);
	--	Jiangli_onClick( _sender, _curIndex, _touchSender);
	if name == "shenqin_list" then 
		selectItem(_curIndex);
		shenhe_onClick( _sender, _curIndex, _touchSender);

	end
end

function selectItem(_row)
	
		if _row >= shenqin_list:getItemCount() or _row < 0 then
			return;
		end
		local item = shenqin_list:getItem(_row);

end