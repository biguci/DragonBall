local rootNode
local friendlist
local friendItem
local addLayout = {}
local txtfriendlimitnum
local friendLimitNum = 3  --可添加好友上限
local pieceid = -1
local hasAddData = {} --右边已添加的好友信息
local friendListData = {}
local tbheart = {}

function init()
	rootNode = this:getLayout();

	tbheart = {"41407", "41408"} --08是空心

	local layer = _G.UIManager():getUIViewByName("Item_friendsys_suoqupiece"):getLayout():findChildByName("itemLayout");
	friendItem = _G.CTypeCast:cast_Layout(layer);
	friendlist = _G.CTypeCast:findListView(rootNode, "friend_list");
	for i=1,3 do
		addLayout[i] = {}
		addLayout[i].layout = _G.CTypeCast:findLayout(rootNode, "addLayout"..i);
		addLayout[i].addheadkuan = _G.CTypeCast:findImageView(rootNode, "addheadkuan"..i);
		addLayout[i].addheadicon = _G.CTypeCast:findImageView(rootNode, "addheadicon"..i);
		addLayout[i].addname = _G.CTypeCast:findText(rootNode, "addname"..i);
		-- addLayout[i].layout:setVisible(false);
		addLayout[i].addname:setVisible(false);
		addLayout[i].addheadkuan:loadTexture(_G.heroBackgroundMap[1])
		addLayout[i].addheadicon:setVisible(false);
	end
	
	local tips = _G.CTypeCast:findText(rootNode, "tips");
	local txtok = _G.CTypeCast:findText(rootNode, "txtok");
	local txtfriendlimit = _G.CTypeCast:findText(rootNode, "txtfriendlimit");
	local txttitle = _G.CTypeCast:findText(rootNode, "txttitle");
	txtfriendlimitnum = _G.CTypeCast:findText(rootNode, "txtfriendlimitnum");
	txtfriendlimitnum:setVisible(false)

	tips:setString(_G.TextManager():getText("shuru4"));
	txtok:setString(_G.TextManager():getText("queding"));
	txtfriendlimit:setString(_G.TextManager():getText("shuru5"));
	txttitle:setString(_G.TextManager():getText("shuru7"));
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)
	_G.print("----suoqupiece---_arg0, _arg1, _arg2---", _arg0, _arg1, _arg2)
	if _ue == _G.UE_SHOW then
		_G.sendC2SCmd("friend:openDemandUi:".._arg0);
		this:show();
		initTuJian(_arg0, _arg1, _arg2);
	elseif _ue == _G.UE_HIDE then
		this:hide();
	end
end

function onLoadJson(_result, _jsonString)
	if(_jsonString == nil) then
		return;
	end
	_G.print("===suoqu piece json:" .. _jsonString);
	local content = _G.cjson.decode(_jsonString);
	friendListData = content.friendList;
	hasAddData = content.demands;
	freshFriendList();
	freshHasAddInfo();
end

