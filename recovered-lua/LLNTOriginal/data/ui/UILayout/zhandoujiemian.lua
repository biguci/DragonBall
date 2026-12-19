local rootNode;
local zhandouData = {};
local backupCount = _G.Battle_Setting.backup_person_backup_count;
local onlineCount = _G.Battle_Setting.backup_person_online_count;
local zhandou_check_dis = 60;
local backup_head_panel = nil;
local online_head_panel = nil;
local mCurScript = "";
local mCurFightId = 0;
local mSpecialFightPanel = {};
local zdjm_boss_loadingBar = {};
local zdjm_servant_image = nil;
local zdjm_servant_button = nil;

local action = nil;

local lock = false;  --新手引导用，只能有一个英雄放大招,防止两个同时满怒气卡死
--全国锦标赛界面元素数组
local worldMatch_self_msg = {}
local worldMatch_enemy_msg = {}
local sjjbs_before_action = nil
local sjjbs_result_action = nil
function init()
	rootNode = this:getLayout();
	action = this:getActionTimeline();

	backup_head_panel = _G.CTypeCast:findWidget(rootNode, "zdjm_bk_head_panel");
	online_head_panel = _G.CTypeCast:findWidget(rootNode, "zdjm_head_panel");
	zljd_tips1 = _G.CTypeCast:findText(rootNode, "zljd_tips1");
	zljd_tips2 = _G.CTypeCast:findText(rootNode, "zljd_tips2");
	zljd_tips3 = _G.CTypeCast:findText(rootNode, "zljd_tips3");
	cwsk_tips1 = _G.CTypeCast:findText(rootNode, "cwsk_tips1");

	zljd_tips1:setString(_G.TextManager():getText("zljd_tips1"))
	zljd_tips2:setString(_G.TextManager():getText("zljd_tips2"))
	zljd_tips3:setString(_G.TextManager():getText("zljd_tips3"))
	cwsk_tips1:setString(_G.TextManager():getText("cwsk_tips1"))

	--- 后备 --- 
	zhandouData.backup = {};
	zhandouData.backup.con = backup_head_panel;
	local pos = backup_head_panel:getPosition();
	zhandouData.backup.conPos = {x=pos.x, y=pos.y};
	local contentSize = backup_head_panel:getContentSize();
	zhandouData.backup.conSize = {width=contentSize.width, height=contentSize.height};
	zhandouData.backup.array = {};
	for i=1,backupCount do
		zhandouData.backup.array[i] = {};
		zhandouData.backup.array[i].btnClick = _G.CTypeCast:findWidget(backup_head_panel, "zdjm_bk_head_icon_panel_"..i);
		local btnPos = zhandouData.backup.array[i].btnClick:getPosition();
		zhandouData.backup.array[i].btnClickPos = {x=btnPos.x,y=btnPos.y};
		zhandouData.backup.array[i].imagePanel = _G.CTypeCast:findWidget(backup_head_panel, "bk_head_icon_panel_"..i);
		local pos = zhandouData.backup.array[i].imagePanel:getPosition();
		zhandouData.backup.array[i].imagePanelPos = {x=pos.x, y=pos.y};
		zhandouData.backup.array[i].headImage = _G.CTypeCast:findImageView(backup_head_panel, "bk_head_icon_image_"..i);
		--zhandouData.backup.array[i].headImagePos = zhandouData.backup.array[i].headImage:getPosition();
		zhandouData.backup.array[i].hpBar = _G.CTypeCast:findLoadingBar(backup_head_panel, "head_bk_hp_loadingBar_"..i);
		zhandouData.backup.array[i].mpBar = _G.CTypeCast:findLoadingBar(backup_head_panel, "head_bk_mp_loadingBar_"..i);
		zhandouData.backup.array[i].mp_hp_bg = _G.CTypeCast:findImageView(backup_head_panel, "bk_mp_hp_panel_"..i);
		zhandouData.backup.array[i].headAction = nil;--action:clone();
	end

	---  在场 ---
	zhandouData.online = {};
	zhandouData.online.con = online_head_panel;
	local pos = online_head_panel:getPosition();
	zhandouData.online.conPos = {x=pos.x, y=pos.y};
	local contentSize = online_head_panel:getContentSize();
	zhandouData.online.conSize = {width=contentSize.width, height=contentSize.height};
	zhandouData.online.array = {};
	for i=1,onlineCount do
		zhandouData.online.array[i] = {};
		zhandouData.online.array[i].btnClick = _G.CTypeCast:findWidget(online_head_panel, "zdjm_head_icon_panel_"..i);
		local btnPos = zhandouData.online.array[i].btnClick:getPosition();
		zhandouData.online.array[i].btnClickPos = {x=btnPos.x,y=btnPos.y};
		zhandouData.online.array[i].imagePanel = _G.CTypeCast:findWidget(online_head_panel, "head_icon_panel_"..i);
		local pos = zhandouData.online.array[i].imagePanel:getPosition();
		zhandouData.online.array[i].imagePanelPos = {x=pos.x, y=pos.y};
		zhandouData.online.array[i].headImage = _G.CTypeCast:findImageView(online_head_panel, "head_icon_image_"..i);
		--zhandouData.online.array[i].headImagePos = zhandouData.online.array[i].headImage:getPosition();
		zhandouData.online.array[i].hpBar = _G.CTypeCast:findLoadingBar(online_head_panel, "head_hp_loadingBar_"..i);
		zhandouData.online.array[i].mpBar = _G.CTypeCast:findLoadingBar(online_head_panel, "head_mp_loadingBar_"..i);
		local headAction = action:clone();
		zhandouData.online.array[i].headAction = headAction;
		zhandouData.online.array[i].btnClick:runAction(headAction);
		zhandouData.online.array[i].mp_hp_bg = _G.CTypeCast:findImageView(online_head_panel, "mp_hp_panel_"..i);
	end

	kill_monster_msg_panel:setVisible(false);
	mSpecialFightPanel[1] = cwsk_panel;
	mSpecialFightPanel[2] = zljd_panel;
	mSpecialFightPanel[3] = slbd_panel;


	zdjm_fight_speed_button:setUserString("speed", "1");

	--实力补刀
	zhandouData.slbd_heroIcon = {};
	zhandouData.slbd_heroQuality = {};
	zhandouData.slbd_heroCover = {};
	zhandouData.slbd_heroSelect = {};
	zhandouData.slbd_saveSelect = -1;	
	
	zhandouData.slbd_heroIcon[0] = slbd_item_icon_0;
	zhandouData.slbd_heroIcon[1] = slbd_item_icon_1;
	zhandouData.slbd_heroIcon[2] = slbd_item_icon_2;
	zhandouData.slbd_heroQuality[0] = slbd_item_bg_0;
	zhandouData.slbd_heroQuality[1] = slbd_item_bg_1;
	zhandouData.slbd_heroQuality[2] = slbd_item_bg_2;
	zhandouData.slbd_heroCover[0] = slbd_item_cover_0;
	zhandouData.slbd_heroCover[1] = slbd_item_cover_1;
	zhandouData.slbd_heroCover[2] = slbd_item_cover_2;
	zhandouData.slbd_heroSelect[0] = slbd_item_sel_0;
	zhandouData.slbd_heroSelect[1] = slbd_item_sel_1;
	zhandouData.slbd_heroSelect[2] = slbd_item_sel_2;
	zhandouData.slbd_saveSelect = -1;

	showTipsPanel:setVisible(false); --各种消息提示（特殊副本）

	for i,v in _G.ipairs(_G.Battle_Setting.ui_boss_bar_seq) do
		zdjm_boss_loadingBar[i] = _G.CTypeCast:findLoadingBar(zdjm_boss_head_panel, "zdjm_boss_loadingBar_"..v);
	end

	zdjm_servant_button = _G.CTypeCast:findButton(rootNode, "zdjm_servant_button");
	zdjm_servant_image = _G.CTypeCast:findImageView(rootNode, "zdjm_servant_image");
	sjjbs_tips_panle:setVisible(false);
	worldMatch_self_msg.head = zdjm_worldMacth_selfHead
	worldMatch_self_msg.headKuang = zdjm_worldMacth_selfHeadKuang
	worldMatch_self_msg.name = zdjm_worldMacth_selfName
	worldMatch_self_msg.result = {}
	for i = 1, 3 do
		worldMatch_self_msg.result[i] = {}
		worldMatch_self_msg.result[i].bg = _G.CTypeCast:findImageView(rootNode,"zdjm_worldMacth_selfResult"..i)
	end
	
	worldMatch_enemy_msg.head = zdjm_worldMacth_enemyHead
	worldMatch_enemy_msg.headKuang = zdjm_worldMacth_enemyHeadKuang
	worldMatch_enemy_msg.name = zdjm_worldMacth_enemyName
	worldMatch_enemy_msg.result = {}
	for i = 1, 3 do
		worldMatch_enemy_msg.result[i] = {}
		worldMatch_enemy_msg.result[i].bg = _G.CTypeCast:findImageView(rootNode,"zdjm_worldMacth_enemyResult"..i)
	end
	
	sjjbs_before_action = action:clone()
	sjjbs_before_panel:runAction(sjjbs_before_action)
	
	sjjbs_result_action = action:clone()
	sjjbs_result_panel:runAction(sjjbs_result_action)
