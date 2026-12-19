
local cardLayoutTab = {};
local itemIconTab = {};
local cardSpineTab = {};
local itemInfoTab = {};
local state;
local clickStart = false; --是否点击开始翻牌
local fanpaiSpinePlaying = false;  --是否在播放翻牌动画 
local clickIndex = -1;
local turnCost = -1;

local refreshTimesText
local refreshTimes
local refreshMoney

function init()
	
	local rootNode = this:getLayout();
	refreshTimesText = _G.CTypeCast:findWidget(rootNode, "refreshTimesText");
	refreshTimes = _G.CTypeCast:findText(rootNode, "refreshTimes");
	refreshMoney = _G.CTypeCast:findText(rootNode, "refreshMoney");
	refreshBtn = _G.CTypeCast:findButton(rootNode, "refreshBtn")
	startBtn = _G.CTypeCast:findButton(rootNode, "startBtn")
	ruleBtn = _G.CTypeCast:findButton(rootNode, "ruleBtn")
	changeBtn = _G.CTypeCast:findButton(rootNode, "changeBtn")
	refreshCostPanel = _G.CTypeCast:findImageView(rootNode, "refreshCostPanel")
	for i=1, 8 do
		cardLayoutTab[i] = _G.CTypeCast:findWidget(rootNode, "card"..i);
		itemIconTab[i] = _G.CTypeCast:findLayout(rootNode, "itemIcon"..i);
		cardSpineTab[i] = _G.CTypeCast:findLayout(rootNode, "cardSpine"..i);
		cardSpineTab[i]:setVisible(false);
	end
	
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)

	if _ue == _G.UE_SHOW then
		this:show();
	elseif _ue == _G.UE_HIDE then
		fanpai_exit();
	elseif _ue == _G.UE_RECEIVE_BROADCAST then
		
	end
end

function onLoadJson(_result, _jsonString)
	
	if _jsonString == nil or _jsonString == "" then 
		return;
	end
	
	-- if fanpaiSpinePlaying == true then --如果在播翻牌动画先把它停掉
		-- fanpai_spine_end();
	-- end
	
	_G.print("xingyunfanpai---------------".._jsonString);
	fanpai_data_init(_jsonString);
	
	this:show();
end

