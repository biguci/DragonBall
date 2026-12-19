--================== 公式相关 begin ==================

--攻击过程中mp回复值 20:攻击回复值 40:击杀回复值
function battle_getAttackMpValue_C2L()
	return 20, 40;
end

--攻击过程中暴击系数
function battle_getAttackCritRatio_C2L()
	return 2;
end

--英雄成长相关的公式计算
function battle_formula_grow_attribute_C2L(heroPro, fightData, fType, partnerPer, rebirthPer)
	local result = 0;
	--2016-07-11 
	--（人物）攻击/生命= 2^（星级-3）*基础攻击/生命*（1+（等级-1）*10%+（10%*阶数^2+90%*阶数）*突破倍数）*（1+羁绊%+小伙伴%）*（1+转生%）
	--07-27（人物）攻击 / 生命 = 2 ^ （星级 - 3）*基础攻击 / 生命*（1 + （等级 - 1） * 10 % +（（10%*阶数 ^ 2 + 90 % *阶数）*突破倍数 + 130 * min（1，max（0，阶数 - 20））*min（0，6 - 星级））*（1 + 羁绊%+小伙伴%+公会光环）*（1 + 转生%）
	--其中：突破倍数 = max（1, 阶数 - 20） * 2 ^ max（0, 星级 - 5)
	local strengthenLv = heroPro:getStrengthenLv();
	local star = heroPro:getStar();
	local lv = heroPro:getLevel();
	local breakValue = math.max(1, math.min(1, strengthenLv-20) * math.pow(2, math.max(0, star-5)));
	local newParam = 130 * math.min(1, math.max(0, strengthenLv - 20)) * math.min(0, 6 - star);
	if fType==6 then
		result = math.pow(2,(star-3)) * fightData.hpMax*(1+(lv-1)*0.1 + (0.1*math.pow(strengthenLv,2)+0.9*strengthenLv) * breakValue + newParam) * (1+partnerPer*0.01) * (1+rebirthPer*0.01);
	elseif fType==7 then
		result = math.pow(2,(star-3)) * fightData.phyAttack*(1+(lv-1)*0.1 + (0.1*math.pow(strengthenLv,2)+0.9*strengthenLv) * breakValue + newParam) * (1+partnerPer*0.01) * (1+rebirthPer*0.01);
	end

	--女仆数据加成
	local size = _G.TeamManager():getServantSize();
	for index=0, size-1 do
		local servantData = _G.TeamManager():getServantByIndex(index);
		if servantData ~= nil then
			-- local hpQual = servantData.hp;
			-- local attackQual = servantData.attack;
			-- local growQual = servantData.grow;
			-- local lv = servantData.lv;
			local maxHp = servantData.hpValue;
			local attack = servantData.attackValue;
			--_G.print("servant 1 index == "..index..", hp: "..maxHp..", attack: "..attack);
			--local grow = servantData.growValue;
			--attack, maxHp, grow = _G.servant_calculateValue(servantData.id, lv, attackQual, hpQual, growQual);
			--_G.print("servant 2 index == "..index..", hp: "..maxHp..", attack: "..attack);
			if fType == 6 then
				result = result + maxHp;
			elseif fType == 7 then
				result = result + attack;
			end
		end
	end

	return result;
end

--战斗相关的公式计算 技能类型 攻击者数据 受击者数据 公式类型
function battle_formula_pk_C2L(pkMsg, fType)
	local attFightData = pkMsg:getAttackFightData();
	local aimFightData = pkMsg:getAimFightData();
	
	local result = 0;
	if fType==1 then
		local aDodge = attFightData.dodgeRate;
		local aHit = attFightData.hit;
		local bDodge = aimFightData.dodgeRate;
		local bHit = aimFightData.hit;
		
		if aHit>=bDodge then
			--当A的命中>B的闪避时，A打B必定命中
			result = 101; 
		else
			--A的命中值=min（90%,1 -（B的闪避-A的命中）/（100+B的闪避-A的命中））
			result = (bDodge - aHit)/(100 + bDodge - aHit);
			result = 1 - result;
			result = (result<0.1 and 0.1) or result;
			result = result * 100;
		end
	elseif fType==2 then
		local aCrit = attFightData.critRate;
		local aTenacity = attFightData.tenacity;
		local bCrit = aimFightData.critRate;
		local bTenacity = aimFightData.tenacity;
		if bTenacity>=aCrit then
			--当B的韧性>A的暴击时，A打B必不暴击
			result = 0; 
		else
			--A的暴击率=（A的暴击-B的韧性）/（100+A的暴击-B的韧性）
			result = (aCrit - bTenacity)/(100 + aCrit - bTenacity);
			result = result * 100;
		end

		--_G.print("aTenacity:"..aTenacity..", bTenacity:"..bTenacity..", aCrit:"..aCrit..", bCrit:"..bCrit);
		--_G.print("result:"..result);
	elseif fType==3 then
		local mAimArmor		= pkMsg:getAimArmorBySkillType(); --参与计算的受击者的防御值
		local mAttackIgnore	= pkMsg:getAttackIgnoreBySkillType(); --参与计算的攻击者的穿透值
		local mAttack		= pkMsg:getAttackBySkillType(); --参与计算的攻击者的攻击力
		
		local aimArmorSuck = 0;--B的护甲吸收
		if mAttackIgnore>mAimArmor then
			aimArmorSuck = mAimArmor - mAttackIgnore;
			aimArmorSuck = aimArmorSuck * 0.01;
		else
			aimArmorSuck = (mAimArmor - mAttackIgnore) / (100 + mAimArmor - mAttackIgnore);
		end
		
		--伤害=A的攻击*（1-B的护甲吸收）*技能倍数*（1+A伤害加深）*（1-B的免伤）
		result = mAttack * (1 - aimArmorSuck) * (1 + 0) * (1 - 0);

		--myPrint("result : "..result..", mAimArmor:"..mAimArmor..", mAttack:"..mAttack..", mAttackIgnore:"..mAttackIgnore..", aimArmorSuck:"..aimArmorSuck);
		
	elseif fType==4 then		
		--吸血=吸血%*攻击者造成最高伤害
		local dmgValue = pkMsg:getDmgValueBySkillType();
		local isCrit = pkMsg:getIsCrit();
		if isCrit==true then
			dmgValue = dmgValue * battle_getAttackCritRatio_C2L();
		end
		local suckHp = attFightData.suckHp;
		result = dmgValue * suckHp * 0.01;--吸血量
		
	elseif fType==5 then
		--治疗量=面板攻击*0.9
		local mAttack = pkMsg:getAttackBySkillType(); --参与计算的攻击者的攻击力
		result = mAttack * 0.9;
	elseif fType==6 then
		--状态技能概率:	1 - （B的角色等级 - A的技能等级 + A的技能开放等级）*0.025
		local actorLv = aimFightData.lv;
		local skillTmp = pkMsg:getSkillTemplate();
		local learnLv = 0;
		local learnColor = skillTmp.learnColor;
		if learnColor == 3 then
			learnLv = 20;
		elseif learnColor == 6 then
			learnLv = 40;
		end
		local skillLv = skillTmp.lv;
		result = (100 * (1 - (actorLv - skillLv + learnLv) * 0.025));
	elseif fType==7 then
		--反弹计算
		local dmgValue = pkMsg:getDmgValueBySkillType();
		local isCrit = pkMsg:getIsCrit();
		if isCrit==true then
			dmgValue = dmgValue * battle_getAttackCritRatio_C2L();
		end
		local rebound = aimFightData.rebound;
		result = dmgValue * rebound * 0.01;--吸血量
	end
	return result;