end

function clear()
	-- body
	zhandouData.heroData = {};--清空所有数据
	zhandouData.moveData = {};--清空拖动数据
	zhandouData.nextOnline = 0;
	zhandouData.nextBackup = 0;
	zhandouData.bossHeadPhotoId = 0;
	--zhandouData.backupCD = 0; --切换后备人员cd
	_G.ScriptManager():setBackupCDTime_L2C(0);
	_G.ScriptManager():setServantCDTime_L2C(0);
	_G.ScriptManager():setEnemyServantCDTime_L2C(0);
	zhandouData.isBossFlag = false; --标志是否开始启记录boss数据

	resetHeadData();

	kill_monster_msg_panel:setVisible(false);
	sjjbs_tips_panle:setVisible(false);
	showTipsPanel:setVisible(false);
	mCurFightId = 0;
	mCurScript = "";
end

function reset()
	-- body
	zhandouData.heroData = {};--清空所有数据
	zhandouData.moveData = {};--清空拖动数据
	zhandouData.nextOnline = 0;
	zhandouData.nextBackup = 0;
	zhandouData.bossHeadPhotoId = 0;
	_G.ScriptManager():setBackupCDTime_L2C(0);
	_G.ScriptManager():setServantCDTime_L2C(0);
	_G.ScriptManager():setEnemyServantCDTime_L2C(0);
	--zhandouData.backupCD = 0; --切换后备人员cd
	zhandouData.isBossFlag = false; --标志是否开始启记录boss数据
	zhandouData.bossHpColor = {}; -- boss血条颜色列表

	zdjm_rewards_num_text:setString("0");
	battle_updateUITime_C2L(0, 0, 0);

	battle_updateUIBossStatus(nil, nil); -- boss 头像

	resetHeadData();
end

--清空所有英雄数据
function resetHeadData()
	local arr = zhandouData.backup.array;
	for i = 1, #arr do
		resetOneHeadData(arr[i]);
	end

	local arr2 = zhandouData.online.array;
	for i = 1, #arr2 do
		resetOneHeadData(arr2[i]);
	end
end

--清空单个英雄相关数据
function resetOneHeadData(data)
	data.btnClick:setUserString("actorId", "0");
	data.btnClick:setVisible(false);
	data.btnClick:setEnabled(true);
	data.imagePanel:setGray(false);
	--data.imagePanel:setColor(_G.Color3B.WHITE);  --设置为白色
	data.hpBar:setPercent(0);
	data.mpBar:setPercent(0);
	if data.headAction ~= nil then
		data.headAction:gotoFrameAndPause(0);
	end
end

