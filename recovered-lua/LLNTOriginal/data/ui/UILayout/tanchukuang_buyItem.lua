local ItemLayout = nil
local cardId = -1
local buyType = -1 --1推荐 2限时 3新品 4超值 5专属 6热卖 7即将上架 8过时
local buyPrice = -1 --价格
local itemListView = nil
local outSale_tips = nil
local outSale_time = nil
local buyItemTitle = nil
local buyLimit = nil
local libao_txt = nil
local buyTips = nil
local buyBtnTxt = nil
local buyBtn = nil
local buySoldOut = nil
local resTime_timer = "resTime_timer"
local canBuy = -3
local leftCount = 0 --剩余购买次数
local itemName = ""

function init()
	local rootNode = this:getLayout();
	local layer = _G.UIManager():getUIViewByName("item_buyItem"):getLayout():findChildByName("itemLayout");
	ItemLayout = _G.CTypeCast:cast_Layout(layer);
  
	itemListView = _G.CTypeCast:findListView(rootNode, "itemListView");
	outSale_tips = _G.CTypeCast:findText(rootNode, "outSale_tips");
	outSale_time = _G.CTypeCast:findText(rootNode, "outSale_time");
	buyItemTitle = _G.CTypeCast:findText(rootNode, "buyItemTitle");
	buyLimit = _G.CTypeCast:findText(rootNode, "buyLimit");
	libao_txt = _G.CTypeCast:findText(rootNode, "libao_txt");
	buyTips = _G.CTypeCast:findText(rootNode, "buyTips");
	buyBtnTxt = _G.CTypeCast:findText(rootNode, "buyBtnTxt");
	buySoldOut = _G.CTypeCast:findText(rootNode, "buySoldOut");
	buyBtn = _G.CTypeCast:findButton(rootNode, "buyBtn");
	
	buyTips:setString(_G.TextManager():getText("chongzhi_buyItem_limitTips"))
	buySoldOut:setString(_G.TextManager():getText("zhujiemian_shangdiansoldOut"))
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)

	if _ue == _G.UE_SHOW then
		cardId = _arg0
		buyType = _arg1
		buyPrice = _arg2
		local cmd = "itemShop:showItem:"..cardId
		_G.sendC2SCmd(cmd);
	elseif _ue == _G.UE_HIDE then
		this:hide();
	end

end

function onLoadJson(_result, _jsonString)
	if _jsonString == nil then
		return
	end
	
	_G.print("---buyItem_onLoadJson - ".._jsonString);
	initData(_jsonString)
	this:show()
end

