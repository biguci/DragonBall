local klt_paihang_list = nil;


function init()
	local thisLayout = this:getLayout();
	local layer = _G.UIManager():getUIViewByName("Item_duohuikalinta_paihangbang"):getLayout():findChildByName("itemlayout");
	ItemLayout = _G.CTypeCast:cast_Layout(layer);
	klt_paiming_back_Btn = _G.CTypeCast:findButton(thisLayout, "klt_paiming_back_Btn");

	klt_paihang_list = _G.CTypeCast:findListView(thisLayout, "klt_paihang_list");

	cur_rank_txt = _G.CTypeCast:findText(thisLayout, "cur_rank_txt");
	role_name_txt = _G.CTypeCast:findText(thisLayout, "role_name_txt");
	guan_nums_txt = _G.CTypeCast:findText(thisLayout, "guan_nums_txt");
	maxstar_txt = _G.CTypeCast:findText(thisLayout, "maxstar_txt");

	cur_rank_txt:setString(_G.TextManager():getText("cur_rank"));
	role_name_txt:setString(_G.TextManager():getText("role_name"));
	guan_nums_txt:setString(_G.TextManager():getText("guan_nums"));
	maxstar_txt:setString(_G.TextManager():getText("maxstar"));
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)

	if _ue == _G.UE_SHOW then
		_G.sendC2SCmd("karimTower:openRankList");
		_G.SuperTools():showDamper_Net(true);
		this:show();
	elseif _ue == _G.UE_HIDE then
		this:hide();
		klt_paihang_list:removeAllItems();
	elseif _ue == _G.UE_CLOSE then
		this:close();
		klt_paihang_list:removeAllItems();
	elseif _ue == _G.UE_RECEIVE_BROADCAST then
		
	end

end

function onLoadJson(_result, _jsonString)
	_G.print(_jsonString)
	klt_paihang_list:removeAllItems();
	local content = _G.cjson.decode(_jsonString);
	local rankList = content["rankList"]
	for k,v in _G.pairs(rankList) do
		local newLayout =  ItemLayout:clone();
		klt_paihang_list:pushBackCustomItem(newLayout);
		klt_rank =_G.CTypeCast:findText(newLayout, "klt_rank");
		klt_name =_G.CTypeCast:findText(newLayout, "klt_name");
		klt_topguan =_G.CTypeCast:findText(newLayout, "klt_topguan");
		klt_topstar =_G.CTypeCast:findText(newLayout, "klt_topstar");
		local rank = v["rank"]
		local name = v["name"]
		local topfloor = v["topFloor"]
		local topStar = v["topStar"]
		klt_rank:setString(rank)
		klt_name:setString(name)
		klt_topguan:setString(topfloor)
		klt_topstar:setString(topStar)
	end	

end

function onClick(_sender)
	local name = _sender:getName();
	if name == "klt_paiming_back_Btn" then
		klt_paihang_list:removeAllItems();
		this:close();
	end	
end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	--_sender 对应list , _touchSender 对应点中的控件 

end