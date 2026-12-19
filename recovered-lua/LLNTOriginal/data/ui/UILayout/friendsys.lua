local tbLeftBtn = {}
local txtmyfriendnum 
local txtpowertimes 
local txtpiecetimes 
local txtzantimes 

local txtlv
local txtvip
local txttitle
local Panel_right
local rightpos

local txt_chatnum_bg = nil;
local txt_chatnum = nil;
local txtapplynum = nil;
local applyLayout = nil 
local btnIcon = {}
local leftBtnNum = 4 --左边按钮数量
local btn_laba

function init()
	local rootNode = this:getLayout();
	
	for i=1,leftBtnNum do
		tbLeftBtn[i] = {};
		tbLeftBtn[i].Button = _G.CTypeCast:findButton(rootNode, "btnleft_" .. i);
		tbLeftBtn[i].Name = _G.CTypeCast:findText(rootNode, "btnname_" .. i);
		-- tbLeftBtn[i].Icon = _G.CTypeCast:findImageView(rootNode, "btnicon_" .. i);
		tbLeftBtn[i].Sel = _G.CTypeCast:findImageView(rootNode, "btnmenusel_" .. i);
	end
	-- btnIcon[1] = {"40119", "40120"}  
	-- btnIcon[2] = {"41384", "41385"}
	-- btnIcon[3] = {"41386", "41387"}
	-- btnIcon[4] = {"41390", "41391"}

	Panel_right = _G.CTypeCast:findLayout(rootNode, "Panel_right");
	rightpos = Panel_right:getPosition();

	txtapplynum = _G.CTypeCast:findText(rootNode, "txtapplynum");
	btn_laba = _G.CTypeCast:findButton(rootNode, "btn_laba");
	txtpowertimes = _G.CTypeCast:findText(rootNode, "txt_powertimes");
	txtpiecetimes = _G.CTypeCast:findText(rootNode, "txt_piecetimes");
	txtzantimes = _G.CTypeCast:findText(rootNode, "txt_zantimes");
	txtmyfriendnum = _G.CTypeCast:findText(rootNode, "txt_myfriendnum");
	
	txt_chatnum_bg = _G.CTypeCast:findImageView(rootNode, "txt_chatnum_bg");
	txt_chatnum_bg:setVisible(false)
	txt_chatnum = _G.CTypeCast:findText(rootNode, "txt_chatnum");
	txttitle = _G.CTypeCast:findText(rootNode, "txttitle");
	local btnname1 = _G.CTypeCast:findText(rootNode, "btnname_1");
	local btnname2 = _G.CTypeCast:findText(rootNode, "btnname_2");
	local btnname3 = _G.CTypeCast:findText(rootNode, "btnname_3");
	local btnname4 = _G.CTypeCast:findText(rootNode, "btnname_4");

	txttitle:setString(_G.TextManager():getText("friend"));
	btnname1:setString(_G.TextManager():getText("haoyoulips"));
	btnname2:setString(_G.TextManager():getText("zhaofriend"));
	btnname3:setString(_G.TextManager():getText("huihua"));
	btnname4:setString(_G.TextManager():getText("heimingdang"));

	local applynum = _G.FriendManager():getFriendApplyNum()
	txtapplynum:setString(applynum)
	txtapplynum:setVisible(applynum > 0)
	clickShowList(1);

	local vipLv = _G.UserManager():getVipLv() - 1;
	local maxPowerTimes = 10 + vipLv
	local num = _G.FriendManager():getHasSendPowerTimes()
	_G.print("----maxPowerTimes, num------",maxPowerTimes, num)
	local leftPowerTimes = maxPowerTimes - num
	txtpowertimes:setString(leftPowerTimes.."/"..maxPowerTimes)

	local num = _G.FriendManager():getHasSendPieceTimes()
	local maxPiecetTimes = 3
	local leftPiecetTimes = maxPiecetTimes - num
	txtpiecetimes:setString(leftPiecetTimes.."/"..maxPiecetTimes)

	local num = _G.FriendManager():getHasZanTimes()
	local maxZanTimes = 10 + vipLv
	local leftZanTimes = maxZanTimes - num
	txtzantimes:setString(leftZanTimes.."/"..maxZanTimes)
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)
	if _ue == _G.UE_SHOW then
		this:show();
	elseif _ue == _G.UE_HIDE then
		closeAllUI();
		this:hide();
	elseif _ue == _G.UE_UPDATE then
		local vipLv = _G.UserManager():getVipLv()-1;
		if _arg0 == "type_showList_chat" then --跳转到聊天界面
			clickShowList(3,_arg1)
		elseif _arg0 == "type_showList_main" then
			clickShowList(1)
		elseif _arg0 == "type_friend_num" then
			txtmyfriendnum:setString("".._arg1.."/".._arg2)
		elseif _arg0 == "type_update_allChat" then --更新未读信息数
			local allNum = getAllUnReadMsgCount()
			txt_chatnum:setString(""..allNum)
			if allNum == 0 then
				txt_chatnum_bg:setVisible(false)
				_G.UIManager():FireEvent2f(_G.UE_REAPOINT_UPDATE, 35, 0, "main");
			else
				_G.UIManager():FireEvent2f(_G.UE_REAPOINT_UPDATE, 35, 1, "main");
				txt_chatnum_bg:setVisible(true)
			end
		elseif _arg0 == "friendApplyNum" then  --好友申请数量
			local num = _G.FriendManager():getFriendApplyNum()
			txtapplynum:setVisible(num > 0)
			txtapplynum:setString(num)
		elseif _arg0 == "hasSendPowerTimes" then  --今天已赠送体力数
			local num = _G.FriendManager():getHasSendPowerTimes()
			local maxPowerTimes = 10 + vipLv
			local leftPowerTimes = maxPowerTimes - num
			txtpowertimes:setString(leftPowerTimes.."/"..maxPowerTimes)
		elseif _arg0 == "hasSendPieceTimes" then  --今天已赠碎片数
			local num = _G.FriendManager():getHasSendPieceTimes()
			local maxPieceTimes = 3
			local leftPieceTimes = maxPieceTimes - num
			txtpiecetimes:setString(leftPieceTimes.."/"..maxPieceTimes)
		elseif _arg0 == "hasZanTimes" then  --今天已点赞数
			local num = _G.FriendManager():getHasZanTimes()
			local maxZanTimes = 10 + vipLv
			local leftZanTimes = maxZanTimes - num
			txtzantimes:setString(leftZanTimes.."/"..maxZanTimes)
		end
	end
