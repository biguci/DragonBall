local friends_list = nil;
local tableView = nil;
local friendItemLayout = nil;
local rowItemCount = 3; -- 列表中每行的item数
local itemInterval = 3; -- 每个item的间隔

local selfInfo_tab = {}

local bgId = {}
local leftBgId = {}
local rightBgId = {}

local btnFriendImg = {}

function init()
	local rootNode = this:getLayout();
	friends_list = _G.CTypeCast:findListView(rootNode, "friends_list");
	local layer = _G.UIManager():getUIViewByName("Item_friendsys_friendlist"):getLayout():findChildByName("itemLayout");
	friendItemLayout = _G.CTypeCast:cast_Layout(layer);
	
	--亮，灰
	btnFriendImg[1] = {"1010", "1022"} --好感
	btnFriendImg[2] = {"1009", "1025"} --体力
	btnFriendImg[3] = {"1011", "1024"} --碎片
	btnFriendImg[4] = {"1012", "1023"} --点赞

	s_txtlv = _G.CTypeCast:findText(rootNode, "txtlv");
	txt_zan = _G.CTypeCast:findText(rootNode, "txt_zan");
	txt_todaygotzao = _G.CTypeCast:findText(rootNode, "txt_todaygotzao");
	qianming_tips = _G.CTypeCast:findText(rootNode, "qianming_tips");
	txt_totalgotzao = _G.CTypeCast:findText(rootNode, "txt_totalgotzao");
	txt_totalzan = _G.CTypeCast:findText(rootNode, "txt_totalzan");
	s_txtvip = _G.CTypeCast:findTextBMFont(rootNode, "txtvip");
	qianmingtxt = _G.CTypeCast:findText(rootNode,"qianmingtxt");
	s_head = _G.CTypeCast:findImageView(rootNode,"head")
	s_head_kuan = _G.CTypeCast:findImageView(rootNode,"head_kuan")

	head_icon = _G.UserManager():getPlayerIcon()
	head_kuan_icon = _G.UserManager():getPlayerKuang()
	
	s_head:loadTexture(head_icon)
	s_head_kuan:loadTexture(head_kuan_icon)
	
	txt_zan:setString(_G.TextManager():getText("huozan1"))
	txt_totalzan:setString(_G.TextManager():getText("huozan2"))
	local str1 = _G.string.format("".._G.TextManager():getText("buchaoguo1"), 30);
	qianming_tips:setString(str1)
	
	local s_lv = _G.UserManager():getLevel()
	local s_vip = _G.UserManager():getVipLv()
	
	s_txtlv:setString("LV"..s_lv)
	s_txtvip:setString("VIP"..s_vip)
	
	bgId[1] = 41067;	--item的背景图Id
	bgId[2] = 41068;

	leftBgId[1] = 41069
	leftBgId[2] = 41070
	
	rightBgId[1] = 41106
	rightBgId[2] = 41105
	
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)
	if _ue == _G.UE_SHOW then
		this:show();
		_G.sendC2SCmd("friend:open");
	elseif _ue == _G.UE_HIDE then
		this:hide();
	elseif _ue == _G.UE_UPDATE then
		if _arg0 ~= nil then
			if _arg0 == "type_newChat" then
				receiveNewChat(_arg1,_arg2)
			elseif _arg0 == "type_newFri" then
				-- addNewFriend(_arg1)
			end
		end

	end
end

function onLoadJson(_result,_jsonString)
	if(_jsonString == nil) then
		return;
	end
	initData(_jsonString)
	_G.UIManager():FireEvent1s(_G.UE_UPDATE,"type_update_allChat","friendsys")
end

function onClick(_sender)
	local name = _sender:getName();
	if name == "btn_changeqianming" then
		if qianmingtxt:getString() ~= _G.TextManager():getText("haoyouxitongtips7") then
			_G.UIManager():FireEvent1s(_G.UE_SHOW, qianmingtxt:getString(), "friendsys_changeqianming");
		else
			_G.UIManager():FireEvent1s(_G.UE_SHOW, "", "friendsys_changeqianming");
		end
	end
