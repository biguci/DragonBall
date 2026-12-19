--[[
	装饰物界面
--]]
local rootNode
local itemTBWidget = {}
local eggId = -1
local curMaxHasLockedDanPos = 1
local richDesc
local btn_left
local btn_right
local hatchStatus = 1
local adorningsTB = {}

function init()
	rootNode = this:getLayout();
	
	for i=1,3 do
		itemTBWidget[i] = {}
		itemTBWidget[i].btn = _G.CTypeCast:findButton(rootNode, "itembg_"..i); 
		itemTBWidget[i].icon = _G.CTypeCast:findImageView(rootNode, "itemicon_"..i); 
		itemTBWidget[i].kuan = _G.CTypeCast:findImageView(rootNode, "itemkuan_"..i); 
		itemTBWidget[i].name = _G.CTypeCast:findText(rootNode, "itemname_"..i); 
		itemTBWidget[i].jiaPic = _G.CTypeCast:findImageView(rootNode, "jiaPic_"..i); 
		itemTBWidget[i].icon:setVisible(false)
		itemTBWidget[i].name:setVisible(false)
	end

	btn_left = _G.CTypeCast:findButton(rootNode, "btn_left"); 
	btn_right = _G.CTypeCast:findButton(rootNode, "btn_right"); 

	local txt_prodesc = _G.CTypeCast:findText(rootNode, "txt_prodesc"); 
	richDesc = _G.RichText:create(txt_prodesc,true);
	richDesc:setVisible(false)
	local title = _G.CTypeCast:findText(rootNode, "title"); 
	title:setString(_G.TextManager():getText("hatch_ornamenttxt"))
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)
	if _ue == _G.UE_SHOW then
		_G.print("---ornament--_arg0, _arg1--", _arg0, _arg1)
		eggId = _arg0  --0--3
		curMaxHasLockedDanPos = _arg1	--1--4
		btn_left:setVisible(curMaxHasLockedDanPos > 1)
		btn_right:setVisible(curMaxHasLockedDanPos > 1)

		_G.sendC2SCmd("hatch:openAdorningUi:".._arg0);
		this:show();
	elseif _ue == _G.UE_HIDE then
		this:hide();
	end
end

function onLoadJson(_result, _jsonString)
	if _jsonString == nil then
        return;
    end
	_G.print("omament  _jsonString:  ".._jsonString)
	local content = _G.cjson.decode(_jsonString);
	initData(content)
	adorningsTB = content.adornings
	_G.HATCH_ADORN_HASPLACE = content.adornings --装饰物选择界面排序要用到
end

function initData(data)
	local reduceTime = 0
	for k,v in _G.pairs(data.adornings) do
		itemTBWidget[k].icon:setVisible(v.adorningId ~= 0)
		itemTBWidget[k].jiaPic:setVisible(v.adorningId == 0)
		
		if v.adorningId > 0 then
			richDesc:setVisible(true)
			local itemBase = _G.ItemTable():getItemById(v.adorningId);
			local starLv = itemBase.startLv
			itemTBWidget[k].btn:loadTextureNormal(_G.getPinjieBackground(starLv))
			itemTBWidget[k].btn:loadTexturePressed(_G.getPinjieBackground(starLv))
			itemTBWidget[k].icon:loadTexture(itemBase.photoId)
			itemTBWidget[k].kuan:loadTexture(_G.getPinjieColor(starLv))
			itemTBWidget[k].name:setString(itemBase.name)
			itemTBWidget[k].name:setVisible(true)
			itemTBWidget[k].btn:setUserString("bagId", v.bagId)
		else
			itemTBWidget[k].btn:loadTextureNormal(_G.getPinjieBackground(1))
			itemTBWidget[k].btn:loadTexturePressed(_G.getPinjieBackground(1))
			itemTBWidget[k].kuan:loadTexture(_G.getPinjieColor(1))
			itemTBWidget[k].name:setVisible(false)
			itemTBWidget[k].btn:setUserString("bagId", "0")
		end
		
	end

	richDesc:setString(data.adorningDesc)
	hatchStatus = data.hatchStatus
end

function onClick(_sender)
	local name = _sender:getName();

	if _G.SuperTools():hasTag(name, "itembg") == true then
		if hatchStatus > 0 then
			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("hatch_nochange"), "", "", "tanchukuang");
			return
		end

		local index = _G.SuperTools():getNumByWidgetName(name, "_") - 1
		local bagId = adorningsTB[index + 1].bagId
		_G.UIManager():FireEvent1s2f(_G.UE_SHOW, bagId, eggId, index, "hatch_ornament_place");
		return
	end

	if name == "close_Btn" then
		this:hide()
	elseif name == "btn_left" then
		if eggId <= 0 then 
			eggId = curMaxHasLockedDanPos - 1
		else
			eggId = eggId - 1
		end
		
		local HatchData = _G.HatchTable():getItemById(eggId+1);
		local freeOpenLv = HatchData.freeOpenLv
		_G.TeamManager():setHatchParentLv(freeOpenLv)
		_G.sendC2SCmd("hatch:openUi:"..eggId);
		_G.sendC2SCmd("hatch:openAdorningUi:"..eggId);
	elseif name == "btn_right" then
		if eggId >= curMaxHasLockedDanPos - 1 then 
			eggId = 0
		else
		 	eggId = eggId + 1 
		end
		
		local HatchData = _G.HatchTable():getItemById(eggId+1);
		local freeOpenLv = HatchData.freeOpenLv
		_G.TeamManager():setHatchParentLv(freeOpenLv)
		_G.sendC2SCmd("hatch:openUi:"..eggId);
		_G.sendC2SCmd("hatch:openAdorningUi:"..eggId);
	end
end
