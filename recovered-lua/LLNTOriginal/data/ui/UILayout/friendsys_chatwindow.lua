local member_list
local chatList
local TextField_input
local txtInput
local colorTable = {"#ffffff","#ff0000"};
local mFillNum = 0;
local liaotian_tableView = nil;

local member_tableView = nil

local curFriendUuid = ""
local fTab = nil
local facebg
local facelist
local isCreateChat = false
local colNum = 8 
local faceItem
local faceNum = 65

--移除聊天的标识
local removeFriUuid = {}

function init()
	local rootNode = this:getLayout();

	local layer = _G.UIManager():getUIViewByName("Item_friendsys_face"):getLayout():findChildByName("itemLayout");
	faceItem = _G.CTypeCast:cast_Layout(layer);

	chatList = _G.CTypeCast:findListView(rootNode, "chat_list");
	member_list = _G.CTypeCast:findListView(rootNode, "member_list");
	local Item_friendsys_chathead1 = _G.UIManager():getUIViewByName("Item_friendsys_chathead1"):getLayout():findChildByName("itemLayout");
	itemChatTop = _G.CTypeCast:cast_Layout(Item_friendsys_chathead1);
	
	local Item_friendsys_chathead2 = _G.UIManager():getUIViewByName("Item_friendsys_chathead2"):getLayout():findChildByName("itemLayout");
	itemChatLeft = _G.CTypeCast:cast_Layout(Item_friendsys_chathead2);
	
	TextField_input = _G.CTypeCast:findTextField(rootNode, "TextField_input");
	txtInput = _G.CTypeCast:findText(rootNode, "txtInput");
	txtInput = _G.RichText:create(txtInput,true);
	mFillNum = _G.math.floor(chatList:getContentSize().height / itemChatLeft:getContentSize().height);  --聊天框能显示的item数量，用于之后的offset计算

	no_chat = _G.CTypeCast:findLayout(rootNode,"no_chat")
	chat = _G.CTypeCast:findLayout(rootNode,"chat")
	facelist = _G.CTypeCast:findListView(rootNode,"face_list")
	facebg = _G.CTypeCast:findImageView(rootNode,"facebg")
	facebg:setVisible(false)

	local btn_voice = _G.CTypeCast:findButton(rootNode, "btn_voice");
	btn_voice:setVisible(false);
	
	local uuid = _G.UserManager():getUuidStr()
	_G.print("self_uuid $$$$$$$$$$$$$$$$$ "..uuid)
	
	facelist:removeAllItems();
	for i = 0, faceNum-1 do 
		local row = i / colNum;
		local col = _G.SuperTools():rem(i, colNum);
		local needItem = nil;
		local newLayout = nil;
		if col == 0 then
		    newLayout =  _G.SuperTools():buildArrangeLayout(faceItem,colNum,colNum);
			facelist:pushBackCustomItem(newLayout);	
			needItem = newLayout:getChildByName("0");
		else
			needItem = facelist:getItem(row):getChildByName(""..col);
			needItem:setVisible(true);
		end
		
		local faceImg = _G.CTypeCast:findImageView(needItem, "face");
		faceImg:loadTexture(i+1)
		needItem:setUserString("faceid", i+1)
		
	end

	-- local Text_20 = _G.CTypeCast:findText(rootNode, "Text_20");
	-- Text_20:setString(_G.TextManager():getText("friends_zanwuxiaoxi"));
	local btn_send_txt = _G.CTypeCast:findText(rootNode, "btn_send_txt");
	btn_send_txt:setString(_G.TextManager():getText("friends_send"));
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)
	if _ue == _G.UE_SHOW then
		if _arg0 == "type_create_chat" then
			isCreateChat = true
			curFriendUuid = _arg1
			for i = 1, #removeFriUuid do
				if removeFriUuid[i] == curFriendUuid then
					_G.table.remove(removeFriUuid,i)
					break
				end
			end
		else
			isCreateChat = false
			curFriendUuid = ""
		end
		
		initData()
		liaotian_all()
		this:show();
		TextField_input:setString("")
		txtInput:setString(_G.TextManager():getText("input_str"))
	elseif _ue == _G.UE_HIDE then
		closeUi()
	elseif _ue == _G.UE_UPDATE then
		if _arg0 ~= nil and _arg0 == "type_newChat" then
			--_G.print("_arg0 == ".._arg0)
			receiveNewChat(_arg1,_arg2)
		end
	end
end

