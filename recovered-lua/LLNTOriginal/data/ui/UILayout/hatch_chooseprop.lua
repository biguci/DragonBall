--[[
	选择道具
--]]
local itemPos = {}
local itemTB = {}
local itemSel
local clickNum
local curClickItemID = -1
local eggId = -1
local propId = -1
local touchDownTime = -1
local curClickState = 1  --当前确定按钮state: 0卸下,1穿戴，2替换

local txtbtnok

function init()
	local rootNode = this:getLayout();

	itemPos[1] = {{398, 205}}
	itemPos[2] = {{290, 205},{510, 205}}
	itemPos[3] = {{183, 205}, {398, 205}, {613, 205}}

	itemSel = _G.CTypeCast:findImageView(rootNode, "itemSel"); 
	itemSel:setVisible(false)
	local txt_tip = _G.CTypeCast:findText(rootNode, "txt_tip"); 
	local richTip = _G.RichText:create(txt_tip,true);
	txtbtnok = _G.CTypeCast:findText(rootNode, "txtbtnok"); 
	local txtbtnoff = _G.CTypeCast:findText(rootNode, "txtbtnoff"); 
	txtbtnoff:setString(_G.TextManager():getText("disboard"))
	richTip:setString(_G.TextManager():getText("hatch_useproptip"))

	for i=1,2 do
		itemTB[i] = {}
		itemTB[i].btn = _G.CTypeCast:findButton(rootNode, "item_"..i); 
		itemTB[i].kuan = _G.CTypeCast:findImageView(rootNode, "itemkuan_"..i); 
		itemTB[i].icon = _G.CTypeCast:findImageView(rootNode, "itemicon_"..i); 
		itemTB[i].name = _G.CTypeCast:findText(rootNode, "itemname_"..i); 
		itemTB[i].num = _G.CTypeCast:findText(rootNode, "itemnum_"..i);
		itemTB[i].btn:setVisible(false) 
	end
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)
	if _ue == _G.UE_SHOW then
		clickNum = -1
		eggId = _arg0
		curClickItemID, propId = _arg1, _arg1
		_G.print("--chooseprop--_arg0, _arg1------",_arg0, _arg1)
		_G.sendC2SCmd("hatch:openPropUi:".._arg0);
		this:show();
	elseif _ue == _G.UE_HIDE then
		this:hide();
	end
end

function onLoadJson(_result, _jsonString)
	if _jsonString == nil then
        return;
    end
	_G.print("chooseprop:  ".._jsonString)
	local content = _G.cjson.decode(_jsonString);
	initData(content.props)
end

function initData(data)
	setItemPos(#data)

	for k,v in _G.pairs(data) do
		itemTB[k].btn:setVisible(true) 
		local itemBase = _G.ItemTable():getItemById(v.propId);
		local starLv = itemBase.startLv
		itemTB[k].btn:loadTextureNormal(_G.getPinjieBackground(starLv))
		itemTB[k].btn:loadTexturePressed(_G.getPinjieBackground(starLv))
		itemTB[k].kuan:loadTexture(_G.getPinjieColor(starLv))
		itemTB[k].icon:loadTexture(itemBase.photoId)
		itemTB[k].name:setString(itemBase.name)
		itemTB[k].num:setString("x"..v.propNum)
		itemTB[k].btn:setUserString("itemId", v.propId)

		if propId == v.propId then
			curClickState = 0
			itemSel:setVisible(true)
			itemSel:setPosition(itemTB[k].btn:getPosition())
			txtbtnok:setString(_G.TextManager():getText("disboard"))
		elseif propId == 0 and k == 1 then
			--没有装备道具时，默认选中第1个
			curClickItemID = v.propId
			curClickState = 1
			itemSel:setVisible(true)
			itemSel:setPosition(itemTB[1].btn:getPosition())
			txtbtnok:setString(_G.TextManager():getText("queding"))
		end
	end
end


function onTouch(_sender, _type)
	local name = _sender:getName();
	_G.print("onTouch _type, name:  ", _type, name);
	--0 begin  1 move  2 end  3 cancel
	if _G.SuperTools():hasTag(name, "item") == true then  
		local index = _G.SuperTools():getNumByWidgetName(name, "_")
		local itemId = _sender:getUserString("itemId")
		itemId = _G.tonumber(itemId)
		curClickItemID = itemId
		if _type == 0 then
			_G.print("onTouch begin");
			touchDownTime = 0
			_G.MyTimer():registerAgent("onTouch_Key", "onTouchFun", this:getName(), 1, -1, true); 
		elseif _type == 2 then
			_G.print("onTouch end");
			if clickNum ~= index then
				itemSel:setVisible(true)
				itemSel:setPosition(itemTB[index].btn:getPosition())
				clickNum = index
			else
				clickNum = -1
			end
			touchDownTime = 0
			_G.MyTimer():unregisterAgent("onTouch_Key", this:getName());
			return
		end
	end
end

function onTouchFun()
	touchDownTime = touchDownTime + 1
	if touchDownTime >= 2 then
		_G.MyTimer():unregisterAgent("onTouch_Key", this:getName());
		_G.UIManager():FireEvent1s(_G.UE_SHOW, curClickItemID, "tanchu_tips");
	end
end

function onClick(_sender)
	local name = _sender:getName();

	if _G.SuperTools():hasTag(name, "item") == true then  
		local index = _G.SuperTools():getNumByWidgetName(name, "_")
		local itemId = _sender:getUserString("itemId")
		itemId = _G.tonumber(itemId)
		curClickItemID = itemId
		if clickNum ~= index then
			itemSel:setVisible(true)
			itemSel:setPosition(itemTB[index].btn:getPosition())
			clickNum = index
		else
			clickNum = -1
		end

		if propId == 0 then
			txtbtnok:setString(_G.TextManager():getText("queding"))
		elseif propId == itemId then
			txtbtnok:setString(_G.TextManager():getText("disboard"))
		else
			curClickState = 2
			txtbtnok:setString(_G.TextManager():getText("yingxiong_xiangqingtxtreplace"))
		end

		return
	end

	if name == "close_Btn" then
		this:hide();
	elseif name == "btn_ok" then
		if curClickState == 1 or curClickState == 2 then
			_G.sendC2SCmd("hatch:chooseProp:"..eggId..":"..curClickItemID);
		else
			_G.sendC2SCmd("hatch:dischargeProp:"..eggId..":"..curClickItemID);
		end
		this:hide();
	elseif name == "btn_off" then
		if curClickItemID < 1 then
			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("hatch_nochooseitem"), "", "", "tanchukuang");
			return
		end

		if propId < 1 then
			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("hatch_noputprop"), "", "", "tanchukuang");
			return
		end
		
		_G.sendC2SCmd("hatch:dischargeProp:"..eggId..":"..curClickItemID);
		this:hide();
	end
end

function setItemPos(itemNum)
	for k,v in _G.pairs(itemTB) do
		if k <= itemNum then
			v.btn:setVisible(true)
			v.btn:setPositionXY(itemPos[itemNum][k][1], itemPos[itemNum][k][2])
		else
			v.btn:setVisible(false)
		end
	end
end