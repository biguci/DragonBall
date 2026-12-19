local step = -1;
local isLevel = false;
local partnerLvStr = "";
local tips = "";
local level = -1;

local jiesuo_tips = nil;
local jiesuo_panel = nil;
local notice_panel = nil;
local jiesuo_effect = nil;
local notice_text = nil;

function init()
	local rootNode = this:getLayout();
	jiesuo_tips = _G.CTypeCast:findText(rootNode,"jiesuo_tips");
	jiesuo_panel = _G.CTypeCast:findWidget(rootNode,"jiesuo_panel");
	notice_panel = _G.CTypeCast:findWidget(rootNode,"notice_panel");
	jiesuo_effect = _G.CTypeCast:findWidget(rootNode,"jiesuo_effect");
	notice_text = _G.CTypeCast:findText(rootNode,"notice_text");
	
	for i=1, #_G.PARTENER_MAP do
		if i ~= 1 then 
			partnerLvStr = partnerLvStr .. "," .. _G.PARTENER_MAP[i];
		else 
			partnerLvStr = partnerLvStr .. _G.PARTENER_MAP[i];
		end
	end
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)

	if _ue == _G.UE_SHOW then
		level = _G.tonumber(_arg0);		
		--_G.print("level jiesuo "..level);
		show_jiesuo_tips();
		
	elseif _ue == _G.UE_HIDE then
		_G.SuperTools():removeWidgetEffect(jiesuo_effect);
		this:close();
	elseif _ue == _G.UE_RECEIVE_BROADCAST then
		
	end

end

function onLoadJson(_result, _jsonString)

end

function onClick(_sender)
	local name = _sender:getName();
	
	if name == "jiesuo_layout" then 
		next_step();
	end
end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	--_sender 对应list , _touchSender 对应点中的控件 

end

