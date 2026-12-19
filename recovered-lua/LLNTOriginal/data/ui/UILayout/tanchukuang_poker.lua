local tanchukuang_layout = nil
local no_tips_layout = nil
local tips = nil
local no_tips_check = nil
local no_tips_txt = nil
local btn_cancel_txt = nil
local btn_ok_txt = nil

local okType = nil
local costNum = 0
local cardIndex = 0

function init()
	local rootNode = this:getLayout()
	tanchukuang_layout = _G.CTypeCast:findLayout(rootNode, "tanchukuang_layout")
	no_tips_layout = _G.CTypeCast:findLayout(rootNode, "no_tips_layout")
	tips = _G.CTypeCast:findText(rootNode, "tips")
	no_tips_txt = _G.CTypeCast:findText(rootNode, "no_tips_txt")
	btn_cancel_txt = _G.CTypeCast:findText(rootNode, "btn_cancel_txt")
	btn_ok_txt = _G.CTypeCast:findText(rootNode, "btn_ok_txt")
	no_tips_check = _G.CTypeCast:findCheckBox(rootNode, "no_tips_check")
	
	btn_ok_txt:setString(_G.TextManager():getText("tanchu_shezhi_bianjimingzitxtyes"))
	btn_cancel_txt:setString(_G.TextManager():getText("tanchu_shezhi_bianjimingzitxtno"))

	no_tips_check:setSelectedState(false)
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)
	if _ue == _G.UE_SHOW then
		okType = _arg0
		costNum = _arg1
		cardIndex = _arg2
		no_tips_layout:setVisible(false)
		if okType == "BuyCard" then -- 免费换牌次数已使用完
			tips:setString(_G.TextManager():getText2("poke_tips4", costNum))
			no_tips_txt:setString(_G.TextManager():getText("xinggexitong_tips30"))
			no_tips_layout:setVisible(true)

		elseif okType == "BuyDiamond1" or okType == "BuyDiamond2" then -- 当前钻石不足
			tips:setString(_G.TextManager():getText("hatch_buygem"))

		elseif okType == "BuyGame" then -- 免费游戏次数已使用完
			tips:setString(_G.TextManager():getText2("poke_tips3", costNum))
			no_tips_txt:setString(_G.TextManager():getText("xinggexitong_tips30"))
			no_tips_layout:setVisible(true)

		elseif okType == "GetReward" then -- 结算当前奖励返回主界面
			tips:setString(_G.TextManager():getText("poke_tips2"))

		end
		this:show()
	elseif _ue == _G.UE_HIDE then
		this:hide()
	end
end

function onClick(_sender)
	local name = _sender:getName()
	if name == "btn_cancel" then	
		this:hide();
	elseif name == "btn_ok" then
		if okType == "BuyGame" then -- 购买游戏次数
			_G.sendC2SCmd("kursaal:poker:start")

		elseif okType == "BuyCard" then -- 购买换牌次数
			_G.UIManager():FireEvent(_G.UE_UPDATE_DATA, "Playground_Poker")

		elseif okType == "BuyDiamond1" then -- 未开始游戏时就跳转充值界面
			_G.UIManager():getUIViewByName("chongzhi"):setUserString("SrcUIName", "Playground_Poker")
			_G.UIManager():FireEvent2f(_G.UE_SHOW, 1, 0, "chongzhi")

		elseif okType == "BuyDiamond2" then -- 游戏进行中跳转充值界面
			_G.UIManager():getUIViewByName("chongzhi"):setUserString("SrcUIName", "Playground_Poker")
			_G.UIManager():FireEvent2f(_G.UE_SHOW, 1, 1, "chongzhi")

		elseif okType == "GetReward" then -- 结算奖励返回主界面
			_G.sendC2SCmd("kursaal:poker:drawAward:0")
			_G.UIManager():FireEvent(_G.UE_HIDE, "Playground_Poker")
			_G.UIManager():FireEvent(_G.UE_SHOW, "main")

		end
		this:hide()
	end
end

function onTouch(_sender, _type)
	local name = _sender:getName()
	if name == "no_tips_check" then
		if okType == "BuyCard" then 
			if no_tips_check:getSelectedState() then
				_G.SuperTools():setValue("pokerCardTip","1")
			else
				_G.SuperTools():setValue("pokerCardTip","0")
			end
		elseif okType == "BuyGame" then
			if no_tips_check:getSelectedState() then
				_G.SuperTools():setValue("pokerGameTip","1")
			else
				_G.SuperTools():setValue("pokerGameTip","0")
			end
		end 
	end
end