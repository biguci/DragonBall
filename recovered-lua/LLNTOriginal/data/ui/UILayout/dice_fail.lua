local rootNode
local txt_xiazhu
local gemNum
local txt_dianshu
local chooseGemNum = 0
local dianPic
local dianshuPic1
local dianshuPic2
local dianshuPic3

local btnTextTB = {}

function init()
	rootNode = this:getLayout();
	
	btnTextTB[1] = {_G.TextManager():getText("dice_big"), _G.TextManager():getText("dice_small")}
	btnTextTB[2] = {_G.TextManager():getText("dice_single"), _G.TextManager():getText("dice_double")}
	btnTextTB[3] = {_G.TextManager():getText("dice_wei"), _G.TextManager():getText("dice_quanwei")}

	dianshuPic1 = _G.CTypeCast:findImageView(rootNode, "dianshuPic_1");
	dianshuPic2 = _G.CTypeCast:findImageView(rootNode, "dianshuPic_2");
	dianshuPic3 = _G.CTypeCast:findImageView(rootNode, "dianshuPic_3");

	txt_xiazhu = _G.CTypeCast:findText(rootNode, "txt_xiazhu");
	gemNum = _G.CTypeCast:findText(rootNode, "gemNum");
	txt_dianshu = _G.CTypeCast:findText(rootNode, "txt_dianshu");
	txt_dianshu:setString(_G.TextManager():getText("dice_opendian"))
	dianPic = _G.CTypeCast:findImageView(rootNode, "dianPic");
end

--dianshuTB, resultTB.type, resultTB.number, resultTB.winRmb, resultTB.rmb, resultTB.number
function onLuaEvent(_ue, _arg0, _arg1, _arg2, _arg3, _arg4, _arg5)
	if _ue == _G.UE_SHOW then
		_G.print("---fail--_arg0----", _arg0)
		local str = ""
		_arg1 = _G.tonumber(_arg1)
		_arg2 = _G.tonumber(_arg2)
		_arg3 = _G.tonumber(_arg3)
		_arg4 = _G.tonumber(_arg4)
		_arg5 = _G.tonumber(_arg5)

		if _arg1 == 1 or _arg1 == 2 then
			str = btnTextTB[_arg1][_arg2]
			dianPic:setVisible(false)
		elseif _arg1 == 3 then
			str = btnTextTB[3][1]
			dianPic:setVisible(true)
			dianPic:loadTexture(_G.smallShai[_arg2])
		elseif _arg1 == 4 then
			str = btnTextTB[3][2]
			dianPic:setVisible(false)
		end
		if _arg1 == 3 then
			txt_xiazhu:setString(_G.TextManager():getText("dice_xiazhuType")..str)
		else
			txt_xiazhu:setString(_G.TextManager():getText("dice_xiazhuType")..str)
		end
		
		chooseGemNum = _arg4
		
		local dianData = _G.split(_arg0, "_")
		dianshuPic1:loadTexture(_G.smallShai[_G.tonumber(dianData[1])])
		dianshuPic2:loadTexture(_G.smallShai[_G.tonumber(dianData[2])])
		dianshuPic3:loadTexture(_G.smallShai[_G.tonumber(dianData[3])])

		getPeiLv(_arg1)
		this:show();
	elseif _ue == _G.UE_HIDE then
		this:hide();
	end

end

function onLoadJson(_result, _jsonString)
	_G.print("dice win  _jsonString........".._jsonString)
	initdata(_jsonString);
end

function initdata(data)

end

function getPeiLv(choosetype)
	if choosetype == 1 then  --大小
		gemNum:setString(chooseGemNum.."  ".."1:1")
	elseif choosetype == 2 then  --单双
		gemNum:setString(chooseGemNum.."  ".."1:1")
	elseif choosetype == 3 then  --围骰
		gemNum:setString(chooseGemNum.."  ".."1:150")
	elseif choosetype == 4 then  --全围
		gemNum:setString(chooseGemNum.."  ".."1:24")
	end
end

function onClick(_sender)
	local name = _sender:getName();
	if name == "btn_ok" then
		_G.sendC2SCmd("kursaal:openUI:1");
		this:hide()
	end
end
