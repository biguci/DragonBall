
BATTLE_NUMBER_MAX = 999999999;--最大数字

Battle_Setting = {};
Battle_Setting.string = "hello world";
Battle_Setting.int = 9;
Battle_Setting.float = 9;
Battle_Setting.bool = true;

Battle_Setting.key_scene = "scene";
Battle_Setting.isBanShu = false;
Battle_Setting.isDamageBack		= true;--是否受击后退

Battle_Setting.actor_clone_alpha = 1.0;	--克隆英雄透明度
Battle_Setting.enemy_boss_scale = 1.5; 	 			--boss 放大比例

Battle_Setting.backup_person_online_count 	= 4; 	--切换后备人员 同时在场战斗英雄人数
Battle_Setting.backup_person_backup_count 	= 1; 	--切换后备人员 后备英雄人数
Battle_Setting.backup_person_fadeout_time 	= 0.8; 	--切换后备人员 消失时间
Battle_Setting.backup_person_fadein_time 	= 0.8;  --切换后备人员 出现时间
Battle_Setting.backup_person_protected_time = 2;	--切换后备人员 保护时间
Battle_Setting.backup_person_flash_cycle 	= 0.3;  --切换后备人员 保护时间
Battle_Setting.backup_person_cd_time 		= 7;  	--切换后备人员 切换cd时间
Battle_Setting.backup_person_hp_recover_cd_time = 2;--切换后备人员 hp恢复cd时间
Battle_Setting.backup_person_auto_hp 		= 8;  	--切换后备人员 自动战斗时 血量小于8%自动切换

Battle_Setting.ui_boss_bar_seq = {"a", "b", "c", "d", "e"}; -- boss血条顺序 abcde=红黄蓝紫绿
Battle_Setting.ui_boss_bar_seq_to_color = {a = "red", b = "yellow", c = "blue", d = "purple", e = "green"}; -- boss血条顺序
Battle_Setting.ui_boss_bar_color_to_id = {red = 5512, yellow = 5515, blue = 5514, purple = 5513, green = 5070}; -- boss血条顺序
Battle_Setting.ui_boss_bar_color_default = {"red", "yellow", "blue", "purple", "green"};

Battle_Setting.touchScale 			= 1.15; --点击检测区域放大比例
Battle_Setting.stand_filter_radius 	= 200; --近程英雄站位计算相关属性
Battle_Setting.crit_shaker_id 		= 10087;--10087; --暴击震动id
Battle_Setting.boss_die_slow_motion_time_duration = 2; --boss开启慢动作持续时间
Battle_Setting.initiative_skill_spine_scale = 1.4; --放大招时放大比例
Battle_Setting.tooltips_boss_effectId = 40078; -- 提示 boss 
Battle_Setting.tooltips_enemys_effectId = 40077; -- 提示 怪物
Battle_Setting.damage_back_move_dis = 35; 			-- 受击后退距离
Battle_Setting.map_rect_padding = "160,100,30,30"; 	-- 战场场景显示行走区域 (上,下,左,右)

Battle_Setting.image_blood_black 	= 1141; --血条 黑底板
Battle_Setting.image_blood_red 	= 1142; --血条 红
Battle_Setting.image_blood_yellow 	= 1143; --血条 黄
Battle_Setting.image_backup_person_cd	= "cd_backup.png"; --切换后备人员 切换cd 图片资源id
Battle_Setting.image_servant_person_ce	= "cd_servant.png";

Battle_Setting.prepare_monsterDirection_spine 	= "monsterDirection";	--怪物预警 方向 spine
Battle_Setting.prepare_monsterBirth_spine 		= "monsterBirth";		--怪物预警 出生点 spine
Battle_Setting.prepare_monsterBirth_effect 		= 798;					--怪物预警 出生点 特效
Battle_Setting.prepare_enemy_warm_time 			= 1.5;					--怪物预警 标志时间
Battle_Setting.prepare_enemy_warm_fadeout_time 	= 0.5;					--怪物预警 标志渐隐时间
Battle_Setting.prepare_effect_to_actor_time 	= 0.5;					--特效出现后到角色出现前时间
Battle_Setting.prepare_actor_fadein_time 		= 0.5;					--角色渐明时间

