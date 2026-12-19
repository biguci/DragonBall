--- for zqy --！


local youjianItemLayout = nil
local emailMaxSize = 2;

local rootNode
local youxiangList
local yx_no_tip
local mSelectIndex = -1;

function init()
	rootNode = this:getLayout();
	youxiangList = _G.CTypeCast:findListView(rootNode, "youxiangList");
	yx_no_tip = _G.CTypeCast:findImageView(rootNode, "yx_no_tip");

	--创建列表
	local layer = _G.UIManager():getUIViewByName("Item_youxiang_youjian"):getLayout():findChildByName("itemLayout");
	youjianItemLayout = _G.CTypeCast:cast_Layout(layer);

	nomail_txt = _G.CTypeCast:findText(rootNode, "nomail_txt");
	nomail_txt:setString(_G.TextManager():getText("nomail"))
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)

	if _ue == _G.UE_SHOW then
		mSelectIndex = -1;
		_G.CPacketManager:sendC2SCmd("mail:list");
		_G.SuperTools():showDamper_Net(true);
	elseif _ue == _G.UE_HIDE then
		this:hide();
	elseif _ue == _G.UE_RECEIVE_BROADCAST then
		
	end

end

function onLoadJson(_result, _jsonString)
	_G.print("===========_jsonString:".._jsonString);

	initData(_jsonString)
	if(mSelectIndex == -1) then 
 		youxiangList:jumpToTop();
 	else
 		youxiangList:setCurSelectedIndex(mSelectIndex);
 	end
	if (this:isShow() == false) then 
		this:show()
	end
end

function onClick(_sender)
	local name = _sender:getName();
	_G.print("===========onClick name:"..name);
	if name == "yx_back_main" then
		_G.UIManager():FireEvent(_G.UE_SHOW, "main");
		youxiangList:removeAllItems();
		this:close();
	end
end

function exit()

end

function initData(_jsonString)
	--初始化邮件列表
	youxiangList:removeAllItems();														--清除数据
	local pageInfo = _G.cjson.decode(_jsonString)
	if pageInfo == nil then
		return;
	end

	local arrayInfo = pageInfo["list"];

	if #arrayInfo > 0 then
		yx_no_tip:setVisible(false);
	else
		yx_no_tip:setVisible(true);
	end

	for loop = 1,#arrayInfo do
	
		local newLayout = youjianItemLayout:clone();
		youxiangList:pushBackCustomItem(newLayout);								       --复制列表框

		local status = newLayout:findChildByName("email_bg");
		status:setVisible(true);
		
		local info = arrayInfo[loop];
		local email_title_string = info["bt"]
		local email_sender_string = info["fjr"]
		local email_date_string = info["fssj"]
		local email_id = info["id"]
		local email_zt = info["zt"]

		local email_title = _G.CTypeCast:findText(newLayout, "email_title");
		local email_sender = _G.CTypeCast:findText(newLayout, "email_sender");
		local email_date = _G.CTypeCast:findText(newLayout, "email_date");
		local email_flag = _G.CTypeCast:findImageView(newLayout, "email_flag");
		local sender_txt = _G.CTypeCast:findText(newLayout, "sender_txt");

		sender_txt:setString(_G.TextManager():getText("sender"))
						  
		newLayout:setUserString("id", ""..email_id);

		if email_zt == 0 then
			email_flag:loadTexture("5329");
		elseif email_zt == 1 then
			email_flag:loadTexture("5330");
		end
		email_title:setString(email_title_string);
		email_sender:setString(email_sender_string);
		email_date:setString(email_date_string);
	end	
end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender )					--邮件点击事件
	local name = _sender:getName();
	_G.print("========================name:"..name);
	if (name == "youxiangList") then
		Youjian_onClick( _sender, _curIndex );
	end
end

function Youjian_onClick( _sender , _curIndex , _touchSender)
	mSelectIndex = _curIndex;
	local _curId = youxiangList:getItem(_curIndex);
	local id = _curId:getUserString("id");
	if _curId ~= nil then
		_G.print("========================id:"..id);
		_G.CPacketManager:sendC2SCmd("mail:read:"..id);
		_G.SuperTools():showDamper_Net(true);
	end
end