end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	local name = _touchSender:getName();
	local uuid = _touchSender:getUserString("uuid")
	local fName = nil;
	local sendPieceStatus = _touchSender:getUserString("sendPieceStatus")
	local friendType = _touchSender:getUserString("friendType")
	
	if name ~= "itemLayout" then
		local parent = _touchSender:getParent()
		uuid = parent:getUserString("uuid")
		fName = parent:getUserString("fname")
		sendPieceStatus = parent:getUserString("sendPieceStatus")
		friendType = parent:getUserString("friendType")
	end
	friendType = _G.tonumber(friendType);
	if name == "btn_chat" then
		if friendType == 2 then
			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("friend_tips5"), "", "", "tanchukuang");
			return;
		end
		_G.UIManager():FireEvent2s(_G.UE_UPDATE, "type_showList_chat", uuid,"friendsys");
	elseif name == "btn_sendpower" then
		if friendType == 2 then
			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("friend_tips5"), "", "", "tanchukuang");
			return;
		end
		local msg = "friend:sendPower:"..uuid
		_G.sendC2SCmd(msg);
	elseif name == "btn_zan" then
		if friendType == 2 then
			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("friend_tips5"), "", "", "tanchukuang");
			return;
		end
		local msg = "friend:likeFriend:"..uuid
		_G.sendC2SCmd(msg);
	elseif name == "btn_delete" then
		_G.UIManager():FireEvent2s(_G.UE_SHOW, uuid, fName, "friendsys_delfriend");	
	elseif name == "btn_piece" then
		if friendType == 2 then
			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("friend_tips5"), "", "", "tanchukuang");
			return;
		end
		if _G.tonumber(sendPieceStatus) == 1 then
			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("friend_tips6"), "", "", "tanchukuang");
		else
			_G.UIManager():FireEvent1s2f(_G.UE_SHOW, uuid, selfInfo_tab.fnumber,selfInfo_tab.ftoplimit,"friendsys_send_piece");
		end
	elseif name == "btn_head" then
		if friendType == 2 then
			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("friend_tips5"), "", "", "tanchukuang");
			return;
		end
		_G.UIManager():FireEvent1s(_G.UE_SHOW, uuid,"friendsys_lookfriend_detail");
	elseif name == "btn_like" then
		if friendType == 2 then
			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("friend_tips5"), "", "", "tanchukuang");
			return;
		end
		local friInfo = _G.FriendManager():getFriendInfoByUuid(uuid)
		local friendType = friInfo.friendType
		local name = friInfo.name
		_G.UIManager():FireEvent2s1f(_G.UE_SHOW, uuid, name, friendType, "tanchukuang_friendsys_like");
	end
end

