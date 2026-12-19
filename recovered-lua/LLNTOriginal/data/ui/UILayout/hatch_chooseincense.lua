--[[
	选择熏香
--]]
local txt_incenseNum
local rowItemCount = 3
local minIncenseNums, maxIncenseNums
local incenseList = nil
local incenseItemLayout = nil
local curChooseIncenseId, curChooseIncenseNums
local eggPos = -1
local mAllDataTab = {}
local lastClick
local fatherId, motherId, inscenseId = 0, 0, 0
local maxStar = 0
local mCurIndex = -1
local mCurItem = nil
local curSelctItemId = -1
local parentNum = 0
local txtbtnok
local curClickState = 1  --当前确定按钮state: 0卸下,1穿戴，2替换

function init()
	local rootNode = this:getLayout();
	local layer = _G.UIManager():getUIViewByName("Item_hatch_incense"):getLayout():findChildByName("itemLayout");
	incenseItemLayout = _G.CTypeCast:cast_Layout(layer);

	incenseList = _G.CTypeCast:findListView(rootNode, "incense_list"); 
	
	local title = _G.CTypeCast:findText(rootNode, "title"); 
	local txt_tip = _G.CTypeCast:findText(rootNode, "txt_tip"); 
	txt_tip = _G.RichText:create(txt_tip,true);
	txtbtnok = _G.CTypeCast:findText(rootNode, "txtbtnok"); 
	txt_incenseNum = _G.CTypeCast:findText(rootNode, "txt_incenseNum"); 
	local txt_min = _G.CTypeCast:findText(rootNode, "txt_min"); 
	local txt_max = _G.CTypeCast:findText(rootNode, "txt_max"); 
	local txtbtndown = _G.CTypeCast:findText(rootNode, "txtbtndown"); 

	title:setString(_G.TextManager():getText("hatch_aromatic_title"))
	txt_tip:setString(_G.TextManager():getText2("hatch_aromatic_tip", 5))
	txt_min:setString(_G.TextManager():getText("hatch_min"))
	txt_max:setString(_G.TextManager():getText("hatch_max"))
	txtbtndown:setString(_G.TextManager():getText("disboard"))
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2, _arg3)
	if _ue == _G.UE_SHOW then
		lastClick = -1
		minIncenseNums, maxIncenseNums = 1, 5
		fatherId, motherId, inscenseId = _arg1, _arg2, _arg3
		_G.print("--chooseincense--_fatherId, motherId, inscenseId------",_arg1, _arg2, _arg3)
		local fatherData
		local motherData
		local fatherStar, motherStar = 0, 0
		parentNum = 0

		if fatherId > 0 then
			fatherData = _G.HeroTable():getItemById(fatherId);
			fatherStar = fatherData.defaultStar;
			parentNum = parentNum + 1
		end
		if motherId > 0 then
			motherData = _G.HeroTable():getItemById(motherId);
			motherStar = motherData.defaultStar;
			parentNum = parentNum + 1
		end

		if fatherStar >= motherStar then
			maxStar = fatherStar
		else
			maxStar = motherStar
		end
		
		if _arg3 > 0 then
			curSelctItemId, curChooseIncenseNums = _arg3, 1
			txt_incenseNum:setString(curChooseIncenseNums)
		else
			curSelctItemId, curChooseIncenseNums = -1, -1
			txt_incenseNum:setString("0")
		end
		
		eggPos = _arg0
		_G.sendC2SCmd("hatch:openIncenseUi:"..eggPos);
		this:show();
	elseif _ue == _G.UE_HIDE then
		this:hide();
	end

end

function onLoadJson(_result, _jsonString)
	if _jsonString == nil then
        return;
    end
	_G.print("chooseincense:  ".._jsonString)
	local content = _G.cjson.decode(_jsonString);
	initData(content)
end

