--[[
	段位提升
--]]
local duanIcon1
local duanIcon2
local txtrank1
local txtrank2
local awardItemTab = {}

function init()
	local rootNode = this:getLayout();
	
	duanIcon1 = _G.CTypeCast:findImageView(rootNode, "duanIcon1");
	duanIcon2 = _G.CTypeCast:findImageView(rootNode, "duanIcon2");
	txtrank1 = _G.CTypeCast:findText(rootNode, "txtrank1");
	txtrank2 = _G.CTypeCast:findText(rootNode, "txtrank2");

	local clicktip = _G.CTypeCast:findText(rootNode, "clicktip");
	local txttip1 = _G.CTypeCast:findText(rootNode, "txttip1");
	local txttip2 = _G.CTypeCast:findText(rootNode, "txttip2");
	local txttip3 = _G.CTypeCast:findText(rootNode, "txttip3");

	clicktip:setString(_G.TextManager():getText("onclick_tips"))
	txttip1:setString(_G.TextManager():getText("worldmath_changeduan"))
	txttip2:setString(_G.TextManager():getText("worldmath_currank"))
	txttip3:setString(_G.TextManager():getText("worldmath_getaward"))
	
	for i = 1, 2  do
		awardItemTab[i] = {}
		awardItemTab[i].bg = _G.CTypeCast:findImageView(rootNode, "item_background"..i);
		awardItemTab[i].icon = _G.CTypeCast:findImageView(rootNode, "item_icon"..i);
		awardItemTab[i].kuang = _G.CTypeCast:findImageView(rootNode, "item_kuang"..i);
		awardItemTab[i].num = _G.CTypeCast:findTextBMFont(rootNode, "item_num"..i);
	end
	
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)
	if _ue == _G.UE_SHOW then
		
		initData(_arg0,_arg1,_arg2)
		this:show();
	elseif _ue == _G.UE_HIDE then
		this:hide();
	end

end

function initData(_duanStr,_rankStr,_awardStr)
	local duanTab = _G.split(_duanStr,":")
	local rankTab = _G.split(_rankStr,":")
	local awardTab = _G.split(_awardStr,";")
	
	local oldDuan = _G.tonumber(duanTab[1])
	local newDuan = _G.tonumber(duanTab[2])
	local oldRank = rankTab[1]
	local newRank = rankTab[2]
	
	if oldDuan < 1 then
		duanIcon1:setVisible(false)
	else
		duanIcon1:setVisible(true)
		duanIcon1:loadTexture(_G.worldMatchDuanIcon[oldDuan])
	end
	
	if newDuan < 1 then
		duanIcon2:setVisible(false)
	else
		duanIcon2:setVisible(true)
		duanIcon2:loadTexture(_G.worldMatchDuanIcon[newDuan])
	end
	
	if oldRank == "-1" then
		txtrank1:setString(_G.TextManager():getText("wdh_norank"))
	else
		txtrank1:setString(oldRank)
	end
	
	txtrank2:setString(newRank)
	
	for i = 1, 2 do
		awardItemTab[i].bg:setVisible(false)
	end
	
	for i = 1, #awardTab do
		if i > 2 then
			return
		end
		awardItemTab[i].bg:setVisible(true)
		
		local info = _G.split(awardTab[i],"_")
		local icon = info[1]
		local bg = info[2]
		local kuang = info[3]
		local num = info[4]
		local itemId = info[5]
		
		awardItemTab[i].bg:loadTexture(bg)
		awardItemTab[i].icon:loadTexture(icon)
		awardItemTab[i].kuang:loadTexture(kuang)
		awardItemTab[i].num:setString("x"..num)
		awardItemTab[i].kuang:setUserString("itemId",itemId)
	end
end

function onLoadJson(_result, _jsonString)

end

function onClick(_sender)
	local name = _sender:getName();
	_G.print("name "..name)
	if name == "Panel_close" then
		this:hide()
	elseif _G.SuperTools():hasTag(name, "item_kuang") == true then
		local itemId = _sender:getUserString("itemId")
		_G.print("itemId "..itemId)
		_G.UIManager():FireEvent1s(_G.UE_SHOW, itemId, "tanchu_tips");
	end
end