end

--攻击速度动画播放提升公式： （技能动作时间+公共CD+技能动作时间++公共CD+技能动作时间++公共CD）*1/（1+攻击速度）
function battle_attackFrameSpeed_C2L(atkDuration, cdTime, atkSpeed)
	-- body
	local result = 1;
	result = ((atkDuration + cdTime) * 3) / (1 + atkSpeed);

	--print("atkDuration:"..atkDuration..", cdTime:"..cdTime..", atkSpeed:"..atkSpeed);
	--print("battle_attackFrameSpeed_C2L speed:"..result);
	
	return result;
end

--计算战斗力公式
function battle_formula_fightPower_C2L(fightData, gsFix)
	--原战力值1=（攻击+0.1生命值）*（1+0.005物理护甲值+0.01物理穿透+0.005魔法抗性值+0.01法术穿透+0.01暴击+0.01闪避+0.01韧性+0.01命中）
	--原战力值2=（攻击+0.03生命值）*（1+0.005物理护甲值+0.01物理穿透+0.005魔法抗性值+0.01法术穿透+0.01暴击+0.01闪避+0.01韧性+0.01命中）
	--20160707
	--战力值=（攻击+0.025生命值）*（1+0.0025物理护甲值+0.005物理穿透+0.0025魔法抗性值+0.005法术穿透+0.005暴击+0.005闪避+0.005韧性+0.005命中）
	local power = (fightData.phyAttack + 0.025 * fightData.hpMax) *
		(
		(fightData.phyArmor * 0.0025 + 
		fightData.phyIgnore * 0.005+ 
		fightData.magicArmor * 0.0025 + 
		fightData.magicIgnore * 0.005+ 
		fightData.critRate * 0.005 + 
		fightData.dodgeRate * 0.005+ 
		fightData.tenacity * 0.005+ 
		fightData.hit * 0.005
		)  + 1) * gsFix * 0.01;
	--power = power + 0.5;
	power = math.floor(power);
	_G.print("power:" .. power);
	return power;
end

--世界锦标赛战斗力
function formula_worldmatch_fightPower_C2L(fightData, gsFix,isAddMod)
	--原战力值1=（攻击+0.1生命值）*（1+0.005物理护甲值+0.01物理穿透+0.005魔法抗性值+0.01法术穿透+0.01暴击+0.01闪避+0.01韧性+0.01命中）
	--原战力值2=（攻击+0.03生命值）*（1+0.005物理护甲值+0.01物理穿透+0.005魔法抗性值+0.01法术穿透+0.01暴击+0.01闪避+0.01韧性+0.01命中）
	--20160707
	--战力值=（攻击+0.025生命值）*（1+0.0025物理护甲值+0.005物理穿透+0.0025魔法抗性值+0.005法术穿透+0.005暴击+0.005闪避+0.005韧性+0.005命中）
	local mPhyAttack = fightData.phyAttack
	local mHpMax = fightData.hpMax 
	
	local power = (mPhyAttack + 0.025 * mHpMax) *
		(
		(fightData.phyArmor * 0.0025 + 
		fightData.phyIgnore * 0.005+ 
		fightData.magicArmor * 0.0025 + 
		fightData.magicIgnore * 0.005+ 
		fightData.critRate * 0.005 + 
		fightData.dodgeRate * 0.005+ 
		fightData.tenacity * 0.005+ 
		fightData.hit * 0.005
		)  + 1) * gsFix * 0.01;
	--power = power + 0.5;
	power = math.floor(power);
	fightData.fightPower = power
	--_G.print("power:" .. power);
end
--================== 公式相关 end   ==================

--================== 技能相关 begin   ==================

--使用技能begin
function battle_useSkillBegin_C2L(attActor, skillTask)

end

--使用技能shooting
function battle_useSkillShooting_C2L(attActor, skillTask)
	if attActor:isGroupA() or attActor:isGroupB() then
		local hero = tolua.cast(attActor, "CHero");

		if hero and skillTask then
			local skillTmp = skillTask:getSkillTemplate();
			hero:useMp(skillTmp.id); --清空mp
			--hero:restartCD(skillTmp.id);--重新开始计时cd
			
			if skillTmp.isStop == 1 then --是否不能被打断 蜘蛛侠之正义降临
				hero:setHeroFlag(CHero.HERO_FLAG_SKILL_NO_DAMAGE, true);
				hero:setHeroFlag(CHero.HERO_FLAG_SKILL_NO_MOVE, true);
			end
			if skillTmp.isHideEffect == 1 then-- 蜘蛛侠之正义降临
				--local groupId = skillTask:getEffectGroupId();
				hero:setEffectVisible(false);--隐藏特效
			end
		end
	end
end

--使用技能over
function battle_useSkillEnd_C2L(attActor, skillTask)
	if attActor:isGroupA() or attActor:isGroupB() then
		local hero = tolua.cast(attActor, "CHero");
		
		if hero and skillTask then
			--如果技能任务是被打断结束 清除身上的攻击特效
			if skillTask:isStopped() then
				hero:removeEffectByGroupId(skillTask:getEffectGroupId());
			end
		
			local skillTmp = skillTask:getSkillTemplate();--技能模板

			if skillTask:isShooting() then
				hero:restartCD(skillTmp.id);--重新开始计时cd (技能结束后，cd重新开始计时)
			end

			if skillTask:isShooting() then --如果已经射击
				if skillTmp.isStop == 1 then --是否不能被打断 蜘蛛侠之正义降临
					hero:setHeroFlag(CHero.HERO_FLAG_SKILL_NO_DAMAGE, false);
					hero:setHeroFlag(CHero.HERO_FLAG_SKILL_NO_MOVE, false);
				end
				if skillTmp.isHideEffect == 1 then-- 蜘蛛侠之正义降临
					--local groupId = skillTask:getEffectGroupId();
					hero:setEffectVisible(true);--隐藏特效
				end
			end
			
			local isNeedAim = skillTmp.isAim;--是否需要目标
			if isNeedAim==1 then--不需要目标
				local aimTarget = hero:getAimTarget();--目标对象
				if hero==aimTarget then--不需要目标 而且攻击对象等于目标对象 则设置自己为空
					--_battleMgr:debug_L2C(debug.traceback());
					hero:setAimActor(0);--将目标设为自己
				end
			end

			if hero:getServantPerson() then --女仆英雄 使用技能结束后
				GameMachine():setPlayingServantSkill(false);
				if (hero:isGroupA()) then	--开启倒计时
					zhandoujiemian.servantSkillEnd_deal();
				else
					local servantInfo = _G.GameMachine():getNextAttServantInfo(true);
					if servantInfo ~= nil then
						ScriptManager():setEnemyServantCDTime_L2C(servantInfo.cdTime);
					end
				end
			end
		end
	end
