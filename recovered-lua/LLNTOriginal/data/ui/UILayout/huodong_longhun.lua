local lh_list = nil
local ExchangeItemLayout = nil
local longhun_title = nil
local lh_guize_btn = nil
local lh_guize_txt = nil
local lh_count = nil
local lh_count_tips = nil
local zuan_count = nil
local lh_left_time = nil
local lh_left_time_tips = nil

local itemMsg = {}
local lh_Timer = "lh_Timer"

function init()
    rootNode = this:getLayout();
	
	lh_list = _G.CTypeCast:findListView(rootNode, "lh_List");
	longhun_title = _G.CTypeCast:findText(rootNode, "longhun_title")
	lh_guize_txt = _G.CTypeCast:findText(rootNode, "lh_guize_txt")
	lh_count_tips = _G.CTypeCast:findText(rootNode, "lh_count_tips")
	lh_count = _G.CTypeCast:findText(rootNode, "lh_count")
	zuan_count = _G.CTypeCast:findText(rootNode, "zuan_count")
	lh_left_time_tips = _G.CTypeCast:findText(rootNode, "lh_left_time_tips")
	lh_left_time = _G.CTypeCast:findText(rootNode, "lh_left_time")
	lh_guize_btn = _G.CTypeCast:findButton(rootNode, "lh_guize_btn")
	--创建右边领取列表
	local layer = _G.UIManager():getUIViewByName("Item_longhun"):getLayout():findChildByName("itemLayout");
	ExchangeItemLayout = _G.CTypeCast:cast_Layout(layer);
	
	initStaticData()
	
end

function initStaticData()
    lh_guize_btn:setEnabled(false)
	lh_guize_txt:setText(_G.TextManager():getText("yyhd_longhun_tips1"))
	lh_count_tips:setText(_G.TextManager():getText("yyhd_longhun_tips2"))
	lh_left_time_tips:setText(_G.TextManager():getText("yyhd_longhun_tips3"))
	longhun_title:setText(_G.TextManager():getText("yyhd_longhun_tips4"))
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)
    if _ue == _G.UE_SHOW then
	   -- initExchangeData();
		--this:show()
		_G.sendC2SCmd("activity:dragonSoul:openUi");
		_G.SuperTools():showDamper_Net(true);

	elseif _ue == _G.UE_HIDE then
		
	elseif _ue == _G.UE_RECEIVE_BROADCAST then
	
	elseif _ue == _G.UE_UPDATE then
		_G.SuperTools():removeAllCountDown(this:getName());
	end
end

