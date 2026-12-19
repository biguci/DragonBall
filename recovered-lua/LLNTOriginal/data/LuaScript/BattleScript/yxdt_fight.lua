local mIsBreakWin = false;

--英雄殿堂
function yxdt_fight_initIt()--设置攻击方英雄位置排布
	Battle_Setting.fightType = 12;
	local m_myFight = 0;
	local m_enemyFight = 0;
	mIsBreakWin = false;
	local m_currentBattleData = _G.GameMachine():getCurBattleData()
	local heroInfoBatch = GameMachine():getMyEmBattleData(0);

	if heroInfoBatch ~= nil then
		heroInfoBatch.delay = -1;
		heroInfoBatch.isAdd = true;

		local enemySize = GameMachine():getMyEnemydataSize(0);
		for i = 0, enemySize - 1 do
			local heroInfo = GameMachine():getMyEnemydata(0, i);
			if heroInfo ~= nil then
				m_myFight = m_myFight + yxdt_fight_fight_createActorInScene(heroInfo,i,0);
			end
		end
	end

	if m_currentBattleData ~= nil then
		local count = GameMachine():getOtherEmBattleDataSize();
		for loop = 0,count - 1 do
			local enemyInfoBatch = GameMachine():getOtherEmBattleData(loop);
			if enemyInfoBatch ~= nil then
				local enemySize = GameMachine():getOtherEnemyDataSize(loop);
				for i = 0, enemySize - 1 do
					local enemyInfo = GameMachine():getOtherEnemyData(loop, i);
					if enemyInfo ~= nil then
						local enemyId = enemyInfo.templateId;
						if enemyId ~= nil and enemyId > 0 then
							local dataInfo = MonsterTable():getItemById(enemyId);
							if dataInfo ~= nil then
								m_enemyFight = m_enemyFight + dataInfo.phyAct * (1 + 0.01 * (dataInfo.phyIgnore + dataInfo.hit + dataInfo.cri + dataInfo.rebound));
								m_enemyFight = m_enemyFight + dataInfo.maxHp * (1 + 0.01 * (dataInfo.phyDef + dataInfo.magicDef + dataInfo.dodge + dataInfo.tenacity + dataInfo.suckHp));							
							end
						end
					end
				end			
			end
		end

		--女仆
		local servantSize = HeroManager():getHeroBattleServantDataSize();
		local index = 0;
		for index = 0, servantSize - 1 do
			local servantInfo = HeroManager():getHeroBattleSerDataByIndex(index);
			yxdt_fight_createServantActorInScene(servantInfo);
		end

	end
	if m_myFight >= m_enemyFight then
		mIsBreakWin = true;
	else
		mIsBreakWin = false;
	end
end