function show_jiesuo_tips()
	
	isLevel = false;
	tips = "";
	
	if level == _G.SYS_OPENLV_TEAM_OPEN then	--10 新队伍位置解锁
		jiesuo_tips:setText(_G.TextManager():getText("teamThreeOpen"));
		tips = _G.TextManager():getText("teamThreeOpen_Tips");
		isLevel = true;
		
	elseif level == _G.SYS_OPENLV_RISK then  -- 12 冒险
		jiesuo_tips:setText(_G.TextManager():getText("risk"));
		tips = _G.TextManager():getText("risk_Tips");
		isLevel = true;
	
	elseif level == _G.SYS_OPENLV_TEAM_FOUR_OPEN then  --20 位置4解锁
		jiesuo_tips:setText(_G.TextManager():getText("teamFourOpen"));
		tips = _G.TextManager():getText("teamFourOpen_Tips");
		isLevel = true;
		
	elseif level == _G.SYS_OPENLV_ARENA then	--15 武道会（竞技场）
		jiesuo_tips:setText(_G.TextManager():getText("wudaohui"));
		tips = _G.TextManager():getText("wudaohui_Tips");
		isLevel = true;
	
	elseif level == _G.SYS_OPENLV_SPACE then --21 副本 精神时光屋
		jiesuo_tips:setText(_G.TextManager():getText("jingshenshiguangwu"));
		tips = _G.TextManager():getText("jingshenshiguangwu_Tips");
		isLevel = true;
		
	elseif level == _G.SYS_OPENLV_BATTLE then --30 精英战役
		jiesuo_tips:setText(_G.TextManager():getText("jingyingBattle"));
		tips = _G.TextManager():getText("jingyingBattle_Tips");
		isLevel = true;
	
	elseif level == _G.SYS_OPENLV_PARTNER then --26 小伙伴
		jiesuo_tips:setText(_G.TextManager():getText("partner"));
		tips = _G.TextManager():getText("partner_Tips");
		isLevel = true;
	
	-- elseif _G.SuperTools():isBelongIntSet(level, partnerLvStr) == true then -- 小伙伴新位置
		-- jiesuo_tips:setText(_G.TextManager():getText("newPartner"));
		-- tips = _G.TextManager():getText("newPartner_Tips");
		-- isLevel = true;
	
	elseif level == _G.SYS_OPENLV_WORLD then --28 世界BOSS
		jiesuo_tips:setText(_G.TextManager():getText("worldBoss"));
		tips = _G.TextManager():getText("worldBoss_Tips");
		isLevel = true;

	elseif level == _G.SYS_OPENLV_MINE then --50 星球守护（矿域寻宝）
		jiesuo_tips:setText(_G.TextManager():getText("xingqiushouwei"));
		tips = _G.TextManager():getText("xingqiushouwei_Tips");
		isLevel = true;
	
	elseif level == _G.SYS_OPENLV_KALINTA then --40 卡林塔
		jiesuo_tips:setText(_G.TextManager():getText("kalinta"));
		tips = _G.TextManager():getText("kalinta_Tips");
		isLevel = true;
		
	elseif level == _G.SYS_OPENLV_QIYU then --38 巴比迪飞船（奇遇）
		jiesuo_tips:setText(_G.TextManager():getText("babidifeichuan"));
		tips = _G.TextManager():getText("babidifeichuan_Tips");
		isLevel = true;
		
	elseif level == _G.SYS_OPENLV_KING then --42 跨服竞技（最强王者）
		jiesuo_tips:setText(_G.TextManager():getText("kuafu"));
		tips = _G.TextManager():getText("kuafu_Tips");
		isLevel = true;
		
	elseif level ==	_G.TeamSeatUnlockLvMap[4] then--45 队伍替补
		jiesuo_tips:setText(_G.TextManager():getText("teamBackUpOpen"));
		tips = _G.TextManager():getText("teamBackUpOpen_Tips");
		isLevel = true;
		
	-- elseif level == _G.SYS_OPENLV_RUNE then --40 符文
		-- jiesuo_tips:setText(_G.TextManager():getText("rune"));
		-- tips = _G.TextManager():getText("rune_Tips");
		-- isLevel = true;
	
	elseif level == _G.SYS_OPENLV_ALLIANCE then --25 联盟
		jiesuo_tips:setText(_G.TextManager():getText("alliance"));
		tips = _G.TextManager():getText("alliance_Tips");
		isLevel = true;
		
	elseif level == _G.SYS_OPENLV_HEROTRAIN then --35 英雄修炼
		jiesuo_tips:setText(_G.TextManager():getText("heroTrain"));
		tips = _G.TextManager():getText("heroTrain_Tips");
		isLevel = true;

	elseif level == _G.SYS_OPENLV_HEROREDUCE then --36 英雄分解
		jiesuo_tips:setText(_G.TextManager():getText("heroReduce"));
		tips = _G.TextManager():getText("heroReduce_Tips");
		isLevel = true;	

	elseif level == _G.SYS_OPENLV_SERVANT then --7 女仆
		jiesuo_tips:setText(_G.TextManager():getText("servant"));
		tips = _G.TextManager():getText("servant_Tips");
		isLevel = true;	
	elseif level == _G.SYS_OPENLV_FRIEND then --31 好友
		jiesuo_tips:setText(_G.TextManager():getText("friendsys"));
		tips = _G.TextManager():getText("friendsys_Tips");
		isLevel = true;	
	elseif level == _G.SYS_OPENLV_HEROHALL then --32 英雄殿堂
		jiesuo_tips:setText(_G.TextManager():getText("heroHall"));
		tips = _G.TextManager():getText("heroHall_Tips");
		isLevel = true;	

	elseif level == _G.SYS_OPENLV_REBIRTH then --53转生
		jiesuo_tips:setText(_G.TextManager():getText("herorebirth"));
		tips = _G.TextManager():getText("herorebirth_Tips");
		isLevel = true;

	elseif level == _G.SYS_OPENLV_HONGCHOUJUNYAOSAI then --27 红绸军
		jiesuo_tips:setText(_G.TextManager():getText("hongchoujunyaosai2"));
		tips = _G.TextManager():getText("hongchoujunyaosai_Tips");
		isLevel = true;	
		
	elseif level == _G.SYS_OPENLV_YUZHOUWUDAOHUI then --60 宇宙武道会
		jiesuo_tips:setText(_G.TextManager():getText("yzwdhkaiqitishi"));
		tips = _G.TextManager():getText("yzwdhkaiqitishi");
		isLevel = true;	
	elseif level == _G.SKXLD_OPEN_LV_MIX then --55 时空巡逻队
		jiesuo_tips:setText(_G.TextManager():getText("stsecret"));
		tips = _G.TextManager():getText("st_secret_kaifangdengji4");
		isLevel = true;	
	elseif level == _G.SYS_OPENLV_CRYSTAL then --50 纯晶系统
		jiesuo_tips:setText(_G.TextManager():getText("crystalsys"));
		tips = _G.TextManager():getText("crystal_systems_kaifangdengji");
		isLevel = true;
	elseif level == _G.SYS_OPENLV_SHANGDIAN_SHIKONG then --18 时空商店
		jiesuo_tips:setText(_G.TextManager():getText("shikongshangdian_jiesuo_tips1"));
		tips = _G.TextManager():getText("shikongshangdian_jiesuo_tips2");
		isLevel = true;	
	elseif level == _G.SYS_OPENLV_HERO then --1 精灵系统
		jiesuo_tips:setText(_G.TextManager():getText("herosys"));
		tips = _G.TextManager():getText("herosys_systems_kaifangdengji");
		isLevel = true;	
	elseif level == _G.SYS_OPENLV_WORLDMATCH then --65 锦标赛
		jiesuo_tips:setText(_G.TextManager():getText("worldmatch"));
		tips = _G.TextManager():getText("worldmatch_openTips");
		isLevel = true;	
	elseif level == _G.SYS_OPENLV_QA then --22 知识问答
		jiesuo_tips:setText(_G.TextManager():getText("qaopentip_2"));
		tips = _G.TextManager():getText("qaopentip_3");
	    isLevel = true;	
	elseif level == _G.SYS_OPENLV_HATCH then --37 孵化
		jiesuo_tips:setText(_G.TextManager():getText("hatchopentip_2"));
		tips = _G.TextManager():getText("hatchopentip_3");
	    isLevel = true;
	elseif level == _G.SYS_OPENLV_JINGBIAOSAI then --65	竞标赛
		jiesuo_tips:setText(_G.TextManager():getText("jingbiaosai_2"));
		tips = _G.TextManager():getText("jingbiaosai_3");
	    isLevel = true;	
	elseif level == _G.SYS_OPENLV_JINGBIAOSAIFOUR then --70	竞标赛第四个位置
		jiesuo_tips:setText(_G.TextManager():getText("jingbiaosaifour_2"));
		--tips = _G.TextManager():getText("jingbiaosaifourtip");
	    isLevel = true;	
	elseif level == _G.SYS_OPENLV_CARNIE then --29  游乐场
		jiesuo_tips:setText(_G.TextManager():getText("carnieTip_2"));
		tips = _G.TextManager():getText("carnieTip_3");
	    isLevel = true;	
	end
	
	if isLevel == true then  
		jiesuo_panel:setVisible(true);
		notice_panel:setVisible(false);
		_G.SuperTools():playUiEffectNode(40061, jiesuo_effect);
		
		step = 1;
		
		this:show();
	end