function initExchangeData(_jsonString)
    lh_list:scrollToLeft(0, false);
    lh_list:removeAllItems();	 
	lh_list:setScrollBarOpacity(0);
	lh_list:setEnabled(true);
	_G.print("_jsonString ： ".._jsonString)
	local content =_G.cjson.decode(_jsonString);
	
	local dragonSoulNum = content["dragonSoulNum"]
	local rmb = content["rmb"]
	local countDown = content["countDown"]
    
	lh_count:setText(dragonSoulNum)
	zuan_count:setText(rmb)
	lh_left_time:setText(countDown)
	
	if countDown > 0 then 
		_G.SuperTools():createCountDown(countDown, lh_Timer, _G.UE_UPDATE, this:getName(), lh_left_time);
	else
		lh_left_time:setText(0)
	end
	
	local detailActivity = content["detailActivity"]
	
     for k,v in _G.pairs(detailActivity) do
	    local newLayout = ExchangeItemLayout:clone();
	    lh_list:pushBackCustomItem(newLayout);
		local reward_Btn = _G.CTypeCast:findButton(newLayout, "lh_reward_Btn"); 
		local reward_Btn_bg = _G.CTypeCast:findImageView(newLayout, "lh_reward_Btn_bg"); 
		--reward_Btn:setUserString("string", "exchange-"..k);
		
		local lh_exchange_count = _G.CTypeCast:findText(newLayout, "lh_exchange_count")
		lh_exchange_count:setText(_G.TextManager():getText("yyhd_longhun_tips5"))
		
		local lh_item1 = _G.CTypeCast:findLayout(newLayout, "lh_item1"); 
		local lh_item1_0 = _G.CTypeCast:findLayout(newLayout, "lh_item1_0"); 
		local lh_item2 = _G.CTypeCast:findLayout(newLayout, "lh_item2");
		
		local srcItems = v["srcItems"] 
		local msg = getItemMsg(srcItems)
		
		for a, b in _G.pairs(msg) do
		    if a == 1 then
			    local item_pic1 = _G.CTypeCast:findImageView(newLayout,"item_pic1")
				local item_name1 = _G.CTypeCast:findText(newLayout, "item_name1")
				local item_num1 = _G.CTypeCast:findText(newLayout, "item_num1")
				local item_k1 = _G.CTypeCast:findImageView(newLayout, "item_k1")
				local item_bg1 = _G.CTypeCast:findImageView(newLayout, "item_bg1")
				item_pic1:loadTexture(b.photoId)
				item_name1:setText(b.name)
				item_num1:setText("x"..b.num)
				item_k1:loadTexture(b.kuangIcon)
				item_bg1:loadTexture(b.bgIcon)
				lh_item1:setUserString("string",b.itemUserString)
			else
			    local item_pic1_0 = _G.CTypeCast:findImageView(newLayout,"item_pic1_0")
				local item_name1_0 = _G.CTypeCast:findText(newLayout, "item_name1_0")
				local item_num1_0 = _G.CTypeCast:findText(newLayout, "item_num1_0")
				local item_k1_0 = _G.CTypeCast:findImageView(newLayout, "item_k1_0")
				local item_bg1_0 = _G.CTypeCast:findImageView(newLayout, "item_bg1_0")
				item_pic1_0:loadTexture(b.photoId)
				item_name1_0:setText(b.name)
				item_num1_0:setText("x"..b.num)
				item_k1_0:loadTexture(b.kuangIcon)
				item_bg1_0:loadTexture(b.bgIcon)
				lh_item1_0:setUserString("string",b.itemUserString)
			end
		end
		
		if #msg == 1 then
		     lh_item1_0:setVisible(false)
			 lh_item1:setPosition(_G.Vec2(128.95,432.19))
		end
		
		local targetItems = v["targetItems"] 
		local targetMsg = getItemMsg(targetItems)
		for a, b in _G.pairs(targetMsg) do
		    if a == 1 then
			    local item_pic2 = _G.CTypeCast:findImageView(newLayout,"item_pic2")
				local item_name2 = _G.CTypeCast:findText(newLayout, "item_name2")
				local item_num2 = _G.CTypeCast:findText(newLayout, "item_num2")
				local item_k2 = _G.CTypeCast:findImageView(newLayout, "item_k2")
				local item_bg2 = _G.CTypeCast:findImageView(newLayout, "item_bg2")
				item_pic2:loadTexture(b.photoId)
				item_name2:setText(b.name)
				item_num2:setText("x"..b.num)
				item_k2:loadTexture(b.kuangIcon)
				item_bg2:loadTexture(b.bgIcon)
				lh_item2:setUserString("string",b.itemUserString)
			else
			
			end
		end
		
		local actId = v["id"]
		local count = v["count"] --已经兑换次数
		local times = v["times"] --总次数
		
		local leftTimes = times - count
		
		local reward_num = _G.CTypeCast:findText(newLayout, "reward_num")
		reward_num:setText(leftTimes.."/"..times)
		reward_Btn:setUserString("string", "exchange-"..actId);
		if leftTimes == 0 then
			reward_Btn:setEnabled(false)
			reward_Btn:setColor(_G.Color3B.GRAY);
			reward_Btn_bg:setColor(_G.Color3B.GRAY);
		else
			reward_Btn:setEnabled(true)
			reward_Btn:setColor(_G.Color3B.WHITE);
			reward_Btn_bg:setColor(_G.Color3B.WHITE);
		end
	 end
      --lh_list:jumpToLeft()
	lh_list:setScrollBarOpacity(0);	
	if (this:isShow() == false) then 
		this:show()
	end	
