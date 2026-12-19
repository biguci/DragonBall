
local selectbagId = -1;
local rowItemNum = 4;
local itemDataTab = {};
local runeItem = nil;
local totalExp = 0;

local runeList;
local runeLv;
local totalExpText;
local runeExpLoading;
local runeExpText;

function init()
	local rootNode = this:getLayout();

	local layer = _G.UIManager():getUIViewByName("Item_fuwen_jingyan"):getLayout():findChildByName("itemLayout");	
	runeItem = _G.CTypeCast:cast_Layout(layer);

	runeList =  _G.CTypeCast:findListView(rootNode, "runeList");
	runeLv = _G.CTypeCast:findTextBMFont(rootNode, "runeLv");
	totalExpText = _G.CTypeCast:findTextBMFont(rootNode, "totalExpText");
	runeExpLoading = _G.CTypeCast:findLoadingBar(rootNode, "runeExpLoading");
	runeExpText = _G.CTypeCast:findText(rootNode, "runeExpText");
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)

	if _ue == _G.UE_SHOW then
		selectbagId = _arg0;
		initData();
		this:show();
	elseif _ue == _G.UE_HIDE then
		runeList:removeAllItems();
		this:close();
	elseif _ue == _G.UE_RECEIVE_BROADCAST then
		
	end

end

function onLoadJson(_result, _jsonString)

end

function onClick(_sender)
	local name = _sender:getName();
	
	_G.print("sender "..name);
	if name == "btn_back" then 
		runeList:removeAllItems();
		this:close();
	elseif name == "btn_increaseExp" then 
		rune_increase_Exp();
	end
end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	--_sender 对应list , _touchSender 对应点中的控件 
	
	local name = _sender:getName();
	if name == "runeList" then
		local str = _touchSender:getUserString("MyIndex");
		
		if _touchSender:getName() == "kuang" then 
			selectItem(_curIndex, _G.tonumber(str), 1);    --选择数量加1
		elseif _touchSender:getName() == "btn_decrease" then 
			selectItem(_curIndex, _G.tonumber(str), -1);   --选择数量减1
		end
		_G.print("sender name = ".._touchSender:getName());
		
	end
end

function initData()
	
	runeList:removeAllItems();
	runeList:scrollToTop(0, false);
	itemDataTab = {};
	 
	local item = _G.BagManager():getItemByBagId(selectbagId);
	local index = -1;
	
	if item ~= nil then 	
		
		local level = item.forgeLv; 
		local curExp = item.strengthenLv;
		local itemBase = item.baseData;
		local starLv = itemBase.startLv;
		local runeData = _G.RuneExpTable():getRuneData(starLv, level);
		local maxExp = runeData.exp;
		totalExp = 0;
		
		runeLv:setText("LV ".. level);
		totalExpText:setText(""..totalExp);
		runeExpLoading:setPercent(curExp * 100 / maxExp);
		runeExpText:setText(curExp .. "/" .. maxExp);
		
		_G.BagManager():calculateAllItem(_G.ITEM_TYPE_RUNE);
		local size = _G.BagManager():getItemByTypeSize();
		
		for i=0, size-1 do	
			local itemSt = _G.BagManager():getItemByIndex(i);--获取背包列表中的物品信息	
			local bagId = itemSt.bagId;
			local itemBase = itemSt.baseData;
			local num = itemSt.num;
			local lv = itemSt.forgeLv;
			local photoId = itemBase.photoId;
			local starLv = itemBase.startLv;
			local kuangIcon = _G.getPinjieColor(starLv);
			local bgIcon = _G.getPinjieBackground(starLv);
			local heroId = itemSt.heroIdStr;
			local secCat2 = itemBase.category2;
			local holaExp = itemBase.holaExp;     --基础经验数值
			
			--不是当前选择的符文，没有被装备，是碎片、精华、能量精华这三类的才可用作经验材料       205碎片 204精华 206能量精华
			if bagId ~= selectbagId and holaExp > 0 and (heroId == "" or heroId == "0") and (secCat2 == 205 or secCat2 == 204 or secCat2 == 206) then 
			
				index = index + 1;
				local row = index / rowItemNum;--行
				local col = _G.SuperTools():rem(index, rowItemNum);--列
				local needItem = nil;
				if col == 0 then
					local newLayout = _G.SuperTools():buildArrangeLayout(runeItem, rowItemNum, -10);
					runeList:pushBackCustomItem(newLayout);
					needItem = newLayout:getChildByName("0");
				else
					needItem = runeList:getItem(row):getChildByName(""..col);
				end
				needItem:setVisible(true);
				
				local photo = _G.CTypeCast:findImageView(needItem, "photo");  
				local kuang = _G.CTypeCast:findImageView(needItem, "kuang");
				local background = _G.CTypeCast:findImageView(needItem, "background")
				local runeLevel = _G.CTypeCast:findTextBMFont(needItem, "runeLv");
				local runeNum = _G.CTypeCast:findTextBMFont(needItem, "runeNum");
				local btn_decrease = _G.CTypeCast:findButton(needItem, "btn_decrease");
				
				photo:loadTexture(photoId);
				kuang:loadTexture(kuangIcon);
				background:loadTexture(bgIcon);
				runeLevel:setText("LV "..lv);
				runeNum:setText("x"..num);
				btn_decrease:setVisible(false);	
				
				if secCat2 == 204 then 
					runeLevel:setVisible(true);
				else
					runeLevel:setVisible(false);
				end
				
				itemData = {};
				itemData.bagId = bagId;
				itemData.curNum = 0;
				itemData.maxNum = num;
				
				itemDataTab[index] = itemData;
			end
		end
	else
		--符文不存在
		_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("noFuwenjinghuaTips"), "", "", "tanchukuang");
	end
