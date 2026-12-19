Battle_secne_data = {};
local sceneData = Battle_secne_data;

--检查战斗是否结束
function battle_isBattleOver_C2L(script)
	local isOver = false;--是否结束战斗
	local isSlow = false;--是否播放慢动作
	local isWin = false;--是否胜利
	
	if script == "jjc_fight" or script == "tkjjc_fight"then  --地区挑战 全国联赛，超时伤害高者胜
			if GameMachine():getEnemyDamage() > GameMachine():getHeroDamage() then
				isWin = true;
			end
		end
	
	--全国锦标赛
	if script == "sjjbs_fight" then
	
		if GameMachine():getUpdateRoleFight() == false then
			return isOver, isSlow, isWin;
		end
	
		isOver, isSlow, isWin = getWorldMacthBattleResult()
		
		if isOver then
			return isOver, isSlow, isWin;
		end
		
		local curCount = GameMachine():getCurBattleCount()
		
		if GameMachine():isCurBattleAllHeroDead() then--本场英雄死光 	结束战斗
			isWin = false;
			--print("ScriptManager():isCurBattleAllHeroDead() :  "..curCount)
			recordWorldMacthBattleResult(isWin)
			isOver, isSlow, isWin = getWorldMacthBattleResult()
			return isOver, isSlow, isWin;
		end
		if GameMachine():isCurBattleAllEnemyDead() then--本场敌人死光 	结束战斗
			isWin = true;
			--print("ScriptManager():isCurBattleAllEnemyDead() :  "..curCount)
			recordWorldMacthBattleResult(isWin)
			isOver, isSlow, isWin = getWorldMacthBattleResult()
			return isOver, isSlow, isWin;
		end
		if ScriptManager():isTimeOver_L2C() then--时间到了 结束战斗
			isOver = false;
			isSlow = false;
			isWin = false;
			
			--超时伤害高者胜
			if GameMachine():getWorldMacthEnemyDamageByCount(curCount) > GameMachine():getWorldMacthHeroDamageByCount(curCount) then
				isWin = true;
			end
			
			--print("ScriptManager():isTimeOver_L2C() :  "..curCount)
			recordWorldMacthBattleResult(isWin)
			isOver, isSlow, isWin = getWorldMacthBattleResult()
			return isOver, isSlow, isWin;
		end
		isOver, isSlow, isWin = getWorldMacthBattleResult()
		return isOver, isSlow, isWin;
	end
	if ScriptManager():isTimeOver_L2C() then--时间到了 结束战斗
		isOver = true;
		isSlow = false;
		isWin = false;
		--_G.print("isTimeOver_L2C");
	end
	
	if ScriptManager():isAllHeroDead_L2C() then--英雄死光 结束战斗
		isOver = true;
		isSlow = false;
		isWin = false;
		--_G.print("isAllHeroDead_L2C");
	end
	
	if ScriptManager():isAllEnemyDead_L2C() then--敌人死光 结束战斗
		isOver = true;
		isSlow = false;
		isWin = true;
		--_G.print("isAllEnemyDead_L2C");
	end
	
	if ScriptManager():isTowerDead_L2C() then--是否有塔挂了 结束战斗
		isOver = true;
		isSlow = false;
		isWin = false;
		--_G.print("isTowerDead_L2C");
	end
	
	if ScriptManager():isBDHeroDead_L2C() then--是否有补刀英雄挂了 结束战斗
		isOver = true;
		isSlow = false;
		isWin = false;
		--_G.print("isBDHeroDead_L2C");
	end

	if ScriptManager():isMoveEnd_L2C() then--是否巡逻者类型的怪跑到了终点
		isOver = true;
		isSlow = false;
		isWin = false;
		--_G.print("isMoveEnd_L2C");
	end	

	if ScriptManager():isPatrolmanDead_L2C() then--是否巡逻者类型的怪挂了
		isOver = true;
		isSlow = false;
		isWin = false;
		--_G.print("isPatrolmanDead_L2C");
	end	
	
	if ScriptManager():getIsBreakFight() then--终止战斗
		isOver = true;
		isSlow = false;
		isWin = false;	
	end

	if (script == "cwsk_fight") then
		local killNum = _G.HeroManager():getKillAimNum(_G.Battle_Setting.cwsk_kill_aim_id);
		if killNum >= _G.Battle_Setting.cwsk_kill_aim_num then
			isOver = true;
			isSlow = false;
			isWin = true;
		end
	end
	
	--myPrint("script  = " .. script);
	local scirpt_over = script .. "_over";
	if _G[scirpt_over] then
		if _G[scirpt_over]() then
			isOver = true;
			isSlow = false;
			isWin = false;
		end
	end

	if isOver == true then
		_G.UIManager():FireEvent(_G.UE_UPDATE_DATA, "tanchu_jiesuan_shanghaitongji");
	end
	
	-- --执行脚本
	local sceneData = Battle_secne_data;
	local funArr = sceneData.overScripArr;
	for i,fun in ipairs(funArr) do
		local isOver_, isSlow_, isWin_ = fun();--是否结束战斗
		if isOver_==true then
			isOver, isSlow, isWin = isOver_, isSlow_, isWin_;
			break;
		end
	end
	
	-- if isOver and PlayFunctionScript:isArena3V3() then--3v3竞技场做最后统计
	-- 	pv3_checkState();
	-- end
	
	return isOver, isSlow, isWin;
