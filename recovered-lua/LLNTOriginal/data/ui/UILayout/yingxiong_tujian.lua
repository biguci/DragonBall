local mTujianItem = nil;
local mSelectedBtnIndex = nil; 
local mBtnSelectedImgId = {};
local mBtnUnSelectedImgId = {};
local mBtnSelectedTextId = {};
local mBtnUnSelectedTextId = {};
local mBtnWidget = {};
local mBtnText = {};
local mRowItemCount = 5;
local mHechengImgId = 8454;
local mShoujiImgId = 8453;
local mDefaultHeroList = {};	--默认英雄表信息
local mHeroList = nil;	--英雄表信息
local mHeroUseList = {};
local mHeroListInit = false;

local rightsecond = nil
local rightLayoutTab = {}
local tbunSendPiece = {} --不可赠送的基因碎片
function init()
	local thisLayout = this:getLayout();
	
	local layer = _G.UIManager():getUIViewByName("Item_yingxiong_tujian"):getLayout():findChildByName("itemLayout");
	mTujianItem = _G.CTypeCast:cast_Layout(layer);

	mBtnSelectedImgId[0] = 10034;
	mBtnSelectedImgId[1] = 10243;
	mBtnSelectedImgId[2] = 10034;

	mBtnUnSelectedImgId[0] = 10242;
	mBtnUnSelectedImgId[1] = 10033;
	mBtnUnSelectedImgId[2] = 10242;

	mBtnSelectedTextId[0] = 8457;
	mBtnSelectedTextId[1] = 8459;
	mBtnSelectedTextId[2] = 8461;

	mBtnUnSelectedTextId[0] = 8456;
	mBtnUnSelectedTextId[1] = 8458;
	mBtnUnSelectedTextId[2] = 8460;

	mBtnWidget[0] = _G.CTypeCast:findButton(thisLayout, "tujian_allBtn");
	mBtnWidget[1] = _G.CTypeCast:findButton(thisLayout, "tujian_phyBtn");
	mBtnWidget[2] = _G.CTypeCast:findButton(thisLayout, "tujian_magBtn");

	mBtnText[0] = _G.CTypeCast:findImageView(thisLayout, "tujian_allBtnText");
	mBtnText[1] = _G.CTypeCast:findImageView(thisLayout, "tujian_phyBtnText");
	mBtnText[2] = _G.CTypeCast:findImageView(thisLayout, "tujian_magBtnText");
	
	tujian_list = _G.CTypeCast:findListView(thisLayout, "tujian_list");
	tujian_shoujiPercent = _G.CTypeCast:findText(thisLayout, "tujian_shoujiPercent");

	tujian_collect_txt = _G.CTypeCast:findText(thisLayout, "tujian_collect_txt");
	tujian_collect_txt:setString(_G.TextManager():getText("tujian_collect"))  
	
	--初始化角色列表数据
	initHeroList();
	rightsecond = _G.CTypeCast:findLayout(thisLayout,"right-second")
	rightLayoutTab[1] = rightsecond
	_G.IphoneXHandleRight(rightLayoutTab)
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)
	if _ue == _G.UE_SHOW then
		_G.sendC2SCmd("friend:notdisplay") --好友基因碎片
		this:show();
		mSelectedBtnIndex = nil;
		tujian_updateInfo(0);
		
		local srcName = this:getUserString("SrcUIName", false);
		_G.print("srcUIName:" .. srcName);
		if(srcUIName ~= "") then
			_G.UIManager():FireEvent(_G.UE_HIDE, srcName);
		else
			_G.UIManager():FireEvent(_G.UE_HIDE, "main");
		end
		
	elseif _ue == _G.UE_HIDE then
		this:close();

	elseif _ue == _G.UE_UPDATE then
		if(this:isShow() == false) then return end;
		if _arg0 == "updateItem" then
			local tempType = mSelectedBtnIndex;
			mSelectedBtnIndex = nil;
			tujian_updateInfo(tempType);
		end
	elseif _ue == _G.UE_REAPOINT_UPDATE then
		if updateRedPoint() == true then
			_G.UIManager():FireEvent2f(_G.UE_REAPOINT_UPDATE, 31, 1, "main");
		else
			_G.UIManager():FireEvent2f(_G.UE_REAPOINT_UPDATE, 31, 0, "main");
		end
	elseif _ue == _G.UE_NOTICE_ALL_SHOW_UI then
		if _arg0 == "ToBeFight" then
