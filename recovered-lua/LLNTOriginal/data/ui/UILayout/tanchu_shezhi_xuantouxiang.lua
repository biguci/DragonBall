local mCommonIconTab = {}
local mVipTab = {}
local mSpecialTab = {}

local isbasic = true;
local isyinxiong = false;

local mCommonIconTabId = {}
local mVipTabId = {}
local touxaing_list = nil;
local mCurItem = nil;

function init()
	local rootNode = this:getLayout();
	local layer = _G.UIManager():getUIViewByName("Item_shezhi_xuantouxiang"):getLayout():findChildByName("itemlayout");
	touxiangItem = _G.CTypeCast:cast_Layout(layer);

	xtxk_ok_Btn = _G.CTypeCast:findButton(rootNode, "xtxk_ok_Btn");
	touxiang_basic_Btn = _G.CTypeCast:findButton(rootNode, "touxiang_basic_Btn");
	touxiang_yinxiong_Btn = _G.CTypeCast:findButton(rootNode, "touxiang_yinxiong_Btn");
	xtxk_cancel_Btn = _G.CTypeCast:findButton(rootNode, "xtxk_cancel_Btn");

	touxaing_list = _G.CTypeCast:findListView(rootNode, "touxaing_list");
	herokey_txt = _G.CTypeCast:findText(rootNode, "herokey_txt");
	monsterkey_txt = _G.CTypeCast:findText(rootNode, "monsterkey_txt");
	icon_tips_txt = _G.CTypeCast:findText(rootNode, "icon_tips_txt");

	herokey_txt:setString(_G.TextManager():getText("herokey"))
	monsterkey_txt:setString(_G.TextManager():getText("monsterkey"))
	icon_tips_txt:setString(_G.TextManager():getText("icon_tips"))

	touxiang_basic_Btn:setEnabled(false)
	touxiang_yinxiong_Btn:setEnabled(true)
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)

	if _ue == _G.UE_SHOW then
		this:show();
		
	elseif _ue == _G.UE_HIDE then
		this:hide();
	elseif _ue == _G.UE_RECEIVE_BROADCAST then
		
	end

end

function onLoadJson(_result, _jsonString)
	if _jsonString == nil then
        return;
    end
    mCurItem = nil;
    this:show();
    _G.print(_jsonString)
    local content = _G.cjson.decode(_jsonString);
    local iconTab = content["playerIcons"]
    for k,v in _G.pairs(iconTab) do
		local typeFlag = _G.tonumber(v["type"])
		if 0 == typeFlag then
			mVipTab = v["iconTab"]
		elseif 1 == typeFlag then
			mCommonIconTab  = v["iconTab"]
		elseif 2 == typeFlag then
			mSpecialTab = v["iconTab"]
		end
	end
	
	for i = 1,_G.table.maxn(mCommonIconTab) do 
		mCommonIconTabId[i] = mCommonIconTab[i]["iconId"]		
	end	
	for i = 1,_G.table.maxn(mVipTab) do 
		mVipTabId[i] = mVipTab[i]["iconId"]		
	end	

	touxiang_addItem_deal()
end

function onClick(_sender)
	local name = _sender:getName();
	if name == "xtxk_ok_Btn" then 
		
		touxiang_change()
	elseif name == "touxiang_basic_Btn" then 
		touxiang_basic_Btn:setEnabled(false)
		touxiang_yinxiong_Btn:setEnabled(true)
		isbasic = true
		isyinxiong = false
		 mCurItem = nil;
		touxiang_addItem_deal()
	elseif name == "touxiang_yinxiong_Btn" then 
		touxiang_basic_Btn:setEnabled(true)
		touxiang_yinxiong_Btn:setEnabled(false)
		isbasic = false
		isyinxiong = true
		 mCurItem = nil;
		touxiang_addItem_deal()
	elseif name == "xtxk_cancel_Btn" then
		--this:hide();	
		this:close();
	end	
end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	--_sender 对应list , _touchSender 对应点中的控件 

end

