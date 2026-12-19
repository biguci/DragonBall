local itemTB = {}
local itemPos = {}
function init()
	local rootNode = this:getLayout();
	
	itemPos[1] = {{640, 205}}
	itemPos[2] = {{515, 205},{740, 205}}

	for i=1,2 do
		itemTB[i] = {}
		itemTB[i].btn = _G.CTypeCast:findButton(rootNode, "item_"..i); 
		itemTB[i].kuan = _G.CTypeCast:findImageView(rootNode, "itemkuan_"..i);
		itemTB[i].icon = _G.CTypeCast:findImageView(rootNode, "itemicon_"..i);
		itemTB[i].num = _G.CTypeCast:findText(rootNode, "itemnum_"..i); 
		itemTB[i].name = _G.CTypeCast:findText(rootNode, "itemname_"..i); 
		itemTB[i].btn:setVisible(false)
		if i == 2 then
			itemTB[i].name:setVisible(false)
		end
	end
	
	local txtbtnok = _G.CTypeCast:findText(rootNode, "txtbtnok"); 
	local txt_extra = _G.CTypeCast:findText(rootNode, "txt_extra"); 
    local title = _G.CTypeCast:findText(rootNode, "title"); 

	txtbtnok:setString(_G.TextManager():getText("queding"))
	txt_extra:setString(_G.TextManager():getText("fish_tips44"))
    title:setString(_G.TextManager():getText("hatch_successful"))
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)
	if _ue == _G.UE_SHOW then
		this:show();
	elseif _ue == _G.UE_HIDE then
		this:hide();
	end

end

function onLoadJson(_result, _jsonString)
	if _jsonString == nil then
		return;
	end
	_G.print("---hatch successful:  ".._jsonString);
	local content = _G.cjson.decode(_jsonString);
	initData(content)
	this:show();
end

function initData(data)
	local Type = data["t"];
    local ItemId = data["id"];
    local start = data["s"];
    local num = data["v"];

    local itemBase;
    local photoId;
    local kuangIcon;
    local bgIcon;
    local name;

    if 0 == Type then                                                              --金币
        itemBase = _G.ItemTable():getItemById("8717");    
        ItemId = 8717
    elseif 1 == Type then                                                         --钻石
        itemBase = _G.ItemTable():getItemById("8719");
        ItemId = 8719
    elseif 4 == Type then                                                         --道具
        itemBase = _G.ItemTable():getItemById(ItemId);
    elseif 5 == Type then                                                         --英雄
        ItemId = num;
        local heroData = _G.HeroTable():getItemById(ItemId);
        name = heroData.name;
        photoId =  heroData.photoId;
        kuangIcon = _G.getPinjieColor(start);
        bgIcon = _G.getPinjieBackground(start);
        num = data["n"];
    elseif 8 == Type then                                                         --徽章
        itemBase = _G.ItemTable():getItemById("8721");
        ItemId = 8721;
    end

    if Type ~= 5 then     
        itemTB[1].btn:setEnabled(true)
        itemTB[2].btn:setEnabled(true)                                                          --除了英雄类的其他统一处理
        photoId = itemBase.photoId;
        starLv = itemBase.startLv;
        name = itemBase.name;
        kuangIcon = _G.getPinjieColor(starLv);
        bgIcon = _G.getPinjieBackground(starLv);
        itemTB[1].btn:setUserString("id", ItemId);
        itemTB[2].btn:setUserString("id", ItemId);
    else
        itemTB[1].btn:setEnabled(false)
        itemTB[2].btn:setEnabled(false)    
    end

    itemTB[1].num:setString("x"..num)
    itemTB[1].btn:setVisible(true)
    itemTB[1].btn:loadTextureNormal(bgIcon)
    itemTB[1].btn:loadTexturePressed(bgIcon)
    itemTB[1].btn:loadTextureDisabled(bgIcon)
    itemTB[1].name:setString(name)

    itemTB[1].icon:loadTexture(photoId)
    itemTB[1].kuan:loadTexture(kuangIcon)
    itemTB[2].btn:setVisible(data.double == 1)
    if data.double == 0 then
    	itemTB[1].btn:setPositionXY(itemPos[1][1][1], itemPos[1][1][2])
    else
    	itemTB[2].num:setString("x"..num)
        itemTB[2].btn:loadTextureNormal(bgIcon)
        itemTB[2].btn:loadTexturePressed(bgIcon)
        itemTB[2].btn:loadTextureDisabled(bgIcon)
        itemTB[2].name:setString(name)

        itemTB[2].icon:loadTexture(photoId)
        itemTB[2].kuan:loadTexture(kuangIcon)

    	itemTB[1].btn:setPositionXY(itemPos[2][1][1], itemPos[2][1][2])
    	itemTB[2].btn:setPositionXY(itemPos[2][2][1], itemPos[2][2][2])
    end
end

function onClick(_sender)
	local name = _sender:getName();
	if _G.SuperTools():hasTag(name, "item_") == true then  
		local index = _G.SuperTools():getNumByWidgetName(name, "_")
		local itemId = _sender:getUserString("id");
		_G.UIManager():FireEvent1s(_G.UE_SHOW, _G.tonumber(itemId), "tanchu_tips")
		return
	end
	if name == "btn_ok" then
		this:hide();
	end
end