end

-- 使用主动技能begin
function useInitiativeSkillEnd_C2L(attActor)
	--[[	
	_G.print("useInitiativeSkillEnd_C2L begin ");
	
	if attActor:isGroupA() or attActor:isGroupB() then
		
		local id = attActor:getBasicDataId();

		local friendBuffStr = "";
		if attActor:isGroupA()  then
			friendBuffStr = PlayFunctionScript:getHeroFriendSkillLv(id);
		elseif attActor:isGroupA() then
			friendBuffStr = PlayFunctionScript:getEnemyFriendSkillLv(id);
		end
		
		if friendBuffStr == "" then
			return;
		end
		
		this:showLog("friendBuffStr = "..friendBuffStr);
		local index = 1;
		local friendBuffIdTab = {}
		local friendBuffLvTab = {}
		local friendBuffRandomTab = {};
		local tab = split( friendBuffStr,"#");
		for k=1,#tab-1 do 
			if tab[k]+0 > 0 then				
				local friendData = dataMgr:getFriendData(k-1);
				local skillsIdStr = friendData:getFriendSkills();
				local skillsRandom = friendData:getFriendSkillsRandom();				
				--local skillsRandom = "100,100,100,100,100,100,100,100,100,100,"
				local tab2 = split(skillsIdStr,",");
				local tab3 = split(skillsRandom,",");
				local buffId = tab2[tab[k]+0];
				local buffRandom = tab3[tab[k]+0];
				
				--this:showLog( " skillsRandom = "..skillsRandom);
				--this:showLog( " buffRandom = "..skillsRandom);
				--this:showLog( " buffRandom = "..buffRandom);
				friendBuffRandomTab[index] = buffRandom;				
				friendBuffLvTab[index] = tab[1] + 0;
				friendBuffIdTab[index] = buffId; -- 激活的好友BUFF
				this:showLog("BUFF đang kích hoạt = "..friendBuffLvTab[index].."   "..friendBuffIdTab[index] );
				index = index + 1;		
			end
		end
		
		for k=1,#friendBuffIdTab do 
			local buffId = friendBuffIdTab[k];
			local buffLv = friendBuffLvTab[k];
			
			local random1 = math.random(1,100);
			local random2 = friendBuffRandomTab[k];
			this:showLog(" random1 = "..random1.."  "..random2);
			--this:showLog("buffLv = "..buffLv.."   ".. random1.."   "..buffId);
			
			if random1+0 <= random2+0 then -- 根据 等级来决定 随机
				local buffTemplate = CStaticData:getBufferTemplate(buffId);
				local funStr = buffTemplate:getMusic(); --格式为 skillType,buffId,buffId...   第一个为目标类型 后面的为要添加的buffId，全部用逗号分隔
				
				funStr = split(funStr, ",");
				
				local skillType = funStr[1] + 0;
				this:showLog( " skillType = "..skillType);
				--local skillType = 0; -- 1 只针对一个怪物 0 自己所有队伍
				if skillType == 1 then
					local aimTarget = attActor:getAimTarget();--当前目标对象
					if aimTarget then--
						this:showLog("Dùng kỹ năng chủ động, gọi sát thương đối thủ");
						local uId = aimTarget:getUniqueId();
						_battleMgr:addBuff_L2C(uId, 0, uId, buffId);
						--现有机制不能在buff里直接添加其他buff，所以用这种方式添加buff
						for i=2,#funStr do
							local buffId = funStr[i] + 0;
							_battleMgr:addBuff_L2C(uId, 0, uId, buffId);
						end
					end
				elseif skillType == 0 then
					if attActor:isGroupA() then
						
						this:showLog("Đội anh hùng");
						local heroWaveCount = PlayFunctionScript:getHeroWaveCount();
						heroWaveCount = 1;
						local heroCount = PlayFunctionScript:getHeroCount(0);
						for i = 0,heroWaveCount - 1 do		
							for loop=0,heroCount-1 do
								local emId = PlayFunctionScript:getHeroRealId(i,loop);
								local heroId = PlayFunctionScript:getHeroId(i,loop);
								--this:showLog("  "..emId.."  "..heroId);
								local hero = ActorManager:getHeroForFight(emId);
								if hero ~= nil then							
									local uniqueId = hero:getUniqueId();
									--this:showLog("  "..uniqueId);
									local target = _battleMgr:getTargetByUniqueId_L2C(uniqueId);
									if target~=nil then --对象是否存在
										if target:isLiving() then --是否存活
											
											this:showLog("Dùng kỹ năng chủ động, gọi hồi máu bản thân");
										 	local uId = target:getUniqueId();
											_battleMgr:addBuff_L2C(uId, 0, uId, buffId);
											--现有机制不能在buff里直接添加其他buff，所以用这种方式添加buff
											for i=2,#funStr do
												local buffId = funStr[i] + 0;
												_battleMgr:addBuff_L2C(uId, 0, uId, buffId);
											end
										end
									end
								end							
							end
						end
					elseif attActor:isGroupB() then
					
						this:showLog("Đội quái vật");
						local enemyWaveCount = PlayFunctionScript:getEnemyCount();
						enemyWaveCount = 1;
						local enemyCount = PlayFunctionScript:getEnemyCount(0);
						for i = 0,enemyWaveCount - 1 do		
							for loop=0,enemyCount-1 do
								local emId = PlayFunctionScript:getEnemyRealId(i,loop);
								local enemyId = PlayFunctionScript:getEnemyId(i,loop);
								--this:showLog("  "..emId.."  "..enemyId);
								local enemy = ActorManager:getHeroForFight(emId);
								if enemy ~= nil then							
									local uniqueId = enemy:getUniqueId();
									--this:showLog("  "..uniqueId);
									local target = _battleMgr:getTargetByUniqueId_L2C(uniqueId);
									if target~=nil then --对象是否存在
										if target:isLiving() then --是否存活
											
											this:showLog("Dùng kỹ năng chủ động, gọi hồi máu bản thân");
											local uId = target:getUniqueId();
											_battleMgr:addBuff_L2C(uId, 0, uId, buffId);
											--现有机制不能在buff里直接添加其他buff，所以用这种方式添加buff
											for i=2,#funStr do
												local buffId = funStr[i] + 0;
												_battleMgr:addBuff_L2C(uId, 0, uId, buffId);
											end
										end
									end
								end							
							end
						end
					
					end				
				end
				--1 随机（OK）
				--2 所有队伍（OK）
				--3 读服务器好友数据（OK）
				--4 BUFF类型（OK）
				--5 多个BUFF
				--6 自己战斗数据（OK）
			end		
		end	
		
	end
	]]
end