end

function onLoadJson(_result, _jsonString)
	if(_jsonString == nil) then
		return;
	end
	_G.print("jsonString:" .. _jsonString);
end

function clickShowList(index,_arg)
	_G.UIManager():FireEvent(_G.UE_HIDE, "friendsys_applylist");
	closeAllUI();
	for k=1,leftBtnNum do
		tbLeftBtn[k].Sel:setVisible(index == k);
		tbLeftBtn[k].Button:setEnabled(not(index == k));
		-- if k == index then
		-- 	tbLeftBtn[k].Icon:loadTexture(btnIcon[k][2])
		-- else
		-- 	tbLeftBtn[k].Icon:loadTexture(btnIcon[k][1])
		-- end
	end
	btn_laba:setVisible(index ~= 4)
	
	if index == 1 then
		local layout = _G.UIManager():getUIViewByName("friendsys_friendlist"):getBasicLayout();
		layout:setPosition(rightpos);
		_G.UIManager():FireEvent(_G.UE_SHOW, "friendsys_friendlist");
	elseif index == 2 then
		local layout = _G.UIManager():getUIViewByName("friendsys_findfriend"):getBasicLayout();
		layout:setPosition(rightpos);
		_G.UIManager():FireEvent(_G.UE_SHOW, "friendsys_findfriend");
	elseif index == 3 then
		local layout = _G.UIManager():getUIViewByName("friendsys_chatwindow"):getBasicLayout();
		layout:setPosition(rightpos);
		if _arg ~= nil then
			_G.UIManager():FireEvent2s(_G.UE_SHOW, "type_create_chat",_arg,"friendsys_chatwindow");
		else
			_G.UIManager():FireEvent(_G.UE_SHOW, "friendsys_chatwindow");
		end
	elseif index == 4 then
		local uuid = _G.UserManager():getUuid();
		_G.sendC2SCmd("friend:openBlackNameUi:"..uuid);
		_G.SuperTools():showDamper_Net(true);
		
		local layout = _G.UIManager():getUIViewByName("friendsys_blacklist"):getBasicLayout();
		layout:setPosition(rightpos);
		_G.UIManager():FireEvent(_G.UE_SHOW, "friendsys_blacklist");
	end	
end

function onClick(_sender)
	local name = _sender:getName();
	if _G.SuperTools():hasTag(name, "btnleft") == true then 
		local index = _G.SuperTools():getNumByWidgetName(name, "_") ;
		clickShowList(index);
		return;
	end

	if name == "btn_close" then
		closeAllUI();
		this:hide();
	elseif name == "btn_laba" then
		local applynum = _G.FriendManager():getFriendApplyNum()
		local applyLayout = _G.UIManager():getUIViewByName("friendsys_applylist"):getBasicLayout();
		applyLayout:setPosition(rightpos);
		_G.UIManager():FireEvent(_G.UE_SHOW, "friendsys_applylist");
	elseif name == "btn_changeqianming" then
		
	end
end

function closeAllUI()
	_G.UIManager():FireEvent(_G.UE_HIDE, "friendsys_friendlist");
	_G.UIManager():FireEvent(_G.UE_HIDE, "friendsys_findfriend");
	_G.UIManager():FireEvent(_G.UE_HIDE, "friendsys_chatwindow");
	_G.UIManager():FireEvent(_G.UE_HIDE, "friendsys_blacklist");
	_G.UIManager():FireEvent(_G.UE_HIDE, "friendsys_applylist");
	_G.UIManager():FireEvent(_G.UE_HIDE, "friendsys_changeqianming");
end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	local name = _sender:getName();
	_G.print("---------sender "..name);
	_G.print("---------touchSender ".._touchSender:getName());
	if name == "btn_close" then

	elseif name == "btn_ok" then
	
	end
end

--获取所有好友的未读信息
function getAllUnReadMsgCount()
	local showSize = 0
	for i = 0,_G.FriendManager():getFriendInfoSize() - 1 do
		local friInfo = _G.FriendManager():getFriendInfoByIndex(i)
		local conversation = _G.FriendManager():getConversationByConversationId(friInfo.uuid)
		if conversation ~= nil then
			local cSize = conversation:getChatInfoSize()
			for k = 0,cSize - 1 do
				local chatInfo = conversation:getChatInfoByIndex(k)
				local show = chatInfo.show
				if show == false then
					showSize = showSize + 1
				end
			end
		end
	end
	return showSize
end