end

function next_step()
	step = step + 1;
	
	if step == 2 then  --显示布玛对话
		
		jiesuo_panel:setVisible(false);
		notice_panel:setVisible(true);
		_G.SuperTools():removeWidgetEffect(jiesuo_effect);
		
		notice_text:setText(tips);
		
	elseif step == 3 then 
		this:close();
		
		_G.GameStateManager():NextState(_G.IGameState.GS_MAIN_UI);
		_G.UIManager():hideAllUI(); --果断全部关掉
		--_G.UIManager():FireEvent(_G.UE_SHOW, "main");
		
		if level == _G.SYS_OPENLV_TEAM_OPEN  or level == _G.SYS_OPENLV_TEAM_FOUR_OPEN or level ==	_G.TeamSeatUnlockLvMap[4] then
			_G.UIManager():getUIViewByName("yingxiong_xiangqing"):setUserString("SrcUIName", "main");	
			_G.UIManager():FireEvent(_G.UE_SHOW, "yingxiong_xiangqing");
			
		elseif level == _G.SYS_OPENLV_RISK then 
			_G.UIManager():getUIViewByName("zhujiemian_tansuo"):setUserString("SrcUIName", "main");
			_G.UIManager():FireEvent(_G.UE_SHOW, "zhujiemian_tansuo");
		elseif level == _G.SYS_OPENLV_ARENA then	
			_G.UIManager():getUIViewByName("zhujiemian_wudaohui"):setUserString("SrcUIName", "main");
			_G.UIManager():FireEvent(_G.UE_SHOW, "zhujiemian_wudaohui");
			
		elseif level == _G.SYS_OPENLV_SPACE then
			--_G.UIManager():FireEvent(_G.UE_SHOW, "fuben_zhujiemian");
			_G.UIManager():getUIViewByName("fuben_zhujiemian"):setUserString("SrcUIName", "main");
			_G.UIManager():getUIViewByName("fuben_jingshenshiguangwu"):setUserString("SrcUIName", "fuben_zhujiemian");
			_G.UIManager():FireEvent(_G.UE_SHOW, "fuben_jingshenshiguangwu");
			
		elseif level == _G.SYS_OPENLV_BATTLE then
			_G.UIManager():FireEvent(_G.UE_SHOW, "main");
			_G.UIManager():getUIViewByName("guanqia_page"):setUserString("SrcUIName", "main");
			onClick_guanqia_page(); --直接拿主界面进关卡的方法
			
		elseif level == _G.SYS_OPENLV_PARTNER --[[or _G.SuperTools():isBelongIntSet(level, partnerLvStr) == true]] then
			_G.UIManager():getUIViewByName("bianqiang_xiaohuoban"):setUserString("SrcUIName", "main");	
			_G.UIManager():FireEvent1f(_G.UE_SHOW, 0, "bianqiang_xiaohuoban");
		
		elseif level == _G.SYS_OPENLV_WORLD then
			_G.UIManager():getUIViewByName("fuben_zhujiemian"):setUserString("SrcUIName", "main");	
			_G.UIManager():getUIViewByName("fuben_shijieboss"):setUserString("SrcUIName", "fuben_zhujiemian");
			_G.UIManager():FireEvent(_G.UE_SHOW, "fuben_shijieboss");
			--_G.sendC2SCmd("worldboss:openUi");
			
		elseif level == _G.SYS_OPENLV_MINE then 
			_G.UIManager():getUIViewByName("zhujiemian_xingqiushouwei"):setUserString("SrcUIName", "main");	
			_G.UIManager():FireEvent2s(_G.UE_SHOW, "open", "0", "zhujiemian_xingqiushouwei");
		
		elseif level == _G.SYS_OPENLV_KALINTA then 
			_G.UIManager():getUIViewByName("fuben_zhujiemian"):setUserString("SrcUIName", "main");	
			_G.UIManager():getUIViewByName("fuben_duohuikalinta"):setUserString("SrcUIName", "fuben_zhujiemian");	
			_G.UIManager():FireEvent(_G.UE_SHOW, "fuben_duohuikalinta");
			
		elseif level == _G.SYS_OPENLV_QIYU then 
			_G.UIManager():getUIViewByName("fuben_zhujiemian"):setUserString("SrcUIName", "main");
			_G.UIManager():getUIViewByName("fuben_babidifeichuan"):setUserString("SrcUIName", "fuben_zhujiemian");
			_G.UIManager():FireEvent(_G.UE_SHOW, "fuben_babidifeichuan");
		
		elseif level == _G.SYS_OPENLV_KING then
			_G.UIManager():FireEvent(_G.UE_SHOW, "main");
			_G.UIManager():getUIViewByName("fuben_zuiqiangzhanshi"):setUserString("SrcUIName", "main");
			_G.UIManager():FireEvent(_G.UE_SHOW, "fuben_zuiqiangzhanshi");
		
		-- elseif level == _G.SYS_OPENLV_RUNE then 
			-- _G.UIManager():getUIViewByName("bianqiang_fuwen"):setUserString("SrcUIName", "main");
			-- _G.UIManager():FireEvent(_G.UE_SHOW, "bianqiang_fuwen");
			
		elseif level == _G.SYS_OPENLV_ALLIANCE then 
			_G.UIManager():FireEvent(_G.UE_SHOW, "main");
			_G.UIManager():getUIViewByName("zhujiemian_lianmeng"):setUserString("SrcUIName", "main");
			_G.UIManager():getUIViewByName("zhujiemian_lianmeng_jiarulianmeng"):setUserString("SrcUIName", "main");
			_G.sendC2SCmd("tong:openTongSystemUI:1");
			_G.SuperTools():showDamper_Net(true);	
			
		elseif level == _G.SYS_OPENLV_HEROTRAIN then
			_G.UIManager():FireEvent(_G.UE_SHOW, "main");
			_G.UIManager():getUIViewByName("bianqiang_xiulian"):setUserString("SrcUIName", "main");
			_G.UIManager():FireEvent(_G.UE_SHOW, "bianqiang_xiulian");	

		elseif level == _G.SYS_OPENLV_HEROREDUCE then 
			_G.UIManager():FireEvent(_G.UE_SHOW, "main");
			_G.UIManager():getUIViewByName("zhujiemian_ronglu_fenjie"):setUserString("SrcUIName", "main");
			_G.UIManager():FireEvent1s(_G.UE_SHOW,"open","zhujiemian_ronglu_fenjie");	

		elseif level == _G.SYS_OPENLV_HEROHALL then 
			_G.UIManager():getUIViewByName("fuben_zhujiemian"):setUserString("SrcUIName", "main");
			_G.UIManager():getUIViewByName("zhujiemian_yingxiong_diantang"):setUserString("SrcUIName", "fuben_zhujiemian");
			_G.UIManager():FireEvent(_G.UE_SHOW, "zhujiemian_yingxiong_diantang");

		elseif level == _G.SYS_OPENLV_SERVANT then
			_G.UIManager():FireEvent(_G.UE_SHOW, "main");
			_G.UIManager():getUIViewByName("zhujiemian_peiyangshi"):setUserString("SrcUIName", "main");
			_G.UIManager():FireEvent1f(_G.UE_SHOW, 0, "zhujiemian_peiyangshi");
		elseif level == _G.SYS_OPENLV_REBIRTH then
			_G.UIManager():FireEvent(_G.UE_SHOW, "main");
			_G.UIManager():getUIViewByName("yingxiong_zhuansheng"):setUserString("SrcUIName", this:getName());
			_G.UIManager():FireEvent(_G.UE_SHOW, "yingxiong_zhuansheng");	
		elseif level == _G.SYS_OPENLV_HONGCHOUJUNYAOSAI then
			 _G.UIManager():getUIViewByName("fuben_zhujiemian"):setUserString("SrcUIName", "main");
			 _G.UIManager():getUIViewByName("fuben_hongchoujunyaosai"):setUserString("SrcUIName", "fuben_zhujiemian");
			 _G.UIManager():FireEvent(_G.UE_SHOW, "fuben_hongchoujunyaosai");
		elseif level == _G.SYS_OPENLV_YUZHOUWUDAOHUI then
			 _G.UIManager():getUIViewByName("fuben_zhujiemian"):setUserString("SrcUIName", "main");
			 _G.UIManager():getUIViewByName("zhujiemian_yuzhouwudaohui"):setUserString("SrcUIName", "fuben_zhujiemian");
			 _G.UIManager():FireEvent(_G.UE_SHOW, "zhujiemian_yuzhouwudaohui");
		elseif level == _G.SKXLD_OPEN_LV_MIX then
	        _G.UIManager():getUIViewByName("huodong_shikongxunluodui"):setUserString("SrcUIName", this:getName());
	        _G.UIManager():FireEvent(_G.UE_SHOW, "huodong_shikongxunluodui");
		elseif level == _G.SYS_OPENLV_SHANGDIAN_SHIKONG then
			_G.UIManager():getUIViewByName("zhujiemian_shangdian"):setUserString("SrcUIName", "main");
			_G.UIManager():FireEvent1f(_G.UE_SHOW, 7,"zhujiemian_shangdian");
		elseif level == _G.SYS_OPENLV_HERO then
			_G.UIManager():FireEvent(_G.UE_SHOW, "main");
	        _G.UIManager():getUIViewByName("zhujiemian_hero"):setUserString("SrcUIName", "main");
	        _G.UIManager():FireEvent(_G.UE_SHOW, "zhujiemian_hero");
	    elseif level == _G.SYS_OPENLV_WORLDMATCH then
	    	_G.UIManager():FireEvent(_G.UE_SHOW, "main");
			 _G.UIManager():getUIViewByName("worldmatch_main"):setUserString("SrcUIName", "main");
	    	_G.UIManager():FireEvent(_G.UE_SHOW, "worldmatch_main");
		elseif level == _G.SYS_OPENLV_CRYSTAL then
			_G.UIManager():FireEvent(_G.UE_SHOW, "main");
	        _G.UIManager():getUIViewByName("zhujiemian_crysta"):setUserString("SrcUIName", main);
	        _G.UIManager():FireEvent1f(_G.UE_SHOW, 1, "zhujiemian_crysta");
		elseif level == _G.SYS_OPENLV_FRIEND then  --好友
			_G.UIManager():FireEvent(_G.UE_SHOW, "main");
			_G.UIManager():getUIViewByName("friendsys"):setUserString("SrcUIName", "main");
			_G.UIManager():FireEvent(_G.UE_SHOW, "friendsys");	
		elseif level == _G.SYS_OPENLV_JINGBIAOSAI then  --竞标赛
			_G.UIManager():FireEvent(_G.UE_SHOW, "main");
		elseif level == _G.SYS_OPENLV_JINGBIAOSAIFOUR then  --竞标赛第四个位置
			_G.UIManager():FireEvent(_G.UE_SHOW, "main");
		elseif level == _G.SYS_OPENLV_HATCH then  --孵化
			_G.UIManager():FireEvent(_G.UE_SHOW, "main");
			_G.UIManager():getUIViewByName("hatch_main"):setUserString("SrcUIName", "main");
			_G.UIManager():FireEvent(_G.UE_SHOW, "hatch_main");	
		elseif level == _G.SYS_OPENLV_QA then  --知识问答
			_G.UIManager():FireEvent(_G.UE_SHOW, "main");
			_G.UIManager():getUIViewByName("qa_main"):setUserString("SrcUIName", "main");
			_G.UIManager():FireEvent(_G.UE_SHOW, "qa_main");	
		elseif level == _G.SYS_OPENLV_CARNIE then  --游乐场
			_G.UIManager():FireEvent(_G.UE_SHOW, "main");
			_G.UIManager():getUIViewByName("carnie_main"):setUserString("SrcUIName", "main");
			_G.UIManager():FireEvent(_G.UE_SHOW, "carnie_main");
		end
		
	end
