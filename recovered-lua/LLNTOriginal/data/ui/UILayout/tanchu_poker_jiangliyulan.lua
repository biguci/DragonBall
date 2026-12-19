local typeTextTab = {}
local explainTextTab = {}
local rewardTextTab = {}
local itemScroll = nil

function init()
	local rootNode = this:getLayout()
	local exampleText = _G.CTypeCast:findText(rootNode, "exampleText")
	exampleText:setString(_G.TextManager():getText("poke_sample"))
	local typeText = _G.CTypeCast:findText(rootNode, "typeText")
	typeText:setString(_G.TextManager():getText("poke_cardtype"))
	local explainText = _G.CTypeCast:findText(rootNode, "explainText")
	explainText:setString(_G.TextManager():getText("poke_instructions"))
	local rewardText = _G.CTypeCast:findText(rootNode, "rewardText")
	rewardText:setString(_G.TextManager():getText("poke_reward"))
	local Text1 = _G.CTypeCast:findText(rootNode, "Text1")
	Text1:setString(_G.TextManager():getText("onclick_tips"))

	itemScroll = _G.CTypeCast:findScrollView(rootNode, "itemScroll");

	for i = 0, 9 do
		typeTextTab[i] = _G.CTypeCast:findText(rootNode, "typeText"..i)
		explainTextTab[i] = _G.CTypeCast:findText(rootNode, "explainText"..i)
		rewardTextTab[i] = _G.CTypeCast:findText(rootNode, "rewardText"..i)

		typeTextTab[i]:setString(_G.TextManager():getText("poke_paixing"..i))
		explainTextTab[i]:setString(_G.TextManager():getText("poke_shuoming"..i))
		rewardTextTab[i]:setString(_G.TextManager():getText("poke_rewards"..i))
	end

	local title = _G.CTypeCast:findText(rootNode, "title")
	title:setString(_G.TextManager():getText("reward_preview"))
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)
	if _ue == _G.UE_SHOW then
		itemScroll:scrollToTop(0, false)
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