--受伤任务 execute
function battle_damageTask_execute_C2L(damageTask, attActor, aimActor)
	
	local groupType = aimActor:getGroupType();
	if groupType==ITarget.GROUP_A or groupType==ITarget.GROUP_B then
		tolua.cast(aimActor,"CHero");
	else
		
		battle_goods_damage(attActor, aimActor);
		--_battleMgr:debug_L2C(debug.traceback(), "aimActor:dying();--物件被攻击 死亡任务");
		return;
	end
	
	if aimActor:isLifeBody()==false then
		aimActor:hurtHp(attActor:getUniqueId(), damageTask:getSkillId(), 0, damageTask:getInfo());
		damageTask:actionComplete();--如果不需要播放受伤动作,直接结束受伤任务
	else
		if aimActor:isLiving()==true then --检查目标是否还活着			
			local m_attUniqueId = attActor:getUniqueId();
			local m_skillId = damageTask:getSkillId();
			local m_isForceAdd = damageTask:isForceAdd();
			local m_ownerUniqueId = damageTask:getOwnerUniqueId();
			
			local m_damageInfo = damageTask:getInfo();
			local isDodge = m_damageInfo.isDodge;--闪避
			local isCrit = m_damageInfo.isCrit;--暴击

			--飘数字
			if m_damageInfo.value ~= 0 then
				local dType = m_damageInfo.type;
				if dType==CPkMsg.ATTACK_PHY then
					aimActor:hurtHp(m_attUniqueId, m_skillId, m_damageInfo.value, m_damageInfo);--伤血
				elseif dType==CPkMsg.ATTACK_MAG then
					aimActor:hurtHp(m_attUniqueId, m_skillId, m_damageInfo.value, m_damageInfo);--伤魔
				elseif dType==CPkMsg.ATTACK_CURE then
					aimActor:cureHp(m_damageInfo.value);--治疗
				elseif dType==CPkMsg.ATTACK_SUCKHP then
					aimActor:suckHp(m_damageInfo.value);--吸血
				elseif dType==CPkMsg.ATTACK_REBOUND then
					aimActor:hurtHp(m_attUniqueId, m_skillId, m_damageInfo.value, m_damageInfo);--伤魔
				end
			else
				local dType = m_damageInfo.type;
				if dType==CPkMsg.ATTACK_PHY then
					aimActor:hurtHp(m_attUniqueId, m_skillId, -1, m_damageInfo);--伤血
				elseif dType==CPkMsg.ATTACK_MAG then
					aimActor:hurtHp(m_attUniqueId, m_skillId, -1, m_damageInfo);--伤魔
				end
			end
			
			local isAction = true;--是否播放受伤动作
			local isFlash = true;--
			if m_isForceAdd==true then
				isAction = false;--如果受伤任务是强行加入任务队列执行的(在执行技能任务时会强行加入), 不播放受伤动作
			end
			if aimActor:isBufferAction() then
				isAction = false;--如果角色动作是被buffer控制时, 不播放受伤动作
				isFlash = false;
			end
			if m_attUniqueId == m_ownerUniqueId then
				isAction = false; --如果攻击者和受击者是相同时(反伤之类的buffer), 不播放受伤动作
				isFlash = false;
			end
			if damageTask:isHurtAction()==false then
				isAction = false; --如果是增加buffer的技能, 不播放受伤动作
				isFlash = false;
			end
			if isDodge==true then
				isAction = false; --如果闪避, 不播放受伤动作
				isFlash = false;
			end

			if m_damageInfo.type == CPkMsg.ATTACK_PHY or m_damageInfo.type == CPkMsg.ATTACK_MAG then
				if GameMachine():isFriendGroup(attActor, aimActor)==false then
					aimActor:recordDamage(m_attUniqueId); --记录受攻击数据
					
					if attActor:isGroupA() or attActor:isGroupB() then
						tolua.cast(attActor,"CHero");
						local fightData = attActor:getFightData():getFightDataFinally();
						local bType = fightData.type; --类别 0:肉盾 1:输出 2:辅助
						if bType==0 and aimActor:getIsWorldBoss()==false then
							if attActor:isCharm()==false then--1.钢铁侠的大土豪之术,魅惑怪物攻击怪物 2.1.凤凰女的心电感应,魅惑怪物攻击怪物
								--aimActor:clearSkillTask();
								--aimActor:setAimActor(m_attUniqueId);
								
								local aimTarget = aimActor:getAimTarget();--目标对象
								if aimTarget~=attActor then--当前目标不是攻击肉盾 转向肉盾
									aimActor:clearSkillTask();
									aimActor:setAimActor(m_attUniqueId);
								end
							end
						end
					end
				end
			end

			if isAction==true then --是否播放受伤动作
				if Battle_Setting.isDamageBack then
					if aimActor:isAddingSkill()==false then --是否正在加任务
						local moveTask = attActor:getTask(CTask.TYPE_MOVE);--获取行走任务
						local isBackMove = true;
						if moveTask then
							tolua.cast(moveTask,"CMoveTask");
							local moveType = moveTask:getMoveType();
							if moveType==CMoveTask.TYPE_DAMAGE then
								if not moveTask:isOver() then
									moveTask:stop();--中止受击后退移动任务
								end
							else
								isBackMove = false; --如果有其他行走任务 不击退
							end
						end
						
						if isBackMove then
							--击退
							local oldP = aimActor:GetPos();
							local vector = battle_util_vector2D(attActor:GetPos(), oldP);--距离 矢量
							local dis = vector:getLength();
							local backDis = Battle_Setting.damage_back_move_dis;
							local backSpeed = 500;
							local backSpeedDec = 60;
							vector:setLength(backDis);--击退距离
							vector:add(oldP.x, oldP.y);--击退位置
							aimActor:addBackMoveTask(backSpeed, backSpeedDec, vector.x, vector.y);
						end
					end
				end
				
				aimActor:hurtAction();
			end
			if isFlash==true then
				aimActor:showFlashEffect(CActorImage.FLASH_HERO_DAMAGE, 180, 180, 180, 0.3, 1); --flash效果 
			end

			if isAction==false then
				damageTask:actionComplete();--如果不需要播放受伤动作,直接结束受伤任务
			end
		end
	end
end

