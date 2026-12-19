local rootNode;
local action;
local initOver;
local mFinishedBefore = false;
local mDestLevelId = 0;
local mStarId = {};
local mGuanqiaRewardTab = {};
local mJiangliItemLayout = nil;
local mStarEffAry = {};
local mStarAudioAry = {};
local mStar = 3;
local mKalintaRewardTab = {};
local mShijieBossRewardTab = {};
local mHeroSpineId = 0;
local mShijieBossRandomRewardTab = {};
local mLianmengRewardTab = {};
local mLianmengfbRewardTab = {};
local hero;
local zdjs_shengli_left_button;
local zdjs_shengli_right_button;

function init()
	rootNode = this:getLayout();
	action = this:getActionTimeline();

	hero = _G.CTypeCast:findLayout(rootNode, "hero");

	mStarId[1] = 5209; --星级图片 一、二、三星 5209、5210、5211
	mStarId[2] = 5210;
	mStarId[3] = 5211;

	mStarEffAry[1] = 40039;
	mStarEffAry[2] = 40038;
	mStarEffAry[3] = 40035;

	mStarAudioAry[1] = "star1";
	mStarAudioAry[2] = "star2";
	mStarAudioAry[3] = "star3";

	--guanqia
	mGuanqiaRewardTab[1] = zdjs_shengli_iconPanel_1;
	mGuanqiaRewardTab[2] = zdjs_shengli_iconPanel_2;
	mGuanqiaRewardTab[3] = zdjs_shengli_iconPanel_3;
	mGuanqiaRewardTab[4] = zdjs_shengli_iconPanel_4;
	mGuanqiaRewardTab[5] = zdjs_shengli_iconPanel_5;

	--kalinta
	mKalintaRewardTab[1] = kalinta_shengli_iconPanel_1;
	mKalintaRewardTab[2] = kalinta_shengli_iconPanel_2;
	mKalintaRewardTab[3] = kalinta_shengli_iconPanel_3;
	mKalintaRewardTab[4] = kalinta_shengli_iconPanel_4;

	--shijieboss
	mShijieBossRewardTab[1] = sjboss_shengli_iconPanel_1;
	mShijieBossRewardTab[2] = sjboss_shengli_iconPanel_2;
	mShijieBossRewardTab[3] = sjboss_shengli_iconPanel_3;

	mShijieBossRandomRewardTab[1] = daoju_1;
	mShijieBossRandomRewardTab[2] = daoju_2;
	mShijieBossRandomRewardTab[3] = daoju_3;

	mLianmengRewardTab[1] = lmzz_shengli_iconPanel_1;
	mLianmengRewardTab[2] = lmzz_shengli_iconPanel_2;
	mLianmengRewardTab[3] = lmzz_shengli_iconPanel_3;
	mLianmengRewardTab[4] = lmzz_shengli_iconPanel_4;
	mLianmengRewardTab[5] = lmzz_shengli_iconPanel_5;

	mLianmengfbRewardTab[1] = lmfb_shengli_iconPanel_1;
	mLianmengfbRewardTab[2] = lmfb_shengli_iconPanel_2;
	mLianmengfbRewardTab[3] = lmfb_shengli_iconPanel_3;

	zdjs_shengli_left_button = _G.CTypeCast:findButton(rootNode, "zdjs_shengli_left_button");
	zdjs_shengli_right_button = _G.CTypeCast:findButton(rootNode, "zdjs_shengli_right_button");

	--UI中文文字设置
	zdjs_shengli_winPoint_text = _G.CTypeCast:findText(rootNode, "zdjs_shengli_winPoint_text");
	zdjs_shengli_daof_text = _G.CTypeCast:findText(rootNode, "zdjs_shengli_daof_text");
	sljs_myrank_txt = _G.CTypeCast:findText(rootNode, "sljs_myrank_txt");
	sljs_exrank_txt = _G.CTypeCast:findText(rootNode, "sljs_exrank_txt");
	kf_money_txt = _G.CTypeCast:findText(rootNode, "kf_money_txt");
	kf_yzhb_txt = _G.CTypeCast:findText(rootNode, "kf_yzhb_txt");
	kf_shendian_txt = _G.CTypeCast:findText(rootNode, "kf_shendian_txt");
	kf_liansheng_txt = _G.CTypeCast:findText(rootNode, "kf_liansheng_txt");
	kalinta_shengli_winPoint_text = _G.CTypeCast:findText(rootNode, "kalinta_shengli_winPoint_text");
	sjboss_damge_txt = _G.CTypeCast:findText(rootNode, "sjboss_damge_txt");
	sjboss_hpxz_txt = _G.CTypeCast:findText(rootNode, "sjboss_hpxz_txt");
	sjboss_jisha_txt = _G.CTypeCast:findText(rootNode, "sjboss_jisha_txt");
	sjboss_fail_hpxz_txt = _G.CTypeCast:findText(rootNode, "sjboss_fail_hpxz_txt");
	sjboss_fail_damge_txt = _G.CTypeCast:findText(rootNode, "sjboss_fail_damge_txt");
	sjboss_fail_reward_txt = _G.CTypeCast:findText(rootNode, "sjboss_fail_reward_txt");
	lmzz_donate_txt = _G.CTypeCast:findText(rootNode, "lmzz_donate_txt");
	lmzz_score_txt = _G.CTypeCast:findText(rootNode, "lmzz_score_txt");
	lmzz_reward_txt = _G.CTypeCast:findText(rootNode, "lmzz_reward_txt");
	lmfb_damge_txt = _G.CTypeCast:findText(rootNode, "lmfb_damge_txt");
	lmfb_reward_txt = _G.CTypeCast:findText(rootNode, "lmfb_reward_txt");
	sbk_money_txt = _G.CTypeCast:findText(rootNode, "sbk_money_txt");
	sbk_nljt_txt = _G.CTypeCast:findText(rootNode, "sbk_nljt_txt"); 
	yzwdh_jiesuan= _G.CTypeCast:findLayout(rootNode, "yzwdh_jiesuan"); 
	yzwdh_shengli_winPoint_text = _G.CTypeCast:findText(rootNode, "yzwdh_shengli_winPoint_text")
	yzwdh_guanqia_shengli_winPoint_num= _G.CTypeCast:findText(rootNode, "yzwdh_guanqia_shengli_winPoint_num")

	zdjs_shengli_winPoint_text:setString(_G.TextManager():getText("sljs_exp"))
	zdjs_shengli_daof_text:setString(_G.TextManager():getText("sbjs_money"))
	sljs_myrank_txt:setString(_G.TextManager():getText("sljs_myrank"))
	sljs_exrank_txt:setString(_G.TextManager():getText("sljs_exrank"))
	kf_money_txt:setString(_G.TextManager():getText("sbjs_money"))
	kf_yzhb_txt:setString(_G.TextManager():getText("kf_yzhb"))
	kf_shendian_txt:setString(_G.TextManager():getText("sbjs_shendian"))
	kf_liansheng_txt:setString(_G.TextManager():getText("kf_liansheng"))
	kalinta_shengli_winPoint_text:setString(_G.TextManager():getText("kalinta_star"))
	sjboss_damge_txt:setString(_G.TextManager():getText("ghfb_rank_damge"))
	sjboss_hpxz_txt:setString(_G.TextManager():getText("sjboss_hpxz"))
	sjboss_jisha_txt:setString(_G.TextManager():getText("sjboss_jisha"))
	sjboss_fail_hpxz_txt:setString(_G.TextManager():getText("sjboss_hpxz"))
	sjboss_fail_damge_txt:setString(_G.TextManager():getText("ghfb_rank_damge"))
	sjboss_fail_reward_txt:setString(_G.TextManager():getText("wdh_award"))
	lmzz_donate_txt:setString(_G.TextManager():getText("lmzz_donate"))
	lmzz_score_txt:setString(_G.TextManager():getText("qitian_score"))
	lmzz_reward_txt:setString(_G.TextManager():getText("lmzz_reward"))
	lmfb_damge_txt:setString(_G.TextManager():getText("ghfb_rank_damge"))
	lmfb_reward_txt:setString(_G.TextManager():getText("lmfb_reward"))
	sbk_money_txt:setString(_G.TextManager():getText("sbjs_money"))
	sbk_nljt_txt:setString(_G.TextManager():getText("sbk_nljt"))
	yzwdh_shengli_winPoint_text:setString(_G.TextManager():getText("yzwdh_shengli_jiangli"))

	local layer = _G.UIManager():getUIViewByName("Item_jiangli"):getLayout():findChildByName("itemlayout");
	mJiangliItemLayout = _G.CTypeCast:cast_Layout(layer); 

	jiesuan_shengli_star:setVisible(false);  --星级图已作废，使用特效
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)

	if _ue == _G.UE_SHOW then	
		_G.SuperTools():removeAllEffNode();	
		this:show();
	elseif _ue == _G.UE_HIDE then
		_G.SuperTools():removeAllSpine(hero);
		this:close();
	elseif _ue == _G.UE_SHOW2 then
		local heroId = _arg0;
		_G.print("############################heroId:" .. heroId .. "#############################");
		local heroData = _G.HeroTable():getItemById(heroId);
		if(heroData ~= nil) then
			mHeroSpineId = heroData.cardSpineId
		end
	end
