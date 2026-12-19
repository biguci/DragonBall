
local shopType = nil
local goodsId = nil
local mShopType
local mGoodsId
local mItemNum
local mMaxNum = 0
local mItemId

local mTotalCost
local mMoney
local costType
local shopItem
local suitRemark = nil
local starLv;
local ballList = {};

local debrisNum = 0  --万能碎片数量

function init()
	local rootNode = this:getLayout();

	goumai_duoge_item_panel = _G.CTypeCast:findLayout(rootNode, "goumai_duoge_item_panel");
	buy_mType_icon = _G.CTypeCast:findImageView(rootNode, "buy_mType_icon");
	tck_goumai_buyMoney = _G.CTypeCast:findTextBMFont(rootNode, "tck_goumai_buyMoney"); 
	tck_goumai_bg = _G.CTypeCast:findImageView(rootNode, "tck_goumai_bg");
	tck_goumai_icon = _G.CTypeCast:findImageView(rootNode, "tck_goumai_icon");
	tck_goumai_kuang = _G.CTypeCast:findImageView(rootNode, "tck_goumai_kuang");
	buy_num_background = _G.CTypeCast:findImageView(rootNode, "buy_num_background");
	tck_goumai_buyNum = _G.CTypeCast:findText(rootNode, "tck_goumai_buyNum"); 
	tck_goumai_reduceBtn = _G.CTypeCast:findButton(rootNode, "tck_goumai_reduceBtn");
	tck_goumai_addBtn = _G.CTypeCast:findButton(rootNode, "tck_goumai_addBtn");
	tck_goumai_addBtn2 = _G.CTypeCast:findButton(rootNode, "tck_goumai_addBtn2");
	tck_goumai_reduceBtn2 = _G.CTypeCast:findButton(rootNode, "tck_goumai_reduceBtn2");
	tck_goumai_useRemark = _G.CTypeCast:findText(rootNode, "tck_goumai_useRemark");
	tck_goumai_Remark = _G.CTypeCast:findText(rootNode, "tck_goumai_Remark");
	tck_goumai_name =  _G.CTypeCast:findText(rootNode, "tck_goumai_name");
	tck_goumai_hasNum = _G.CTypeCast:findText(rootNode, "tck_goumai_hasNum");
	tck_goumai_buyNum2 = _G.CTypeCast:findText(rootNode, "tck_goumai_buyNum2");
	shangdian_buy_btn = _G.CTypeCast:findButton(rootNode, "shangdian_buy_btn");
	goumai_duoge_equip_panel = _G.CTypeCast:findLayout(rootNode, "goumai_duoge_equip_panel");
	costType_icon = _G.CTypeCast:findImageView(rootNode, "costType_icon");
	tck_goumai_buyMoney2 = _G.CTypeCast:findTextBMFont(rootNode, "tck_goumai_buyMoney2"); 
	tck_goumai_bg2 = _G.CTypeCast:findImageView(rootNode, "tck_goumai_bg2"); 
	tck_goumai_icon2 = _G.CTypeCast:findImageView(rootNode, "tck_goumai_icon2"); 
	tck_goumai_kuang2 = _G.CTypeCast:findImageView(rootNode, "tck_goumai_kuang2"); 
	tck_goumai_desc2 = _G.CTypeCast:findText(rootNode, "tck_goumai_desc2");
	tck_goumai_name2 = _G.CTypeCast:findText(rootNode, "tck_goumai_name2");
	equip_buy_num2 = _G.CTypeCast:findTextBMFont(rootNode, "equip_buy_num2");
	shangdian_buy_btn2 = _G.CTypeCast:findButton(rootNode, "shangdian_buy_btn2");
	tck_goumai_useRemark2 = _G.CTypeCast:findText(rootNode, "tck_goumai_useRemark2");
	tck_goumai_suitRemark2 = _G.CTypeCast:findText(rootNode, "tck_goumai_suitRemark2");
	bugzhuanbei_list1 = _G.CTypeCast:findListView(rootNode, "bugzhuanbei_list1");
	bugzhuanbei_list2 = _G.CTypeCast:findScrollView(rootNode, "bugzhuanbei_list2");
	bug_txt1 = _G.CTypeCast:findText(rootNode, "bug_txt1");
	bug_txt2 = _G.CTypeCast:findText(rootNode, "bug_txt2");
	bug_txt3 = _G.CTypeCast:findText(rootNode, "bug_txt3");
	bug_txt4 = _G.CTypeCast:findText(rootNode, "bug_txt4");

	bug_txt1:setString(_G.TextManager():getText("goumai_bug"))
	bug_txt2:setString(_G.TextManager():getText("goumai_count"))
	bug_txt3:setString(_G.TextManager():getText("goumai_bug"))
	bug_txt4:setString(_G.TextManager():getText("goumai_count"))

	suitRemark = _G.RichText:create(tck_goumai_suitRemark2);
	for i=1,7 do
		ballList[i] = _G.CTypeCast:findImageView(rootNode, "equipStarIcon"..i);
	--[[	ballList[2] = _G.CTypeCast:findImageView(rootNode, "equipStarIcon2");
		ballList[3] = _G.CTypeCast:findImageView(rootNode, "equipStarIcon3");
		ballList[4] = _G.CTypeCast:findImageView(rootNode, "equipStarIcon4");
		ballList[5] = _G.CTypeCast:findImageView(rootNode, "equipStarIcon5");
		ballList[6] = _G.CTypeCast:findImageView(rootNode, "equipStarIcon6");
		ballList[7] = _G.CTypeCast:findImageView(rootNode, "equipStarIcon7");]]
	end	
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)

	if _ue == _G.UE_SHOW then
		this:show();
		shopType = _G.tonumber(_arg0);
		goodsId = _G.tonumber(_arg1)
		_G.print("shoptype......"..shopType)
		_G.print("goodsId......"..goodsId)
		tck_goumai_initData(shopType, goodsId)
		equip_buy_num2:setText("1")
		costType_icon:loadTexture("5203")
		bugzhuanbei_list1:jumpToTop()
		bugzhuanbei_list2:scrollToTop(0,false)
		buy_mType_icon:setScale(1.0)
		if costType == 1 then
			buy_mType_icon:loadTexture("5044")
			costType_icon:loadTexture("5044")
 		elseif costType == 2 then
 			buy_mType_icon:loadTexture("5030")
 			costType_icon:loadTexture("5030")
 		elseif 	costType == 3 then 
 			buy_mType_icon:loadTexture("5264")
 			costType_icon:loadTexture("5264")
 		elseif 	costType == 5 then 
 			buy_mType_icon:loadTexture("5286")
 			costType_icon:loadTexture("5286")	
 		elseif costType == 9 then 
 			buy_mType_icon:loadTexture("5087")	
 			costType_icon:loadTexture("5087")
 		elseif 	costType == 10 then 
 			buy_mType_icon:loadTexture("5510")
 			costType_icon:loadTexture("5510")	
 		elseif costType == 11 then
 			buy_mType_icon:loadTexture("5612")
 			costType_icon:loadTexture("5612")
 		elseif costType == 12 then
 			buy_mType_icon:loadTexture("30046")
 			buy_mType_icon:setScale(0.5)
			debrisNum = _arg2
			_G.print("debrisNum : "..debrisNum)
 			--costType_icon:loadTexture("5612")			
 		elseif costType == 8 then
 			buy_mType_icon:loadTexture("5263")
 			costType_icon:loadTexture("5263")
 		elseif costType == 13 then
 			buy_mType_icon:loadTexture("30076")
 			costType_icon:loadTexture("30076")
 			buy_mType_icon:setScale(0.6)
 			costType_icon:setScale(0.6)
		end
		if shopType == 1 or shopType == 8 or shopType == 2 then
			--goumai_duoge_item_panel:setVisible(true)
			--goumai_duoge_equip_panel:setVisible(false)
		elseif shopType == 5  then
			--goumai_duoge_item_panel:setVisible(false)
			--goumai_duoge_equip_panel:setVisible(true)
		end	
	elseif _ue == _G.UE_HIDE then
		this:hide();
	elseif _ue == _G.UE_RECEIVE_BROADCAST then

	elseif _ue == _G.UE_UPDATE then
		mMoney = _G.UserManager():getMoney(); 	
	end

