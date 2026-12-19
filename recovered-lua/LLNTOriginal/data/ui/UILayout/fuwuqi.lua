
local statusIconId = {"5058", "5055", "5056", "5057"};

local serverItemLayout = nil;
local zoneItemLayout = nil;
local roleItemLayout = nil;

local RoleListCache = {};
local ZoneListCache = {};
local ZoneListInterval = 10;

local textPanel = nil;
local serverList = nil;
local curZoneName = nil;
local roleList = nil;
local zoneList = nil;
local lastServerArea = nil;
local lastServerPlayerName = nil;
local lastLoginInfoPanel = nil;
local lastServerStatus = nil;

local listType = "";

function init()
	local rootNode = this:getLayout();
	local layer = _G.UIManager():getUIViewByName("Item_fuwuqi_xuanqu"):getLayout():findChildByName("itemLayout");
	serverItemLayout = _G.CTypeCast:cast_Layout(layer);
	
	layer = _G.UIManager():getUIViewByName("Item_fuwuqi_quyu"):getLayout():findChildByName("itemLayout");
	zoneItemLayout = _G.CTypeCast:cast_Layout(layer);
	
	layer = _G.UIManager():getUIViewByName("Item_fuwuqi_zhanghaozhandui"):getLayout():findChildByName("itemLayout");
	roleItemLayout = _G.CTypeCast:cast_Layout(layer);

	textPanel = _G.CTypeCast:findLayout(rootNode, "textPanel");
	textPanel:setVisible(false);

	serverList = _G.CTypeCast:findListView(rootNode, "serverList");

	curZoneName = _G.CTypeCast:findText(rootNode, "curZoneName");
	roleList = _G.CTypeCast:findListView(rootNode, "roleList");
	zoneList = _G.CTypeCast:findListView(rootNode, "zoneList");
	lastServerArea = _G.CTypeCast:findText(rootNode, "lastServerArea");
	lastServerPlayerName = _G.CTypeCast:findText(rootNode, "lastServerPlayerName");
	lastLoginInfoPanel = _G.CTypeCast:findButton(rootNode, "lastLoginInfoPanel");
	lastServerStatus = _G.CTypeCast:findImageView(rootNode, "lastServerStatus");
	server_state1 = _G.CTypeCast:findText(rootNode, "server_state1");
	server_state2 = _G.CTypeCast:findText(rootNode, "server_state2");
	server_state3 = _G.CTypeCast:findText(rootNode, "server_state3");
	server_state4 = _G.CTypeCast:findText(rootNode, "server_state4");
	last_login_txt = _G.CTypeCast:findText(rootNode, "last_login_txt");
	heroText = _G.CTypeCast:findText(rootNode, "heroText");

	server_state1:setString(_G.TextManager():getText("server_state1"))
	server_state2:setString(_G.TextManager():getText("server_state2"))
	server_state3:setString(_G.TextManager():getText("server_state3"))
	server_state4:setString(_G.TextManager():getText("server_state4"))
	last_login_txt:setString(_G.TextManager():getText("last_login"))
	heroText:setString(_G.TextManager():getText("server_close"))
	
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)

	if _ue == _G.UE_SHOW then
		this:show();
		_G.ThirdPlatformManager():sendGameStatus("selectServer");
		initData();
	elseif _ue == _G.UE_HIDE then
		this:close();
	elseif _ue == _G.UE_RECEIVE_BROADCAST then
	
	elseif _ue == _G.UE_UPDATE then
		if _arg0 == "nextInit" then
			nextInit();
		elseif _arg0 == "updateRoleList_true" then
			updateRoleList(true);
		end
	end

end

function onLoadJson(_result, _jsonString)
	
end

function onClick(_sender)
	local name = _sender:getName();
	_G.print("===========onClick name:"..name);
	if name == "btn_test" then
		
	elseif name == "lastLoginInfoPanel" then
		selectLastSer();
	end
end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	local name = _sender:getName();
	if name == "serverList" then
		selectServerId(_lastIndex, _curIndex);
	end
