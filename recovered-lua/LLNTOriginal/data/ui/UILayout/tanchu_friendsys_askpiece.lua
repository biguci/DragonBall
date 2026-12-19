local txt_tips
local pieceId = nil
local friendId = nil
local pieceNum = 0

local txt_tips = nil
local txt_leftnum = nil
local icon = nil
local background = nil
local bg

function init()
	local rootNode = this:getLayout();
	
	local txttitle = _G.CTypeCast:findText(rootNode, "txttitle");
	-- local txttishi = _G.CTypeCast:findText(rootNode, "txttishi");
	txt_tips = _G.CTypeCast:findText(rootNode, "txt_tips");
	local txt_left = _G.CTypeCast:findText(rootNode, "txt_left");
	txt_leftnum = _G.CTypeCast:findText(rootNode, "txt_leftnum");
	-- local txtno = _G.CTypeCast:findText(rootNode, "txtno");
	-- local txtok = _G.CTypeCast:findText(rootNode, "txtok");
	bg = _G.CTypeCast:findImageView(rootNode, "bg");
	background = _G.CTypeCast:findImageView(rootNode, "background");
	icon = _G.CTypeCast:findImageView(rootNode, "icon");
	
	-- txttishi:setString(_G.TextManager():getText("suipianzengsongxiaotishi"));
	txttitle:setString(_G.TextManager():getText("shuru13"));
	txt_left:setString(_G.TextManager():getText("shuru14"));
	-- txtno:setString(_G.TextManager():getText("tanchu_shezhi_bianjimingzitxtno"))
	-- txtok:setString(_G.TextManager():getText("tanchu_shezhi_bianjimingzitxtyes"))
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)
	if _ue == _G.UE_SHOW then
		pieceId = _arg0
		friendId = _arg1
		if pieceId == nil then
			return
		end
		initData()
		this:show();
	elseif _ue == _G.UE_HIDE then
		this:hide();
	end
end

function initData()
	pieceNum = 0
	_G.BagManager():calculateAllItem(_G.ITEM_TYPE_CONSUME);
	local size = _G.BagManager():getItemByTypeSize()
	for i = 0, size - 1 do
		local itemSt = _G.BagManager():getItemByIndex(i);--获取背包列表中的物品信息	
		local itemBasic = itemSt.baseData;
		local itemCategory2 = itemBasic.category2;
		if itemCategory2 == 125 then  --英雄碎片
			if _G.tonumber(pieceId) == itemBasic.id then
				pieceNum = pieceNum + itemSt.num;
			end
		end	
	end

	local itemBasic = _G.ItemTable():getItemById(pieceId);
	local itemCategory2 = itemBasic.category2;
	local itemName = itemBasic.name
	local attribute = itemBasic.attribute;--compose,50@hero,10018,4,1
	if itemBasic ~= nil and itemCategory2 == 125 then  --英雄碎片
		local t1 = _G.SuperTools():splitString(attribute, ",", 0);
		local t2 = _G.SuperTools():splitString(attribute, ",", 1);
		local t3 = _G.SuperTools():splitString(attribute, ",", 2);
		local t2_1 = _G.SuperTools():splitString(t2, "@", 0);
		local t2_2 = _G.SuperTools():splitString(t2, "@", 1);
		if t1 == "compose" then
			t3 = _G.tonumber(t3);
			local heroProp = _G.HeroTable():getItemById(t3);--getProperty();
			if heroProp ~= nil then
				local photoId = heroProp.photoId
				local bgIcon = _G.itemBackgroundMap[heroProp.defaultStar];
				local kuangIcon = _G.itemKuangMap[heroProp.defaultStar];
				-- _G.print("--photoId, bgIcon, kuangIcon--", photoId, bgIcon, kuangIcon)
				icon:loadTexture(photoId)
				txt_leftnum:setString(pieceNum)
				bg:loadTexture(bgIcon);
				background:loadTexture(kuangIcon)
			end
		end
	end
	
	local friInfo = _G.FriendManager():getFriendInfoByUuid(friendId)
	local friName = friInfo.name
	local str1 = _G.string.format("".._G.TextManager():getText("haoyouxitongtips6"), friName, itemName, itemName);
	txt_tips:setString(str1);
end

function onLoadJson(_result, _jsonString)

end

function onClick(_sender)
	local name = _sender:getName();
	if name == "btn_no" or name == "btn_close" then
		this:hide();
	elseif name == "btn_ok" then
		local cmd = "friend:sendFragment:"..friendId..":"..pieceId
		_G.sendC2SCmd(cmd);
		this:hide();
	end
end