end

function exit()
	mHeroSpineId = 0 --将id设置为0，避免切换账号后扫荡完成显示的mvp是上一个账号的
end

function onLoadJson(_result, _jsonString)
	--_jsonString = "{\"damage\":5776100,\"money\":100000,\"item\":[{\"t\":4,\"id\":8812,\"v\":2,\"s\":5},{\"t\":4,\"id\":8889,\"v\":1,\"s\":3},{\"t\":4,\"id\":8812,\"v\":1,\"s\":3}]}"

	local content = _G.cjson.decode(_jsonString);
	if content == nil then
		return;
	end

	_G.print("--- jiesuan_shengli - ".._jsonString);

	local isOver = _G.ScriptManager():isBattleOver_L2C(); 
	 _G.ScriptManager():setIsBreakFight(false);
	 if(isOver == true) then
	 	_G.print("over");
	 else
	 	_G.print("not over");
	 	return;
	 end
	 
	 _G.GameMachine():setGameOver(true);	--战斗完成，停止英雄动作播放

	--local star = 3;

	--根据类型处理不同战斗结算逻辑（类型是各种战斗前设置保存，如果觉得不好，可以由服务器下发json里面带类型吧）
	-- 1关卡战斗
	-- 2竞技场
	-- 3错位时空
	-- 4刀锋迷宫
	-- 5天空竞技场

	mStar = 3;
	_G.print("battle type:" .. _G.Battle_Setting.fightType)
	if _G.Battle_Setting.fightType == 1 then --战斗
		jiesuan_shengli_guanqia(content);
	elseif _G.Battle_Setting.fightType == 2 then --武道会（乱斗——竞技场
		jiesuan_shengli_wudaohui(content);
	elseif _G.Battle_Setting.fightType == 3 or _G.Battle_Setting.fightType == 6 or --精神时光屋（乱斗——错位时空）/巴比迪/英雄殿堂
		_G.Battle_Setting.fightType == 12 then 
		jiesuan_shengli_jingshenshiguanwu(content);
	elseif _G.Battle_Setting.fightType == 4 then -- 乱斗——刀锋（无）

	elseif _G.Battle_Setting.fightType == 5 then --跨服竞技场（乱斗——最强战士）
		jiesuan_shengli_kuafujingjichang(content);
	elseif _G.Battle_Setting.fightType == 7 then --卡林塔（新）
		jiesuan_shengli_kalinta(content);
	elseif _G.Battle_Setting.fightType == 8 then --世界boss
		jiesuan_shengli_shijieBoss(content);
	elseif _G.Battle_Setting.fightType == 9 then --联盟战
		jiesuan_shengli_lianmeng(content);
	elseif _G.Battle_Setting.fightType == 10 then --联盟副本
		jiesuan_shengli_lianmengFuben(content);
	elseif _G.Battle_Setting.fightType == 11 then --沙巴克(红绸军)
		jiesuan_shengli_hongchoujunyaosai(content)
	elseif _G.Battle_Setting.fightType == 13 then --宇宙武道会
		jiesuan_shengli_yuzhouwudaohui(content)
	end

	initData();

	this:show();
end

