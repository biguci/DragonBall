local Diamond_Text = nil
local Money_Text = nil
local playerText = nil
local gameNum = nil
local cardNum = nil
local holdNum = nil
local scoreNum = nil
local startText = nil
local rewardTips2 = nil
local Panel_Reward = nil
local diamondReward = nil
local scoreReward = nil
local Doll_Text = nil
local itemLayout1 = nil
local itemLayout2 = nil
local list_OurServer = nil
local list_AllServer = nil
local btnTab = {}

local holdCount = 0 -- 本局可换牌次数
local diamond = 0 -- 玩家现有钻石数量 
local cardCost = 0 -- 购买换牌所需钻石
local gameCost = 0 -- 购买次数所需钻石
local gameCount = 0 -- 免费游戏次数
local cardCount = 0 -- 免费换牌次数
local cardTab = {} -- 扑克牌对应的图片资源数组
local bestCardGroup = {} -- 今日最佳牌型图片数组
local showCardGroup = {} -- 游戏展示牌型图片数组
local redTab = {} -- 选中框图片数组
local clickIndex = -1 -- 点击换牌的下标(-1表示没有翻牌)
local cardSpinePlaying = false -- 是否在播放翻牌动画 
local cardSpineTab = {} -- 翻牌动画播放数组

local selColor = _G.SuperTools():createColor4B("FEFCC8") -- 选中时的文本字体颜色
local norColor = _G.SuperTools():createColor4B("AB8476") -- 正常时的文本字体颜色