end

function onLoadJson(_result, _jsonString)

end

function onClick(_sender)
	local name = _sender:getName();
	
	if name == "goumai_bg" then
		this:hide();

	elseif name == "tck_goumai_addBtn"	then
		mItemNum = mItemNum + 1;
		if mMaxNum > 0 and mItemNum > mMaxNum then mItemNum = mMaxNum; end
		tck_goumai_itemNums()
	elseif name == "tck_goumai_addBtn2"	then
		mItemNum = mItemNum + 10;
		if mMaxNum > 0 and mItemNum > mMaxNum then mItemNum = mMaxNum; end
		tck_goumai_itemNums()
	elseif name == "tck_goumai_reduceBtn"	then
		if mItemNum <= 1 then
			return;
		end
	
		mItemNum = mItemNum - 1;
		tck_goumai_itemNums()
	elseif name == "tck_goumai_reduceBtn2"	then
		if mItemNum <= 1 then
			return;
		end
	
		mItemNum = mItemNum - 10;
		if mItemNum < 1 then
			mItemNum = 1;
		end	
		tck_goumai_itemNums()

	
	elseif name == "shangdian_buy_btn" then
		buy_Btn_onClick()

	elseif name == "shangdian_buy_btn2"	then 
		buy_Btn_onClick()

	end	

