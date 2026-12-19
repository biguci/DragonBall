local mCrystalBagId = ""

local operationBtnTxt = nil
local tips = nil
local txtTitle = nil
local exp_tips = nil
local exp_value = nil
local itemTab = {}

local jingsuiDataTab = {} --晶碎
local blueDataTab = {}  --蓝色纯晶
local purpleDataTab = {} --紫色
local orangeDataTab = {} -- 橙色
local goldDataTab = {} --金色
local allDataTab = {} --所有数据

local colorSec = nil
local colorUnSec = nil

local selItemIndexTab = {} --选择聚灵物品table
local allAddExp = 0 -- 选择聚灵物品能提供的经验总值

local xixuanTab = {}

function init()
	local rootNode	= this:getLayout();
	
	operationBtnTxt = _G.CTypeCast:findText(rootNode, "operationBtnTxt");
	tips = _G.CTypeCast:findText(rootNode, "tips");
	txtTitle = _G.CTypeCast:findText(rootNode, "txtTitle");
	exp_tips = _G.CTypeCast:findText(rootNode, "exp_tips");
	exp_value = _G.CTypeCast:findText(rootNode, "exp_value");
	
	for i = 1, 5 do
		itemTab[i] = {}
		itemTab[i].bgImg = _G.CTypeCast:findImageView(rootNode, "itemBg"..i);
		itemTab[i].secImg = _G.CTypeCast:findImageView(rootNode, "itemSec"..i);
		itemTab[i].num_bg = _G.CTypeCast:findImageView(rootNode, "num_bg"..i);
		itemTab[i].btn = _G.CTypeCast:findButton(rootNode, "btn"..i);
		itemTab[i].btnTxt = _G.CTypeCast:findText(rootNode, "btnTxt"..i);
		itemTab[i].name = _G.CTypeCast:findText(rootNode, "name"..i);
		itemTab[i].num = _G.CTypeCast:findText(rootNode, "num"..i);
		
	end
	colorSec= _G.SuperTools():createColor4B("C85110"); --选中076ABE
	colorUnSec = _G.SuperTools():createColor4B("076ABE"); --没选中
	
	txtTitle:setString(_G.TextManager():getText("crystal_bacth_title"))
	tips:setString(_G.TextManager():getText("crystal_bacth_tips"))
	exp_tips:setString(_G.TextManager():getText("crystal_bacth_exp_tips"))
	operationBtnTxt:setString(_G.TextManager():getText("queding"))
	
	for i = 1,5 do
		local txtKey = "crystal_bacth_name"..i
		local txt = _G.TextManager():getText(txtKey)
		itemTab[i].name:setString(txt)
		itemTab[i].btnTxt:setString(_G.TextManager():getText("crystal_bacth_xixuan"))
	end
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)
	if _ue == _G.UE_SHOW then
		mCrystalBagId = _arg0
		if mCrystalBagId == "" then
			--请先选择纯晶
			local tips = _G.TextManager():getText("crystal_juling_choose")
			_G.UIManager():FireEvent3s(_G.UE_SHOW, tips, "", "", "tanchukuang");
			return
		end
		if isMaxLv() and _G.getCanJuLingLevel() >= _G.MAX_CRYSTAL_LV then
			--晶碎已经最大等级
			local tips = _G.TextManager():getText("crystal_juling_maxLv")
			_G.UIManager():FireEvent3s(_G.UE_SHOW, tips, "", "", "tanchukuang");
			return
		end
		
		if isMaxLv() then
			--纯晶已经当前聚灵的最大等级
			local tips = _G.TextManager():getText("crystal_tck_jl_tips")
			_G.UIManager():FireEvent3s(_G.UE_SHOW, tips, "", "", "tanchukuang");
			return
		end
		
		initData()
		this:show()
	elseif _ue == _G.UE_UPDATE then
		if _arg0 == "xixuan" then
			xixuanTab[_arg2] = _arg1
			updateTotalExpTxt()
		end
	end
end
--是否到达最大可升级等级
function isMaxLv()
	local isMaxLv = false
	_G.BagManager():calculateAllItem(_G.ITEM_TYPE_CRYSTAL)
	local itemSt = _G.BagManager():getItemByBagId(mCrystalBagId)
	local forgeLv = itemSt.forgeLv
	if forgeLv >= _G.getCanJuLingLevel() then
		isMaxLv = true
	end
	
	return isMaxLv
end

function onLoadJson(_result, _jsonString)

end

function onClick(_sender)
	local name = _sender:getName()
	if name == "btn_back" then
		this:hide()
	elseif _G.SuperTools():hasTag(name, "itemBg") == true then
		local index = _G.string.gsub(name,"itemBg","")
		clickItem(_G.tonumber(index))
	elseif name == "operationBtn" then
		if allAddExp == 0 then
			local tips = _G.TextManager():getText("crystal_bacth_no_exp")
			_G.UIManager():FireEvent3s(_G.UE_SHOW, tips, "", "", "tanchukuang");
			return
		end
		juling_go()
	elseif _G.SuperTools():hasTag(name, "btn") == true then
		local index = _G.string.gsub(name,"btn","")
		clickXiXuan(_G.tonumber(index))
	end
