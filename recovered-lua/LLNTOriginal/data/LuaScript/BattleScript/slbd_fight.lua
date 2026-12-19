--实力补刀

function slbd_fight_initIt()--设置攻击方英雄位置排布
	local windowSize = ConfigManager():getWindowSize();
	local minX = GameMachine():getPositionXmin();
	local teamSize = _G.TeamManager():getMemberNum();
	for loop = 0, teamSize - 1 do
		local id = _G.TeamManager():getHeroIdByIndex(loop);
		local hero = _G.GameMachine():createControlHero(id,false);
		if hero ~= nil then
			if loop == 0 then
				hero:SetPos(350,350);--英雄1位置
			elseif loop == 1 then
				hero:SetPos(350,220);--英雄2位置
			elseif loop == 2 then
				hero:SetPos(150,440);--英雄3位置
			elseif loop == 3 then
				hero:SetPos(150,150);--英雄4位置
			else
				hero:SetPos(150,150);
			end
			hero:setBornHp(-1);

			local addMp = 0;
			local addPower = _G.GameMachine():getCurBattleData().addPower;
			if addPower > 0 then
				addMp = addMp + addPower;
			end 

			local finallyData = hero:getFightData(true):getFightDataFinally();
			local heroMp = finallyData.mp_born;
			if heroMp > 0 then
				addMp = addMp + heroMp;
			end

			if addMp > 0 then
				hero:setBornMp(addMp);
			else
				hero:setBornMp(-1);
			end

			if loop >= Battle_Setting.backup_person_online_count then
				hero:setBackupPerson(true);
			else
				hero:setBackupPerson(false);
			end
			hero:setHeroControlType(HERO_CANOTCONTROL_INFO);
			hero:setAutoFight(false);
			_G.GameMachine():addControlHero(hero);
		end
	end
end

function slbd_fight_update(delta)

end

function slbd_fight_preLoad(json)--解析下发数据
	_G.HeroManager():clearDieAim();
	local playerInfo = cjson.decode(json);
	if playerInfo == nil then
		return;
	end
	local dataArray = playerInfo["kills"];
	local str = "Hạ gục ";
	if dataArray ~= nil then
		for loop = 1,#dataArray do
			local info = dataArray[loop];
			if info ~= nil then
				local id = tonumber(""..info["id"]);
				local num = tonumber(""..info["c"]);
				--eventSys:pushEvent("GE_GAMEPLAY_OPEN_SELECT_CONTROL",id, num);
				_G.UIManager():FireEvent3s(_G.UE_SHOW2, "slbd_sel_hero_info", ""..info["id"], ""..info["c"], "zhandoujiemian");
				_G.HeroManager():setEnemyIsAim(id,true);
				str = str..info["c"];
				str = str.." con";
				local monsterData = _G.MonsterTable():getItemById(id);
				str = str..monsterData.name;
				--str = str..dataMgr:getMonsterData(id):getNameStr();
				str = str..",";
			end
		end
	end

	_G.UIManager():FireEvent2s(_G.UE_SHOW2, "slbd_aim_info", str, "zhandoujiemian");
	_G.GameMachine():setUpdateRoleFight(false);
end

function slbd_fight_sendResult(id)--发送战斗结果
	local count = _G.HeroManager():getAllKillAimCount();
	local json = "{";
	json = json.."\"kills\":[";
	count = count - 1;
	for loop = 0,count do
		json = json.."{\"id\":";
		local id = _G.HeroManager():getKillAimId(loop);
		json = json..id;
		json = json..",\"c\":";
		json = json.._G.HeroManager():getKillAimNum(id);
		if loop == count then
			json = json.."}";
		else
			json = json.."},";
		end
	end
	json = json.."],";
	json = json.."\"aims\":[";
	local countE = _G.HeroManager():getKillAimExpectCount();
	countE = countE - 1;
	for loop = 0,countE do
		json = json.."{\"id\":";
		local id = _G.HeroManager():getKillAimExpectId(loop);
		json = json..id;
		json = json..",\"c\":";
		json = json.._G.HeroManager():getKillAimExpectNum(id);
		if loop == countE then
			json = json.."}";
		else
			json = json.."},";
		end
	end
	json = json.."]";
	local timeOut = 0;---1超时0未超时
	if _G.ScriptManager():isTimeOver_L2C() then
		timeOut = -1;
	end	
	json = json..",\"timeOut\":"..timeOut.."}";
	_G.CPacketManager:sendC2SFightResult(tonumber(id),json);

	_G.SuperTools():showDamper_Net(true);	--显示loading
	-- eventSys:pushEvent("GE_LOADING_OPEN"); -- 显示loading
	-- eventSys:pushEvent("GE_FIGHT_DAMGE_INFO_UPDATE");
end