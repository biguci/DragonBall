
local chatItemLayout = nil;
local mode_last = 0; --聊天分类
local MAXs = 50;
local typeIcon = {};
local colorTable = {"#ffffff","#ff0000"};
local mMenuIcon = {};
local menuType = 0;
local menuTap = {};
local menuPanel = {};
local chatInfoTap = {};--保存的聊天信息
local faceTab = {};
local faceOpen = 0;
local faceId = nil;
local faceItem = nil;
local duihua_text = nil;

local rootNode
local lt_btnRecord
local chatInputText
local lt_btnFace
local biaoqing
local face_list
local chatList
local chatRichText;
local mFillNum = 0;
--表情特效ID：40002,40003

local liaotian_tableView = nil;

local leftLayoutTab = {}

function init()	
	rootNode = this:getLayout();

	_G.Print("=-=======init ui:"..this:getName());
	typeIcon[0] = "8084";
	typeIcon[1] = "8082";
	typeIcon[2] = "8083";
	
	mMenuIcon[0] = "8096";
	mMenuIcon[1] = "8097";
	mMenuIcon[2] = "8098";
	mMenuIcon[3] = "8099";
	mMenuIcon[4] = "8100";
	mMenuIcon[5] = "8101";
	
	local rootNode = this:getLayout();
	-- menuPanel[0] = _G.CTypeCast:findButton(rootNode, "lt_btnMenu1");
	
	menuTap[0] = _G.CTypeCast:findImageView(rootNode, "lt_menuIcon1");
	menuTap[1] = _G.CTypeCast:findImageView(rootNode, "lt_menuIcon2");
	menuTap[2] = _G.CTypeCast:findImageView(rootNode, "lt_menuIcon3");
	
	menuPanel[0] = _G.CTypeCast:findButton(rootNode, "lt_btnMenu1");
	menuPanel[1] = _G.CTypeCast:findButton(rootNode, "lt_btnMenu2");
	menuPanel[2] = _G.CTypeCast:findButton(rootNode, "lt_btnMenu3");

	local layer = _G.UIManager():getUIViewByName("Item_liaotian"):getLayout():findChildByName("itemLayout");
	chatItemLayout = _G.CTypeCast:cast_Layout(layer);
	local chatText = _G.CTypeCast:findText(chatItemLayout, "lt_text");
	if(chatText:findChildByName("lt_text_richText") == nil) then
		_G.RichText:create(chatText,false);
	end

	faceTab = _G.faceID;
	-- faceTab[0] = 8084;
	-- faceTab[1] = 8082;
	-- faceTab[2] = 8083;


	local facelayout= _G.UIManager():getUIViewByName("Item_liaotian_biaoqing"):getLayout():findChildByName("itemlayout");
	faceItem = _G.CTypeCast:cast_Layout(facelayout);

	lt_btnRecord = _G.CTypeCast:findButton(rootNode, "lt_btnRecord");
	chatInputText = _G.CTypeCast:findTextField(rootNode, "chatInputText");
	lt_btnFace = _G.CTypeCast:findButton(rootNode, "lt_btnFace");
	biaoqing = _G.CTypeCast:findLayout(rootNode, "biaoqing");
	face_list = _G.CTypeCast:findListView(rootNode, "face_list");
	chatList = _G.CTypeCast:findListView(rootNode, "chatList");

	lt_btnRecord:setVisible(false)--录音隐藏
	-- lt_btnFace:setVisible(false)


	mFillNum = _G.math.floor(chatList:getContentSize().height / chatItemLayout:getContentSize().height);  --聊天框能显示的item数量，用于之后的offset计算
	chatInputText:setPlaceHolder(_G.TextManager():getText("input_str"))
	
	local Panel_1 = _G.CTypeCast:findLayout(rootNode, "Panel_1")
	leftLayoutTab[1] = Panel_1
	
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2, _arg3, _arg4, _arg5, _arg6, _arg7)
	
	if _ue == _G.UE_SHOW then		
		menuType = 0;
		mode_last = 0;
		chatInfoTap = {};
		_G.ChatManager():setChatOpen(true);
		initData();
		this:show();

		faceOpen = 0;
		-- biaoqing:setVisible(false);
	elseif _ue == _G.UE_HIDE then
		liaotian_hide()
	elseif _ue == _G.UE_RECEIVE_BROADCAST then
		
	elseif _ue == _G.UE_UPDATE then
		_G.print("---->liaotian:".._arg0.."  ".._arg2);
		local size = _G.ChatManager():getChatInfoSize(0);
		if(size >0) then
			if liaotian_tableView == nil then
				liaotian_tableView = _G.CustomTableView:create(chatList, size, chatItemLayout, 1,true);
			else
				liaotian_tableView:setCellNum(size);
				liaotian_tableView:insertCellAtIndex(size-1, chatList);
				--liaotian_tableView:scrollToIndex(size-1, chatList);--insert之后，scroll有问题，实现中，会对偏移量做计算，但是当偏移量为0的时候还是会做便宜，奇怪！！
			end
		end
	end	
