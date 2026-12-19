
local cdtimes_key = "juesai_key"
local uuid = {};
local gs = {};
local totalHp = {};
local leftHp = {};
local icon = {};
local kuang = {};
local name = {};
local army_totalHp = 0;
local army_leftHp = 0;
local isFinalsFighter = nil;
local mtotalHp = nil;
local mleftHp = nil;
local isupdate = false;
function init()
	local rootNode = this:getLayout();
	local layer = _G.UIManager():getUIViewByName("Item_lianmeng_juesai"):getLayout():findChildByName("itemlayout");
	ItemLayout = _G.CTypeCast:cast_Layout(layer);

	lmjs_back = _G.CTypeCast:findButton(rootNode, "lmjs_back");
	match_type = _G.CTypeCast:findText(rootNode, "match_type");
	letfTimes_img = _G.CTypeCast:findImageView(rootNode, "letfTimes_img");
	cdtimes = _G.CTypeCast:findText(rootNode, "cdtimes");
	sjzk_Btn = _G.CTypeCast:findButton(rootNode, "sjzk_Btn");
	reward_tips = _G.CTypeCast:findButton(rootNode, "reward_tips");
	m_left_nums_txt = _G.CTypeCast:findText(rootNode, "m_left_nums_txt");
	m_left_nums_panel = _G.CTypeCast:findImageView(rootNode, "m_left_nums_panel");
	m_left_nums = _G.CTypeCast:findText(rootNode, "m_left_nums");
	e_left_nums_txt = _G.CTypeCast:findText(rootNode, "e_left_nums_txt"); 
	e_left_nums_panel = _G.CTypeCast:findImageView(rootNode, "e_left_nums_panel");
	e_left_nums = _G.CTypeCast:findText(rootNode, "e_left_nums"); 
	match_state = _G.CTypeCast:findImageView(rootNode, "match_state");
	left_hp_txt = _G.CTypeCast:findText(rootNode, "left_hp_txt"); 
	left_hp_bar = _G.CTypeCast:findImageView(rootNode, "left_hp_bar");
	arm_hp_bar = _G.CTypeCast:findLoadingBar(rootNode, "arm_hp_bar");
	army_hp_txt = _G.CTypeCast:findText(rootNode, "army_hp_txt"); 
	juesai_list = _G.CTypeCast:findListView(rootNode, "juesai_list"); 

	juesai_progress_txt = _G.CTypeCast:findText(rootNode, "juesai_progress_txt");
	juesai_progress_txt:setString(_G.TextManager():getText("juesai_progress"));
	m_left_nums_txt:setString(_G.TextManager():getText("m_left_nums"));
	e_left_nums_txt:setString(_G.TextManager():getText("e_left_nums"));
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)

	if _ue == _G.UE_SHOW then
		this:show();
	elseif _ue == _G.UE_HIDE then
		isupdate = false;
		this:hide();
	elseif _ue == _G.UE_RECEIVE_BROADCAST then

	elseif _ue == _G.UE_UPDATE then
		isupdate = true;
		local msg = "tongWar:openMain"
		_G.sendC2SCmd(msg);			
	end

end

