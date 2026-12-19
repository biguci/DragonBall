local txtsingle
local txtdouble
local single_Btn
local double_Btn
local dian_sel
local txt_xiazhuType

local txt_yaoshai
local txt_gemNum
local xiazhuNum
local shaiPic
local gemPic
local Panel_chooseDian
local Panel_xiazhu

local btnTextTB = {}

local chooseDianNum = 0  --围骰选择点数
local chooseGemNum = 0
local maxXiaZhu = 1000  --最大下注
local choosePlayType = 0  --大小，单双，围骰  1,2,3
local choosePlayNum = 0	--大，小，单，双，围骰， 全围
local limitCount = 0
local btnStatePic = {}

function init()
	local rootNode = this:getLayout();

	btnStatePic = {"20477", "20464"} --正常，选中

	btnTextTB[1] = {_G.TextManager():getText("dice_big"), _G.TextManager():getText("dice_small")}
	btnTextTB[2] = {_G.TextManager():getText("dice_single"), _G.TextManager():getText("dice_double")}
	btnTextTB[3] = {_G.TextManager():getText("dice_wei"), _G.TextManager():getText("dice_quanwei")}

	shaiPic = _G.CTypeCast:findImageView(rootNode, "shaiPic");
	xiazhubg = _G.CTypeCast:findImageView(rootNode, "xiazhubg");
	choosedianbg = _G.CTypeCast:findImageView(rootNode, "choosedianbg");  --围骰
	dian_sel = _G.CTypeCast:findImageView(rootNode, "dian_sel");
	gemPic = _G.CTypeCast:findImageView(rootNode, "gemPic");

	Panel_chooseDian = _G.CTypeCast:findLayout(rootNode, "Panel_chooseDian");
	Panel_xiazhu = _G.CTypeCast:findLayout(rootNode, "Panel_xiazhu");

	dian_sel:setVisible(false)
	shaiPic:setVisible(false)

	txtsingle = _G.CTypeCast:findText(rootNode, "txtsingle");
	txtdouble = _G.CTypeCast:findText(rootNode, "txtdouble");
	txt_gemNum = _G.CTypeCast:findText(rootNode, "txt_gemNum");
	xiazhuNum = _G.CTypeCast:findText(rootNode, "xiazhuNum");
	txt_yaoshai = _G.CTypeCast:findText(rootNode, "txt_yaoshai");

	local xiazhuTypeTip = _G.CTypeCast:findText(rootNode, "xiazhuTypeTip");
	txt_xiazhuType = _G.CTypeCast:findText(rootNode, "txt_xiazhuType");
	single_Btn = _G.CTypeCast:findButton(rootNode, "single_Btn");
	double_Btn = _G.CTypeCast:findButton(rootNode, "double_Btn");
	
	xiazhuTypeTip:setString(_G.TextManager():getText("dice_xiazhuType"))
	txt_yaoshai:setString(_G.TextManager():getText("dice_yaoshai"))
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)
	if _ue == _G.UE_SHOW then
		choosePlayType = _arg0
		choosePlayNum = 0
		chooseGemNum = 0
		chooseDianNum = 0
		limitCount = _arg1
		txt_gemNum:setString(chooseGemNum)
		Panel_chooseDian:setVisible(false)
		txt_xiazhuType:setString(_G.TextManager():getText("none"))
		gemPic:setVisible(false)
		if _arg0 == 1 then  
			txtsingle:setString(_G.TextManager():getText("dice_big"))
			txtdouble:setString(_G.TextManager():getText("dice_small"))
		elseif _arg0 == 2 then  
			txtsingle:setString(_G.TextManager():getText("dice_single"))
			txtdouble:setString(_G.TextManager():getText("dice_double"))
		elseif _arg0 == 3 then 
			txtsingle:setString(_G.TextManager():getText("dice_wei"))
			txtdouble:setString(_G.TextManager():getText("dice_quanwei"))
		end

		single_Btn:loadTextureNormal(btnStatePic[1])
		single_Btn:loadTexturePressed(btnStatePic[1])
		double_Btn:loadTextureNormal(btnStatePic[1])
		double_Btn:loadTexturePressed(btnStatePic[1])

		this:show();
	elseif _ue == _G.UE_HIDE then
		this:hide();
	end