--			this:close();
		end
	end							
end

function onLoadJson(_result, _jsonString)
	if(_jsonString == nil) then
		return;
	end
	_G.print("===fuben_tujian json:" .. _jsonString .. "===");
	local content = _G.cjson.decode(_jsonString);
	if content.itemids ~= nil then
		tbunSendPiece = content.itemids;
	else
		this:show();
	end
end

function onClick(_sender)
	local name = _sender:getName();
	if(name == "tujian_back") then
		local srcUIName = this:getUserString("SrcUIName", true);
		if(srcUIName ~= "") then
			_G.UIManager():FireEvent(_G.UE_SHOW, srcUIName);
		else
			_G.UIManager():FireEvent(_G.UE_SHOW, "main");
		end
		mSelectedBtnIndex = nil;
		this:close();
	elseif(name == "tujian_allBtn") then
		tujian_updateInfo(0);
	elseif(name == "tujian_phyBtn") then
		tujian_updateInfo(1)
	elseif(name == "tujian_magBtn") then
		tujian_updateInfo(2)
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
	--[[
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
	--]]

	--排序(按rankId)
	for i = 0, #mDefaultHeroList - 1 do
		for j = i + 1, #mDefaultHeroList do
			if (mDefaultHeroList[i]["heroProp"].defaultStar < mDefaultHeroList[j]["heroProp"].defaultStar or (mDefaultHeroList[i]["heroProp"].defaultStar == mDefaultHeroList[j]["heroProp"].defaultStar and mDefaultHeroList[i]["heroProp"].intelligence < mDefaultHeroList[j]["heroProp"].intelligence)) then
				local tempProp = mDefaultHeroList[i];
				mDefaultHeroList[i] = mDefaultHeroList[j];
				mDefaultHeroList[j] = tempProp;
			elseif (mDefaultHeroList[i]["heroProp"].defaultStar == mDefaultHeroList[j]["heroProp"].defaultStar and mDefaultHeroList[i]["heroProp"].intelligence == mDefaultHeroList[j]["heroProp"].intelligence) then
				if mDefaultHeroList[i]["heroProp"].id > mDefaultHeroList[j]["heroProp"].id then
					local tempProp = mDefaultHeroList[i];
					mDefaultHeroList[i] = mDefaultHeroList[j];
					mDefaultHeroList[j] = tempProp;
				end
			end
		end
	end
	
	_G.print("============initHeroList end");
	mHeroListInit = true;
end