--任务打断逻辑
function battle_taskIsCanStop_C2L(currTask, newTask)
	local currType = currTask:getType();
	local newType = newTask:getType();
	
	local result = false;
	if currType==CTask.TYPE_SKILL then
		if newType==CTask.TYPE_DAMAGE then
			result = false;--所有的技能都不能被打断
		elseif newType==CTask.TYPE_DIE or newType==CTask.TYPE_REBORN then
			result = true;--技能任务 被 死亡任务 打断
		elseif newType==CTask.TYPE_MOVE then
			result = true;--技能任务 被 行走任务 打断
		end
	elseif currType==CTask.TYPE_DAMAGE then
		if newType==CTask.TYPE_DIE or newType==CTask.TYPE_REBORN then
			result = true;--受伤任务 被 死亡任务 打断
		elseif newType==CTask.TYPE_REBORN then
			result = true;--受伤任务 被 重生任务 打断
		elseif newType==CTask.TYPE_DAMAGE then
			result = true;--受伤任务 被 受伤任务 打断
		elseif newType==CTask.TYPE_MOVE then
			result = true;--受伤任务 不被 行走任务 打断
			--currTask:setNextTask(newTask);--行走任务 设为 受伤任务 的后续任务
		elseif newType==CTask.TYPE_SKILL then
			result = true;--受伤任务 被 技能任务 打断
		elseif newType==CTask.TYPE_DELAY then
			--result = true;--受伤任务 被 延迟任务 打断
			--_battleMgr:assert_L2C(debug.traceback(), "CTask.TYPE_DELAY");
		end
	elseif currType==CTask.TYPE_DIE or newType==CTask.TYPE_REBORN then
		result = false; --死亡任务不可打断
	elseif currType==CTask.TYPE_ENTER_RECT then
		result = false;--进入战区任务不可打断
	elseif currType==CTask.TYPE_MOVE then
		if newType==CTask.TYPE_DIE or newType==CTask.TYPE_REBORN then
			result = true;--行走任务 被 死亡任务 打断
		elseif newType==CTask.TYPE_MOVE then
			result = true;--行走任务 被 行走任务 打断
		end
	elseif currType==CTask.TYPE_DELAY then
		if newType==CTask.TYPE_DELAY then
			result = false;
			currTask:setNextTask(newTask);
		end
	else
		result = false;--其他任务默认不可打断
	end
	
	return result;
end
--================== 技能相关 end   ==================


--################### 行为逻辑 begin ###################

--Hero行为逻辑
function battle_updateHero_C2L(hero, delta)
	if hero:isGroupA() then
		if hero:getServantPerson() == false then
			battle_updateControlHero(hero, delta);
		else
			battle_update_hero_servantSkill(hero, delta);
		end
	elseif hero:isGroupB() then
		if hero:getServantPerson() == false then
			battle_updateEnemyHero(hero, delta);
		else
			battle_update_hero_servantSkill(hero, delta);
		end
	end
end

--女仆英雄逻辑
function battle_update_hero_servantSkill(hero, delta)
	-- body
	if GameMachine():getUpdateRoleFight() == false then
		return;
	end

	local servantInfo = hero:getBattleServantInfo();
	if servantInfo ~= nil and hero:hasTask(CTask.TYPE_SKILL)==false then
		local nextSkill = hero:getNextSkill();
		local aiData = hero:getAiData();--ai数据
		if aiData then
			if nextSkill ~= -1 then --播放女仆技能			
				battle_searchAimActor(hero, aiData);--搜索目标
				--battle_selectSkill(hero, aiData);--选择技能
				local skillTmp = SkillTable():getItemById(nextSkill);--技能模板
				if skillTmp then
					local isNeedAim = skillTmp.isAim;--是否需要目标
					if isNeedAim==1 then--不需要目标
						local uniqueId = attActor:getUniqueId();
						attActor:setAimActor(uniqueId);--将目标设为自己
					end
				end

				local aimTarget = hero:getAimTarget();--目标对象
				if aimTarget then
					hero:useSkill(nextSkill);
					if hero:isGroupA() then --只有我方播放入场特效
						GameMachine():playServantSkillEff(servantInfo);
					end
				end
			else
				local autoSkill = aiData.isSkill;--(0:手动 1:自动释放主动技能)
				if autoSkill == 1 and GameMachine():getPlayingServantSkill()==false then --自动释放技能
					local isEnemy = hero:isGroupB();
					local cdTime = 0;
					if isEnemy == false then
						 cdTime = ScriptManager():getServantCDTime_L2C();
					else
						cdTime = ScriptManager():getEnemyServantCDTime_L2C();
					end
					if cdTime > 0 then --有cd存在
						return;
					end

					local nextInfo = GameMachine():getNextAttServantInfo(hero:isGroupB());
					if servantInfo.id == nextInfo.id then
						GameMachine():addServantSkill(servantInfo.id, hero:isGroupB()); --添加要播放的女仆技能
					end
				end				
			end
		end
	end
end

function battle_update_enemy_sevantSkill(hero, delta)
	-- body

end

--controlHero行为逻辑
function battle_updateControlHero(hero, delta)
	--更新英雄UI状态
	tolua.cast(hero,"CHero");
	zhandoujiemian.battle_updateUIHeroStatus(hero, delta);	--更新主界面英雄头像ui状态
	if GameMachine():getUpdateRoleFight() == true then
		if hero:isReady() then
			--是否在战斗区域。战斗中可能会被推到边缘，导致卡住不动
			if hero:isBattlefield() then
				--攻击行为逻辑
				battle_update_fight(hero);
			else
				if  hero:hasTask(CTask.TYPE_ENTER_RECT)==false then--判断是否有进入行走区域任务
					hero:addEnterRectSkill();--增加进入战场任务
				end
			end
		end
	end
	if hero:isBackupPerson()==false then
	 	hero:SetVisible(true);
	 	--自动战斗时 血量小于一定值 自动切换后备人员
	 	if hero:isAutoFight()==true and GameMachine():hasBackupPerson() then
	 		if hero:getHpProgress() < Battle_Setting.backup_person_auto_hp and _G.ScriptManager():getBackupCDTime_L2C() <= 0 then --自动切换加上冷却时间判断
				local backupHeroData = zhandoujiemian.battle_getBackupPerson_data();
				if backupHeroData then
					local target = _G.ScriptManager():getTargetByUniqueId_L2C(backupHeroData.actorId);
					if target then
						if target:getHpProgress() >= Battle_Setting.backup_person_auto_hp then --如果后备人员的血量大于 一定值 才自动切换
							zhandoujiemian.battle_switch_backup_auto(hero:getUniqueId());
						end
					end
				end
	 		end
	 	end
	else
		--隐藏后备人员
		hero:SetVisible(false);
	end
end

--enemyHero行为逻辑
function battle_updateEnemyHero(hero, delta)
	if GameMachine():getUpdateRoleFight() == true then
		tolua.cast(hero,"CHero");
		
		if hero:isReady() then
			--是否进入战斗区域
			if hero:isBattlefield() then
				--攻击行为逻辑
				battle_update_fight(hero);
			else
				if  hero:hasTask(CTask.TYPE_ENTER_RECT)==false then--判断是否有进入行走区域任务
					hero:addEnterRectSkill();--增加进入战场任务
				end
			end
		end
		local fightData = hero:getFightData();
		local finallyData = fightData:getFightDataFinally();
		if finallyData.isBoss==true then
			zhandoujiemian.battle_updateUIBossStatus(hero, finallyData);
		end
	end
end