function isArea(_script) 
	-- body
	if _script == "jjc_fight" or _script == "jjc_nvn_fight" or _script == "sbk_fight" or _script == "yzwdh_fight" then --竞技场、3v3、沙巴克
		return true;
	else
		return false;
	end
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)
	if _ue == _G.UE_SHOW then
		reset();

		local curBattleData = _G.GameMachine():getCurBattleData();
		mCurScript = curBattleData.script;
		mCurFightId = curBattleData.id;

		--女仆技能数据
		local servantSize = _G.HeroManager():getHeroBattleServantDataSize();
		if servantSize <= 0 then --没有女仆数据，就隐藏控件
			zdjm_servant_button:setVisible(false);
			zdjm_servant_button:setEnabled(false);
			zdjm_servant_button:setUserString("servantId", ""..0);
		else
			zdjm_servant_button:setVisible(true);
			zdjm_servant_button:setEnabled(true);
			zdjm_servant_button:setGray(false);

			local servantInfo = _G.GameMachine():getNextAttServantInfo();
			if(servantInfo ~= nil) then
				zdjm_servant_image:loadTexture(""..servantInfo.fightIcon, _G.Widget.PLIST);
				zdjm_servant_button:setUserString("servantId", ""..servantInfo.id);
				_G.SuperTools():removeWidgetEffect(zdjm_servant_button);
				_G.SuperTools():playUiEffectNode(40123, zdjm_servant_button);
			else
				zdjm_servant_button:setVisible(false);
				zdjm_servant_button:setEnabled(false);
				zdjm_servant_button:setGray(true);
				zdjm_servant_button:setUserString("servantId", ""..0);
				_G.SuperTools():removeWidgetEffect(zdjm_servant_button);
			end
		end
		
		_G.print("script:"..mCurScript);
		if isArea(mCurScript) then --部分副本自动战斗（竞技场、沙巴克等）
			zdjm_auto_fight_panel:setVisible(true);
			zdjm_fight_msg_panel:setVisible(true);
			if mCurScript == "jjc_fight" or mCurScript == "jjc_nvn_fight"or mCurScript == "yzwdh_fight"  then
				zdjm_pause_panel:setVisible(true);
			elseif 	mCurScript == "sbk_fight" then
				zdjm_pause_panel:setVisible(false);
			end	
			zdjm_auto_fight_button:setEnabled(false);
			zdjm_servant_button:setEnabled(false); --自动战斗，不能手动释放女仆技能
			_G.SuperTools():removeWidgetEffect(zdjm_servant_button);
			zhandouData.isAuto = true;
			record_autoFight(true);
			zdjm_kill_aim_panel:setVisible(false); --杀怪信息隐藏
			zdjm_rewards_panel:setVisible(false); --奖励信息
			setAddSpeed(1);
		elseif _G.GuideManager():isFinishAllGuide() == false or _G.UserManager():getIsNewPlayer() == 1 then --新手引导战斗
			lock = false;
			if _G.UserManager():getIsNewPlayer() == 1 then 
				zhandouData.isAuto = false;
				record_autoFight(false);
				_G.GameMachine():setAutoFight(false);
				_G.print("---------------getIsNewPlayer");
				zdjm_fight_msg_panel:setVisible(false);
				zdjm_pause_panel:setVisible(false);
				zdjm_auto_fight_panel:setVisible(false);
				setAddSpeed(1);
			else
				zhandouData.isAuto = false;
				record_autoFight(false);
				_G.GameMachine():setAutoFight(false);
				
				zdjm_fight_msg_panel:setVisible(true);
				zdjm_pause_panel:setVisible(false);
				if mCurFightId ~= 2000 then --第一场关卡隐藏，后面显示
					zdjm_auto_fight_panel:setVisible(true);
				else
					zdjm_auto_fight_panel:setVisible(false);
				end
				setAddSpeed(1);
			end
		else
			zdjm_aim_head:loadTexture("5071", _G.Widget.PLIST);

			zdjm_aim_text_image:loadTexture("8051", _G.Widget.PLIST); 	--目标

			local isAutoFight;
			if mCurScript == "zljd_fight" then--策划要求占领据点不默认设置
				zdjm_kill_num_text:setString("0");
				zdjm_aim_num_text:setString("".._G.HeroManager():getPointFightAimNum());
				zdjm_kill_text_image:loadTexture("8382", _G.Widget.PLIST); --已占领
				zdjm_aim_text_image:loadTexture("8383", _G.Widget.PLIST); --一星目标
				isAutoFight = false;
				setAddSpeed(1);
			else
				isAutoFight = _G.Battle_Setting.isAutoFight;
				setAddSpeed(_G.Battle_Setting.addSpeed);
			end
			
			zdjm_auto_fight_panel:setVisible(true);
			zdjm_fight_msg_panel:setVisible(true);
			zdjm_pause_panel:setVisible(true);
			zdjm_kill_aim_panel:setVisible(true); --杀怪信息
			zdjm_rewards_panel:setVisible(true); --奖励信息

			zdjm_auto_fight_button:setEnabled(true);
			zhandouData.isAuto = isAutoFight;
			record_autoFight(isAutoFight);
			_G.GameMachine():setAutoFight(isAutoFight);
		
		end
		if mCurScript == "ghz_fight" then   -- 公会战
			zdjm_pause_panel:setVisible(false);
		end	
		if mCurScript == "cwsk_fight" then --错位时空
			zdjm_aim_text_image:loadTexture("8342", _G.Widget.PLIST); 	--剩余
		end
		if mCurScript == "sjjbs_fight" then --世界锦标赛
			sjjbs_init()
		else
			zdjm_worldMacth_panel:setVisible(false)
		end
		this:show();
	elseif _ue == _G.UE_HIDE then
		clear();
		this:hide();
	elseif _ue == _G.UE_SHOW2 then
		local arg0 = "".._arg0;
		if arg0 == "killEffect" then --击杀目标特效显示
			_G.SuperTools():playUiEffectNode(40000, zdjm_aim_head, "zhandoujiemian");
		elseif arg0 == "rewardItemEffect" then
			_G.SuperTools():playUiEffectNode(40000, zdjm_rewards_item_bag);
		elseif arg0 == "cwsk_aim_info" then --战斗关卡杀怪目标信息提示
			cwskKillMonsterMsgDeal(_arg1, _arg2);
			fight_aim_showInfo_deal(cwsk_panel);
		elseif arg0 == "slbd_aim_info" then --实力补刀
			slbd_aim_num:setString(_arg1);
			kill_monster_msg_panel:setVisible(true);
			fight_aim_showInfo_deal(slbd_panel);
		elseif arg0 == "slbd_sel_hero_info" then --实力补刀英雄信息
			slbd_xuanren_loadHeroInfo(_arg1, _arg2);
		elseif arg0 == "zljd_aim_info" then --占领据点
			zljd_num:setString(_arg1);
			kill_monster_msg_panel:setVisible(true);
			fight_aim_showInfo_deal(zljd_panel);
		elseif arg0 == "enemy_warm_effect" then --敌方进场特效
			local effectId = _arg1
			_G.SuperTools():playUiEffectNode2(effectId, zdjm_aim_head, "zhandoujiemian");
		elseif _arg0 == "sjjbs_fight_before" then --全国锦标赛 第几场
			sjjbs_fight_before(_arg1)
		elseif _arg0 == "sjjbs_fight_result" then
			sjjbs_fight_result(_arg1)
		elseif _arg0 == "sjjbs_fight_result_next" then
			_G.MyTimer():unregisterAgent("sjjbs_fight_result", this:getName());
			_G.MyTimer():registerAgent("sjjbs_fight_result", "sjjbs_fight_result_next", this:getName(), 1.5, 1, false); 
		end
	elseif _ue == _G.UE_RUNE_UPDATE then
		local arg0 = "".._arg0;
		if arg0 == "zljd_guide_text_show" then --占领据点提示
			showTipsPanel:setVisible(true);
			_G.GameMachine():setUpdateRoleFight(false);
			local showMsg = _G.TextManager():getText("zljd_tips");
			showHeroText:setString(showMsg);
			showTips:setPositionXY(_arg1, _arg2);
		elseif arg0 == "zjld_play_capture_eff" then --占领据点完成播放特效

		end
	elseif _ue == _G.UE_FIGHT_NOTICE then --关卡消息提示
		showTipsPanel:setVisible(true);
		_G.GameMachine():setUpdateRoleFight(false);
		showHeroText:setString(_arg0);
		showTips:setPositionXY(_arg1, _arg2);
	elseif _ue == _G.UE_UPDATE_DATA then --女仆技能cd倒计时
		local arg0 = "".._arg0;
		_G.print("zhandoujiemian UE_UPDATE_DATA ########"..arg0);
		if(arg0 == "servant_restart_cd") then
			servantSkillEnd_deal();
		end
	end
end

--使用女仆技能之后
function servantSkillEnd_deal()
	-- body
	local servantInfo = _G.GameMachine():getNextAttServantInfo(false);
	if servantInfo ~= nil then
		if isArea(mCurScript) == false then
			zdjm_servant_button:setEnabled(true);
			_G.SuperTools():removeWidgetEffect(zdjm_servant_button);
			_G.SuperTools():playUiEffectNode(40123, zdjm_servant_button);
		end
		zdjm_servant_button:setGray(false);
		zdjm_servant_image:loadTexture(""..servantInfo.fightIcon, _G.Widget.PLIST);
		zdjm_servant_button:setUserString("servantId", ""..servantInfo.id);
		_G.ScriptManager():setServantCDTime_L2C(servantInfo.cdTime);
	else
		zdjm_servant_button:setEnabled(false);
		zdjm_servant_button:setGray(true);
		zdjm_servant_button:setUserString("servantId", ""..0);
		_G.SuperTools():removeWidgetEffect(zdjm_servant_button);
	end
	_G.GameMachine():setPlayingServantSkill(false);
end

function cwskKillMonsterMsgDeal( _killId, _msg )
	-- body
	local id = _G.tonumber(_killId);
	kill_monster_msg_panel:setVisible(true);

	cwsk_monster_name:setString(_msg);

	if id ~= nil then
		local monsterData = _G.MonsterTable():getItemById(id);
		if monsterData ~= nil then
			cwsk_monster_icon:loadTexture(""..monsterData.photoId, _G.Widget.PLIST);

			zdjm_aim_head:loadTexture(""..monsterData.photoId, _G.Widget.PLIST);
		end
	end
end

function slbd_xuanren_loadHeroInfo(_killId, _msg)
	-- body
	local id = _G.tonumber(_killId);
	if id ~= nil then
		local monsterData = _G.MonsterTable():getItemById(id);
		if monsterData ~= nil then
			zdjm_aim_head:loadTexture(""..monsterData.photoId, _G.Widget.PLIST);
		end
	end
	
	zdjm_aim_num_text:setString("".._msg);
	
	local teamSize = _G.TeamManager():getMemberNum();
	for loop = 0, teamSize - 1 do
		local id = _G.TeamManager():getHeroIdByIndex(loop);
		if id ~= nil and id > 0 then		
			local heroData = _G.HeroTable():getItemById(id);
			if heroData ~= nil then
				 local photoId = _G.splitToInt(heroData.energyIcon, "|"); --头像资源
				zhandouData.slbd_heroIcon[loop]:loadTexture(""..photoId[1], _G.Widget.PLIST);
				-- local hero = _G.HeroManager():getHeroFromCallMap(id);
				-- if hero ~= nil then
				-- 	local quality = hero:getProperty():getPinjie();
				-- 	if quality >= 0 and quality <= 9 then
				-- 		zhandouData.slbd_heroQuality[loop]:loadTexture(dataMgr:getHeroKuang(quality), _G.Widget.PLIST);
				-- 	else
				-- 		zhandouData.slbd_heroQuality[loop]:loadTexture(dataMgr:getHeroKuang(0), _G.Widget.PLIST);
				-- 	end
				-- else
				-- 	zhandouData.slbd_heroQuality[loop]:loadTexture(dataMgr:getHeroKuang(0), _G.Widget.PLIST);
				-- end
			else
				--zhandouData.slbd_heroQuality[loop]:loadTexture(dataMgr:getHeroKuang(0), _G.Widget.PLIST);
			end
		end
	end
	slbd_setSelect(0);