function init()
	local rootNode = this:getLayout();
	local Poker_Title = _G.CTypeCast:findText(rootNode, "Poker_Title")
	Poker_Title:setString(_G.TextManager():getText("poke_title"))
	local yulanText = _G.CTypeCast:findText(rootNode, "yulanText")
	yulanText:setString(_G.TextManager():getText("poke_yulan"))
	local bestText = _G.CTypeCast:findText(rootNode, "bestText")
	bestText:setString(_G.TextManager():getText("poke_besttoday"))
	local gameText = _G.CTypeCast:findText(rootNode, "gameText")
	gameText:setString(_G.TextManager():getText("poke_shengyu"))
	local cardText = _G.CTypeCast:findText(rootNode, "cardText")
	cardText:setString(_G.TextManager():getText("poke_mianfei"))
	local holdText = _G.CTypeCast:findText(rootNode, "holdText")
	holdText:setString(_G.TextManager():getText("poke_tips10"))
	local scoreText = _G.CTypeCast:findText(rootNode, "scoreText")
	scoreText:setString(_G.TextManager():getText("poke_jifen1"))
	local tips = _G.CTypeCast:findText(rootNode, "tips")
	tips:setString(_G.TextManager():getText("poke_tips9"))
	local rewardTips1 = _G.CTypeCast:findText(rootNode, "rewardTips1")
	rewardTips1:setString(_G.TextManager():getText("poke_nowrewards"))
	local rankTxt = _G.CTypeCast:findText(rootNode, "rankTxt")
	rankTxt:setString(_G.TextManager():getText("poke_paiming"))
	local nameTxt = _G.CTypeCast:findText(rootNode, "nameTxt")
	nameTxt:setString(_G.TextManager():getText("poke_name"))
	local scoreTxt = _G.CTypeCast:findText(rootNode, "scoreTxt")
	scoreTxt:setString(_G.TextManager():getText("poke_jifen2"))

	Diamond_Text = _G.CTypeCast:findText(rootNode, "Diamond_Text")
	Money_Text = _G.CTypeCast:findText(rootNode, "Money_Text")
	playerText = _G.CTypeCast:findText(rootNode, "playerText")
	gameNum = _G.CTypeCast:findText(rootNode, "gameNum")
	cardNum = _G.CTypeCast:findText(rootNode, "cardNum")
	holdNum = _G.CTypeCast:findText(rootNode, "holdNum")
	scoreNum = _G.CTypeCast:findText(rootNode, "scoreNum")
	startText = _G.CTypeCast:findText(rootNode, "startText")
	startText:setString(_G.TextManager():getText("poke_opengame"))
	rewardTips2 = _G.CTypeCast:findText(rootNode, "rewardTips2")
	rewardTips2:setString(_G.TextManager():getText("none"))
	Panel_Reward = _G.CTypeCast:findLayout(rootNode, "Panel_Reward")
	diamondReward = _G.CTypeCast:findText(rootNode, "diamondReward")
	scoreReward = _G.CTypeCast:findText(rootNode, "scoreReward")
	Doll_Text = _G.CTypeCast:findText(rootNode, "Doll_Text")

	for i = 1, 2 do
		btnTab[i] = {}
		btnTab[i].Btn = _G.CTypeCast:findButton(rootNode, "tabBtn"..i)
		-- btnTab[i].Txt = _G.CTypeCast:findText(rootNode, "tabBtnTxt"..i)
		btnTab[i].Sel = _G.CTypeCast:findImageView(rootNode, "tabBtnSel"..i)
	end
	-- btnTab[1].Txt:setString(_G.TextManager():getText("poke_benfu"));
	-- btnTab[2].Txt:setString(_G.TextManager():getText("poke_quanfu"))

	local layer1 = _G.UIManager():getUIViewByName("Item_pokerRank"):getLayout():findChildByName("itemLayout1")
	itemLayout1 = _G.CTypeCast:cast_Layout(layer1)
	local layer2 = _G.UIManager():getUIViewByName("Item_pokerRank"):getLayout():findChildByName("itemLayout2")
	itemLayout2 = _G.CTypeCast:cast_Layout(layer2)
	list_OurServer = _G.CTypeCast:findListView(rootNode, "ListView_OurServer")
	list_AllServer = _G.CTypeCast:findListView(rootNode, "ListView_AllServer")
	tabMenuClick(1)

	for j = 0, 51 do
		cardTab[j] = _G.tostring(20391 + j)
	end

	for k = 0, 4 do
		bestCardGroup[k] = _G.CTypeCast:findImageView(rootNode, "bestCard_"..k)
		showCardGroup[k] = _G.CTypeCast:findImageView(rootNode, "showCard_"..k)
		showCardGroup[k]:setEnabled(false)
		redTab[k] = _G.CTypeCast:findImageView(rootNode, "red_"..k)
		redTab[k]:setVisible(false)
		cardSpineTab[k] = _G.CTypeCast:findLayout(rootNode, "cardSpine_"..k);
		cardSpineTab[k]:setVisible(false);
	end
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)
	if _ue == _G.UE_SHOW then
		_G.sendC2SCmd("kursaal:openUI:2")
		this:show()
	elseif _ue == _G.UE_HIDE then
		pokerExit()
	elseif _ue == _G.UE_UPDATE then -- 游戏进行中跳转充值界面返回时
		allCardSpineCmd()
	elseif _ue == _G.UE_UPDATE_DATA then -- 免费换牌次数用完提示框点击确认时
		changeCard()
	end
end