--攻击行为逻辑
function battle_update_fight(attActor)
--判断是否能攻击
	if attActor:isCanAttack() then
		local aiData = attActor:getAiData();--ai数据
		if aiData then
			--battle_checkSkillTask(attActor, aiData);--检查技能任务
			battle_searchAimActor(attActor, aiData);--搜索目标
			if attActor:hasTask(CTask.TYPE_SKILL)==false then--如果没有技能任务
				battle_selectSkill(attActor, aiData);--选择技能

				local aimTarget = attActor:getAimTarget();--目标对象
				if aimTarget==attActor or (aimTarget and aimTarget:isCanDamaged()) then-- 如果目标是自己 或者  自己可以攻击
					local skillId = attActor:getNextSkill();--技能id
					if attActor:isCDOk(skillId)==true then--检查技能cd时间
						
						local moveTask = attActor:getTask(CTask.TYPE_MOVE);--获取行走任务
						tolua.cast(moveTask,"CMoveTask");
						local vector = battle_util_vector2D(attActor:GetPos(), aimTarget:GetPos());--距离 矢量
						local dis = math.ceil(vector:getLength());--距离取整
						local chaserRange = aiData.chaserRange;--追击距离
						if dis>chaserRange then--如果两人距离 大于 追击距离
							if  moveTask==nil then--如果没有移动任务
								attActor:addMoveTask(aimTarget:getUniqueId());--添加行走任务
							end
						else 
							local isSkill = true;--是否使用技能
							if moveTask then
								if moveTask:getAimUniqueId()==aimTarget:getUniqueId() then--判断行走任务是否走向目标对象的
									if not moveTask:isOver() then
										moveTask:stop();--中止行走任务
									end
								else
									isSkill = false;--有行走任务 不要使用技能
								end
							end
							
							
							if attActor:isInitiativeSkill(skillId)==true then
								--一般情况下，如果下一个攻击是大招,就立刻执行下一个攻击
							else
								if attActor:isSkillAction() then --希望在攻击动作期间不播放下一个攻击动作
									isSkill = false; --
								end
							end
							
							if isSkill then
								if attActor:isGroupA() then
									attActor:useSkill(skillId);--使用下一个技能
								elseif attActor:isGroupB() then
									attActor:useSkill(skillId);--使用下一个技能
								end
							end
						end
					end
				end
			else
				--如果是第一次攻击 在没有攻击到目标之前 始终寻找最近的目标
				if attActor:isFisrtAttack()==true then
					local aimUniqueId,selectType = battle_ai_search(attActor, aiData);--ai行为
					if selectType==1 then--选人类型(1:最近的 2:最远的 3:hp最少的 4:攻击人数最少的 5:近程的 6 : 远程的)
						local aimTarget = attActor:getAimTarget();--当前目标对象
						if aimTarget then--
							if aimUniqueId~=aimTarget:getUniqueId() then --目前最近的目标 不是当前正在攻击的目标
								local skillTask = attActor:getTask(CTask.TYPE_SKILL);--获取技能任务
								if not skillTask:isOver() then
									skillTask:stop();--中止行走任务
									attActor:setAimActor(aimUniqueId);--设置目标
								end
							end
						end
					end
				end
			end
		end
	elseif attActor:isRanRun() then --恐惧 漫无目的的随意走动
		if  attActor:hasTask(CTask.TYPE_MOVE)==false then--判断是否有行走任务
			local myP = attActor:GetPos();
			math.randomseed(os.time());
			--math.randomseed(tostring(os.time()):reverse():sub(1, 6)) ;
			local x = myP.x + math.random(-10, 10) ;
			local y = myP.y + math.random(-10, 10) ;
			attActor:addMoveTask(x, y);--添加行走任务
		end
	elseif 	attActor:isLiving()==false then
		if attActor:isReborn() then
			attActor:addRebornTask();--重生任务
		else
			attActor:addDieTask();--死亡任务
		end
	else
		local aiData = attActor:getAiData();
		if aiData then
			local mType = tonumber(""..aiData.selectType);
			if mType == 18 then--随机行走
				if  attActor:hasTask(CTask.TYPE_MOVE)==false then--判断是否有行走任务
					attActor:addMoveTask(ScriptManager():getRand(1280), ScriptManager():getRand(720));--添加行走任务
				end
			elseif mType == 19 then--指定点行走(配表)
				if  attActor:hasTask(CTask.TYPE_MOVE)==false then
					attActor:moveToNextPoint();
				end
			end
		end
	end
end

--选择技能
function battle_selectSkill(attActor, aiData)
	--自动释放技能
	local autoSkill = aiData.isSkill;--(0:手动 1:自动释放主动技能)
	if autoSkill==1 then
		attActor:useInitiativeSkill();--使用主动技能
	end

	local skillId = attActor:getNextSkill();--技能id
	local skillTmp = SkillTable():getItemById(skillId);--技能模板
	if skillTmp then
		local isNeedAim = skillTmp.isAim;--是否需要目标
		if isNeedAim==1 then--不需要目标
			local uniqueId = attActor:getUniqueId();
			attActor:setAimActor(uniqueId);--将目标设为自己
		end
	else
		--myPrint("================= " .. skillId);
	end

	--_G.print("battle_selectSkill uid:"..attActor:getUniqueId().." skillId:"..skillId);
end

--选人逻辑
function battle_searchAimActor(attActor, aiData)
	local isSearch = true;--是否搜索
	
	local aimTarget = attActor:getAimTarget();--目标对象
	if attActor~=aimTarget and aimTarget and aimTarget:isCanDamaged() then--已经有目标了 不要寻找目标
		isSearch = false;
	elseif attActor:hasTask(CTask.TYPE_MOVE) then--行走过程 不要寻找目标
		isSearch = false;
	elseif attActor:isSearchAim()==false then--是否自动搜索下一个目标
		isSearch = false;
	end
	
	if isSearch then
		local aimUniqueId = 0;
		
		if attActor:isCharm() then--1.钢铁侠的大土豪之术,魅惑怪物攻击怪物 2.1.凤凰女的心电感应,魅惑怪物攻击怪物
			local groupType = attActor:getGroupType();--当前英雄分组
			local aimTargets = ScriptManager():getTargetsByCircle_L2C(attActor, BATTLE_NUMBER_MAX, groupType, true);--搜索目标
			local size = aimTargets:size();
			if size>=2 then
				--aimTargets 的顺序就是从近到远的 所以第一个是自己 第二个是离自己最近的人
				local target = aimTargets:at(1);
				aimUniqueId = target:getUniqueId();

				--_G.print("isCharm aimUniqueId:"..aimUniqueId);
			end
			--aimUniqueId = battle_ai_select_dis_min(attActor, aimTargets);--选择最近的英雄
		else
			aimUniqueId = battle_ai_search(attActor, aiData);--ai行为

			--_G.print("battle_ai_search aimUniqueId:"..aimUniqueId);
		end
		--aimUniqueId = 0;
		attActor:setAimActor(aimUniqueId);--设置目标对象id
	end
end

