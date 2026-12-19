
local itemData = {};
local index = 1; 
local lvupexp = nil;
local curexp = nil;
local unionrmb = 0;
local todaycount = nil;
local length = nil;
local bagIdTab = {};
function init()
	local rootNode = this:getLayout(); 
	local layer = _G.UIManager():getUIViewByName("Item_lianmeng_guanghuan_zengjiajingyan"):getLayout():findChildByName("itemlayout");
	ItemLayout = _G.CTypeCast:cast_Layout(layer);
	add_exp_Btn = _G.CTypeCast:findButton(rootNode, "add_exp_Btn");
	add_exp_close = _G.CTypeCast:findButton(rootNode, "add_exp_close");
	exp_bar = _G.CTypeCast:findLoadingBar(rootNode, "exp_bar");
	exp_percent = _G.CTypeCast:findText(rootNode, "exp_percent"); 
	halo_lv = _G.CTypeCast:findTextBMFont(rootNode, "halo_lv");
	union_rmb = _G.CTypeCast:findTextBMFont(rootNode, "union_rmb");
	equip_list = _G.CTypeCast:findListView(rootNode, "equip_list");
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2, _arg3)

	if _ue == _G.UE_SHOW then
		this:show();
		halolv = _arg0;
		curexp = _arg1;
		lvupexp = _arg2;
		todaycount = _arg3;
		halo_lv:setString("LV"..halolv);
		exp_percent:setString(curexp.."/"..lvupexp);
		exp_bar:setPercent(curexp*100/lvupexp);
		unionrmb = 0;
		union_rmb:setString("0");
		itemData = {};
		bagIdTab = {};
		index = 1
		length = 0;
		equip_list_init();
	elseif _ue == _G.UE_HIDE then
		this:hide();
	elseif _ue == _G.UE_RECEIVE_BROADCAST then
		
	end

end

function onLoadJson(_result, _jsonString)
	_G.print(_jsonString);
end

function onClick(_sender)
	local name = _sender:getName();
	if name == "add_exp_close" then 
		this:hide();
		equip_list:removeAllItems();
	elseif name == "add_exp_Btn" then 
		local str = "";

		for k,v in _G.pairs(bagIdTab) do 
			str = str..v.."_".."1".."_";
		end	
		_G.print("str ========="..str)
		if str == "" then
			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("equip"), "", "", "tanchukuang");
		else
			_G.sendC2SCmd("tong:addHaloExp:"..str);	
		end
	end	
end

function equip_list_init()
	_G.BagManager():calculateAllItem(_G.ITEM_TYPE_EQUIP)
	local size = _G.BagManager():getItemByTypeSize();
	_G.print("size========================"..size)
	equip_list:removeAllItems();
	for i=0,size-1 do
		local itemSt = _G.BagManager():getItemByIndex(i);
		local bagId = itemSt.bagId;
		local itemId = itemSt.id;
		local havenum = itemSt.num;
		local itemBase = itemSt.baseData;
		local photoId = itemBase.photoId;
		local startLv = itemBase.startLv;
		local holaExp = itemBase.holaExp
		local heroIdStr = itemSt.heroIdStr;
		_G.print("heroIdStr========:"..heroIdStr)
		_G.print("holaExp========:"..holaExp)
		if holaExp > 0 and heroIdStr =="" then
			itemData[index] = {};
			itemData[index][1] = itemId;
			itemData[index][2] = holaExp;
			itemData[index][3] = havenum;
			itemData[index][4] = photoId;
			itemData[index][5] = startLv;
			itemData[index][6] = bagId;
			
			index = index + 1;
		
		end	

	end	
	equip_deal();
end	