end

function fight_aim_showInfo_deal( _showPanel )
	-- body
	for i=1,#mSpecialFightPanel do
		if _showPanel ==  mSpecialFightPanel[i] then
			mSpecialFightPanel[i]:setVisible(true);
		else
			mSpecialFightPanel[i]:setVisible(false);
		end
	end
end

function setAddSpeed( _speed )
	-- body
	local iconArray = {};
	iconArray[1] = "8046";
	iconArray[2] = "8047";
	iconArray[3] = "8048";

	_G.print("speed:".._speed);
	if _speed >= 1 and _speed <= 3 then
		fight_speed_image:loadTexture(iconArray[_speed], _G.Widget.PLIST);

		zdjm_fight_speed_button:setUserString("speed", "".._speed);

		local speedScale = _G.Battle_Setting.frame_speeds_scale[_speed];
		_G.print("speedScale:"..speedScale);
		_G.GameMachine():setFrameSpeed(speedScale);

		if _G.GameMachine():isScript("zljd_fight") == false then--占领据点不保存
			_G.Battle_Setting.addSpeed = _speed;
		end

		if isArea(mCurScript) == false then
			local id = mCurFightId;
			if id > 0 then
				_G.sendC2SCmd("guan:speedUp:"..id..":".._speed);
			end
		end

	end
end

function record_autoFight(flag)
	local id = mCurFightId;
	if id > 0 then
		if flag then
			_G.sendC2SCmd("guan:speedUp:"..id..":1");
		else
			_G.sendC2SCmd("guan:speedUp:"..id..":0");
		end
	end

	if flag then --更改图片。
		auto_fight_image:loadTexture("8045", _G.Widget.PLIST);
	else
		auto_fight_image:loadTexture("8044", _G.Widget.PLIST);
	end
end

function onLoadJson(_result, _jsonString)

end

function onClick(_sender)
	local name = _sender:getName();
	_G.print("onClick name==================:"..name);

	if name == "zdjm_pause_panel" then --暂停
		if _G.ScriptManager():isBattleOver_L2C() == false then
			_G.GameMachine():switchPauseFight();
			_G.UIManager():FireEvent1s(_G.UE_SHOW, ""..mCurFightId, "tanchu_zanting"); --打开战斗暂停界面
		end
	elseif name == "zdjm_auto_fight_button" then	--自动战斗
		fightAutoFight_onClick(_sender);		
	elseif name == "zdjm_fight_speed_button" then	--加速
		fightSpeedButton_onClick(_sender);
	elseif name == "cwsk_btn_ok" then 	--击杀目标提示确定
		_G.GameMachine():setUpdateRoleFight(true);
		kill_monster_msg_panel:setVisible(false);
	elseif name == "slbd_item_panel_0" then --实力补刀选择
		slbd_setSelect(0);
	elseif name == "slbd_item_panel_1" then
		slbd_setSelect(1);
	elseif name == "slbd_item_panel_2" then
		slbd_setSelect(2);
	elseif name == "slbd_btn_ok" then --实力补刀 确定
		if zhandouData.slbd_saveSelect >= 0 and zhandouData.slbd_saveSelect <= 2 then
			local id = _G.TeamManager():getHeroIdByIndex(zhandouData.slbd_saveSelect);
			if id ~= nil then
				local hero = _G.HeroManager():getHeroFromCallMap(id);
				if hero ~= nil then
					hero:setHeroControlType(HERO_CANCONTROL);
				end
			end

			_G.GameMachine():setUpdateRoleFight(true);
			kill_monster_msg_panel:setVisible(false);
		end	
	elseif name == "zljd_btn_ok" then --占领据点 确定
		_G.GameMachine():setUpdateRoleFight(true);
		kill_monster_msg_panel:setVisible(false);
	elseif name == "showTipsPanel" then --提示消息 关闭
		showTipsPanel:setVisible(false);
		_G.GameMachine():setUpdateRoleFight(true);
	elseif name == "zdjm_servant_button" then --女仆技能
		if _G.ScriptManager():getServantCDTime_L2C() <= 0 and _G.GameMachine():getPlayingServantSkill()==false then
			local servantId = zdjm_servant_button:getUserString("servantId");
			servantId = _G.tonumber(servantId);
			if servantId ~= 0 then
				local isOk = _G.GameMachine():addServantSkill(servantId, false);
				if isOk == true then
					zdjm_servant_button:setEnabled(false);
					_G.SuperTools():removeWidgetEffect(zdjm_servant_button);
				end
			end
		end
	else
		--点击头像释放大招
		if isArea(mCurScript) then --竞技场不允许操作
			return;
		end

		local arr = zhandouData.online.array;
		for i = 1, #arr do
			if arr[i].btnClick == _sender then
				local actorId = _sender:getUserString("actorId");
				if actorId ~= "" then
					actorId = _G.tonumber(actorId);
					local heroData = zhandouData.heroData[actorId];

					_G.print(heroData);
					
					if heroData then
						--使用技能
						_G.ScriptManager():useSkill_L2C(actorId);

						local btnClick = heroData.ui.btnClick;
						btnClick:setEnabled(false);
						
					end
					
				end
			end
		end

		
	end

end

function slbd_setSelect(index)
	if index < 0 or index > 2 then
		return;
	end

	for loop = 0,2 do
		if loop == index then
			zhandouData.slbd_heroCover[loop]:setVisible(true);
			zhandouData.slbd_heroSelect[loop]:setVisible(true);
		else
			zhandouData.slbd_heroCover[loop]:setVisible(false);
			zhandouData.slbd_heroSelect[loop]:setVisible(false);		
		end
	end
	zhandouData.slbd_saveSelect = index;
end

function fightAutoFight_onClick( _sender )
	-- body
	if _G.UserManager():getLevel() >= _G.SYS_OPENLV_BATTLE_AUTO then
		zhandouData.isAuto = not zhandouData.isAuto;
		record_autoFight(zhandouData.isAuto);
		_G.GameMachine():setAutoFight(zhandouData.isAuto);
		_G.Battle_Setting.isAutoFight = zhandouData.isAuto; --保存信息
	else
		local showMsg = _G.TextManager():getText("autoFight1").._G.SYS_OPENLV_BATTLE_AUTO.._G.TextManager():getText("autoFight2");
		_G.MsgBox():showSimpleMsg2(showMsg);
	end
end

