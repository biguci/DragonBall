
--=============== goods begin ===============
--table 拷贝
function battle_util_table_clone(ori_tab)
    if (type(ori_tab) ~= "table") then
        return nil;
    end
    local new_tab = {};
    for i,v in pairs(ori_tab) do
        local vtyp = type(v);
        if (vtyp == "table") then
            new_tab[i] = battle_util_table_clone(v);
        else
            new_tab[i] = v;
        end
    end
    return new_tab;
end

-- 根据拾取类型判断是否能拾取
function battle_scene_scritp_check_pickup(target, pickupType)
	if pickupType==1 then --己方英雄
		if target:isGroupA() then
			return true;
		end
	elseif pickupType==2 then --己方英雄 和 对方boss
		if target:isGroupA() then
			return true;
		end
		if target:isGroupB() then
			local hero = tolua.cast(target,"CHero");
			local fightData = hero:getFightDataFinally();
			if fightData.isBoss()==true then
				return true;
			end
		end
	elseif pickupType==3 then --己方英雄 和 场内所有怪物(不包括boss)
		if target:isGroupA() then
			return true;
		end
		if target:isGroupB() then
			local hero = tolua.cast(target,"CHero");
			local fightData = hero:getFightDataFinally();
			if fightData.isBoss==false then
				return true;
			end
		end
	else
		return true;
	end
	
	return false;
end

--物件:魔瓶
function battle_scene_script_goods_moping(delay, x, y, buffId, duration, pickupType)
	local logicFun = function(data, goodsObj) --逻辑函数
		local target = battle_scene_get_nearest_target(data, goodsObj); --获取最近的目标
		if target~=nil then
			-- 根据拾取类型判断是否能拾取
			if battle_scene_scritp_check_pickup(target, data.pickupType)==true then
				local uId = target:getUniqueId();
				local buffId = data.buffId;
				ScriptManager():addBuff_L2C(uId, 0, uId, buffId);
				goodsObj:dying();
			end
		end
	end
	
	local damageFun = function(data, goodsObj) --受伤函数
		
	end
	
	local dieFun = function(data, goodsObj) --死亡函数
		goodsObj:removeFromStageByFadeout(); --移出场景
		
		--拾取特效
		local myP = goodsObj:GetPos();
		battle_scene_pickup_effect(myP);
	end
	
	local data = battle_util_table_clone(Battle_Setting.goods_moping); --类型
	data.isAim = false; --是否需要攻击
	data.pickupType = pickupType; --拾取类型
	if duration==nil then
		duration = -1;
	end
	battle_scene_script_goods(data, logicFun, damageFun, dieFun, delay, x, y, buffId, duration);
end

--物件:血瓶
function battle_scene_script_goods_xueping(delay, x, y, buffId, duration, pickupType)
	local logicFun = function(data, goodsObj) --逻辑函数
		local target = battle_scene_get_nearest_target(data, goodsObj); --获取最近的目标
		if target~=nil then
			-- 根据拾取类型判断是否能拾取
			if battle_scene_scritp_check_pickup(target, data.pickupType)==true then
				local uId = target:getUniqueId();
				local buffId = data.buffId;
				ScriptManager():addBuff_L2C(uId, 0, uId, buffId);
				goodsObj:dying();
			end
		end
	end
	
	local damageFun = function(data, goodsObj) --受伤函数
		
	end
	
	local dieFun = function(data, goodsObj) --死亡函数
		goodsObj:removeFromStageByFadeout(); --移出场景
		
		--拾取特效
		local myP = goodsObj:GetPos();
		battle_scene_pickup_effect(myP);
	end
	
	local data = battle_util_table_clone(Battle_Setting.goods_xueping); --类型
	data.isAim = false; --是否需要攻击
	data.pickupType = pickupType; --拾取类型
	if duration==nil then
		duration = -1;
	end
	battle_scene_script_goods(data, logicFun, damageFun, dieFun, delay, x, y, buffId, duration);
end

function battle_scene_script_goods_judian(delay, x, y, buffId, duration, pickupType)
	local logicFun = function(data, goodsObj) --逻辑函数
		local target = battle_scene_get_nearest_target(data, goodsObj); --获取最近的目标
		if target~=nil then
			-- 根据拾取类型判断是否能拾取
			if battle_scene_scritp_check_pickup(target, data.pickupType)==true then
				local uId = target:getUniqueId();
				local buffId = data.buffId;
				ScriptManager():addBuff_L2C(uId, 0, uId, buffId);
				goodsObj:dying();
			end
		end
	end
	
	local damageFun = function(data, goodsObj) --受伤函数
		
	end
	
	local dieFun = function(data, goodsObj) --死亡函数
		goodsObj:removeFromStageByFadeout(); --移出场景
	end
	
	local data = battle_util_table_clone(Battle_Setting.goods_judian); --类型
	data.isAim = false; --是否需要攻击
	data.pickupType = pickupType; --拾取类型
	if duration==nil then
		duration = -1;
	end
	battle_scene_script_goods(data, logicFun, damageFun, dieFun, delay, x, y, buffId, duration);