end

function buy_Btn_onClick()
	_G.print("mMoney....:"..mMoney.."mTotalCost....:"..mTotalCost.."costType.....:"..costType)
		
		if costType == 12 then
			--[[
			local mMoney = 0;
			_G.BagManager():calculateAllItem(_G.ITEM_TYPE_CONSUME)
			local size = _G.BagManager():getItemByTypeSize();
			for i=0,size-1 do
				local itemSt = _G.BagManager():getItemByIndex(i);--获取背包列表中的物品信息	
				local itemBase = itemSt.baseData           --获取物品基础属性
				local itemId = itemBase.id;
				if itemId == 8160 then -- -- 万能碎片		
					mMoney = mMoney + itemSt.num;
					--break;
				end			
			end
			]]
			if debrisNum < mTotalCost then
				local content = _G.TextManager():getText("yzwdh_tips_1")	--万能碎片
            	_G.UIManager():FireEvent3s(_G.UE_SHOW, content, "", "", "tanchukuang");  --二次确认框
				return;	
			end
			
			--local msg = "pvp:universePvp:buyGoods:"..mShopType..":"..mGoodsId..":"..mItemNum;
			local msg = "shop:buy:"..mShopType..":"..mGoodsId..":"..mItemNum;  --改成和其他商店一样
			_G.CPacketManager:sendC2SCmd(msg);
			_G.print("send......"..msg)	
			_G.CPacketManager:sendC2SCmd("shop:open:"..mShopType);
			this:hide()
			return
		end
	 	if costType == 9 then -- 英雄徽章--他是个道具，还得去背包检索，坑爹
	 		local mMoney = 0;
			_G.BagManager():calculateAllItem(_G.ITEM_TYPE_CONSUME)
			local size = _G.BagManager():getItemByTypeSize();
			for i=0,size-1 do
				local itemSt = _G.BagManager():getItemByIndex(i);--获取背包列表中的物品信息	
				local itemBase = itemSt.baseData           --获取物品基础属性
				local itemId = itemBase.id;
				if itemId == 8897 then -- -- 是英雄徽章		
					mMoney = mMoney + itemSt.num;
					--break;
				end			
			end
			if mMoney < mTotalCost then
				local content = _G.TextManager():getText("yxhz")	--英雄徽章
            	_G.UIManager():FireEvent3s(_G.UE_SHOW, content, "", "", "tanchukuang");  --二次确认框
				return;	
			end	
		else		
			if mMoney < mTotalCost then
				if costType == 1 then -- 游戏币
					local content = _G.TextManager():getText("money")
					_G.UIManager():FireEvent3s(_G.UE_SHOW, content, "", "goldFinger:openUi", "tanchukuang");  --二次确认框
					return;
				elseif costType == 2 then -- 钻石
					local content = _G.TextManager():getText("rmb")	--钻石不足
	            	_G.UIManager():FireEvent3s(_G.UE_SHOW, content, "", "pay:openUi", "tanchukuang");  --二次确认框
					return;
				elseif costType == 6 then -- 魂匣币
					local content = _G.TextManager():getText("hxb")	--魂匣币不足
	            	_G.UIManager():FireEvent3s(_G.UE_SHOW, content, "", "", "tanchukuang");  --二次确认框
					return;
				elseif costType == 4 then -- 徽章
					local content = _G.TextManager():getText("hz")	--徽章
	            	_G.UIManager():FireEvent3s(_G.UE_SHOW, content, "", "", "tanchukuang");  --二次确认框
					return;
				elseif costType == 5 then -- 徽章
					local content = _G.TextManager():getText("lmb")	--徽章
	            	_G.UIManager():FireEvent3s(_G.UE_SHOW, content, "", "", "tanchukuang");  --二次确认框
					return;	
				elseif costType == 3 then -- 竞技场
					local content = _G.TextManager():getText("yzhb")	--斗士币不足
	            	_G.UIManager():FireEvent3s(_G.UE_SHOW, content, "", "", "tanchukuang");  --二次确认框
					return;
				elseif costType == 8 then -- 虚空币
					local content = _G.TextManager():getText("xkb")	--虚空币不足
	            	_G.UIManager():FireEvent3s(_G.UE_SHOW, content, "", "", "tanchukuang");  --二次确认框
	            	return;	
	           	elseif costType == 10 then -- 和平勋章
					local content = _G.TextManager():getText("peacehz")	--和平勋章不足
	            	_G.UIManager():FireEvent3s(_G.UE_SHOW, content, "", "", "tanchukuang");  --二次确认框
	            	return;			
	            elseif costType == 11 then -- 探索积分
					local content = _G.TextManager():getText("tansuoscore")	--探索积分不足
	            	_G.UIManager():FireEvent3s(_G.UE_SHOW, content, "", "", "tanchukuang");  --二次确认框
	            	return;		
				end
			end
		end	
		local msg = "shop:buy:"..mShopType..":"..mGoodsId..":"..mItemNum;
		_G.CPacketManager:sendC2SCmd(msg);
		_G.print("send......"..msg)	
		--if mShopType == 8 or mShopType == 5 or mShopType == 2 then
			_G.CPacketManager:sendC2SCmd("shop:open:"..mShopType);
		--end
		this:hide();
		