function fightSpeedButton_onClick( _sender )
	-- body
	local maxs = 1;
	local speedStr = zdjm_fight_speed_button:getUserString("speed");
	local currentSpeed = _G.tonumber(speedStr);
	currentSpeed = currentSpeed + 1;

	local battle_speed_times_3 = 3;
	local battle_speed_add_level_3 = _G.SYS_OPENLV_BATTLE_SPEED_LEVEL_3;
	local battle_speed_add_vip_3 = _G.SYS_OPENLV_BATTLE_SPEED_VIP_3;
	
	local battle_speed_times_2 = 2;
	local battle_speed_add_level_2 = _G.SYS_OPENLV_BATTLE_SPEED_LEVEL_2;
	local battle_speed_add_vip_2 = _G.SYS_OPENLV_BATTLE_SPEED_VIP_2;

	if currentSpeed >= battle_speed_times_3 then
		if _G.UserManager():getLevel() < battle_speed_add_level_3 and _G.UserManager():getVipLv() < battle_speed_add_vip_3 then
			local content = _G.TextManager():getText("autoFight3")..battle_speed_add_vip_3;
			content = content.._G.TextManager():getText("addSpeed2")..battle_speed_times_3;
			content = content.._G.TextManager():getText("addSpeed3");
			_G.MsgBox():showSimpleMsg2(content);
		
			maxs = battle_speed_times_3 - 1;
		else
			maxs = battle_speed_times_3;
		end
	elseif currentSpeed >= battle_speed_times_2 then
		if _G.UserManager():getLevel() < battle_speed_add_level_2 and _G.UserManager():getVipLv() < battle_speed_add_vip_2 then
			local content = _G.TextManager():getText("autoFight1")..battle_speed_add_level_2;
			content = content.._G.TextManager():getText("addSpeed1")..battle_speed_add_vip_2;
			content = content.._G.TextManager():getText("addSpeed2")..battle_speed_times_2;
			content = content.._G.TextManager():getText("addSpeed3");
			_G.MsgBox():showSimpleMsg2(content);

			maxs = battle_speed_times_2 - 1;
		else
			maxs = battle_speed_times_2;
		end
	end

	if currentSpeed > maxs then
		currentSpeed = 1;
	end

	if currentSpeed < 1 then
		currentSpeed = maxs;
	end

	setAddSpeed(currentSpeed);
end

function onTouch(_sender, _touchEventType)
	-- body
	if _touchEventType == 0 then 	 --BEGAN
		local touch = _sender:getTouchBeganPosition();
		onTouchBegin(touch.x, touch.y);
	elseif _touchEventType == 1 then --MOVED
		local touch = _sender:getTouchMovePosition();
		onTouchMove(touch.x, touch.y);
	elseif _touchEventType == 2 then --ENDED
		local touch = _sender:getTouchEndPosition();
		onTouchEnd(touch.x, touch.y);
	end
end

function onTouchBegin(touchX, touchY)
	-- body
	--_G.print("onTouchBegin:"..touchX..", "..touchY);

	if zhandouData.moveData and zhandouData.moveData.heroData then
		local x_ = zhandouData.moveData.heroData.ui.imagePanelPos.x;
		local y_ = zhandouData.moveData.heroData.ui.imagePanelPos.y;
		zhandouData.moveData.heroData.ui.imagePanel:setPositionXY(x_, y_); -- 还原坐标
		--_G.print("onTouchBegin reset pos !!!!!");
	end

	zhandouData.moveData = {};--清空拖动数据
	--if zhandouData.backupCD<=0 then --判断cd时间
	if _G.ScriptManager():getBackupCDTime_L2C() <= 0 then --判断cd时间
		local heroData = battle_getBackupPerson_data();
		if heroData then
			local target = _G.ScriptManager():getTargetByUniqueId_L2C(heroData.actorId);
			if target and target:isLiving()==true then
				local btn = heroData.ui.imagePanel;
				if btn~=nil then
					local isIn = _G.ScriptManager():isInBoundingBox_L2C(btn, touchX, touchY);--检查触摸点是否在控件区域内
					if isIn==true then
						zhandouData.moveData.heroData = heroData; --保存拖动数据
						zhandouData.moveData.touchBeganPos = {x=touchX, y=touchY}; --记录开始拖动坐标

						--_G.print("touchBeganPos:"..touchX..", "..touchY);
					end
				end
			end
		end
	end
end

function onTouchMove(touchX, touchY)
	-- body
	--_G.print("onTouchMove:"..touchX..", "..touchY);
	if zhandouData.moveData and zhandouData.moveData.heroData then
		local offsetX = touchX - zhandouData.moveData.touchBeganPos.x; --计算拖动偏移
		local offsetY = touchY - zhandouData.moveData.touchBeganPos.y; --计算拖动偏移
		--_G.print("offset:"..offsetX..", "..offsetY);

		local x = zhandouData.moveData.heroData.ui.imagePanelPos.x + offsetX;
		local y = zhandouData.moveData.heroData.ui.imagePanelPos.y + offsetY;

		zhandouData.moveData.heroData.ui.imagePanel:setPositionXY(x, y); -- 设置新坐标
	end
end

function onTouchEnd(touchX, touchY)
	-- body
	--_G.print("onTouchEnd:"..touchX..", "..touchY);
	if zhandouData.moveData and zhandouData.moveData.heroData then
		local actorId = zhandouData.moveData.heroData.actorId;
		local pos = zhandouData.moveData.heroData.ui.imagePanel:getWorldPosition(); --拖动ui位置
		--_G.print("pos:"..pos.x..", "..pos.y);
		for i,heroData in _G.pairs(zhandouData.heroData) do
			if heroData then
				if heroData.actorId ~= actorId then
					local pos2 = heroData.ui.imagePanel:getWorldPosition(); --其他头像位置
					--_G.print("pos2:"..pos2.x..", "..pos2.y);
					local vector = _G.battle_util_vector2D(pos, pos2);--距离 矢量
					local length = vector:getLength();
					--_G.print(i .. " :: " .. length .. " - " .. zhandou_check_dis);
					if length < zhandou_check_dis then --检查距离
						local onlineHeroData = heroData;
						local backupHeroData = zhandouData.moveData.heroData;
						battle_switch_heroData(onlineHeroData.actorId, backupHeroData.actorId, false);						
						break;
					end
				end
			end
		end

		local x_ = zhandouData.moveData.heroData.ui.imagePanelPos.x;
		local y_ = zhandouData.moveData.heroData.ui.imagePanelPos.y;
		--_G.print("switch over pos:"..x_..", "..y_);
		zhandouData.moveData.heroData.ui.imagePanel:setPositionXY(x_, y_); -- 还原坐标
		--_G.print("onTouchEnd reset pos !!!!!")
	end

	zhandouData.moveData = {}; -- 清空手动数据
end

 --切换后备人员
function battle_switch_heroData(onlineActorId, backupActorId, isIgnoreCD)
	if _G.ScriptManager():getBackupCDTime_L2C()<=0 or isIgnoreCD==true then --判断cd时间
		local onlineHeroData = zhandouData.heroData[onlineActorId];
		local backupHeroData = zhandouData.heroData[backupActorId];
		
		if onlineHeroData and backupHeroData then
			local isOk = _G.ScriptManager():replaceBackupPerson_L2C(onlineActorId, backupActorId);
			if isOk==true then
				_G.ScriptManager():setBackupCDTime_L2C(_G.Battle_Setting.backup_person_cd_time);
				--zhandouData.backupCD = _G.Battle_Setting.backup_person_cd_time; -- cd重新计时
				onlineHeroData.backupHpRecoverCD = _G.Battle_Setting.backup_person_hp_recover_cd_time; -- 后备人员hp恢复cd
				backupHeroData.backupHpRecoverCD = _G.Battle_Setting.backup_person_hp_recover_cd_time; -- 后备人员hp恢复cd
				
				-- 根据英雄数据设置ui显示
				local onlineUi = onlineHeroData.ui;
				local backupUi = backupHeroData.ui;
				
				battle_setUI_Hero(backupHeroData, onlineUi);
				battle_setUI_Hero(onlineHeroData, backupUi);

				return true;
			end
		end		
	end

	return false;
end

--自动切换后备人员
function battle_switch_backup_auto(onlineUniqueId)
	
	local backupHeroData = battle_getBackupPerson_data();
	if backupHeroData then
		local switchSuccess = battle_switch_heroData(onlineUniqueId, backupHeroData.actorId, true);
		if switchSuccess then
			if zhandouData.moveData and zhandouData.moveData.heroData then
				local x_ = zhandouData.moveData.heroData.ui.imagePanelPos.x;
				local y_ = zhandouData.moveData.heroData.ui.imagePanelPos.y;
				zhandouData.moveData.heroData.ui.imagePanel:setPositionXY(x_, y_); -- 还原坐标

				zhandouData.moveData = {}; -- 清空手动数据
			end
		end
	end