end

--物件:炸药桶
function battle_scene_script_goods_zhayaotong(delay, x, y, buffId, duration)
	local logicFun = function(data, goodsObj, delta) --逻辑函数
		if data.isSlow==true then
			if data.isBomb == true then
				data.slowTimeCal = data.slowTimeCal - delta;
				if data.slowTimeCal<=0 then
					goodsObj:dying(); -- 死亡
					goodsObj:removeFromStage(); --移出场景
					--GameMachine():setTimeScale(1);--还原修改时间缩放比例
				end
			end
		end
	end
	
	local damageFun = function(data, goodsObj) --受伤函数
		goodsObj:disabled(); -- 失效
		goodsObj:ChangeState(ACTION_ACTION1, false);
		goodsObj:addEffect(data.effectId_a, false, true);
	end
	
	local action1Fun = function(data, goodsObj) --动画完成函数
		if data.isSlow==true then
			goodsObj:removeEffect(data.effectId_a); --清除特效a
			goodsObj:fadeOut(); --淡出
			data.isBomb = true; --标志已经炸了
			data.slowTimeCal = data.slowTime; --计时
			GameMachine():setTimeScale(Battle_Setting.battle_slow_motion_time_scale, data.slowTime);--修改时间缩放比例
		else
			goodsObj:removeFromStageByFadeout(); --移出场景
		end
		
		local myP = goodsObj:GetPos();
		local magic = ScriptManager():getMagic_L2C(CActor.LAYER_EFFECT_B);--增加magic播放特效b
		magic:addEffect(data.effectId_b);
		magic:SetPos(myP.x, myP.y);
		
		local aimTargets = ScriptManager():getABTargetsByCircle_L2C(goodsObj, data.radius);--搜索半径内的目标
		local size = aimTargets:size();
		if size>0 then
			for i=0,size-1 do
				local target = aimTargets:at(i);
				local uId = target:getUniqueId();
				local buffId = data.buffId;
				ScriptManager():addBuff_L2C(uId, 0, uId, buffId);--buff
				
				--击退
				local oldP = target:GetPos();
				local vector = battle_util_vector2D(goodsObj:GetPos(), oldP);--距离 矢量
				local dis = vector:getLength();
				local percent = 1- dis/data.radius;
				local backDis = data.backMaxDis * percent;
				vector:setLength(backDis);--击退距离
				vector:add(oldP.x, oldP.y);--击退位置
				target:addBackMoveTask(data.backSpeed, data.backSpeedDec, vector.x, vector.y);
				target:hurtAction();--受伤动作
			end
		end
		aimTargets:clear();--清除静态数组
	end
	
	local dieFun = function(data, goodsObj) --死亡函数
		goodsObj:removeFromStageByFadeout(); --移出场景
	end
	
	local data = battle_util_table_clone(Battle_Setting.goods_zhayaotong); --类型
	data.isAim = true; --是否需要攻击
	data.action1Fun = action1Fun;
	if duration==nil then
		duration = -1;
	end
	battle_scene_script_goods(data, logicFun, damageFun, dieFun, delay, x, y, buffId, duration);
end
--物件:小龙
function battle_scene_script_goods_long(delay, x, y, buffId, duration)
	local logicFun = function(data, goodsObj) --逻辑函数
		
	end
	
	local damageFun = function(data, goodsObj, attActor) --受伤函数
		goodsObj:dying(); -- 死亡
		goodsObj:action1(); -- 转换动作
		
		local groupType = attActor:getGroupType();--当前英雄分组
		local aimTargets = _battleMgr:getTargetsByCircle_L2C(attActor, BATTLE_NUMBER_MAX, groupType, false);--搜索目标
		local size = aimTargets:size();
		if size>0 then
			for i=0,size-1 do
				local target = aimTargets:at(i);
				local uId = target:getUniqueId();
				local buffId = data.buffId;
				ScriptManager():addBuff_L2C(uId, 0, uId, buffId);
			end
		end
		aimTargets:clear();--清除静态数组
	end
	
	local action1Fun = function(data, goodsObj) --动画完成函数
		goodsObj:removeFromStageByFadeout(); --移出场景
	end
	
	local dieFun = function(data, goodsObj) --死亡函数
		goodsObj:removeFromStageByFadeout(); --移出场景
	end
	
	local data = battle_util_table_clone(Battle_Setting.goods_long); --类型
	data.isAim = true; --是否需要攻击
	data.action1Fun = action1Fun;
	if duration==nil then
		duration = -1;
	end
	battle_scene_script_goods(data, logicFun, damageFun, dieFun, delay, x, y, buffId, duration);