function onClick(_sender)
	local name = _sender:getName();
	--[[
	if _G.SuperTools():hasTag(name, "addbtn") == true then
		local index = _G.SuperTools():getNumByWidgetName(name, "_");
		if #friendListData < 1 then
			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("friends_tips18"), "", "", "tanchukuang");
			return;
		end

		local canadd = false;
		for k,v in _G.pairs(friendListData) do
			if v.askForFragmentState == 0 then
				local hasadd = false;
				canadd = true
				for k2,v2 in _G.pairs(hasAddData) do
					if v2.uid == v.fUuid then
						hasadd = true;
						break;
					end
				end
				if not hasadd then
					_G.table.insert(hasAddData, {uid = v.fUuid, icon = v.icon, kuan = v.iconFrame, name = v.name})
					local clickItem = friendlist:getItem(k-1);
					local btnsuoqu = clickItem:findChildByName("btnsuoqu");
					local btnhasadd = clickItem:findChildByName("btnhasadd");
					btnsuoqu:setVisible(false)
					btnhasadd:setVisible(true)
					freshHasAddInfo();
					break;  --如果要一键添加，就把这个去掉
				end
			end
		end

		if not canadd then
			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("friends_tips17"), "", "", "tanchukuang");
		end

		return;
	end
	--]]
	if name == "btn_close" then
		cleardata();
		this:close();
	elseif name == "btn_ok" then
		if #hasAddData == 0 then
			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("shuru6"), "", "", "tanchukuang");
			return;
		end
		--跟旧的比较，如果有旧的就不发了
		local addInfo = {}
		for k,v in _G.pairs(hasAddData) do
			local isNew = true;
			if isNew then
				_G.table.insert(addInfo, v.uid)
			end
		end
		
		if #addInfo == 1 then
			_G.sendC2SCmd("friend:demandFragment:"..addInfo[1]..":"..pieceid);
		elseif #addInfo == 2 then
			_G.sendC2SCmd("friend:demandFragment:"..addInfo[1].."_"..addInfo[2]..":"..pieceid);
		elseif #addInfo == 3 then
			_G.sendC2SCmd("friend:demandFragment:"..addInfo[1].."_"..addInfo[2].."_"..addInfo[3]..":"..pieceid);
		end
		cleardata()
		this:close();
	end
end

function initTuJian(id, realNum, needNum)
	_G.print("--id, realNum, needNum--", id, realNum, needNum)
	pieceid = _G.tonumber(id);
	local itemBase = _G.ItemTable():getItemById(pieceid);--获取物品基础属性
	local iconbg = _G.CTypeCast:findImageView(rootNode, "iconbg");
	local icon = _G.CTypeCast:findImageView(rootNode, "icon");
	local txtpiecename = _G.CTypeCast:findText(rootNode, "txtpiecename");
	local txtbar = _G.CTypeCast:findText(rootNode, "txtbar");
	local piecetype = _G.CTypeCast:findImageView(rootNode, "piecetype");
	local progressbar = _G.CTypeCast:findLoadingBar(rootNode, "progressbar");

	if itemBase ~= nil then
		local starLv = _G.tonumber(itemBase.startLv);
		setBallNum(starLv)
		local bgIcon = _G.itemBackgroundMap[starLv];
		iconbg:loadTexture(bgIcon)
		icon:loadTexture(itemBase.photoId)
		txtpiecename:setString(""..itemBase.name)
		txtbar:setString(realNum.."/"..needNum)
		piecetype:loadTexture(itemBase.jobIcon)
		progressbar:setPercent((realNum/needNum)*100);
	end
end

function setBallNum(num)
	for i=1,7 do
		local ball = _G.CTypeCast:findImageView(rootNode, "ball"..i);
		if i <= num then
			ball:loadTexture(5005);
		else
			ball:loadTexture(5006);
		end
	end
end