end

--检查对应模板id的角色是否死亡
function battle_scene_script_over_death(templateId)
	templateId = tonumber(templateId); --需要检查的模板id
	
	local isOver = false;--是否结束战斗
	local isSlow = false;--是否播放慢动作
	local isWin = false;--是否胜利
	
	local sceneData = Battle_secne_data;
	local deathArr = sceneData.deathArr;
	for i,v in ipairs(deathArr) do--循环死亡角色的数据模板id
		if templateId == v then--对应模板id的角色已经死亡 结束战斗
			isOver = true;
			isSlow = true;
			isWin = true;
		end
	end
	
	return isOver, isSlow, isWin;
end

--角色死亡回调脚本
function battle_targetDeath_C2L(target)
	
	if target:isGroupA() or target:isGroupB() then
		local hero = tolua.cast(target,"CHero");
		local fightData = hero:getFightDataFinally();--英雄数据
		local templateId = fightData.templateId;--英雄数据模板id
		
		local deathArr = Battle_secne_data.deathArr;	-- dung bang truc tiep, tranh global sceneData chua gan
		if deathArr ~= nil then
			deathArr[#deathArr + 1] = templateId;
		end--将死亡角色的数据模板id保存
		
		--boss死亡播放慢动作
		if fightData.isBoss == true then
			GameMachine():setTimeScale(Battle_Setting.battle_slow_motion_time_scale, Battle_Setting.boss_die_slow_motion_time_duration);--修改时间缩放比例
		end
		
		--在场英雄死亡后自动切换后备人员
		zhandoujiemian.battle_switch_backup_auto(hero:getUniqueId());

	elseif target:isGroupC() then
		battle_goods_die(target);
	else
		ScriptManager():assert_L2C(debug.traceback());
	end
end

-- function battle_update_C2L( delta )
-- 	-- body
-- 	zhandoujiemian.battle_zhandou_update(delta);
-- end

-- ========== 收集脚本 begin ==========
function battle_battleStart_C2L(script)
	
	--重置数据
	Battle_secne_data = {};
	sceneData = Battle_secne_data;
	sceneData.deathArr = {};--死亡角色模板id
	sceneData.overScripArr = {};--战斗结束脚本列表
	sceneData.goodsScriptArr = {};--物件脚本列表
	sceneData.goodsDataArr = {};--物件数据列表
	
	--需要解析的脚本
	local scriptArr = {
						over_	= sceneData.overScripArr,	--战斗结束脚本
						goods_	= sceneData.goodsScriptArr,	--场景物件脚本
						};
	
	
	--解析脚本
	local strArr = split(script, ";");
	for i,v in ipairs(strArr) do
		if v~="" then
			local funStr = "battle_scene_script_"..v;--完整函数名
			local isOk = false;
			
			for pre,arr in pairs(scriptArr) do
				isOk = battle_scene_script_collect(funStr, pre, arr);--收集脚本函数
				if isOk==true then
					break;
				end
			end
			
			if isOk==false then--判断函数是否存在
				_G.print("script = " .. v .. " is nil !!!");
				_G.ScriptManager():assert_L2C(debug.traceback());
			end
		end
	end
	
	--执行goods脚本
	local funArr = sceneData.goodsScriptArr;
	for i,fun in ipairs(funArr) do
		fun();--执行goods脚本
	end
end

--收集脚本
function battle_scene_script_collect(script, pre, funArr)
	local index = string.find(script, pre);
	if index~=nil then
		local funName = script;
		local isExist = battle_check_fun(funName);--检查函数是否存在
		if isExist== true then
			local funStr = "return " .. funName;--拼接函数
			local fun = loadstring(funStr);--编译
			
			local nextI =  #funArr + 1;
			funArr[nextI] = fun;--保存函数
			return true;
		else
			return false;
		end
	else
		return false;
	end
end

--检查函数是否存在
function battle_check_fun(funName)
	local i,_ = string.find(funName,"%(");
	funName = string.sub(funName, 1, i-1);
	if _G[funName] then
		return true;
	else
		return false;
	end
end
-- ========== 收集脚本 end   ==========

--设置战斗类型（关卡、错位时空、竞技场、3v3、刀锋等。。。。） 我觉得还是让服务器下发json的时候，带一个跳转类型过来
-- 1关卡、2竞技场、3错位时空、4刀锋迷宫、5天空竞技场、6、奇遇。。。
function battle_setFightType( _fightType )
	-- body
	Battle_Setting.fightType = _fightType;
end

--结算处理。结束战斗状态机，根据战斗类型，跳转至对应界面
function battle_jiesuan_dealByType( _win )
	-- body
	local isWin;
	if(_win == true) then
		isWin = 1;
	else
		isWin = 0;
	end
	_G.GameStateManager():NextState(_G.IGameState.GS_MAIN_UI);	--切换状态机

	_G.print("battle_jiesuan_dealByType type========="..Battle_Setting.fightType);

	--_G.UIManager():showBeforeHideUI();  --显示没有按照层级，改成手动显示

	if Battle_Setting.fightType == 1 then --关卡战斗
		_G.AudioManager():playBackgroundSound("fight1", true);

		local view = _G.UIManager():getUIViewByName("guanqia_xuanguan"); --结算界面隐藏，原界面显示在下一帧，会出现黑屏。手动获取uiview避免黑屏
		view:show();

		_G.UIManager():FireEvent2f(_G.UE_SHOW, -1, isWin,"guanqia_xuanguan");	--返回关卡选关界面
		local levelStatus = _G.GuanKaLevelTable():getLevelStatus();
		if(isWin == 1) then
			if(levelStatus == _G.GuanKaLevelTable().LS_NORMAL) then
				local normalGuanSize = _G.GuanKaLevelTable():getNormalRaidListSize();
				if(normalGuanSize % 10 == 0) then
					_G.UIManager():FireEvent(_G.UE_UPDATE_DATA, "guanqia_page");  --设置章节的索引为-1
				end
			elseif(levelStatus == _G.GuanKaLevelTable().LS_SECOND) then
				local secondRaidListSize = _G.GuanKaLevelTable():getSecondRaidListSize();
				if(secondRaidListSize % 10 == 0) then
					_G.UIManager():FireEvent(_G.UE_UPDATE_DATA, "guanqia_page");
				end
			end
		end
	elseif Battle_Setting.fightType == 2 then
		local view = _G.UIManager():getUIViewByName("zhujiemian_wudaohui"); --结算界面隐藏，原界面显示在下一帧，会出现黑屏。手动获取uiview避免黑屏
		view:show();
		_G.UIManager():FireEvent(_G.UE_SHOW, "zhujiemian_wudaohui"); --刷新竞技场界面
	elseif Battle_Setting.fightType == 3 then --3错位时空
		local view = _G.UIManager():getUIViewByName("fuben_jingshenshiguangwu");
		view:show();
		_G.UIManager():FireEvent(_G.UE_SHOW, "fuben_jingshenshiguangwu"); --优化队列中显示，结算后更新
		_G.UIManager():FireEvent(_G.UE_HIDE, "tanchu_jingshenshiguangwu_nanduxuanze");
	elseif Battle_Setting.fightType == 5 then --5天空竞技场
		local view = _G.UIManager():getUIViewByName("fuben_zuiqiangzhanshi");
		view:show();
		_G.UIManager():FireEvent(_G.UE_UPDATE, "fuben_zuiqiangzhanshi");
	elseif Battle_Setting.fightType == 6 then --6奇遇
		local view = _G.UIManager():getUIViewByName("fuben_babidifeichuan");
		view:show();
		_G.UIManager():FireEvent(_G.UE_UPDATE, "fuben_babidifeichuan");
	elseif Battle_Setting.fightType == 7 then --7卡琳塔
		local view = _G.UIManager():getUIViewByName("fuben_duohuikalinta"); 
		view:show();
		_G.UIManager():FireEvent(_G.UE_UPDATE, "fuben_duohuikalinta");
	elseif Battle_Setting.fightType == 8 then --8世界boss
		local view = _G.UIManager():getUIViewByName("fuben_shijieboss"); 
		view:show();
		_G.UIManager():FireEvent(_G.UE_SHOW, "fuben_shijieboss");
	elseif Battle_Setting.fightType == 9 then --9  联盟战争
		--local view = _G.UIManager():getUIViewByName("fuben_shijieboss"); 
		--view:show();
		_G.sendC2SCmd("tongWar:openMain");
	elseif Battle_Setting.fightType == 10 then --10 联盟副本
		local view = _G.UIManager():getUIViewByName("zhujiemian_lianmeng_xingqiudazhan"); --结算界面隐藏，原界面显示在下一帧，会出现黑屏。手动获取uiview避免黑屏
		view:show();
		_G.UIManager():FireEvent(_G.UE_SHOW, "zhujiemian_lianmeng_xingqiudazhan");
		_G.UIManager():FireEvent(_G.UE_UPDATE_DATA, "tanchu_lianmeng_xuanguan");
	elseif(Battle_Setting.fightType == 11) then --11 红绸军
		_G.UIManager():FireEvent(_G.UE_SHOW, "fuben_hongchoujunyaosai");
	elseif(Battle_Setting.fightType == 12) then --12 英雄殿堂
		local view = _G.UIManager():getUIViewByName("zhujiemian_yingxiong_diantang"); 
		view:show();
		_G.UIManager():FireEvent(_G.UE_UPDATE, "zhujiemian_yingxiong_diantang");
		_G.UIManager():FireEvent1f(_G.UE_SHOW, -1, "yingxiong_diantang_nandu");
	elseif(Battle_Setting.fightType == 13) then --13 世界武道会
		local view = _G.UIManager():getUIViewByName("zhujiemian_yuzhouwudaohui"); 
		view:show();
		_G.UIManager():FireEvent1f(_G.UE_SHOW, -1, "zhujiemian_yuzhouwudaohui");
	elseif(Battle_Setting.fightType == 14) then --14 世界锦标赛
		local view = _G.UIManager():getUIViewByName("main"); 
		view:show();
		_G.UIManager():FireEvent(_G.UE_SHOW, "worldmatch_main");
	end
end
local mDelayCount = 0 --延时处理
local mDelayTime = 1.2 --延时时间
function recordWorldMacthBattleResult(_isWin)
	
	if mDelayCount > mDelayTime then
		mDelayCount = 0
		local isWin = "0"
		if _isWin then
			isWin = "1"
		end
	
		local curCount = GameMachine():getCurBattleCount()
	
		GameMachine():setWorldMacthResult(_isWin)
		GameMachine():beforeNextBattle(2.0,_isWin)
		_G.UIManager():FireEvent2s(_G.UE_SHOW2, "sjjbs_fight_result", isWin, "zhandoujiemian");
	else
		mDelayCount = mDelayCount + 0.02
	end
	

end

--世界锦标赛战斗结果
function getWorldMacthBattleResult()
	local isOver = false
	local isWin = false
	local isSlow = false
	
	if GameMachine():getWorldMacthWinCount() >= 2 then
		isOver = true 
		isWin = true
	end
	
	if GameMachine():getWorldMacthLoseCount() >= 2 then
		isOver = true 
		isWin = false
	end
	
	return isOver , isSlow,isWin
end