-- ================ AI begin ================
function battle_ai_search(attActor, aiData)
	
	local atkType = aiData.atkType;--0:主动 1:被动
	local look = aiData.look;--视野
	local selectType = aiData.selectType;--选人类型(1:最近的 2:最远的 3:hp最少的 4:攻击人数最少的 5:近程的 6 : 远程的)
	local chaseRange = aiData.chaserRange;--追击距离
	local script = aiData.script;--脚本
	
	local sType = 0;
	local aimUniqueId = 0;
	if atkType==0 then--0:主动 
		local enemyGroup = battle_util_enemy_group(attActor);--敌方英雄类型
		local aimTargets = ScriptManager():getTargetsByCircle_L2C(attActor, look, enemyGroup, true);--搜索目标
		local typeArr = split(selectType, ",");--根据选人逻辑的顺序选人
		for i,v in ipairs(typeArr) do
			sType = tonumber(v);

			--_G.print("enemyGroup:"..enemyGroup..", i:"..i..", sType:"..sType);
			if sType==1 then
				aimUniqueId = battle_ai_select_dis_min(attActor, aimTargets);--选择最近的英雄
			elseif sType==2 then
				aimUniqueId =battle_ai_select_dis_max(attActor, aimTargets);--选择最远的英雄
			elseif sType==3 then
				aimUniqueId =battle_ai_select_hp_min(attActor, aimTargets);--选择hp最少的英雄
			elseif sType==4 then
				aimUniqueId =battle_ai_select_attCount_min(attActor, aimTargets);--选择攻击人数最少的英雄
			elseif sType==5 then
				aimUniqueId =battle_ai_select_attCount_shortRange(attActor, aimTargets);--选择近程的英雄
			elseif sType==6 then
				aimUniqueId =battle_ai_select_attCount_longRange(attActor, aimTargets);--选择远程的英雄
			elseif sType==7 then
				aimUniqueId =battle_ai_select_hp_max(attActor, aimTargets);--选择hp最多的英雄
			elseif sType==8 then
				aimUniqueId =battle_ai_select_mp_min(attActor, aimTargets);--选择mp最少的英雄
			elseif sType==9 then
				aimUniqueId =battle_ai_select_Rand(attActor, aimTargets);--随机选择
			elseif sType==10 then
				aimUniqueId =battle_ai_select_phyArmorMin(attActor, aimTargets);--物理防御最低
			elseif sType==11 then
				aimUniqueId =battle_ai_select_phyAttackMax(attActor, aimTargets);--物理攻击最高
			elseif sType==12 then
				aimUniqueId =battle_ai_select_magicArmorMin(attActor, aimTargets);--法术防御最低
			elseif sType==13 then
				aimUniqueId =battle_ai_select_magicAttackMax(attActor, aimTargets);--法术攻击最高	
			elseif sType==14 then
				aimUniqueId =battle_ai_select_towerAndBase(attActor, aimTargets);--塔和基地	
			elseif sType==15 then
				aimUniqueId =battle_ai_select_T(attActor, aimTargets);--肉盾
			elseif sType==16 then
				aimUniqueId =battle_ai_select_DPS(attActor, aimTargets);--输出
			elseif sType==17 then
				aimUniqueId =battle_ai_select_FZ(attActor, aimTargets);--辅助				
			end
			if aimUniqueId~= 0 then
				break;
			else
				aimUniqueId =battle_ai_select_Rand(attActor, aimTargets);--随机选择一个
			end
		end
		aimTargets:clear();--清除静态数组
		
		if aimUniqueId==0 then--如果主动搜索不到目标 就设置最近一次攻击者id
			aimUniqueId = attActor:getLastAttUniqueId();
		end
	elseif atkType==1 then--1:被动
		aimUniqueId = attActor:getLastAttUniqueId();--最近一次攻击者id
	end
	
	return aimUniqueId, sType;
end

function battle_ai_select_T(attActor, aimTargets)
	local select = {};
	local index = 0;
	local result = nil;
	
	local size = aimTargets:size();
	if size>0 then
		for i=0,size-1 do
			local target = aimTargets:at(i);
			if target then
				if target:getHeroType() == 0 then
					select[index] = target;
					index = index + 1;
				end
			end
		end
	end
	if index > 0 then
		result = select[ScriptManager():getRand(index)];
	end
	if result then
		return result:getUniqueId();
	else
		return 0;
	end
end

function battle_ai_select_DPS(attActor, aimTargets)
	local select = {};
	local index = 0;
	local result = nil;
	
	local size = aimTargets:size();
	if size>0 then
		for i=0,size-1 do
			local target = aimTargets:at(i);
			if target then
				if target:getHeroType() == 1 then
					select[index] = target;
					index = index + 1;
				end
			end
		end
	end
	if index > 0 then
		result = select[ScriptManager():getRand(index)];
	end
	if result then
		return result:getUniqueId();
	else
		return 0;
	end
end

function battle_ai_select_FZ(attActor, aimTargets)
	local select = {};
	local index = 0;
	local result = nil;
	
	local size = aimTargets:size();
	if size>0 then
		for i=0,size-1 do
			local target = aimTargets:at(i);
			if target then
				if target:getHeroType() == 2 then
					select[index] = target;
					index = index + 1;
				end
			end
		end
	end
	if index > 0 then
		result = select[ScriptManager():getRand(index)];
	end
	if result then
		return result:getUniqueId();
	else
		return 0;
	end
end

function battle_ai_select_towerAndBase(attActor, aimTargets)
	local select = {};
	local index = 0;
	local result = nil;
	
	local size = aimTargets:size();
	if size>0 then
		for i=0,size-1 do
			local target = aimTargets:at(i);
			if target then
				if target:getIsTower() then
					select[index] = target;
					index = index + 1;
				end
			end
		end
	end
	if index > 0 then
		result = select[ScriptManager():getRand(index)];
	end
	if result then
		return result:getUniqueId();
	else
		return 0;
	end
end

function battle_ai_select_phyArmorMin(attActor, aimTargets)
	local num = BATTLE_NUMBER_MAX;
	local result = nil;
	
	local size = aimTargets:size();
	if size>0 then
		for i=0,size-1 do
			local target = aimTargets:at(i);
			if target then
				local data = target:getFightData():getFightDataFinally();
				if data then
					if data.phyArmor < num then
						num = data.phyArmor;
						result = target;
					end
				end
			end
		end
	end
	
	if result then
		return result:getUniqueId();
	else
		return 0;
	end
end

function battle_ai_select_phyAttackMax(attActor, aimTargets)
	local num = -1;
	local result = nil;
	
	local size = aimTargets:size();
	if size>0 then
		for i=0,size-1 do
			local target = aimTargets:at(i);
			if target then
				local data = target:getFightData():getFightDataFinally();
				if data then
					if data.phyAttack > num then
						num = data.phyAttack;
						result = target;
					end
				end
			end
		end
	end
	
	if result then
		return result:getUniqueId();
	else
		return 0;
	end
end

function battle_ai_select_magicArmorMin(attActor, aimTargets)
	local num = BATTLE_NUMBER_MAX;
	local result = nil;
	
	local size = aimTargets:size();
	if size>0 then
		for i=0,size-1 do
			local target = aimTargets:at(i);
			if target then
				local data = target:getFightData():getFightDataFinally();
				if data then
					if data.magicArmor < num then
						num = data.magicArmor;
						result = target;
					end
				end
			end
		end
	end
	
	if result then
		return result:getUniqueId();
	else
		return 0;
	end
end

