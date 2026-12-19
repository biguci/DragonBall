--[[
	装饰物放置
--]]
local rootNode
local eggId
local curPositionId
local curBagId = ""
local curAdorningId = 0

local txtplace
local ornamentList;
local mCurItem = nil;
local Panel_L = nil
local Panel_R = nil
local noItemTipBg = nil

local curTableView = nil;
local ornamentItem

local ballTB = {}
local mAllDataTab = {}

local rowItemCount = 3; -- 列表中每行的item数
local curItemLayout
local mCurIndex = -1

function init()
	rootNode = this:getLayout();

	local layer = _G.UIManager():getUIViewByName("Item_hatch_ornament"):getLayout():findChildByName("itemLayout");
	ornamentItem = _G.CTypeCast:cast_Layout(layer);

	for i=1,7 do
		ballTB[i] = _G.CTypeCast:findImageView(rootNode, "ball_"..i); 
	end

	Panel_L = _G.CTypeCast:findLayout(rootNode, "Panel_L");
	Panel_R = _G.CTypeCast:findLayout(rootNode, "Panel_R");
	noItemTipBg = _G.CTypeCast:findImageView(rootNode, "noItemTipBg");

	ornamentList = _G.CTypeCast:findListView(rootNode, "ornament_list");
	local txttitle = _G.CTypeCast:findText(rootNode, "txttitle");
	local txtsell = _G.CTypeCast:findText(rootNode, "txtsell");
	txtplace = _G.CTypeCast:findText(rootNode, "txtplace");
	local txtbtnsell = _G.CTypeCast:findText(rootNode, "txtbtnsell");
	local txt_capacity = _G.CTypeCast:findText(rootNode, "txt_capacity");
	local noItemTip = _G.CTypeCast:findText(rootNode, "noItemTip");

	txttitle:setString(_G.TextManager():getText("hatch_ornamentplace"))
	txtsell:setString(_G.TextManager():getText("hatch_sell"))
	txtbtnsell:setString(_G.TextManager():getText("beibaochushou"))
	txt_capacity:setString(_G.TextManager():getText("hatch_ornament_capacity"))
	noItemTip:setString(_G.TextManager():getText("hatch_None_OrnamentItem"))
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)
	if _ue == _G.UE_SHOW then
		_G.print("---ornament place  curBagId, eggId, curPositionId----", _arg0, _arg1, _arg2)
		curBagId = _arg0
		eggId = _arg1
		curPositionId = _arg2
		
		ornamentList = _G.CTypeCast:findListView(rootNode, "ornament_list");
		curItemLayout = nil
		curTableView = nil;
		_G.sendC2SCmd("hatch:openAdorningBagUi:"..eggId..":"..curPositionId);
		this:show();
	elseif _ue == _G.UE_HIDE then
		this:hide();
	end
end

