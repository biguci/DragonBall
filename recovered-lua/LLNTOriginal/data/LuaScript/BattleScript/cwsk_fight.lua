--错位时空
function cwsk_fight_initIt()--设置攻击方英雄位置排布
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
			hero:setAutoFight(false);
			if loop >= Battle_Setting.backup_person_online_count then
				hero:setBackupPerson(true);
			else
				hero:setBackupPerson(false);
			end
			hero:setHeroControlType(HERO_DEFAULT);
			_G.GameMachine():addControlHero(hero);
		end
	end

	--女仆
	local servantSize = HeroManager():getHeroBattleServantDataSize();
	local index = 0;
	for index = 0, servantSize - 1 do
		local servantInfo = HeroManager():getHeroBattleSerDataByIndex(index);
		cwsk_fight_createServantActorInScene(servantInfo);
	end
	
end

--加载女仆英雄
function cwsk_fight_createServantActorInScene(servantInfo)
	-- body
	if servantInfo ~= nil then
		local hero = GameMachine():createControlServantHero(servantInfo);
		if hero ~= nil then
			local windowSize = ConfigManager():getWindowSize();
			hero:SetPos(windowSize.width / 2, windowSize.height / 2);
			hero:setBackupPerson(false);
			hero:setHeroControlType(HERO_CANOTCONTROL);
			hero:setServantPerson(true); --女仆标记
			GameMachine():addControlHero(hero);
		end
	end
end

function cwsk_fight_update(delta)

end

function cwsk_fight_preLoad(json)--解析下发数据
	_G.HeroManager():clearDieAim();
	local playerInfo = cjson.decode(json);
	if playerInfo == nil then
		return;
	end
	local dataArray = playerInfo["kills"];
	local str = "";
	local saveId;
	if dataArray ~= nil then
		for loop = 1,#dataArray do
			local info = dataArray[loop];
			if info ~= nil then
				local id = ""..info["id"];
				saveId = id;
				id = _G.tonumber(id);
				_G.HeroManager():setEnemyIsAim(id,true);

				local killNum = info["c"];
				local monsterData = _G.MonsterTable():getItemById(id);
				str = str..monsterData.name;
				str = str.." x "..killNum;

				_G.Battle_Setting.cwsk_kill_aim_id = id;
				_G.Battle_Setting.cwsk_kill_aim_num = _G.tonumber(killNum);
			end
		end
	end
	_G.print("cwsk monster name:"..str..", saveId:"..saveId);
	_G.UIManager():FireEvent3s(_G.UE_SHOW2, "cwsk_aim_info", saveId, str, "zhandoujiemian");
	_G.GameMachine():setUpdateRoleFight(false);

	--女仆数据 客户端本地计算
	local size = _G.TeamManager():getServantSize();
	for index=0, size-1 do
		local servantData = _G.TeamManager():getServantByIndex(index);
		if servantData ~= nil then
			local item = _G.ServantTable():getItemById(servantData.id);
			if item ~= nil then
				local shareId = _G.Battle_Setting.servant_hero_templateid; --英雄模板id（写死一个相同的）
				local hpQual = servantData.hp;
				local attackQual = servantData.attack;
				local growQual = servantData.grow;
				local lv = servantData.lv;
				
				local maxHp = servantData.hpValue;
				local attack = servantData.attackValue;
				--attack, maxHp, grow = _G.servant_calculateValue(servantData.id, lv, attackQual, hpQual, growQual);

				local strSkills = "".._G.TeamManager():getSkillId(index, 0);
				local servantInfo = HeroManager():createHeroBattleServantData(shareId, maxHp, attack, strSkills);
				servantInfo.shareId = shareId; --英雄模板id（写死一个相同的）
				servantInfo.id = servantData.id;
				servantInfo.lv = lv;
				servantInfo.maxHp = maxHp;	--生命值
				servantInfo.attack = attack;	--攻击力
				servantInfo.hpQual = hpQual;		--生命资质
				servantInfo.attQual = attackQual;	--攻击资质
				servantInfo.growQual = growQual;	--成长资质

				--出场特效
				servantInfo.effectId = item.effId;
				servantInfo.fightIcon = item.icon2;
				servantInfo.cdTime = item.cdTime;
			end
		end
	end
end

function com_fight_drop(dropInfo)--掉落模拟
	local emDrop = {};
	local bosDrop = {};
	local emIndex = 0;
	local boxIndex = 0;
	local itemArray = dropInfo["drops"];
	if itemArray == nil then
		return;
	end
	for loop = 1,#itemArray do
		local info = itemArray[loop];
		local itemId = tonumber(""..info["id"]);
		local itemNum = tonumber(""..info["c"]);
		local ty = tonumber(""..info["t"]);
		if ty == 1 then--BOSS
			for loop = 1,itemNum do
				bosDrop[boxIndex] = itemId;
				boxIndex = boxIndex + 1;
			end
		else
			for loop = 1,itemNum do
				emDrop[emIndex] = itemId;
				emIndex = emIndex + 1;
			end		
		end
	end

	HeroManager():filterEnemy();
	local num = HeroManager():getEmBattleDataNum();
	if num > 0 then
		for loop = 0,emIndex - 1 do
			local index0 = ScriptManager():getRand(num);
			local emNum = HeroManager():getEnemyCount(index0);
			if emNum > 0 then
				local index1 = ScriptManager():getRand(emNum);
				HeroManager():addDropItemId(index0,index1,emDrop[loop]);
			end
		end
	end
	num = HeroManager():getBossCount();
	if num > 0 then
		for loop = 0,boxIndex - 1 do
			local index = ScriptManager():getRand(num);
			local id = HeroManager():getBossId(index);
			if id > 0 then
				HeroManager():addDropItemId(id,bosDrop[loop]);
			end
		end
	end
end

function cwsk_fight_sendResult(id)--发送战斗结果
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