function onClick(_sender)
	local name = _sender:getName();
	_G.print("name : "..name);

	if initOver == false then
		return;
	end

	if name == "zdjs_shengli_left_button" then --数据
		--local content = "暂未开放，敬请期待！";
		--_G.UIManager():FireEvent3s(_G.UE_SHOW, content, "", "", "tanchukuang");
		_G.UIManager():FireEvent(_G.UE_SHOW, "tanchu_jiesuan_shanghaitongji");
	elseif name == "zdjs_shengli_right_button" then --确定
		_G.SuperTools():removeAllEffNode();
		_G.SuperTools():removeAllSpine(hero);
		
		--排名攀升界面会被武道会界面覆盖，所有现在将武道会界面设置在排名上升之后--_G.battle_jiesuan_dealByType(true);	--结算界面逻辑处理
		--if( _G.Battle_Setting.fightType == 2) then 
			_G.print("i'm here~");
			--_G.battle_jiesuan_dealByType(true);
		--	_G.sendC2SCmd("pvp:pvpRankUp");
		--else 
			_G.battle_jiesuan_dealByType(true);
			this:close();
		--end
		-- _G.battle_jiesuan_dealByType(true);
		-- _G.sendC2SCmd("pvp:pvpRankUp");
	end

	if(daoju_jiesuan:isVisible() == true) then
		_G.print("jiangli num:" .. jiangliList:getItemCount());

		for i=1, jiangliList:getItemCount() do
			local item = jiangliList:getItem(i-1);
			item =_G.CTypeCast:findImageView(item, "item_kuang");
			if(item == _sender) then
				local id = _sender:getUserString("id");
				_G.print("id:" .. id);
				_G.UIManager():FireEvent1s(_G.UE_SHOW, id, "tanchu_tips");
			end
		end
	end

	if(guanqia_jiesuan:isVisible() == true) then
		for i=1, 5 do
			if(name == mGuanqiaRewardTab[i]:getName()) then
				local id = mGuanqiaRewardTab[i]:getUserString("id");
				_G.UIManager():FireEvent1s(_G.UE_SHOW, id, "tanchu_tips");
			end
		end
	end

	if(kalinta_jiesuan:isVisible() == true) then
		for i=1, 4 do
			if(name == mKalintaRewardTab[i]:getName()) then
				local id = mKalintaRewardTab[i]:getUserString("id");
				_G.UIManager():FireEvent1s(_G.UE_SHOW, id, "tanchu_tips");
			end
		end
	end

	if(shijieboss_jiesuan:isVisible() == true and shijieboss_succed:isVisible() == true) then
		for i=1, 3 do 
			if(name == mShijieBossRewardTab[i]:getName()) then
				local id = mShijieBossRewardTab[i]:getUserString("id");
				_G.print("shijieboss_tanchu_tips:" .. id);
				_G.UIManager():FireEvent1s(_G.UE_SHOW, id, "tanchu_tips");
			end
		end
	end

	if(shijieboss_jiesuan:isVisible() == true and shijieboss_failed:isVisible() == true) then
		for i=1, 3 do 
			if(name == mShijieBossRandomRewardTab[i]:getName()) then
				local id = mShijieBossRandomRewardTab[i]:getUserString("id");
				_G.print("shijieboss_tanchu_tips:" .. id);
				_G.UIManager():FireEvent1s(_G.UE_SHOW, id, "tanchu_tips");
			end
		end
	end

	--lianmengZZ_jiesuan
	--lianmengFB_jiesuan
	if(lianmengZZ_jiesuan:isVisible() == true) then
		for i=1, 5 do
			if(name == mLianmengRewardTab[i]:getName()) then
				local id = mLianmengRewardTab[i]:getUserString("id");
				_G.print("=======================================id:"..id)
				_G.UIManager():FireEvent1s(_G.UE_SHOW, id, "tanchu_tips");
			end
		end
	end

	if(lianmengFB_jiesuan:isVisible() == true) then
		for i=1, 3 do
			if(name == mLianmengfbRewardTab[i]:getName()) then
				local id = mLianmengfbRewardTab[i]:getUserString("id");
				_G.UIManager():FireEvent1s(_G.UE_SHOW, id, "tanchu_tips");
			end
		end
	end
end

function initData()
	-- body
	initOver = false;
	jiesuan_shengli_bg:setVisible(false);

	rootNode:stopAllActions();

	rootNode:runAction(action); --退出的时候 stopAllActions ，重新打开就要runAction，不然播不了动画，卡死了。
	action:setAnimationEndCallFunc("animaOnEter", this:getName(), "1");	--播放第一个动画
	action:play("animaOnEter", false);
	_G.AudioManager():playBackgroundSound("win", false);
	_G.SuperTools():removeAllSpine(hero);
	if(mHeroSpineId == 0) then
		local heroId = _G.TeamManager():getHeroIdByIndex(0)
		local controlHero = _G.HeroManager():getHeroFromCallMap(heroId);
		local heroSt = controlHero:getProperty();
		local heroData = heroSt:getHeroData();
		mHeroSpineId = heroData.cardSpineId;
	end
	_G.SuperTools():displaySpine(hero, mHeroSpineId, "action0", 0.7);
	hero_mvp:setVisible(true);
end

function ActionTimeLine_onFinished(_animationName, _key)
	_G.print("==============_animationName:".._animationName.."   _key:".._key);
	
	if _animationName == "animaOnEter" then
		jiesuan_shengli_bg:setVisible(true);
		action:setAnimationEndCallFunc("jiesuanOnEnter", this:getName(), "2");	--第一个动画完成后，播放第二个
		action:play("jiesuanOnEnter", false);

		--星星特效
		--if(_G.Battle_Setting.fightType == 1 or _G.Battle_Setting.fightType == 3 or _G.Battle_Setting.fightType == 6 or _G.Battle_Setting.fightType == 7 or 
		--_G.Battle_Setting.fightType ==8 or _G.Battle_Setting.fightType == 11 or ) then --关卡、精神时光屋、奇遇、卡林塔、世界boss加星星特效 
			_G.print("star eff:" .. mStarEffAry[mStar]);
			_G.SuperTools():playUiEffectNode(mStarEffAry[mStar], jiesuan_starEff);
			_G.print("xingxing audio");
			_G.AudioManager():playEffect("ui/".. mStarAudioAry[mStar]);
		--end
		if( _G.Battle_Setting.fightType == 2) then
			_G.sendC2SCmd("pvp:pvpRankUp");
		end
	elseif _animationName == "jiesuanOnEnter" then
		rootNode:stopAllActions();
		initOver = true;
	end
end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	--_sender 对应list , _touchSender 对应点中的控件 

end

--
function curLevel_deal(star)
	_G.print("level deal");
	local curLevelId = _G.GuanKaLevelTable():getCurLevelId();
	_G.print("@@@@@@@@@@@@@@curLevelId:" .. curLevelId .. "@@@@@@@@@@@@@@@");
	local levelData = _G.GuanKaLevelTable():getItemById(curLevelId);

	_G.print("star:" .. star);
	if star >= 0 and star <= 3 then
		-- this:showLog("--------------------------服务端下发评星等级:"..star)
		local currGrade = levelData.grade;

		-- 关卡增加星数
		-- local prGradeAdd = 0
		-- local gradeLevelId = 0
		-- prGradeAdd,gradeLevelId = _G.GuanKaLevelTable():getLevelGradeAdd(prGradeAdd,gradeLevelId)
		-- local curGradeAdd = star - currGrade; 
		-- if gradeLevelId == curLevelId then
		-- 	if curGradeAdd > prGradeAdd then
		-- 		 _G.GuanKaLevelTable():setLevelGradeAdd(curGradeAdd, curLevelId);
		-- 	else
		-- 		 _G.GuanKaLevelTable():setLevelGradeAdd(0, 0);
		-- 	end
		-- else
		-- 	 _G.GuanKaLevelTable():setLevelGradeAdd(curGradeAdd, curLevelId)
		-- end

		--_G.print("currGrade:" .. currGrade .. " star:" .. star);
		if currGrade < star then
			-- this:showLog("-------------------------- 不够3星，设置")
			levelData.grade = star;
		else
			-- this:showLog("-------------------------- 3星，不设置")
		end
	end
	_G.print("--shenglijiesuan-- curLevelId:" .. curLevelId);
	addToFinished_judge(curLevelId);

	--test
	local chapterId = 213;
	local levelCount 	= _G.GuanKaLevelTable():getLCbyChapterId(chapterId);	--LC:Level Count
	local baseLevelId 	= _G.GuanKaLevelTable():getBLbyChapterId(chapterId);    --BL:Base Level
	for i = 0, levelCount-1 do
		local levelData = _G.GuanKaLevelTable():getItemById(baseLevelId + i);
		_G.print("!!!!!!!!!!!!!!!!!!!!!!!!!!index:" .. i .. "; grade:" .. levelData.grade .. "!!!!!!!!!!!!!!!!!!!!!");
	end 
