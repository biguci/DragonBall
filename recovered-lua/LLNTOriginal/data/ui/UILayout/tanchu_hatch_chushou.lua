local eggId = -1;         
local positionId = -1;         
local adorningId = -1
local bagId = "";         --出售物品id
local selectNum = 1;     --当前出售数量
local unitPrice = -1;     --物品单价
local maxNum = 1;        --可出售最大数量

local icon;
local kuang;
local background;
local propsName;
local price;
local sellNum;
local totalPrice;

function init()
	local rootNode = this:getLayout();

	icon = _G.CTypeCast:findImageView(rootNode, "icon");
	-- kuang = _G.CTypeCast:findImageView(rootNode, "kuang");
	background = _G.CTypeCast:findImageView(rootNode, "background");
	propsName = _G.CTypeCast:findText(rootNode, "propsName");
	price = _G.CTypeCast:findText(rootNode, "price");
	sellNum = _G.CTypeCast:findText(rootNode, "sellNum");
	totalPrice = _G.CTypeCast:findText(rootNode, "totalPrice");

	sell_price_txt = _G.CTypeCast:findText(rootNode, "sell_price_txt");
	sell_nums_txt = _G.CTypeCast:findText(rootNode, "sell_nums_txt");
	get_money_txt = _G.CTypeCast:findText(rootNode, "get_money_txt");

	sell_price_txt:setString(_G.TextManager():getText("sell_price"))
	sell_nums_txt:setString(_G.TextManager():getText("sell_nums"))
	get_money_txt:setString(_G.TextManager():getText("get_money"))
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2, _arg3)
	if _ue == _G.UE_SHOW then
		eggId = _G.tonumber(_arg1);
		positionId = _G.tonumber(_arg1);
		bagId = _arg2;
		adorningId = _G.tonumber(_arg3);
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
	if name == "sellBtn" then 
		_G.sendC2SCmd("hatch:sellHatchAdorning:"..eggId..":"..positionId..":"..bagId);
  		this:close();
	elseif name == "chushou_bg" then 
		this:close();
	end
end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	--_sender 对应list , _touchSender 对应点中的控件 

end

function initData()
	local itemBase = _G.ItemTable():getItemById(adorningId)
	local name = itemBase.name;
	local photoId = itemBase.photoId;
	local starLv = itemBase.startLv;
	local kuangIcon = _G.getPinjieColor(starLv);
	local bgIcon = _G.getPinjieBackground(starLv);
	local sellPrice = itemBase.outPrice;
	
	icon:loadTexture(photoId);
	background:loadTexture(bgIcon);
	propsName:setText(name);
	price:setText(sellPrice);
	
	unitPrice = sellPrice;
	selectNum = 1;            --默认选择一个
	updatePrice();
end

--更新总价、出售数量及按钮状态
function updatePrice()
	sellNum:setText(selectNum);
	totalPrice:setText(unitPrice * selectNum);
end

