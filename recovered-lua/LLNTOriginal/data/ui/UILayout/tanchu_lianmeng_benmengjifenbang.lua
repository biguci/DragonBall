
local rank = {};
local uuid = {};
local name = {};
local score = {};
local starArena = {};
local pkCount = {};
local icon = {};
local kuang = {};
local lv = {};
local rank_3 = {}
local tongsscore = 0;
function init()
	local rootNode = this:getLayout();
	local layer = _G.UIManager():getUIViewByName("Item_lianmeng_shanghaipaihangbang"):getLayout():findChildByName("itemlayout");
	ItemLayout = _G.CTypeCast:cast_Layout(layer);
	rank_3[1] = "8136"
	rank_3[2] = "8137"
	rank_3[3] = "8138"
	rank_back = _G.CTypeCast:findButton(rootNode, "rank_back");
	score_all = _G.CTypeCast:findText(rootNode, "score_all");
	rank_list = _G.CTypeCast:findListView(rootNode, "rank_list");
	tong_score_txt = _G.CTypeCast:findText(rootNode, "tong_score_txt");

	tong_score_txt:setString(_G.TextManager():getText("tong_score"))	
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
	_G.print(_jsonString);
	tongsscore = 0;
	local content = _G.cjson.decode(_jsonString);
	local rankList = content["rankList"];
	for i=1,#rankList do 
		local v = rankList[i];
		rank[i] = v["rank"];
		uuid[i] = v["uuid"];
		name[i] = v["name"];
		score[i] = v["score"];
		starArena[i] = v["starArena"];
		pkCount[i] = v["pkCount"];
		icon[i] = v["icon"];
		kuang[i] = v["iconFrame"];
		lv[i] = v["lv"];
		tongsscore = tongsscore + score[i];
	end	
	score_all:setString(tongsscore);
	rank_list:removeAllItems();
	tableView = _G.CustomTableView:create(rank_list, #rankList, ItemLayout,1);
	this:show();
end

function onClick(_sender)
	local name = _sender:getName();
	if name == "rank_back" then 
		this:hide();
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

	role_icon  = _G.CTypeCast:cast_ImageView(role_icon);
	role_kuang  = _G.CTypeCast:cast_ImageView(role_kuang);
	role_name  = _G.CTypeCast:cast_Text(role_name);
	role_rank1  = _G.CTypeCast:cast_ImageView(role_rank1);
	role_rank2  = _G.CTypeCast:cast_TextBMFont(role_rank2);
	role_lv  = _G.CTypeCast:cast_Text(role_lv);
	challenge_nums  = _G.CTypeCast:cast_Text(challenge_nums);
	star_area  = _G.CTypeCast:cast_Text(star_area);
	role_score  = _G.CTypeCast:cast_Text(role_score);
	
	_layout:setUserString("uuid",uuid[_index])

	role_icon:loadTexture(icon[_index]);
	role_kuang:loadTexture(kuang[_index]);
	role_name:setString(name[_index])
	role_lv:setString("LV."..lv[_index])
	challenge_nums:setString(pkCount[_index])
	star_area:setString(starArena[_index].." Chiến trường sao")
	role_score:setString(score[_index])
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