Battle_Setting.battle_slow_motion_time_duration	= 3;					--慢动作持续时间
Battle_Setting.battle_slow_motion_time_scale 	= 0.2;					--慢动作时间缩放比例
Battle_Setting.battle_win_delay_time 			= 3.8;					--胜利时延迟结束时间
Battle_Setting.battle_failure_delay_time 		= 2.2;					--失败时延迟结束时间

Battle_Setting.pinjie_white_effect 		=  40010; --(mo lai hieu ung rieng) --特效id 白阶
Battle_Setting.pinjie_green_effect 		=  40011; --(mo lai hieu ung rieng) --特效id 绿阶
Battle_Setting.pinjie_blue_effect 		=  40012; --(mo lai hieu ung rieng) --特效id 蓝阶
Battle_Setting.pinjie_purple_effect 	=  40013; --(mo lai hieu ung rieng) --特效id 紫阶
Battle_Setting.pinjie_orangle_effect 	=  40014; --(mo lai hieu ung rieng) --特效id 橙阶

Battle_Setting.frame_speeds_scale = {}; --战斗加速 "1,1.4,1.8"
Battle_Setting.frame_speeds_scale[1] = 1;
Battle_Setting.frame_speeds_scale[2] = 1.4;
Battle_Setting.frame_speeds_scale[3] = 1.8;

Battle_Setting.battle_speed_add_level_2 = 15;
Battle_Setting.battle_speed_add_level_3 = 35;
Battle_Setting.battle_speed_add_vip_2 = 2;
Battle_Setting.battle_speed_add_vip_3 = 4;

-- ====== 后备人员hp恢复值 ======
Battle_Setting.backup_person_hp_recover_map	= 11;
Battle_Setting.isAutoFight = false;
Battle_Setting.addSpeed = 1;
Battle_Setting.dfmg_fight_type = 0;

--战斗类型（自己往后加，请求进入战斗前设置类型，方便结算界面统一处理，关掉结算要返回对应的业务界面）
-- 1关卡、2竞技场、3错位时空、4刀锋迷宫、。。。
Battle_Setting.fightType = 0; 

Battle_Setting.tk_jingjichang_fight_type = 0 --难度类型（数值） 0表示简单，1表示普通，2表示困难;

Battle_Setting.new_guide_role_id = {}
Battle_Setting.new_guide_role_id[0] = 90020 --贝吉塔 
Battle_Setting.new_guide_role_id[1] = 90019	--克林
Battle_Setting.new_guide_role_id[2] = 90018 --悟空
Battle_Setting.new_guide_role_id[3] = 90021 --悟饭

Battle_Setting.cwsk_kill_aim_id = 0;
Battle_Setting.cwsk_kill_aim_num = 20;

Battle_Setting.sys_openlv_herotrain = 35;--修炼开放等级

Battle_Setting.servant_hero_templateid = 90029;	--女仆英雄模板id

-- ====== goods begin ======
Battle_Setting.goods_moping 	= 
{
	gType 			= "goods_moping", 	--类型
	idle_effectId 	= 40067, 			--effectId
	radius			= 100,				--物件自动打开半径
};
Battle_Setting.goods_xueping 	= 
{
	gType 			= "goods_xueping"; 	--类型
	idle_effectId 	= 40067; 			--effectId
	radius			= 100,				--物件自动打开半径
};

Battle_Setting.goods_judian 	= 
{
	gType 			= "battle_qizi"; 	--类型
	idle_effectId 	= 40067; 			--effectId
	radius			= 100,				--物件自动打开半径
};

