local select_pic
local single_Btn
local select_pic
local txtsingle
local txtdouble
local xiazhuType
local xiazhuNum

function init()
	local rootNode = this:getLayout();
	
	select_pic = _G.CTypeCast:findImageView(rootNode, "select_pic");
	select_pic:setVisible(false)
	single_Btn = _G.CTypeCast:findButton(rootNode, "single_Btn");
	double_Btn = _G.CTypeCast:findButton(rootNode, "double_Btn");
	txtsingle = _G.CTypeCast:findText(rootNode, "txtsingle");
	txtdouble = _G.CTypeCast:findText(rootNode, "txtdouble");

	local txttitle = _G.CTypeCast:findText(rootNode, "txttitle");
	local txtok = _G.CTypeCast:findText(rootNode, "txtok");
	txttitle:setString(_G.TextManager():getText("dice_xiazhuChoose"))
	txtok:setString(_G.TextManager():getText("beibao1"));
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2, _arg3)
	if _ue == _G.UE_SHOW then
		_G.print("----singledouble choose--_arg0, _arg1, _arg2--", _arg0, _arg1, _arg2)
		xiazhuType = _arg0
		xiazhuNum = 0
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
		
		if _arg3 == 0 then
			select_pic:setVisible(true)
			xiazhuNum = _arg2
		else
			select_pic:setVisible(false)
			xiazhuNum = 0
		end
		
		if _arg1 > 0 then
			if _arg1 == 1 then
				if _arg2 == 1 then
					select_pic:setPosition(single_Btn:getPosition())
				elseif _arg2 == 2 then
					select_pic:setPosition(double_Btn:getPosition())
				end
			elseif _arg1 == 2 then
				if _arg2 == 1 then
					select_pic:setPosition(single_Btn:getPosition())
				elseif _arg2 == 2 then
					select_pic:setPosition(double_Btn:getPosition())
				end
			elseif _arg1 == 3 then
				select_pic:setPosition(single_Btn:getPosition())
			elseif _arg4 == 4 then
				select_pic:setPosition(double_Btn:getPosition())
			end
		end

		this:show();
	elseif _ue == _G.UE_HIDE then
		this:hide();
	end

end

function onLoadJson(_result, _jsonString)

end

function onClick(_sender)
	local name = _sender:getName();
	if name == "single_Btn" then
		select_pic:setVisible(true)
		select_pic:setPosition(single_Btn:getPosition())
		if xiazhuType == 3 then
			xiazhuNum = 3
		elseif xiazhuType == 1 then
			xiazhuNum = 1
		else
			xiazhuNum = 1
		end
	elseif name == "double_Btn" then
		select_pic:setVisible(true)
		select_pic:setPosition(double_Btn:getPosition())
		if xiazhuType == 3 then
			xiazhuNum = 4
		elseif xiazhuType == 1 then
			xiazhuNum = 2
		else
			xiazhuNum = 2
		end
	elseif name == "ok_Btn" then
		if xiazhuNum == 0 then
			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("dice_chooseXiazhuType"), "", "", "tanchukuang");
			return
		end
		_G.UIManager():FireEvent2f(_G.UE_UPDATE, xiazhuType, xiazhuNum, "dice_play");
		this:hide()
	elseif name == "close_Btn" then
		this:hide()
	end
end