end

-- 判断是否打过，决定是否放进打完容器里
function addToFinished_judge(levelId)
	_G.print("level finished judge");
	local levelData =  _G.GuanKaLevelTable():getItemById(levelId)
	local isFinishedBefore = levelData.isFinished;
	if isFinishedBefore == false then -- 以前没打过, 修改为打完状态, 丢进打完容器
		-- this:showLog("--- 以前没打过")
		levelData.isFinished = true;

		mFinishedBefore = false 

		-- if levelId == 2034 then
		-- 	--eventSys:pushEvent("GE_XINSHOUYINDAO_JINGYINGFUBEN");  
		-- end

		-- 丢进打完普通、精英容器判断
		if  _G.GuanKaLevelTable():getLevelStatus() == _G.GuanKaLevelTable().LS_NORMAL then
			_G.GuanKaLevelTable():addToNormalRaidList(levelId)
		elseif _G.GuanKaLevelTable():getLevelStatus() == _G.GuanKaLevelTable().LS_SECOND then
			_G.GuanKaLevelTable():addToSecondRaidList(levelId)
		end
	else
		-- this:showLog("--- 以前打过")
		mFinishedBefore = true 
	end
end

--
function guanqiaBusi(_finishedBefore)
	local mDestLevelId = 0;

	if(_finishedBefore == false) then
		if(_G.GuanKaLevelTable():getLevelStatus() == _G.GuanKaLevelTable().LS_NORMAL) then
			local norListSize = _G.GuanKaLevelTable():getNormalRaidListSize();
			if(norListSize > 0) then
				mDestLevelId = _G.common_openNextLevel_judge(0, norListSize);
			end
		elseif(_G.GuanKaLevelTable():getLevelStatus() == _G.GuanKaLevelTable().LS_SECOND) then
			local secListSize = _G.GuanKaLevelTable():getSecondRaidListSize();
			if(secListSize > 0) then
				mDestLevelId = _G.common_openNextLevel_judge(1, secListSize);
			end
		end
	else
		mDestLevelId = _G.GuanKaLevelTable():getCurLevelId();
	end

	return mDestLevelId;
end

--关卡结算界面处理
function jiesuan_shengli_guanqia(_content)
	--控件可见性
	guanqia_jiesuan:setVisible(true);
	jingjichang_jiesuan:setVisible(false);
	kuafujingjichang_jiesuan:setVisible(false);
	daoju_jiesuan:setVisible(false);
	pingji:setVisible(false); --有评级,使用特效代替了，特效更炫
	kalinta_jiesuan:setVisible(false);
	shijieboss_jiesuan:setVisible(false);
	lianmengZZ_jiesuan:setVisible(false);
	lianmengFB_jiesuan:setVisible(false);
	shabakejiesuan:setVisible(false);
	yzwdh_jiesuan:setVisible(false);
	
	--数据
	mStar = _G.tonumber(_content["star"]);
	local heroExp = _G.tonumber(_content["heroExp"]);
	local teamExp = _G.tonumber(_content["teamExp"]);
	local money = _G.tonumber(_content["money"]);
	--local herosTab = _content["heros"];  --干掉不要了
	local items = _content["items"];

	for i=1, 5 do
		mGuanqiaRewardTab[i]:setVisible(false);
	end

	for i,v in _G.pairs(items) do
		if(i > 5) then
			break;
		end

		local itemId = v["itemId"];
		local count = v["count"];

		_G.print("itemId:"..itemId..", count:"..count);

		local itemBase = _G.ItemTable():getItemById(itemId);
		local photoId = itemBase.photoId;	
		local starLV = itemBase.startLv;
		local frameIconId = _G.getPinjieColor(starLV);
		local bgId = _G.getPinjieBackground(starLV);

		local rewardWidget = mGuanqiaRewardTab[i];
		 mGuanqiaRewardTab[i]:setUserString("id", itemId);
		local iconWidget =  _G.CTypeCast:findImageView(rewardWidget, "zdjs_shengli_icon_image_" .. i);
		local frameWidget = _G.CTypeCast:findImageView(rewardWidget, "zdjs_shengli_icon_frame_" .. i);
		local bgWidget = _G.CTypeCast:findImageView(rewardWidget, "zdjs_shengli_icon_bg_" .. i);
		local countWidget =  _G.CTypeCast:findTextBMFont(rewardWidget, "zdjs_shengli_icon_count_" .. i);

		rewardWidget:setVisible(true);
		iconWidget:loadTexture(photoId);
		frameWidget:loadTexture(frameIconId);
		bgWidget:loadTexture(bgId);
		countWidget:setString("x" .. count);
	end


	--通关数据处理
	curLevel_deal(mStar);
	mDestLevelId = guanqiaBusi(mFinishedBefore);	
	_G.GuanKaLevelTable():setCurLevelId(mDestLevelId);	 --_G.common_jiesuan_dealByEvent(win, mType, levelId, toGuanka);

	--jiesuan_shengli_star:setVisible(true);
	--jiesuan_shengli_star:loadTexture(""..mStarId[mStar], _G.Widget.PLIST); --星级图片

	_G.print("teamExp" .. teamExp .. ";money:" .. money);
	zdjs_guanqia_shengli_winPoint_num:setString("+" .. teamExp);
	zdjs_guanqia_shengli_daof_num:setString("+" .. money);

end

--武道会结算界面处理
function jiesuan_shengli_wudaohui(_content)
	--控件可见性
	guanqia_jiesuan:setVisible(false);
	jingjichang_jiesuan:setVisible(true);
	kuafujingjichang_jiesuan:setVisible(false);
	daoju_jiesuan:setVisible(false);
	pingji:setVisible(false); --没有评级
	kalinta_jiesuan:setVisible(false);
	shijieboss_jiesuan:setVisible(false);
	lianmengZZ_jiesuan:setVisible(false);
	lianmengFB_jiesuan:setVisible(false);
	shabakejiesuan:setVisible(false);
	yzwdh_jiesuan:setVisible(false);

	--数据处理
	local teamExp = _G.tonumber(_content["teamExp"]);
	local money = _G.tonumber(_content["money"])
	local playerTab = _content["players"];

	--玩家信息
	for k,v in _G.pairs(playerTab) do
		if k >= 3 then
			break;
		end

		local t= v["t"];
		if t >= 0 and t <= 1 then
		else
			break;
		end

		local icon= v["icon"];
		local iconFrame= v["iconFrame"];
		local lv= v["lv"];
		local prerank= v["prerank"];
		local currank= v["currank"];

		local iconWidget =  _G.CTypeCast:findImageView(rootNode, "zdjs_jjc_shengli_tx_" .. t);
		local kuangWidget = _G.CTypeCast:findImageView(rootNode, "zdjs_jjc_shengli_txKuang_" .. t);
		local rankWidget = _G.CTypeCast:findText(rootNode, "zdjs_jjc_shengli_rank_" .. t);
		local lvWidget = _G.CTypeCast:findTextBMFont(rootNode, "zdjs_jjc_shengli_lv_" .. t);

		--iconWidget:loadTexture(icon);
		--kuangWidget:loadTexture(iconFrame);
		if(currank <= 0) then
			rankWidget:setString(_G.TextManager():getText("wdh_norank"));
		else
			rankWidget:setString(currank);
		end
		lvWidget:setString("LV" .. lv);
	end