end
--物件:圣盾
function battle_scene_script_goods_shengdun(delay, x, y, buffId, duration, pickupType)
	local logicFun = function(data, goodsObj) --逻辑函数
		local target = battle_scene_get_nearest_target(data, goodsObj); --获取最近的目标
		if target~=nil then
			-- 根据拾取类型判断是否能拾取
			if battle_scene_scritp_check_pickup(target, data.pickupType)==true then
				local uId = target:getUniqueId();
				local buffId = data.buffId;
				ScriptManager():addBuff_L2C(uId, 0, uId, buffId);
				goodsObj:dying();
			end
		end
	end
	
	local damageFun = function(data, goodsObj) --受伤函数
		
	end
	
	local dieFun = function(data, goodsObj) --死亡函数
		goodsObj:removeFromStageByFadeout(); --移出场景
		
		--拾取特效
		local myP = goodsObj:GetPos();
		battle_scene_pickup_effect(myP);
	end
	
	local data = battle_util_table_clone(Battle_Setting.goods_shengdun); --类型
	data.isAim = false; --是否需要攻击
	data.pickupType = pickupType; --拾取类型
	if duration==nil then
		duration = -1;
	end
	battle_scene_script_goods(data, logicFun, damageFun, dieFun, delay, x, y, buffId, duration);
end
--物件:圣剑
function battle_scene_script_goods_shengjian(delay, x, y, buffId, duration, pickupType)
	local logicFun = function(data, goodsObj) --逻辑函数
		local target = battle_scene_get_nearest_target(data, goodsObj); --获取最近的目标
		if target~=nil then
			-- 根据拾取类型判断是否能拾取
			if battle_scene_scritp_check_pickup(target, data.pickupType)==true then
				local uId = target:getUniqueId();
				local buffId = data.buffId;
				ScriptManager():addBuff_L2C(uId, 0, uId, buffId);
				goodsObj:dying();
			end
		end
	end
	
	local damageFun = function(data, goodsObj) --受伤函数
		
	end
	
	local dieFun = function(data, goodsObj) --死亡函数
		goodsObj:removeFromStageByFadeout(); --移出场景
		
		--拾取特效
		local myP = goodsObj:GetPos();
		battle_scene_pickup_effect(myP);
	end
	
	local data = battle_util_table_clone(Battle_Setting.goods_shengjian); --类型
	data.isAim = false; --是否需要攻击
	data.pickupType = pickupType; --拾取类型
	if duration==nil then
		duration = -1;
	end
	battle_scene_script_goods(data, logicFun, damageFun, dieFun, delay, x, y, buffId, duration);