end

function liaotian_hide()
	_G.ChatManager():setChatOpen(false);
	-- _G.SuperTools():removeAllEffNode();
	biaoqing:setVisible(false);
	faceOpen = 0;
	face_list:removeAllItems();
	chatList:removeAllItems();
	chatList:removeAllChildren();
	liaotian_tableView = nil;
	this:close();
end

function onClick(_sender)
	local name = _sender:getName();
	_G.print("---->name:"..name);
	
	if name == "lt_btnClose" or name == "lt_btnBg" then
		liaotian_hide();
	elseif name == "lt_btnGo" then -- 发送
		local lv = _G.UserManager():getLevel();
		if(lv < _G.SYS_OPENLV_CHAT) then
			local content = _G.TextManager():getText("chat_unlock");
			_G.UIManager():FireEvent3s(_G.UE_SHOW, content, "", "", "tanchukuang");
			chatInputText:setString("");
			return;
		end
		liaotian_go();
	elseif name == "lt_btnMenu1" then
		if(menuType == 0) then 
			return 
		end
		menuType = 0;
		mode_last = 0;
		liaotian_menu(0);	
		initData();
	elseif name == "lt_btnMenu2" then
		if(menuType == 1) then
			return 
		end
		menuType = 1;
		mode_last = 0;
		liaotian_menu(1);
		initData();
	elseif name == "lt_btnMenu3" then
		if(menuType == 2) then
			return
		end
		local userLv = _G.UserManager():getLevel();
		_G.print("++++++++++++++++userLv: "..userLv);
		local alliance_grade = _G.SYS_OPENLV_ALLIANCE;
		_G.print("+++++++++++++++++alliance_grade: "..alliance_grade);
		if userLv >= alliance_grade then --战队等级大于联盟等级，开放联盟
			_G.print("+++++++++++++++++UnionId: ".._G.getUnionId());
			if _G.getUnionId() == 0 then --判断是否加入联盟
				_G.print("++++++++++++您还未加入联盟呢");
				local content = "Cần gia nhập liên minh mới có thể chat";
				_G.UIManager():FireEvent3s(_G.UE_SHOW, content, "", "", "tanchukuang");
			else
				menuType = 2;
				mode_last = 2;
				liaotian_menu(2);
				initData();
			end
		else
			local content = _G.TextManager():getText2("unionUnlock",alliance_grade)
			_G.UIManager():FireEvent3s(_G.UE_SHOW, content, "", "", "tanchukuang");
		end
	elseif name == "lt_btnFace" then
		if faceOpen == 0 then
			biaoqing:setVisible(true)
			faceOpen = 1
			initFace();
		else
			biaoqing:setVisible(false)
			faceOpen = 0
		end
		_G.print("**************send face:");
	end
end

--录音功能
function onTouch(_sender, _type)
	local name = _sender:getName();
	_G.print("---->name:"..name);
	if name == "lt_btnRecord" then
		
	end
end

function liaotian_menu(value)	
	for i=0,2 do
		local m = i*2 + 1;
		if value == i then		
			menuTap[i]:loadTexture(mMenuIcon[m]);
		else
			menuTap[i]:loadTexture(mMenuIcon[m-1]);
		end
	end	
end

function liaotian_go()
	local message = chatInputText:getString();
	_G.print(" message 1= "..message);
	local charTab = {}
	charTab["<"] = "＜"
	charTab[">"] = "＞"
	charTab["#"] = "＃"
	message = _G.common_specialCharReplace(message, charTab)
	_G.print(" message 2= "..message);
		
	local soundUrl = "";
	local receiver = "";
	local cur_mode = mode_last;
	message = _G.ChatManager():chatInsertColorCode(message,colorTable[cur_mode + 1]);

	_G.print(" message = "..message.."   "..cur_mode);
		
	_G.ChatManager():sendChatMessage(receiver, cur_mode, message,soundUrl);
	chatInputText:setString("");
end