end


--精神时光屋/巴比迪飞船/英雄殿堂结算界面
function jiesuan_shengli_jingshenshiguanwu(_content)
    --控件可见性
	guanqia_jiesuan:setVisible(false);
	jingjichang_jiesuan:setVisible(false);
	kuafujingjichang_jiesuan:setVisible(false);
	daoju_jiesuan:setVisible(true);
	pingji:setVisible(false); --没有评级
	kalinta_jiesuan:setVisible(false);
	shijieboss_jiesuan:setVisible(false);
	lianmengZZ_jiesuan:setVisible(false);
	lianmengFB_jiesuan:setVisible(false);
	shabakejiesuan:setVisible(false);
	yzwdh_jiesuan:setVisible(false);

	local itemId = nil;
	--通关数据处理
	jiangliList:removeAllItems();
	
	local rewardTab = _content["awards"];
	for a,b in _G.pairs(rewardTab) do
   		local t = b["t"]
    	local v = b["v"]
    	local id = b["id"]
    	if id == nil then
    		id = 0
    	end

    	local moneyIcon = _G.wupinTypeIcon[t] -- 为nil说明是道具
    	local photoId;
    	local frameIcon;
    	local bgIcon;

    	if t == 4 then --道具
			itemId = b["id"]
			local itemBase = _G.ItemTable():getItemById(itemId);
			photoId = itemBase.photoId;	
			local starLv = itemBase.startLv;
			frameIcon = _G.getPinjieColor(starLv)
			bgIcon = _G.getPinjieBackground(starLv);

		elseif t == 5 then --英雄	
			--isBool = false;
			local start = b["s"];
			local itemId = b["v"]
			local heroData = _G.HeroTable():getItemById(itemId);
			v = b["n"];
			if heroData == nil then --表示是从转盘来的  ???
				itemId = b['id'];
				heroData = _G.HeroTable():getItemById(itemId);	
				start = b["start"]
				v = b["v"];
			end
			
			photoId = heroData.photoId;		
			frameIcon = _G.getPinjieColor(start);
			bgIcon = _G.getPinjieBackground(start);
				
		elseif t == 8 then --徽章
			photoId = _G.wupinTypeIcon[8];
			frameIcon =  _G.getPinjieColor(4);
			bgIcon = _G.getPinjieBackground(4);
		elseif t == 9 then  
			photoId = _G.wupinTypeIcon[9];
			frameIcon = _G.getPinjieColor(4);
			bgIcon = _G.getPinjieBackground(4);
		else
			_G.print("type isn't 4589");
			if moneyIcon == nil then
				_G.print("type error");
				moneyIcon = _G.wupinTypeIcon[0];
				id = 8717;
				t = 0;
			end

			photoId = moneyIcon;
			frameIcon = _G.getPinjieColor(5);
			bgIcon =  _G.getPinjieBackground(5);
		end

		local newLayout = mJiangliItemLayout:clone();
		jiangliList:pushBackCustomItem(newLayout);

		local item_background = _G.CTypeCast:findImageView(newLayout, "item_background");
		local jianli_item_icon = _G.CTypeCast:findImageView(newLayout, "jianli_item_icon");
		local item_kuang = _G.CTypeCast:findImageView(newLayout, "item_kuang");
		local jiangli_item_num = _G.CTypeCast:findText(newLayout, "jiangli_item_num");

		item_background:loadTexture(bgIcon);
		jianli_item_icon:loadTexture(photoId);
		item_kuang:loadTexture(frameIcon);
		jiangli_item_num:setString("x" .. _G.num_length_ctrl(v));
		item_kuang:setUserString("id", id);

	end

	jiangliList:jumpToTop();

	mStar = 3; --奇遇和精神时光屋统一用3星
end

function jiesuan_shengli_kuafujingjichang(_content)
	 --控件可见性
	guanqia_jiesuan:setVisible(false);
	jingjichang_jiesuan:setVisible(false);
	kuafujingjichang_jiesuan:setVisible(true);
	daoju_jiesuan:setVisible(false);
	pingji:setVisible(false); --没有评级
	kalinta_jiesuan:setVisible(false);
	shijieboss_jiesuan:setVisible(false);
	lianmengZZ_jiesuan:setVisible(false);
	lianmengFB_jiesuan:setVisible(false);
	shabakejiesuan:setVisible(false);
	yzwdh_jiesuan:setVisible(false);

	--local isWin = _content["isWin"];
	local money = _content["money"];
	local dsb = _content["dsb"];
	local count = _content["count"];
	local keepWinPoint = _content["keepWinPoint"];

	zdjs_zqzs_shengli_money:setString("+" .. money);
	zdjs_zqzs_shengli_dsb:setString("+" .. dsb);
	zdjs_zqzs_shengli_winPoint:setString("+" .. count);
	zdjs_zqzs_shengli_keepWinPoint:setString("+" .. keepWinPoint);

end