Battle_Setting.goods_zhayaotong 	= 
{
	gType 			= "goods_zhayaotong"; 	--类型
	idle_effectId	= 0, 				--effectId
	effectId_a 		= 40070, 			--effectId
	effectId_b 		= 40065, 			--effectId
	radius			= 300,				--半径
	backSpeed		= 500,				--击退速度
	backSpeedDec	= 60,				--击退速度 递减
	backMaxDis		= 10,				--击退最大距离
	isBomb			= false;			--是否已经炸了
	slowTime		= 1.0,				--慢动作时间
	slowTimeCal		= 0,				--慢动作时间 计时
	isSlow			= false,			--是否慢动作
};
Battle_Setting.goods_long 	= 
{
	gType 			= "goods_long"; 	--类型
	idle_effectId	= 0, 				--effectId
};
Battle_Setting.goods_shengdun 	= 
{
	gType 			= "goods_shengdun"; 	--类型
	idle_effectId 	= 40067, 			--effectId
	radius			= 100,				--物件自动打开半径
};
Battle_Setting.goods_shengjian 	= 
{
	gType 			= "goods_shengjian"; 	--类型
	idle_effectId 	= 40067, 			--effectId
	radius			= 100,				--物件自动打开半径
};
Battle_Setting.goods_bushoujia 	= 
{
	gType 			= "goods_bushoujia"; 	--类型
	idle_effectId 	= 0, 				--effectId
	catch_effectId 	= 40071, 			--effectId
	radius			= 30,				--物件自动打开半径
	cdTime			= 5,				--捕捉cd时间
	cdTimeCal		= 0,				--捕捉cd时间 计时
	isCatch			= false,			--是否捕捉住
	catchTime		= 5,				--捕捉时间
	catchTimeCal	= 0,				--捕捉时间 计时
	isEffectTimes	= 1,				-- 生效次数
};

Battle_Setting.goods_fadein_time 	= 0.8; --物件淡入时间
Battle_Setting.goods_fadeout_time 	= 0.4; --物件淡出时间
-- ====== goods end   ======


--战斗血条高度
Battle_Setting.ActorBlooldOffSet		= "1074:130;1075:100;1076:130;1077:125;1078:130;"

--好友助战显示  --不显示好友名称 显示固定图标
Battle_Setting.FriendName =
{
	fontSize = 30,
	fontName = "fzcy_En.TTF",
	offsetX = 0,
	offsetY = 40,
	selfFontColor = "FFFF00",
	emenyFontColor = "FF0000",
	showFriendName = false,
	offsetIconX = 0,
	offsetIconY = 40,
	selfIcon = 1043,
	emenyIcon = 1043,
	showFriendIcon	= true,
};

--纯晶显示
Battle_Setting.Crystal =
{
	CrystalScale = 0.18,		--缩放倍数
	CrystalToJobX = 40,		--和职业图标的间隔
	CrystalToJobY = 0,		--和职业图标的间隔
	CrystalToCrystal = 20	--纯晶间的间隔
};

function getCrystalBattleValue(_key)
	local value = Battle_Setting.Crystal[_key];
	return value;
end

--好友最大聊天信息保存数量
Battle_Setting.MaxFriendChatCount		= 50

--精灵动作播放时间控制  卡牌id:动作:时间倍数  ps越大越快
Battle_Setting.ActorImageTimeScale	= "1000:skill0:2.5;1051:skill3:2;1053:skill3:2"

--好友最大聊天信息保存数量
Battle_Setting.MaxFriendChatCount		= 50

--精灵动作播放时间控制  卡牌id:动作:时间倍数  ps越大越快
Battle_Setting.ActorImageTimeScale	= "1000:skill0:2.5;1051:skill3:2;1053:skill3:2"

--战斗数据不是服务器下发的玩法对应的数据脚本
Battle_Setting.clientScript = "cwsk_fight,loltt_fight,shydn_fight,slbd_fight,xlz_fight,zljd_fight"

function getBattleValue(_key)
	local value = Battle_Setting[_key];
	return value;
end

function getFriendBattleValue(_key)
	local value = Battle_Setting.FriendName[_key];
	return value;
end