function fanpai_data_init(_jsonString)
	local content = _G.cjson.decode(_jsonString);
	
	local openType = content["openType"];
	if openType == 1 then 
		state = content["state"];--0 未开始 可以无限刷新 1 已开始  只能换一种
		
		if state == 1 and clickStart == true then  --点击了开始翻牌 播放翻牌动画		
			for i=1, #cardLayoutTab do
				cardLayoutTab[i]:setVisible(false);
				cardSpineTab[i]:setVisible(true);
				
				_G.SuperTools():displaySpine(cardSpineTab[i], "huodong_fanpai");
			end
			
			clickIndex = -1;
			clickStart = false;
			fanpaiSpinePlaying = true;
			
			_G.MyTimer():registerAgent("fanpaiEnd", "all_fanpai_spine_end", this:getName(), 0.7, 1, false);
		end
		
		local resetCount = content["resetCount"]; --刷新次数
		local resetRmb = content["resetRmb"]; --消耗钻石
		local limitResetCount = content["limitResetCount"]; --次数
		local MaxlimitReset = content["MaxlimitReset"]; -- 上限
		local cardTab = content["card"];
		turnCost = content["turnCost"];
		local nextMultiple = content["nextMultiple"];
		
		local tabAll = {};
		for i,v in _G.pairs(cardTab) do 
			local cardId = v["cardId"];
			local position = v["position"];
			local isGet = v["isGet"];
			local mType = v["t"];
			local id = v["id"];
			local num = v["v"];
			local star = v["s"];
			local multiple = v["multiple"];
				
			local tab = {};
			tab.cardId = cardId;
			tab.position = position;
			tab.isGet = isGet;
			tab.mType = mType;
				
			if mType == 5 then  --英雄 不知为何英雄就这么奇葩。。
				tab.id = v["v"];
				tab.num = v["n"];
			else
				tab.id = id;
				tab.num = num;
			end			
				
			tab.star = star;	
			tab.multiple = multiple;
				
			_G.table.insert(tabAll,tab)
		end
		
		_G.table.sort(tabAll, tab_sortFunc);
		
		--更新底部按钮和文字
		if state == 0 then  
			refreshCostPanel:setVisible(true);
			refreshBtn:setVisible(true);
			startBtn:setVisible(true);
			refreshTimesText:setVisible(false);
			changeBtn:setVisible(false);
			refreshMoney:setText(resetRmb);
		else 
			refreshCostPanel:setVisible(false);
			refreshBtn:setVisible(false);
			startBtn:setVisible(false);
			refreshTimesText:setVisible(true);
			changeBtn:setVisible(true);
			refreshTimes:setText(MaxlimitReset - limitResetCount);
		end
		
		for i,v in _G.pairs(tabAll) do 
			local cardId = v.cardId;
			local position = v.position;
			local isGet = v.isGet;
			local mType = v.mType;
			local id = v.id;
			local num = v.num;
			local star = v.star;
			local multiple = v.multiple;
			
			local itemIcon = itemIconTab[i];
			local costPanel = _G.CTypeCast:findLayout(cardLayoutTab[i], "costPanel");			
			local itemInfoPanel = _G.CTypeCast:findLayout(cardLayoutTab[i], "itemInfoPanel");
			local multipleIcon = _G.CTypeCast:findImageView(cardLayoutTab[i], "multipleIcon");
			local isGetIcon = _G.CTypeCast:findImageView(cardLayoutTab[i], "isGetIcon");
			
			_G.SuperTools():removeWidgetEffect(cardLayoutTab[i]);
			
			if state == 0 then  --翻牌未开始，全部牌显示正面
				cardLayoutTab[i]:setEnabled(false);
				costPanel:setVisible(false);
				itemIcon:setVisible(true);
				itemInfoPanel:setVisible(true);
				multipleIcon:setVisible(false);
				isGetIcon:setVisible(false);
			elseif state == 1 then 
				if isGet == 0 then   --未领取
					cardLayoutTab[i]:setEnabled(true);		
					costPanel:setVisible(true);
					itemIcon:setVisible(false);
					itemInfoPanel:setVisible(false);
					multipleIcon:setVisible(false);
					isGetIcon:setVisible(false);
					
					local costText = _G.CTypeCast:findText(costPanel, "costText");
					local costMoney = _G.CTypeCast:findText(costPanel, "costMoney");
					if turnCost > 0 then 
						costText:setVisible(true);
						costMoney:setText(turnCost);
					else
						costText:setVisible(false);
						costMoney:setText(_G.TextManager():getText("free"));
					end
					
					if _G.tonumber(nextMultiple) >= 2 then --大于2倍，显示特效
						_G.SuperTools():playUiEffectNode(40004, cardLayoutTab[i], this:getName());
					end
				elseif isGet == 1 then --已领取
					cardLayoutTab[i]:setEnabled(false);
					costPanel:setVisible(false);
					itemIcon:setVisible(true);
					itemInfoPanel:setVisible(true);
					isGetIcon:setVisible(true);
					
					if multiple == 2 then 
						multipleIcon:setVisible(true);
						multipleIcon:loadTexture(8416);
					elseif multiple == 4 then 
						multipleIcon:setVisible(true);
						multipleIcon:loadTexture(8418);
					else
						multipleIcon:setVisible(false);
					end
				end
			end
			
			--显示牌上的物品信息
			local itemId = 0;
			local photoId = 0;
			local starLv = 0;
			local name = "";
			
			if mType == 0 then -- 金币
				itemId = 8717;		
			elseif mType == 1 then -- 钻石
				itemId = 8719;					
			elseif mType == 2 then --团队经验
				itemId = 8720;					
			elseif mType == 3 then --体力
				itemId = 8718;					
			elseif mType == 4 then --道具
				itemId = id;
			elseif mType == 5 then --英雄					
				itemId = id;
			elseif mType == 8 then --刀锋币
				itemId = 8721;
			end
				
			if mType == 5 then  --英雄
				local heroSt = _G.HeroTable():getItemById(itemId);
				photoId = heroSt.photoId;
				starLv = star;
				name = heroSt.name;
			else
				local itemSt = _G.ItemTable():getItemById(itemId);
				photoId = itemSt.photoId;
				starLv = itemSt.startLv;
				name = itemSt.name;
			end
				
			local photo = _G.CTypeCast:findImageView(itemIcon, "photo");
			local kuang = _G.CTypeCast:findImageView(itemIcon, "kuang");
			local background = _G.CTypeCast:findImageView(itemIcon, "background");
			local itemNum = _G.CTypeCast:findText(itemInfoPanel, "itemNum");
			local itemName = _G.CTypeCast:findText(itemInfoPanel, "itemName");
				
			photo:loadTexture(photoId);
			kuang:loadTexture(_G.getPinjieColor(starLv));
			background:loadTexture(_G.getPinjieBackground(starLv));
			itemNum:setText("x"..num);
			itemName:setText(name)
				
			_G.print("itemId = ".. itemId , "num = "..num);
				
			local itemInfo = {};
			itemInfo.id = itemId;
			itemInfo.star = starLv;
			itemInfo.mType = mType;
			itemInfo.isGet = isGet;
			itemInfoTab[i] = itemInfo;
		end
	end
end