function onLoadJson(_result, _jsonString)	
	if (_jsonString == nil) then
		return
	end
	_G.Print("content------------------------------->>>>".._jsonString)
	local content = _G.cjson.decode(_jsonString)
	local cmdType = _G.tonumber(content["t"])
	if cmdType == 0 then -- 进入扑克界面下发界面数据
		Diamond_Text:setString(content["rmb"])
		diamond = content["rmb"]
		Money_Text:setString(content["money"])
		gameNum:setString(content["playCount"])
		cardNum:setString(content["flushCount"])
		gameCount = content["playCount"]
		cardCount = content["flushCount"]
		holdNum:setString(content["changeCount"])
		holdCount = content["changeCount"]
		scoreNum:setString(content["integration"])
		gameCost = content["addCountRmb"]
		cardCost = content["addFreshRmb"]

		startText:setString(_G.TextManager():getText("poke_opengame"))
		startText:setUserString("isPlayingPoker", "0") -- 未开始游戏
		for i = 0, 4 do
			showCardGroup[i]:setEnabled(false) -- 扑克牌不可以进行点击换牌
			showCardGroup[i]:loadTexture("20388") -- 扑克牌反面
		end
		Doll_Text:setString(_G.TextManager():getText("poke_tips5"))
		rewardTips2:setVisible(true)
		Panel_Reward:setVisible(false)

	elseif cmdType == 1 then -- 开始游戏和换牌下发的扑克牌数据
		Diamond_Text:setString(content["rmb"])
		diamond = content["rmb"]
		gameNum:setString(content["playCount"])
		cardNum:setString(content["flushCount"])
		gameCount = content["playCount"]
		cardCount = content["flushCount"]
		holdNum:setString(content["changeCount"])
		holdCount = content["changeCount"]
		scoreReward:setString(content["point"])

	    local awards = content["awards"]
		for k,v in _G.pairs(awards) do
			if k ~= nil or v ~= nil then
				rewardTips2:setVisible(false)
				Panel_Reward:setVisible(true)
				local itemType = v["t"] -- 奖品类型
				local id = v["id"] -- 奖品ID
				local itemNum = v["v"] -- 奖品数量

				if itemType == 1 then -- 钻石
					diamondReward:setString(itemNum)
				elseif itemType == 0 then -- 金币

				elseif itemType == 4 then -- 道具

				end
			end
		end

		local cardType = content["cardType"]
		if cardType < 2 then
			Doll_Text:setString(_G.TextManager():getText("poke_tips6"))
		elseif cardType >= 2 and cardType < 4 then
			Doll_Text:setString(_G.TextManager():getText("poke_tips7"))
		elseif cardType >= 4 then
			Doll_Text:setString(_G.TextManager():getText("poke_tips8"))
		end

		for i,j in _G.pairs(content["cards"]) do
			local index = j["index"]
			local cardId = j["id"]
			local red = j["isHighlight"]
			showCardGroup[index]:loadTexture(cardTab[cardId])
			if red == 1 then
				redTab[index]:setVisible(true)
			else
				redTab[index]:setVisible(false)
			end
		end

		startText:setString(_G.TextManager():getText("poke_jiesu"))
		startText:setUserString("isPlayingPoker", "1") -- 未结算本局
		for n = 0, 4 do
			showCardGroup[n]:setEnabled(true) -- 扑克牌可以进行点击换牌
		end

	elseif cmdType == 2 then -- 进入扑克界面下发跨服排名和最佳玩家数据
		local allRank = content["pokerCrossRank"]
		list_AllServer:removeAllItems()
		list_AllServer:removeAllChildren()
		sortRanking(2, allRank)

		local isBest = content["isBest"]
		if isBest == 0 then
			playerText:setString(_G.TextManager():getText("none"))
			for i = 0, 4 do
				bestCardGroup[i]:setVisible(false)
			end
		else
			for i = 0, 4 do
				bestCardGroup[i]:setVisible(true)
			end
			playerText:setString(content["bestServer"]..": "..content["bestName"])
			for k,v in _G.pairs(content["best"]) do
				local index = v["index"]
				local cardId = v["id"]
				bestCardGroup[index]:loadTexture(cardTab[cardId])
			end
		end
	elseif cmdType == 3 then -- 进入扑克界面下发本服排名数据
		local ourRank = content["pokerRank"]
		list_OurServer:removeAllItems()
		list_OurServer:removeAllChildren()
		sortRanking(1, ourRank)

	elseif cmdType == 4 then -- 换到的扑克牌
		local index = content["index"]
		local cardId = content["id"]
		cardNum:setString(content["flushCount"])
		cardCount = content["flushCount"]
		holdNum:setString(content["changeCount"])
		holdCount = content["changeCount"]
		showCardGroup[index]:loadTexture(cardTab[cardId])
		startText:setString(_G.TextManager():getText("poke_jiesu"))
		startText:setUserString("isPlayingPoker", "1") -- 未结算本局
		for i = 0, 4 do
			showCardGroup[i]:setEnabled(false) -- 扑克牌不可以进行点击换牌
		end
	end
end