function initData()
	chatList:removeAllChildren();
	liaotian_tableView = nil
	chatList:removeAllItems();
	liaotian_menu(menuType);
	liaotian_all();
end

function liaotian_all()
	local size = _G.ChatManager():getChatInfoSize(0);
	if(size == 0) then return end
	_G.print("tableView size:" .. size);
	if(liaotian_tableView == nil) then
		_G.print("tableview is nil");
		liaotian_tableView = _G.CustomTableView:create(chatList, size, chatItemLayout, 1,true);
		if(size > mFillNum) then 
			_G.print("fillNum:" .. mFillNum);
			--liaotian_tableView:scrollToIndex(size-1, chatList);
			liaotian_tableView:scrollToBottom(chatList);
		else
			--聊天信息量能在窗口内全部显示，不做tableview的偏移
		end
	end
end

--聊天窗口刷新聊天内容
function liaotian_update(_content, _name, _uuid, _icon, _iconFrame, soundUrl, _type, vipLv, _isSave)
	-- local tempType = _type+0;	

	-- _G.print("聊天信息:uuid = ".._uuid.."name = ".._name.."content  = ".._content);

	-- _G.print("ListView length 1 = "..chatList:getItemCount())

	-- _G.print("type :".._type)

	-- local length= chatList:getItemCount()

	-- if tempType == 9 then
	-- 	_G.print("stop player = ".._uuid.." ")--禁言玩家  --gm:removegag:2442136410100000003
	-- 	for i=chatList:getItemCount()-1,0,-1 do
	-- 		if chatList:getItem(i) ~= nil then
	-- 			local layout = chatList:getItem(i)
	-- 			if layout:getUserString("id") == _uuid then
	-- 				chatList:removeItem(i)
	-- 			end
	-- 		end	
	-- 	end
	-- 	return
	-- end

	-- liaotian_fillout_content(_content, _name, _uuid, _icon, _iconFrame, soundUrl, tempType,vipLv);
	-- liaotian_deal_contentLimit(tempType);
	-- chatList:jumpToBottom();

end

--内容填入
function liaotian_fillout_content(_content, _name, _uuid, _icon, _iconFrame, soundUrl, _type, vipLv)	


	-- _G.print("----------type:".._type);
	-- _G.print("--------------content".._content);
	
	-- local index = liaotian_getHyperSaveIndex(_type)

	-- local newLayout = chatItemLayout:clone();
	-- chatList:pushBackCustomItem(newLayout);
	
	-- _G.print("  "..typeIcon[_type+0]);
	-- _G.print("  "..vipLv);
	-- _G.print("  ".._icon);
	-- _G.print("  ".._iconFrame);
	-- local sound = newLayout:findChildByName("lt_sound");
	-- sound:setVisible(false);
	
	-- local name = _G.CTypeCast:findText(newLayout, "lt_name");
	-- local content = _G.CTypeCast:findText(newLayout, "lt_text");
	-- local headIcon = _G.CTypeCast:findImageView(newLayout, "lt_headIcon");
	-- local xiahuaxian_icon = _G.CTypeCast:findImageView(newLayout, "xiahuaxian");
	-- local headBg = _G.CTypeCast:findImageView(newLayout, "lt_headBg");
	-- local typeIconPanel = _G.CTypeCast:findImageView(newLayout, "lt_typeIcon");
	-- local vip = _G.CTypeCast:findText(newLayout, "lt_vip");
	-- local paopao_bg = _G.CTypeCast:findImageView(newLayout, "paopao");

	-- newLayout:setUserString("id", _uuid);

	-- -- \b@\w\w\w\w\w
	-- -- duihua_text = _G.RichText:create(content);
	-- -- duihua_text:setVisible(false);
	

	-- if _type == 1 then
	-- 	name:setVisible(false);
	-- 	vip:setVisible(false);
	-- 	headIcon:setVisible(false);
	-- 	headBg:setVisible(false);
	-- 	xiahuaxian_icon:setVisible(false);
	-- 	paopao_bg:setVisible(false);

	-- 	_content = "#ff002b".._content;
	-- 	duihua_text:setString(_content);
	-- 	--content:setString(_content);
	-- 	typeIconPanel:loadTexture(typeIcon[_type+0],1);
	-- else
	-- 	if _type == 0 then
	-- 		typeIconPanel:loadTexture(typeIcon[_type+0],1);
	-- 	else
	-- 		typeIconPanel:loadTexture(typeIcon[_type+2],1);
	-- 	end
	-- 	name:setVisible(true);
	-- 	vip:setVisible(true);
	-- 	headIcon:setVisible(true);
	-- 	headBg:setVisible(true);
	-- 	xiahuaxian_icon:setVisible(true);
	-- 	paopao_bg:setVisible(true);

	-- 	name:setString(_name);
	-- 	vip:setString("[VIP"..vipLv.."]");
	-- 	duihua_text:setString(_content);
	-- 	--content:setString(_content);
	-- 	headIcon:loadTexture(_icon);
	-- 	headBg:loadTexture(_iconFrame);
	-- 	-- typeIconPanel:loadTexture(typeIcon[_type+1],1);
	-- end

	-- local contentSize = duihua_text:getRealSize();
	-- contentSize.width = contentSize.width * 0.85 + 46; 
	-- contentSize.height = contentSize.height * 0.85 + 4;
	-- if(contentSize.height < 50) then 
	-- 	contentSize.height = 50;
	-- elseif(contentSize.height > 84) then
	-- 	contentSize.height = 84;
	-- end
	
	-- paopao_bg:setSize(contentSize.width, contentSize.height);
	-- _G.print("content size:width:" .. contentSize.width .. "height:" .. contentSize.width);