function battle_ai_select_magicAttackMax(attActor, aimTargets)
	local num = -1;
	local result = nil;
	
	local size = aimTargets:size();
	if size>0 then
		for i=0,size-1 do
			local target = aimTargets:at(i);
			if target then
				local data = target:getFightData():getFightDataFinally();
				if data then
					if data.phyAttack > num then
						num = data.phyAttack;
						result = target;
					end
				end
			end
		end
	end
	
	if result then
		return result:getUniqueId();
	else
		return 0;
	end
end
		
function battle_ai_select_dis_min(attActor, aimTargets)--选择最近的英雄
	local attP = attActor:GetPos();
	local lastDis = BATTLE_NUMBER_MAX;
	local result = nil;
	
	local size = aimTargets:size();
	if size>0 then
		for i=0,size-1 do
			local target = aimTargets:at(i);
			local p = target:GetPos();
			local dis = battle_util_dis(attP, p);
			if dis<lastDis then
				lastDis = dis;
				result = target;
			end
		end
	end
	
	if result then
		return result:getUniqueId();
	else
		return 0;
	end
end
function battle_ai_select_dis_max(attActor, aimTargets)--选择最远的英雄
	local attP = attActor:GetPos();
	local lastDis = 0;
	local result = nil;
	
	local size = aimTargets:size();
	if size>0 then
		for i=0,size-1 do
			local target = aimTargets:at(i);
			local p = target:GetPos();
			local dis = battle_util_dis(attP, p);
			if dis>lastDis then
				lastDis = dis;
				result = target;
			end
		end
	end
	
	if result then
		return result:getUniqueId();
	else
		return 0;
	end
end
function battle_ai_select_hp_min(attActor, aimTargets)--选择hp最少的英雄
	local lastHp = BATTLE_NUMBER_MAX;
	local result = nil;
	
	local size = aimTargets:size();
	if size>0 then
		for i=0,size-1 do
			local target = aimTargets:at(i);
			local hp = target:getHp();
			if hp<lastHp then
				lastHp = hp;
				result = target;
			end
		end
	end
	
	if result then
		return result:getUniqueId();
	else
		return 0;
	end
end

function battle_ai_select_Rand(attActor, aimTargets)--随机选择
	local result = nil;
	local size = aimTargets:size();
	if size>0 then
		result = aimTargets:at(ScriptManager():getRand(size));
	end
	if result then
		return result:getUniqueId();
	else
		return 0;
	end
end

function battle_ai_select_mp_min(attActor, aimTargets)--选择mp最少的英雄
	local lastMp = BATTLE_NUMBER_MAX;
	local result = nil;
	
	local size = aimTargets:size();
	if size>0 then
		for i=0,size-1 do
			local target = aimTargets:at(i);
			tolua.cast(target,"CHero");
			local hp = target:getMp();
			if hp<lastMp then
				lastMp = hp;
				result = target;
			end
		end
	end
	
	if result then
		return result:getUniqueId();
	else
		return 0;
	end
end

function battle_ai_select_hp_max(attActor, aimTargets)--选择hp最多的英雄
	local lastHp = 0;
	local result = nil;
	
	local size = aimTargets:size();
	if size>0 then
		for i=0,size-1 do
			local target = aimTargets:at(i);
			local hp = target:getHp();
			if hp>lastHp then
				lastHp = hp;
				result = target;
			end
		end
	end
	
	if result then
		return result:getUniqueId();
	else
		return 0;
	end
end

function battle_ai_select_attCount_min(attActor, aimTargets)--选择攻击人数最少的英雄
	local lastNum = BATTLE_NUMBER_MAX;
	local result = nil;
	
	local size = aimTargets:size();
	if size>0 then
		for i=0,size-1 do
			local target = aimTargets:at(i);
			local num = target:getAttactActorCount();
			if num<lastNum then
				lastNum = num;
				result = target;
			end
		end
	end
	
	if result then
		return result:getUniqueId();
	else
		return 0;
	end
end
function battle_ai_select_attCount_shortRange(attActor, aimTargets)--选择近程的英雄
	local result = nil;
	
	local size = aimTargets:size();
	if size>0 then
		for i=0,size-1 do
			local target = aimTargets:at(i);
			local atkType = target:getAtkType();--0近攻 1远攻
			if atkType==0 then
				result = target;
				break;
			end
		end
	end
	
	if result then
		return result:getUniqueId();
	else
		return 0;
	end
end
function battle_ai_select_attCount_longRange(attActor, aimTargets)--选择远程的英雄
	local result = nil;
	
	local size = aimTargets:size();
	if size>0 then
		for i=0,size-1 do
			local target = aimTargets:at(i);
			local atkType = target:getAtkType();--0近攻 1远攻
			if atkType==1 then
				result = target;
				break;
			end
		end
	end
	
	if result then
		return result:getUniqueId();
	else
		return 0;
	end
end
-- ================ AI end   ================

-- ================ utils begin ================
function battle_util_dis(fromP, toP)
	local x_ = toP.x - fromP.x;
	local y_ = toP.y - fromP.y;
	local vector = Vector2D:new{x=x_, y=y_};--矢量
	local dis = vector:getLength();
	return dis;
end

function battle_util_vector2D(fromP, toP)
	local x_ = toP.x - fromP.x;
	local y_ = toP.y - fromP.y;
	local vector = Vector2D:new{x=x_, y=y_};--矢量
	return vector;
end

function battle_util_enemy_group(attActor)
	local group = attActor:getGroupType();
	if group==ITarget.GROUP_A then
		return ITarget.GROUP_B;
	elseif group==ITarget.GROUP_B then
		return ITarget.GROUP_A;
	end
end

Vector2D = 
{
	x=0,
	y=0,
	zero = function(self)
		self.x = 0;
		self.y = 0;
	end,
	isZero = function(self)
		return self.x==0 and self.y==0;
	end,
	set = function(self, x_, y_)
		self.x = x_;
		self.y = y_;
	end,
	add = function(self, x_, y_)
		self.x = self.x + x_;
		self.y = self.y + y_;
	end,
	setAngle = function(self)
		local len = self:getLength();
		self.x = math.cos(value) * len;
		self.y = math.sin(value) * len;
	end,
	getAngle = function(self)
		return math.atan2(self.y, self.x);
	end,
	setLength = function(self, v)
		local a = self:getAngle();
		self.x = math.cos(a) * v;
		self.y = math.sin(a) * v;
	end,
	getLength = function(self)
		return math.sqrt(self.x * self.x + self.y * self.y);
	end,
	normalize = function(self)
		local len = self:getLength();
		if (len == 0) then
			self.x = 1;
			self.y = 0;
		else
			self.x = self.x / len;
			self.y = self.y / len;
		end
	end,
	reverse = function(self)
		self.x = -self.x;
		self.y = -self.y;
	end,
	toString = function(self)
		return "[" .. "x = " .. self.x .. "   y = " .. self.y .. "]";
	end,

	new = function(self, o)
		local o = o or {};
		setmetatable(o, self);
		self.__index = self;
		return o;
	end
};
-- ================ utils end   ================

--################### 行为逻辑 end ###################