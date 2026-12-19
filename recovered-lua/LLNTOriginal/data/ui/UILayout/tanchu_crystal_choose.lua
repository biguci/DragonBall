local crystalList = nil
local operationBtn = nil
local btn_back = nil
local itemLayout = nil
local rowItemCount = 4
local curTableView = nil
local mAllDataTab = {}
local operationBtnTxt = nil
local curSelIndex = 0  --进来默认选择第一个
local curItemLayout = nil  --
local mCurType = 1 --当前类型  1精灵装备  2 聚灵 3灌注
local mMainSelHeroID = "" --纯晶装备的精灵Id
local mMainEquiqIndex = "" --纯晶装备的位置
local mOperationType = 1 -- 1 装备 2 卸下
local mJuling_sel_bagId = "" --当前选择的要聚灵的纯晶背包id 跳转时传过来的
local mGuanzhu_sel_bagId = "" --当前选择的要灌注的纯晶背包id 跳转时传过来的

function init()
	local thisLayout = this:getLayout();
	crystalList = _G.CTypeCast:findListView(thisLayout, "crystalList");
	btn_back = _G.CTypeCast:findButton(thisLayout, "btn_back");
	operationBtn = _G.CTypeCast:findButton(thisLayout, "operationBtn");
	
	local layer = _G.UIManager():getUIViewByName("Item_crystal_xuanze"):getLayout():findChildByName("itemLayout");
	itemLayout = _G.CTypeCast:cast_Layout(layer);
	
	local txtTitle = _G.CTypeCast:findText(thisLayout, "txtTitle");
	operationBtnTxt = _G.CTypeCast:findText(thisLayout, "operationBtnTxt");
	txtTitle:setString(_G.TextManager():getText("crystal_tanchu_choose_title"));
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)

	if _ue == _G.UE_SHOW then
		if _arg0 == "crystal_equip" then
			mCurType = 1
			mMainEquiqIndex = _arg1
			mMainSelHeroID = _arg2
		elseif _arg0 == "crystal_juling" then
			mCurType = 2
			mJuling_sel_bagId = _arg1
		elseif _arg0 == "crystal_guanzhu" then
			mGuanzhu_sel_bagId = _arg1
			mCurType = 3
		end
		this:show();
		initData();
	elseif _ue == _G.UE_HIDE then
		closeUI();
	elseif _ue == _G.UE_UPDATE then   --

	elseif _ue == _G.UE_RECEIVE_BROADCAST then
		
	end

end