function onLoadJson(_result, _jsonString)
	if (_jsonString == nil or _jsonString == "") then
		return;
	end	
	_G.battle_setFightType(9);
	_G.print(_jsonString);
	local content = _G.cjson.decode(_jsonString);
	local lefttime = content["stepLeftTime"];
	local stepType = content["step"];
	local subStep = content["subStep"]         --子阶段
	local subStepLeftTime = content["subStepLeftTime"]     --子阶段剩余时间
	local isFinalsTeam = content["isFinalsTeam"]

	
	if subStep == "FINALS_8_TO_4_BATTLE_FIGHT" then 
		match_type:setString("Vòng 8 đội");
		letfTimes_img:loadTexture("8540");
	elseif	subStep == "FINALS_4_TO_2_BATTLE_FIGHT" then
		match_type:setString("Bán kết");
		letfTimes_img:loadTexture("8540");
	elseif	subStep == "FINALS_2_TO_1_BATTLE_FIGHT" then
		match_type:setString("Chung kết");
		letfTimes_img:loadTexture("8540");
	elseif	subStep == "FINALS_8_TO_4_BATTLE_READY" then
		match_type:setString("Vòng 8 đội");
		letfTimes_img:loadTexture("8539");
	elseif	subStep == "FINALS_4_TO_2_BATTLE_READY" then
		match_type:setString("Bán kết");
		letfTimes_img:loadTexture("8539");
	elseif	subStep == "FINALS_2_TO_1_BATTLE_READY" then
		match_type:setString("Chung kết");
		letfTimes_img:loadTexture("8539");	
	end	
	army_totalHp = 0;
	army_leftHp = 0;
	if isFinalsTeam == 1   then               --是参赛队伍
		if subStep == "FINALS_8_TO_4_BATTLE_READY" or subStep == "FINALS_4_TO_2_BATTLE_READY" or subStep == "FINALS_2_TO_1_BATTLE_READY" then
			_G.SuperTools():removeAllCountDown(this:getName());
			_G.SuperTools():createCountDown(subStepLeftTime, cdtimes_key, _G.UE_UPDATE, this:getName(), cdtimes);--子阶段倒计时
		else	
			_G.SuperTools():removeAllCountDown(this:getName());
			_G.SuperTools():createCountDown(lefttime, cdtimes_key, _G.UE_UPDATE, this:getName(), cdtimes);--倒计时
		end
		
		if isupdate == true then
			return;
		end
			this:show();
	elseif 	isFinalsTeam == 0 then             -- 不是参赛队伍，跳去世界战况
		_G.sendC2SCmd("tongWar:openFinalsSituation")
	end	

	local isWin = content["isWin"]    -- 本盟是否胜出
	local isNoOpponent = content["isNoOpponent"]   -- 是否轮空 1 是  0不是
	if 	isNoOpponent == 0 then 
		m_left_nums_txt:setVisible(true);
		e_left_nums_txt:setVisible(true);
		m_left_nums_panel:setVisible(true);
		e_left_nums_panel:setVisible(true);
		left_hp_txt:setVisible(true);
		left_hp_bar:setVisible(true);
		local myAlive = content["myAlive"];
		local targetAlive = content["targetAlive"];
		if myAlive>0 and targetAlive > 0 then            --两边都有人，进行中
			match_state:loadTexture("8538")
		elseif myAlive>0 and targetAlive == 0 then    --我方有人，对方没人，晋级
			match_state:loadTexture("8483")
		elseif	myAlive==0 and targetAlive > 0 then --对方有人，我方没人  淘汰
			match_state:loadTexture("8537")
		end
		isFinalsFighter = content["isFinalsFighter"];
		_G.print("-------------"..isFinalsFighter)
		local targetTeamList = content["targetTeamList"];
		m_left_nums:setString(myAlive);
		e_left_nums:setString(targetAlive);
		for i=1,#targetTeamList do 
			local v = targetTeamList[i];
			uuid[i] = v["uuid"];
			gs[i] = v["gs"];
			totalHp[i] = _G.math.floor(v["totalHp"]);
			leftHp[i] = _G.math.floor(v["leftHp"]);
			name[i] = v["name"];
			icon[i] = v["icon"];
			kuang[i] = v["iconFrame"];
			army_totalHp = army_totalHp + totalHp[i];
			army_leftHp = army_leftHp + leftHp[i];
		end	
		if isFinalsFighter == 0 then 
			_G.print("-------------222.."..isFinalsFighter)
			left_hp_txt:setVisible(false)
			left_hp_bar:setVisible(false)
			--challenge_btn:setEnabled(false)
			--_G.SuperTools():batchSetColor(challenge_btn, _G.MyColor3B.GRAY);
		elseif isFinalsFighter == 1 then
			local myTeamInfo = content["myTeamInfo"];
			mtotalHp = _G.math.floor(myTeamInfo["totalHp"]);
			mleftHp = _G.math.floor(myTeamInfo["leftHp"]);
			army_hp_txt:setString(mleftHp.."/"..mtotalHp);
			arm_hp_bar:setPercent(mleftHp*100/mtotalHp);
			--challenge_btn:setEnabled(true)
			--_G.SuperTools():batchSetColor(challenge_btn, _G.Color3B.WHITE);
		end	
		
		juesai_list:removeAllItems();
		tableView = _G.CustomTableView:create(juesai_list, #targetTeamList, ItemLayout,1);
	elseif isNoOpponent == 1 then 
		m_left_nums_txt:setVisible(false);
		e_left_nums_txt:setVisible(false);
		m_left_nums_panel:setVisible(false);
		e_left_nums_panel:setVisible(false);
		left_hp_txt:setVisible(false);
		left_hp_bar:setVisible(false);
		match_state:loadTexture("8483")
	end		

	
end

function onClick(_sender)
	local name = _sender:getName();
	if name == "lmjs_back" then 
		isupdate = false;
		_G.SuperTools():removeAllCountDown(this:getName());
		this:close();
		local view = _G.UIManager():getUIViewByName("zhujiemian_lianmeng"); 
		view:show();
		--_G.sendC2SCmd("tongWar:openMain");
	elseif name == "sjzk_Btn" then 
		_G.UIManager():getUIViewByName("zhujiemian_lianmeng_shijiezhankuang"):setUserString("SrcUIName", this:getName());
		_G.sendC2SCmd("tongWar:openFinalsSituation")
	
	elseif name == "reward_tips" then 
		_G.UIManager():FireEvent1s(_G.UE_SHOW,"final","tanchu_lianmeng_jianglishuoming");

	end	
end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	--_sender 对应list , _touchSender 对应点中的控件 

end

function setTableViewCell(_layout, _index)
	_index = _index + 1;
	--local b = lmTab[_index];
	
	local role_icon  = _layout:findChildByName("role_icon");
	local role_Kuang  = _layout:findChildByName("role_Kuang");
	local role_name  = _layout:findChildByName("role_name");
	local role_Fight  = _layout:findChildByName("role_Fight");
	local hp_txt  = _layout:findChildByName("hp_txt");
	local hp_bar  = _layout:findChildByName("hp_bar");
	local challenge_btn  = _layout:findChildByName("challenge_btn");
	local role_dead = _layout:findChildByName("role_dead");

	role_icon  = _G.CTypeCast:cast_ImageView(role_icon);
	role_Kuang  = _G.CTypeCast:cast_ImageView(role_Kuang);
	role_name  = _G.CTypeCast:cast_Text(role_name);
	role_Fight  = _G.CTypeCast:cast_TextBMFont(role_Fight);
	hp_txt  = _G.CTypeCast:cast_Text(hp_txt);
	hp_bar  = _G.CTypeCast:cast_LoadingBar(hp_bar);
	challenge_btn  = _G.CTypeCast:cast_Button(challenge_btn);
	role_dead  = _G.CTypeCast:cast_ImageView(role_dead);
	_G.print("-------------111.."..isFinalsFighter)

	_layout:setUserString("uuid",uuid[_index])

	role_icon:loadTexture(icon[_index]);
	role_Kuang:loadTexture(kuang[_index]);
	role_name:setString(name[_index]);
	role_Fight:setString(gs[_index]);
	hp_txt:setString(leftHp[_index].."/"..totalHp[_index])
	hp_bar:setPercent(leftHp[_index]*100/totalHp[_index]);
	if leftHp[_index]<=0 then 
		role_dead:setVisible(true);
		challenge_btn:setVisible(false);
	else
		role_dead:setVisible(false);
		challenge_btn:setVisible(true);
	end

end


function CustomTableViewCell_onTouch(_touchWidget, _index)
	_G.print("index: " .. _index);
	_index = _index + 1;
	local node = _touchWidget:getParent()
	node = _G.CTypeCast:cast_Layout(node)
	local name = _touchWidget:getName();
	local uuid = node:getUserString("uuid")
	
	_G.print("uuid...."..uuid)
	
	if (name == "challenge_btn") then 
		_G.sendC2SCmd("tongWar:finalsFight:"..uuid)				
		_G.SuperTools():showDamper_Net(true);
		_G.UIManager():addFightHideUI("zhujiemian_lianmeng_juesai");
		_G.UIManager():addFightHideUI("zhujiemian_lianmeng");
		_G.UIManager():addFightHideUI("main");
	end	
end