function equip_deal()
	_G.print("======================#itemData:"..#itemData)
	equip_list:removeAllItems();
	for i = 0,#itemData-1 do
		local row = i / 5;
		local col = _G.SuperTools():rem(i, 5);
		local needItem = nil;
		local newLayout = nil;
		if col == 0 then
		    newLayout =  _G.SuperTools():buildArrangeLayout(ItemLayout,5,5);
			equip_list:pushBackCustomItem(newLayout);	
			--newLayout:setUserString("qiandaoid", ""..i);				
			needItem = newLayout:getChildByName("0");
		else

			needItem = equip_list:getItem(row):getChildByName(""..col);
			needItem:setVisible(true);
		end	
		needItem:setUserString("holaExp",itemData[i+1][2]);
		needItem:setUserString("bagId",itemData[i+1][6])
		item_bg = _G.CTypeCast:findImageView(needItem, "item_bg");
		item_icon = _G.CTypeCast:findImageView(needItem, "item_icon");
		item_kuang = _G.CTypeCast:findImageView(needItem, "item_kuang");
		item_cancel = _G.CTypeCast:findImageView(needItem, "item_cancel");
		--item_guard = _G.CTypeCast:findLayout(needItem, "item_guard");
		--item_guard:setVisible(false);
		_G.SuperTools():batchSetColor(needItem,  _G.Color3B.WHITE);
		item_icon:setEnabled(true);
		item_cancel:setVisible(false);
		local kuangIcon = _G.getPinjieColor(itemData[i+1][5]);
		local bgIcon = _G.getPinjieBackground(itemData[i+1][5]);
		item_kuang:loadTexture(kuangIcon)
		item_bg:loadTexture(bgIcon)
		item_icon:loadTexture(itemData[i+1][4]);
	end
end	
function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	--_sender 对应list , _touchSender 对应点中的控件 
	local name = _sender:getName();

	if name == "equip_list" then 
		selectItem(_curIndex);
		Equip_onClick( _sender, _curIndex, _touchSender);
	
	end
end

function selectItem(_row)
	
		if _row >= equip_list:getItemCount() or _row < 0 then
			return;
		end
		local item = equip_list:getItem(_row);

end

function Equip_onClick( _sender, _curIndex, _touchSender)
	local _curId = equip_list:getItem(_curIndex);
	local MyIndex =_touchSender:getUserString("MyIndex");
	local needItem = equip_list:getItem(_curIndex):getChildByName(MyIndex);
	local item_cancel  = needItem:findChildByName("item_cancel");
	local item_icon = needItem:findChildByName("item_icon");
	--local item_guard = needItem:findChildByName("item_guard");
	item_cancel = _G.CTypeCast:cast_ImageView(item_cancel);
	item_icon = _G.CTypeCast:cast_ImageView(item_icon);
	--item_guard = _G.CTypeCast:cast_Layout(item_guard);
	local name = _touchSender:getName();
	local holaExp = needItem:getUserString("holaExp");
	local bagId = needItem:getUserString("bagId");
	local unionrmbaddup = holaExp*0.2;
	if name == "item_icon" then 
		if length < todaycount then 
			--item_guard:setVisible(true);
			_G.SuperTools():batchSetColor(needItem,  _G.Color3B.GRAY);
			item_icon:setEnabled(false);
			item_cancel:setVisible(true);
			unionrmb = unionrmb+unionrmbaddup;
			curexp = curexp + holaExp;
			update_data();
			_G.print("onClick");
			for k,v in _G.pairs(bagIdTab) do 
				_G.print(v)
			end	
			_G.table.insert(bagIdTab,bagId)
			length = length +1;
		else
			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("reachLimit"), "", "", "tanchukuang");

		end	
	end	
	if name == "item_cancel" then 
		--item_guard:setVisible(false);
		_G.SuperTools():batchSetColor(needItem,  _G.Color3B.WHITE);
		item_icon:setEnabled(true);
		item_cancel:setVisible(false);
		unionrmb = unionrmb - unionrmbaddup;
		curexp = curexp - holaExp;
		update_data();
		_G.print("onClick");
		for k,v in _G.pairs(bagIdTab) do 
			if bagId == v then
				_G.table.remove(bagIdTab,k);
			end
		end	
		_G.print("bagId---------------------------------"..bagId)
		--_G.table.remove(bagIdTab,bagId);
		length = length-1;
		_G.print("bagIdTab length =======================..".. #bagIdTab);
	end	

end

function update_data( ... )
	-- body
	union_rmb:setString(unionrmb)
	exp_percent:setString(curexp.."/"..lvupexp);
	exp_bar:setPercent(curexp*100/lvupexp);
end