function jiesuan_shengli_kalinta(_content)
	 --控件可见性
	guanqia_jiesuan:setVisible(false);
	jingjichang_jiesuan:setVisible(false);
	kuafujingjichang_jiesuan:setVisible(false);
	daoju_jiesuan:setVisible(false);
	pingji:setVisible(false); --有评级,但是使用特效了，不用
	kalinta_jiesuan:setVisible(true);
	shijieboss_jiesuan:setVisible(false);	
	lianmengZZ_jiesuan:setVisible(false);
	lianmengFB_jiesuan:setVisible(false);
	shabakejiesuan:setVisible(false);
	yzwdh_jiesuan:setVisible(false);

	local itemId = nil;
	for i=1, 4 do
		mKalintaRewardTab[i]:setVisible(false);
	end

	mStar = _content["star"];
	local rewardTab = _content["awards"];
	for a,b in _G.pairs(rewardTab) do
		if(a > 4) then
			return;
		end

   		local t = b["t"]
    	local v = b["v"]
    	local id = b["id"]
    	if id == nil then
    		id = 0
    	end

    	local moneyIcon = _G.wupinTypeIcon[t] -- 为nil说明是道具
    	local photoId;
    	local frameIcon;
    	local bgIcon;

    	if t == 4 then --道具
			itemId = b["id"]
			local itemBase = _G.ItemTable():getItemById(itemId);
			photoId = itemBase.photoId;	
			local starLv = itemBase.startLv;
			frameIcon = _G.getPinjieColor(starLv)
			bgIcon = _G.getPinjieBackground(starLv);

		elseif t == 5 then --英雄	
			--isBool = false;
			local start = b["s"];
			itemId = b["v"]
			local heroData = _G.HeroTable():getItemById(itemId);
			v = b["n"];
			if heroData == nil then --表示是从转盘来的  ???
				itemId = b['id'];
				heroData = _G.HeroTable():getItemById(itemId);	
				start = b["start"]
				v = b["v"];
			end
			
			photoId = heroData.photoId;		
			frameIcon = _G.getPinjieColor(start);
			bgIcon = _G.getPinjieBackground(start);
				
		elseif t == 8 then --徽章
			photoId = _G.wupinTypeIcon[8];
			frameIcon =  _G.getPinjieColor(4);
			bgIcon = _G.getPinjieBackground(4);
			itemId = 8721;
		elseif t == 9 then  
			photoId = _G.wupinTypeIcon[4];
			frameIcon = _G.getPinjieColor(4);
			bgIcon = _G.getPinjieBackground(4);
			itemId = 8722;
		else
			_G.print("type isn't 4589");
			if moneyIcon == nil then
				_G.print("type error");
				moneyIcon = _G.wupinTypeIcon[0];
				id = 8717;
				t = 0;
			end

			photoId = moneyIcon;
			frameIcon = _G.getPinjieColor(5);
			bgIcon =  _G.getPinjieBackground(5);
		end

		local rewardWidget = mKalintaRewardTab[a];
		 mKalintaRewardTab[a]:setUserString("id", itemId);
		local iconWidget =  _G.CTypeCast:findImageView(rewardWidget, "kalinta_shengli_icon_image_" .. a);
		local frameWidget = _G.CTypeCast:findImageView(rewardWidget, "kalinta_shengli_icon_frame_" .. a);
		local bgWidget = _G.CTypeCast:findImageView(rewardWidget, "kalinta_shengli_icon_bg_" .. a);
		local countWidget =  _G.CTypeCast:findTextBMFont(rewardWidget, "kalinta_shengli_icon_count_" .. a);

		rewardWidget:setVisible(true);
		kalinta_guanqia_shengli_winPoint_num:setString("+" .. mStar);
		iconWidget:loadTexture(photoId);
		frameWidget:loadTexture(frameIcon);
		bgWidget:loadTexture(bgIcon);
		countWidget:setString("x" .. _G.num_length_ctrl(v));
	end


end

function jiesuan_shengli_shijieBoss(_content)
	--控件可见性
	guanqia_jiesuan:setVisible(false);
	jingjichang_jiesuan:setVisible(false);
	kuafujingjichang_jiesuan:setVisible(false);
	daoju_jiesuan:setVisible(false);
	pingji:setVisible(false); --有评级,但是使用特效了，不用
	kalinta_jiesuan:setVisible(false);
	lianmengZZ_jiesuan:setVisible(false);
	shijieboss_jiesuan:setVisible(true);
	lianmengFB_jiesuan:setVisible(false);
	shabakejiesuan:setVisible(false);
	yzwdh_jiesuan:setVisible(false);

	local itemId = nil;
	local damage = _content["damage"];
	local money = _content["peaceHz"];  
	local items = _content["item"]; 
	local isKillBoss = _content["isKillBoss"];  --o:非补刀  1：补刀
	if(isKillBoss == 0) then 
		shijieboss_succed:setVisible(false);
		shijieboss_failed:setVisible(true);
		shijieboss_failed_damage:setString(damage);
		shijieboss_failed_money:setString(money);
	else
		shijieboss_succed:setVisible(true);
		shijieboss_failed:setVisible(false);
		shijieboss_succed_damage:setString(damage);
		shijieboss_succed_money:setString(money);
	end

	for i=1, 3 do
		mShijieBossRewardTab[i]:setVisible(false);
	end

	for j=1, 3 do
		mShijieBossRandomRewardTab[j]:setVisible(false);
	end

	for a,b in _G.pairs(items) do
		if(a > 3) then
			return;
		end

   		local t = b["t"]
    	local v = b["v"]
    	local id = b["id"]
    	if id == nil then
    		id = 0
    	end

    	local moneyIcon = _G.wupinTypeIcon[t] -- 为nil说明是道具
    	local photoId;
    	local frameIcon;
    	local bgIcon;

    	if t == 4 then --道具
			itemId = b["id"]
			local itemBase = _G.ItemTable():getItemById(itemId);
			photoId = itemBase.photoId;	
			local starLv = itemBase.startLv;
			frameIcon = _G.getPinjieColor(starLv)
			bgIcon = _G.getPinjieBackground(starLv);
		elseif t == 8 then --徽章
			photoId = _G.wupinTypeIcon[8];
			frameIcon =  _G.getPinjieColor(4);
			bgIcon = _G.getPinjieBackground(4);
			itemId = 8721;
		elseif t == 9 then  
			photoId = _G.wupinTypeIcon[4];
			frameIcon = _G.getPinjieColor(4);
			bgIcon = _G.getPinjieBackground(4);
			itemId = 8722;
		else
			_G.print("type isn't 4589");
			if moneyIcon == nil then
				_G.print("type error");
				moneyIcon = _G.wupinTypeIcon[0];
				id = 8717;
				t = 0;
			end

			photoId = moneyIcon;
			frameIcon = _G.getPinjieColor(5);
			bgIcon =  _G.getPinjieBackground(5);
		end

		if(isKillBoss == 0) then
			local rewardWidget = mShijieBossRandomRewardTab[a];
			 mShijieBossRandomRewardTab[a]:setUserString("id", id);
			local iconWidget =  _G.CTypeCast:findImageView(rewardWidget, "sjboss_failed_icon_image_".. a);
			local frameWidget = _G.CTypeCast:findImageView(rewardWidget, "sjboss_failed_icon_frame_" .. a);
			local bgWidget = _G.CTypeCast:findImageView(rewardWidget, "sjboss_failed_icon_bg_" .. a);
			local countWidget =  _G.CTypeCast:findTextBMFont(rewardWidget, "sjboss_failed_icon_count_" .. a);

			rewardWidget:setVisible(true);
			iconWidget:loadTexture(photoId);
			frameWidget:loadTexture(frameIcon);
			bgWidget:loadTexture(bgIcon);
			countWidget:setString("x" .. _G.num_length_ctrl(v));
		else
			local rewardWidget = mShijieBossRewardTab[a];
			mShijieBossRewardTab[a]:setUserString("id", id);
			local iconWidget =  _G.CTypeCast:findImageView(rewardWidget, "sjboss_shengli_icon_image_".. a);
			local frameWidget = _G.CTypeCast:findImageView(rewardWidget, "sjboss_shengli_icon_frame_" .. a);
			local bgWidget = _G.CTypeCast:findImageView(rewardWidget, "sjboss_shengli_icon_bg_" .. a);
			local countWidget =  _G.CTypeCast:findTextBMFont(rewardWidget, "sjboss_shengli_icon_count_" .. a);

			rewardWidget:setVisible(true);
			iconWidget:loadTexture(photoId);
			frameWidget:loadTexture(frameIcon);
			bgWidget:loadTexture(bgIcon);
			countWidget:setString("x" .. _G.num_length_ctrl(v));
		end
	end