function tab_sortFunc(tab1, tab2)
	return tab1.position < tab2.position;
end

function onClick(_sender)
	local name = _sender:getName();
	_G.print(name .. " onClick");
	
	if fanpaiSpinePlaying == true then  --翻牌动画过程中 忽略所有点击事件 
		return;
	end
	
	if name == "refreshBtn" then 
		refresh();
	elseif name == "startBtn" then 
		fanpai_start();
	elseif name == "changeBtn" then 
		change_another_turn();
	elseif name == "ruleBtn" then 
		show_rule();
	elseif _G.string.find(name, "card") ~= nil then 
		local index = _G.string.sub(name, -1);
		index = _G.tonumber(index);
		fanpai_select(index);
	elseif _G.string.find(name, "itemIcon") ~= nil then 
		local index = _G.string.sub(name, -1);
		index = _G.tonumber(index);
		item_detail(index);
	end
end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	--_sender 对应list , _touchSender 对应点中的控件 

end

function fanpai_select( index )

	if state == 1 and itemInfoTab[index].isGet == 0 then 
		if has_enough_rmb() == false then 
			return;
		end
		
		clickIndex = index;

		cardLayoutTab[index]:setVisible(false);
		cardSpineTab[index]:setVisible(true);
		
		_G.SuperTools():displaySpine(cardSpineTab[index], "huodong_fanpai");
		fanpaiSpinePlaying = true;
		
		_G.MyTimer():registerAgent("fanpaiCmd", "send_select_cmd", this:getName(), 0.4, 1, false);
		_G.MyTimer():registerAgent("fanpaiEnd", "fanpai_spine_end", this:getName(), 0.66, 1, false);
	end
end

function send_select_cmd()
	_G.sendC2SCmd("activity:navigationUi");
	local cmd = "turnCard:select:"..clickIndex;
	_G.sendC2SCmd(cmd);
	_G.print(cmd);
end

function fanpai_spine_end()
	_G.MyTimer():unregisterAgent("fanpaiCmd", this:getName());
	_G.MyTimer():unregisterAgent("fanpaiEnd", this:getName());
	_G.SuperTools():removeSpine(cardSpineTab[clickIndex], "huodong_fanpai");
	
	fanpaiSpinePlaying = false;
	cardLayoutTab[clickIndex]:setVisible(true);
	cardSpineTab[clickIndex]:setVisible(false);
end

function all_fanpai_spine_end()
	_G.MyTimer():unregisterAgent("fanpaiEnd", this:getName());
	
	fanpaiSpinePlaying = false;
	for i=1, #cardLayoutTab do
		cardLayoutTab[i]:setVisible(true);
		cardSpineTab[i]:setVisible(false);
				
		_G.SuperTools():removeSpine(cardSpineTab[i], "huodong_fanpai");
	end
end
function item_detail( index )
	if itemInfoTab[index] ~= nil then 
		local id = itemInfoTab[index].id;
		local star = itemInfoTab[index].star;
		local mType = itemInfoTab[index].mType;
		
		_G.UIManager():FireEvent1s(_G.UE_SHOW, id, "tanchu_tips");
	end
end

function fanpai_exit()
	fanpaiSpinePlaying = false;
	clickStart = false;
	
	_G.SuperTools():removeUIEffect(this:getName());
	_G.MyTimer():unregisterAgent("fanpaiCmd", this:getName());
	_G.MyTimer():unregisterAgent("fanpaiEnd", this:getName());
	for i=1, #cardSpineTab do
		_G.SuperTools():removeSpine(cardSpineTab[i], "huodong_fanpai");
		cardLayoutTab[i]:setVisible(true);
		cardSpineTab[i]:setVisible(false);
	end
	this:close();
end

--刷新
function refresh()
	local cmd = "turnCard:refresh";
	_G.sendC2SCmd(cmd);
	_G.print(cmd);
	--_G.sendC2SCmd("activity:navigationUi");
end

-- 开始翻牌
function fanpai_start()
	clickStart = true;
	local cmd = "turnCard:start";
	_G.sendC2SCmd(cmd);
	_G.print(cmd);
	--_G.sendC2SCmd("activity:navigationUi");
end

--换一批
function change_another_turn()
	local cmd = "turnCard:reset";
	_G.sendC2SCmd(cmd);
	_G.print(cmd);
	--_G.sendC2SCmd("activity:navigationUi");
end

function has_enough_rmb()
	local rmb = _G.UserManager():getRmb();
	
	if rmb < turnCost then 
		_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("notEnoughRmb"), "", "", "tanchukuang");
		return false;
	else
		return true;
	end
end

function show_rule()
	_G.UIManager():FireEvent1s(_G.UE_SHOW, "xingyunfanpai", "tanchu_zuiqiangwangzhe_guizeshuoming");
end