function initData(_jsonString)
	if(_jsonString == nil) then
		return;
	end
	_G.print("friendlist : ".._jsonString)
	friends_list:removeAllItems();
	friends_list:jumpToTop();
	_G.FriendManager():removeAllFriendInfo();
	local content = _G.cjson.decode(_jsonString);
	
	selfInfo_tab = {}
	selfInfo_tab.signature = content["signature"]
	selfInfo_tab.todaylike = content["todaylike"]
	selfInfo_tab.totallike = content["totallike"]
	selfInfo_tab.ftoplimit = content["ftoplimit"]
	selfInfo_tab.fnumber = content["fnumber"]
	selfInfo_tab.lv = content["lv"]
	selfInfo_tab.viplv = content["viplv"]
	
	txt_todaygotzao:setString(""..selfInfo_tab.todaylike)
	txt_totalgotzao:setString(""..selfInfo_tab.totallike)
	if selfInfo_tab.signature ~= "" then
		qianmingtxt:setString(""..selfInfo_tab.signature)
	else
		qianmingtxt:setString(_G.TextManager():getText("haoyouxitongtips7"));
	end
	
	-- _G.FriendManager():setCurFriendNum(content.fnumber);
	-- _G.FriendManager():setLimitFriendNum(content.ftoplimit);
	
	-- 设置好友数量
	_G.UIManager():FireEvent1s2f(_G.UE_UPDATE, "type_friend_num",selfInfo_tab.fnumber,selfInfo_tab.ftoplimit,"friendsys");
	
	local friendInfo = content["friendInfo"];--好友信息
	
	for i,v in _G.pairs(friendInfo) do
		local friInfo = _G.FriendManager():getNewFriendInfo()
		friInfo.isOnline = v["isOnline"]
		friInfo.uuid = v["fUuid"]
		friInfo.offLineTime = v["offLineTime"]
		friInfo.icon = v["icon"]
		friInfo.iconFrame = v["iconFrame"]
		friInfo.name = v["name"]
		friInfo.lv = v["flv"]
		friInfo.goodFeeling = v["goodFeeling"]
		friInfo.sendPowerState = v["sendPowerState"]
		friInfo.likeState = v["likeState"]
		friInfo.vip = v["fviplv"]
		friInfo.sendFragmentState = v["sendFragmentState"]
		friInfo.signautre = v["signautre"]
		friInfo.friendType = v["friendType"]
		friInfo.rank = v["rank"]
		friInfo.signature = v["signature"]
		
		_G.FriendManager():updateFriendInfo(friInfo)
	end	
	
	local friInfoSize = _G.FriendManager():getFriendInfoSize()
	for i = 0, friInfoSize - 1 do
	
		local friInfo = _G.FriendManager():getFriendInfoByIndex(i)
		if friInfo == nil then
			_G.print("friInfo == nil   "..i)
			return
		end
		
		local newLayout = friendItemLayout:clone();
		local btnhead = _G.CTypeCast:findButton(newLayout, "btn_head");
		local headpic = _G.CTypeCast:findImageView(newLayout, "headpic");
		local txtonline = _G.CTypeCast:findText(newLayout, "txt_online");
		local txtlv = _G.CTypeCast:findText(newLayout, "txt_lv");
		local txtname = _G.CTypeCast:findText(newLayout, "txt_name");
		local txtqianming = _G.CTypeCast:findText(newLayout, "txt_qianming");
		local txtchatnum = _G.CTypeCast:findText(newLayout, "txtchatnum");
		local txt_like_num = _G.CTypeCast:findText(newLayout, "txt_like_num");
		local btn_piece = _G.CTypeCast:findButton(newLayout, "btn_piece");
		local btn_zan = _G.CTypeCast:findButton(newLayout, "btn_zan");
		local btn_like = _G.CTypeCast:findButton(newLayout, "btn_like");
		local btn_sendpower = _G.CTypeCast:findButton(newLayout, "btn_sendpower");
		local txt_vip = _G.CTypeCast:findTextBMFont(newLayout, "txt_vip");
		-- local bg = _G.CTypeCast:findImageView(newLayout, "bg");
		-- local bg_right = _G.CTypeCast:findImageView(newLayout, "bg_right");
		-- local bg_left = _G.CTypeCast:findImageView(newLayout, "bg_left");
		local txtChat_bg = _G.CTypeCast:findImageView(newLayout, "txtChat_bg");
		local txtpowertime = _G.CTypeCast:findText(newLayout, "txt_powertime");
		txtpowertime:setVisible(false)  
		local btnLikeImg = _G.CTypeCast:findImageView(newLayout, "btnLikeImg");
		local btnPowerImg = _G.CTypeCast:findImageView(newLayout, "btnPowerImg");
		local btnPieceImg = _G.CTypeCast:findImageView(newLayout, "btnPieceImg");
		local btnZanImg = _G.CTypeCast:findImageView(newLayout, "btnZanImg");

		-- if i % 2 == 0 then
		-- 	bg:loadTexture(bgId[1])
		-- 	bg_right:loadTexture(rightBgId[1])
		-- 	bg_left:loadTexture(leftBgId[1])
		-- else
		-- 	bg:loadTexture(bgId[2])
		-- 	bg_right:loadTexture(rightBgId[2])
		-- 	bg_left:loadTexture(leftBgId[2])
		-- end
		
		friends_list:pushBackCustomItem(newLayout);
		local fname =  friInfo.name
		local flv =  friInfo.lv
		local ficon =  friInfo.icon
		local ficonFrame =  friInfo.iconFrame
		local fUuid = friInfo.uuid
		local fviplv = friInfo.vip
		local offLineTime = friInfo.offLineTime
		local goodFeeling = friInfo.goodFeeling
		local signature = friInfo.signature
		local friendType = friInfo.friendType
		local sendFragmentState = friInfo.sendFragmentState
		local sendPowerState = friInfo.sendPowerState
		local likeState = friInfo.likeState
		local isOnline = friInfo.isOnline

		if isOnline == 0 then
			local color = _G.SuperTools():createColor4B("BD670A")
			-- txtonline:setTextColor(color)
			_G.SuperTools():batchSetColor(btnhead, _G.MyColor3B.GRAY);
			txtonline:setString(_G.TextManager():getText("lixian_tips")..offLineTime)
		elseif isOnline == 1 then
			local color = _G.SuperTools():createColor4B("548B14")
			-- txtonline:setTextColor(color)
			_G.SuperTools():batchSetColor(btnhead, _G.Color3B.WHITE);
			txtonline:setString(offLineTime)
		end
		
		txtname:setString(fname)
		txtlv:setString("LV"..flv)
		txt_vip:setString("VIP"..fviplv)
		txtqianming:setString(signature)
		
		btnhead:loadTextureNormal(iconFrame)
		headpic:loadTexture(ficon)
		btnhead:loadTexturePressed(iconFrame)
		
		btnhead:setScale(0.8)
		btn_piece:setEnabled(sendFragmentState == 0)
		btn_sendpower:setEnabled(sendPowerState == 0)
		btn_zan:setEnabled(likeState == 0)
		if sendFragmentState == 0 then
			btnPieceImg:loadTexture(btnFriendImg[3][1]);
		else
			btnPieceImg:loadTexture(btnFriendImg[3][2]);
		end
		
		if sendPowerState == 0 then
			btnPowerImg:loadTexture(btnFriendImg[2][1]);
		else
			btnPowerImg:loadTexture(btnFriendImg[2][2]);
		end

		if likeState == 0 then
			btnZanImg:loadTexture(btnFriendImg[4][1]);
		else
			btnZanImg:loadTexture(btnFriendImg[4][2]);
		end

		local count = getUnReadMsgCount(fUuid)
		if count > 0 then
			txtchatnum:setString(""..count)
			txtChat_bg:setVisible(true)
		else
			txtChat_bg:setVisible(false)
		end
		
		--好感度
		if goodFeeling > 0 then
			txt_like_num:setString(""..goodFeeling)
			txt_like_num:setVisible(true)
		else
			txt_like_num:setVisible(false)
		end

		if friendType == 0 then --空心
			btnLikeImg:loadTexture(btnFriendImg[1][2]) 
		elseif friendType == 1 then --红心
			btnLikeImg:loadTexture(btnFriendImg[1][1])
		elseif friendType == 2 then
			btnLikeImg:loadTexture(btnFriendImg[1][2])
		end
		
		newLayout:setUserString("uuid",fUuid)
		newLayout:setUserString("fname",fname)
		newLayout:setUserString("sendPieceStatus",friInfo.sendFragmentState)
		newLayout:setUserString("friendType",friendType)
	end
	