function onClick(_sender)
	local name = _sender:getName()

	if cardSpinePlaying == true then  --翻牌动画过程中 忽略所有点击事件 
		return
	end

	if name == "Btn_Back"  then
		if startText:getUserString("isPlayingPoker") == "1" then -- 未结算本局
			_G.UIManager():FireEvent1s(_G.UE_SHOW, "GetReward", "tanchukuang_poker")
		else
			pokerExit()
		end

	elseif name == "tabBtn1" then -- 本服排名
		tabMenuClick(1)
		
	elseif name == "tabBtn2" then -- 全服排名
		tabMenuClick(2)
		
	elseif name == "Button_Rule" then -- 规则说明
		_G.UIManager():FireEvent1s(_G.UE_SHOW, "poker", "tanchu_zuiqiangwangzhe_guizeshuoming")

	elseif name == "btn_reward" then -- 奖励预览
		_G.UIManager():FireEvent(_G.UE_SHOW, "tanchu_poker_jiangliyulan")

	elseif name == "btn_startGame" then
		if startText:getUserString("isPlayingPoker") == "0" then -- 开始游戏
			if gameCount <= 0 and _G.SuperTools():getValue("pokerGameTip") ~= "1" then -- 免费游戏次数用完且没有选择不再提示
				_G.UIManager():FireEvent1s1f(_G.UE_SHOW, "BuyGame", gameCost, "tanchukuang_poker")
			elseif gameCount <= 0 and diamond < gameCost then -- 免费游戏次数用完且钻石不足
				_G.UIManager():FireEvent1s(_G.UE_SHOW, "BuyDiamond1", "tanchukuang_poker")
			else
				_G.sendC2SCmd("kursaal:poker:start")
			end
		else -- 结束本局跳转到奖励获得界面
			_G.UIManager():FireEvent(_G.UE_SHOW, "tanchu_poker_jianglihuode")
		end

	elseif name == "showCard_0" then
		onClickToChangeCard(0)

	elseif name == "showCard_1" then
		onClickToChangeCard(1)

	elseif name == "showCard_2" then
		onClickToChangeCard(2)

	elseif name == "showCard_3" then
		onClickToChangeCard(3)

	elseif name == "showCard_4" then
		onClickToChangeCard(4)
	end	
end

function tabMenuClick(index)
	if index == 1 then
		list_OurServer:setVisible(true)
		list_OurServer:setEnabled(true)
		list_AllServer:setVisible(false)
		list_AllServer:setEnabled(false)
	elseif index == 2 then
		list_OurServer:setVisible(false)
		list_OurServer:setEnabled(false)
		list_AllServer:setVisible(true)
		list_AllServer:setEnabled(true)
	end

	for k,v in _G.pairs(btnTab) do
		if k == index then
			v.Sel:setVisible(true)
			v.Btn:setEnabled(false)
			-- v.Txt:setTextColor(selColor)
		else
			v.Sel:setVisible(false)
			v.Btn:setEnabled(true)
			-- v.Txt:setTextColor(norColor)
		end
	end
end

function sortRanking(_type, _rank)
	local newLayout = nil
	for k,v in _G.pairs(_rank) do
		if _type == 1 then
			newLayout = itemLayout1:clone()
			list_OurServer:pushBackCustomItem(newLayout)
		elseif _type == 2 then
			newLayout = itemLayout2:clone()
			list_AllServer:pushBackCustomItem(newLayout)
		end
 		
 		bg = _G.CTypeCast:findImageView(newLayout, "bg".._type)
		item_rank = _G.CTypeCast:findText(newLayout, "item_rank".._type)
		item_score = _G.CTypeCast:findText(newLayout, "item_score".._type)
		item_name = _G.CTypeCast:findText(newLayout, "item_name".._type)

		if k % 2 ~= 0 then
			bg:setVisible(true)
		else
			bg:setVisible(false)
		end
 		local rank = v["rank"]
 		local name = v["name"]
 		local score = v["point"]
		
		item_rank:setString(rank)
		item_score:setString(score)
		item_name:setString(name)	
 	end
end