end

function selectItem(row, col, numChange)
	
	local index = row * rowItemNum + col;
	local itemData = itemDataTab[index];
	
	_G.print("index"..index);
	
	if itemData ~= nil then 
		local bagId = itemData.bagId;
		local curNum = itemData.curNum;
		local maxNum = itemData.maxNum;
		_G.print("bagId = "..bagId);
		curNum = curNum + numChange;
		if curNum > maxNum or curNum < 0 then 
			return;
		end
		
		local itemSt = _G.BagManager():getItemByBagId(bagId);
		if itemSt ~= nil then 
			local itemBase = itemSt.baseData;
			local holaExp = itemBase.holaExp;
			local secCat2 = itemBase.category2;	
			
			if secCat2 == 204 then  -- 如果是精华  精华经验为基础经验加上之前升级获得的经验
				local foringLv = itemSt.forgeLv; -- 精华等级
				local starLv = itemBase.startLv;
				local strengthenLv = itemSt.strengthenLv; --当前符文经验	
				
				local tempExp = 0;
				for i=1,foringLv - 1 do
					local runeData = _G.RuneExpTable():getRuneData(starLv, i);
					local runeExp = runeData.exp;
					_G.print("  "..runeExp);
					tempExp = tempExp + runeExp;	
				end

				_G.print("  "..strengthenLv.."   "..tempExp);
				holaExp = holaExp + tempExp + strengthenLv;
			end		
			_G.print("holaExp = "..holaExp);
			local lastItem = runeList:getItem(row):getChildByName(""..col);
			if lastItem ~= nil then 
				totalExp = totalExp + numChange * holaExp;      --修改总经验
				itemData.curNum = curNum;
				
				local runeNum = _G.CTypeCast:findTextBMFont(lastItem, "runeNum");
				local btn_decrease = _G.CTypeCast:findButton(lastItem, "btn_decrease");
				
				if curNum > 0 then 
					runeNum:setText(curNum .. "/" ..maxNum);
					btn_decrease:setVisible(true);
				else
					runeNum:setText("x"..maxNum);
					btn_decrease:setVisible(false);
				end
				totalExpText:setText(""..totalExp);
			end
		else 
			--符文不存在
			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("noFuwenTips"), "", "", "tanchukuang");
		end
	end	
end

function rune_increase_Exp()
	local str = "";
	local strNum = "";
	
	if itemDataTab[0] == nil then 
		_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("noSelectMateialTips"), "", "", "tanchukuang");
		return;
	end
	
	for i=0, #itemDataTab do
		if itemDataTab[i].curNum > 0 then 
			str = str..itemDataTab[i].bagId.."_";
			strNum = strNum..itemDataTab[i].curNum.."_";
		end
	end
	
	if str == "" then 
		_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("noSelectMateialTips"), "", "", "tanchukuang");
		return;
	end
	
	--item:runeStrength:bagId(升级的精华):被吞的bagId(多个用_分隔)
	local msg = "item:runeStrength:"..selectbagId..":"..str..":"..strNum;
	_G.sendC2SCmd(msg);
	_G.print("runeStrength -------- "..msg);
	
	runeList:removeAllItems();
	this:close();
end


