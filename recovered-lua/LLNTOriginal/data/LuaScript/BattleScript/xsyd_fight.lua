--新手战斗
function xsyd_fight_initIt()--设置攻击方英雄位置排布

	local heroNum = #Battle_Setting.new_guide_role_id
	_G.print("heroNum:"..heroNum)

	for i=0,heroNum do
		local heroId = Battle_Setting.new_guide_role_id[i];

		_G.print("index:"..i..", heroId:"..heroId)

		local hero = GameMachine():createControlSpecialHero(heroId, false);
		if hero ~= nil then
			if i == 0 then
				hero:SetPos(520,290)
			elseif i == 1 then
				hero:SetPos(335,430)
			elseif i == 2 then
				hero:SetPos(335,160)
			else
				hero:SetPos(150,290)
			end

			hero:setBornHp(-1);
			hero:setBornMp(GameMachine():getCurBattleData().addPower);
			hero:setAutoFight(false);
			hero:setBackupPerson(false);
			hero:setHeroControlType(HERO_CANOTCONTROL);
			hero:setEnableMpProgress(false);
			
			--local skills = skillMgr:searchHeroSkills(heroId, 3);
			--heroMgr:addSkill(heroId, Battle_Setting.new_guide_role_skill[i])
			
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

function xsyd_fight_update(delta)

end

function xsyd_fight_preLoad(json)--解析下发数据
	
end

function xsyd_fight_drop(dropInfo)--掉落模拟

end

function xsyd_fight_sendResult(id)--发送战斗结果
	local count = _G.GameMachine():getDeadHeroCount();
	local timeOut = 0;---1超时0未超时
	if _G.ScriptManager():isTimeOver_L2C() then
		timeOut = -1;
	end
	local json = "{\"deads\":"..count..",\"timeOut\":"..timeOut.."}";
--	_G.CPacketManager:sendC2SFightResult(tonumber(id),json);
	if _G.UserManager():getIsNewPlayer() == 1 then
		_G.MyTimer():registerAgent("delayTime", "xinshouyindao_fight_over", "Tips_xinshouyindao", 0.1, 1);
	end

	--eventSys:pushEvent("GE_LOADING_OPEN"); -- 显示loading
	--eventSys:pushEvent("GE_FIGHT_DAMGE_INFO_UPDATE");
end