end

function onClick_guanqia_page()
	
	local normalGuanSize = _G.GuanKaLevelTable():getNormalRaidListSize();
	if level < _G.SYS_OPENLV_BATTLE then
		--local content = "需要".._G.SYS_OPENLV_BATTLE.."级开启精英关卡，加油！";
		local content = _G.TextManager():c2("jingyingTips", "".._G.SYS_OPENLV_BATTLE); --全局文本
		_G.UIManager():FireEvent3s(_G.UE_SHOW, content , "", "", "tanchukuang");
		return;
	elseif(normalGuanSize < 10) then
		_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("finishFirstTips"), "", "", "tanchukuang");
		return;
	end

	local secondRaidListSize = _G.GuanKaLevelTable():getSecondRaidListSize();
	local destLevelId = nil;
	if(secondRaidListSize > 0) then
		destLevelId = _G.common_openNextLevel_judge(1, secondRaidListSize);
		_G.GuanKaLevelTable():setCurLevelId(destLevelId);
	else 
		local chapterId, destLevelId = _G.common_openJingyingNextLevel_judge();
		if destLevelId ~= -1 then
			_G.GuanKaLevelTable():setCurLevelId(destLevelId);
		end
	end
	
	_G.GuanKaLevelTable():setLevelStatus(_G.GuanKaLevelTable().LS_SECOND);

	_G.UIManager():FireEvent(_G.UE_RUNE_UPDATE, "guanqia_page");   --mCurChapterIndex = -1;
	_G.UIManager():FireEvent(_G.UE_SHOW, "guanqia_page");
end