function yxdt_fight_fight_createActorInScene(heroInfo,index,nextIndex)
	local m_myFight = 0;
	if heroInfo ~= nil then
		local heroId = heroInfo.templateId;
		local hero = GameMachine():createControlSpecialHero(heroId,false);
		if hero ~= nil then
			local windowSize = ConfigManager():getWindowSize();
			local minX = GameMachine():getPositionXmin();
			if index == 0 then
				hero:SetPos(minX + windowSize.width / 8 + windowSize.width / 8,windowSize.height / 2 + 50);--英雄1位置
			elseif index == 1 then
				hero:SetPos(minX + windowSize.width / 8 + windowSize.width / 8,windowSize.height / 2 - 50);--英雄2位置
			elseif index == 2 then
				hero:SetPos(minX + windowSize.width / 8,windowSize.height / 2 + 100);--英雄3位置
			elseif index == 3 then
				hero:SetPos(minX + windowSize.width / 8,windowSize.height / 2 - 100);--英雄4位置
			else
				hero:SetPos(minX,windowSize.height / 2);
			end
			hero:setBornHp(-1);
			local addMp = 0;
			local addPower = _G.GameMachine():getCurBattleData().addPower;
			if addPower > 0 then
				addMp = addMp + addPower;
			end 

			if heroInfo.mp > 0 then
				addMp = addMp + heroInfo.mp;
			end
			if addMp > 0 then
				hero:setBornMp(addMp);
			else
				hero:setBornMp(-1);
			end
			hero:setAutoFight(false);
			if index >= Battle_Setting.backup_person_online_count then
				hero:setBackupPerson(true);
			else
				hero:setBackupPerson(false);
			end

			local fightData = hero:getFightData(true):getFightDataFinally();	
			if fightData ~= nil then
				m_myFight = m_myFight + fightData.phyAttack * (1 + 0.01 * (fightData.phyIgnore + fightData.hit + fightData.critRate + fightData.rebound));
				m_myFight = m_myFight + fightData.hpMax * (1 + 0.01 * (fightData.phyArmor + fightData.magicArmor + fightData.dodgeRate + fightData.tenacity + fightData.suckHp));
			end
			
		    --设置纯晶技能和图标
			hero:setCrystalSkills(heroInfo.crystalSkill)
			hero:setDressCrystalItemIdStr(heroInfo.crystalItemId)
			
			hero:setHeroControlType(HERO_DEFAULT);

			local heroData = _G.HeroTable():getItemById(heroId);
			local isColorHero = heroData.isColor
			if isColorHero ~= nil then
				if isColorHero == 0 then
					hero:createBloodBg(false);
				else
					hero:createBloodBg(true);
				end
			end
			
			local heroData = _G.HeroTable():getItemById(heroId);
			local isColorHero = heroData.isColor
			if isColorHero ~= nil then
				if isColorHero == 0 then
					hero:createBloodBg(false);
				else
					hero:createBloodBg(true);
				end
			end

			local heroData = _G.HeroTable():getItemById(heroId);
			local isColorHero = heroData.isColor
			if isColorHero ~= nil then
				if isColorHero == 0 then
					hero:createBloodBg(false);
				else
					hero:createBloodBg(true);
				end
			end
			
			_G.GameMachine():addControlHero(hero);
		end
	end
	return m_myFight;
end

--加载女仆英雄
function yxdt_fight_createServantActorInScene(servantInfo)
	-- body
	if servantInfo ~= nil then
		local hero = GameMachine():createControlServantHero(servantInfo);
		if hero ~= nil then
			local windowSize = ConfigManager():getWindowSize();
			hero:SetPos(windowSize.width / 2, windowSize.height / 2);
			hero:setBackupPerson(false);
			hero:setHeroControlType(HERO_CANOTCONTROL);
			hero:setAutoFight(true);
			hero:setServantPerson(true); --女仆标记
			GameMachine():addControlHero(hero);
		end
	end
end

function yxdt_fight_update(delta)

end

