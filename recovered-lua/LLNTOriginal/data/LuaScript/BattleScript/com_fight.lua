--关卡战斗
function com_fight_initIt()--设置攻击方英雄位置排布
	local currentBattleData = GameMachine():getCurBattleData();
	local heroInfoBatch = GameMachine():getMyEmBattleData(0);
	if heroInfoBatch ~= nil then
		heroInfoBatch.delay = -1;
		heroInfoBatch.isAdd = true;

		local enemySize = GameMachine():getMyEnemydataSize(0);
		local addmpIndex = currentBattleData.id % enemySize;
		--_G.print("id: "..currentBattleData.id..", enemySize:"..enemySize..", addmpIndex : "..addmpIndex);
		if addmpIndex < 0 or addmpIndex >= enemySize then
			addmpIndex = 0;
		end

		local i = 0;
		for i = 0, enemySize - 1 do
			local heroInfo = GameMachine():getMyEnemydata(0, i);
			if heroInfo ~= nil then
				com_fight_fight_createActorInScene(heroInfo,i,0,addmpIndex);
			end
		end

		--女仆
		local servantSize = HeroManager():getHeroBattleServantDataSize();
		local index = 0;
		for index = 0, servantSize - 1 do
			local servantInfo = HeroManager():getHeroBattleSerDataByIndex(index);
			com_fight_createServantActorInScene(servantInfo);
		end
	end
end

function com_fight_fight_createActorInScene(heroInfo,index,nextIndex,addmpIndex)
	if heroInfo ~= nil then
		local heroId = heroInfo.templateId;
		local hero = GameMachine():createControlSpecialHero(heroId,false);
		if hero ~= nil then
			--local minX = GameMachine():getPositionXmin();
			if index == 0 then
				hero:SetPos(350,350);--英雄1位置
			elseif index == 1 then
				hero:SetPos(350,220);--英雄2位置
			elseif index == 2 then
				hero:SetPos(150,440);--英雄3位置
			elseif index == 3 then
				hero:SetPos(150,150);--英雄4位置
			else
				hero:SetPos(150,150);
			end
			hero:setBornHp(-1);
			
			local addMp = 0;
			if index == addmpIndex then --只加一个英雄。免得一起触发大招
				local addPower = GameMachine():getCurBattleData().addPower;
				if addPower > 0 then
					addMp = addMp + addPower;
				end
			end

			if heroInfo.mp > 0 then
				addMp = addMp + heroInfo.mp;
			end
			if addMp > 0 then
				hero:setBornMp(addMp);
			else
				hero:setBornMp(-1);
			end
			_G.print("heroId:"..heroId..", addMp:"..addMp);

			hero:setAutoFight(false);
			if index >= Battle_Setting.backup_person_online_count then
				hero:setBackupPerson(true);
			else
				hero:setBackupPerson(false);
			end

			local isFriendHelp = heroInfo.isFriendHelp
			if isFriendHelp ~= nil then
				hero:setIsFriendHelp(isFriendHelp)
			end
			
			local friendName = heroInfo.friendName
			if friendName ~= nil then
				hero:setFriendName(friendName)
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
			GameMachine():addControlHero(hero);
		end
	end
end

--加载女仆英雄
function com_fight_createServantActorInScene(servantInfo)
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

function com_fight_update(delta)

end

function com_fight_preLoad(json)--解析下发数据
	local playerInfo = _G.cjson.decode(json);
	if playerInfo == nil then
		return;
	end

	_G.print("com_fight_preLoad json:"..json);

	com_fight_drop(playerInfo);
	local actorsInfo = playerInfo["actors"];
	HeroManager():addHeroBattleData(300,0.01);
	for loop_1 = 1,#actorsInfo do
		_G.print("addhero loop:"..loop_1);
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
			
			local isFriendHelp = info["type"]  --是否是好友助战
			local friendName = info["name"]	--助战好友名
			
			data.isFriendHelp = false
			if isFriendHelp == "0" then
				data.isFriendHelp = false
			elseif isFriendHelp == "1" then
				data.isFriendHelp = true
			end
		
			data.friendName = friendName
			
			data.crystalSkill = info["crystalSkill"]
			data.crystalItemId = info["crystalItemId"]
			
			local roleId = tonumber(""..info["tpId"]);
			local skills = SkillTable():searchHeroSkills(roleId,tonumber(""..info["strength"]));
			data.star = tonumber(""..info["star"]);  --@jt
			_G.print("heroid:"..roleId..", hero skills:"..skills);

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
				local maxHp = tonumber(""..data["maxHp"]);		--生命值
				local attack = tonumber(""..data["attack"]);	--攻击力

				_G.print("servantInfo skills: "..strSkills);

				local servantInfo = HeroManager():createHeroBattleServantData(shareId, maxHp, attack, strSkills);
				servantInfo.shareId = shareId; --英雄模板id（写死一个相同的）
				servantInfo.id = id;
				servantInfo.lv = lv;
				servantInfo.maxHp = maxHp;	--生命值
				servantInfo.attack = attack;	--攻击力
				servantInfo.hpQual = tonumber(""..data["HP"]);		--生命资质
				servantInfo.attQual = tonumber(""..data["ATT"]);	--攻击资质
				servantInfo.growQual = tonumber(""..data["GROW"]);	--成长资质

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

function com_fight_sendResult(id)--发送战斗结果
	local count = _G.GameMachine():getDeadHeroCount();
	local timeOut = 0;---1超时0未超时
	if _G.ScriptManager():isTimeOver_L2C() then
		timeOut = -1;
	end
	local json = "{\"deads\":"..count..",\"timeOut\":"..timeOut.."}";
	_G.CPacketManager:sendC2SFightResult(tonumber(id),json);

	_G.SuperTools():showDamper_Net(true);	--显示loading
	--eventSys:pushEvent("GE_LOADING_OPEN"); -- 显示loading
	--eventSys:pushEvent("GE_FIGHT_DAMGE_INFO_UPDATE");
end