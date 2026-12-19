local mPieceItem = nil;
local piecelist = nil;
local TextField_words = nil;
local mRowItemCount = 3;
local mHeroUseList = {};
local mHeroList = {};	--英雄表信息
local mDefaultHeroList = {};	--默认英雄表信息
local selPieceid = -1
local frienduid = -1
local mCurItem = nil;
local mCurIndex = -1;
local curTableView = nil;
local txtmyfriendnum
local unSendPieceTb = {} --不可赠送碎片

function init()
	local rootNode = this:getLayout();
	local layer = _G.UIManager():getUIViewByName("Item_friendsys_piece"):getLayout():findChildByName("itemLayout");
	mPieceItem = _G.CTypeCast:cast_Layout(layer);

	piecelist = _G.CTypeCast:findListView(rootNode, "piece_list");
	local txttips = _G.CTypeCast:findText(rootNode, "txttips");
	local txtsend = _G.CTypeCast:findText(rootNode, "txt_btn_send");
	TextField_words = _G.CTypeCast:findTextField(rootNode, "TextField_words");
	txtmyfriendnum = _G.CTypeCast:findText(rootNode, "txt_myfriendnum");
	
	txttips:setString(_G.TextManager():getText("shuruX"));
	txtsend:setString(_G.TextManager():getText("shuru2"));

	initHeroList(); --初始化碎片列表
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)
	if _ue == _G.UE_SHOW then
		_G.sendC2SCmd("friend:notdisplay")
		this:show();
		frienduid = _arg0
		txtmyfriendnum:setString(_arg1.."/".._arg2);
	elseif _ue == _G.UE_HIDE then
		this:hide();
	end
end

function onLoadJson(_result, _jsonString)
	if(_jsonString == nil) then
		return;
	end
	_G.print("===send piece json:" .. _jsonString .. "===");
	local content = _G.cjson.decode(_jsonString);
	unSendPieceTb = content.itemids
	tujian_updateInfo();
end

function onClick(_sender)
	local name = _sender:getName();
	if name == "btn_close" then
		clearData()
		this:hide();
	elseif name == "btn_send" then
		if selPieceid == -1 then
			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("shuru3"), "", "", "tanchukuang");
			return;
		end
		_G.sendC2SCmd("friend:sendFragment:"..frienduid..":"..selPieceid..":"..TextField_words:getString());
		clearData()
		this:hide();
	elseif name == "btnhelp" then
		_G.UIManager():FireEvent1s(_G.UE_SHOW,"friendsys_sendpiece","tanchu_zuiqiangwangzhe_guizeshuoming");
	end
end