function initData()
	chatList:removeAllChildren();
	chatList:removeAllItems();
	liaotian_tableView = nil;
	
	member_list:removeAllChildren();
	member_list:removeAllItems();
	member_tableView = nil

	fTab = getShowFriend()
	
	_G.print("chatwindow showSize : "..#fTab)
	
	if(#fTab == 0) then
		no_chat:setVisible(true)
		chat:setVisible(false)
		return 
	end
	no_chat:setVisible(false)
	chat:setVisible(true)
	
	if curFriendUuid == "" then
		--默认显示第一个好友
		curFriendUuid = fTab[1].uuid
	end

end

function closeUi()
	chatList:removeAllChildren();
	chatList:removeAllItems();
	mFillNum = 0;
	liaotian_tableView = nil;
	
	member_list:removeAllChildren();
	member_list:removeAllItems();
	member_tableView = nil
	curFriendUuid = ""
	fTab = nil
	this:close();
end

function onLoadJson(_jsonString)
	_G.print(_jsonString)
end

function onClick(_sender)
	local name = _sender:getName();
	_G.print("onClick  name: ",name);
	if name == "btn_voice" then

	elseif name == "btn_face" then
		local visible = facebg:isVisible();
		facebg:setVisible(not visible);
		if visible then
			facelist:jumpToTop();
		end
	elseif name == "btn_send" then
		sendChat();
		TextField_input:setString("")
		txtInput:setString(_G.TextManager():getText("input_str"))
	end
end

function sendChat(_type,_msg)
	facebg:setVisible(false);
	local message = TextField_input:getString();
	TextField_input:setString("");
	local contentType = 0
	if message == "" then
		_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("friend_tips4"), "", "", "tanchukuang");
		return
	end
	
	local newInfo = _G.FriendManager():getNewFriendChatInfo()
	newInfo.name = _G.UserManager():getNickName()
	newInfo.uuidStr = curFriendUuid
	newInfo.id = curFriendUuid.."_"..newInfo.CreateTime
	newInfo.type = 1
	newInfo.show = true
	newInfo.content = message
	newInfo.contentType = contentType
	_G.FriendManager():addNewFriendChatInfo(newInfo)
	
	local conversation = _G.FriendManager():getConversationByConversationId(curFriendUuid)
	
	local msg = "friend:chat:"..curFriendUuid..":"..message..":"..newInfo.CreateTime..":"..newInfo.contentType
	_G.sendC2SCmd(msg);
	
	local size = conversation:getChatInfoSize();
	if(size >0) then
		if liaotian_tableView == nil then
			liaotian_tableView = _G.CustomTableView:create(chatList, size, itemChatLeft, 1,true);
		else
			liaotian_tableView:setCellNum(size);
			liaotian_tableView:insertCellAtIndex(size-1, chatList);
		end
	end
end

function setTableViewCell(_layout, _index)
	_G.print("this is tableViewCell" .. _index);
	
	fTab = getShowFriend()
	
	local name = _layout:getChildByName("left")
	if name ~= nil then
		_G.print("Cell_name:" .."Item_friendsys_chathead2");
		
		local conversation = _G.FriendManager():getConversationByConversationId(curFriendUuid)
		local friendInfo = _G.FriendManager():getFriendInfoByUuid(curFriendUuid)
		local chatInfo = conversation:getChatInfoByIndex(_index)
		
		local cType = chatInfo.type
		local name = chatInfo.name
		local content = chatInfo.content
		local CreateTime = chatInfo.CreateTime
		local contentType = chatInfo.contentType
		local extraMsg = chatInfo.extraMsg
		local vip = friendInfo.vip
		local lv = friendInfo.lv
		local icon = ""
		local iconFrame = ""
		
		local left = _G.CTypeCast:findLayout(_layout, "left");
		local right = _G.CTypeCast:findLayout(_layout, "right");
		local suffix = "l"
		
		
		if cType == 0 then  -- 好友发来的信息
			left:setVisible(true)
			right:setVisible(false)
			suffix = "l"

			local friInfo = _G.FriendManager():getFriendInfoByUuid(curFriendUuid)
			icon = friInfo.icon
			iconFrame = friInfo.iconFrame
			
		elseif cType == 1 then  -- 自己发出去的信息
			left:setVisible(false)
			right:setVisible(true)
			suffix = "r"
			local melv = _G.UserManager():getLevel();
			lv = melv
			icon = _G.UserManager():getPlayerIcon()
			iconFrame = _G.UserManager():getPlayerKuang()
			vip = _G.UserManager():getVipLv()
		end
		
		local lt_face = _G.CTypeCast:findImageView(_layout, "lt_face_"..suffix);
		local lt_headBg = _G.CTypeCast:findImageView(_layout, "lt_headBg_"..suffix);
		local lt_headIcon = _G.CTypeCast:findImageView(_layout, "lt_headIcon_"..suffix);
		local paopao = _G.CTypeCast:findImageView(_layout, "paopao_"..suffix);
		local lt_vip = _G.CTypeCast:findTextBMFont(_layout, "lt_vip_"..suffix);
		local lt_name = _G.CTypeCast:findText(_layout, "lt_name_"..suffix);
		local lt_time = _G.CTypeCast:findText(_layout, "lt_time_"..suffix);
		local lt_text = _G.CTypeCast:findText(_layout, "lt_text_"..suffix);
		local lt_tempText = _G.CTypeCast:findText(_layout, "lt_tempText_"..suffix);
		local piece_txt = _G.CTypeCast:findText(_layout, "piece_txt_"..suffix);
		local btnsend = _G.CTypeCast:findButton(_layout, "btnsend_"..suffix);
		local lt_lv = _G.CTypeCast:findText(_layout, "lt_lv_"..suffix);
		
		lt_lv:setString("LV"..lv)
		btnsend:setPositionXY(620, 40);
		local showTime = getShowTime(CreateTime)
		
		lt_name:setString(name)
		piece_txt:setString(_G.TextManager():getText("dianjizengsong"))
		--lt_text:setString(content)
		lt_tempText:setString(content)
		lt_time:setString(showTime)
		lt_headIcon:loadTexture(icon)
		lt_headBg:loadTexture(iconFrame)
		lt_vip:setString("VIP"..vip)
		
		local chatRichText = _G.RichText:create(lt_text,false);
		chatRichText:setString(content)
		--chatRichText:setVisible(true)
		lt_tempText:setVisible(false)
		local contentSize = chatRichText:getRealSize();
		local width = contentSize.width+30; 
		local height = contentSize.height+10;
		if(height < 50) then 
			height = 50;
		else
			height = height + 20;
		end
		paopao:setSize(width+30, height);
		lt_text:setSize(width - 30, 60);
		
		btnsend:setVisible(false)
		chatRichText:setVisible(true)
		lt_face:setVisible(false)
		
		if contentType == 1 then  --索取碎片
			btnsend:setVisible(true)
			btnsend:setUserString("piece_id",extraMsg)
		end
		
		-- if contentType == 2 then --表情
		-- 	lt_face:loadTexture(content)
		-- 	chatRichText:setVisible(false)
		-- 	lt_face:setVisible(true)
		-- 	paopao:setSize(80, 60);
		-- end
		
	else
		_G.print("Cell_name:" .."Item_friendsys_chathead1");
		
		local fUuid = fTab[_index + 1].uuid
		local showSize = fTab[_index + 1].showSize
		local name = fTab[_index + 1].name
		
		local friInfo = _G.FriendManager():getFriendInfoByUuid(fUuid)
		local icon = friInfo.icon
		local iconFrame = friInfo.iconFrame
		
		local bg1 = _G.CTypeCast:findImageView(_layout,"bg1")
		local headkuan = _G.CTypeCast:findImageView(_layout,"headkuan")
		local headicon = _G.CTypeCast:findImageView(_layout,"headicon")
		local txtheadname = _G.CTypeCast:findText(_layout,"txtheadname")
		local txtchatnum = _G.CTypeCast:findText(_layout,"txtchatnum")
		local txtchatnumBg = _G.CTypeCast:findImageView(_layout,"txtchatnumBg")
		local btnclosechat = _G.CTypeCast:findButton(_layout,"btnclosechat")
		
		btnclosechat:setUserString("fUuid",fUuid)
		
		headkuan:setScale(0.6);
		txtheadname:setString(""..name)
		headicon:loadTexture(icon)
		headkuan:loadTexture(iconFrame)
		
		if showSize > 0 then
			txtchatnum:setString(""..showSize)
			txtchatnumBg:setVisible(true)
		else
			txtchatnum:setString("")
			txtchatnumBg:setVisible(false)
		end
		_G.UIManager():FireEvent1s(_G.UE_UPDATE,"type_update_allChat","friendsys")
		--_G.print("fUuid:" ..fUuid);
		--_G.print("curFriendUuid:" ..curFriendUuid);
		if fUuid == curFriendUuid then
			bg1:loadTexture("5065")
		else
			bg1:loadTexture("5066")
		end
		
	end

end

function CustomTableViewCell_onTouch(_touchWidget, _index)
	_G.print("_touchWidget_name:" .._touchWidget:getName());
	_G.print("_touchWidget__index:" .._index);
	
	local touchName = _touchWidget:getName();
	if touchName == "btnclosechat" then
		local fUuid = _touchWidget:getUserString("fUuid")
		_G.print("CustomTableViewCell_onTouch_close : "..fUuid)
		closeFriendChat(fUuid)
	elseif touchName == "itemLayout" then
		 local btnclosechat = _touchWidget:getChildByName("btnclosechat")
		 if btnclosechat ~= nil then  
		 	local fUuid = btnclosechat:getUserString("fUuid")
		 	_G.print("CustomTableViewCell_onTouch_uuid : "..fUuid)
		 	changeFriend(fUuid)
		 end
	elseif touchName == "btnsend_l" then
		local piece_id = _touchWidget:getUserString("piece_id")
		_G.print("piece_id:" ..piece_id);
		_G.UIManager():FireEvent2s(_G.UE_SHOW,piece_id,curFriendUuid,"tanchu_friendsys_askpiece")
	end
	
end

--显示所有信息
function liaotian_all()

	if curFriendUuid == "" then
		return
	end

	local showSize = 0
	for k,v in _G.pairs(fTab) do
		if v.uuid == curFriendUuid then
			showSize = v.size
			break
		end
	end
	
	setFriendChatShow()
	if((liaotian_tableView == nil) and (showSize > 0)) then
		_G.print("tableview is nil");
		liaotian_tableView = _G.CustomTableView:create(chatList, showSize, itemChatLeft, 1,false);
		if(showSize > mFillNum) then 
			_G.print("fillNum:" .. mFillNum);
			liaotian_tableView:scrollToBottom(chatList);
		else
		end
	end
	
	if member_tableView == nil then
		member_tableView = _G.CustomTableView:create(member_list,#fTab,itemChatTop,1,true)
	end
	
end

--获得当前登录有未读信息的好友uuid 和 未读信息的数量
function getShowFriend()
	local tab = {}
	local count = 1
	local fSize = _G.FriendManager():getFriendInfoSize()
	
	--_G.print("chatwindow fSize : "..fSize)
	--_G.print("chatwindow removeFriUuid : "..#removeFriUuid)
	
	for i = 0 ,fSize - 1 do
		local friInfo = _G.FriendManager():getFriendInfoByIndex(i)
		local uuid = friInfo.uuid
		local name = friInfo.name
		local iconFrame = friInfo.iconFrame
		local icon = friInfo.icon

		local conversation = _G.FriendManager():getConversationByConversationId(uuid)
		
		if conversation ~= nil then
			local cSize = conversation:getChatInfoSize()
			
			local showSize = 0
			for k = 0,cSize - 1 do
				local chatInfo = conversation:getChatInfoByIndex(k)
				local show = chatInfo.show
				if show == false then
					showSize = showSize + 1
				end
			end
			
						--有未读信息取消 移除标识
			if showSize > 0 then
				for i = 1, #removeFriUuid do
					if removeFriUuid[i] == uuid then
						_G.table.remove(removeFriUuid,i)
						break
					end
				end
			end
			
			local isMoved = false
			for i = 1,#removeFriUuid do
				local removeUuid = removeFriUuid[i]
				if removeUuid == uuid then
					isMoved = true
					break
				end
			end
			
			if cSize > 0 and isMoved == false then
				tab[count] = {}
				tab[count].uuid = uuid
				tab[count].size = cSize
				tab[count].showSize = showSize
				tab[count].name = name
				tab[count].iconFrame = iconFrame
				tab[count].icon = icon
				count = count + 1
			end
			
			-- 新建聊天
			if cSize == 0 and isCreateChat and uuid == curFriendUuid then
				tab[count] = {}
				tab[count].uuid = uuid
				tab[count].size = cSize
				tab[count].showSize = showSize
				tab[count].name = name
				tab[count].iconFrame = iconFrame
				tab[count].icon = icon
				count = count + 1
			end
		else
			-- 新建聊天
			if isCreateChat and uuid == curFriendUuid then
				tab[count] = {}
				tab[count].uuid = uuid
				tab[count].size = 0
				tab[count].showSize = 0
				tab[count].name = name
				tab[count].iconFrame = iconFrame
				tab[count].icon = icon
				count = count + 1
			end
		end
	end
	return tab
end

--收到新的信息
function receiveNewChat(_uuid,_id)
	no_chat:setVisible(false)
	chat:setVisible(true)
	
	_G.print("receiveNewChat : ".._uuid)
	for i = 1, #removeFriUuid do
		if removeFriUuid[i] == _uuid then
			_G.table.remove(removeFriUuid,i)
			break
		end
	end
	fTab = getShowFriend()
	
	if curFriendUuid ~= _uuid then
		if curFriendUuid == "" then
			curFriendUuid = _uuid
			setFriendChatShow()
		end
		
		if member_tableView == nil then
			member_tableView = _G.CustomTableView:create(member_list,#fTab,itemChatTop,1,true)
		else 
			member_tableView:setCellNum(#fTab);
			member_tableView:insertCellAtIndex(#fTab-1, member_list);
		end
	end
	
	
	
	if curFriendUuid ~= _uuid then
		return
	end
	
	setFriendChatShow()
	local size = 0
	for i = 1, #fTab do
		local uuid = fTab[i].uuid
		if uuid == curFriendUuid then
			size = fTab[i].size
			break
		end
	end
	
	
	if(liaotian_tableView == nil) then
		_G.print("tableview is nil");
		liaotian_tableView = _G.CustomTableView:create(chatList, size, itemChatLeft, 1,false);
		if(size > mFillNum) then 
			_G.print("fillNum:" .. mFillNum);
			liaotian_tableView:scrollToBottom(chatList);
		else
			--聊天信息量能在窗口内全部显示，不做tableview的偏移
		end
	else
		liaotian_tableView:setCellNum(size);
		liaotian_tableView:insertCellAtIndex(size-1, chatList);
	end
	
end

--切换会话窗口
function changeFriend(_uuid)
	if curFriendUuid == _uuid then
		return
	end
	
	curFriendUuid = _uuid
	initData()
	liaotian_all()
end

--设置当前信息为已读
function setFriendChatShow(_uuid)
	
	local clearFUuid = curFriendUuid
	if _uuid ~= nil then
		clearFUuid = _uuid
	end
	local friConversion = _G.FriendManager():getConversationByConversationId(clearFUuid)
	
	if friConversion == nil then
		return
	end
	
	local friChatSize = friConversion:getChatInfoSize()
	for i = 0, friChatSize - 1 do
		local chatInfo = friConversion:getChatInfoByIndex(i)
		chatInfo.show = true
		_G.FriendManager():updateFriendChatInfo(chatInfo)
	end
	
	fTab = getShowFriend()
end

-- 关闭会话
function closeFriendChat(_uuid)
	--_G.FriendManager():deleteConversationByConversationId(_uuid)
	_G.table.insert(removeFriUuid,_uuid)
	setFriendChatShow(_uuid)
	if curFriendUuid == _uuid then
		curFriendUuid = ""
	end
	initData()
	liaotian_all()
end

function getShowTime(_createTime)
	local timeFormat = _G.SuperTools():getTime(_createTime)
	local curTimeFormat = _G.SuperTools():getCurrentTime()
	
	local timeTable = _G.split(timeFormat,":")
	local curTimeTable = _G.split(curTimeFormat,":")
	
	--_G.print("timeFormat : "..timeFormat)
	--_G.print("curTimeFormat : "..curTimeFormat)
	
	local year = timeTable[1]
	local month = timeTable[2]
	local day = timeTable[3]
	local hour = timeTable[4]
	local minute = timeTable[5]
	local second = timeTable[6]
	
	if timeTable[1] == curTimeTable[1] and timeTable[2] == curTimeTable[2] and timeTable[3] == curTimeTable[3] then
		--同一天的信息
		
		hour = _G.tonumber(hour) >= 10 and hour or ("0"..hour)
		minute = _G.tonumber(minute) >= 10 and minute or ("0"..minute)
		second = _G.tonumber(second) >= 10 and second or ("0"..second)
		
		return hour..":"..minute
	else
		month = _G.tonumber(month) >= 10 and month or ("0"..month)
		day = _G.tonumber(day) >= 10 and day or ("0"..day)
		hour = _G.tonumber(hour) >= 10 and hour or ("0"..hour)
		minute = _G.tonumber(minute) >= 10 and minute or ("0"..minute)
		second = _G.tonumber(second) >= 10 and second or ("0"..second)
		
		return month..":"..day.." "..hour..":"..minute
	end
	
	return ""
end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)		
	local name = _sender:getName();
	local faceid = _touchSender:getUserString("faceid")
	local content = TextField_input:getString();
	content = content.."["..faceid.."]"
	TextField_input:setString(content)
	txtInput:setString(TextField_input:getString());
end

function onEvent(_sender, eventType)
	local name = _sender:getName();
	txtInput:setString(TextField_input:getString())
end