end

function initData()
	jingsuiDataTab = {} 
	blueDataTab = {}  
	purpleDataTab = {} 
	orangeDataTab = {} 
	goldDataTab = {}
	allDataTab = {}
	
	xixuanTab = {}
	for i = 1,5 do
		xixuanTab[i] = ""
	end
	
	
	selItemIndexTab = {}
	allAddExp = 0
	--获取纯晶
	_G.BagManager():calculateAllItem(_G.ITEM_TYPE_CRYSTAL);
	local size = _G.BagManager():getItemByTypeSize()
	for i = 1,size do
		local itemSt = _G.BagManager():getItemByIndex(i - 1);
		local bagId = itemSt.bagId;
		local heroIdStr = itemSt.heroIdStr;
		--_G.print("heroIdStr :"..heroIdStr)
		--_G.print("bagId :"..bagId)
		--跳过已经装备 和 当前选择的纯晶
		if bagId ~= mCrystalBagId and (heroIdStr == "" or heroIdStr== "-1") then
			local itemId = itemSt.id
			local baseData = itemSt.baseData;
			local crystalOrder = baseData.crystalOrder
			local crystalLv = itemSt.forgeLv
			local crystalLvData = _G.CrystalLvTable():getCrystalLvDataByIdAndLv(itemId,crystalLv)
			local addExp = crystalLvData.addExp
			local name = baseData.name
			
			local temp = nil
			if crystalOrder == 0 then  --蓝色纯晶
				temp = blueDataTab
			elseif crystalOrder == 1 then --橙色
				temp = purpleDataTab
			elseif crystalOrder == 2 then --紫色
				temp = orangeDataTab
			elseif crystalOrder == 3 then --金色
				temp = goldDataTab
			end
			--_G.print("crystalOrder :"..crystalOrder)
			if temp ~= nil then
				local tempCount = #temp
				--_G.print("tempCount :"..tempCount)
				temp[tempCount + 1] = {}
				temp[tempCount + 1].bagId = bagId
				temp[tempCount + 1].itemId = itemId
				temp[tempCount + 1].addExp = addExp
				temp[tempCount + 1].crystalLv = crystalLv
				temp[tempCount + 1].name = name
			end
		end
	end
	
	--获取晶碎
	_G.BagManager():calculateAllItem(_G.ITEM_TYPE_CONSUME);
	local size = _G.BagManager():getItemByTypeSize()
	for i = 1,size do
		local itemSt = _G.BagManager():getItemByIndex(i - 1);
		local bagId = itemSt.bagId;
		local baseData = itemSt.baseData;
		local category2 = baseData.category2
		if category2 == 135 then
			local itemId = itemSt.id
			local addExp = baseData.heroExp
			local name = baseData.name
			local tempCount = #jingsuiDataTab
			--_G.print("tempCount :"..tempCount)
			jingsuiDataTab[tempCount + 1] = {}
			jingsuiDataTab[tempCount + 1].bagId = bagId
			jingsuiDataTab[tempCount + 1].itemId = itemId
			jingsuiDataTab[tempCount + 1].addExp = addExp
			jingsuiDataTab[tempCount + 1].crystalLv = 0
			jingsuiDataTab[tempCount + 1].name = name
		end
	end
	
	
	_G.table.sort(blueDataTab,table_sort)
	_G.table.sort(purpleDataTab,table_sort)
	_G.table.sort(orangeDataTab,table_sort)
	_G.table.sort(goldDataTab,table_sort)
	
	allDataTab[1] = {}
	allDataTab[1] = jingsuiDataTab
	
	allDataTab[2] = {}
	allDataTab[2] = blueDataTab
	
	allDataTab[3] = {}
	allDataTab[3] = purpleDataTab
	
	allDataTab[4] = {}
	allDataTab[4] = orangeDataTab
	
	allDataTab[5] = {}
	allDataTab[5] = goldDataTab
	
	updateItemList()
end

function updateItemList()
	for k,v in _G.pairs(allDataTab) do
		local itemCount = #v
		itemTab[k].num:setString(_G.TextManager():getText2("crystal_bacth_all_num",itemCount))
	end
	
	for k = 1, #itemTab do
		local isSec = false
		for i,v in _G.pairs(selItemIndexTab) do
			if v == k then
				isSec = true
				break
			end
		end
		if(isSec) then	
			itemTab[k].secImg:setVisible(true)
			--itemTab[k].num:enableOutline(colorSec)
			--itemTab[k].name:enableOutline(colorSec)
			--itemTab[k].num_bg:loadTexture(40441)
			itemTab[k].btn:setVisible(true)
		else
			itemTab[k].secImg:setVisible(false)
			--itemTab[k].num:enableOutline(colorUnSec)
			--itemTab[k].name:enableOutline(colorUnSec)
			--itemTab[k].num_bg:loadTexture(40330)
			itemTab[k].btn:setVisible(false)
		end
	end
	--晶碎不能细选
	itemTab[1].btn:setVisible(false)
	
	updateTotalExpTxt()