function tujian_updateInfo()
	mHeroList = {};
	for i = 0, #mDefaultHeroList do
		mHeroList[i] = mDefaultHeroList[i];
	end
	
	--清空角色列表的物品数量数据
	for i = 0, #mHeroList do
		mHeroList[i]["realNum"] = 0;
		mHeroList[i]["realItemProp"] = nil;
	end
	
	_G.BagManager():calculateAllItem(_G.ITEM_TYPE_CONSUME);
	
	--[[
	--不显示服务器发过来碎片
	local size = _G.BagManager():getItemByTypeSize()
	for i = 0, size - 1 do
		local itemSt = _G.BagManager():getItemByIndex(i);--获取背包列表中的物品信息	
		local itemBasic = itemSt.baseData;
		local itemCategory2 = itemBasic.category2;
		if itemCategory2 == 125 then  --英雄碎片
			--if(true) then  --全部/物理/魔法的过滤需要英雄id
			for j = 0, #mHeroList do
				if mHeroList[j]["itemProp"].id == itemBasic.id then
					mHeroList[j]["realNum"] = mHeroList[j]["realNum"] + itemSt.num;
					mHeroList[j]["realItemProp"] = itemSt;
				end
			end

			for i=#mHeroList,1,-1 do
				for k,v in _G.pairs(unSendPieceTb) do
					if mHeroList[i]["itemProp"].id == v.id then
						_G.table.remove(mHeroList, i)
						break;
					end
				end
			end
		end	
	end
	--]]

	--显示服务器发过来碎片
	local size = #unSendPieceTb
	for i = 1, size do
		for j = 0, #mHeroList do
			local itemSt = _G.BagManager():getItem(unSendPieceTb[i].id);
			if itemSt ~= nil and mHeroList[j]["itemProp"].id == unSendPieceTb[i].id then
				mHeroList[j]["realNum"] = mHeroList[j]["realNum"] + itemSt.num;
				mHeroList[j]["realItemProp"] = itemSt;
			end
		end
	end
	
	--排序(按资质,可合成)
	for i = 0, #mHeroList - 1 do
		for j = i + 1, #mHeroList do
			if sortHeroList(mHeroList[i], mHeroList[j]) == true then
				local tempProp = mHeroList[i];
				mHeroList[i] = mHeroList[j];
				mHeroList[j] = tempProp;
			end
		end
	end
	
	mHeroUseList = {};
	local hechengCount = 0;
	local count = 0;
	for i = 0, #mHeroList do
		if mHeroList[i]["realNum"] > 0 then
			mHeroUseList[count] = mHeroList[i];
			count = count + 1;
			if mHeroList[i]["realNum"] >= mHeroList[i]["needNum"] then
				hechengCount = hechengCount + 1;
			end
		end
	end

	piecelist:removeAllItems();

	if #mHeroUseList > 0 or (mHeroUseList[0] ~= nil) then 
		local colNum = _G.math.ceil((#mHeroUseList + 1)/ mRowItemCount); 
		curTableView = _G.CustomTableView:create(piecelist, colNum, mPieceItem, mRowItemCount); 
	end
end

function initHeroList()
	if mHeroListInit == true then return end
	--获取所有可合成的角色信息
	local count = 0;
	local size = _G.ItemTable():getSize();
	_G.print("============initHeroList  size:"..size);
	for i = 0, size - 1 do
		local itemBasic = _G.ItemTable():getItemByIndex(i);
		local itemCategory2 = itemBasic.category2;
		local attribute = itemBasic.attribute;--compose,50@hero,10018,4,1
		if itemCategory2 == 125 then  --英雄碎片
			local t1 = _G.SuperTools():splitString(attribute, ",", 0);
			local t2 = _G.SuperTools():splitString(attribute, ",", 1);
			local t3 = _G.SuperTools():splitString(attribute, ",", 2);
			local t2_1 = _G.SuperTools():splitString(t2, "@", 0);
			local t2_2 = _G.SuperTools():splitString(t2, "@", 1);
			if t1 == "compose" then
				t3 = _G.tonumber(t3);
				local heroProp = _G.HeroTable():getItemById(t3);--getProperty();
				if heroProp ~= nil then
					mDefaultHeroList[count] = {};
					mDefaultHeroList[count]["itemProp"] = itemBasic;
					mDefaultHeroList[count]["heroProp"] = heroProp;
					mDefaultHeroList[count]["needNum"] = _G.tonumber(t2_1);
					mDefaultHeroList[count]["realNum"] = 0;
					mDefaultHeroList[count]["realItemProp"] = nil;
					count = count + 1;
				end
			end
		end
	end
	--排序(按资质)
	for i = 0, #mDefaultHeroList - 1 do
		for j = i + 1, #mDefaultHeroList do
			if mDefaultHeroList[i]["heroProp"].intelligence < mDefaultHeroList[j]["heroProp"].intelligence then
				local tempProp = mDefaultHeroList[i];
				mDefaultHeroList[i] = mDefaultHeroList[j];
				mDefaultHeroList[j] = tempProp;
			elseif mDefaultHeroList[i]["heroProp"].intelligence == mDefaultHeroList[j]["heroProp"].intelligence then
				if mDefaultHeroList[i]["heroProp"].id > mDefaultHeroList[j]["heroProp"].id then
					local tempProp = mDefaultHeroList[i];
					mDefaultHeroList[i] = mDefaultHeroList[j];
					mDefaultHeroList[j] = tempProp;
				end
			end
		end
	end
	
	mHeroListInit = true;
end

function tujian_parseData(_itemData, _item)
	_item:setVisible(true);  --这里记得要加上这个。。
	local heroProp = _itemData["heroProp"];
	local itemProp = _itemData["itemProp"];
	local needNum = _itemData["needNum"];
	local realNum = _itemData["realNum"];
	_item:setUserString("ClickPieceId", itemProp.id)
	local itemBase = _G.ItemTable():getItemById(itemProp.id);--获取物品基础属性
	local photoId = heroProp.photoId;
	local kuangIcon = _G.itemKuangMap[heroProp.defaultStar];
	local bgIcon = _G.itemBackgroundMap[heroProp.defaultStar];
	local name = itemBase.name;
	local txtname = _G.CTypeCast:findText(_item, "txtname");
	local backgroud = _G.CTypeCast:findButton(_item, "backgroud");
	local photo = _G.CTypeCast:findImageView(_item, "photo");
	local txtpiecenum = _G.CTypeCast:findText(_item, "txt_piecenum");
	local clickEff = _G.CTypeCast:findLayout(_item, "clickEff");
	-- _G.print("----id--200----", heroProp.id, itemProp.id)
	clickEff:setVisible(false);
	_G.SuperTools():removeWidgetEffect(clickEff)
	backgroud:setSwallowTouches(false)
	txtname:setString(name);
	backgroud:loadTextureNormal(""..bgIcon);
	backgroud:loadTexturePressed(""..bgIcon);
	photo:loadTexture(itemBase.photoId);
	txtpiecenum:setString(realNum);
	-- jobType:loadTexture(heroProp.jobIcon); 
end


function CustomTableViewCell_onTouch(_touchWidget, _row, _itemLayout)
	local ClickPieceId = _itemLayout:getUserString("ClickPieceId");
	selPieceid = ClickPieceId;
	-- _G.print("---CustomTableViewCell_onTouch--ClickPieceId---",ClickPieceId)
	pieceItem_onClick(_touchWidget, _itemLayout);
end

--单独排序
function sortHeroList(_item1, _item2)
	local canFlag1 = _item1["realNum"] >= _item1["needNum"];
	local canFlag2 = _item2["realNum"] >= _item2["needNum"];
	if canFlag1 == false and canFlag2 == true then
		return true;
	end
	if _item1["heroProp"].intelligence < _item2["heroProp"].intelligence then
		return true;
	end
	return false;
end


function setTableViewCell(_layout, _row)
	--一开始将当前选择设为第一个
	-- if mCurIndex == -1 and _row == 0 then 
	-- 	local item = _layout:getChildByName("0");
	-- 	item = _G.CTypeCast:cast_Layout(item);
	-- 	mCurItem = item;
	-- end

	for i=0, mRowItemCount-1 do
		local index = _row * mRowItemCount + i;
		local item = _layout:getChildByName(""..i);
		item = _G.CTypeCast:cast_Layout(item);
		-- _G.print("---230--index--#mHeroUseList----",index, #mHeroUseList)
		-- _G.print("---pieceid------",mHeroUseList[index]["heroProp"].id);
		if index <= #mHeroUseList then 
			if mHeroUseList[index]["realNum"] > 0 then
				tujian_parseData(mHeroUseList[index], item);  --应该使用所有碎片，不止背包有的
			end
		else
			item:setVisible(false);
		end
	end
end

function pieceItem_onClick(_sender, _touchSender)
	if mCurItem == _touchSender then 
		return;
	end

	if mCurItem ~= nil then 
		local clickEff = _G.CTypeCast:findLayout(mCurItem, "clickEff");
		clickEff:setVisible(false);
		_G.SuperTools():removeWidgetEffect(clickEff)
	end
		
	if _sender ~= nil then 
		local clickEff = _G.CTypeCast:findLayout(_touchSender, "clickEff");
		clickEff:setVisible(true);		
		_G.SuperTools():playUiEffectNode(60067, clickEff);
	end
	mCurItem = _touchSender;
end		

function clearData()
	selPieceid = -1;
	mCurItem = nil;
	piecelist:removeAllItems();
	curTableView = nil;
end

