--竞技场
function yzwdh_fight_initIt()--设置攻击方英雄位置排布
	local m_currentBattleData = GameMachine():getCurBattleData();
	local heroInfoBatch = GameMachine():getMyEmBattleData(0);
	if heroInfoBatch ~= nil then
		heroInfoBatch.delay = -1;
		heroInfoBatch.isAdd = true;

		local enemySize = GameMachine():getMyEnemydataSize(0);
		for i = 0, enemySize - 1 do
			local heroInfo = GameMachine():getMyEnemydata(0, i);
			if heroInfo ~= nil then
				yzwdh_fight_fight_createActorInScene(heroInfo,i,0);
			end
		end

		--女仆
		local servantSize = HeroManager():getHeroBattleServantDataSize();
		local index = 0;
		for index = 0, servantSize - 1 do
			local servantInfo = HeroManager():getHeroBattleSerDataByIndex(index);
			yzwdh_fight_createServantActorInScene(servantInfo);
		end
	end
end

function yzwdh_fight_fight_createActorInScene(heroInfo,index,nextIndex)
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
			hero:setBornHp(heroInfo.hp);  --出生血量
			local addMp = 0;
			local addPower = GameMachine():getCurBattleData().addPower;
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
			hero:setAutoFight(true);
			if index >= Battle_Setting.backup_person_online_count then
				hero:setBackupPerson(true);
			else
				hero:setBackupPerson(false);
			end
			
			--设置纯晶技能和图标
			hero:setCrystalSkills(heroInfo.crystalSkill)
			hero:setDressCrystalItemIdStr(heroInfo.crystalItemId)
			
			hero:setHeroControlType(HERO_CANOTCONTROL);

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
function yzwdh_fight_createServantActorInScene(servantInfo)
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

function yzwdh_fight_update(delta)

end

function yzwdh_fight_preLoad(json)--解析下发数据
	local playerInfo = cjson.decode(json);
	if playerInfo == nil then
		return;
	end
	
	_G.print("yzwdh_fight_preLoad ###### "..json);
	--_G.UIManager():FireEvent(_G.UE_HIDE, "zhujiemian_wudaohui"); --在这关闭竞技场主界面

	local playerInfoArray = playerInfo["actors"];
	HeroManager():addEnemyBattleData(120,0.01);
	local windowSize = ConfigManager():getWindowSize();
	local minX = GameMachine():getPositionXmin();
	for loop = 1,#playerInfoArray do
		local info = playerInfoArray[loop];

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

		_G.print("heroid:"..roleId..", hero skills:"..skills);

		if loop == 1 then
			HeroManager():addEnemy(0,roleId,roleId,windowSize.width - windowSize.width / 8 * 2 - minX,windowSize.height / 2 - 50,skills,false,false,false);
		elseif loop == 2 then
			HeroManager():addEnemy(0,roleId,roleId,windowSize.width - minX - windowSize.width / 8,windowSize.height / 2 + 50,skills,false,false,false);
		elseif loop == 3 then
			HeroManager():addEnemy(0,roleId,roleId,windowSize.width - minX - windowSize.width / 8,windowSize.height / 2 - 50,skills,false,false,false);
		elseif loop == 4 then
			HeroManager():addEnemy(0,roleId,roleId,windowSize.width - minX - windowSize.width / 8,windowSize.height / 2 - 150,skills,false,false,false);			
		elseif loop == 5 then
			HeroManager():addEnemy(0,roleId,roleId,windowSize.width - minX - windowSize.width / 8,windowSize.height / 2 - 50,skills,true,false,false);
		else
			_G.print("templateId : "..roleId);
			_G.ScriptManager():assert_L2C("load hero data error!!! fuck!!! hero num > 5", "");
		end
	end
	local actorsInfo = playerInfo["myactors"];
	HeroManager():addHeroBattleData(300,0.01);
	for loop_1 = 1,#actorsInfo do
		local info = actorsInfo[loop_1];
		if info ~= nil then
			local data = HeroManager():getBasicFightData();
			data.maxHp = tonumber(""..info["maxHp"]);
			local currentHp = tonumber(""..info["currentHp"]);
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
			data.hp = currentHp;
			data.power = tonumber(""..info["mp"]);
			data.hpRecover = 0;
			data.magicAct = 0;
			local roleId = tonumber(""..info["tpId"]);
			local skills = SkillTable():searchHeroSkills(roleId,tonumber(""..info["strength"]));
			data.star = tonumber(""..info["star"]);  --@jt
			
			data.crystalSkill = info["crystalSkill"]
			data.crystalItemId = info["crystalItemId"]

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

	local targetServantsData = playerInfo["targetServants"];
	if targetServantsData ~= nil then
		for index1 = 1, #targetServantsData do
			local data = targetServantsData[index1];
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

				local servantInfo = HeroManager():createEnemyBattleServantData(shareId, maxHp, attack, strSkills);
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