function yxdt_fight_preLoad(json)--解析下发数据
	local playerInfo = cjson.decode(json);
	if playerInfo == nil then
		return;
	end

	_G.print("yxdt json : ", json);

	local actorsInfo = playerInfo["myActors"];
	HeroManager():addHeroBattleData(300,0.01);
	for loop_1 = 1,#actorsInfo do
		local info = actorsInfo[loop_1];
		if info ~= nil then
			local data = HeroManager():getBasicFightData();
			data.maxHp = tonumber(""..info["maxHp"]);
			data.phyAct = tonumber(""..info["attack"]);
			data.phyDef = tonumber(""..info["phyarmor"]);
			data.magicDef = tonumber(""..info["magarmor"]);
			data.phyIgnore = tonumber(""..info["phyignore"]);
			data.magicIgnore = tonumber(""..info["magignore"]);
			data.cri = tonumber(""..info["critrate"]);
			data.dodge = tonumber(""..info["dodrate"]);
			data.moveSpeed = tonumber(""..info["movespeed"]);
			data.attackSpeed = tonumber(""..info["attackspeed"]);
			data.mpRecover = tonumber(""..info["mprec"]);
			data.suckHp = tonumber(""..info["suckhp"]);
			data.lv = tonumber(""..info["lv"]);
			data.tenacity = tonumber(""..info["tenacity"]);
			data.hit = tonumber(""..info["hit"]);
			data.rebound = tonumber(""..info["rebound"]);
			data.rebirthLv = tonumber(""..info["rebirthLv"]);
			data.useSubSpineId = tonumber(""..info["skinId"]);
			data.hp = -1;
			data.power = tonumber(""..info["mp"]);
			data.hpRecover = 0;
			data.magicAct = 0;
			local roleId = tonumber(""..info["tpId"]);
			local skills = SkillTable():searchHeroSkills(roleId,tonumber(""..info["strength"]));
			data.star = tonumber(""..info["star"]);  --@jt
			
			data.crystalSkill = info["crystalSkill"]
			data.crystalItemId = info["crystalItemId"]
			
			if loop_1 == 1 then
				HeroManager():addHero(0,roleId,roleId,100,100,skills,false,false,false,true);
			elseif loop_1 == 2 then
				HeroManager():addHero(0,roleId,roleId,100,100,skills,false,false,false,true);
			elseif loop_1 == 3 then
				HeroManager():addHero(0,roleId,roleId,100,100,skills,false,false,false,true);
			elseif loop_1 == 4 then
				HeroManager():addHero(0,roleId,roleId,100,100,skills,false,false,false,true);							
			elseif loop_1 == 5 then
				HeroManager():addHero(0,roleId,roleId,100,100,skills,true,false,false,true);
			else
				_G.print("templateId : "..roleId);
				_G.ScriptManager():assert_L2C("load hero data error!!! fuck!!! hero num > 5", "");
			end

		end
	end

	--女仆数据 16-08-11
	local myServantsData = playerInfo["myServants"];
	if myServantsData ~= nil then
		for index1 = 1, #myServantsData do
			local data = myServantsData[index1];
			if data ~= nil then
				local strSkills = "";
				local skillsData = data["skills"];	--技能列表
				for index2 = 1, #skillsData do
					local skillid = skillsData[index2];
					if skillid ~= nil then
						strSkills = strSkills..skillid..",";
					end
				end

				local shareId = _G.Battle_Setting.servant_hero_templateid; --英雄模板id（写死一个相同的）
				local id = tonumber(""..data["id"]);
				local lv = tonumber(""..data["lv"]);
				local maxHp = tonumber(""..data["maxHp"]);	--生命值
				local attack = tonumber(""..data["attack"]);	--攻击力

				_G.print("servantInfo skills: "..strSkills);

				local servantInfo = HeroManager():createHeroBattleServantData(shareId, maxHp, attack, strSkills);
				servantInfo.shareId = shareId; --英雄模板id（写死一个相同的）
				servantInfo.id = id;
				servantInfo.lv = lv;
				servantInfo.maxHp = maxHp;	--生命值
				servantInfo.attack = attack;	--攻击力
				servantInfo.hpQual = tonumber(""..data["HP"]);		--生命资质
				servantInfo.attQual = tonumber(""..data["ATT"]);		--攻击资质
				servantInfo.growQual = tonumber(""..data["GROW"]);		--成长资质

				--出场特效
				local item = _G.ServantTable():getItemById(id);
				if item ~= nil then
					servantInfo.effectId = item.effId;
					servantInfo.fightIcon = item.icon2;
					servantInfo.cdTime = item.cdTime;
				else
					servantInfo.effectId = 40108;
					servantInfo.fightIcon = 6133;
					servantInfo.cdTime = 3;
				end

			end
		end
	end
end

function yxdt_fight_sendResult(id)--发送战斗结果
	local count = _G.GameMachine():getDeadHeroCount();
	local timeOut = 0;---1超时0未超时
	if ScriptManager():isTimeOver_L2C() then
		timeOut = -1;
	end
	local json = "";
	if ScriptManager():getIsBreakFight() then--若是跳过战斗
		if mIsBreakWin then
			json = json.."{\"deads\":0"..",\"timeOut\":0".."}";
		else
			json = json.."{\"deads\":5"..",\"timeOut\":0".."}";
		end
	else
		json = json.."{\"deads\":"..count..",\"timeOut\":"..timeOut.."}";
	end

	CPacketManager:sendC2SFightResult(tonumber(id),json);

	_G.SuperTools():showDamper_Net(true);	--显示loading
	-- eventSys:pushEvent("GE_LOADING_OPEN"); -- 显示loading
	-- eventSys:pushEvent("GE_FIGHT_DAMGE_INFO_UPDATE");
end