end

function getItemMsg(_items)

	itemMsg = {}
    for a,b in _G.pairs(_items) do

		local Type = b["t"];
		local ItemId = b["id"];
		local starLv = b["s"];
		local num = b["v"];
    
		local itemBase;
		local photoId;
		local name;
	    local kuangIcon
		local bgIcon;
		local itemUserString;
	    itemMsg[a] = {}
	
		if 0 == Type then  															--金币
			itemBase = _G.ItemTable():getItemById("8717");	
			ItemId = "8717"
			photoId = itemBase.photoId
			name = itemBase.name 
		elseif 1 == Type then 														--钻石
			itemBase = _G.ItemTable():getItemById("8719");
			ItemId = "8719"
			photoId = itemBase.photoId
			name = itemBase.name
		elseif 4 == Type then 														--道具
			itemBase = _G.ItemTable():getItemById(ItemId);
			photoId = itemBase.photoId
			name = itemBase.name
		elseif 5 == Type then 														--英雄
			local heroData = _G.HeroTable():getItemById(ItemId);
			name = heroData.name;
			photoId =  heroData.photoId;
			itemUserString = "item-"..ItemId.."-"..starLv
		elseif 8 == Type then 														--徽章
			itemBase = _G.ItemTable():getItemById("8721");
			ItemId = "8721";
			photoId = itemBase.photoId
			name = itemBase.name
		elseif 18 == Type then 														--龙魂
			--itemBase = _G.ItemTable():getItemById("8721");
			--ItemId = "8721";
			photoId = "30019"
			name = _G.TextManager():getText("yyhd_longhun_tips6")
		end
		
		if Type ~= 5 and Type ~= 18 then 															--除了英雄类 龙魂 其他统一处理
			starLv = itemBase.startLv;
			itemUserString = "item-"..ItemId
		end
		if Type~= 5 then
			--itemUserString = "item-"..ItemId
		end
		kuangIcon = _G.getPinjieColor(starLv);
		bgIcon = _G.getPinjieBackground(starLv);
		
		itemMsg[a].photoId = photoId
		itemMsg[a].name = name
		itemMsg[a].num = num
		itemMsg[a].kuangIcon = kuangIcon
		itemMsg[a].bgIcon = bgIcon
		itemMsg[a].itemUserString = itemUserString
	end
	return itemMsg
end

function onClick(_sender)

	 local name = _sender:getName();
	 if name == "lh_back_main" then
	     local srcUIName = this:getUserString("SrcUIName", true);
	     _G.UIManager():FireEvent(_G.UE_SHOW, srcUIName);
		 this:close();
	 elseif name == "lh_chongzhi_btn" then
	     _G.UIManager():FireEvent(_G.UE_SHOW, "chongzhi");
	 end
     
end

function onLoadJson(_result, _jsonString)
	if(_jsonString == nil) then
		_G.print("json is null");
		return;
	end

	if(_G.Common:isEmpty(_jsonString)) then 
		_G.print("json is empty")
		return;
	end
	initExchangeData(_jsonString);													
end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	--_sender 对应list , _touchSender 对应点中的控件 
	local name = _sender:getName();
	_G.print("========================name:"..name);
	if name == "lh_List" then
	     local str = _touchSender:getUserString("string")
	     _G.print("========================_touchSender:".._touchSender:getUserString("string"));
		local rewardsNameArr = _G.split(str, "-");
		if rewardsNameArr ~= nil and rewardsNameArr[1] == "exchange" then
			_G.sendC2SCmd("activity:dragonSoul:changeReward:"..rewardsNameArr[2])
		elseif rewardsNameArr ~= nil and rewardsNameArr[1] == "item" then
			if rewardsNameArr[3] == nil then
				_G.UIManager():FireEvent1s(_G.UE_SHOW, rewardsNameArr[2], "tanchu_tips");
			else
				_G.UIManager():FireEvent2s(_G.UE_SHOW, rewardsNameArr[2],rewardsNameArr[3], "tanchu_tips");
			end
		end
	end
end