end

function battle_switch_backup_auto2(onlineUniqueId)
	local backupHeroData = battle_getBackupPerson_data();
	if backupHeroData then
		local target = _G.ScriptManager():getTargetByUniqueId_L2C(backupHeroData.actorId);
		if target then
			if target:getHpProgress() >= _G.Battle_Setting.backup_person_auto_hp then --如果后备人员的血量大于 一定值 才自动切换
				local backupHeroData = battle_getBackupPerson_data();
				if backupHeroData then
					battle_switch_heroData(onlineUniqueId, backupHeroData.actorId, true);
				end
			end
		end
	end
end

function battle_getBackupPerson_data()
	--myPrint("actorId = " .. actorId);
	for i,v in _G.pairs(zhandouData.heroData) do
		if v then
			--local actorId = v.actorId;
			--_G.print("actorId:"..actorId);
			--_G.print(v.isBackUp);
			if v.isBackUp==true then
				return v;
			end
		end
	end
	return nil;
end

--增加单个英雄数据
function battle_addUIHero_C2L(index, actorId, isBackUp, headPhotoId, heroId)
	zhandouData.heroData[actorId] = {};--建立数据对象
	_G.print("battle_addUIHero_C2L---index, actorId, heroId:  ", index, actorId, heroId);
	local heroData = zhandouData.heroData[actorId];
	heroData.backupHpRecoverCD = _G.Battle_Setting.backup_person_hp_recover_cd_time; -- 后备人员hp恢复cd
	heroData.actorId = actorId; --actorId
	heroData.headPhotoId = _G.splitToInt(headPhotoId, "|"); --头像资源
	heroData.heroId = heroId;
	local ui = nil;
	if isBackUp==false then --是否后备人员
		--新手战斗替换英雄特殊处理
		if _G.UserManager():getIsNewPlayer() == 1 and zhandouData.nextOnline >= 3 then 
			ui = zhandouData.online.array[index+1];
		else
			zhandouData.nextOnline = zhandouData.nextOnline + 1;
			ui = zhandouData.online.array[zhandouData.nextOnline];--绑定ui数据
		end
	else
		zhandouData.nextBackup = zhandouData.nextBackup + 1;
		ui = zhandouData.backup.array[zhandouData.nextBackup];--绑定ui数据
	end

	-- 根据英雄数据设置ui显示
	battle_setUI_Hero(heroData, ui);

	--根据 是否有后备英雄 以及 在场英雄人数 设置ui位置大小
	if zhandouData.nextBackup>=1 then
		zhandouData.backup.con:setVisible(true);

		zhandouData.online.con:setPositionXY(zhandouData.online.conPos.x, zhandouData.online.conPos.y);
		--zhandouData.online.con:setContentSize(zhandouData.online.conSize);
		--_G.print("nextBackup>=1 online pos :"..pos.x..", "..pos.y);
	else
		zhandouData.backup.con:setVisible(false);

		zhandouData.online.con:setPositionXY(zhandouData.backup.conPos.x, zhandouData.backup.conPos.y);

		--_G.print("online pos :"..pos.x..", "..pos.y);
	end

	local firstBtn = zhandouData.online.array[1].btnClick;
	local btnSize= firstBtn:getContentSize();
	local width = btnSize.width;
	local firstPos = zhandouData.online.array[1].btnClickPos;
	local secondPos = zhandouData.online.array[2].btnClickPos;
	local padding = firstPos.x; --btn 左边空间
	local gap = secondPos.x - firstPos.x - width;
	width = padding + width*zhandouData.nextOnline + gap*(zhandouData.nextOnline-1) + padding;--根据人数计算宽度

	zhandouData.online.con:setSize(width, zhandouData.online.conSize.height); --设置online容器大小
	--zhandouData.backup.con:setSize(zhandouData.backup.conSize.width, zhandouData.backup.conSize.height);-- backup容器 还原大小

	--_G.print("zhandouData.online.con size"..btnSize.width..","..btnSize.height);
end

-- 根据英雄数据设置ui显示
function battle_setUI_Hero(heroData, ui)
	--ui
	heroData.ui = ui;
	--btnClick
	local btnClick = heroData.ui.btnClick;
	btnClick:setUserString("actorId", ""..heroData.actorId);	--记录角色id
	--btnClick:setPosition(ui.btnClickPos); 	-- 还原坐标
	btnClick:setVisible(true);
	btnClick:setEnabled(true);

	heroData.ui.imagePanel:setPositionXY(heroData.ui.imagePanelPos.x, heroData.ui.imagePanelPos.y); --还原坐标（切换后备英雄头像坐标）

	local headImage = heroData.ui.headImage;
	--headImage:setPosition(ui.headImagePos);
	headImage:setVisible(true);

	--头像
	heroData.ui.headImage:loadTexture(""..heroData.headPhotoId[1], _G.Widget.PLIST);

	--hp mp
	heroData.ui.hpBar:setPercent(0);
	heroData.ui.mpBar:setPercent(0);

	local heroId = heroData.heroId;
	local isColorHero = _G.HeroTable():getItemById(heroId).isColor
	--下方头像mp,hp底图
	if isColorHero == 1 then
		heroData.ui.mp_hp_bg:loadTexture("20538", _G.Widget.PLIST);		--异色
	else
		heroData.ui.mp_hp_bg:loadTexture("20539", _G.Widget.PLIST);
	end
end