end

--内容过上限处理删除
function liaotian_deal_contentLimit(_type)
	
	local count = chatList:getItemCount();
	if count > MAXs then
		chatList:removeItem(0);
	end
end

function liaotian_getHyperSaveIndex(_type)
	local index = 0;
	if _type == 0 or _type == 1 then
		index = 0;
	end

	return index;
end


--表情列表
function initFace( ... )
	face_list:removeAllItems();
	--face_list:jumpToTop();
	_G.print("----------faceList show");
	for i = 0, #faceTab  do
		local row = i / 6;
		local col = _G.SuperTools():rem(i, 6);
		local needItem = nil;
		local newItem = nil;
		if col == 0 then
			newItem =  _G.SuperTools():buildArrangeLayout(faceItem,6,-4);  -- -4间隔
			face_list:pushBackCustomItem(newItem);				
			needItem = newItem:getChildByName("0");
		else
			needItem = face_list:getItem(row):getChildByName(""..col);
			needItem:setVisible(true);
		end	
		needItem:setUserString("faceid", faceTab[i]);
		needItem:setUserString("faceCode", _G.faceGifCode[i]);

		_G.print("----------faceId:"..faceTab[i]);

		face_item_img = _G.CTypeCast:findLayout(needItem, "face_img");
		--face_item_img:loadTexture(faceTab[i]);
		local gif = _G.CacheGif:create(_G.faceGifID[i]);
		gif:setAnchorPoint(_G.Vec2(0, 0));
		face_item_img:addChild(gif);
		gif:setPosition(_G.Vec2(0,0));
		local size = face_item_img:getContentSize();
		_G.print("width:" .. size.width .. ";height:" .. size.height);
		gif:setScale(100 / gif:getContentSize().width); 
		--gif:setContentSize(size)
		-- _G.SuperTools():playUiEffectNode(faceTab[i],face_item_img,"liaotian")
	end
end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	--_sender 对应list , _touchSender 对应点中的控件 
	local name = _sender:getName();
	_G.print("----------------touch list View name = "..name);
	if name == "face_list" then 
		selectItem(_curIndex);
		face_onClick( _sender, _curIndex, _touchSender);
	end

end

function selectItem(_row)
	if _row >= face_list:getItemCount() or _row < 0 then
		return;
	end
	local item = face_list:getItem(_row);
	_G.print("face_onTouch row:".._row);
end

function face_onClick( _sender , _curIndex , _touchSender)
	local _curId = face_list:getItem(_curIndex); -- 行
	_G.print("face_onclick".._curIndex);
	local MyIndex =_touchSender:getUserString("MyIndex"); -- 列
	_G.print("MyIndex:"..MyIndex);

	local index = _curIndex*5+MyIndex;
	local needItem = face_list:getItem(_curIndex):getChildByName(MyIndex);
	local itemId = needItem:getUserString("faceid");
	local itemCode = needItem:getUserString("faceCode");

	_G.print("face_ID = "..itemId)
	_G.print("face_Code = "..itemCode)
	local content = chatInputText:getString();
	chatInputText:setString(content..itemCode);
	
	-- biaoqing:setVisible(false);
	faceOpen = 0;
end