end

function initData()
	_G.UIManager():FireEvent(_G.UE_HIDE, "Login");--关闭登陆界面
	_G.UIManager():FireEvent(_G.UE_HIDE, "main");--关闭main界面

	--初始化服务器列表
	serverList:removeAllItems();
	roleList:removeAllItems();
	zoneList:removeAllChildren();
	
	_G.UIManager():FireEvent1s(_G.UE_UPDATE, "nextInit", this:getName());
	
end

function nextInit()
	--获取最大的服务器zone
	local count = _G.ProtocolManager():getServerCount();
	local maxId = ZoneListInterval;
	local ZoneListLen = 1;
	
	for i = 0, count - 1 do
		local info = _G.ProtocolManager():getServerByIndex(i);
		if maxId < _G.tonumber(info.zoneId) then
			maxId = _G.tonumber(info.zoneId);
		end
	end
	
	ZoneListLen = _G.math.ceil(maxId / ZoneListInterval);
	for i = 0, ZoneListLen do
		local newLayout = serverItemLayout:clone();
		serverList:pushBackCustomItem(newLayout);
		local status = newLayout:findChildByName("selectStatus");
		status:setVisible(false);
		
		local name = _G.CTypeCast:findText(newLayout, "name");
		if i == 0 then
			status:setVisible(true);
			curZoneName:setString(_G.TextManager():getText("server3"));
			name:setString(_G.TextManager():getText("server3"));
			serverList:setLastSelectedIndex(i);
--			updateRoleList(true);
			_G.UIManager():FireEvent1s(_G.UE_UPDATE, "updateRoleList_true", this:getName());
		else
			name:setString((ZoneListInterval * (i - 1) + 1).."-"..(ZoneListInterval * i).._G.TextManager():getText("server2"));
		end
	end
	setLastInfo();
end

function selectServerId(_lastIndex, _curIndex)
	local lastItem = serverList:getItem(_lastIndex);
	if lastItem ~= nil then
		local status = lastItem:findChildByName("selectStatus");
		status:setVisible(false);
	end
	local curItem = serverList:getItem(_curIndex);
	if curItem ~= nil then
		local status = curItem:findChildByName("selectStatus");
		status:setVisible(true);
	end
	
	local name = _G.CTypeCast:findText(curItem, "name");
	
	if _curIndex == 0 then
		--刷新推荐服
		curZoneName:setString(_G.TextManager():getText("server3"));
		updateRoleList(false);
	else
		--刷新一般的服务器
		curZoneName:setString(_G.TextManager():getText(4).." "..name:getString());
		updateZoneList(_curIndex - 1);
	end	
end

function selectZoneId(_sender)
	_G.print("=============selectZoneId   _sender_name:".._sender:getName());
	
	if isEntryGame() == false then return end;
	
	local btn = _G.CTypeCast:findButton(_sender, "btn_entry");
	local index = btn:getUserString("ServerInfoIndex");
	_G.print("=============selectZoneId   index:"..index);
	
	index = _G.tonumber(index);
--	local info = _G.ProtocolManager():getServerByIndex(index);
	local info = nil;
	if listType == "Zone" then
		info = ZoneListCache[index];
	elseif listType == "newZone" then
		info = RoleListCache[index]
	end
	if checkStatus(info) == false then
		return;
	end
	_G.SuperTools():showDamper_Net(true);
	_G.ProtocolManager():selectServer(info.id);
end

function selectZoneId2(_sender)
	_G.print("=============selectZoneId2   _sender_name:".._sender:getName());
	
	if isEntryGame() == false then return end;
	
	local btn = _G.CTypeCast:findButton(_sender, "btn_entry");
	local index = btn:getUserString("ServerInfoIndex");
	_G.print("=============selectZoneId   index:"..index);
	
	index = _G.tonumber(index);