function battle_updateUIHeroStatus(hero, delta)
	-- body
	--_G.print("update hero ui status delta:"..delta);
	--_G.print("hero uid:"..hero:getUniqueId());

	local actorId = hero:getUniqueId();
	local hpValue = hero:getHpProgress();
	local mpValue = hero:getMpProgress();
	local isLiving = hero:isLiving();

	local heroData = zhandouData.heroData[actorId];
	if heroData then
		-- 是否后备人员
		heroData.isBackUp = hero:isBackupPerson();
		
		--hp
		heroData.ui.hpBar:setPercent(hpValue);
		--mp
		heroData.ui.mpBar:setPercent(mpValue);

		local btnClick = heroData.ui.btnClick;
		local headAction = heroData.ui.headAction;

		if isLiving==false then --如果已经死亡
			--hp
			heroData.ui.hpBar:setPercent(0);
			--mp
			heroData.ui.mpBar:setPercent(0);

			btnClick:setEnabled(false);

			-- local color = heroData.ui.imagePanel:getColor();
			-- color.r = 110;
			-- color.b = 90;
			-- color.g = 90;
			-- heroData.ui.imagePanel:setColor(color);
			if heroData.ui.imagePanel:isGray() == false then
				heroData.ui.imagePanel:setGray(true);
			end
			--_G.SuperTools():setNodeGray(heroData.ui.imagePanel, true);
			if headAction~=nil and headAction:isPlaying() == true then
				heroData.ui.headAction:gotoFrameAndPause(0);
				heroData.ui.headImage:loadTexture(""..heroData.headPhotoId[1], _G.Widget.PLIST);
			end
		elseif heroData.isBackUp==false then
			if mpValue == 100 then	--mp满,可以释放主动技能
				btnClick:setEnabled(true);
				if headAction~=nil and headAction:isPlaying() == false then
					headAction:play("head_animation", true);

					--播放音效
					--local str = "ui/Energy_Meet";
					--_G.AudioManager():playEffect(str);
					heroData.ui.headImage:loadTexture(""..heroData.headPhotoId[2], _G.Widget.PLIST);
				end
				--_G.print("---------------mpValue");
				if _G.GuideManager():isFinishAllGuide() == false or _G.UserManager():getIsNewPlayer() == 1 then 
					if lock == false then 
						lock = true;
						local eventType;
						if _G.UserManager():getIsNewPlayer() == 1 then 
							eventType = "first_fight";
						else
							eventType = "guanka_fight";
						end
						_G.print("---------------"..eventType);
						_G.UIManager():FireEvent4s2f(_G.UE_SHOW, "xinshouzhandou_dazhao", eventType, heroData.ui.btnClick:getName(), 
							this:getName(), heroData.headPhotoId[2], hpValue, "tanchu_juqing_zhezhao");
					end
				end
			else
				btnClick:setEnabled(false);
				if headAction~=nil and headAction:isPlaying() == true then
					heroData.ui.headAction:gotoFrameAndPause(0);
					heroData.ui.headImage:loadTexture(""..heroData.headPhotoId[1], _G.Widget.PLIST);
					lock = false; --新手战斗，英雄放完大招mp为0后才允许其他英雄放大招
				end
			end

			if heroData.ui.imagePanel:isGray() == true then
				heroData.ui.imagePanel:setGray(false);
			end
			--heroData.ui.imagePanel:setColor(_G.Color3B.WHITE);  --设置为白色
			--_G.SuperTools():setNodeGray(heroData.ui.imagePanel, false);

		else 	--后备人员
			if headAction~=nil and headAction:isPlaying() == true then
				heroData.ui.headAction:gotoFrameAndPause(0);
			end

			if heroData.backupHpRecoverCD~=nil then
				heroData.backupHpRecoverCD = heroData.backupHpRecoverCD - delta; --切换后备人员 hp恢复 cd计时
				if heroData.backupHpRecoverCD<0 then
					local value = _G.Battle_Setting.backup_person_hp_recover_map;
					if value~=nil then
						hero:cureHp(value, false);--治疗
					end
					heroData.backupHpRecoverCD = _G.Battle_Setting.backup_person_hp_recover_cd_time;
				end
			end

			if heroData.ui.imagePanel:isGray() == true then
				heroData.ui.imagePanel:setGray(false);
			end
			--heroData.ui.imagePanel:setColor(_G.Color3B.WHITE);  --设置为白色
			--_G.SuperTools():setNodeGray(heroData.ui.imagePanel, false);
		end

	end

end

--更新boss
function battle_updateUIBossStatus(hero, fightData)
	if hero and hero:isLiving() then
		if zdjm_boss_head_panel:isVisible() == false then
			zdjm_boss_head_panel:setVisible(true);

			if zhandouData.bossHeadPhotoId ~= fightData.headPhotoId then
				zhandouData.bossHeadPhotoId = fightData.headPhotoId;
				zdjm_boss_head_image:loadTexture(""..zhandouData.bossHeadPhotoId, _G.Widget.PLIST);

				local basicId = hero:getBasicDataId();
				local basicData = _G.MonsterTable():getItemById(basicId);

				--_G.print("basicId:"..basicId..", bossHeadPhotoId:"..zhandouData.bossHeadPhotoId);
				if basicData ~= nil then
					zdjm_boss_name_text:setString(basicData.name);
					--_G.print("bossname :"..basicData.name);
				end
			end
		end

		local hpValue = hero:getHp();
		local hpMaxValue = hero:getHpMax();
		zhandouData.boss_max_hp = hpMaxValue; --记录boss最大血量
		zhandouData.boss_hp_new = hpValue;

		--_G.print("boss curhp:"..hpValue..", maxhp:"..hpMaxValue);

		if zhandouData.isBossFlag==false then 
			zhandouData.isBossFlag = true;
			zhandouData.boss_bar_hp_value = hpValue;--记录boss血条当前血量值

			local colorSeq = fightData.boss_hp_color;
			zhandouData.bossHpColor = _G.split(colorSeq, ","); --boss血条颜色列表
		end

		-- boss 血量
		if zhandouData.isBossFlag then
			-- local progress = (zhandouData.boss_hp_new / zhandouData.boss_max_hp) * 100;
			-- zdjm_boss_loadingBar:setPercent(progress);
			battle_set_boss_hp_bar(zhandouData.boss_hp_new);
		end

	else
		zdjm_boss_head_panel:setVisible(false);

		-- 重置血条
		for i,v in _G.ipairs(_G.Battle_Setting.ui_boss_bar_seq) do
			--_G.print("i:"..i..", v:"..v);
			zdjm_boss_loadingBar[i]:setVisible(false);
		end
	end

end

function battle_set_boss_hp_bar(hpValue)
	if zhandouData.boss_max_hp==nil or zhandouData.boss_max_hp<=0 then
		return;
	end
	
	local ui_boss_bar_color = {};
	
	for i,v in _G.ipairs(zhandouData.bossHpColor) do
		local color = _G.Battle_Setting.ui_boss_bar_seq_to_color[v];
		if color~= nil then
			local nextI =  #ui_boss_bar_color + 1;--下一个索引id
			ui_boss_bar_color[nextI] = color;
		end
	end
	
	if #ui_boss_bar_color == 0 then
		ui_boss_bar_color = _G.Battle_Setting.ui_boss_bar_color_default;
	end
	
	--ui_boss_bar_color = {"blue", "green",  "red"};
	local hpMaxValue = zhandouData.boss_max_hp;
	local count = #ui_boss_bar_color;
	local oneBarValue = hpMaxValue/count;-- 单个bar的值
	local barIndex = 1;
	while hpValue>oneBarValue do 
		hpValue = hpValue - oneBarValue;
		barIndex = barIndex + 1;
	end
	local process = (hpValue / oneBarValue) * 100;
	
	-- 重置血条
	for i,v in _G.ipairs(_G.Battle_Setting.ui_boss_bar_seq) do
		local color = ui_boss_bar_color[i];
		local srcId = _G.Battle_Setting.ui_boss_bar_color_to_id[color];
		
		if srcId~=nil then
			zdjm_boss_loadingBar[i]:loadTexture(""..srcId, _G.Widget.PLIST);
		end
		
		if i<barIndex then
			zdjm_boss_loadingBar[i]:setVisible(true);
			zdjm_boss_loadingBar[i]:setPercent(100);
		elseif i==barIndex then
			zdjm_boss_loadingBar[i]:setVisible(true);
			zdjm_boss_loadingBar[i]:setPercent(process);
		elseif i>barIndex then
			zdjm_boss_loadingBar[i]:setVisible(false);
		end
	end
end

-- function battle_get_boss_bar(i)
-- 	local name = "zdjm_boss_loadingBar_"..i;
-- 	return _G[name];
-- end

function battle_updateUIKillNumStatus_C2L()
	-- body
	if _G.GameMachine():isScript("slbd_fight") then

	elseif _G.GameMachine():isScript("cwsk_fight") then
		local killMax = _G.HeroManager():getKillAimExpectCount();
		local killCurrent = _G.HeroManager():getAllKillAimCount();
		if killMax>0 and killCurrent>0 then
			local killMaxNum = _G.HeroManager():getKillAimExpectNum(_G.HeroManager():getKillAimExpectId(killMax - 1));
			local killCurrentNum = _G.HeroManager():getKillAimNum(_G.HeroManager():getKillAimId(killCurrent - 1));
			local remainNum = killMaxNum - _G.GameMachine():getDeadEnemyCount();
			if remainNum < 0 then
				remainNum = 0;
			end
			zdjm_aim_num_text:setString(""..remainNum); --剩余
			zdjm_kill_num_text:setString(""..killCurrentNum); --击杀
		end
	elseif _G.GameMachine():isScript("zljd_fight") then
		zdjm_kill_num_text:setString("".._G.HeroManager():getPointFightDeadNum());
	else
		local killNum = "".._G.GameMachine():getDeadEnemyCount();
		local aimNum = "".._G.GameMachine():getAllEnemyCount();
		zdjm_kill_num_text:setString(killNum); --击杀
		zdjm_aim_num_text:setString(aimNum);	--目标
	end
