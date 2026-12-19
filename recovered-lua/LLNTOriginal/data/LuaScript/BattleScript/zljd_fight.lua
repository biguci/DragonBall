--占领据点

function zljd_fight_initIt()--设置攻击方英雄位置排布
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
			hero:setHeroControlType(HERO_DEFAULT);
			hero:setAutoFight(false);
			_G.GameMachine():addControlHero(hero);
		end
	end

	--女仆
	local servantSize = HeroManager():getHeroBattleServantDataSize();
	local index = 0;
	for index = 0, servantSize - 1 do
		local servantInfo = HeroManager():getHeroBattleSerDataByIndex(index);
		zljd_fight_createServantActorInScene(servantInfo);
	end
end

--加载女仆英雄
function zljd_fight_createServantActorInScene(servantInfo)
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

function zljd_fight_update(delta)

end

function zljd_fight_preLoad(json)--解析下发数据
	local playerInfo = cjson.decode(json);
	if playerInfo == nil then
		return;
	end
	local dataArray = playerInfo["kills"];
	if dataArray ~= nil then
		for loop = 1,#dataArray do
			local info = dataArray[loop];
			if info ~= nil then
				local id = tonumber(""..info["id"]);
				_G.HeroManager():setFightPointById(id);--标记据点
				local num = tonumber(""..info["c"]);
				_G.HeroManager():setPointFightAimNum(num);

				_G.UIManager():FireEvent1s1f(_G.UE_SHOW2, "zljd_aim_info", num, "zhandoujiemian");
				--eventSys:pushEvent("GE_GAMEPLAY_ZLJD_AIM_INFO",num);
				_G.GameMachine():setUpdateRoleFight(false);
			end
		end
	end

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
				--local grow = 0;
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

function zljd_fight_sendResult(id)--发送战斗结果
	local json = "{";
	json = json.."\"kills\":[";
	json = json.."{\"id\":";
	json = json.._G.HeroManager():getPointFightAimId();
	json = json..",\"c\":";
	json = json.._G.HeroManager():getPointFightDeadNum();
	if loop == count then
		json = json.."}";
	else
		json = json.."},";
	end
	
	json = json.."],";
	json = json.."\"aims\":[";
	json = json.."{\"id\":";
	json = json.._G.HeroManager():getPointFightAimId();
	json = json..",\"c\":";
	json = json.._G.HeroManager():getPointFightNum();
	if loop == countE then
		json = json.."}";
	else
		json = json.."},";
	end

	json = json.."]";
	local timeOut = 0;---1超时0未超时
	if _G.ScriptManager():isTimeOver_L2C() then
		timeOut = -1;
	end	
	json = json..",\"timeOut\":"..timeOut;
	json = json..",\"deads\":".._G.GameMachine():getDeadHeroCount();
	json = json.."}"
	_G.CPacketManager:sendC2SFightResult(tonumber(id),json);

	_G.SuperTools():showDamper_Net(true);	--显示loading
	-- eventSys:pushEvent("GE_LOADING_OPEN"); -- 显示loading
	-- eventSys:pushEvent("GE_FIGHT_DAMGE_INFO_UPDATE");
end