--	local index = _curIndex;-- * 2 + _row;
--	local infoTemp = _G.ProtocolManager():getRoleSimpleInfoByIndex(index);
	local infoTemp = RoleListCache[index];
	
	local info = _G.ProtocolManager():getServerById(infoTemp.serverId);
	if checkStatus(info) == false then
		return;
	end
	_G.SuperTools():showDamper_Net(true);
	_G.ProtocolManager():selectServer(info.id);
end

function checkStatus(_info)
	local unionId = _G.ConfigManager():getUnionId();
	if _G.tonumber(_info.status) == 0 then	--0维护 1流畅 2繁忙 3爆满 4未开放 -1隐藏
		if unionId == -99 then	-- -99开放
			return true;
		end
		_G.MsgBox():addConfirmAgain2("", _G.TextManager():getText("tips_weihu"), "", "");
		return false;
	elseif _G.tonumber(_info.status) == 4 then
		_G.MsgBox():addConfirmAgain2("", _G.TextManager():getText("tips_notopen"), "", "");
		return false;
	end
	return true;
end

function CustomTableViewCell_onTouch2(_touchWidget, _row, _itemLayout, _touchType)
	local col = _touchWidget:getUserString("MyIndex");
	local index = _row * 2 + _G.tonumber(col);
	--touchType   0 begin  1 move  2 end  3 cancel
	if _touchType == 2 then 
		local startX = _touchWidget:getTouchBeganPosition().x;
		local startY = _touchWidget:getTouchBeganPosition().y;
		local endX = _touchWidget:getTouchEndPosition().x;
		local endY = _touchWidget:getTouchEndPosition().y;
		local ret = _G.math.abs(endY - startY);
		if ret < _touchWidget:getSize().height / 10 then 
			_G.print("----------> ret:"..ret);
			if listType == "Zone" then
				selectZoneId(_touchWidget);
			elseif listType == "Role" then 
				selectZoneId2(_touchWidget);
			elseif listType == "newZone" then 
				selectZoneId(_touchWidget);
			end
		end
	end
	
end

function setTableViewCell(_layout, _row)
--	_G.print("---------------->_row:".._row);
	for i = 0, 1 do
		local index = _row * 2 + i;
		local item = _layout:getChildByName(""..i);
		item = _G.CTypeCast:cast_Layout(item);
--		_G.print("-----> listType:"..listType);
		if listType == "Zone" then
			if ZoneParse(index, item) == false then
				item:setVisible(false);
			end
		elseif listType == "Role" then 
			if roleParse(index, item) == false then
				item:setVisible(false);
			end
		elseif listType == "newZone" then 
			if role2Parse(index, item) == false then
				item:setVisible(false);
			end
		end
		
	end
end

function ZoneParse(index, needItem)
	
	if index < 0 or index > #ZoneListCache then
		return false;
	end
	
--	_G.print("------------->ZoneParse:"..index);
	
	needItem:setTag(1);
	needItem:setVisible(true);
	
	local status = _G.CTypeCast:findImageView(needItem, "status");
	local zoneIndex = _G.CTypeCast:findText(needItem, "zoneIndex");
	local zoneName = _G.CTypeCast:findText(needItem, "zoneName");
	local flag = _G.CTypeCast:findImageView(needItem, "flag");
	local btn = _G.CTypeCast:findButton(needItem, "btn_entry");
	
	local info = ZoneListCache[index];
	
	zoneIndex:setString(info.zoneId.._G.TextManager():getText("server2"));
	zoneName:setString(info.name);
	--是否是新服(优先级高),推荐服
	if info.newSev or info.recommond then
		flag:setVisible(true);
		if info.newSev then
			flag:loadTexture("8041");
		else
			flag:loadTexture("8042");
		end
	else
		flag:setVisible(false);
	end
	
	--0维护 1流畅 2繁忙 3爆满 4未开放 -1隐藏
	if _G.tonumber(info.status) >= 0 and _G.tonumber(info.status) <= 3 then
		status:loadTexture(statusIconId[_G.tonumber(info.status) + 1]);
	elseif _G.tonumber(info.status) == 4 then
		status:setVisible(false);
		_G.SuperTools():batchSetColor(needItem, _G.MyColor3B.GRAY);
	end
	btn:setUserString("ServerInfoIndex", ""..index);
	
	return true;
