local blacklist
local TextField_input
local findresultImg
local blackMemberItem
local findResultUid
local rootNode
local txtnoblack
local txtblacknum
local inputMessage

function init()
	rootNode = this:getLayout();
	local layer = _G.UIManager():getUIViewByName("Item_friendsys_blackmember"):getLayout():findChildByName("itemLayout");
	blackMemberItem = _G.CTypeCast:cast_Layout(layer);

	blacklist = _G.CTypeCast:findListView(rootNode, "black_list")
	
	TextField_input = _G.CTypeCast:findTextField(rootNode, "TextField_input");
	findresultImg = _G.CTypeCast:findImageView(rootNode, "findresult");
	findresultImg:setVisible(false);
	TextField_input:setString("");

	txtblacknum = _G.CTypeCast:findText(rootNode, "txtblacknum")
	local txtblacktip = _G.CTypeCast:findText(rootNode, "txtblacktip")
	txtnoblack = _G.CTypeCast:findText(rootNode, "txtnoblack")
	txtnoblack:setString(_G.TextManager():getText("friend_tips1"))
	txtblacktip:setString(_G.TextManager():getText("friend_tips2"))
	
	local txt_find = _G.CTypeCast:findText(rootNode, "txt_find")
	local txt_black = _G.CTypeCast:findText(rootNode, "txt_black")
	txt_find:setString(_G.TextManager():getText("haoyouchazhao"));
	txt_black:setString(_G.TextManager():getText("friends_lahei"));
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)
	if _ue == _G.UE_SHOW then
		this:show();
	elseif _ue == _G.UE_HIDE then
		this:hide();
	end
end

function onLoadJson(_result, _jsonString)
	if(_jsonString == nil) then
		return;
	end
	_G.print("--- blacklist  _jsonString: ".._jsonString);
	local data = _G.cjson.decode(_jsonString);
	
	txtblacknum:setString(data.currentBlackNameListNumber.."/"..data.limitedBlackNameListNumber)
	local infotype = data.type  --0表示黑名单列表   1表示带搜索结果的黑名单列表
	if infotype == 0 then
		showBlackList(data)
	elseif infotype == 1 then
		showFindResultInfo(data);
	end
end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	local name = _touchSender:getName();
	local friendid = _touchSender:getUserString("friendid");
	local friendname = _touchSender:getUserString("friendname");
	if name == "btn_remove" then
		_G.UIManager():FireEvent2s(_G.UE_SHOW, friendid, friendname, "tanchu_friendsys_removeblack");
	end
end

function onClick(_sender)
	local name = _sender:getName();
	if name == "btn_find" then
		local message = TextField_input:getString();
		inputMessage = message;
		if _G.string.len(message) < 1 then
			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("friend_tips3"), "", "", "tanchukuang");
		else
			_G.sendC2SCmd("friend:blackSearchRole:"..message);
		end
	elseif name == "btn_black" then
		_G.sendC2SCmd("friend:addBlackNameList:"..findResultUid..":"..1);
		TextField_input:setString("");
	end
end

function showFindResultInfo(data)
	findResultUid = data.uuid;
	findresultImg:setVisible(true);
	TextField_input:setString(inputMessage);

	local name = _G.CTypeCast:findText(rootNode, "findresult_name");
	local lv = _G.CTypeCast:findText(rootNode, "findresult_lv");
	local power = _G.CTypeCast:findText(rootNode, "findresult_power");

	name:setString(data.name);
	lv:setString("LV "..data.lv);
	power:setString(data.gsPoint);
end

function showBlackList(data)
	blacklist:removeAllItems();
	blacklist:jumpToTop();
	findresultImg:setVisible(false);
	txtnoblack:setVisible(#data.BlackNameInfo == 0)

	for k,v in _G.pairs(data.BlackNameInfo) do
		local needItem = nil;
		local row = (k-1) / 3;                                                        -- 行
		local col = _G.SuperTools():rem(k-1, 3);                                      -- 列
		if col == 0 then				
			local newLayout = _G.SuperTools():buildArrangeLayout(blackMemberItem, 3, 6);
			blacklist:pushBackCustomItem(newLayout);
			needItem = newLayout:getChildByName("0");
		else
			needItem = blacklist:getItem(row):getChildByName(""..col);
			needItem:setVisible(true);
		end	

		local headkuan = _G.CTypeCast:findImageView(needItem, "headkuan");
		local headicon = _G.CTypeCast:findImageView(needItem, "headicon");
		local headlv = _G.CTypeCast:findText(needItem, "headlv");
		local headname = _G.CTypeCast:findText(needItem, "headname");
		local headpower = _G.CTypeCast:findText(needItem, "headpower");
		local txt_remove = _G.CTypeCast:findText(needItem, "txt_remove");
		local btn_remove = _G.CTypeCast:findButton(needItem, "btn_remove");

		headkuan:setScale(0.6)
		headkuan:loadTexture(v.iconFrame);
		headicon:loadTexture(v.icon);
		headlv:setString("LV"..v.flv);
		headname:setString(v.name);
		headpower:setString(v.gsPoint);
		txt_remove:setString(_G.TextManager():getText("yichuheimingdang"));
		btn_remove:setUserString("friendid", v.fUuid);
		btn_remove:setUserString("friendname", v.name);
	end
end
