local itemDataTab = {}
local curType = "2" -- 2 蓝 3 紫 4 橙 5 金
local mListRowItemCount = 4 -- 

local crystalList = nil
local txtTitle = nil
local operationBtnTxt = nil
local itemLayout = nil

local secBagIdTab = {} -- 选择的物品背包id

function init()
	local rootNode = this:getLayout();
	
	crystalList = _G.CTypeCast:findListView(rootNode, "crystalList")
	txtTitle = _G.CTypeCast:findText(rootNode, "txtTitle")
	operationBtnTxt = _G.CTypeCast:findText(rootNode, "operationBtnTxt")
	
	local layer = _G.UIManager():getUIViewByName("Item_crystal_xixuan"):getLayout():findChildByName("itemLayout");
	itemLayout = _G.CTypeCast:cast_Layout(layer);
	
	operationBtnTxt:setString(_G.TextManager():getText("queding"))
	
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2,_arg3,_arg4,_arg5,_arg6,_arg7)
	if _ue == _G.UE_SHOW then
		initData(_arg0,_arg1,_arg2,_arg3,_arg4)
		this:show()
	elseif _ue == _G.UE_UPDATE then
	
	end
end

function initData(_type,_bagIdStr,_nameStr,_lvStr,_secBagId)
	secBagIdTab = {}
	itemDataTab = {}
	curType = _type
	
	local txtKey = "crystal_bacth_name".._G.tonumber(curType)
	local txt = _G.TextManager():getText(txtKey).._G.TextManager():getText("crystal_xixuan_title")
	
	txtTitle:setString(txt)
	
	local bagIdTab = _G.split(_bagIdStr,"_")
	local nameTab = _G.split(_nameStr,"_")
	local lvTab = _G.split(_lvStr,"_")
	
	for i = 1,#bagIdTab do
		itemDataTab[i] = {}
		itemDataTab[i].bagId = bagIdTab[i]
		itemDataTab[i].name = nameTab[i]
		itemDataTab[i].lv = lvTab[i]
	end
	
	crystalList:removeAllChildren();
	for i = 1, #itemDataTab do
		local row = (i - 1) / mListRowItemCount;--行
		local col = _G.SuperTools():rem(i - 1, mListRowItemCount);--列
		local needItem = nil;
		if col == 0 then
			local newLayout = _G.SuperTools():buildArrangeLayout(itemLayout, mListRowItemCount, col + 1);
			crystalList:pushBackCustomItem(newLayout);
			needItem = newLayout:getChildByName("0");
		else
			needItem = crystalList:getItem(row):getChildByName(""..col);
		end
		needItem:setVisible(true);
		
		local name = _G.CTypeCast:findText(needItem,"name")
		local lv = _G.CTypeCast:findText(needItem,"lv")
		local selImg = _G.CTypeCast:findImageView(needItem,"selectedKuang")
		local jobIcon = _G.CTypeCast:findImageView(needItem,"jobIcon")
		local photo = _G.CTypeCast:findImageView(needItem,"photo")
		local background = _G.CTypeCast:findImageView(needItem,"background")
		local kuang = _G.CTypeCast:findImageView(needItem,"kuang")
		local heroName = _G.CTypeCast:findText(needItem,"heroName")
		
		name:setString(itemDataTab[i].name)
		lv:setString("LV"..itemDataTab[i].lv)
		
		local itemSt = _G.BagManager():getItemByBagId(itemDataTab[i].bagId);--获取背包列表中的物品信息		
		local itemId = itemSt.id;
		local heroIdStr = itemSt.heroIdStr;
		local itemBase = itemSt.baseData;--获取物品基础属性
		local photoId = itemBase.photoId;
		local starLv = itemBase.startLv;
		local bgIcon = _G.getPinjieBackground(starLv);
		local kuangIcon = _G.getPinjieColor(starLv);
		local crystalAttributeType = itemBase.crystalAttributeType;
		local crystalOrder = itemBase.crystalOrder;
	
		local jobIconId = 5299
		if crystalAttributeType == 0 then  --物理
			jobIconId = 5299
		elseif crystalAttributeType == 1 then --魔法
			jobIconId = 5300
		end
		
		background:loadTexture(bgIcon)
		kuang:loadTexture(kuangIcon)
		photo:loadTexture(photoId)
		jobIcon:loadTexture(jobIconId)
		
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
		
		--当前的一键聚灵 保存上次选择的物品
		if _G.SuperTools():hasTag(_secBagId, itemDataTab[i].bagId) == true then
			selImg:setVisible(true)
			_G.table.insert(secBagIdTab,itemDataTab[i].bagId)
		else
			selImg:setVisible(false)
		end
		
		
		needItem:setUserString("bagId",itemDataTab[i].bagId)
	end
end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	--_sender 对应list , _touchSender 对应点中的控件 
	--local name = _touchSender:getName();
	--_G.print("ListView_onTouch : "..name)
	--if name == "itemLayout" then
		--local parent = _touchSender:getParent()
		clickItem(_touchSender)
	--end
end

function clickItem(_item)
	local selImg = _G.CTypeCast:findImageView(_item,"selectedKuang")
	local bagId = _item:getUserString("bagId")
	_G.print("bagId : "..bagId)
	local isSec = true
	for k,v in _G.pairs(secBagIdTab) do
		if v == bagId then
			isSec = false
			_G.table.remove(secBagIdTab,k)
			break
		end
	end
	
	if isSec then
		selImg:setVisible(true)
		_G.table.insert(secBagIdTab,bagId)
	else
		selImg:setVisible(false)
	end
end

function onLoadJson(_result, _jsonString)
	
end

function onClick(_sender)
	local name = _sender:getName();
	if name == "btn_back" then
		this:hide()
	elseif name == "operationBtn" then
		--没有选择
		if #secBagIdTab == 0 then
			this:hide()
		end
		local secBagIdStr = ""
		for k,v in _G.pairs(secBagIdTab) do
			if secBagIdStr ~= "" then
				secBagIdStr = secBagIdStr.."_"
			end
			secBagIdStr = secBagIdStr..v
		end
		_G.UIManager():FireEvent2s1f(_G.UE_UPDATE,"xixuan",secBagIdStr,curType,"tanchu_crystal_bacth")
		this:hide()
	end
end