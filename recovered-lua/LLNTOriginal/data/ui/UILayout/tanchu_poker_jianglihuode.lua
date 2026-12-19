local cardTab = {}
local showCardTab = {}
local item_num1
local item_num2
local cardTypeText

function init()
	local rootNode = this:getLayout()

	for i = 0, 4 do
		showCardTab[i] = _G.CTypeCast:findImageView(rootNode, "Card_"..i)
		showCardTab[i]:setVisible(false)
	end

	for j = 0, 51 do
		cardTab[j] = _G.tostring(20391 + j)
	end

	item_num1 = _G.CTypeCast:findText(rootNode, "item_num1")
	item_num2 = _G.CTypeCast:findText(rootNode, "item_num2")
	cardTypeText = _G.CTypeCast:findText(rootNode, "cardTypeText")
	cardTypeText:setVisible(false)
	item_num1:setVisible(false)
	item_num2:setVisible(false)

	local Text1 = _G.CTypeCast:findText(rootNode, "Text1")
	Text1:setString(_G.TextManager():getText("onclick_tips"))
	local nowText = _G.CTypeCast:findText(rootNode, "nowText")
	nowText:setString(_G.TextManager():getText("poke_timecardtype"))
	local rewardText = _G.CTypeCast:findText(rootNode, "rewardText")
	rewardText:setString(_G.TextManager():getText("worldmath_getaward"))
	local title = _G.CTypeCast:findText(rootNode, "title")
	title:setString(_G.TextManager():getText("huodejiangli"))
	
end

function onLoadJson(_result, _jsonString)	
	if (_jsonString == nil) then
		return
	end
	_G.Print("content------------------------------->>>>".._jsonString)
	local content = _G.cjson.decode(_jsonString)
	item_num2:setString(content["point"])
	for k,v in _G.pairs(content["award"]) do
		local itemType = v["t"] -- 奖品类型
		local id = v["id"] -- 奖品ID
		local itemNum = v["v"] -- 奖品数量

		if itemType == 1 then -- 钻石
			item_num1:setString(itemNum)
		elseif itemType == 0 then -- 金币

		elseif itemType == 4 then -- 道具

		end
	end
	
	cardTypeText:setString(_G.TextManager():getText("poke_paixing"..content["cardType"]))
	cardTypeText:setVisible(true)
	item_num1:setVisible(true)
	item_num2:setVisible(true)

	for i,j in _G.pairs(content["cards"]) do
		local index = j["index"]
		local cardId = j["id"]
		local red = j["isHighlight"]
		showCardTab[index]:loadTexture(cardTab[cardId])
		showCardTab[index]:setVisible(true)
	end
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)
	if _ue == _G.UE_SHOW then
		_G.sendC2SCmd("kursaal:poker:drawAward:1")
		this:show()
	elseif _ue == _G.UE_HIDE then
		this:hide()
	end
end

function onClick(_sender)
	local name = _sender:getName()
	if name == "Panel" then	
		this:hide();
	end
end