function touxiang_addItem_deal()
	touxaing_list:removeAllItems();
	local mCommonIconTabLen = _G.table.maxn(mCommonIconTab)
	local mVipTabLen = _G.table.maxn(mVipTab)
	if isbasic == true then 
		touxaing_list:removeAllItems();
		for i = 0, mCommonIconTabLen-1 do 
			local row = i / 5;
			local col = _G.SuperTools():rem(i, 5);
			local needItem = nil;
			local newLayout = nil;
			if col == 0 then
			    newLayout =  _G.SuperTools():buildArrangeLayout(touxiangItem,5,5);
				touxaing_list:pushBackCustomItem(newLayout);	
				--newLayout:setUserString("iconid",mCommonIconTabId[i+1])				
				needItem = newLayout:getChildByName("0");
				
			else
				needItem = touxaing_list:getItem(row):getChildByName(""..col);
				needItem:setVisible(true);

			end

			touxiang_select_bg = _G.CTypeCast:findImageView(needItem, "touxiang_select_bg");
			touxiang_icon_bg = _G.CTypeCast:findImageView(needItem, "touxiang_icon_bg");
			touxiang_select_bg:setVisible(fasle)
			_G.print(mCommonIconTabId[i+1])
			touxiang_icon_bg:loadTexture(mCommonIconTabId[i+1])
			needItem:setUserString("iconid",mCommonIconTabId[i+1])
		end
	elseif isyinxiong == true then
		touxaing_list:removeAllItems();
		for i = 0, mVipTabLen-1 do 
			local row = i / 5;
			local col = _G.SuperTools():rem(i, 5);
			local needItem = nil;
			local newLayout = nil;
			if col == 0 then
			    newLayout =  _G.SuperTools():buildArrangeLayout(touxiangItem,5,5);
				touxaing_list:pushBackCustomItem(newLayout);	
								
				needItem = newLayout:getChildByName("0");
			else
				needItem = touxaing_list:getItem(row):getChildByName(""..col);
				needItem:setVisible(true);
			end	

			touxiang_select_bg = _G.CTypeCast:findImageView(needItem, "touxiang_select_bg");
			touxiang_icon_bg = _G.CTypeCast:findImageView(needItem, "touxiang_icon_bg");
			touxiang_select_bg:setVisible(fasle)
			touxiang_icon_bg:loadTexture(mVipTabId[i+1])
			needItem:setUserString("iconid",mVipTabId[i+1])
		end
		
	end	

end	


function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)		
	--_sender 对应list , _touchSender 对应点中的控件 
	

	local name = _sender:getName();
	if name == "touxaing_list" then
		selectItem(_curIndex);
		Touxiang_onClick( _sender, _curIndex, _touchSender);
	end
end

function Touxiang_onClick( _sender , _curIndex , _touchSender)
	if mCurItem == _touchSender then 
		return;
	end
	
	if mCurItem ~= nil then 
		local touxiang_select_bg = _G.CTypeCast:findImageView(mCurItem, "touxiang_select_bg");
		touxiang_select_bg:setVisible(false);
	end
		
	if _sender ~= nil then 
		local touxiang_select_bg = _G.CTypeCast:findImageView(_touchSender, "touxiang_select_bg");
		touxiang_select_bg:setVisible(true);		
	end
		
	mCurItem = _touchSender;
	local iconid = _touchSender:getUserString("iconid")
	local _curId = touxaing_list:getItem(_curIndex);
	
	if isbasic == true then
		
		_G.print(iconid)
	elseif 	isyinxiong == true then
		
		_G.print(iconid)
	end	
end		

function selectItem(_row)
	if _row >= touxaing_list:getItemCount() or _row < 0 then
		return;
	end
	local item = touxaing_list:getItem(_row);
--    renwu_itemicon =_G.CTypeCast:findImageView(item, "renwu_itemicon");
	
end


function touxiang_change()
	if mCurItem ~= nil then 
		local iconid = mCurItem:getUserString("iconid");
		if iconid ~= nil then
			local msg = "player:modifyIcon:"..iconid
			_G.print(msg)
			_G.CPacketManager:sendC2SCmd(msg);
			_G.SuperTools():showDamper_Net(true);
			this:hide();
		else
			this:hide();	
		end	
	else 
	    this:hide();	
	end

end	