end

-- function battle_zhandou_update(delta)

-- 	if zhandouData.backupCD~=nil then
-- 		zhandouData.backupCD = zhandouData.backupCD - delta; --切换后备人员 cd计时
-- 		if zhandouData.backupCD<0 then
-- 			zhandouData.backupCD = 0;
-- 		end
		
-- 		local backupCDNode = _G.ScriptManager():getBackupCDNode_L2C();
-- 		if backupCDNode then
-- 			local percent = (zhandouData.backupCD / _G.Battle_Setting.backup_person_cd_time) * 100;
-- 			backupCDNode:setPercentage(percent);
-- 		end
-- 	end

-- 	if _G.GameMachine():isScript("slbd_fight") then

-- 	elseif _G.GameMachine():isScript("cwsk_fight") then
-- 		local killMax = _G.HeroManager():getKillAimExpectCount();
-- 		local killCurrent = _G.HeroManager():getAllKillAimCount();
-- 		if killMax>0 and killCurrent>0 then
-- 			local killMaxNum = _G.HeroManager():getKillAimExpectNum(_G.HeroManager():getKillAimExpectId(killMax - 1));
-- 			local killCurrentNum = _G.HeroManager():getKillAimNum(_G.HeroManager():getKillAimId(killCurrent - 1));
-- 			zdjm_aim_num_text:setString(""..(killMaxNum - _G.GameMachine():getDeadEnemyCount())); --剩余
-- 			zdjm_kill_num_text:setString(""..killCurrentNum); --击杀
-- 		end
-- 	elseif _G.GameMachine():isScript("zljd_fight") then
-- 		zdjm_kill_num_text:setString("".._G.HeroManager():getPointFightDeadNum());
-- 	else
-- 		local killNum = "".._G.GameMachine():getDeadEnemyCount();
-- 		local aimNum = "".._G.GameMachine():getAllEnemyCount();
-- 		zdjm_kill_num_text:setString(killNum); --击杀
-- 		zdjm_aim_num_text:setString(aimNum);	--目标
-- 	end
-- end

--更新物品掉落
function battle_updateUIItem_C2L(num)
	local count = _G.tonumber(zdjm_rewards_num_text:getString());
	count = count + num;
	zdjm_rewards_num_text:setString(""..count);
end

--更新时间
function battle_updateUITime_C2L(delta, minute, second)
	minute = (minute>=0 and minute) or 0;
	second = (second>=0 and second) or 0;
	
	local minuteStr;
	if minute<10 then
		minuteStr = "0" .. minute;
	else
		minuteStr = "" .. minute;
	end
	local secondStr;
	if second<10 then
		secondStr = "0" .. second;
	else
		secondStr = "" .. second;
	end
	local timeStr = minuteStr .. ":" .. secondStr;

	if mCurScript == "sjjbs_fight" then --世界锦标赛
		zdjm_worldMacth__time_text:setString(timeStr);
	else
		zdjm_time_text:setString(timeStr);
	end
end
--全国锦标赛初始化
function sjjbs_init()
	zdjm_worldMacth_panel:setVisible(true)
	zdjm_fight_msg_panel:setVisible(false)
	zdjm_boss_head_panel:setVisible(false)
	zdjm_pause_panel:setVisible(false)
	--zdjm_servant_button:setVisible(true)
	zdjm_servant_button:setEnabled(false)
	--zdjm_auto_fight_button:setVisible(true)
	zdjm_auto_fight_button:setEnabled(false)
	zhandouData.isAuto = true;
	record_autoFight(zhandouData.isAuto);
	_G.GameMachine():setAutoFight(true);
	
	for i = 1, 3 do
		worldMatch_enemy_msg.result[i].bg:setVisible(false)
		worldMatch_self_msg.result[i].bg:setVisible(false)
	end
	
	worldMatch_enemy_msg.name:setString(_G.Worldmatch_emeny_info.name)
	worldMatch_enemy_msg.head:loadTexture(_G.Worldmatch_emeny_info.headIcon)
	worldMatch_enemy_msg.headKuang:loadTexture(_G.Worldmatch_emeny_info.iconKuang)
	
	local playerName = _G.UserManager():getNickName(); 
	local photoId = _G.UserManager():getPlayerIcon() --玩家头像
	local photoIdKuang = _G.UserManager():getPlayerKuang() --玩家头像框
	worldMatch_self_msg.name:setString(playerName)
	worldMatch_self_msg.head:loadTexture(photoId)
	worldMatch_self_msg.headKuang:loadTexture(photoIdKuang)
	
	sjjbs_fight_before(0)
end

local countIconTab = {}
countIconTab[1] = 20175
countIconTab[2] = 20173
countIconTab[3] = 20174
--全国锦标赛显示第几场
function sjjbs_fight_before(_battleCount)

	sjjbs_count_img:loadTexture(countIconTab[_battleCount + 1])
	sjjbs_tips_panle:setVisible(true)
	sjjbs_before_panel:setVisible(true)
	sjjbs_result_panel:setVisible(false)
	_G.GameMachine():setUpdateRoleFight(false);
	
	if sjjbs_before_action:isPlaying() then
		sjjbs_before_action:gotoFrameAndPause(40)
		sjjbs_before_action:resume()
	else
		sjjbs_before_action:play("battleCount_animation",false)
	end
	
	_G.MyTimer():unregisterAgent("sjjbs_fight_before", this:getName());
	_G.MyTimer():registerAgent("sjjbs_fight_before", "sjjbs_fight_next_go", this:getName(), 2.5, 1, false); 
end

function sjjbs_fight_next_go()
	sjjbs_tips_panle:setVisible(false)
	_G.GameMachine():setUpdateRoleFight(true);
end

local winIconTab = {}
winIconTab.win = 20162
winIconTab.fail = 20161

--全国锦标赛显示当前场次结果
function sjjbs_fight_result(_result)

	--场次从0开始 进来这里时已经 +1 刚好和table的下标一致
	local curBattleCount = _G.GameMachine():getCurBattleCount()
	worldMatch_enemy_msg.result[curBattleCount].bg:setVisible(true)
	worldMatch_self_msg.result[curBattleCount].bg:setVisible(true)
	
	_G.print("sjjbs_fight_result : ".._result)
	
	if _result == "0" then --失败
		worldMatch_enemy_msg.result[curBattleCount].bg:loadTexture(20183)
		worldMatch_self_msg.result[curBattleCount].bg:loadTexture(20177)

		sjjbs_result_img:loadTexture(winIconTab.fail)
	elseif _result == "1" then --胜利
		worldMatch_enemy_msg.result[curBattleCount].bg:loadTexture(20177)
		worldMatch_self_msg.result[curBattleCount].bg:loadTexture(20183)
		sjjbs_result_img:loadTexture(winIconTab.win)
	end
	
	sjjbs_tips_panle:setVisible(true)
	sjjbs_before_panel:setVisible(false)
	sjjbs_result_panel:setVisible(true)
	_G.GameMachine():setUpdateRoleFight(false);
	zhandouData.nextOnline = 0;
	resetHeadData();
	

	sjjbs_result_action:play("battleResult_animation",false)

	
	--_G.MyTimer():unregisterAgent("sjjbs_fight_result", this:getName());
	--_G.MyTimer():registerAgent("sjjbs_fight_result", "sjjbs_fight_result_next", this:getName(), 2, 1, false); 
end

function sjjbs_fight_result_next()
	
	local isOver = _G.getWorldMacthBattleResult(); 
	if isOver == false then
		local curBattleCount = _G.GameMachine():getCurBattleCount()
		sjjbs_fight_before(curBattleCount)
		_G.GameMachine():startNextBattle();
	end
end