function initData()
	curSelIndex = -1
	operationBtn:setVisible(false)
	
	_G.BagManager():calculateAllItem(_G.ITEM_TYPE_CRYSTAL);
	local size = _G.BagManager():getItemByTypeSize()
	local bagSize = _G.BagManager():getBagSize();
	
	mAllDataTab = {};
	local tmpIndex = 1;	
	local allConsumeTmpTab = {}; -- 临时容器

	for i=0,size-1 do
		local itemSt = _G.BagManager():getItemByIndex(i);--获取背包列表中的物品信息	
		local itemId = itemSt.bagId;
		local tempId = itemSt.id
		local heroIdStr = itemSt.heroIdStr
		local starlv = itemSt.baseData.startLv;
		local crystalLv = itemSt.forgeLv;
		local crystalOrder = itemSt.baseData.crystalOrder;
		local crystalAttributeType = itemSt.baseData.crystalAttributeType;

		local itemData = {};
		itemData.index = i; -- 索引
		itemData.bagId = itemId; -- id
		itemData.selected = false; -- 是否选中
		itemData.starlv = starlv; -- 装备星级
		itemData.tempId = tempId; -- id
		itemData.heroIdStr = heroIdStr; --英雄id
		itemData.crystalLv = crystalLv; --纯晶等级
		itemData.crystalOrder = crystalOrder; --纯晶品阶
		itemData.crystalAttributeType = crystalAttributeType; --纯晶类型
		
		_G.table.insert(allConsumeTmpTab, itemData)

	end
	for k,v in _G.pairs(allConsumeTmpTab) do
		mAllDataTab[tmpIndex] = v;
		tmpIndex = tmpIndex + 1;
	end

	if mCurType == 1 then
		_G.table.sort(mAllDataTab,table_sort_equip)
	elseif mCurType == 2 then
		_G.table.sort(mAllDataTab,table_sort_juling)
	elseif mCurType == 3 then
		_G.table.sort(mAllDataTab,table_sort_guanzhu)
	end
	
	if mAllDataTab[1] ~= nil then 
		
		if mAllDataTab[1].heroIdStr == mMainSelHeroID and mCurType == 1 then
			curSelIndex = 1
			mAllDataTab[1].selected = true; -- 是否选中
			setOperationBtnTxt(mMainSelHeroID)
		elseif mCurType == 2 and mJuling_sel_bagId == mAllDataTab[1].bagId then
			curSelIndex = 1
			mAllDataTab[1].selected = true; -- 是否选中
			setOperationBtnTxt(nil)
		elseif mCurType == 3 and mGuanzhu_sel_bagId == mAllDataTab[1].bagId then
			curSelIndex = 1
			mAllDataTab[1].selected = true; -- 是否选中
			setOperationBtnTxt(nil)
		end
		
		local colNum = _G.math.ceil((#mAllDataTab)/ rowItemCount); 
		_G.print("colNum "..colNum)
		crystalList:removeAllChildren();
		curTableView = _G.CustomTableView:create(crystalList, colNum, itemLayout, rowItemCount); 
	end
end

function onLoadJson(_result, _jsonString)
	if(_jsonString == nil) then
		return;
	end
	local content = _G.cjson.decode(_jsonString);
end

function onClick(_sender)
	local name = _sender:getName();
	if name == "btn_back" then
		closeUI();
	elseif name == "operationBtn" then
		local selectItemData = mAllDataTab[curSelIndex]
		if mCurType == 1 then
			local cmdStr = ""
			if mOperationType == 1 then
				local isSame = isSameAtt(selectItemData.crystalAttributeType)
				if isSame then
					cmdStr = "crystal:attach:"..mMainSelHeroID..":"..selectItemData.bagId..":"..mMainEquiqIndex
				else
					local tips = _G.TextManager():getText("feitongyishuxingwufazhuangbei")
					_G.UIManager():FireEvent3s(_G.UE_SHOW, tips, "", "", "tanchukuang");
					return
				end
				
			elseif mOperationType == 2 then
				cmdStr = "crystal:unAttach:"..mMainSelHeroID..":"..mMainEquiqIndex
			end
			_G.print("cmdStr : "..cmdStr)
			_G.sendC2SCmd(cmdStr)
		elseif mCurType == 2 then
			_G.UIManager():FireEvent2s(_G.UE_UPDATE,"juling_selItem",selectItemData.bagId,"zhujiemian_crysta")
			_G.UIManager():FireEvent2s(_G.UE_UPDATE,"juling_selItem",selectItemData.bagId,"zhujiemian_crysta_single")
		elseif mCurType == 3 then
			_G.UIManager():FireEvent2s(_G.UE_UPDATE,"guanzhu_selItem",selectItemData.bagId,"zhujiemian_crysta")
			_G.UIManager():FireEvent2s(_G.UE_UPDATE,"guanzhu_selItem",selectItemData.bagId,"zhujiemian_crysta_single")
		end
		closeUI();
	end
	
end

--action回调接口
function ActionTimeLine_onFinished(_animationName, _key)
	_G.print("==============_animationName:".._animationName.."   _key:".._key);
	if _key == "BasicAction" then
		if _animationName == "animation0" then
			
		end
	end
end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	--_sender 对应list , _touchSender 对应点中的控件 
	local name = _sender:getName();
end

function CustomTableViewCell_onTouch2(_touchWidget, _row, _itemLayout, _touchType)
	local col = _touchWidget:getUserString("MyIndex");
	-- _G.print("row: " .. _row);
	-- _G.print("col: " .. col);
	-- _G.print("_touchWidget: ".._touchWidget:getName());
	local index = _row * rowItemCount + _G.tonumber(col);

	--touchType   0 begin  1 move  2 end  3 cancel

	if _touchType == 2 then 
		selectItem(_row, _G.tonumber(col), _touchWidget, _itemLayout);
	end
end

function setTableViewCell(_layout, _row)
		--一开始将当前选择设为第一个
	if curSelIndex == 1 and _row == 0 then 
		local item = _layout:getChildByName("0");
		item = _G.CTypeCast:cast_Layout(item);
		curItemLayout = item;
	end

	for i = 0, rowItemCount - 1 do
		local index = _row * rowItemCount + i;
		local item = _layout:getChildByName(""..i);
		item = _G.CTypeCast:cast_Layout(item);
		
		if index < #mAllDataTab then 		
			crystalDataParse(mAllDataTab[index + 1], item);
		else
			item:setVisible(false);
		end
	end
end

function crystalDataParse(_itemData, needItem)
	-- body
	local bagId = _itemData.bagId;
	local selected = _itemData.selected;

	local itemSt = _G.BagManager():getItemByBagId(bagId);--获取背包列表中的物品信息		
	local itemId = itemSt.id;
	local heroIdStr = itemSt.heroIdStr;
	local itemBase = itemSt.baseData;--获取物品基础属性
	local crystalLv = itemSt.forgeLv;	
	local itemType = itemBase.type;
	local photoId = itemBase.photoId;
	local starLv = itemBase.startLv;
	local kuangIcon = _G.getPinjieColor(starLv);
	local bgIcon = _G.getPinjieBackground(starLv);
	local name = itemBase.name;
	local crystalAttributeType = itemBase.crystalAttributeType;
	local crystalOrder = itemBase.crystalOrder;
	
	local jobIconId = 5299
	if crystalAttributeType == 0 then  --物理
		jobIconId = 5299
	elseif crystalAttributeType == 1 then --魔法
		jobIconId = 5300
	end
	
	local photoImage = _G.CTypeCast:findImageView(needItem, "photo");
	local selectImage = _G.CTypeCast:findImageView(needItem, "selected");
	local selectKuang = _G.CTypeCast:findImageView(needItem, "selectedKuang");
	local numText = _G.CTypeCast:findText(needItem, "num");
	local kuangImage = _G.CTypeCast:findImageView(needItem, "kuang");
	local bgImage = _G.CTypeCast:findImageView(needItem, "background");
	local jobIcon = _G.CTypeCast:findImageView(needItem, "jobIcon");
	local nameText = _G.CTypeCast:findText(needItem, "name");
	local heroName = _G.CTypeCast:findText(needItem, "heroName");
	
	photoImage:loadTexture(photoId);	
	kuangImage:loadTexture(kuangIcon);
	bgImage:loadTexture(bgIcon);
	jobIcon:loadTexture(jobIconId);
	numText:setText("Lv"..crystalLv);
	nameText:setText(name);
	
	if (selected == true) then 
		selectImage:setVisible(false);
		selectKuang:setVisible(true);
	else	
		selectImage:setVisible(false);
		selectKuang:setVisible(false);
	end
	
	needItem:setUserString("bagId", bagId);
	needItem:setVisible(true);
	
	if heroIdStr == "" or heroIdStr == "-1" then
		heroName:setVisible(false)
	else
		local controlHero = _G.HeroManager():getHeroFromCallMap(heroIdStr);
		local heroSt = controlHero:getProperty();
		local heroData = heroSt:getHeroData();
		local name = heroData.name;
		local crystal_dress = _G.TextManager():getText("crystal_dress")
		heroName:setVisible(true)
		heroName:setString(name..crystal_dress)
	end
end

function selectItem(_row, _col, _touchWidget, _itemLayout)
	local index = _row * rowItemCount + _col + 1;
	_G.print("selectItem index :"..index)
	if index == curSelIndex then
		return
	end
	
	if curSelIndex ~= -1 then
		mAllDataTab[curSelIndex].selected = false
		local selectKuang = _G.CTypeCast:findImageView(curItemLayout, "selectedKuang");
		selectKuang:setVisible(false)
	end
	
	mAllDataTab[index].selected = true
	
	local selectKuang = _G.CTypeCast:findImageView(_itemLayout, "selectedKuang");
	selectKuang:setVisible(true)
	
	curSelIndex = index
	curItemLayout = _itemLayout
	
	local heroIdStr = mAllDataTab[curSelIndex].heroIdStr
	
	setOperationBtnTxt(heroIdStr)
end

function setOperationBtnTxt(_heroId)
	operationBtn:setVisible(true)
	local txt = _G.TextManager():getText("queding")
	if mCurType == 2 or mCurType == 3 then
		--确定
		txt = _G.TextManager():getText("queding")
	elseif mCurType == 1 then
		if _heroId == mMainSelHeroID then
			mOperationType = 2
			--卸下
			txt = _G.TextManager():getText("disboard")
		else
			mOperationType = 1
			--装备
			txt = _G.TextManager():getText("s2")
		end
	end
	operationBtnTxt:setString(txt)
end

function closeUI()
	curSelIndex = 0
	crystalList:removeAllChildren();
	this:hide();
end


function table_sort_equip(a,b)
--[[
	1）、当前界面精灵佩戴的纯晶优先于其他纯晶
	2）、穿戴中的纯晶优先于未穿戴的纯晶
	3）、等级高的纯晶优先于等级低的纯晶
	4）、品阶高的纯晶优先于品阶低的纯晶
]]
	if a.heroIdStr == mMainSelHeroID and b.heroIdStr ~= mMainSelHeroID then
		return true
	elseif a.heroIdStr ~= mMainSelHeroID and b.heroIdStr == mMainSelHeroID then
		return false
	else
		--背包初始化是"" 服务器下发的-1 烦..
		if (a.heroIdStr ~= "" and a.heroIdStr ~= "-1") and (b.heroIdStr == "" or b.heroIdStr == "-1") then
			return true
		elseif (b.heroIdStr ~= "" and b.heroIdStr ~= "-1") and (a.heroIdStr == "" or a.heroIdStr == "-1") then
			return false
		else
			if a.crystalLv > b.crystalLv then
				return true
			elseif a.crystalLv < b.crystalLv then
				return false
			else
				return a.crystalOrder > b.crystalOrder
			end
		end
	end
	return true
end

function table_sort_juling(a,b)
--[[
	1）、当前聚灵界面操作面板上的纯晶优先与其他纯晶
	2）、队伍聚灵穿戴中的纯晶优先于其他纯晶
	3）、等级高的纯晶优先于等级低的纯晶
	4）、品阶高的纯晶优先与品阶低的纯晶
]]
	if a.bagId == mJuling_sel_bagId then
		return true
	elseif b.bagId == mJuling_sel_bagId then
		return false
	else
		--背包初始化是"" 服务器下发的-1 烦..
		if (a.heroIdStr ~= "" and a.heroIdStr ~= "-1") and (b.heroIdStr == "" or b.heroIdStr == "-1") then
			return true
		elseif (b.heroIdStr ~= "" and b.heroIdStr ~= "-1") and (a.heroIdStr == "" or a.heroIdStr == "-1") then
			return false
		else
			if a.crystalLv > b.crystalLv then
				return true
			elseif a.crystalLv < b.crystalLv then
				return false
			else
				return a.crystalOrder > b.crystalOrder
			end
		end
	end
	return true
end

function table_sort_guanzhu(a,b)
--[[
	1）、当前聚灵界面操作面板上的纯晶优先与其他纯晶
	2）、队伍聚灵穿戴中的纯晶优先于其他纯晶
	3）、等级高的纯晶优先于等级低的纯晶
	4）、品阶高的纯晶优先与品阶低的纯晶
]]
	if a.bagId == mGuanzhu_sel_bagId then
		return true
	elseif b.bagId == mGuanzhu_sel_bagId then
		return false
	else
		--背包初始化是"" 服务器下发的-1 烦..
		if (a.heroIdStr ~= "" and a.heroIdStr ~= "-1") and (b.heroIdStr == "" or b.heroIdStr == "-1") then
			return true
		elseif (b.heroIdStr ~= "" and b.heroIdStr ~= "-1") and (a.heroIdStr == "" or a.heroIdStr == "-1") then
			return false
		else
			if a.crystalLv > b.crystalLv then
				return true
			elseif a.crystalLv < b.crystalLv then
				return false
			else
				return a.crystalOrder > b.crystalOrder
			end
		end
	end
	return true
end

--要装备的纯晶和精灵是否是相同的属性 物理or魔法
function isSameAtt(_type)
	local controlHero = _G.HeroManager():getHeroFromCallMap(mMainSelHeroID);
	local heroSt = controlHero:getProperty();
	local heroData = heroSt:getHeroData();
	local jobIcon = heroData.jobIcon

	if jobIcon == 5299 and _type == 0 then
		return true
	elseif jobIcon == 5300 and _type == 1 then
		return true
	end
	return false
end