end
--物件:捕兽夹
function battle_scene_script_goods_bushoujia(delay, x, y, buffId, duration)
	local logicFun = function(data, goodsObj, delta) --逻辑函数
		if data.isCatch== false then -- 是否捕捉住
			if data.isEffectTimes>=1 then --剩余有效次数
				if data.cdTimeCal>0 then
					data.cdTimeCal = data.cdTimeCal - delta; --cd计时
				else
					local target = battle_scene_get_nearest_target(data, goodsObj); --获取最近的目标
					if target~=nil then
						
						local uId = target:getUniqueId();
						local buffId = data.buffId;
						
						local hero = tolua.cast(target, "CHero");
						hero:setHeroFlag(CHero.HERO_FLAG_TRAPS, true); --标志被捕捉住
						
						local targetP = target:GetPos();
						--local goodsP = goodsObj:GetPos();
						goodsObj:SetPos(targetP.x, targetP.y-1);
						
						goodsObj:ChangeState(ACTION_ACTION1, false);--捕捉动作
						goodsObj:addEffect(data.catch_effectId); --捕捉特效
						
						data.isCatch = true;--标志已经捕捉住
						data.catchTimeCal = data.catchTime;--开始计时
						data.catchUniqueId = hero:getUniqueId(); --捕捉对象
						
						data.isEffectTimes = data.isEffectTimes-1; --减少生效次数
					end
				end
			end
		else
			--已经捕捉住 计时 
			local isOver = false;
			local uniqueId = data.catchUniqueId;
			local catchObj = ScriptManager():getTargetByUniqueId_L2C(uniqueId);
			if catchObj~=nil then --对象是否存在
				if catchObj:isLiving() then --是否存活
					data.catchTimeCal = data.catchTimeCal - delta;
					if data.catchTimeCal<=0 then --捕捉时间计时
						isOver = true;
					end
				else
					isOver = true;
				end
			else
				isOver = true;
			end
			
			if isOver== true then
				if catchObj~=nil then --对象是否存在
					local hero = tolua.cast(catchObj, "CHero");
					hero:setHeroFlag(CHero.HERO_FLAG_TRAPS, false); --标志被捕捉住
				end
				
				goodsObj:ChangeState(ACTION_ACTION0, false);--切换动作
			
				data.isCatch = false;
				data.catchTimeCal = 0;
				data.catchUniqueId = 0;
				
				data.cdTimeCal = data.cdTime;--cd计时
				
				if data.isEffectTimes<=0 then --剩余有效次数为0 
					goodsObj:removeFromStageByFadeout(); --移出场景
				end
			end
		end
	end
	
	local damageFun = function(data, goodsObj) --受伤函数
		
	end
	
	local action1Fun = function(data, goodsObj) --动画完成函数
		
	end
	
	local dieFun = function(data, goodsObj) --死亡函数
		goodsObj:removeFromStageByFadeout(); --移出场景
	end
	
	local data = battle_util_table_clone(Battle_Setting.goods_bushoujia); --类型
	data.isAim = false; --是否需要攻击
	data.action1Fun = action1Fun; --
	if duration==nil then
		duration = -1;
	end
	battle_scene_script_goods(data, logicFun, damageFun, dieFun, delay, x, y, buffId, duration);
end

-- 获取最近的目标
function battle_scene_get_nearest_target(data, goodsObj)
	local aimTargets = ScriptManager():getABTargetsByCircle_L2C(goodsObj, data.radius);--搜索半径内的目标
	local size = aimTargets:size();
	if size>0 then
		for i=0,size-1 do
			local target = aimTargets:at(i);
			return target;
		end
	end
	aimTargets:clear();--清除静态数组
	return nil;
end
--[[
function battle_scene_goods_logic_radius(data, goodsObj)
	local aimTargets = _battleMgr:getABTargetsByCircle_L2C(goodsObj, data.radius);--搜索半径内的目标
	local size = aimTargets:size();
	if size>0 then
		for i=0,size-1 do
			local target = aimTargets:at(i);
			local uId = target:getUniqueId();
			local buffId = data.buffId;
			ScriptManager():addBuff_L2C(uId, 0, uId, buffId);
			goodsObj:dying();
			
			break;--只取最近的目标 (数组按从近到远排序的)
		end
	end
	aimTargets:clear();--清除静态数组
end
--die
function battle_scene_goods_die(data, goodsObj)
	goodsObj:removeFromStageByFadeout(); --移出场景
end
]]

--通用拾取物件特效
function battle_scene_pickup_effect(myP)
	--local myP = goodsObj:getPosition();
	local magic = ScriptManager():getMagic_L2C(CActor.LAYER_EFFECT_B);--增加magic播放特效b
	magic:addEffect(40159);
	magic:SetPos(myP.x, myP.y+40);
end

--物件
function battle_scene_script_goods(data, logicFun, damageFun, dieFun, delay, x, y, buffId, duration)
	
	local sceneData = Battle_secne_data;
	local dataArr = sceneData.goodsDataArr;
	local nextI =  #dataArr + 1;--下一个索引id
	
	data.goodsId 	= nextI;	--顺序id
	data.logicFun 	= logicFun;	--逻辑函数
	data.damageFun 	= damageFun;--受伤函数
	data.dieFun 	= dieFun;	--死亡函数
	data.isAdd	 	= false;	--是否已经加入场景
	data.isDie	 	= false;	--是否已经死亡
	data.delay 		= delay;	--延迟出现时间
	data.x 			= x;		-- x
	data.y 			= y; 		-- y
	data.buffId		= buffId; 	-- buffId
	data.duration	= duration; -- duration 持续时间
	
	dataArr[nextI] = data;--将死亡角色的数据模板id保存
end