function changeCard()
	if holdCount ~= 0 then
		cardSpineTab[clickIndex]:setVisible(true)
		_G.SuperTools():displaySpine(cardSpineTab[clickIndex], "huodong_fanpai")
		cardSpinePlaying = true
		_G.MyTimer():registerAgent("changeCmd1", "cardSpineCmd", this:getName(), 1, 0.6, false)
		_G.MyTimer():registerAgent("changeEnd1", "cardSpineEnd", this:getName(), 1, 1, false)
	else
		_G.sendC2SCmd("kursaal:poker:changeCard:"..clickIndex) -- 当本局可换牌次数为0时直接发cmd给服务器弹出提示框
	end
end

function cardSpineCmd()
	_G.sendC2SCmd("kursaal:poker:changeCard:"..clickIndex) -- 换选中的扑克牌
end

function cardSpineEnd()
	_G.MyTimer():unregisterAgent("changeCmd1", this:getName())
	_G.MyTimer():unregisterAgent("changeEnd1", this:getName())
	_G.SuperTools():removeSpine(cardSpineTab[clickIndex], "huodong_fanpai")
	cardSpinePlaying = false
	cardSpineTab[clickIndex]:setVisible(false)
	_G.MyTimer():registerAgent("changeAllCard", "changeAllCard", this:getName(), 1, 0.6, false)
end

function changeAllCard()
	for i = 0, 4 do
		cardSpineTab[i]:setVisible(true)
		_G.SuperTools():displaySpine(cardSpineTab[i], "huodong_fanpai")
	end
	cardSpinePlaying = true
	_G.MyTimer():registerAgent("changeCmd2", "allCardSpineCmd", this:getName(), 1, 0.6, false)
	_G.MyTimer():registerAgent("changeEnd2", "allCardSpineEnd", this:getName(), 1, 1, false)
end

function allCardSpineCmd()
	_G.sendC2SCmd("kursaal:poker:sendPoker") -- 重新下发排好序的扑克牌
end

function allCardSpineEnd()
	_G.MyTimer():unregisterAgent("changeCmd2", this:getName())
	_G.MyTimer():unregisterAgent("changeEnd2", this:getName())
	_G.MyTimer():unregisterAgent("changeAllCard", this:getName())
	for i = 0, 4 do
		cardSpineTab[i]:setVisible(false)			
		_G.SuperTools():removeSpine(cardSpineTab[i], "huodong_fanpai")
	end
	cardSpinePlaying = false
end

function pokerExit()
	list_OurServer:removeAllItems()
	list_AllServer:removeAllItems()
	list_OurServer:removeAllChildren()
	list_AllServer:removeAllChildren()
	_G.MyTimer():unregisterAgent("changeCmd1", this:getName())
	_G.MyTimer():unregisterAgent("changeCmd2", this:getName())
	_G.MyTimer():unregisterAgent("changeEnd1", this:getName())
	_G.MyTimer():unregisterAgent("changeEnd2", this:getName())
	_G.MyTimer():unregisterAgent("changeAllCard", this:getName())
	for i = 0, 4 do
		_G.SuperTools():removeSpine(cardSpineTab[i], "huodong_fanpai")
		cardSpineTab[i]:setVisible(false)
	end
	_G.UIManager():FireEvent(_G.UE_SHOW, "main")
	this:hide()
end

function onClickToChangeCard(_index)
	clickIndex = _index
	if cardCount <= 0 and holdCount > 0 and _G.SuperTools():getValue("pokerCardTip") ~= "1" and diamond >= cardCost then -- 免费换牌次数用完但本局还有可换牌次数且没有选择不再提示且钻石充足
		_G.UIManager():FireEvent1s1f(_G.UE_SHOW, "BuyCard", cardCost, "tanchukuang_poker")
	elseif cardCount <= 0 and holdCount > 0 and diamond < cardCost then -- 免费换牌次数但本局还有可换牌次数用完且钻石不足
		_G.UIManager():FireEvent1s(_G.UE_SHOW, "BuyDiamond2", "tanchukuang_poker")
	else
		changeCard()
	end
end