function tujian_updateInfo(_btnIndex)
	if(mSelectedBtnIndex == _btnIndex) then return end
	mSelectedBtnIndex = _btnIndex;

	for i = 0, 2 do
		if(i == mSelectedBtnIndex) then
			mBtnWidget[i]:loadTextureNormal(mBtnSelectedImgId[i]);
			mBtnWidget[i]:restoreLastContentSize();
			mBtnText[i]:loadTexture(mBtnSelectedTextId[i]);
		else
			mBtnWidget[i]:loadTextureNormal(mBtnUnSelectedImgId[i]);
			mBtnWidget[i]:restoreLastContentSize();
			mBtnText[i]:loadTexture(mBtnUnSelectedTextId[i]);
		end
	end
	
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
	local size = _G.BagManager():getItemByTypeSize()
	_G.print("size:" .. size);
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
		--区分 全部/物攻/魔攻
		if mSelectedBtnIndex == 0 then		--全部
			mHeroUseList[count] = mHeroList[i];
			count = count + 1;
			if mHeroList[i]["realNum"] >= mHeroList[i]["needNum"] then
				hechengCount = hechengCount + 1;
			end
		elseif mSelectedBtnIndex == 1 then	--物攻
			if mHeroList[i]["heroProp"].jobIcon == 5299 then
				mHeroUseList[count] = mHeroList[i];
				count = count + 1;
				if mHeroList[i]["realNum"] >= mHeroList[i]["needNum"] then
					hechengCount = hechengCount + 1;
				end
			end
		elseif mSelectedBtnIndex == 2 then	--魔攻
			if mHeroList[i]["heroProp"].jobIcon == 5300 then
				mHeroUseList[count] = mHeroList[i];
				count = count + 1;
				if mHeroList[i]["realNum"] >= mHeroList[i]["needNum"] then
					hechengCount = hechengCount + 1;
				end
			end
		end
	end
	
	tujian_list:removeAllChildren();
	if #mHeroUseList > 0 then 
		local colNum = _G.math.ceil((#mHeroUseList + 1)/ mRowItemCount); 
		curTableView = _G.CustomTableView:create(tujian_list, colNum, mTujianItem, mRowItemCount); 
	end
	
--	tujian_shoujiPercent:setString(hechengCount .. "/" .. (#mHeroUseList + 1));
	tujian_shoujiPercent:setString((#mHeroUseList + 1));
	
end

--单独排序
function sortHeroList(_item1, _item2)
	local canFlag1 = _item1["realNum"] >= _item1["needNum"];
	local canFlag2 = _item2["realNum"] >= _item2["needNum"];
	if canFlag1 == false and canFlag2 == true then
		return true;
	end
	if (_item1["heroProp"].defaultStar < _item2["heroProp"].defaultStar or (_item1["heroProp"].defaultStar == _item2["heroProp"].defaultStar and _item1["heroProp"].intelligence < _item2["heroProp"].intelligence)) then
		return true;
	end
	return false;
end

function setTableViewCell(_layout, _row)
--	_G.print("row = ".._row);
--	_G.print("layout name = ".._layout:getName());
	
	for i=0, mRowItemCount-1 do
		local index = _row * mRowItemCount + i;
		local item = _layout:getChildByName(""..i);
		item = _G.CTypeCast:cast_Layout(item);
		
		if index <= #mHeroUseList then 	
			item:setUserString("Index", index);
			tujian_parseData(mHeroUseList[index], item);  --应该使用所有碎片，不止背包有的
		else
			item:setVisible(false);
		end
	end
end

function tujian_parseData(_itemData, _item)
--[[
	local index = _itemData.index;
	local bagId = _itemData.bagId;

	local itemSt = _G.BagManager():getItemByBagId(bagId);--获取背包列表中的物品信息		
	local itemId = itemSt.id;
	local itemBase = itemSt.baseData;--获取物品基础属性
	local num = itemSt.num;	
	local itemType = itemBase.type;
	local photoId = itemBase.photoId;
	local starLv = itemBase.startLv;
	local kuangIcon = _G.getPinjieColor(starLv);
	local bgIcon = _G.getPinjieBackground(starLv);
	local name = itemBase.name;
--]]

	local heroProp = _itemData["heroProp"];
	local itemProp = _itemData["itemProp"];
	local needNum = _itemData["needNum"];
	local realNum = _itemData["realNum"];
	
	local photoId = heroProp.photoId;
	local kuangIcon = _G.itemKuangMap[heroProp.defaultStar];
	local bgIcon = _G.itemBackgroundMap[heroProp.defaultStar];
	local name = heroProp.name;
	
	local photoImage = _G.CTypeCast:findImageView(_item, "tujian_icon");
	local numText = _G.CTypeCast:findText(_item, "tujian_shoujiText");
	local iconBtn = _G.CTypeCast:findButton(_item, "btn_item_entry");
	local kuangImage = _G.CTypeCast:findImageView(_item, "tujian_kuang");
	local bgImage = _G.CTypeCast:findImageView(_item, "tujian_bg");
	local nameText = _G.CTypeCast:findText(_item, "tujian_name");
	local shoujiBar = _G.CTypeCast:findLoadingBar(_item, "tujian_shoujiBar");
	local btnImg = _G.CTypeCast:findImageView(_item, "tujian_btnText");
	local jobType = _G.CTypeCast:findImageView(_item, "tujian_type");
	local barBg = _G.CTypeCast:findImageView(_item, "tujian_shoujiBarBg");
	local btntujian = _G.CTypeCast:findButton(_item, "tujian_btn");
	local detail_btn = _G.CTypeCast:findButton(_item, "detail_btn");

	detail_btn:setSwallowTouches(false);
	btntujian:setSwallowTouches(false);
	iconBtn:setSwallowTouches(false);
	
	detail_btn:setScale(0.7)
	btntujian:setScale(0.7)

	local ballList = {};
	for i = 0, 6 do
		ballList[i] = _G.CTypeCast:findImageView(_item, "ball"..(i + 1));
	end
	setBallNum(ballList, heroProp.defaultStar);
	
	photoImage:loadTexture(photoId);	
	kuangImage:loadTexture(kuangIcon);
	bgImage:loadTexture(bgIcon);
	numText:setString(realNum .. "/" .. needNum);
	nameText:setString(name);
	jobType:loadTexture(heroProp.jobIcon);
	
	if realNum >= needNum then 
		--满足合成条件
		shoujiBar:setPercent(100);
		shoujiBar:loadTexture(5500);
		local color = _G.SuperTools():createColor4B("0B5C0B");
		numText:setTextColor(color);
		btnImg:loadTexture(mHechengImgId);
	else
		--不满足条件
		shoujiBar:setPercent(realNum / needNum * 100);
		shoujiBar:loadTexture(5501);
		local color = _G.SuperTools():createColor4B("FF0000");
		numText:setTextColor(color);
		btnImg:loadTexture(mShoujiImgId);
	end

	if heroProp.defaultStar == 3 or heroProp.defaultStar == 4 then
		barBg:setVisible(false);
	else
		barBg:setVisible(true);
	end
	
	_item:setVisible(true);
end

function CustomTableViewCell_onTouch(_touchWidget, _row, _itemLayout)
	local indexStr = _itemLayout:getUserString("Index");
	indexStr = _G.tonumber(indexStr);
	_G.print("-----------> indexStr:"..indexStr);
	
	local name = _touchWidget:getName();
	_G.print("-----------> name:"..name);
	if name == "btn_item_entry" then
		--查看角色信息
		_G.UIManager():getUIViewByName("yingxiong_xiangqing2"):setUserString("notShowProp", "false");
		_G.UIManager():FireEvent1s3f(_G.UE_SHOW, "templateHero", mHeroUseList[indexStr]["heroProp"].id, mHeroUseList[indexStr]["heroProp"].defaultStar, 0, "yingxiong_xiangqing2");
	elseif name == "detail_btn" then  --后代详情
		local heroProp = mHeroUseList[indexStr]["heroProp"];
		_G.print("--heroProp.id--", heroProp.id)
		_G.UIManager():FireEvent1f(_G.UE_SHOW, heroProp.id, "hatch_posterity_detail");
	elseif name == "tujian_btn" then
		--判断收集/合成
		if _G.tonumber(mHeroUseList[indexStr]["realNum"]) >= _G.tonumber(mHeroUseList[indexStr]["needNum"]) then
			--合成
			local bagId = mHeroUseList[indexStr]["realItemProp"].bagId;
			local useNum = mHeroUseList[indexStr]["needNum"];
			useNum = 1;
			local msg = "item:use:"..bagId..":"..useNum..":-1";
			_G.sendC2SCmd(msg);
			_G.print("--- cmd:"..msg);
		else
			--收集
			--碎片id
			local itemId = mHeroUseList[indexStr]["itemProp"].id;
			
			local heroProp = mHeroUseList[indexStr]["heroProp"];
			_G.print("-----447-----",heroProp.id, mHeroUseList[indexStr].realNum, mHeroUseList[indexStr].needNum, itemId)
			local isShowFriendBtn = 1
			for k,v in _G.pairs(tbunSendPiece) do
				if v.id == itemId then
					isShowFriendBtn = 0
					break;
				end
			end
			_G.UIManager():FireEvent4s1f(_G.UE_SHOW, heroProp.id, mHeroUseList[indexStr].realNum, mHeroUseList[indexStr].needNum, itemId, isShowFriendBtn, "tanchu_tujian_huodetujing");
		end
	end
	
--	_G.UIManager():FireEvent2s(_G.UE_SHOW, mItemList[index].heroId, mItemList[index].star, "tanchu_tips");
end

--设置龙珠数量
function setBallNum(_list, _num)
	for i = 0, #_list do
		if i < _num then
			_list[i]:loadTexture(5005);
		else
			_list[i]:loadTexture(5006);
		end
	end
end

--刷新红点
function updateRedPoint()
	_G.print("------> tujian updateRedPoint");
	initHeroList();
	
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
	local size = _G.BagManager():getItemByTypeSize()
	_G.print("size:" .. size);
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
		end	
	end
	
	local hechengCount = 0;
	for i = 0, #mHeroList do
		if mHeroList[i]["realNum"] >= mHeroList[i]["needNum"] then
			hechengCount = hechengCount + 1;
		end
	end
	
	_G.print("------------------->  hechengCount:"..hechengCount);
	if hechengCount > 0 then
		return true;
	end
	return false;
end