end

function onLoadJson(_result, _jsonString)

end

function onClick(_sender)
	local name = _sender:getName();
	if _G.SuperTools():hasTag(name, "dianBtn") == true then  
		local index = _G.SuperTools():getNumByWidgetName(name, "_");
		dian_sel:setVisible(true)
		dian_sel:setPosition(_sender:getPosition())
		shaiPic:setVisible(true)
		chooseDianNum = index
		shaiPic:loadTexture(_G.smallShai[index])
		return;
	end
	if name == "btn_ok" then
		_G.print("---choosePlayType, choosePlayNum, chooseGemNum---", choosePlayType, choosePlayNum, chooseGemNum)
		local diamondNum = _G.UserManager():getRmb();
		if limitCount < 1 then
			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("dice_useAll"), "", "", "tanchukuang");
			return
		end

		if chooseGemNum > diamondNum then
			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("notEnoughRmb"), "", "diceLessGem", "tanchukuang");
			this:hide()
			return
		end
		if choosePlayNum == 0 then
			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("dice_chooseXiazhuType"), "", "", "tanchukuang");
			return
		elseif chooseGemNum < 1 then
			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("dice_xiazhuTip"), "", "", "tanchukuang");
			return
		elseif chooseDianNum == 0 and choosePlayNum == 3 then
			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("dice_chooseDian"), "", "", "tanchukuang");
			return
		end

		if choosePlayType == 3 then
			if choosePlayNum == 3 then  --围骰
				_G.sendC2SCmd("kursaal:dice:diceStake:"..choosePlayNum..":"..chooseDianNum..":"..chooseGemNum);
			else  --全围
				_G.sendC2SCmd("kursaal:dice:diceStake:"..choosePlayNum..":".."0"..":"..chooseGemNum);
			end
		else
			_G.sendC2SCmd("kursaal:dice:diceStake:"..choosePlayType..":"..choosePlayNum..":"..chooseGemNum);
		end
		_G.UIManager():FireEvent4f(_G.UE_UPDATE, choosePlayType, choosePlayNum, chooseGemNum, chooseDianNum, "dice_play");
		this:hide()
	elseif name == "close_Btn" then
		this:hide()
	elseif name == "single_Btn" then
		single_Btn:loadTextureNormal(btnStatePic[2])
		single_Btn:loadTexturePressed(btnStatePic[2])
		double_Btn:loadTextureNormal(btnStatePic[1])
		double_Btn:loadTexturePressed(btnStatePic[1])

		Panel_xiazhu:setVisible(true)
		shaiPic:setVisible(false)
		gemPic:setVisible(true)

		if choosePlayType == 1 then
			Panel_chooseDian:setVisible(false)
			choosePlayNum = 1
		elseif choosePlayType == 2 then
			Panel_chooseDian:setVisible(false)
			choosePlayNum = 1
		elseif choosePlayType == 3 then
			Panel_chooseDian:setVisible(true)
			choosePlayNum = 3
		end
		showChooseInfo()
	elseif name == "double_Btn" then
		single_Btn:loadTextureNormal(btnStatePic[1])
		single_Btn:loadTexturePressed(btnStatePic[1])
		double_Btn:loadTextureNormal(btnStatePic[2])
		double_Btn:loadTexturePressed(btnStatePic[2])

		gemPic:setVisible(true)
		Panel_chooseDian:setVisible(false)
		Panel_xiazhu:setVisible(true)
		shaiPic:setVisible(false)
		dian_sel:setVisible(false)
		chooseDianNum = 0

		if choosePlayType == 1 then
			choosePlayNum = 2
		elseif choosePlayType == 2 then
			choosePlayNum = 2
		elseif choosePlayType == 3 then
			choosePlayNum = 4
		end
		showChooseInfo()
	elseif name == "reduce_btn" then
		gemPic:setVisible(true)
		chooseGemNum = chooseGemNum - 1
		if chooseGemNum <= 0 then 
			chooseGemNum = 0 
		end
		
		txt_gemNum:setString(chooseGemNum)
		showChooseInfo()
	elseif name == "reduce_btn2" then
		gemPic:setVisible(true)
		chooseGemNum = chooseGemNum - 10
		if chooseGemNum <= 0 then 
			chooseGemNum = 0 
		end
		txt_gemNum:setString(chooseGemNum)
		showChooseInfo()
	elseif name == "reduce_btn3" then
		gemPic:setVisible(true)
		chooseGemNum = chooseGemNum - 50
		if chooseGemNum <= 0 then 
			chooseGemNum = 0 
		end
		
		txt_gemNum:setString(chooseGemNum)
		showChooseInfo()
	elseif name == "add_btn" then
		gemPic:setVisible(true)
		if chooseGemNum == maxXiaZhu then
			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText2("dice_overtop", maxXiaZhu), "", "", "tanchukuang");
			return;
		end
		if chooseGemNum + 1 > maxXiaZhu then
			chooseGemNum = maxXiaZhu
		else
			chooseGemNum = chooseGemNum + 1
		end
		txt_gemNum:setString(chooseGemNum)
		showChooseInfo()
	elseif name == "add_btn2" then
		gemPic:setVisible(true)
		if chooseGemNum == maxXiaZhu then
			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText2("dice_overtop", maxXiaZhu), "", "", "tanchukuang");
			return;
		end
		if chooseGemNum + 10 > maxXiaZhu then
			chooseGemNum = maxXiaZhu
		else
			chooseGemNum = chooseGemNum + 10
		end
		
		txt_gemNum:setString(chooseGemNum)
		showChooseInfo()
	elseif name == "add_btn3" then
		gemPic:setVisible(true)
		if chooseGemNum == maxXiaZhu then
			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText2("dice_overtop", maxXiaZhu), "", "", "tanchukuang");
			return;
		end
		if chooseGemNum + 50 > maxXiaZhu then
			chooseGemNum = maxXiaZhu
		else
			chooseGemNum = chooseGemNum + 50
		end
		
		txt_gemNum:setString(chooseGemNum)
		showChooseInfo()
	end