end	


function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	--_sender 对应list , _touchSender 对应点中的控件 

end

function tck_goumai_itemNums()
	
	tck_goumai_totalMoney();
	
	tck_goumai_buyNum:setText(""..mItemNum);--购买数量
	tck_goumai_buyNum2:setText(""..mItemNum);--购买数量2
	tck_goumai_buyMoney:setText(mTotalCost);--总价格
	tck_goumai_buyMoney2:setText(mTotalCost);		
end

function tck_goumai_totalMoney()
	local costMoney = shopItem:getPrice()
	local costTotal = mItemNum*costMoney -- 总共需花费

	mTotalCost = costTotal
end


function tck_goumai_initData(shopType, goodsId)
	-- body
	mShopType = shopType
	mGoodsId = goodsId
	_G.print("tck_goumai_initData")
	shopItem = _G.ShopManager():getShopItem(shopType, goodsId);
	if shopItem == nil then
		-- this:showLog("--- shopItem == nil")
	end

	local itemId = shopItem:getItemId()
	_G.print("itemId......"..itemId)
	mItemId = itemId
	local buyNum = shopItem:getNum()
	mItemNum = buyNum
	costType = shopItem:getCostType()
	
	local itemNumsType = 0;
	mMaxNum = mItemNum+0;
	if mMaxNum <= 0 then mMaxNum = 0; end
	if mItemNum+0 <= 0 or mItemNum+0 > 1 then
		itemNumsType = 1;
		mItemNum = 1;
	end
	
	tck_goumai_itemNums();

	local item = _G.BagManager():getItem(itemId);--获取背包列表中的物品信息
	local tmpNum = 0;
	if item ~= nil then
		tmpNum = item.num
	end
	_G.print("tmpNum......"..tmpNum)
	tck_goumai_hasNum:setText(_G.TextManager():getText2("have",tmpNum));--描述

	local itemBase = _G.ItemTable():getItemById(itemId);--获取物品基础属性
	local photoId = itemBase.photoId;
	local name = itemBase.name;
	local userRemark = itemBase.useRemark;
	local descr = itemBase.description;
	--local frameIcon = getItemFrame(itemBase)
	starLv = itemBase.startLv;
	local kuangId = _G.getPinjieColor(starLv);
	local bgId = _G.getPinjieBackground(starLv);
	local itemType = itemBase.category1;
	local suitId = itemBase.suitId
	local suitDesc = _G.equip_suit_text(suitId, 0);

	local needCost = 0
	--iconType : 1 //游戏币 2 //钻石币 3 //竞技场币 4 //刀锋币 5 //兄弟币 6 //魂匣币
	if costType == 1 then -- 游戏币
		needCost = _G.UserManager():getMoney(); --玩家金币
	elseif costType == 2 then -- 钻石
		needCost = _G.UserManager():getRmb(); --玩家钻石

	elseif costType == 3 then   --竞技场货币，斗士币
		needCost = _G.UserManager():getArenaPoint(); --玩家斗士币

	elseif 	costType == 4 then -- 刀锋币
		needCost = _G.UserManager():getBladePoint()  --玩家刀锋币
		buy_mType_icon:loadTexture("5203")
 		costType_icon:loadTexture("5203")
	elseif 	costType == 5 then -- 联盟币
		needCost = _G.UserManager():getUnionRmb()  --联盟币	
	elseif 	costType == 10 then -- 和平勋章
		needCost = _G.UserManager():getPeaceMedal()  --和平勋章		
	elseif costType == 8 then  -- 虚空积分
		needCost = _G.UserManager():getManorIntegral()  --虚空积分		
	elseif costType == 11 then  -- 探索积分
		needCost = _G.UserManager():getTansuoScore()  --探索积分			
	end	
	mMoney = needCost;
	_G.print("mMoney....."..mMoney)
	if itemType == 1 or itemType == 5 or itemType == 8 then
		goumai_duoge_item_panel:setVisible(true)
		goumai_duoge_equip_panel:setVisible(false)
		tck_goumai_name:setText(name);
		tck_goumai_icon:loadTexture(photoId);--装备icon
		tck_goumai_bg:loadTexture(bgId)	
		tck_goumai_kuang:loadTexture(kuangId)
		if itemNumsType == 1 then
			tck_goumai_addBtn:setVisible(true);
			tck_goumai_addBtn2:setVisible(true);
			tck_goumai_reduceBtn:setVisible(true);
			tck_goumai_reduceBtn2:setVisible(true);
			tck_goumai_buyNum:setVisible(true);		
			tck_goumai_useRemark:setText(userRemark);--使用描述
			tck_goumai_Remark:setText(descr)  --描述
			tck_goumai_Remark:setVisible(true)
		else
			tck_goumai_addBtn:setVisible(false);
			tck_goumai_addBtn2:setVisible(false);
			tck_goumai_reduceBtn:setVisible(false);
			tck_goumai_reduceBtn2:setVisible(false);
			tck_goumai_buyNum:setVisible(false);
			buy_num_background:setVisible(false)
			tck_goumai_useRemark:setText(userRemark);--使用描述
			tck_goumai_Remark:setVisible(false)
		end		
		
		
	else
		goumai_duoge_item_panel:setVisible(false)
		goumai_duoge_equip_panel:setVisible(true)
		tck_goumai_name2:setText(name);
		tck_goumai_icon2:loadTexture(photoId);--装备icon
		tck_goumai_bg2:loadTexture(bgId)
		tck_goumai_kuang2:loadTexture(kuangId)
		tck_goumai_desc2:setText(descr);--描述	
		tck_goumai_useRemark2:setText(userRemark)
		tck_goumai_totalMoney();
		suitRemark:setText(suitDesc)
		bugzhuanbei_list2:setInnerContainerSize(suitRemark:getContentSize());
		for i = 1, #ballList do
			if i <= starLv then
				ballList[i]:loadTexture("5005");
			else
				ballList[i]:loadTexture("5006");
			end
		end
		if (suitRemark:getContentSize().height < bugzhuanbei_list2:getInnerContainerSize().height) then 
			tck_goumai_suitRemark2:setPositionXY(0, bugzhuanbei_list2:getInnerContainerSize().height - suitRemark:getContentSize().height);
		else
			tck_goumai_suitRemark2:setPositionXY(0, 0);
		end
		tck_goumai_buyMoney:setText(""..mTotalCost);		

	end
	if costType == 12 then
		tck_goumai_addBtn:setVisible(false);
		tck_goumai_addBtn2:setVisible(false);
		tck_goumai_reduceBtn:setVisible(false);
		tck_goumai_reduceBtn2:setVisible(false);
		tck_goumai_buyNum:setVisible(false);
		buy_num_background:setVisible(false)
	end
end