end

function jiesuan_shengli_lianmeng(_content)
	guanqia_jiesuan:setVisible(false);
	jingjichang_jiesuan:setVisible(false);
	kuafujingjichang_jiesuan:setVisible(false);
	daoju_jiesuan:setVisible(false);
	pingji:setVisible(false); --有评级,使用特效代替了，特效更炫
	kalinta_jiesuan:setVisible(false);
	shijieboss_jiesuan:setVisible(false);
	pingji:setVisible(true);
	lmzz_win_tips:setVisible(false);
	lianmengFB_jiesuan:setVisible(false);
	shabakejiesuan:setVisible(false);
	yzwdh_jiesuan:setVisible(false);

	local itemId = nil;
	local isUseful = _content["type"];  --0 挑战无效  1 挑战正常  2 无需挑战直接胜利
	local stepType = _content["stepType"]
	if stepType == 0 then 	--初赛
		lianmengZZ_jiesuan:setVisible(true);
		lmzz_score_panel:setVisible(true)
		--lianmengZZ_jiesuan_2:setVisible(false);
	elseif stepType == 1 then  --决赛
		--lianmengZZ_jiesuan_2:setVisible(true);
		lmzz_score_panel:setVisible(false)
		lianmengZZ_jiesuan:setVisible(true);
	end	
	if(isUseful == 0) then
		--lianmengZZ_jiesuan_2:setVisible(false);
		lianmengZZ_jiesuan:setVisible(false);
		--lianmeng_overtimeTips:setVisible(true);
		
	elseif(isUseful == 1 or isUseful == 2) then
		if(isUseful == 2) then
			--直接胜利有什么特殊处理吗？？  奖励应该和正常的一样吧
			lmzz_win_tips:setVisible(true)
		end
		
		
		--lianmeng_overtimeTips:setVisible(true);
	
		local score = _content["score"];
		local devote = _content["devote"];
		lmzz_succed_score:setString(score)
		lmzz_succed_devote:setString(devote)
		local rewardTab = _content["randomAwards"];
		for i=1,5 do
			mLianmengRewardTab[i]:setVisible(true);
		end	
		for i= #rewardTab,5 do 
			mLianmengRewardTab[i]:setVisible(false);
		end	
		for a,b in _G.pairs(rewardTab) do
			if(a > 6) then
				return;
			end

	   		local t = b["t"]
	    	local v = b["v"]
	    	local id = b["id"]
	    	if id == nil then
	    		id = 0
	    	end

	    	local moneyIcon = _G.wupinTypeIcon[t] -- 为nil说明是道具
	    	local photoId;
	    	local frameIcon;
	    	local bgIcon;

	    	if t == 4 then --道具
				itemId = b["id"]
				local itemBase = _G.ItemTable():getItemById(itemId);
				photoId = itemBase.photoId;	
				local starLv = itemBase.startLv;
				frameIcon = _G.getPinjieColor(starLv)
				bgIcon = _G.getPinjieBackground(starLv);

			elseif t == 5 then --英雄	
				--isBool = false;
				local start = b["s"];
				itemId = b["v"]
				local heroData = _G.HeroTable():getItemById(itemId);
				v = b["n"];
				if heroData == nil then --表示是从转盘来的  ???
					itemId = b['id'];
					heroData = _G.HeroTable():getItemById(itemId);	
					start = b["start"]
					v = b["v"];
				end
				
				photoId = heroData.photoId;		
				frameIcon = _G.getPinjieColor(start);
				bgIcon = _G.getPinjieBackground(start);
					
			elseif t == 8 then --徽章
				photoId = _G.wupinTypeIcon[8];
				frameIcon =  _G.getPinjieColor(4);
				bgIcon = _G.getPinjieBackground(4);
				itemId = 8721;
			elseif t == 9 then  
				photoId = _G.wupinTypeIcon[4];
				frameIcon = _G.getPinjieColor(4);
				bgIcon = _G.getPinjieBackground(4);
				itemId = 8722;
			else
				_G.print("type isn't 4589");
				if moneyIcon == nil then
					_G.print("type error");
					moneyIcon = _G.wupinTypeIcon[0];
					id = 8717;
					t = 0;
				end

				photoId = moneyIcon;
				frameIcon = _G.getPinjieColor(5);
				bgIcon =  _G.getPinjieBackground(5);
			end

			local rewardWidget = mLianmengRewardTab[a];
			_G.print("==========================================itemId"..itemId)
			 mLianmengRewardTab[a]:setUserString("id", itemId);
			local iconWidget =  _G.CTypeCast:findImageView(rewardWidget, "lmzz_shengli_icon_image_" .. a);
			local frameWidget = _G.CTypeCast:findImageView(rewardWidget, "lmzz_shengli_icon_frame_" .. a);
			local bgWidget = _G.CTypeCast:findImageView(rewardWidget, "lmzz_shengli_icon_bg_" .. a);
			local countWidget =  _G.CTypeCast:findTextBMFont(rewardWidget, "lmzz_shengli_icon_count_" .. a);

			rewardWidget:setVisible(true);
			kalinta_guanqia_shengli_winPoint_num:setString("+" .. mStar);
			iconWidget:loadTexture(photoId);
			frameWidget:loadTexture(frameIcon);
			bgWidget:loadTexture(bgIcon);
			countWidget:setString("x" .. _G.num_length_ctrl(v));
		end
	end
end