function initData(data)
	mCurItem = nil
	mCurIndex = -1
	mAllDataTab = {}
	incenseList:removeAllChildren(); 

	if #data.props < 1 then return end
	local hasMaxStar = false
	for i=0,#data.props - 1 do
		local dataTemp = {}
		dataTemp.index = i;
		dataTemp.selected = false;
		dataTemp.propId = data.props[i+1].propId
		dataTemp.propNum = data.props[i+1].propNum
		dataTemp.isUsing = data.props[i+1].isUsing

		if i == 0 and inscenseId == 0 then
			--默认选中第1个
			dataTemp.selected = true
		end

		local itemBase = _G.ItemTable():getItemById(data.props[i+1].propId);
		local star = itemBase.startLv;
		_G.print("-parentNum--inscenseId--", parentNum, inscenseId)
		if parentNum < 2 then
			if inscenseId == dataTemp.propId then 
				dataTemp.selected = true
			end
		else
			if inscenseId == dataTemp.propId then 
				dataTemp.selected = true
			elseif inscenseId == 0 and maxStar == star and hasMaxStar == false then
				--默认选中最高星级item
				dataTemp.selected = true
				hasMaxStar = true
			end
		end
		_G.table.insert(mAllDataTab, dataTemp)
	end

	if curSelctItemId ~= -1 then
		curClickState = 0
		txtbtnok:setString(_G.TextManager():getText("disboard"))
	else
		curClickState = 2
		txtbtnok:setString(_G.TextManager():getText("queding"))
	end

	local colNum = _G.math.ceil(#mAllDataTab / rowItemCount); 
	local curTableView = _G.CustomTableView:create(incenseList, colNum, incenseItemLayout, rowItemCount); 
end

function setTableViewCell(_layout, _row)
	for i=0, rowItemCount-1 do
		local index = _row * rowItemCount + i;
		local item = _layout:getChildByName(""..i);
		item = _G.CTypeCast:cast_Layout(item);
		
		if index < #mAllDataTab then 
			incense_parseData(mAllDataTab[index + 1], item); 
		else
			item:setVisible(false);
		end
	end
end

function incense_parseData(_itemData, _item)
	_item:setVisible(true);  --这里记得要加上这个。。
	local index = _itemData.index;
	local selected = _itemData.selected;
	local propId = _itemData.propId
	local propNum = _itemData.propNum
	local isUsing = _itemData.isUsing

	local itemBase = _G.ItemTable():getItemById(_itemData.propId);
	local starLv = itemBase.startLv

	local itembg = _G.CTypeCast:findButton(_item, "itembg");
	local itemicon = _G.CTypeCast:findImageView(_item, "itemicon");
	local itemkuan = _G.CTypeCast:findImageView(_item, "itemkuan");
	local itemsel = _G.CTypeCast:findImageView(_item, "itemsel");
	local itemname = _G.CTypeCast:findText(_item, "itemname");
	local itemnum = _G.CTypeCast:findText(_item, "itemnum");
	itembg:setUserString("itemId", propId)
	itemsel:setVisible(false);
	if selected == true then
		mCurItem = _item
		curSelctItemId = propId
		itemsel:setVisible(true);
		itemOnClicked(index, _item);
	end
	
	itembg:loadTextureNormal(_G.getPinjieBackground(starLv))
	itembg:loadTexturePressed(_G.getPinjieBackground(starLv))
	itemkuan:loadTexture(_G.getPinjieColor(starLv))
	itemicon:loadTexture(itemBase.photoId)
	itemname:setString(itemBase.name)
	itemnum:setString("x".._itemData.propNum)
end

function onClick(_sender)
	local name = _sender:getName();
	if name == "reduce_btn" or name == "reduce_btn2" or name == "add_btn" or name == "add_btn2" then
		if curSelctItemId == -1 then
			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("hatch_nochoose_xunxiang"), "", "", "tanchukuang");
			return
		end
	end

	if name == "close_Btn" then
		this:hide()
	elseif name == "btn_down" then
		if curSelctItemId == -1 then
			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("hatch_nochoose_xunxiang"), "", "", "tanchukuang");
			return
		end

		if inscenseId < 1 then
			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("hatch_noputinscense"), "", "", "tanchukuang");
			return
		end
		_G.sendC2SCmd("hatch:dischargeIncense:"..eggPos..":"..curSelctItemId);
		this:hide()
	elseif name == "btn_ok" then
		--[[
		if curSelctItemId == -1 then
			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("hatch_nochoose_xunxiang"), "", "", "tanchukuang");
			return
		end

		-- if fatherId == 0 or motherId == 0 then
		-- 	_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("hatch_nochoosehero"), "", "", "tanchukuang");
		-- 	return
		-- end
		if fatherId > 0 and motherId > 0 then
			local fatherData = _G.HeroTable():getItemById(fatherId);
			local motherData = _G.HeroTable():getItemById(motherId);
			local fatherStar = fatherData.defaultStar;
			local motherStar = motherData.defaultStar;
			local itemBase = _G.ItemTable():getItemById(curSelctItemId);
			local incenseStar = itemBase.startLv;
			if incenseStar < fatherStar and incenseStar < motherStar then
				_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("hatch_lessstar"), "", "", "tanchukuang");
				return
			end
		end 
		_G.sendC2SCmd("hatch:chooseIncense:"..eggPos..":"..curSelctItemId..":"..curChooseIncenseNums);
		this:hide()
		--]]
		-------------------------------
		_G.print("---curClickState, curSelctItemId------", curClickState, curSelctItemId)
		if curClickState == 0 then
			--卸下
			if curSelctItemId == -1 then
				_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("hatch_nochoose_xunxiang"), "", "", "tanchukuang");
				return
			end

			if inscenseId < 1 then
				_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("hatch_noputinscense"), "", "", "tanchukuang");
				return
			end
			_G.print("--1--sendC2SCmd--------","hatch:dischargeIncense:"..eggPos..":"..curSelctItemId)
			_G.sendC2SCmd("hatch:dischargeIncense:"..eggPos..":"..curSelctItemId);
		else
			if curSelctItemId == -1 then
				_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("hatch_nochoose_xunxiang"), "", "", "tanchukuang");
				return
			end

			if fatherId > 0 and motherId > 0 then
				local fatherData = _G.HeroTable():getItemById(fatherId);
				local motherData = _G.HeroTable():getItemById(motherId);
				local fatherStar = fatherData.defaultStar;
				local motherStar = motherData.defaultStar;
				local itemBase = _G.ItemTable():getItemById(curSelctItemId);
				local incenseStar = itemBase.startLv;
				if incenseStar < fatherStar and incenseStar < motherStar then
					_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("hatch_lessstar"), "", "", "tanchukuang");
					return
				end
			end 
			_G.print("--2--sendC2SCmd--------","hatch:chooseIncense:"..eggPos..":"..curSelctItemId..":"..curChooseIncenseNums)
			_G.sendC2SCmd("hatch:chooseIncense:"..eggPos..":"..curSelctItemId..":"..curChooseIncenseNums);
		end
		this:hide()
	elseif name == "reduce_btn" then
		curChooseIncenseNums = curChooseIncenseNums - 1
		if curChooseIncenseNums < minIncenseNums then
			curChooseIncenseNums = minIncenseNums
		end
	elseif name == "reduce_btn2" then
		curChooseIncenseNums = curChooseIncenseNums - 5
		if curChooseIncenseNums <= minIncenseNums then
			curChooseIncenseNums = minIncenseNums
		end
	elseif name == "add_btn" then  --+1
		local maxHaveNum = getMaxHaveIncense()
		curChooseIncenseNums = curChooseIncenseNums + 1
		if curChooseIncenseNums > maxIncenseNums then
			curChooseIncenseNums = maxIncenseNums
		elseif curChooseIncenseNums > maxHaveNum then
			curChooseIncenseNums = maxHaveNum
		end
	elseif name == "add_btn2" then  --+5
		local maxHaveNum = getMaxHaveIncense()
		if maxHaveNum > maxIncenseNums then
			curChooseIncenseNums = maxIncenseNums
		else
			curChooseIncenseNums = maxHaveNum
		end
	end

	if name == "reduce_btn" or name == "reduce_btn2" or name == "add_btn" or name == "add_btn2" then
		txt_incenseNum:setString(curChooseIncenseNums)
	end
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
	
	if curClickState ~= 2 and curSelctItemId ~= mAllDataTab[index].propId then
		curClickState = 2
		txtbtnok:setString(_G.TextManager():getText("yingxiong_xiangqingtxtreplace"))
	end
	----------------------
	curSelctItemId = mAllDataTab[index].propId;	
	if curSelctItemId == inscenseId then 
		curClickState = 0
		txtbtnok:setString(_G.TextManager():getText("disboard"))
	elseif inscenseId ~= 0 and curSelctItemId ~= inscenseId then
		curClickState = 2
		txtbtnok:setString(_G.TextManager():getText("yingxiong_xiangqingtxtreplace"))
	else
		curClickState = 1
		txtbtnok:setString(_G.TextManager():getText("queding"))
	end

	if mCurIndex ~= -1 and mCurItem ~= nil then 	
		mAllDataTab[mCurIndex].selected = false;
		local selectKuang = _G.CTypeCast:findImageView(mCurItem, "itemsel");
		selectKuang:setVisible(false);
	end

	mAllDataTab[index].selected = true;
	local selectKuang = _G.CTypeCast:findImageView(_itemLayout, "itemsel");
	selectKuang:setVisible(true);
	
	mCurIndex = index;
	mCurItem = _itemLayout;
	curChooseIncenseNums = 1
	txt_incenseNum:setString(curChooseIncenseNums)
end

function getMaxHaveIncense()
	local maxNum = -1
	for k,v in _G.pairs(mAllDataTab) do
		if v.propId == curSelctItemId then
			maxNum = v.propNum
		end
	end
	return maxNum
end