function freshFriendList()
	friendlist:removeAllItems();
	friendlist:jumpToTop();
	for k,v in _G.pairs(friendListData) do
		local newLayout = friendItem:clone();
		friendlist:pushBackCustomItem(newLayout);

		local headkuan = _G.CTypeCast:findImageView(newLayout, "headkuan");
		local head = _G.CTypeCast:findImageView(newLayout, "head");
		local name = _G.CTypeCast:findText(newLayout, "name");
		local heartimg = _G.CTypeCast:findImageView(newLayout, "heartimg");
		local heartnum = _G.CTypeCast:findText(newLayout, "heartnum");
		local btnsuoqu = _G.CTypeCast:findButton(newLayout, "btnsuoqu");
		local btnhasadd = _G.CTypeCast:findButton(newLayout, "btnhasadd");
		local txtsuoqu = _G.CTypeCast:findText(newLayout, "txt_suoqu");
		local txthasadd = _G.CTypeCast:findText(newLayout, "txt_hasadd");
		local bg1 = _G.CTypeCast:findImageView(newLayout, "bg1");
		local bg2 = _G.CTypeCast:findImageView(newLayout, "bg2");

		local mod = _G.math.mod(k, 2)
		bg1:setVisible(mod == 1) 
		bg2:setVisible(mod == 0) 

		btnsuoqu:setUserString("addid", v.fUuid)
		btnsuoqu:setUserString("icon", v.icon)
		btnsuoqu:setUserString("kuan", v.iconFrame)
		btnsuoqu:setUserString("name", v.name)

		btnhasadd:setUserString("addid", v.fUuid)
		btnhasadd:setUserString("icon", v.icon)
		btnhasadd:setUserString("kuan", v.iconFrame)
		btnhasadd:setUserString("name", v.name)

		txtsuoqu:setString(_G.TextManager():getText("shuru8"));
		txthasadd:setString(_G.TextManager():getText("shuru9"));

		headkuan:loadTexture(v.iconFrame)
		head:loadTexture(v.icon)
		name:setString(v.name)
		heartnum:setString(v.goodFeeling)
		heartimg:setVisible(v.friendType == 1);

		if v.askForFragmentState == 0 then
			btnsuoqu:setVisible(true)
			btnhasadd:setVisible(false)
		else
			btnsuoqu:setVisible(false)
			btnhasadd:setVisible(true)
		end
	end
end

--刷新右边已添加的好友信息
function freshHasAddInfo()
	for k,v in _G.pairs(hasAddData) do
		addLayout[k].layout:setVisible(true);
		-- addLayout[k].addbtn:setVisible(false);
		addLayout[k].addheadkuan:loadTexture(v.iconFrame)
		addLayout[k].addheadicon:loadTexture(v.icon)
		addLayout[k].addheadicon:setVisible(true);
		addLayout[k].addname:setString(v.name)
		addLayout[k].addname:setVisible(true);
	end
		
	for i=1,3 do
		if i > #hasAddData then
			-- addLayout[i].layout:setVisible(false);
			-- addLayout[i].addbtn:setVisible(true);
			addLayout[i].addname:setVisible(false);
			addLayout[i].addheadicon:setVisible(false);
			addLayout[i].addheadkuan:loadTexture(_G.heroBackgroundMap[1])
		end
	end
	txtfriendlimitnum:setVisible(true)
	txtfriendlimitnum:setString(#hasAddData.."/"..friendLimitNum)
end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	-- _G.print("--ListView_onTouch---_lastIndex, _curIndex, _touchSender--",_lastIndex, _curIndex, _touchSender:getName())
	local name = _touchSender:getName();
	local _sendername = _sender:getName();
	local clickItem = friendlist:getItem(_curIndex);
	local btnsuoqu = clickItem:findChildByName("btnsuoqu");
	local btnhasadd = clickItem:findChildByName("btnhasadd");
	local addid = _touchSender:getUserString("addid")
	local addicon = _touchSender:getUserString("icon")
	local addkuan = _touchSender:getUserString("kuan")
	local addname = _touchSender:getUserString("name")

	-- _G.print("--192--addid,addicon,addkuan,addname---",addid,addicon,addkuan,addname)
	if name == "btnsuoqu" then
		if #hasAddData >= friendLimitNum then
			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("shuru10"), "", "", "tanchukuang");
			return;
		end
		btnsuoqu:setVisible(false);
		btnhasadd:setVisible(true);
		_G.table.insert(hasAddData, {uid = addid, icon = addicon, kuan = addkuan, name = addname})
		freshHasAddInfo();
	elseif name == "btnhasadd" then
		for k,v in _G.pairs(friendListData) do
			if addid == v.fUuid and v.askForFragmentState == 1 then
				_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("shuru11"), "", "", "tanchukuang");
				return
			end
		end

		btnsuoqu:setVisible(true);
		btnhasadd:setVisible(false);
		for k,v in _G.pairs(hasAddData) do
			if v.uid == addid then
				_G.table.remove(hasAddData,k)
				break;
			end
		end

		freshHasAddInfo();
	end
end

function cleardata()
	hasAddData = {};
end
