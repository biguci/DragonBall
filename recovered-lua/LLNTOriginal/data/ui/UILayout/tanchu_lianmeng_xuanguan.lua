
local castleTab = {}
local bossid = {};
local currentHp = {};
local maxHp = {};
local hasDraw = {};
local awardnums = {};
local id;
local castleId;
function init()
	local rootNode = this:getLayout();
	castleTab[1] = "8277"
	castleTab[2] = "8278"
	castleTab[3] = "8296"
	castleTab[4] = "8280"
	local layer = _G.UIManager():getUIViewByName("Item_lianmeng_xuanguan"):getLayout():findChildByName("itemlayout");
	ItemLayout = _G.CTypeCast:cast_Layout(layer);

	castle_title = _G.CTypeCast:findImageView(rootNode, "castle_title");
	castle_back = _G.CTypeCast:findButton(rootNode, "castle_back");
	castle_list = _G.CTypeCast:findListView(rootNode, "castle_list");

end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)

	if _ue == _G.UE_SHOW then
		castleId = _arg0
		local msg = "castle:openCastle:" .. castleId
		_G.print("========================    msg")
		_G.sendC2SCmd(msg);
		_G.SuperTools():showDamper_Net(true);
		--this:show();
	elseif _ue == _G.UE_HIDE then
		this:hide();
	elseif _ue == _G.UE_UPDATE_DATA then
		local msg = "castle:openCastle:" .. castleId
		_G.print("========================    msg")
		_G.sendC2SCmd(msg);
		_G.SuperTools():showDamper_Net(true);	
	end

end

function onLoadJson(_result, _jsonString)
	if (_jsonString == nil or _jsonString == "") then
		return;
	end	
		_G.battle_setFightType(10);
	_G.print(_jsonString);
	local content = _G.cjson.decode(_jsonString);
	id = content["id"]	
	castle_title:loadTexture(castleTab[id])
	local bosses = content["bosses"];
	for i=1,#bosses do 
		local v = bosses[i];
		bossid[i] = v["id"];
		currentHp[i] = _G.math.floor(v["currentHp"]);
		maxHp[i] = _G.math.floor(v["maxHp"]);
		hasDraw[i] = v["hasDraw"];
		local award = v["awards"]
		awardnums[i] = award[1]["v"];
	end	
	castle_list:removeAllItems();
	tableView = _G.CustomTableView:create(castle_list, #bosses, ItemLayout,1);
	if(this:isShow() == false) then
		this:show();
	end
	
end

function onClick(_sender)
	local name = _sender:getName();
	if name == "castle_back" then 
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
	
	local boss_icon  = _layout:findChildByName("boss_icon");
	local boss_name  = _layout:findChildByName("boss_name");
	local boss_bar  = _layout:findChildByName("boss_bar");
	local boss_hp_txt  = _layout:findChildByName("boss_hp_txt");
	local award_nums  = _layout:findChildByName("award_nums");
	local takeawards_btn = _layout:findChildByName("takeawards_btn");
	local challege_btn = _layout:findChildByName("challege_btn");
	local lmfb_reward_txt = _layout:findChildByName("lmfb_reward_txt");

	boss_icon  = _G.CTypeCast:cast_ImageView(boss_icon);
	boss_name  = _G.CTypeCast:cast_Text(boss_name);
	boss_bar  = _G.CTypeCast:cast_LoadingBar(boss_bar);
	boss_hp_txt  = _G.CTypeCast:cast_Text(boss_hp_txt);
	award_nums  = _G.CTypeCast:cast_Text(award_nums);
	takeawards_btn = _G.CTypeCast:cast_Button(takeawards_btn);
	challege_btn = _G.CTypeCast:cast_Button(challege_btn);
	lmfb_reward_txt = _G.CTypeCast:cast_Text(lmfb_reward_txt);

	lmfb_reward_txt:setString(_G.TextManager():getText("reward"))

--[[	if hasDraw[_index] == 0 then
		takeawards_btn:setEnabled(true)
		_G.SuperTools():batchSetColor(takeawards_btn, _G.Color3B.WHITE);
	elseif hasDraw[_index] == 1 then
		takeawards_btn:setEnabled(false)
		_G.SuperTools():batchSetColor(takeawards_btn, _G.MyColor3B.GRAY);
	end	
]]
	local monster_st = _G.MonsterTable():getItemById(bossid[_index]);

	local bossName = monster_st.name;
	local bossIcon = monster_st.photoId
	_G.print("================bossIcon:"..bossIcon) 
	_layout:setUserString("bossid",bossid[_index])
	if currentHp[_index] > 0 then
		--takeawards_btn:setVisible(false);
		--challege_btn:setVisible(true);
		takeawards_btn:setEnabled(false)
		_G.SuperTools():batchSetColor(takeawards_btn, _G.MyColor3B.GRAY);
	elseif currentHp[_index] <= 0 and hasDraw[_index] == 0 then
		--takeawards_btn:setVisible(true);
		--challege_btn:setVisible(false);
		takeawards_btn:setEnabled(true)
		_G.SuperTools():batchSetColor(takeawards_btn, _G.Color3B.WHITE);
	elseif currentHp[_index] <= 0 and hasDraw[_index] == 1 then 	
		takeawards_btn:setEnabled(false)
		_G.SuperTools():batchSetColor(takeawards_btn, _G.MyColor3B.GRAY);
	end	
	boss_icon:loadTexture(bossIcon);
	boss_name:setString(bossName);
	boss_hp_txt:setString(currentHp[_index].."/"..maxHp[_index])
	boss_bar:setPercent(currentHp[_index]*100/maxHp[_index]);
	award_nums:setString("x"..awardnums[_index]);
end	

function CustomTableViewCell_onTouch(_touchWidget, _index)
	_G.print("index: " .. _index);
	_index = _index + 1;
	local node = _touchWidget:getParent()
	node = _G.CTypeCast:cast_Layout(node)
	local name = _touchWidget:getName();
	local bossid = node:getUserString("bossid")
	
	_G.print("uuid...."..bossid)
	
	if (name == "challege_btn") then 
		_G.sendC2SCmd("castle:challenge:"..id..":"..bossid)				
		_G.SuperTools():showDamper_Net(true);
		--保存进入战斗前需要隐藏的脚本名，战斗加载过程中会隐藏
		--
		_G.UIManager():addFightHideUI("tanchu_lianmeng_xuanguan");
		_G.UIManager():addFightHideUI("zhujiemian_lianmeng_xingqiudazhan");
		_G.UIManager():addFightHideUI("zhujiemian_lianmeng");
		_G.UIManager():addFightHideUI("main");
	elseif	(name == "takeawards_btn") then
		_G.sendC2SCmd("castle:draw:"..id..":"..bossid)
		_G.sendC2SCmd("castle:openCastle:"..id)	
	end	
end