function initData(_jsonString)
	_G.SuperTools():removeCountDown(resTime_timer, this:getName());
	itemListView:removeAllItems();
	itemListView:jumpToTop();
	local content =_G.cjson.decode(_jsonString);
	local items = content["items"]
	--[[
	canBuy  //购买资格提示
		 * -2 需要永久卡资格
		 * -1 需要普通月卡资格
		 * 0 没有次数
		 * 1-16 对应的VIP等级资格
		 * -3可以购买
		 ]]
	canBuy = content["canBuy"]
	local level = content["level"] -- 对应canBuy的条件
	local buyCount = content["buyCount"] -- 每天限购次数
	local count = content["count"] -- 每天已购买次数
	itemName = content["giftName"] -- 礼包名
	local resTime = content["resTime"] --礼包距离下架的时间  毫秒      -1已过期
	buyItemTitle:setString(itemName)
	
	if buyCount > 0 then
		leftCount = buyCount - count
		buyLimit:setString(_G.TextManager():getText2("chongzhi_buyItem_limit",leftCount.."/"..buyCount))
		buyLimit:setVisible(true)
	else
		leftCount = -1
		buyLimit:setVisible(false)
	end
		
	if canBuy ~= -3 then
		buyTips:setVisible(true)
		outSale_tips:setVisible(false)
		outSale_time:setVisible(false)
			
		if buyType == 7 then
			buyBtnTxt:setString(_G.TextManager():getText("chongzhi_buyItem_weishangjia"))
			outSale_tips:setVisible(true)
			outSale_time:setVisible(true)
			outSale_tips:setString(_G.TextManager():getText("chongzhi_buyItem_shangjia"))
			if resTime > 0 then
				_G.SuperTools():createCountDown(resTime / 1000, resTime_timer, _G.UE_UPDATE, this:getName(), outSale_time);
			end
		else
			buyBtnTxt:setString(_G.TextManager():getText("chongzhi_buyItem_goumai"))
		end
	else
		buyTips:setVisible(false)
		outSale_tips:setVisible(true)
		outSale_time:setVisible(true)
			
		buyBtnTxt:setString("￥"..buyPrice)
		outSale_tips:setString(_G.TextManager():getText("chongzhi_buyItem_xiajia"))
		if resTime > 0 then
			_G.SuperTools():createCountDown(resTime / 1000, resTime_timer, _G.UE_UPDATE, this:getName(), outSale_time);
		end
	end
		
	if leftCount == 0 then
		buySoldOut:setVisible(true)
		buyBtnTxt:setVisible(false)
		buyBtn:setEnabled(false)
		buyTips:setVisible(false)
		_G.SuperTools():batchSetColor(buyBtn, _G.Color3B.GRAY);
	else
		buySoldOut:setVisible(false)
		buyBtnTxt:setVisible(true)
		buyBtn:setEnabled(true)
		_G.SuperTools():batchSetColor(buyBtn, _G.Color3B.WHITE);
	end
		
	if level == -2 then
		--用久卡
		libao_txt:setString(_G.TextManager():getText("chongzhi_buyItem_yongjiuka"))
	elseif level == -1 then
		--月卡
		libao_txt:setString(_G.TextManager():getText("chongzhi_buyItem_yueka"))
	elseif level == 0 then
		--没限制
		libao_txt:setString(_G.TextManager():getText("chongzhi_buyItem_libaoTxt"))
	else
		--vip用户
		libao_txt:setString(_G.TextManager():getText2("chongzhi_buyItem_vip",""..level))
	end
	
	for k,v in _G.pairs(items)  do
		local needItem = ItemLayout:clone();
		itemListView:pushBackCustomItem(needItem)
		
		local item_icon = _G.CTypeCast:findImageView(needItem, "item_icon");
		local item_bg = _G.CTypeCast:findImageView(needItem, "item_bg");
		local item_num = _G.CTypeCast:findText(needItem, "item_num");
		local item_name = _G.CTypeCast:findText(needItem, "item_name");
		local item_kuang = _G.CTypeCast:findImageView(needItem, "item_kuang");

		local itemId = v.id
		local star = v.s
		local num = v.v
		local type1 = v.t
		local itemBase = nil
		if type1 == 0 then
			itemId = 8717
			itemBase = _G.ItemTable():getItemById(itemId);--获取物品基础属性
			star = itemBase.startLv
		elseif type1 == 1 then
			itemId = 8719
			itemBase = _G.ItemTable():getItemById(itemId);--获取物品基础属性
			star = itemBase.startLv
		else
			itemBase = _G.ItemTable():getItemById(itemId);--获取物品基础属性
		end
		
		
		local photoId = itemBase.photoId
		local name		= itemBase.name
		item_icon:loadTexture(photoId)
		item_kuang:loadTexture(_G.getPinjieColor(star))
		item_bg:loadTexture(_G.itemBackgroundMap[star])
		item_num:setString("x"..num)
		item_name:setString(name)
		item_icon:setUserString("itemId",""..itemId)
	end
end

function onClick(_sender)
	local name = _sender:getName();
	if name == "buyItemPanel" or name == "btn_close" then
		this:hide()
	elseif name == "buyBtn" then
		if canBuy ~= -3 then
			noBuy_go()
		else
			buy_go()
		end
		
	end
end

function noBuy_go()
	--不能购买
	_G.print("noBuy_go")
	if buyType == 7 then
		_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("chongzhi_buyItem_tck_weishangjia"), "", "", "tanchukuang");
		this:hide()
		return
	end
	if buyType == 8 then
		_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("chongzhi_buyItem_tck_xiajia"), "", "", "tanchukuang");
		this:hide()
		return
	end
	_G.UIManager():FireEvent(_G.UE_SHOW,"chongzhi")
	this:hide()
end

function buy_go()
	--发起购买
	_G.print("buy_go")
	_G.sendC2SCmd("gm:testpay:"..cardId)	-- server rieng: mua truc tiep, khong qua SDK nap the
	
	--_G.ThirdPlatformManager():recharge(""..cardId, itemName, buyPrice, 1, "extraMsg");
	this:hide()
end
function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	--_sender 对应list , _touchSender 对应点中的控件 
	local name = _touchSender:getName();
	_G.print("========================name:"..name);
	if (name == "item_icon") then
		local itemId = _touchSender:getUserString("itemId")
		_G.UIManager():FireEvent1s(_G.UE_SHOW, itemId, "tanchu_tips");
	end
end