end

function showChooseInfo()
	if choosePlayType == 1 then
		txt_xiazhuType:setString(btnTextTB[choosePlayType][choosePlayNum])
		if choosePlayNum == 0 then
			xiazhuNum:setString(chooseGemNum)
		else
			xiazhuNum:setString(chooseGemNum.."  ".."1:1")
		end
	elseif choosePlayType == 2 then
		txt_xiazhuType:setString(btnTextTB[choosePlayType][choosePlayNum])
		if choosePlayNum == 0 then
			xiazhuNum:setString(chooseGemNum)
		else
			xiazhuNum:setString(chooseGemNum.."  ".."1:1")
		end
	elseif choosePlayType == 3 then
		if choosePlayNum == 3 then  
			txt_xiazhuType:setString(btnTextTB[3][1])
			if choosePlayNum == 0 then
				xiazhuNum:setString(chooseGemNum)
			else
				xiazhuNum:setString(chooseGemNum.."  ".."1:150")
			end

			shaiPic:loadTexture(shaiPic:loadTexture(_G.smallShai[chooseDianNum]))
		else
			txt_xiazhuType:setString(btnTextTB[3][2])
			if choosePlayNum == 0 then
				xiazhuNum:setString(chooseGemNum)
			else
				xiazhuNum:setString(chooseGemNum.."  ".."1:24")
			end
		end
	end
	if choosePlayNum == 0 then
		txt_xiazhuType:setString(_G.TextManager():getText("none"))
	end
end
