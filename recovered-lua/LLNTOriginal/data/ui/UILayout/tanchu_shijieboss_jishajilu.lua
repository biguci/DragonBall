local jishajiluItemLayout = nil;

function init()
	local rootNode = this:getLayout();
	--获取击杀记录项
	local layer = _G.UIManager():getUIViewByName("Item_shijieboss_jishajilu"):getLayout():findChildByName("itemLayout");
	jishajiluItemLayout = _G.CTypeCast:cast_Layout(layer);

	kill_record_close_btn = _G.CTypeCast:findButton(rootNode, "kill_record_close_btn");
	kill_record_list = _G.CTypeCast:findListView(rootNode, "kill_record_list");

	boss_name_txt = _G.CTypeCast:findText(rootNode, "boss_name_txt");
	player_name_txt = _G.CTypeCast:findText(rootNode, "player_name_txt");
	power_txt = _G.CTypeCast:findText(rootNode, "power_txt");

	boss_name_txt:setString(_G.TextManager():getText("shijieboss"))
	player_name_txt:setString(_G.TextManager():getText("player_name"))
	power_txt:setString(_G.TextManager():getText("player_power"))

end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)

	if _ue == _G.UE_SHOW then
		this:show();
	elseif _ue == _G.UE_HIDE then
		this:hide();
	elseif _ue == _G.UE_RECEIVE_BROADCAST then

	elseif _ue == _G.UE_UPDATE then

	end

end

function onLoadJson(_result, _jsonString)
	this:show();
	if _jsonString == nil then
		return;
	end
	_G.print("========".._jsonString)
	local info = _G.cjson.decode(_jsonString);
	local jishaInfo = info["killBossRank"];
	if jishaInfo == nil then
		return;
	end
	kill_record_list:removeAllItems();

	for i=1,#jishaInfo do
		local bossId = jishaInfo[i]["bossId"];
		local lv = jishaInfo[i]["lv"];
		local playerName = jishaInfo[i]["playerName"];
		local playerGs = jishaInfo[i]["playerGs"]
		-- local bossId = 1200001;
		-- local lv = 20;
		-- local playerName = "奥利安度";

		jishajilu_fillout(bossId, lv, playerName,playerGs);
	end

	-- killBossRank  bossId lv playerName
end

function onClick(_sender)
	local name = _sender:getName();
	if name == "kill_record_close_btn" then
		--this:hide();
		this:close();
	end

end

--击杀记录
function jishajilu_fillout(_bossId, _bossLv, _playerName, _playerGs)

	local monster_st = _G.MonsterTable():getItemById(_bossId);
	local boss_name = monster_st.name;

	local newLayout = jishajiluItemLayout:clone();
	kill_record_list:pushBackCustomItem(newLayout);

	local bossName = _G.CTypeCast:findText(newLayout, "bossName");
	local playerName = _G.CTypeCast:findText(newLayout, "playerName");
	local playpower = _G.CTypeCast:findText(newLayout,"playpower")

	bossName:setString(boss_name);
	playerName:setString(_playerName);
	playpower:setString(_playerGs);
end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	--_sender 对应list , _touchSender 对应点中的控件 

end