end

function getUnReadMsgCount(_uuid)
	
	--_G.print("getUnReadMsgCount..uuid : ".._uuid)
	local conversation = _G.FriendManager():getConversationByConversationId(_uuid)
	
	local showSize = 0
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
	--_G.print("getUnReadMsgCount..showSize : "..showSize)
	return showSize
end

-- 收到信息 更新未读数量显示
function receiveNewChat(_uuid,_id)
	local index = -1
	
	-- 根据uuid获取 listView的 index
	local friInfoSize = _G.FriendManager():getFriendInfoSize()
	for i = 0,friInfoSize - 1 do
		local friInfo = _G.FriendManager():getFriendInfoByIndex(i)
		if _uuid == friInfo.uuid then
			index = i
			break
		end
	end
	
	if index == -1 then
		return
	end
	local count = getUnReadMsgCount(_uuid)
	
	_G.print("index : "..index)
	
	local list_item = friends_list:getItem(index)
	local txtchatnum = _G.CTypeCast:findText(list_item, "txtchatnum");
	local txtChat_bg = _G.CTypeCast:findImageView(list_item, "txtChat_bg");
	txtchatnum:setString(""..count)
	txtChat_bg:setVisible(true)
	
	_G.UIManager():FireEvent1s(_G.UE_UPDATE,"type_update_allChat","friendsys")
end
