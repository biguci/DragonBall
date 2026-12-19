--- for zqy --！

local rootNode
local tip_item_num
local suitAttributeScroll
local tip_item_name
local tip_kuang
local tip_Bg
local tip_photo
local tip_money 
local tip_money_logo
local tip_item_descr
local tip_userlv = nil;
local tip_start = nil;

function init()
	rootNode = this:getLayout()
	suitAttributeScroll = _G.CTypeCast:findScrollView(rootNode, "suitAttributeScroll");
	tip_item_num = _G.CTypeCast:findText(rootNode, "tip_item_num");
	tip_item_name = _G.CTypeCast:findText(rootNode, "tip_item_name");
	tip_kuang = _G.CTypeCast:findImageView(rootNode, "tip_kuang");
	tip_Bg = _G.CTypeCast:findImageView(rootNode, "tip_Bg");
	tip_photo = _G.CTypeCast:findImageView(rootNode, "tip_photo");
	tip_money = _G.CTypeCast:findText(rootNode, "tip_money");
	tip_money_logo = _G.CTypeCast:findImageView(rootNode, "tip_money_logo");
	tip_item_descr = _G.CTypeCast:findText(rootNode, "tip_item_descr");

	tip_userlv = _G.CTypeCast:findText(rootNode, "tip_userlv");
	tip_start = _G.CTypeCast:findLayout(rootNode, "tip_start");
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)

	if _ue == _G.UE_SHOW then
		local id1 = _G.tonumber(_arg0);
		local id2 = _G.tonumber(_arg1);
		this:show();
		tips_wupin_show(id1,id2);
	elseif _ue == _G.UE_HIDE then
		this:hide();
	elseif _ue == _G.UE_RECEIVE_BROADCAST then
		
	end

end

function onLoadJson(_result, _jsonString)

end

function onClick(_sender)
	local name = _sender:getName();
	if name == "tips_back" then
			this:hide();
	end
end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	--_sender 对应list , _touchSender 对应点中的控件 

end

function tips_wupin_show(wupinId ,Lv)
	-- body
	suitAttributeScroll:scrollToTop(0, false);
	local itemBase = _G.ItemTable():getItemById(wupinId);
	if wupinId >= 0 and wupinId < 11 then -- 金币等等
		tips_wupin_show_other(wupinId ,Lv);
	elseif itemBase == nil then --英雄
		tips_wupin_show_hero(wupinId ,Lv);
	else -- 道具
		tips_wupin_show_equip(wupinId ,Lv)
	end
end

function tips_wupin_show_other(wupinId ,Lv)
	-- body

	--货币类特殊处理 新增货币往下加
	if wupinId == 0 then 													-- 金币
		wupinId = 8717
	elseif wupinId == 1 then 												-- 钻石
		wupinId = 8719
	elseif wupinId == 2 then 												-- 体力
		wupinId = 8718
	elseif wupinId == 3 then 												-- 徽章
		wupinId = 8790	
	elseif wupinId == 8 then 												-- 刀锋币
		wupinId = 8721	
	elseif wupinId == 9 then 												-- 斗士币
		wupinId = 8722

	end

																			--货币类处理
	local itemBase = _G.ItemTable():getItemById(wupinId);
	local photoId = itemBase.photoId;
 	local name = itemBase.name;
 	local descr = itemBase.useRemark;
 	local startLv = itemBase.startLv;
 	local kuangIcon = _G.getPinjieColor(startLv);
	local bgIcon = _G.getPinjieBackground(startLv);

 	tip_item_name:setText(""..name);
	tip_photo:loadTexture(""..photoId);
	tip_Bg:loadTexture(""..bgIcon);
	tip_kuang:loadTexture(""..kuangIcon);
	tip_item_descr:setText(""..descr);

	tip_userlv:setVisible(false);
	tip_item_num:setVisible(false);
	tip_money_logo:setVisible(false);
	tip_money:setVisible(false);
	tip_start:setVisible(false);
end

function tips_wupin_show_equip(wupinId ,Lv)									--道具类处理
	-- body
	local itemBase = _G.ItemTable():getItemById(wupinId);
	local photoId = itemBase.photoId;
 	local name = itemBase.name;
 	local descr = itemBase.useRemark;
 	local salePrice = itemBase.outPrice;
 	local starLv = itemBase.startLv;
 	_G.print("starLv:" .. starLv);
 	local kuangIcon = _G.getPinjieColor(starLv);
	local bgIcon = _G.getPinjieBackground(starLv);
	local content = _G.TextManager():getText("need_lv");
 	local userLevel = content..itemBase.useLv;
	--local frameIcon = getItemFrame(itemBase)	

	tip_item_name:setText(""..name);
	tip_photo:loadTexture(""..photoId);
	tip_Bg:loadTexture(""..bgIcon);
	tip_kuang:loadTexture(""..kuangIcon);
	tip_item_descr:setText(""..descr);
	tip_money:setText(""..salePrice);
	tip_money_logo:setVisible(true);

	if (itemBase.type ~= _G.ITEM_TYPE_EQUIP) then
		tip_userlv:setVisible(true);
		tip_start:setVisible(false);
		tip_userlv:setText(""..userLevel);
	else
		tip_userlv:setVisible(false);
		tip_start:setVisible(true);
		local ballList = {};
			for i = 0, 6 do
				ballList[i] = _G.CTypeCast:findImageView(tip_start, "star"..(i + 1));
			end
			_G.setBallStar(ballList, starLv);
	end

	local item =  _G.BagManager():getItem(wupinId);
	if item ~= nil then 		
		tip_item_num:setVisible(true);
		local num = item.num;
		local content = _G.TextManager():getText("have_nums");
		local userNum = content..num;
		tip_item_num:setText(""..userNum);
	else
		tip_item_num:setVisible(false);
	end

	tip_money:setVisible(true);

end

function tips_wupin_show_hero(wupinId ,Lv) 									--英雄类处理
	-- body
	this:hide();
	_G.UIManager():getUIViewByName("yingxiong_xiangqing2"):setUserString("notShowProp", "false");
	_G.UIManager():FireEvent1s2f(_G.UE_SHOW, "templateHero", _G.tonumber(wupinId),  _G.tonumber(Lv), "yingxiong_xiangqing2");
end