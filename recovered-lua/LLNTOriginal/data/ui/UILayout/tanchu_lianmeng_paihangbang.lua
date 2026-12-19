
local name = {};
local gs = {};
local icon = {};
local lv = {};
local score = {};
local ranktype = nil;
function init()
	local rootNode = this:getLayout();
	local layer = _G.UIManager():getUIViewByName("Item_lianmeng_shangcimengzhanbang"):getLayout():findChildByName("itemlayout");
	LastRankItem = _G.CTypeCast:cast_Layout(layer);

	local layer = _G.UIManager():getUIViewByName("Item_lianmeng_paihangbang"):getLayout():findChildByName("itemlayout");
	RankItem = _G.CTypeCast:cast_Layout(layer);

	lmzz_rank_close = _G.CTypeCast:findButton(rootNode, "lmzz_rank_close");
	lmzz_rank_list = _G.CTypeCast:findListView(rootNode, "lmzz_rank_list");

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
	_G.print(_jsonString)
	this:show();
	local content = _G.cjson.decode(_jsonString);	
	ranktype = content["type"];
	local rankList = content["rankList"];
	for i=1,#rankList do 
		local v = rankList[i];
		name[i] = v["name"]
		gs[i] = v["gs"]
		icon[i] = v["icon"]
		lv[i] = v["lv"]
		score[i] = v["score"]
	end	
	lmzz_rank_list:removeAllItems();
	if ranktype == 1 then 
		tableView = _G.CustomTableView:create(lmzz_rank_list, #rankList, LastRankItem,1);
	elseif ranktype == 0 then 
		tableView = _G.CustomTableView:create(lmzz_rank_list, #rankList, RankItem,1);
	end	
end




function onClick(_sender)
	local name = _sender:getName();
	if name == "lmzz_rank_close" then 
		this:hide();

	end	
end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	--_sender 对应list , _touchSender 对应点中的控件 

end

function setTableViewCell(_layout, _index)
	_index = _index + 1;
	--local b = lmTab[_index];
	local tong_rank1  = _layout:findChildByName("tong_rank1");
	local tong_rank2  = _layout:findChildByName("tong_rank2");
	local tong_icon  = _layout:findChildByName("tong_icon");
	local tong_lv  = _layout:findChildByName("tong_lv");
	local tong_name  = _layout:findChildByName("tong_name");
	local tong_power  = _layout:findChildByName("tong_power");
	if ranktype == 0 then
		local tong_score = _layout:findChildByName("tong_score");
		tong_score = _G.CTypeCast:cast_Text(tong_score);
		tong_score:setString(score[_index])
	end
	tong_rank1  = _G.CTypeCast:cast_ImageView(tong_rank1);
	tong_rank2  = _G.CTypeCast:cast_TextBMFont(tong_rank2);
	tong_icon  = _G.CTypeCast:cast_ImageView(tong_icon);
	tong_lv  = _G.CTypeCast:cast_Text(tong_lv);
	tong_name  = _G.CTypeCast:cast_Text(tong_name);
	tong_power  = _G.CTypeCast:cast_TextBMFont(tong_power);
	tong_score = _G.CTypeCast:cast_Text(tong_score);
	if _index <= 3 then 
		tong_rank1:setVisible(true);
		tong_rank2:setVisible(false);
		if _index == 1 then 
			tong_rank1:loadTexture("8136")
		elseif _index == 2 then 
			tong_rank1:loadTexture("8137")
		elseif _index == 3 then
			tong_rank1:loadTexture("8138")
		end	
	else
		tong_rank1:setVisible(false);
		tong_rank2:setVisible(true);
		tong_rank2:setString(_index);
	end	
	tong_icon:loadTexture(icon[_index]);
	tong_lv:setString("LV."..lv[_index]);
	tong_name:setString(name[_index]);
	tong_power:setString(gs[_index]);
	
end	