function setTableViewCell(_layout, _index)
	_G.print("this is tableViewCell" .. _index);
	local mType = 0;
	local size = _G.ChatManager():getChatInfoSize(mType);
	local info = _G.ChatManager():getChatInfoIndex(mType,_index);

	-- local tempType = info.type + 0;	

	-- _G.print("聊天信息:uuid = ".. info.uuidStr.."name = "..info.name.."content  = "..info.content);

	-- _G.print("ListView length 1 = "..chatList:getItemCount())

	-- _G.print("type :".._type)

	-- local length= chatList:getItemCount()

	--禁言玩家处理
	-- if tempType == 9 then
	-- 	_G.print("stop player = ".. info.uuidStr.." ")--禁言玩家  --gm:removegag:2442136410100000003
	-- 	for i=chatList:getItemCount()-1,0,-1 do
	-- 		if chatList:getItem(i) ~= nil then
	-- 			local layout = chatList:getItem(i)
	-- 			if layout:getUserString("id") ==  info.uuidStr then
	-- 				chatList:removeItem(i)
	-- 			end
	-- 		end	
	-- 	end
	-- 	return
	-- end

	--info.content, info.name, info.uuidStr, info.icon, info.iconFrame, info.soundUrl, info.type, info.vip
	--_G.print("tableViewCell's content:" .. info.content);
	--local newLayout = chatItemLayout:clone();
	local sound = _layout:findChildByName("lt_sound");
	sound:setVisible(false);
	
	local name = _G.CTypeCast:findText(_layout, "lt_name");
	local content = _G.CTypeCast:findText(_layout, "lt_text");
	local headIcon = _G.CTypeCast:findImageView(_layout, "lt_headIcon");
	local xiahuaxian_icon = _G.CTypeCast:findImageView(_layout, "xiahuaxian");
	local headBg = _G.CTypeCast:findImageView(_layout, "lt_headBg");
	local typeIconPanel = _G.CTypeCast:findImageView(_layout, "lt_typeIcon");
	local vip = _G.CTypeCast:findText(_layout, "lt_vip");
	local paopao_bg = _G.CTypeCast:findImageView(_layout, "paopao");
	local contentText = content;
	-- _G.CTypeCast:findRichText(_layout, "lt_text_richText"); 

	_layout:setUserString("id", info.uuidStr);
	_G.print("tableView find widget");

	-- \b@\w\w\w\w\w
	-- local duihua_text = _G.RichText:create(content);
	-- duihua_text:setVisible(false);

	_G.print("info.content:" .. info.content);
	if info.type == 1 then
		name:setVisible(false);
		vip:setVisible(false);
		headIcon:setVisible(false);
		headBg:setVisible(false);
		xiahuaxian_icon:setVisible(false);
		paopao_bg:setVisible(false);

		_G.print("info.content:" .. info.content);
		info.content = "#ff002b" .. info.content;
		
		contentText:setString(info.content);
		--content:setString(info.content);
		typeIconPanel:loadTexture(typeIcon[info.type+0],1);
		_G.print("type 1");
	else
		if info.type == 0 then
			typeIconPanel:loadTexture(typeIcon[info.type+0],1);
			_G.print("type 0");
		else
			typeIconPanel:loadTexture(typeIcon[info.type+2],1);
			_G.print("type not o or 1");
		end
		name:setVisible(true);
		vip:setVisible(true);
		headIcon:setVisible(true);
		headBg:setVisible(true);
		xiahuaxian_icon:setVisible(true);
		paopao_bg:setVisible(true);

		name:setString(info.name);
		vip:setString("[VIP"..info.vip.."]");
		contentText:setString(info.content);

		--content:setString(info.content);
		headIcon:loadTexture(info.icon);
		headBg:loadTexture(info.iconFrame);
		-- typeIconPanel:loadTexture(typeIcon[_type+1],1);
	end

	--local contentSize = contentText:getRealSize();
	--_G.print("content size:width:" .. contentSize.width .. "height:" .. contentSize.width);
	--local contentSize = content:getSize();
	--local width = contentSize.width * 0.85 + 46; 
	--local height = contentSize.height * 0.85 + 4;
	--if(height < 50) then 
	--	height = 50;
	--elseif(height > 84) then
	--	height = 84;
	--end
	
	--paopao_bg:setSize(width, height);
	--_G.print("content size:width:" .. width .. "height:" .. height);
end

function CustomTableViewCell_onTouch(_touchWidget, _index)

end

function ActionTimeLine_onFinished(_animationName, _key)
	_G.IphoneXHandleLeft(leftLayoutTab)
end