function jiesuan_shengli_lianmengFuben(_content)
	guanqia_jiesuan:setVisible(false);
	jingjichang_jiesuan:setVisible(false);
	kuafujingjichang_jiesuan:setVisible(false);
	daoju_jiesuan:setVisible(false);
	pingji:setVisible(true); --有评级,但是使用特效了，不用
	kalinta_jiesuan:setVisible(false);
	lianmengZZ_jiesuan:setVisible(false);
	shijieboss_jiesuan:setVisible(false);
	lianmengFB_jiesuan:setVisible(true);
	shabakejiesuan:setVisible(false);
	yzwdh_jiesuan:setVisible(false);

	local itemId = nil;
	local damage = _content["damage"];
	lmfb_succed_damage:setString(damage);

	local rewardTab = _content["awards"];
	for i=1,3 do
		mLianmengfbRewardTab[i]:setVisible(true);
	end	
	for i= #rewardTab,3 do 
		mLianmengfbRewardTab[i]:setVisible(false);
	end	
	for a,b in _G.pairs(rewardTab) do
		if(a > 3) then
			return;
		end

   		local t = b["t"]
    	local v = b["v"]
    	local id = b["id"]
    	if id == nil then
    		id = 0
    	end

    	local moneyIcon = _G.wupinTypeIcon[t] -- 为nil说明是道具
    	local photoId;
    	local frameIcon;
    	local bgIcon;

    	if t == 4 then --道具
			itemId = b["id"]
			local itemBase = _G.ItemTable():getItemById(itemId);
			photoId = itemBase.photoId;	
			local starLv = itemBase.startLv;
			frameIcon = _G.getPinjieColor(starLv)
			bgIcon = _G.getPinjieBackground(starLv);

		elseif t == 5 then --英雄	
			--isBool = false;
			local start = b["s"];
			itemId = b["v"]
			local heroData = _G.HeroTable():getItemById(itemId);
			v = b["n"];
			if heroData == nil then --表示是从转盘来的  ???
				itemId = b['id'];
				heroData = _G.HeroTable():getItemById(itemId);	
				start = b["start"]
				v = b["v"];
			end
			
			photoId = heroData.photoId;		
			frameIcon = _G.getPinjieColor(start);
			bgIcon = _G.getPinjieBackground(start);
				
		elseif t == 8 then --徽章
			photoId = _G.wupinTypeIcon[8];
			frameIcon =  _G.getPinjieColor(4);
			bgIcon = _G.getPinjieBackground(4);
			itemId = 8721;
		elseif t == 9 then  
			photoId = _G.wupinTypeIcon[4];
			frameIcon = _G.getPinjieColor(4);
			bgIcon = _G.getPinjieBackground(4);
			itemId = 8722;
		elseif t == 10 then
			itemId = 8772;
			photoId = _G.ItemTable():getItemById(itemId).photoId;
			frameIcon = _G.getPinjieColor(4);
			bgIcon = _G.getPinjieBackground(4);
		else
			_G.print("type isn't 4589");
			if moneyIcon == nil then
				_G.print("type error");
				moneyIcon = _G.wupinTypeIcon[0];
				id = 8717;
				t = 0;
			end

			photoId = moneyIcon;
			frameIcon = _G.getPinjieColor(5);
			bgIcon =  _G.getPinjieBackground(5);
		end

		local rewardWidget = mLianmengfbRewardTab[a];
		 mLianmengfbRewardTab[a]:setUserString("id", itemId);
		local iconWidget =  _G.CTypeCast:findImageView(rewardWidget, "lmfb_shengli_icon_image_" .. a);
		local frameWidget = _G.CTypeCast:findImageView(rewardWidget, "lmfb_shengli_icon_frame_" .. a);
		local bgWidget = _G.CTypeCast:findImageView(rewardWidget, "lmfb_shengli_icon_bg_" .. a);
		local countWidget =  _G.CTypeCast:findTextBMFont(rewardWidget, "lmfb_shengli_icon_count_" .. a);

		rewardWidget:setVisible(true);
		iconWidget:loadTexture(photoId);
		frameWidget:loadTexture(frameIcon);
		bgWidget:loadTexture(bgIcon);
		countWidget:setString("x" .. _G.num_length_ctrl(v));
	end

end

function jiesuan_shengli_hongchoujunyaosai(_content)
	guanqia_jiesuan:setVisible(false);
	jingjichang_jiesuan:setVisible(false);
	kuafujingjichang_jiesuan:setVisible(false);
	daoju_jiesuan:setVisible(false);
	pingji:setVisible(false); --有评级,使用特效代替了，特效更炫
	kalinta_jiesuan:setVisible(false);
	shijieboss_jiesuan:setVisible(false);
	lmzz_win_tips:setVisible(false);
	lianmengFB_jiesuan:setVisible(false);
	lianmengZZ_jiesuan:setVisible(false);
	shabakejiesuan:setVisible(true);
	yzwdh_jiesuan:setVisible(false);

	local money = _content["money"];
	local score = _content["score"];
	sbk_money:setString("+" .. money);
	sbk_score:setString("+" .. score);
end

function jiesuan_shengli_yuzhouwudaohui(_content)
	guanqia_jiesuan:setVisible(false);
	jingjichang_jiesuan:setVisible(false);
	kuafujingjichang_jiesuan:setVisible(false);
	daoju_jiesuan:setVisible(false);
	pingji:setVisible(false); --有评级,使用特效代替了，特效更炫
	kalinta_jiesuan:setVisible(false);
	shijieboss_jiesuan:setVisible(false);
	lmzz_win_tips:setVisible(false);
	lianmengFB_jiesuan:setVisible(false);
	lianmengZZ_jiesuan:setVisible(false);
	shabakejiesuan:setVisible(false);
	yzwdh_jiesuan:setVisible(true);
	
	local heros = _content["heros"]
	local reward = _content["reward"]
	
	local curHero_tab = {}
	for i = 1,5 do
		curHero_tab[i] = {}
		curHero_tab[i].panel = _G.CTypeCast:findLayout(yzwdh_jiesuan, "yzwdh_shengli_iconPanel_"..i)
		curHero_tab[i].bg = _G.CTypeCast:findImageView(yzwdh_jiesuan, "yzwdh_shengli_icon_bg_"..i)
		curHero_tab[i].frame = _G.CTypeCast:findImageView(yzwdh_jiesuan, "yzwdh_shengli_icon_frame_"..i)
		curHero_tab[i].image = _G.CTypeCast:findImageView(yzwdh_jiesuan, "yzwdh_shengli_icon_image_"..i)
		curHero_tab[i].hp = _G.CTypeCast:findLoadingBar(yzwdh_jiesuan, "yzwdh_shengli_hp_"..i)
		curHero_tab[i].panel:setVisible(false)
	end
	for k,v in _G.pairs(reward) do
		local num = v["v"]
		yzwdh_guanqia_shengli_winPoint_num:setString(""..num)
	end
	
	for k,v in _G.pairs(heros) do
		curHero_tab[k].panel:setVisible(true)
		
		local heroHead = v["heroHead"]
		local star = v["star"]
		local maxHp = _G.tonumber(""..v["maxHp"])
		local currentHp = v["currentHp"]
		local heroId = v["heroId"]
		
		_G.print("maxHp:"..maxHp)
		_G.print("currentHp:"..currentHp)
		
		curHero_tab[k].bg:loadTexture(_G.getPinjieBackground(star));
		curHero_tab[k].frame:loadTexture(_G.getPinjieColor(star));
		curHero_tab[k].image:loadTexture(heroHead);
		if currentHp == -1 then
			curHero_tab[k].hp:setPercent(100)
		else
			curHero_tab[k].hp:setPercent(currentHp*100/maxHp)
		end
		if currentHp == 0 then
			curHero_tab[k].panel:setColor(_G.Color3B.GRAY)
		else
			curHero_tab[k].panel:setColor(_G.Color3B.WHITE)
		end
	end
end