end

-- 选择聚灵物品
function clickItem(index)
	local isAdd = true
	local selCount = #selItemIndexTab
	
	for i = 1,selCount do
		if selItemIndexTab[i] == index then
			isAdd = false
			_G.table.remove(selItemIndexTab,i)
			break
		end
	end
	
	if isAdd then
		_G.table.insert(selItemIndexTab,index)
	end
	
	_G.table.sort(selItemIndexTab)
	updateItemList()
end

-- 一键聚灵
function juling_go()
	_G.BagManager():calculateAllItem(_G.ITEM_TYPE_CRYSTAL);
	local curItemSt = _G.BagManager():getItemByBagId(mCrystalBagId)
	local itemId = curItemSt.id;
	local crystalLv = curItemSt.forgeLv;
	
	local allNeedExp = 0
	for i = crystalLv,_G.getCanJuLingLevel() - 1 do
		local crystalLvData = _G.CrystalLvTable():getCrystalLvDataByIdAndLv(itemId,i)
		allNeedExp = crystalLvData.exp + allNeedExp
	end
	
	_G.print("allNeedExp : "..allNeedExp)
	
	local useBagIds = ""
	local tempExp = curItemSt.strengthenLv  --当前纯晶的经验
	
	local useBagIdTab = {}
	local addCount = 0
	local useBagIdTabIndex = 1
	for k,v in _G.pairs(selItemIndexTab) do
		for m,n in _G.pairs(allDataTab[v]) do
			local xixuanStr = xixuanTab[v]
			--进行过了细选
			if xixuanStr ~= "" then
				if _G.SuperTools():hasTag(xixuanStr, n.bagId) == true 
				then
					if useBagIds ~= "" then
						useBagIds = useBagIds.."_"
					end
					useBagIds = useBagIds..n.bagId
					tempExp = n.addExp + tempExp
				end
			else
				if useBagIds ~= "" then
					useBagIds = useBagIds.."_"
				end
				useBagIds = useBagIds..n.bagId
				tempExp = n.addExp + tempExp
			end

			addCount = addCount + 1
			useBagIdTab[useBagIdTabIndex] = useBagIds
			if addCount >= 11 then
				addCount = 0
				useBagIdTabIndex = useBagIdTabIndex + 1
				useBagIds = ""
			end
			
			if tempExp >= allNeedExp then
				break
			end
		end
		if tempExp >= allNeedExp then
			break
		end
	end
	_G.print("tempExp : "..tempExp)
	
	local cmdStr = "crystal:crystalStrength:"..mCrystalBagId..":"
	for i = 1, #useBagIdTab do
		local finalCmd = cmdStr..useBagIdTab[i]
		_G.print("jujing_go cmd:"..finalCmd)
		_G.sendC2SCmd(finalCmd)
	end
	this:hide()
end

--细选
function clickXiXuan(index)
	local curDataTab = allDataTab[index]
	local curCount = #curDataTab
	if curCount <= 0 then
		local tips = _G.TextManager():getText("crystal_bacth_no_exp")
		_G.UIManager():FireEvent3s(_G.UE_SHOW, tips, "", "", "tanchukuang");
		return
	end
	
	local bagIdStr = ""
	local nameStr = ""
	local lvStr = ""
	for i = 1,curCount do
		local data = curDataTab[i]
		if i ~= 1 then
			bagIdStr = bagIdStr.."_"
			nameStr = nameStr.."_"
			lvStr = lvStr.."_"
		end
		bagIdStr = bagIdStr..data.bagId
		nameStr = nameStr..data.name
		lvStr = lvStr..data.crystalLv
	end
	
	local xixuanStr = ""
	for i = 1,#xixuanTab do
		if i ~= 1 then
			xixuanStr = xixuanStr.."_"
		end
		xixuanStr = xixuanStr..xixuanTab[i]
	end
	
	_G.UIManager():FireEvent6s2f(_G.UE_SHOW,""..index,bagIdStr,nameStr,lvStr,xixuanStr,"",0,0,"tanchu_crystal_xixuan")
end

function updateTotalExpTxt()
	allAddExp = 0
	for k,v in _G.pairs(selItemIndexTab) do
		for m,n in _G.pairs(allDataTab[v]) do
			local xixuanStr = xixuanTab[v]
			--进行过了细选
			if xixuanStr ~= "" then
				if _G.SuperTools():hasTag(xixuanStr, n.bagId) == true 
				then
					allAddExp = allAddExp + n.addExp
				end
			else
				allAddExp = allAddExp + n.addExp
			end
		end
	end
	exp_value:setString(""..allAddExp)
end

function table_sort(a,b)
	return a.crystalLv < b.crystalLv
end