function onLoadJson(_result, _jsonString)
	if _jsonString == nil then
		return;
	end
	_G.print("---hatch ornament_place:  ".._jsonString);
	local content = _G.cjson.decode(_jsonString);
	local txt_value = _G.CTypeCast:findText(rootNode, "txt_value");
	txt_value:setString(content.maxCap)
	
	mAllDataTab = {}
	_G.print("--#content.adornings--", #content.adornings)

	--[[
	-1是没有放置
	isUsing是主界面4个蛋位的位置  
	positionId是装饰物那的3个位置
	]]

	local function table_sort_Adornings(a, b) --蛋位序号排序
		local result
		if a.isUsing >= 0 and b.isUsing >= 0 then --a,b已放置
			if a.isUsing == b.isUsing then
				result = a.positionId < b.positionId
			else
				result = a.isUsing < b.isUsing
			end
		elseif a.isUsing < 0 and b.isUsing < 0 then --a,b未放置
			local itemBaseA = _G.ItemTable():getItemById(a.adorningId);
			local itemBaseB = _G.ItemTable():getItemById(b.adorningId);
			local starA, starB = itemBaseA.startLv, itemBaseB.startLv
			result = starA > starB
		else
			result = a.isUsing > b.isUsing
		end
		return result
	end
	_G.table.sort(content.adornings, table_sort_Adornings)

	local hasItem = false
	for k,v in _G.pairs(content.adornings) do
		if v.bagId == curBagId then
			hasItem = true
			break
		end
	end

	_G.print("---hasItem---", hasItem)
	for i=0,#content.adornings - 1 do
		local dataTemp = {}
		dataTemp.index = i;
		dataTemp.selected = false;
		dataTemp.bagId = content.adornings[i+1].bagId
		dataTemp.adorningId = content.adornings[i+1].adorningId
		dataTemp.positionId = content.adornings[i+1].positionId
		dataTemp.isUsing = content.adornings[i+1].isUsing

		if hasItem then
			if dataTemp.bagId == curBagId then
				dataTemp.selected = true;
			end
		else
			if i == 0 then
				dataTemp.selected = true;
			end
		end
		
		_G.table.insert(mAllDataTab, dataTemp)
	end

	initData(mAllDataTab)
end

function initData(data)
	mCurItem = nil
	curAdorningId = -1
	mCurIndex = -1
	Panel_L:setVisible(#data > 0 )
	Panel_R:setVisible(#data > 0 )
	noItemTipBg:setVisible(not Panel_R:isVisible())
	showListData(data)
end

function showListData(data)
	ornamentList:removeAllChildren(); 
	if #data < 1 then return end

	local colNum = _G.math.ceil(#data / rowItemCount); 
	curTableView = _G.CustomTableView:create(ornamentList, colNum, ornamentItem, rowItemCount); 
end

function setTableViewCell(_layout, _row)
	for i = 0, rowItemCount - 1 do
		local index = _row * rowItemCount + i;
		local item = _layout:getChildByName(""..i);
		item = _G.CTypeCast:cast_Layout(item);
		if index < #mAllDataTab then 		
			ornament_parseData(mAllDataTab[index+1], item);
		else
			item:setVisible(false);
		end
	end
end

function ornament_parseData(_itemData, _item)
	_item:setVisible(true);  --这里记得要加上这个。。
	local index = _itemData.index;
	local selected = _itemData.selected;
	local adorningId = _itemData.adorningId
	local bagId = _itemData.bagId
	local isUsing = _itemData.isUsing
	local positionId = _itemData.positionId

	local itembg = _G.CTypeCast:findButton(_item, "itembg");
	local itemkuan = _G.CTypeCast:findImageView(_item, "itemkuan");
	local itemicon = _G.CTypeCast:findImageView(_item, "itemicon");
	local hasPlacePic = _G.CTypeCast:findImageView(_item, "hasPlace");
	local itemnum = _G.CTypeCast:findText(_item, "itemnum");
	local itemname = _G.CTypeCast:findText(_item, "itemname");
	local txtdanpos = _G.CTypeCast:findText(_item, "txtdanpos");
	local selectedKuang = _G.CTypeCast:findImageView(_item, "selectedKuang");
	local danpos_bg = _G.CTypeCast:findImageView(_item, "danpos_bg");
	itemnum:setVisible(false)
	itembg:setSwallowTouches(false);
	selectedKuang:setVisible(selected)
	danpos_bg:setVisible(isUsing ~= -1)  --  -1没有放置
	hasPlacePic:setVisible(danpos_bg:isVisible())
	txtdanpos:setString(_G.TextManager():getText2("hatch_pos", isUsing+1))

	local itemBase = _G.ItemTable():getItemById(adorningId);
	local starLv = itemBase.startLv
	itembg:loadTextureNormal(_G.getPinjieBackground(starLv))
	itembg:loadTexturePressed(_G.getPinjieBackground(starLv))
	itemicon:loadTexture(itemBase.photoId)
	itemkuan:loadTexture(_G.getPinjieColor(starLv))
	itemname:setString(itemBase.name)

	if selected == true then
		mCurItem = _item
		itemOnClicked(index, _item);
	end
end

function onClick(_sender)
	local name = _sender:getName();

	if name == "btn_back" then
		ornamentList:removeAllChildren();
		this:hide();
	elseif name == "btn_place" then
		_G.print("----btn_place  click----")
		_G.print("---eggId---",eggId)
		_G.print("---curPositionId---",curPositionId)
		_G.print("---curBagId---",curBagId)
		_G.sendC2SCmd("hatch:chooseAdorning:"..eggId..":"..curPositionId..":"..curBagId);
		this:hide()
	elseif name == "btn_sell" then
		local hasPlace = false
		for k,v in _G.pairs(mAllDataTab) do
			if curBagId == v.bagId and v.isUsing ~= -1 then
				hasPlace = true
				break
			end
		end
		if hasPlace then
			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("hatch_sellTip2"), "", "", "tanchukuang");
		else
			_G.print("----btn_sell  click----")
			_G.print("---eggId---",eggId)
			_G.print("---curPositionId---",curPositionId)
			_G.print("---curBagId---",curBagId)
			_G.print("---curAdorningId---",curAdorningId)
			_G.UIManager():FireEvent4s(_G.UE_SHOW, eggId, curPositionId, curBagId, curAdorningId, "tanchu_hatch_chushou");
		end
	elseif name == "btn_shop" then
		_G.UIManager():getUIViewByName("zhujiemian_shangdian"):setUserString("SrcUIName", this:getName());
		_G.UIManager():FireEvent3f(_G.UE_SHOW, 14, eggId, curPositionId, "zhujiemian_shangdian");
	end
end

function showItemInfo(itemid)
	itemid = _G.tonumber(itemid)
	if itemid == nil then return end
	local itemBase = _G.ItemTable():getItemById(itemid);
	local starLv = itemBase.startLv
	_G.setBallStar2(ballTB, starLv);

	local ornamentName = _G.CTypeCast:findText(rootNode, "ornamentName");
	local ornament_icon = _G.CTypeCast:findImageView(rootNode, "ornament_icon");
	local ornament_desc = _G.CTypeCast:findText(rootNode, "ornament_desc");
	local txt_proprice = _G.CTypeCast:findText(rootNode, "txt_proprice");

	ornament_icon:loadTexture(itemBase.photoId)
	ornamentName:setString(itemBase.name)
	ornament_desc:setString(itemBase.useRemark)
	txt_proprice:setString(itemBase.outPrice)
end

function CustomTableViewCell_onTouch(_touchWidget, _row, _itemLayout)
	local col = _touchWidget:getUserString("MyIndex"); --名字就是列
	local index = _row * rowItemCount + _G.tonumber(col);
	itemOnClicked(index, _itemLayout);
end


function itemOnClicked(_index, _itemLayout)
	--如果点击物品为空，隐藏左侧界面并返回
	if _index == -1 then 
		return;
	end
	
	local index = _index + 1
	_G.print("287--mLastIndex, index--", mCurIndex, index)
	if mCurIndex == index then 
		return;
	end
	
	curAdorningId = mAllDataTab[index].adorningId;	
	curBagId = mAllDataTab[index].bagId;	

	if mAllDataTab[index].isUsing == -1 then
		txtplace:setString(_G.TextManager():getText("hatch_place"))
	else
		txtplace:setString(_G.TextManager():getText("disboard"))
	end
	
	if mCurIndex ~= -1 and mCurItem ~= nil then 	
		mAllDataTab[mCurIndex].selected = false;
		local selectKuang = _G.CTypeCast:findImageView(mCurItem, "selectedKuang");
		selectKuang:setVisible(false);
	end

	mAllDataTab[index].selected = true;
	local selectKuang = _G.CTypeCast:findImageView(_itemLayout, "selectedKuang");
	_G.print("--290--index  sel true--", index)
	selectKuang:setVisible(true);
	
	mCurIndex = index;
	mCurItem = _itemLayout;
	showItemInfo(curAdorningId)
end