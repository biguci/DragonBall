local bagId = -1;         --出售物品id
local selectNum = -1;     --当前出售数量
local unitPrice = -1;     --物品单价
local maxNum = -1;        --可出售最大数量

local icon;
local kuang;
local background;
local propsName;
local propsNum;
local price;
local sellNum;
local totalPrice;
local increaseBtn;
local decreaseBtn;

function init()
	local rootNode = this:getLayout();

	icon = _G.CTypeCast:findImageView(rootNode, "icon");
	kuang = _G.CTypeCast:findImageView(rootNode, "kuang");
	background = _G.CTypeCast:findImageView(rootNode, "background");
	propsName = _G.CTypeCast:findText(rootNode, "propsName");
	propsNum = _G.CTypeCast:findText(rootNode, "propsNum");
	price = _G.CTypeCast:findText(rootNode, "price");
	sellNum = _G.CTypeCast:findText(rootNode, "sellNum");
	totalPrice = _G.CTypeCast:findText(rootNode, "totalPrice");
	increaseBtn = _G.CTypeCast:findButton(rootNode, "increaseBtn");
	decreaseBtn = _G.CTypeCast:findButton(rootNode, "decreaseBtn");

	sell_price_txt = _G.CTypeCast:findText(rootNode, "sell_price_txt");
	sell_nums_txt = _G.CTypeCast:findText(rootNode, "sell_nums_txt");
	get_money_txt = _G.CTypeCast:findText(rootNode, "get_money_txt");

	sell_price_txt:setString(_G.TextManager():getText("sell_price"))
	sell_nums_txt:setString(_G.TextManager():getText("sell_nums"))
	get_money_txt:setString(_G.TextManager():getText("get_money"))
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)

	if _ue == _G.UE_SHOW then
		bagId = _arg0;
		initData();
		this:show();
	elseif _ue == _G.UE_HIDE then
		this:close();
	elseif _ue == _G.UE_RECEIVE_BROADCAST then
		
	end

end

function onLoadJson(_result, _jsonString)

end

function onClick(_sender)
	local name = _sender:getName();
	
	if name == "decreaseBtn" then 
		selectNum = selectNum - 1;
		updatePrice();
	elseif name == "increaseBtn" then 
		selectNum = selectNum + 1;
		updatePrice();
	elseif name == "maxBtn" then 
		selectNum = maxNum;
		updatePrice();
	elseif name == "sellBtn" then 
		confirmSell();
	elseif name == "chushou_bg" then 
		this:close();
	end
end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	--_sender 对应list , _touchSender 对应点中的控件 

end

function initData()
	
	local item = _G.BagManager():getItemByBagId(bagId);
	_G.print("bagId = ".. bagId);
	_G.print("num = "..item.num);
	if item ~= nil then 
		local itemBase = item.baseData;
		local num = item.num;
		local name = itemBase.name;
		local photoId = itemBase.photoId;
		local starLv = itemBase.startLv;
		local kuangIcon = _G.getPinjieColor(starLv);
		local bgIcon = _G.getPinjieBackground(starLv);
		local sellPrice = itemBase.outPrice;
		
		local itemType = itemBase.type
		if itemType == _G.ITEM_TYPE_CRYSTAL then  --纯晶
			icon:setSize(50,90)
		else
			icon:setSize(90,90)
		end
		
		icon:loadTexture(photoId);
		kuang:loadTexture(kuangIcon);
		background:loadTexture(bgIcon);
		propsName:setText(name);
		propsNum:setText(_G.TextManager():getText2("have", num));
		price:setText(sellPrice);
		
		unitPrice = sellPrice;
		selectNum = 1;            --默认选择一个
		maxNum = num;           --最大出售数为物品数量
		
		updatePrice();	
	end	
end

--更新总价、出售数量及按钮状态
function updatePrice()
	
	sellNum:setText(selectNum);
	totalPrice:setText(unitPrice * selectNum);
	
	if selectNum >= maxNum then 
		increaseBtn:setEnabled(false);
	else
		increaseBtn:setEnabled(true);
	end
	
	if selectNum <= 1 then 
		decreaseBtn:setEnabled(false);
	else
		decreaseBtn:setEnabled(true);
	end
end

function confirmSell()
	-- 发送出售cmd
	-- item:sell:背包ID:出售个数
	local msg = "item:sell:"..bagId..":"..selectNum;
	_G.print("sell cmd "..msg);
  	_G.sendC2SCmd(msg);
  	this:close();
end