end

function updateZoneList(_index)
	_G.print("=============updateZoneList");
	listType = "Zone";
	ZoneListCache = {};
	local count = 0;
	local size = _G.ProtocolManager():getServerCount();
	for i = 0, size - 1 do
		local info = _G.ProtocolManager():getServerByIndex(i);
		if _G.tonumber(info.status) == -1 then
			--隐藏
		else
			if info.zoneId >=  ZoneListInterval * (_index) + 1 and info.zoneId <= ZoneListInterval * (_index + 1) then
				--先判断上一行右边的item填充内容没
				ZoneListCache[count] = info;
				count = count + 1;
			end
		end
	end
	_G.print("=============updateZoneList   count:"..count);
	zoneList:removeAllChildren();
	zoneList:setVisible(true);
	roleList:setVisible(false);
	tableView = _G.CustomTableView:create(zoneList, _G.math.ceil(count / 2), zoneItemLayout, 2);
	
end

function roleParse(index, needItem)
	
	if index < 0 or index > #RoleListCache then
		return false;
	end

--	_G.print("------------->roleParse:"..index);
	
	needItem:setTag(1);
	needItem:setVisible(true);
	
	local roleIcon = _G.CTypeCast:findImageView(needItem, "roleIcon");
	local roleName = _G.CTypeCast:findText(needItem, "roleName");
	local roleVipLv = _G.CTypeCast:findTextBMFont(needItem, "roleVipLv");
	local roleLv = _G.CTypeCast:findTextBMFont(needItem, "roleLv");
	local zoneId = _G.CTypeCast:findText(needItem, "zoneId");
	local zoneName = _G.CTypeCast:findText(needItem, "zoneName");
	local btn = _G.CTypeCast:findButton(needItem, "btn_entry");
	
	local info = RoleListCache[index];
	
	local tx = _G.tonumber(info.playerIcon);
	if tx < 7000 then
		tx = 7518;
	end
	roleIcon:loadTexture(tx);
	roleName:setString(info.playerName);
	roleVipLv:setString("VIP"..info.playerVIPLv);
	roleLv:setString("LV "..info.playerLv);
	zoneId:setString(info.zoneId.._G.TextManager():getText("server2"));
	zoneName:setString(info.serverName);
	
	btn:setUserString("ServerInfoIndex", ""..index);
	
end

function role2Parse(index, needItem)
	
	if index < 0 or index > #RoleListCache then
		return false;
	end
	
--	_G.print("------------->role2Parse:"..index);
	
	needItem:setTag(1);
	needItem:setVisible(true);
	
	local status = _G.CTypeCast:findImageView(needItem, "status");
	local zoneIndex = _G.CTypeCast:findText(needItem, "zoneIndex");
	local zoneName = _G.CTypeCast:findText(needItem, "zoneName");
	local flag = _G.CTypeCast:findImageView(needItem, "flag");
	local btn = _G.CTypeCast:findButton(needItem, "btn_entry");
	
	local info = RoleListCache[index];
	
	zoneIndex:setString(info.zoneId.._G.TextManager():getText("server2"));
	zoneName:setString(info.name);
	flag:setVisible(info.newSev);
	--0维护 1流畅 2繁忙 3爆满 4未开放 -1隐藏
	if _G.tonumber(info.status) >= 0 and _G.tonumber(info.status) <= 3 then
		status:loadTexture(statusIconId[_G.tonumber(info.status) + 1]);
	elseif _G.tonumber(info.status) == 4 then
		status:setVisible(false);
		_G.SuperTools():batchSetColor(needItem, _G.MyColor3B.GRAY);
	end
	btn:setUserString("ServerInfoIndex", ""..index);
	
end