--增加
function battle_goods_add(data)
	local gType = data.gType;
	local x = data.x;
	local y = data.y;
	local buffId = data.buffId;
	local idle_effectId = data.idle_effectId;
	local isAim = data.isAim;
	local goodsId = data.goodsId;
	
	local goods = ScriptManager():getGoodsTarget_L2C(false);
	goods:setSpineImage(gType);
	if gType==Battle_Setting.goods_long.gType then
		goods:ChangeState(ACTION_ACTION0, false);
	else
		goods:ChangeState(ACTION_ACTION0, false);
	end
	goods:SetPos(x, y);
	goods:setProperty(goodsId, gType, isAim);
	goods:addEffect(idle_effectId);
	
	local preMagic = ScriptManager():getPrepareMagic_L2C(goods);
	
	data.isAdd = true;--标记已经加入场景
	data.goodsObj = goods;--保存goods指针对象
end

--逻辑
function battle_goods_logic(data, delta)
	local goodsObj = data.goodsObj;--goods指针对象
	if goodsObj~=nil then --是否存在
		if tolua.isnull(goodsObj)==false then --是否指针删除
			if goodsObj:isReady()==true then --是否已经准备好
				if goodsObj:isLiving()==true then --是否活的
					if goodsObj:getGoodsType()==data.gType and goodsObj:getGId()==data.goodsId then --已经死亡移出场景的goodsObj会被后面生成的物件再次使用 注意 注意 注意 !!!
						if data.duration==-1 or data.duration>0 then
							data.logicFun(data, goodsObj, delta);
							
							--计时
							if data.duration>0 then
								data.duration = data.duration - delta;
								if data.duration<0 then
									goodsObj:dying();
								end
							end
						end
					end
				end
			end
		end
	end
end

--受伤
function battle_goods_damage(attActor, target)
	local sceneData = Battle_secne_data;
	local dataArr = sceneData.goodsDataArr;
	for i,v in ipairs(dataArr) do
		if v~= nil then
			local data = v;
			local goodsObj = data.goodsObj;--goods指针对象
			if goodsObj~=nil then --是否存在
				if tolua.isnull(goodsObj)==false then --是否指针删除
					tolua.cast(target,"CGoodsTarget");
					if target:getGId()==goodsObj:getGId() then
						data.damageFun(data, goodsObj, attActor);
					end
				end
			end
		end
	end
end

--死亡
function battle_goods_die(target)
	local sceneData = Battle_secne_data;
	local dataArr = sceneData.goodsDataArr;
	for i,v in ipairs(dataArr) do
		if v~= nil then
			--myPrint(i .. " = " .. v.gType .. "  " .. v.delay);
			local data = v;
			local goodsObj = data.goodsObj;--goods指针对象
			if goodsObj~=nil then --是否存在
				if tolua.isnull(goodsObj)==false then --是否指针删除
					tolua.cast(target,"CGoodsTarget");
					if target:getGId()==goodsObj:getGId() then
						if data.isDie==false then
							data.isDie = true;
							data.dieFun(data, goodsObj);
						end
					end
				end
			end
		end
	end
end

-- update
function battle_goods_update(delta)
	if (_battleMgr:isBattleStart_L2C() and ActorManager:getUpdateRoleFight()) or (userMgr:getIsNewPlayer() == 1) then
		
		local sceneData = Battle_secne_data;
		local dataArr = sceneData.goodsDataArr;
		local count = #dataArr;
		
		for i,v in ipairs(dataArr) do
			if v~= nil then
				--myPrint(i .. " = " .. v.type .. "  " .. v.delay);
				local data = v;
				if data.isAdd==false then--是否已经加入场景
					data.delay = data.delay - delta;
					if data.delay<0 then
						battle_goods_add(data);
					end
				else
					battle_goods_logic(data, delta);
				end
			end
		end
	end
end

function battle_onGoodsCompleteAction0_C2L(target)

end
function battle_onGoodsCompleteAction1_C2L(target)
	local sceneData = Battle_secne_data;
	local dataArr = sceneData.goodsDataArr;
	for i,v in ipairs(dataArr) do
		if v~= nil then
			local data = v;
			local goodsObj = data.goodsObj;--goods指针对象
			if goodsObj~=nil then --是否存在
				if tolua.isnull(goodsObj)==false then --是否指针删除
					tolua.cast(target,"CGoodsTarget");
					if target == goodsObj then
						if target:getGoodsType()==data.gType and target:getGId()==data.goodsId then --还是goodsObj对象重用问题 !!!
							data.action1Fun(data, goodsObj);
						end
					end
				end
			end
		end
	end
end
function battle_onGoodsCompleteAction2_C2L(target)

end
--=============== goods end   ===============
