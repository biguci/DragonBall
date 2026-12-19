
local rank = {};
local name = {};
local damage = {};
local challengeCount = {};
local icon = {};
local kuang = {};
local lv = {};
local rank_3 = {};
function init()
	local rootNode = this:getLayout();
	local layer = _G.UIManager():getUIViewByName("Item_lianmeng_shanghaipaihangbang"):getLayout():findChildByName("itemlayout");
	ItemLayout = _G.CTypeCast:cast_Layout(layer);
	rank_3[1] = "8136"
	rank_3[2] = "8137"
	rank_3[3] = "8138"
	damge_close = _G.CTypeCast:findButton(rootNode, "damge_close");
	rank_list = _G.CTypeCast:findListView(rootNode, "rank_list");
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
	if (_jsonString == nil or _jsonString == "") then
		return;
	end	
	_G.print(_jsonString)
	local content = _G.cjson.decode(_jsonString);
	local rankList = content["rankList"];
	for i=1,#rankList do 
		local v = rankList[i];
		rank[i] = v["rank"];
		name[i] = v["name"];
		damage[i] = v["damage"];
		challengeCount[i] = v["challengeCount"];
		icon[i] = v["head"];
		kuang[i] = v["headFrame"];
		lv[i] = v["lv"];		
	end	
	rank_list:removeAllItems();
	tableView = _G.CustomTableView:create(rank_list, #rankList, ItemLayout,1);
	this:show();
end

function onClick(_sender)
	local name = _sender:getName();
	if name == "damge_close" then
	--	this:hide();
		this:close();
	end	
end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	--_sender 对应list , _touchSender 对应点中的控件 

end

function setTableViewCell(_layout, _index)
	_index = _index + 1;
	--local b = lmTab[_index];
	
	local role_icon  = _layout:findChildByName("role_icon");
	local role_kuang  = _layout:findChildByName("role_kuang");
	local role_name  = _layout:findChildByName("role_name");
	local role_rank1  = _layout:findChildByName("role_rank1");
	local role_rank2  = _layout:findChildByName("role_rank2");
	local role_lv  = _layout:findChildByName("role_lv");
	local challenge_nums  = _layout:findChildByName("challenge_nums");
	local star_area = _layout:findChildByName("star_area");
	local role_score = _layout:findChildByName("role_score");
	local score_txt = _layout:findChildByName("score_txt");
	local challenge_count = _layout:findChildByName("challenge_count");

	role_icon  = _G.CTypeCast:cast_ImageView(role_icon);
	role_kuang  = _G.CTypeCast:cast_ImageView(role_kuang);
	role_name  = _G.CTypeCast:cast_Text(role_name);
	role_rank1  = _G.CTypeCast:cast_ImageView(role_rank1);
	role_rank2  = _G.CTypeCast:cast_TextBMFont(role_rank2);
	role_lv  = _G.CTypeCast:cast_Text(role_lv);
	challenge_nums  = _G.CTypeCast:cast_Text(challenge_nums);
	star_area  = _G.CTypeCast:cast_Text(star_area);
	role_score  = _G.CTypeCast:cast_Text(role_score);
	score_txt = _G.CTypeCast:cast_Text(score_txt);
	challenge_count = _G.CTypeCast:cast_Text(challenge_count);

	star_area:setVisible(false)
	score_txt:setString(_G.TextManager():getText("ghfb_rank_damge"))
	challenge_count:setString(_G.TextManager():getText("ghfb_rank_count"))
	--_layout:setUserString("uuid",uuid[_index])

	role_icon:loadTexture(icon[_index]);
	role_kuang:loadTexture(kuang[_index]);
	role_name:setString(name[_index])
	role_lv:setString("LV."..lv[_index])
	challenge_nums:setString(challengeCount[_index])
	role_score:setString(damage[_index])
	if rank[_index] <= 3 then 
		role_rank1:setVisible(true);
		role_rank2:setVisible(false);
		role_rank1:loadTexture(rank_3[_index])
	else	
		role_rank1:setVisible(false);
		role_rank2:setVisible(true);
		role_rank2:setString(rank[_index]);
	end

end	