function updateRoleList(_isInit)
	_G.print("=============updateRoleList");
	local serverCount = _G.ProtocolManager():getServerCount();
	if serverCount <= 0 then
		textPanel:setVisible(true);
		return;
	else
		textPanel:setVisible(false);
	end
	
	local size = _G.ProtocolManager():getRoleSimpleInfoCount();
	local count = 0;
	local layout = nil;
	if size > 0 then
		listType = "Role";
		_G.print("=============updateRoleList role");
		if _isInit == true then	
			RoleListCache = {};
			layout = roleItemLayout;
			for i = 0, size - 1 do
				local info = _G.ProtocolManager():getRoleSimpleInfoByIndex(i);
				RoleListCache[i] = info;
			end
			count = size;
		end
	else
		--否则用来显示新服务器
		listType = "newZone";
		_G.print("=============updateRoleList newZone");
		if _isInit == true then	
			RoleListCache = {};
			layout = zoneItemLayout;
			local size = _G.ProtocolManager():getServerCount();
			for i = 0, size - 1 do
				local info = _G.ProtocolManager():getServerByIndex(i);
				if info.newSev == true then
					--如果是新服
					RoleListCache[count] = info;
					count = count + 1;
				end
			end
		end
	end
	if _isInit == true then	
		roleList:removeAllItems();
		tableView = _G.CustomTableView:create(roleList, _G.math.ceil(count / 2), layout, 2);
	end
	zoneList:setVisible(false);
	roleList:setVisible(true);
end

--设置上一次登录服信息
function setLastInfo()
	local lastId = _G.ProtocolManager():getLastLoginSev();
	_G.print("========lastId:"..lastId);
	if lastId == "" then 
		lastId = "-2";
	end
	local info = _G.ProtocolManager():getServerById(lastId);
	local size = _G.ProtocolManager():getRoleSimpleInfoCount();
	
	--0维护 1流畅 2繁忙 3爆满 4未开放 -1隐藏
	if info.id == -1 or info.id == 4 or size <= 0 then
--		lastLoginInfoPanel:setVisible(false);
		lastServerArea:setString("--".._G.TextManager():getText("server2"));
		lastServerPlayerName:setString("-------------");
		return;
	else
		lastLoginInfoPanel:setVisible(true);
	end
	lastServerArea:setString(info.zoneId.._G.TextManager():getText("server2"));
	local name = _G.ProtocolManager():getLastPlayerName();
	if name == "" then
		name = _G.TextManager():getText("server1");
	end
	lastServerPlayerName:setString(info.name);
	
	if _G.tonumber(info.status) >= 0 and _G.tonumber(info.status) <= 3 then
		lastServerStatus:loadTexture(statusIconId[_G.tonumber(info.status) + 1]);
	end
end

function selectLastSer()
	if isEntryGame() == false then return end;

	local lastId = _G.ProtocolManager():getLastLoginSev();
	_G.print("========lastId:"..lastId);
	if lastId == "" then 
		lastId = "-2";
	end
	local info = _G.ProtocolManager():getServerById(lastId);
	local size = _G.ProtocolManager():getRoleSimpleInfoCount();
	if size <= 0 or checkStatus(info) == false then
		return;
	end
	_G.SuperTools():showDamper_Net(true);
	_G.ProtocolManager():selectServer(lastId);
end

function isEntryGame()
	local status = _G.GameStateManager():getCurrState();
	if status == _G.IGameState.GS_MAIN_UI then
		return false;
	end
	return true;
end

function ActionTimeLine_onFinished(_animationName, _key)
	_G.print("==============_animationName:".._animationName.."   _key:".._key);
--	_G.UIManager():FireEvent1s(_G.UE_UPDATE, "updateRoleList_true", this:getName());
	--做自动登录流程
	_G.ThirdPlatformManager():isAutoEntryGame("autoLogin", this:getName());
end

function autoLogin()
--	local count = _G.ProtocolManager():getServerCount();
--	local info = _G.ProtocolManager():getServerByIndex(0);
--	_G.print("========autoLogin=====id:"..info.id);
	_G.ProtocolManager():selectServer(500);--外网测试服
end