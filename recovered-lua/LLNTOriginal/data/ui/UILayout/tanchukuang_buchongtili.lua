local rootNode
local ItemLayout;
local buchongtili_item_list;
function init()
	rootNode = this:getLayout();

	local layer = _G.UIManager():getUIViewByName("Item_buchongtili"):getLayout():findChildByName("itemLayout");
	ItemLayout = _G.CTypeCast:cast_Layout(layer);

	buchongtili_item_list = _G.CTypeCast:findListView(rootNode, "buchongtili_item_list");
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
		return 
	end
	this:show();
	 _G.print("_jsonString".._jsonString);
    local content = _G.cjson.decode(_jsonString);
   	buchongtili_item_list:removeAllItems() -- 清除数据
   	mDataTab = {}

   	local listTab = content["list"]
    local actNum =_G.table.maxn(listTab)
    _G.print(actNum)
    
	--_G.print("bagId..........."..bagId)
    for k,v in _G.pairs(listTab) do
    	local newLayout = ItemLayout:clone();
		buchongtili_item_list:pushBackCustomItem(newLayout);
		newLayout:setUserString("clickid", ""..k);
		local ventor =  listTab[k]
	    local bagId = ventor["bagId"]   
		local count = ventor["count"]
		local maxcount = ventor["maxcount"]
		
		local itemSt = _G.BagManager():getItemByBagId(bagId)	--获取背包列表中的物品信息
		newLayout:setUserString("clickid", ""..bagId);
		--mDataTab[index] = bagId

		--local itemId = itemSt:getBagStr()
		local itemBase = itemSt.baseData	--获取物品基础属性
		local num = itemSt.num	
		local photoId = itemBase.photoId
		local startLv = itemBase.startLv;
		local kuangIcon = _G.getPinjieColor(startLv);
		local bgIcon = _G.getPinjieBackground(startLv);

		--local kuangIcon = getItemFrame(itemBase)		
		local name = itemBase.name	
		local useRemark = itemBase.useRemark


		riskitem_icon = _G.CTypeCast:findImageView(newLayout, "riskitem_icon");
		riskitem_bg = _G.CTypeCast:findImageView(newLayout, "riskitem_bg");
		riskitem_kuang = _G.CTypeCast:findImageView(newLayout, "riskitem_kuang");
		item_desc_txt = _G.CTypeCast:findText(newLayout, "item_desc_txt");
		havenum_txt = _G.CTypeCast:findText(newLayout, "havenum_txt");
		usenum_txt = _G.CTypeCast:findText(newLayout, "usenum_txt");
		havenum_txt2 = _G.CTypeCast:findText(newLayout, "havenum_txt2");
		usenum_txt2 =  _G.CTypeCast:findText(newLayout, "usenum_txt2");
		riskitem_icon:loadTexture(photoId)
		riskitem_kuang:loadTexture(kuangIcon)
		riskitem_bg:loadTexture(bgIcon)
		item_desc_txt:setText(useRemark)
		havenum_txt:setText(num)
		usenum_txt:setText(count.."/"..maxcount)
		havenum_txt2:setString(_G.TextManager():getText("have_nums"))
		usenum_txt2:setString(_G.TextManager():getText("count"))
    end	
end

function onClick(_sender)
	local name = _sender:getName();
	if name == "buchongtili_close_Btn" then 
		this:hide();
	end
end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	--_sender 对应list , _touchSender 对应点中的控件 
	local name = _sender:getName();
	if name == "buchongtili_item_list" then
		--selectItem(_curIndex);
		Useitem_onClick( _sender, _curIndex, _touchSender);
	end
end
function Useitem_onClick( _sender , _curIndex , _touchSender)
	local _curId = buchongtili_item_list:getItem(_curIndex);
	local bagId =_curId:getUserString("clickid");
	local useNum = 1
	local msg = "item:usePowerItem:"..bagId..":"..useNum..":-1";
	_G.CPacketManager:sendC2SCmd(msg);
	_G.SuperTools():showDamper_Net(true);
	_G.print("clickid....."..bagId)
end