function yzwdh_fight_sendResult(id)--发送战斗结果
	local res = GameMachine():getIsWin();
	local timeOut = 0;---1超时0未超时
	if _G.ScriptManager():isTimeOver_L2C() then
		timeOut = -1;
	end
	local heroInfo = hero_info()
	_G.print("heroInfo : "..heroInfo)
	local json = "";
	if ScriptManager():getIsBreakFight() then--若是跳过战斗
		json = json.."{\"pkrs\":"..res..",\"timeOut\":"..timeOut..",\"breakfight\":1"..",\"heroInfo\":"..heroInfo.."}";
	else
		json = json.."{\"pkrs\":"..res..",\"timeOut\":"..timeOut..",\"breakfight\":0"..",\"heroInfo\":".."\""..heroInfo.."\"".."}";
	end
	_G.print("json : "..json)
	_G.CPacketManager:sendC2SFightResult(tonumber(id),json);

	_G.SuperTools():showDamper_Net(true);	--显示loading
	--eventSys:pushEvent("GE_LOADING_OPEN"); -- 显示loading
	--eventSys:pushEvent("GE_FIGHT_DAMGE_INFO_UPDATE");
end

function hero_info()
	--info setting
	local teamCount = _G.TeamManager():getMemberNum();
	
	local index = 1;
	local heroWaveCount = 1;
	local heroCount = _G.GameMachine():getMyEnemydataSize(0);
	
	local heroInfo = ""
	for i = 0,heroWaveCount - 1 do		
		for loop=0,heroCount-1 do
			local mHeroData = _G.GameMachine():getMyEnemydata(i, loop);
			local instantId = -1
			if(mHeroData ~= nil) then
			if heroInfo ~= "" then
				heroInfo = heroInfo..";"
			end
			
			for k = 0, teamCount-1 do
				local heroId = _G.TeamManager():getHeroIdByIndex(k);
				local controlHero = _G.HeroManager():getHero(heroId);
				local heroProperty = controlHero:getProperty();
				local heroData = heroProperty:getHeroData();
				emId = heroData.id;
				if emId  == mHeroData.shareId then
					instantId = heroId
				end
			end

			local hero = _G.GameMachine():getHeroByBaseId(mHeroData.templateId)
			_G.print("templateId: "..mHeroData.templateId)
			_G.print("shareId: "..mHeroData.shareId)
			
				if hero ~= nil then
					_G.print("endHp : "..hero:getHp())
					
					local isDead = 0  --0不是死亡 1死亡
					if hero:getHp() <= 0 then
						isDead = 1
					end
					heroInfo = heroInfo..instantId..","..mHeroData.shareId..","..math.ceil(hero:getHp())..","..isDead
				else
					heroInfo = heroInfo..instantId..","..mHeroData.shareId..",".."0"..",".."1"
				end
			end
		end
	end
	return heroInfo
end