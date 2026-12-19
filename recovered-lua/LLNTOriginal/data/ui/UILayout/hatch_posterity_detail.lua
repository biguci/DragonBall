--[[
	后代详情
--]]
local itemWidgetTB = {}
local layWidgetTB = {}
local curClickId
local recordList
local recordItem

function init()
	local rootNode = this:getLayout();
	
	local layer = _G.UIManager():getUIViewByName("Item_hatch_posterity"):getLayout():findChildByName("itemLayout");
	recordItem = _G.CTypeCast:cast_Layout(layer);

	for i=1,3 do
		itemWidgetTB[i] = {}
		itemWidgetTB[i].itembg = _G.CTypeCast:findButton(rootNode, "itembg_"..i);
		itemWidgetTB[i].itemicon = _G.CTypeCast:findImageView(rootNode, "itemicon_"..i);
		itemWidgetTB[i].itemkuan = _G.CTypeCast:findImageView(rootNode, "itemkuan_"..i);
		itemWidgetTB[i].num = _G.CTypeCast:findText(rootNode, "itemnum_"..i);
		itemWidgetTB[i].itembg:setVisible(false)
		itemWidgetTB[i].num:setVisible(false)
	end

	--下方描述
	--[[
	for i=1,3 do
		layWidgetTB[i] = {}
		layWidgetTB[i].layout = _G.CTypeCast:findLayout(rootNode, "Panel_record"..i);
		layWidgetTB[i].date = _G.CTypeCast:findText(rootNode, "date_"..i);
		layWidgetTB[i].time = _G.CTypeCast:findText(rootNode, "time_"..i);
		layWidgetTB[i].desc = _G.CTypeCast:findText(rootNode, "desc_"..i);
		layWidgetTB[i].layout:setVisible(false)
	end
	--]]
	recordList = _G.CTypeCast:findListView(rootNode, "record_list");

	local title = _G.CTypeCast:findText(rootNode, "title");
	local txt_record = _G.CTypeCast:findText(rootNode, "txt_record");

	title:setString(_G.TextManager():getText("hatch_laterdetail"))
	txt_record:setString(_G.TextManager():getText("hatch_recorder"))
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)
	if _ue == _G.UE_SHOW then
		_G.sendC2SCmd("hatch:descendantDetail:".._arg0);
		this:show();
	elseif _ue == _G.UE_HIDE then
		this:hide();
	end
end

function onLoadJson(_result, _jsonString)
	local content =_G.cjson.decode(_jsonString);
	_G.print("posterity detail onLoadJson:  ".._jsonString);
	initData(content)
end

function initData(data)
	--[[
	for k,v in _G.pairs(data.detailDesc) do
		layWidgetTB[k].layout:setVisible(true)
		layWidgetTB[k].date:setString(v.date)
		layWidgetTB[k].time:setString(v.time)
		layWidgetTB[k].desc:setString(v.desc)
	end
	]]
	recordList:removeAllItems();
	recordList:jumpToTop();
	
	_G.table.sort(data.detailDesc,function(a,b) return a.time > b.time end) 
	
	for k,v in _G.pairs(data.detailDesc) do
		local newLayout = recordItem:clone();
		recordList:pushBackCustomItem(newLayout);

		local desc = _G.CTypeCast:findText(newLayout, "desc");
		local time = _G.CTypeCast:findText(newLayout, "time");
		local date = _G.CTypeCast:findText(newLayout, "date");

		date:setString(v.date)
		time:setString(v.time)
		desc:setString(v.desc)
	end
------------
	for k,v in _G.pairs(data.descendantDetail) do
		local Type = v["t"];
		local itemId = v["id"];
		local nums = v["v"];
		local start = v["s"];
		local isLight = v["isLight"];

		local photoId, startlv, bgId, kuangId,itemBase
		  if 0 == Type then                                                              --金币
            itemBase = _G.ItemTable():getItemById(itemId); 
        elseif 1 == Type then                                                         --钻石
            itemBase = _G.ItemTable():getItemById(itemId);
        elseif 4 == Type then                                                         --道具
            itemBase = _G.ItemTable():getItemById(itemId);
        elseif 5 == Type then                                                         --英雄
            itemId = nums;
            local heroData = _G.HeroTable():getItemById(itemId);
            name = heroData.name;
            photoId =  heroData.photoId;
            kuangIcon = _G.getPinjieColor(start);
            bgIcon = _G.getPinjieBackground(start);
            nums = v["n"]
        elseif 8 == Type then                                                         --徽章
            itemBase = _G.ItemTable():getItemById(itemId);
        end

        if Type ~= 5 then
	        photoId = itemBase.photoId;
	        starLv = itemBase.startLv;
	        kuangIcon = _G.getPinjieColor(starLv);
	        bgIcon = _G.getPinjieBackground(starLv);
	        itemWidgetTB[k].itembg:setUserString("id", itemId); 
	    else
	    	local heroData = _G.HeroTable():getItemById(itemId);
	    	starLv = heroData.defaultStar
	    	photoId =  heroData.photoId;
            kuangIcon = _G.getPinjieColor(starLv);
            bgIcon = _G.getPinjieBackground(starLv);
            itemWidgetTB[k].itembg:setUserString("id", itemId); 
            itemWidgetTB[k].itembg:setUserString("star", starLv); 
	    end
        if v.isLight == 0 then
        	itemWidgetTB[k].num:setVisible(false)
        	_G.SuperTools():batchSetColor(itemWidgetTB[k].itembg, _G.MyColor3B.GRAY3);
        else
        	itemWidgetTB[k].num:setString("x"..isLight*nums)
			itemWidgetTB[k].num:setVisible(true)
        	_G.SuperTools():batchSetColor(itemWidgetTB[k].itembg, _G.Color3B.WHITE);
        end
        
		itemWidgetTB[k].itembg:setVisible(true)
		itemWidgetTB[k].itembg:loadTextureNormal(bgIcon)
		itemWidgetTB[k].itembg:loadTexturePressed(bgIcon)
		itemWidgetTB[k].itemicon:loadTexture(photoId)
		itemWidgetTB[k].itemkuan:loadTexture(kuangIcon)
		itemWidgetTB[k].itembg:setUserString("id",itemId)
		itemWidgetTB[k].itembg:setUserString("Type",Type)
	end
end

function onClick(_sender)
	local name = _sender:getName();
	if _G.SuperTools():hasTag(name, "itembg") == true then
		local index = _G.SuperTools():getNumByWidgetName(name, "_");
		local itemId = _sender:getUserString("id")
		local Type = _sender:getUserString("Type")
		itemId = _G.tonumber(itemId)
		Type = _G.tonumber(Type)
		if Type ~= 5 then
			_G.UIManager():FireEvent1s(_G.UE_SHOW, itemId, "tanchu_tips");
		else
			--英雄
			local starLv = _sender:getUserString("star")
			starLv = _G.tonumber(starLv)
			_G.UIManager():FireEvent1s2f(_G.UE_SHOW, "templateHero", itemId, starLv,"yingxiong_xiangqing2");
		end 
 	end
	
	if name == "close_Btn" then
		this:hide()
	end
end
