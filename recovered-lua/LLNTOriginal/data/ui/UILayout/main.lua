local rootNode = nil;
local paramArry = {};
local size = nil;
local scrollviewPos = nil;
local isFirstOpen = 1; --第一次进入游戏主界面的标志
local isFirstnum = 0;

local mOpenTipTab = {};

local mTaskTab = {}; --成就活动三个控件   
local mTaskState = {} --成就控件的状态，决定是否可见

local mRedPointTab = {};
local xianshi1 = 0;
local xshd1 = 0;

local liebao = 0;
local vipBtnShow = 1;
local mEffIndex = 1;
local mEffAry = {};
local mEffWidget = {};
local mEffNum = 6;
local xiaozhushou_text = "";
local xiaozhushou_arr = {};
local mTypeIcon = {};

local lt_RichText = nil; --聊天弹窗
local mAction; --呼吸燈動畫
local mBiangqiangAction; --變强動畫
local bianQiangArry = {}; --變强控件
local mOpenTipsArry = {};
local bianqiangImgArr = {}
local mBianqiangShow = false;
local mFuwenRedPoint = false;
local mXiulianRedPoint = false;

local menu = nil
local lt_layout = nil
local leftButtom = nil
local touxiang = nil
local leftLayoutTab = {}

local huodong_panel = nil
local btn_libao_198 = nil
local btn_libao_50 = nil
local chong_Btn = nil
local shouchong_Btn = nil
local guanqia = nil
local xitonggonggao = nil
local rightLayoutTab = {}
local btn_skxld_redpoint = nil ;
--好友
local btn_friendsys = nil
local friendAni = nil

local mWanfaAction; --玩法动画
local mWanfaBtnOpenLv = {}; --玩法开启等级
local mWanfaActionShow = false; --玩法动画

local wanFaArry = {}; 
local wanfaImgArr = {}

local isChooseTheme = 0

function init()
		--小助手
	xiaozhushou_arr[1] = "duiwu-0";--队伍强化									
	xiaozhushou_arr[2] = "niudan-0";--扭蛋抽奖
	xiaozhushou_arr[3] = "chengjiu-0";--完成奖励
	xiaozhushou_arr[4] = "renwu-0";--活动renwu-
	xiaozhushou_arr[5] = "maoxian-0";--冒险
	xiaozhushou_arr[6] = "dianjinshou-0";--点金手
	xiaozhushou_arr[7] = "xingqiu1-0";--星球守卫有空位
	xiaozhushou_arr[8] = "xingqiu2-0";--星球守卫可领取
	xiaozhushou_arr[9] = "huodong-0";--活动
	xiaozhushou_arr[10] = "ronglu-0";--熔炉
	uuid = _G.UserManager():getUuid();
	rootNode = this:getLayout();
	-- Chi con MOT cuong hoan 7 ngay: an ca 2 nut loai 2 / loai 3
	local qitian_Btn_2_hide = _G.CTypeCast:findButton(rootNode, "qitian_Btn_2");
	if qitian_Btn_2_hide then qitian_Btn_2_hide:setVisible(false) end
	local qitian_Btn_3_hide = _G.CTypeCast:findButton(rootNode, "qitian_Btn_3");
	if qitian_Btn_3_hide then qitian_Btn_3_hide:setVisible(false) end
	-- An tinh nang nap lan dau
	-- NAP LAN DAU: DA TAT theo yeu cau. Code mo man nap duoc giu o onClick (bi comment).
	local shouchong_Btn_hide = _G.CTypeCast:findButton(rootNode, "shouchong_Btn");
	if shouchong_Btn_hide then shouchong_Btn_hide:setVisible(false) end
	local action = this:getActionTimeline();
	mAction = action:clone();
	btn_zlpg:runAction(mAction);

	
	bianQiangArry[1] = btn_servant;
	bianQiangArry[2] = btn_xiaohuoban;
	bianQiangArry[3] = btn_xiulian;
	bianQiangArry[4] = btn_fuwen;
	bianQiangArry[5] = btn_crystal;
	bianQiangArry[6] = btn_zhuansheng;

	mBiangqiangAction = action:clone();
	biangqiangActionPanel:runAction(mBiangqiangAction);
	
	mWanfaBtnOpenLv[1] = _G.SKXLD_OPEN_LV_MIX
	mWanfaBtnOpenLv[2] = _G.SYS_OPENLV_WORLDMATCH
	
	mWanfaAction = action:clone();
	wanfaActionPanel:runAction(mWanfaAction);

	for i=1, #bianQiangArry * 2 do
		bianqiangImgArr[i] = _G.CTypeCast:findImageView(rootNode, "imgbian"..i)
	end

	wanFaArry[1] = btn_qa;
	wanFaArry[2] = btn_shikongxunluodui;
	wanFaArry[3] = btn_worldmatch;
	wanFaArry[4] = btn_hatch;

	for i=1, #wanFaArry * 2 do
		wanfaImgArr[i] = _G.CTypeCast:findImageView(rootNode, "imgwanfa"..i)
	end
	
	size = rootNode:getContentSize();
	_G.print("scrollView size width:" .. size.width, "; height:" .. size.height);

	mTypeIcon[0] = "8084";
	mTypeIcon[1] = "8082";
	mTypeIcon[2] = "8083";

	paramArry.bg = {};
	paramArry.bg[1] = farSeaBg;
	paramArry.bg[2] = nearSeaBg;
	paramArry.bg[3] = cityBg;
	paramArry.bg[4] = treeBg;

	local skyWidth = testScrollView:getInnerContainerSize().width; --skyBg:getContentSize().width;
	local farSeaWidth = farSeaBg:getContentSize().width;
	local nearSeaWidth = nearSeaBg:getContentSize().width;
	local cityWidth = cityBg:getContentSize().width;
	local treeWidth = treeBg:getContentSize().width;

	paramArry.ratioy = 0;  --y方向不动
	paramArry.ratiox = {};
	paramArry.ratiox[1] = (farSeaWidth - size.width) / (skyWidth - size.width);  --（背景图1宽 - 图层宽） / （背景图2宽 - 图层宽）
	paramArry.ratiox[2] = (nearSeaWidth - size.width) / (skyWidth - size.width); 
	paramArry.ratiox[3] = (cityWidth - size.width) / (skyWidth - size.width); 
	paramArry.ratiox[4] = (treeWidth - size.width) / (skyWidth - size.width); 
	
	btn_friendsys = _G.CTypeCast:findButton(rootNode, "btn_friendsys");

	--入口开放设置
	local mOpenArenaTab = {};
	mOpenArenaTab[1] = _G.SYS_OPENLV_ARENA;
	mOpenArenaTab[2] = wudaohui;
	mOpenArenaTab[3] = wudaohui_tip;

	local mOpenSpaceTab = {};
	mOpenSpaceTab[1] = _G.SYS_OPENLV_SPACE;
	mOpenSpaceTab[2] = btn_fuben;
	mOpenSpaceTab[3] = nil;

	local mOpenMineTab = {};   --星球守卫
	mOpenMineTab[1] = _G.SYS_OPENLV_MINE;
	mOpenMineTab[2] = zhujiemian_xingqiushouwei;
	mOpenMineTab[3] =  xingqiushouwei_tip;
	
	local mOpenRiskTab = {};  --探索
	mOpenRiskTab[1] = _G.SYS_OPENLV_RISK;
	mOpenRiskTab[2] = tansuo;
	mOpenRiskTab[3] = tansuo_tip;

	local mOpenKFJJTab = {};
	mOpenKFJJTab[1] = _G.SYS_OPENLV_KING;
	mOpenKFJJTab[2] = kuafujingji;
	mOpenKFJJTab[3] = kuafujingji_tip;

	local mOpenRuneTab = {}; 
	mOpenRuneTab[1] = _G.SYS_OPENLV_RUNE;
	mOpenRuneTab[2] = btn_fuwen;
	mOpenRuneTab[3] = nil;

	local mOpenPartnerTab = {}; 
	mOpenPartnerTab[1] = _G.SYS_OPENLV_PARTNER;
	mOpenPartnerTab[2] = btn_xiaohuoban;
	mOpenPartnerTab[3] = nil;

	local mOpenLimitedPartnerTab = {}; 
	mOpenLimitedPartnerTab[1] = _G.SYS_OPENLV_LIMITED_PARTNER;
	mOpenLimitedPartnerTab[2] = xianshi_Btn;
	mOpenLimitedPartnerTab[3] = nil;

	local mOpenRebirthTab = {}; 
	mOpenRebirthTab[1] = _G.SYS_OPENLV_REBIRTH;
	mOpenRebirthTab[2] = btn_zhuansheng;
	mOpenRebirthTab[3] = nil;

	local mOpenHandbookTab = {}; 
	mOpenHandbookTab[1] = _G.SYS_OPENLV_HANDBOOK;
	mOpenHandbookTab[2] = btn_tujian;
	mOpenHandbookTab[3] = nil;
	
	local mOpenChatTab = {}; 
	mOpenChatTab[1] = 1; --1级 约等于常驻，哈哈 以防将来改需求
	mOpenChatTab[2] = chat;
	mOpenChatTab[3] = nil;

	local mOpenXSHDTab = {};
	mOpenXSHDTab[1] = _G.SYS_OPENLV_XSHD;
	mOpenXSHDTab[2] = xshd_Btn;
	mOpenXSHDTab[3] = nil;

	local mOpenGonghuiTab = {};
	mOpenGonghuiTab[1] = _G.SYS_OPENLV_ALLIANCE;
	mOpenGonghuiTab[2] = gonghui;
	mOpenGonghuiTab[3] = gonghui_tip;

	local mOpenXiulianTab = {};
	mOpenXiulianTab[1] = _G.SYS_OPENLV_HEROTRAIN;
	mOpenXiulianTab[2] = btn_xiulian;
	mOpenXiulianTab[3] = nil;

	local mOpenXiulianshiTab = {};
	mOpenXiulianshiTab[1] = _G.SYS_OPENLV_HEROTRAIN;
	mOpenXiulianshiTab[2] = xiulianshi;
	mOpenXiulianshiTab[3] = xiulianshi_tip;

	local mOpenServantTab = {};
	mOpenServantTab[1] = _G.SYS_OPENLV_SERVANT;
	mOpenServantTab[2] = btn_servant;
	mOpenServantTab[3] = nil;

	local mOpenBianqiangTab = {}; --变强按钮
	mOpenBianqiangTab[1] = _G.SYS_OPENLV_BIANGQIANG;
	mOpenBianqiangTab[2] = bianqiang_btn;
	mOpenBianqiangTab[3] = nil;
	
	local mOpenFriendsysTab = {}; --好友
	mOpenFriendsysTab[1] = _G.SYS_OPENLV_FRIEND;
	mOpenFriendsysTab[2] = btn_friendsys;
	mOpenFriendsysTab[3] = nil;
	
	
	local mOpenCrystalTab = {}; --纯晶
	mOpenCrystalTab[1] = _G.SYS_OPENLV_CRYSTAL;
	mOpenCrystalTab[2] = btn_crystal
	mOpenCrystalTab[3] = nil;
	
	local mOpenYuzhouwuidaohuiTab = {}; --宇宙武道会按钮
	mOpenYuzhouwuidaohuiTab[1] = _G.SYS_OPENLV_YUZHOUWUDAOHUI;
	mOpenYuzhouwuidaohuiTab[2] = nil;
	mOpenYuzhouwuidaohuiTab[3] = nil;
	
	local mOpenShikongxunluoduiTab = {}; --时空巡逻队按钮
	mOpenShikongxunluoduiTab[1] = _G.SKXLD_OPEN_LV_MIX;
	mOpenShikongxunluoduiTab[2] = btn_shikongxunluodui;
	mOpenShikongxunluoduiTab[3] = nil;

	local mOpenHeroTab = {}; --精灵界面
	mOpenHeroTab[1] = _G.SYS_OPENLV_HERO;
	mOpenHeroTab[2] = btn_hero
	mOpenHeroTab[3] = nil;

	local mOpenWorldMatchTab = {}; --世界锦标赛
	mOpenWorldMatchTab[1] = _G.SYS_OPENLV_WORLDMATCH;
	mOpenWorldMatchTab[2] = btn_worldmatch;
	mOpenWorldMatchTab[3] = nil;
	
	local mOpenWanfaTab = {}; --玩法按钮
	mOpenWanfaTab[1] = _G.SYS_OPENLV_QA;
	mOpenWanfaTab[2] = btn_wanfa;
	mOpenWanfaTab[3] = nil;

	local mOpenQATab = {}; --知识问答
	mOpenQATab[1] = _G.SYS_OPENLV_QA;
	mOpenQATab[2] = btn_qa
	mOpenQATab[3] = nil;

	local mOpenCarnieTab = {}; --游乐场
	mOpenCarnieTab[1] = _G.SYS_OPENLV_CARNIE;
	mOpenCarnieTab[2] = btn_carnie
	mOpenCarnieTab[3] = nil;
	
	local mOpenHatchTab = {}; --孵化
	mOpenHatchTab[1] = _G.SYS_OPENLV_HATCH;
	mOpenHatchTab[2] = btn_hatch
	mOpenHatchTab[3] = nil;

	_G.table.insert(mOpenTipTab, mOpenArenaTab);
	_G.table.insert(mOpenTipTab, mOpenSpaceTab);
	_G.table.insert(mOpenTipTab, mOpenMineTab);
	_G.table.insert(mOpenTipTab, mOpenRiskTab);
	_G.table.insert(mOpenTipTab, mOpenKFJJTab);
	_G.table.insert(mOpenTipTab, mOpenRuneTab);
	_G.table.insert(mOpenTipTab, mOpenPartnerTab);
	_G.table.insert(mOpenTipTab, mOpenLimitedPartnerTab);
	_G.table.insert(mOpenTipTab, mOpenRebirthTab);
	_G.table.insert(mOpenTipTab, mOpenHandbookTab);
	_G.table.insert(mOpenTipTab, mOpenChatTab);
	_G.table.insert(mOpenTipTab, mOpenXSHDTab);
	_G.table.insert(mOpenTipTab, mOpenGonghuiTab);
	_G.table.insert(mOpenTipTab, mOpenXiulianTab);
	_G.table.insert(mOpenTipTab, mOpenXiulianshiTab);
	_G.table.insert(mOpenTipTab, mOpenServantTab);
	_G.table.insert(mOpenTipTab, mOpenBianqiangTab);
	_G.table.insert(mOpenTipTab, mOpenShikongxunluoduiTab);
	_G.table.insert(mOpenTipTab, mOpenFriendsysTab);
	_G.table.insert(mOpenTipTab, mOpenCrystalTab);
	_G.table.insert(mOpenTipTab, mOpenHeroTab);
	_G.table.insert(mOpenTipTab, mOpenWorldMatchTab);
	_G.table.insert(mOpenTipTab, mOpenWanfaTab);
	_G.table.insert(mOpenTipTab, mOpenQATab);
	_G.table.insert(mOpenTipTab, mOpenCarnieTab);
	_G.table.insert(mOpenTipTab, mOpenHatchTab);

	--七天活动入口控件
	mTaskTab[1] = qitian_Btn;
	mTaskTab[2] = xshd_Btn;
	mTaskTab[3] = xianshi_Btn;
	mTaskTab[4] = viplibao_Btn; --viplibao_Btn;  @jt 原来是红点和入口一起显示的，现在改成入口常驻（全部用完隐藏）
	-- 2 nut nay CHI co trong layout ban Viet (main.json ban en khong co) -> phai kiem nil,
	-- khong thi mTaskTab[5] = nil roi setVisible() la loi Lua.
	if qitian_Btn_2 then mTaskTab[5] = qitian_Btn_2 end	-- hoat dong 7 ngay loai 2
	if qitian_Btn_3 then mTaskTab[6] = qitian_Btn_3 end	-- hoat dong 7 ngay loai 3
    
	
	mTaskState[1] = "1-0";  --1：常驻 0：时隐时现  计算右侧控件位置
	mTaskState[2] = "2-0";
	mTaskState[3] = "3-0";
	mTaskState[4] = "4-0";
	mTaskState[5] = "5-0";	-- DA BO: chi con 1 cuong hoan 7 ngay (loai 2 an)
	mTaskState[6] = "6-0";	-- DA BO: loai 3 an (main_show_check khong duoc hien lai)

	--redpoint 
	mRedPointTab[0] = zhujiemian_jiangli_Btn_redpoint;			--任务
	mRedPointTab[1] = huodong_Btn_redpoint;						--扭蛋
	mRedPointTab[2] = youxiang_redpoint;						--邮件
	mRedPointTab[3] = huodong_Btn_redpoint;						--活动
	mRedPointTab[4] = btn_fuben_redpoint;						--副本
	mRedPointTab[5] = btn_niudan_redpoint;						--扭蛋
	mRedPointTab[6] = btn_beibao_redpoint;						--背包
	mRedPointTab[7] = zhujiemian_xingqiushouwei_redpoint;		--守矿
	mRedPointTab[8] = tansuo_redpoint;							--探索
	mRedPointTab[9] = wudaohui_redPoint;						--武道会
	mRedPointTab[10] = xianshi_Btn;								--限时伙伴
	mRedPointTab[11] = xshd_Btn;								--特惠
	mRedPointTab[12] = btn_xiaohuoban_redpoint;					--小伙伴
	mRedPointTab[13] = btn_zhuanshen_redpoint;					--转生
	mRedPointTab[14] = btn_team_redpoint;						--队伍
 	mRedPointTab[15] = viplibao_Btn_redpoint;					--vip礼包
	mRedPointTab[16] = chat_redpoint;							--聊天
	mRedPointTab[17] = xiaozhushou_Btn_redpoint;				--小助手
	mRedPointTab[18] = tansuo_redpoint;						    --点金手
	mRedPointTab[19] = ronglu_redpoint;							--熔炉
	mRedPointTab[20] = btn_fuben_redpoint;						--
	mRedPointTab[21] = btn_fuwen_redpoint;                      --符文
    mRedPointTab[22] = qitian_Btn_redpoint;                     --七天新手
    mRedPointTab[23] = btn_xiulian_redpoint;  					--修炼
    mRedPointTab[24] = zuiqiangwangzhe_redpoint;  			    --膜拜
    mRedPointTab[25] = libao50_redpoint;  					    --50元礼包
    mRedPointTab[26] = libao198_redpoint;				        --198元礼包
	mRedPointTab[27] = btn_tujian_redpoint;				        --图鉴
	mRedPointTab[28] = btn_servant_redPoint;			        --女仆/人造人红点
	mRedPointTab[29] = btn_bianqiang_redPoint;					--變强紅點
	mRedPointTab[30] = btn_zhuansheng_redpoint;					--转生红点
	mRedPointTab[31] = zhuanpan_Btn_redpoint;					--fanBeiZhuanPan红点
	mRedPointTab[32] = xsms_Btn_redpoint;					    --xianshimiaosha红点
	mRedPointTab[33] = bwzc_Btn_redpoint;                       --百万招财红点
	mRedPointTab[34] = btn_friendsys_redpoint;					--好友红点
	mRedPointTab[35] = btn_hatch_redpoint;						--孵化系统红点
	mRedPointTab[36] = btn_guaguale_redpoint;					--戳戳乐红点
	--mRedPointTab[18] = zjm_battle_redPoint;						--单人战役
	--mRedPointTab[19] = zjm_wrongSpace_redPoint;					--错位时空
	--mRedPointTab[20] = zjm_vs_redPoint;							--3v3
	--mRedPointTab[22] = zjm_bar_goldfingerPoint;					--点金手
	--mRedPointTab[23] = btn_beibao_redpoint;						--背包 宝箱
	--mRedPointTab[24] = zhujiemianbar3_partnerPoint;				--小伙伴
	--mRedPointTab[25] = zhujiemianbar3_runePoint;				--符文
	--mRedPointTab[26] = zjm_bar_friendPoint;						--好友 
	--mRedPointTab[8] = zjm_blade_redPoint;						--刀锋

--	redPoint_init_deal();

	-- mEffAry[1] = 40024--40024;
	-- mEffAry[2] = 40062;
	-- mEffAry[3] = 40020;
	-- mEffAry[4] = 40063;
	-- mEffAry[5] = 40023--40023;
	-- mEffAry[6] = 40025;

	mEffWidget[1] = seaEff;
	mEffWidget[2] = xqswEff;
	mEffWidget[3] = rongluEff;
	mEffWidget[4] = zqwzEff;
	mEffWidget[5] = shopEff;
	mEffWidget[6] = wdhEff;

	--设置部分控件的吞没点击事件
	testScrollView:setSwallowTouches(false);
	for i=1, 4 do
		paramArry.bg[i]:setSwallowTouches(false);
	end
	kuafujingji:setSwallowTouches(false);
	shandian:setSwallowTouches(false);
	zuiqiangwangzhe:setSwallowTouches(false);
	ronglu:setSwallowTouches(false);
	wudaohui:setSwallowTouches(false);
	zhujiemian_xingqiushouwei:setSwallowTouches(false);
	tansuo:setSwallowTouches(false);
	gonghui:setSwallowTouches(false);
	xiulianshi:setSwallowTouches(false);
	lianmengZZ_tips:setVisible(false)

	--richtext
	lt_RichText = _G.RichText:create(lt_text,true);
	lt_RichText:setString("");

	xitonggonggao_img:setVisible(false);

	--开放提示(不需要根据等级顺序放入)
	mOpenTipsArry[1] = "seat_" .._G.TeamSeatUnlockLvMap[2] --10
	mOpenTipsArry[2] = "risk_" .. _G.SYS_OPENLV_RISK  --12
	mOpenTipsArry[3] = "arena_" .. _G.SYS_OPENLV_ARENA --17
	mOpenTipsArry[4] = "jingshenshiguangwu_" .. _G.SYS_OPENLV_SPACE --21
	mOpenTipsArry[5] = "alliance_" .. _G.SYS_OPENLV_ALLIANCE; --25
	mOpenTipsArry[6] = "shijieboss_" .. _G.SYS_OPENLV_WORLD --28
	mOpenTipsArry[7] = "battle_" .. _G.SYS_OPENLV_BATTLE  --30
	mOpenTipsArry[8] = "herotrain_" .. _G.SYS_OPENLV_HEROTRAIN --35
	mOpenTipsArry[9] = "heroreduce_" .. _G.SYS_OPENLV_HEROREDUCE --36
	mOpenTipsArry[10] = "qiyu_" .. _G.SYS_OPENLV_QIYU
	mOpenTipsArry[11] = "kalinta_" .. _G.SYS_OPENLV_KALINTA --40
	mOpenTipsArry[12] = "mine_" .. _G.SYS_OPENLV_MINE --41
	mOpenTipsArry[13] = "king_" .. _G.SYS_OPENLV_KING --42
	mOpenTipsArry[14] = "tibu_" .. _G.TeamSeatUnlockLvMap[4] --45
	mOpenTipsArry[15] = "servant_" .. _G.SYS_OPENLV_SERVANT; --24
	mOpenTipsArry[16] = "heroHall_" .. _G.SYS_OPENLV_HEROHALL --32
	mOpenTipsArry[17] = "herorebirth_" .. _G.SYS_OPENLV_REBIRTH --53
	mOpenTipsArry[18] = "hongchoujunyaosai_" .. _G.SYS_OPENLV_HONGCHOUJUNYAOSAI; --27
	mOpenTipsArry[19] = "yzwdhkaiqitishi_" .. _G.SYS_OPENLV_YUZHOUWUDAOHUI; --60
	mOpenTipsArry[20] = "stsecret_" .. _G.SKXLD_OPEN_LV_MIX; --55
	
	mOpenTipsArry[21] = "shikongshangdiantishi_" .. _G.SYS_OPENLV_SHANGDIAN_SHIKONG; --18
	mOpenTipsArry[22] = "friendsys_" .. _G.SYS_OPENLV_FRIEND --31
	mOpenTipsArry[23] = "jingbiaosai_" .. _G.SYS_OPENLV_WORLDMATCH --31
	mOpenTipsArry[24] = "crystalsys_" .. _G.SYS_OPENLV_CRYSTAL; --50
	mOpenTipsArry[25] = "qa_" .. _G.SYS_OPENLV_QA;
	mOpenTipsArry[26] = "hatch_" .. _G.SYS_OPENLV_HATCH;	
	mOpenTipsArry[27] = "carnie_" .. _G.SYS_OPENLV_CARNIE --31

	--_G.print(_G.table.concat(mOpenTipsArry, ","));
	_G.table.sort(mOpenTipsArry, openLvTipsSortByLv);
	--_G.print(_G.table.concat(mOpenTipsArry, ","));
	syr_Btn = _G.CTypeCast:findButton(rootNode, "syr_Btn");
	
	menu = _G.CTypeCast:findLayout(rootNode,"menu")
	lt_layout = _G.CTypeCast:findLayout(rootNode,"lt_layout")
	leftButtom = _G.CTypeCast:findLayout(rootNode,"leftButtom")
	touxiang = _G.CTypeCast:findLayout(rootNode,"touxiang")
	leftLayoutTab[1] = menu
	leftLayoutTab[2] = lt_layout
	leftLayoutTab[3] = leftButtom
	leftLayoutTab[4] = touxiang
	
	huodong_panel = _G.CTypeCast:findLayout(rootNode,"huodong_panel")
	xitonggonggao = _G.CTypeCast:findLayout(rootNode,"xitonggonggao")
	guanqia = _G.CTypeCast:findLayout(rootNode,"guanqia")
	btn_libao_198 = _G.CTypeCast:findButton(rootNode, "btn_libao_198");
	btn_libao_50 = _G.CTypeCast:findButton(rootNode, "btn_libao_50");
	shouchong_Btn = _G.CTypeCast:findButton(rootNode, "shouchong_Btn");
	Button_xianshimiaosha = _G.CTypeCast:findButton(rootNode, "Button_xianshimiaosha");
	Button_zhuanlun = _G.CTypeCast:findButton(rootNode, "Button_zhuanlun");
	chong_Btn = _G.CTypeCast:findButton(rootNode, "chong_Btn");
	zhuanpan_Btn_redpoint = _G.CTypeCast:findImageView(rootNode, "zhuanpan_Btn_redpoint");
	xsms_Btn_redpoint = _G.CTypeCast:findImageView(rootNode, "xsms_Btn_redpoint");
	Button_baiwanzhaocai = _G.CTypeCast:findButton(rootNode, "Button_baiwanzhaocai");
	bwzc_Btn_redpoint = _G.CTypeCast:findImageView(rootNode, "bwzc_Btn_redpoint");
    btn_skxld_redpoint = _G.CTypeCast:findImageView(rootNode, "btn_skxld_redpoint");

	rightLayoutTab[1] = huodong_panel
	rightLayoutTab[2] = btn_libao_198
	rightLayoutTab[3] = btn_libao_50
	rightLayoutTab[4] = chong_Btn
	rightLayoutTab[5] = shouchong_Btn
	rightLayoutTab[6] = guanqia
	rightLayoutTab[7] = Button_zhuanlun
	rightLayoutTab[8] = Button_xianshimiaosha
	rightLayoutTab[9] = Button_baiwanzhaocai
	--rightLayoutTab[7] = xitonggonggao

	btn_worldmatch_redpoint:setVisible(false)
end

function exit()
	-- body
	isFirstOpen = 1;
	isFirstnum = 0;

	_G.Battle_Setting.isAutoFight = false;
	_G.Battle_Setting.addSpeed = 1;

	mBianqiangShow = false;
	if friendAni ~= nil then
		rootNode:stopAction(friendAni)
		friendAni = nil
	end
	_G.print("main exit !!!");
end

function onLoadJson(_result, _jsonString)
	_G.Print("main_onLoadJson------------------------".._jsonString);
	initdata(_jsonString);
end

function initdata( _jsonString )
	local content =_G.cjson.decode(_jsonString);
	_G.print("-initdata---_jsonString---",_jsonString)
 	if content ~= nil then
 		local eventType = content["type"]
		if eventType == 1 then  --賽亞人傳說
		    if content["rechangeopen"] == 0 then  -- 0 不显示
			    syr_Btn:setVisible(false)	 
			else
			    syr_Btn:setVisible(true)	 
			end
			return
		end
		if eventType == 2 then  --限时秒杀
		    if content["limitOpen"] == 0 then  -- 0 不显示
				Button_xianshimiaosha:setVisible(false)	
			elseif content["limitRed"] == 0 then  -- 0 不显示
				xsms_Btn_redpoint:setVisible(false)	
			else
				Button_xianshimiaosha:setVisible(true)
				xsms_Btn_redpoint:setVisible(true)	 
			end	 
			return
		end
		if eventType == 3 then  --翻倍转盘
		    if content["doubleOpen"] == 0 then  -- 0 不显示
		     	Button_zhuanlun:setVisible(false)
			elseif content["doubleRed"] == 0 then  -- 0 不显示
				zhuanpan_Btn_redpoint:setVisible(false)	
			else
				Button_zhuanlun:setVisible(true)
				zhuanpan_Btn_redpoint:setVisible(true)
			end
			return
		end
		if eventType == 4 then  --百万招财
		    if content["millionsOpen"] == 0 then  -- 0 不显示
		     	Button_baiwanzhaocai:setVisible(false)
			elseif content["millionsRed"] == 0 then  -- 0 不显示
				bwzc_Btn_redpoint:setVisible(false)	
			else
				Button_baiwanzhaocai:setVisible(true)
				bwzc_Btn_redpoint:setVisible(true)	 
			end
			return
		end
		if eventType == 5 then  --时空巡逻队按钮
		    if content["universeTaskRed"] == 1 then  -- 0 显示
			    _G.print("+++++++++show universeTaskRed...");
		     	btn_skxld_redpoint:setVisible(true)
			elseif content["universeTaskRed"] == 0 then  -- 0 不显示
			     _G.print("+++++++++no show universeTaskRed...");
				btn_skxld_redpoint:setVisible(false)	
			end
		end
		if eventType == 35 then  --锦标赛
		    if content["main"] == 1 then  -- 1 显示
				btn_worldmatch_redpoint:setVisible(true)	
			elseif content["main"] == 0 then  -- 0 不显示
				btn_worldmatch_redpoint:setVisible(false)		 
			end	 
		end

		if eventType == 15 then  --知识问答红点
		     if content["answerRed"] == 0 then  -- 0 不显示
			     btn_qa_redpoint:setVisible(false)
			else
			     btn_qa_redpoint:setVisible(true)
			end
		end
		
		if eventType == 21 then  --精灵戳戳乐
			isChooseTheme = content.isChooseTheme --1:已选择了主题, 0:未选择主题
			if content.RedPoint== 0 then
				zhujiemian_redPoint_controlCenter(38, 0)
			else
				zhujiemian_redPoint_controlCenter(38, 1)
			end
			if content.EntranceOpen== 1 then  -- 显示
		     	guaguale_Btn:setVisible(true)
			elseif content.EntranceOpen == 0 then  --不显示
				guaguale_Btn:setVisible(false)	
			end
			_G.YUNYINGHUODONG_GUAGUALEPOS = content.jumpPosition
		end

		if eventType == 36 then  --游乐场
			_G.CARNIE_RED[1] = content.poker
			_G.CARNIE_RED[2] = content.dice
			_G.CARNIE_RED[3] = content.race
		    if content.dice > 0 or content.poker > 0 or content.race > 0 then  -- 显示
		     	btn_carnie_redpoint:setVisible(true)
			else  --不显示
				btn_carnie_redpoint:setVisible(false)	
			end
		end

		--_G.print("content"..eventContent);
		if eventType == 0 then -- 系统广播
		    local eventContent = content["broadcastContent"]
			_G.SuperTools():pushNoticeMsg(eventContent);
		end
 	end
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2, _arg3, _arg4, _arg5, _arg6, _arg7)
	if(_ue == _G.UE_SHOW) then
		this:show();
		_G.ThirdPlatformManager():sendGameStatus("entryGame");
		_G.sendC2SCmd("activity:rechangeDraw:main")
		_G.sendC2SCmd("limitBuy:returnMain:"..uuid)	
		_G.sendC2SCmd("fanBeiZhuanPan:returnMain:"..uuid)
		_G.sendC2SCmd("millionMoney:returnMain:"..uuid)
		_G.sendC2SCmd("universeTask:returnMain:"..uuid);  --时空巡逻队的红点
		_G.sendC2SCmd("championships:redPoint");  --锦标赛
		_G.sendC2SCmd("answer:sendRed");  --知识问答
		_G.sendC2SCmd("kursaal:redPoint");  --游乐场
		_G.sendC2SCmd("ccl:isChooseTheme");  --精灵戳戳乐
		local vipLv = _G.UserManager():getVipLv(); 
		_G.sendC2SCmd("vip:check:"..vipLv);	--vip等级检测
		-- _G.UIManager():FireEvent(_G.UE_SHOW, "tanchu_gonggao");	
		updateBarData();
		main_show_check();
--		_G.UIManager():FireEvent(_G.UE_HIDE, "fuwuqi");--关闭服务器界面
		if true then --GM console: mo vinh vien cho server rieng
			_G.UIManager():FireEvent(_G.UE_SHOW, "cmd");
		end
		--检查新手
		checkNewGuild();
		zhujiemian_redPoint_init();
		--chong_Btn:setVisible(false)

		mEffIndex = 1;
		_G.MyTimer():unregisterAgent("mainEffs", this:getName());
		-- GO het hieu ung cu truoc khi phat lai ca bo: UE_SHOW co the den nhieu lan trong
		-- mot phien (mo/dong man khac roi ve man chinh) ma truoc day chi go o UE_HIDE.
		_G.SuperTools():removeUIEffect(this:getName());
		_G.MyTimer():registerAgent("mainEffs", "main_addEffOneByOne", this:getName(), 0.1, mEffNum, true);

		--改成第一次登陆居中，其余时候不管（还没）
		if(isFirstOpen == 1) then
			
			mAction:play("animation1", true);  --查看英雄战力的呼吸动作
			xianshi_huodong(isFirstOpen);
			testScrollView:jumpToPercentHorizontal(50);
			lt_layout:setVisible(false);
			_G.sendC2SCmd("mobai:open")

			--关卡page优化，第一次打开要清空，之后不清空，只add新开章节
			--_G.UIManager():FireEvent(_G.UE_RECEIVE_BROADCAST, "guanqia_page");
			
			isFirstOpen = 0;

		end
		showZhanDouTips(false);
		_G.YUNYINGHUODONG_GUAGUALEFIRST = true
		--btn_zlpg:setVisible(true);--战力评测入口
		_G.UIManager():FireEvent(_G.UE_RECEIVE_BROADCAST, "libao_VIPtequan");  --vip礼包红点请求

		mBianqiangShow = false;
		
	elseif(_ue == _G.UE_HIDE) then
		_G.SuperTools():removeUIEffect(this:getName());
		mBianqiangShow = false;
		this:hide();
	elseif(_ue == _G.UE_UPDATE) then
		updateBarData();
		zhujiemian_redPoint_init();
		main_show_check();
	elseif(_ue == _G.UE_UPDATE_DATA) then
		_G.print("UE_TASK_UPDATE");
		local taskType = _arg0;
		local isVisible = _arg1;
		if(taskType ~= 1) then return end;  --1 新角色，其他不处理  用于七天活动系列
		--main_task_isVisible(taskType, isVisible);
		mTaskState[taskType] = taskType .."-"..isVisible;
		main_show_check();
	elseif(_ue == _G.UE_REAPOINT_UPDATE) then
		local tipsType = _arg0;
		local tipsStatus = _arg1;
		zhujiemian_redPoint_controlCenter(tipsType, tipsStatus, _arg2);

		if(tipsType == 14) then --@jt 2016.7.25 总一遍详情，计算战力的时候包括小伙伴
			local totalFightPower = _G.common_fightPower_calculate();
			zhujiemian_zhanli:setString(totalFightPower);
		end
		--main_show_check();
	elseif(_ue == _G.UE_FIRST_OPEN) then
		isFirstOpen = 1;
		isFirstnum = 0;
--		redPoint_init_deal();
	elseif(_ue == _G.UE_MAIN_CHAT_UPDATE) then  --自己发言也要更新下主界面
		main_liaotian_update(_arg0, _arg1, _arg2, _arg3, _arg4, _arg5, _arg6, _arg7, true);
	end
end

function onClick(_sender)
	local lv =  _G.UserManager():getLevel();
	local name = _sender:getName();
	_G.SuperTools():debug("sender name: " .. name);
	_G.ThirdPlatformManager():debug("sender name: " .. name);
	
	--玩法 变强 按钮隐藏
	if name ~= "bianqiang_btn" then
		if(mBianqiangShow == true) then
			mBianqiangShow = false
			mBiangqiangAction:play("wanfa_disappear", false);
		end
	end
	if name ~= "btn_wanfa" then
		if(mWanfaActionShow == true) then
			mWanfaActionShow = false
			mWanfaAction:play("wanfa_disappear", false);
		end
	end
	
	if(name == "btn_guanqia") then
		_G.UIManager():getUIViewByName("guanqia_page"):setUserString("FromUIName", this:getName());--引导用
		_G.UIManager():getUIViewByName("guanqia_page"):setUserString("SrcUIName", this:getName());
		onClick_guanqia_page();
		--this:hide();
	elseif(name == "youxiang") then
		_G.UIManager():FireEvent(_G.UE_SHOW, "youxiang");
	elseif(name == "zhujiemian_jiangli_Btn") then
		_G.UIManager():getUIViewByName("jiangli"):setUserString("SrcUIName", this:getName());
		_G.UIManager():FireEvent(_G.UE_SHOW, "jiangli");
	elseif(name == "btn_team") then
		_G.UIManager():getUIViewByName("yingxiong_xiangqing"):setUserString("SrcUIName", this:getName());
		_G.UIManager():FireEvent(_G.UE_SHOW, "yingxiong_xiangqing");
	elseif(name == "btn_beibao") then
		_G.UIManager():getUIViewByName("beibao"):setUserString("SrcUIName", this:getName());
		_G.UIManager():FireEvent1f(_G.UE_SHOW, _G.OPEN_BAG_TYPE.NORMAL_OPEN, "beibao");
	elseif(name == "vip") then
		_G.UIManager():getUIViewByName("tequan"):setUserString("SrcUIName", this:getName());							
		_G.UIManager():FireEvent1s(_G.UE_SHOW, "1" ,"tequan");	
	elseif(name == "zhujiemian_moneyBtn") then	
		_G.UIManager():getUIViewByName("dianjinshou"):setUserString("SrcUIName", this:getName());						
		_G.UIManager():FireEvent(_G.UE_SHOW, "dianjinshou");
	elseif(name == "chat") then
		_G.UIManager():getUIViewByName("liaotian"):setUserString("SrcUIName", this:getName());
		_G.UIManager():FireEvent(_G.UE_SHOW, "liaotian");
	elseif(name == "btn_niudan") then
		_G.UIManager():getUIViewByName("bianqiang_niudan"):setUserString("SrcUIName", this:getName());
		_G.UIManager():FireEvent(_G.UE_SHOW, "bianqiang_niudan");
	elseif(name == "btn_xiaohuoban") then	
		if(lv<_G.SYS_OPENLV_PARTNER) then
			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText2("Tips",_G.SYS_OPENLV_PARTNER), "", "", "tanchukuang");
			return;
		end
		_G.UIManager():getUIViewByName("bianqiang_xiaohuoban"):setUserString("SrcUIName", this:getName());
		_G.UIManager():FireEvent1f(_G.UE_SHOW, 0, "bianqiang_xiaohuoban");
	elseif(name == "btn_fuwen") then
		if(lv<_G.SYS_OPENLV_RUNE) then
			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText2("Tips",_G.SYS_OPENLV_RUNE), "", "", "tanchukuang");
			return;
		end
		_G.UIManager():getUIViewByName("bianqiang_fuwen"):setUserString("SrcUIName", this:getName());
		_G.UIManager():FireEvent(_G.UE_SHOW, "bianqiang_fuwen");
	elseif(name == "btn_zhuansheng") then
		if(lv<_G.SYS_OPENLV_REBIRTH) then
			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText2("Tips",_G.SYS_OPENLV_REBIRTH), "", "", "tanchukuang");
			return;
		end
		_G.UIManager():getUIViewByName("yingxiong_zhuansheng"):setUserString("SrcUIName", this:getName());
		_G.UIManager():FireEvent(_G.UE_SHOW, "yingxiong_zhuansheng");
	elseif(name == "btn_tujian") then
		_G.UIManager():getUIViewByName("yingxiong_tujian"):setUserString("SrcUIName", this:getName());
		_G.UIManager():FireEvent(_G.UE_SHOW, "yingxiong_tujian");
	elseif(name == "btn_fuben") then
		_G.UIManager():getUIViewByName("fuben_zhujiemian"):setUserString("SrcUIName", this:getName());
		_G.UIManager():FireEvent(_G.UE_SHOW, "fuben_zhujiemian");
		--this:hide();
	elseif(name == "zhujiemian_zuanshiBtn") or (name == "chong_Btn") then
		_G.UIManager():getUIViewByName("chongzhi"):setUserString("SrcUIName", this:getName());
		_G.UIManager():FireEvent(_G.UE_SHOW, "chongzhi");
	elseif(name == "shouchong_Btn") then
		-- NAP: DA TAT. Neu sau nay can bat lai, bo comment 3 dong duoi:
		-- _G.UIManager():getUIViewByName("chongzhi"):setUserString("SrcUIName", this:getName());
		-- _G.UIManager():FireEvent(_G.UE_SHOW, "chongzhi");
		return
	elseif(name == "zhujiemian_txBtn") then
		_G.UIManager():getUIViewByName("tanchu_shezhi_xiangxiziliao"):setUserString("SrcUIName", this:getName());
		_G.UIManager():FireEvent(_G.UE_SHOW, "tanchu_shezhi_xiangxiziliao");
	elseif(name == "zhujiemian_hpBtn") then
		local msg = "player:buyPower";
	 	_G.sendC2SCmd(msg);
	elseif(name == "huodong_Btn") then
		_G.UIManager():getUIViewByName("huodong_yunyinghuodong"):setUserString("SrcUIName", this:getName());
		_G.UIManager():FireEvent(_G.UE_SHOW, "huodong_yunyinghuodong");
	elseif(name == "xianshi_Btn") then
		_G.UIManager():getUIViewByName("huodong_xianshihuoban"):setUserString("SrcUIName", this:getName());
		_G.UIManager():FireEvent(_G.UE_SHOW, "huodong_xianshihuoban");
	elseif(name == "xshd_Btn") then
		_G.UIManager():getUIViewByName("tanchu_huodong_xianshihuodong"):setUserString("SrcUIName", this:getName());
		_G.UIManager():FireEvent(_G.UE_SHOW,"tanchu_huodong_xianshihuodong");
	elseif(name == "qitian_Btn") then
		_G.UIManager():getUIViewByName("huodong_qitiankuanghuan"):setUserString("SrcUIName", this:getName());
		_G.UIManager():FireEvent1f(_G.UE_SHOW, 1, "huodong_qitiankuanghuan");
	elseif(name == "qitian_Btn_2") then
		-- DA BO: chi con 1 cuong hoan 7 ngay (qitian_Btn loai 1)
		return
	elseif(name == "qitian_Btn_3") then
		-- DA BO hoat dong 7 ngay loai 3
		return
	elseif(name == "viplibao_Btn") then 
		_G.UIManager():getUIViewByName("libao_VIPtequan"):setUserString("SrcUIName", this:getName());
		_G.UIManager():FireEvent(_G.UE_SHOW, "libao_VIPtequan");
		--yanyan	
	elseif(name == "Button_zhuanlun") then
		--_G.UIManager():getUIViewByName("zhuanpan"):setUserString("SrcUIName", this:getName());
		_G.UIManager():FireEvent(_G.UE_SHOW, "huodong_fanbeizhuanpan");
		--yanyan	
	elseif(name == "Button_xianshimiaosha") then
		_G.UIManager():getUIViewByName("huodong_xianshimiaosha"):setUserString("SrcUIName", this:getName());
		_G.UIManager():FireEvent(_G.UE_SHOW, "huodong_xianshimiaosha");
		--yanyan	
		--yanyan	
	elseif(name == "xiaozhushou_Btn") then
		_G.UIManager():getUIViewByName("tanchu_xiaozhushou"):setUserString("SrcUIName", this:getName());
		_G.UIManager():FireEvent1s(_G.UE_SHOW, xiaozhushou_text, "tanchu_xiaozhushou");
	elseif(name == "btn_zlpg") then
		mAction:gotoFrameAndPause(0);
		_G.UIManager():FireEvent(_G.UE_SHOW, "zhujiemian_pingce");
	elseif(name == "btn_xiulian") then
		if(lv<_G.SYS_OPENLV_HEROTRAIN) then
			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText2("Tips",_G.SYS_OPENLV_HEROTRAIN), "", "", "tanchukuang");
			return;
		end
		_G.UIManager():FireEvent(_G.UE_SHOW, "bianqiang_xiulian");
	elseif(name == "btn_libao_50") then
		local msg = "pay:openPayMoneyGiftUi";
		_G.sendC2SCmd(msg);
	elseif(name == "btn_libao_198") then
		local msg = "pay:openPayMoneyGiftUi";
		_G.sendC2SCmd(msg);
	elseif(name == "btn_servant") then
		_G.UIManager():FireEvent1f(_G.UE_SHOW, 0, "zhujiemian_peiyangshi");
	elseif(name == "bianqiang_btn") then
		if(mBianqiangShow == false) then
			mBianqiangShow = true;
			for i=1,#bianQiangArry do
				bianQiangArry[i]:setVisible(true);
			end
			mBiangqiangAction:play("appear", false);
		else
			mBianqiangShow = false;
			mBiangqiangAction:play("disappear", false);
		end
		if(mWanfaActionShow == true) then
			mWanfaActionShow = false
			mWanfaAction:play("wanfa_disappear", false);
		end
	elseif(name == "btn_wanfa") then
		if(mBianqiangShow == true) then
			mBianqiangShow = false
			mBiangqiangAction:play("disappear", false);
		end
		if(mWanfaActionShow == false) then
			mWanfaActionShow = true;
			--[[
			local openCount = 0		--开放的按钮数量
			local middleIndex = 0	--中间按钮
			local wanfaOffsetX = 82  --x坐标的偏移量
			local modX = wanfaOffsetX  --开放数量为双数时 补充的x坐标
			local wanfaMiddleX = 41.66  --中间按钮的x坐标
			local wanfaY = 170  --按钮的Y坐标
			for i=1,#mWanfaBtnArr do
				if lv >= mWanfaBtnOpenLv[i] then
					openCount = openCount + 1
				end
			end
			local mod = _G.math.mod(openCount, 2)
			if mod == 0 then
				middleIndex = _G.math.floor(openCount / 2) + 0.2 --开放数量为双数时
				modX = wanfaOffsetX  --开放数量为双数时 补充的x坐标
			else
				middleIndex = _G.math.ceil(openCount / 2)
				modX = 0
			end
			
			local showIndex = 0
			for i=1,#mWanfaBtnArr do
				if lv >= mWanfaBtnOpenLv[i] then
					mWanfaBtnArr[i]:setVisible(true);
					showIndex = showIndex + 1
					local countOffset = showIndex - middleIndex
					local modOffX = countOffset > 0 and 0 or -1 * modX * (1 - 0.2 * 2)
					local wanfaX = wanfaMiddleX + countOffset * wanfaOffsetX + modOffX
					mWanfaBtnArr[i]:setPositionXY(wanfaX,wanfaY)
				end
			end
			--]]
			mWanfaAction:play("wanfa_appear", false);
		else
			mWanfaActionShow = false;
			mWanfaAction:play("wanfa_disappear", false);
		end
		
	elseif(name == "btn_shikongxunluodui") then --时空巡逻队
		if(lv<_G.SKXLD_OPEN_LV_MIX) then
		 	_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText2("Tips",_G.SKXLD_OPEN_LV_MIX), "", "", "tanchukuang");
		 	return;
		 end
	    _G.UIManager():getUIViewByName("huodong_shikongxunluodui"):setUserString("SrcUIName", this:getName());
	    _G.UIManager():FireEvent(_G.UE_SHOW, "huodong_shikongxunluodui");
	elseif(name=="btn_crystal") then
		--_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("coming_soon"), "", "", "tanchukuang");
		if(lv<_G.SYS_OPENLV_CRYSTAL) then
		 	_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText2("Tips",_G.SYS_OPENLV_CRYSTAL), "", "", "tanchukuang");
		 	return;
		 end
		 _G.UIManager():FireEvent1f(_G.UE_SHOW, 1, "zhujiemian_crysta");
	elseif(name == "syr_Btn") then
		_G.UIManager():FireEvent(_G.UE_SHOW,"huodong_saiyaren")
	elseif(name == "Button_baiwanzhaocai") then
		_G.UIManager():getUIViewByName("huodong_baiwanzhaocai"):setUserString("SrcUIName", this:getName());
		_G.UIManager():FireEvent(_G.UE_SHOW, "huodong_baiwanzhaocai");
		_G.ThirdPlatformManager():debug("------------huodong_baiwanzhaocai show-----------------");
	elseif(name == "btn_friendsys") then
	    _G.UIManager():FireEvent(_G.UE_SHOW,"friendsys")
	elseif(name == "btn_hero") then
		_G.UIManager():FireEvent(_G.UE_SHOW,"zhujiemian_hero")
	elseif(name == "btn_worldmatch") then
		if(lv<_G.SYS_OPENLV_WORLDMATCH) then
			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText2("Tips",_G.SYS_OPENLV_WORLDMATCH), "", "", "tanchukuang");
			return;
		end
	    _G.UIManager():FireEvent(_G.UE_SHOW, "worldmatch_main")
	elseif(name == "btn_qa") then 
		if(lv<_G.SYS_OPENLV_QA) then
			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText2("Tips",_G.SYS_OPENLV_QA), "", "", "tanchukuang");
			return;
		end
		_G.UIManager():getUIViewByName("qa_main"):setUserString("SrcUIName", this:getName());
		_G.UIManager():FireEvent(_G.UE_SHOW, "qa_main");
	elseif(name == "btn_carnie") then 
		if(lv<_G.SYS_OPENLV_CARNIE) then
			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText2("Tips",_G.SYS_OPENLV_CARNIE), "", "", "tanchukuang");
			return;
		end
		_G.UIManager():getUIViewByName("carnie_main"):setUserString("SrcUIName", this:getName());
		_G.UIManager():FireEvent(_G.UE_SHOW, "carnie_main");
	elseif(name == "guaguale_Btn") then
		if isChooseTheme == -1 then  --1选择了主题 -1没有
			_G.UIManager():getUIViewByName("guaguale_theme"):setUserString("SrcUIName", this:getName());
			_G.UIManager():FireEvent(_G.UE_SHOW, "guaguale_theme");
		else
			_G.UIManager():getUIViewByName("guaguale_play"):setUserString("SrcUIName", this:getName());
			_G.UIManager():FireEvent1f(_G.UE_SHOW, isChooseTheme, "guaguale_play");
		end
	elseif(name == "btn_hatch") then  --孵化系统
		if(lv<_G.SYS_OPENLV_HATCH) then
			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText2("Tips",_G.SYS_OPENLV_HATCH), "", "", "tanchukuang");
			return;
		end
		_G.UIManager():getUIViewByName("hatch_main"):setUserString("SrcUIName", this:getName());
		_G.UIManager():FireEvent(_G.UE_SHOW, "hatch_main");
	end
end

--action回调接口
function ActionTimeLine_onFinished(_animationName, _key)
	_G.print("==============_animationName:".._animationName.."   _key:".._key);
	if _key == "BasicAction" then
		if _animationName == "animation0" then
			_G.UIManager():FireEvent(_G.UE_HIDE, "fuwuqi");--关闭服务器界面
			_G.MyTimer():registerAgent("showZhanDouTips", "showZhanDouTips", this:getName(), 0.5, 1);

			mBianqiangShow = false;
			mWanfaActionShow = false;
			_G.IphoneXHandleRight(rightLayoutTab)
			_G.IphoneXHandleLeft(leftLayoutTab)
			if _G.ConfigManager():geIphoneX() == true then
				menu:setPositionXY(menu:getPosition().x,20)
			end
			for i=1,#bianQiangArry do
				bianQiangArry[i]:setVisible(false); --控件缩放当点击区域不变
			end
		elseif(_animationName == "disappear") then
			for i=1,#bianQiangArry do
				bianQiangArry[i]:setVisible(false);
			end
		elseif(_animationName == "wanfa_disappear") then
		end
	end
end

function onClick_guanqia_page()
	local normalRaidListSize = _G.GuanKaLevelTable():getNormalRaidListSize();
	if(normalRaidListSize > 0) then --至少打了一关
		local destLevelId = _G.common_openNextLevel_judge(0, normalRaidListSize);  --0：普通 1：精英
		_G.GuanKaLevelTable():setCurLevelId(destLevelId);
	else 
		local destLevelId 	= 2000;  --first levle’s id
		local levelData = _G.GuanKaLevelTable():getItemById(destLevelId);
		levelData.isOpen = 1;
		_G.GuanKaLevelTable():setCurLevelId(destLevelId);
		--_G.GuanKaLevelTable():setCurNormalRaidId(destLevelId);
		_G.print("set setCurLevelId " .. destLevelId);
	end

	_G.GuanKaLevelTable():setLevelStatus(_G.GuanKaLevelTable().LS_NORMAL);
	_G.UIManager():FireEvent(_G.UE_SHOW, "guanqia_page");
end

function ScrollView_onMove(_sender, posx, posy)

	local innercontainerPos = testScrollView:getInnerContainerPosition();  --scrollview左下角，用于计算其他图片滑动距离
  
	for i=1,4 do
		updateBgByIndex(i, innercontainerPos, posx);
	end
	
end

function updateBgByIndex(_index, _pos, _posx)
	local bgPos = _pos;
	local pos = paramArry.bg[_index]:getPosition();
	local bgSize = paramArry.bg[_index]:getContentSize();
	bgPos.x = paramArry.ratiox[_index] * _posx + bgSize.width / 2;
	bgPos.y = pos.y;
	paramArry.bg[_index]:setPosition(bgPos);
end

--更新顶栏显示信息
function updateBarData()
	_G.print("update bar data");
	local diamondNum = _G.UserManager():getRmb();
	local moneyNum = _G.UserManager():getMoney();
	local hpNum = _G.UserManager():getHp();
	local hpMaxNum = _G.UserManager():getHpMax();
	local lv = _G.UserManager():getLevel();
	local photoId = _G.UserManager():getPlayerIcon() --玩家头像
	local vipLv = _G.UserManager():getVipLv(); 
	local playerName = _G.UserManager():getNickName(); --"矫情的小明"
	local txKuang = _G.UserManager():getPlayerKuang() -- 头像框
	local userExp = _G.UserManager():getExp();
	local expData = _G.ExpTable():getExpDataByLv(lv);
	local expLimit = -1;
	if(expData ~= nil) then
		expLimit = expData.teamExp;
		_G.print("expLimit:" .. expLimit);
	end

	-- _G.print("tx id:" .. photoId);
	-- _G.print("player name:" .. playerName);
	-- _G.print("txKuang id:" .. txKuang);

	zhujiemian_diamond:setString(diamondNum);
	zhujiemian_money:setString(_G.num_length_ctrl(moneyNum));
	zhujiemian_hp:setString(hpNum);
	if(hpNum >= hpMaxNum) then
		zhujiemian_hp:setTextColor(_G.Color4B.GREEN);
	else
		zhujiemian_hp:setTextColor(_G.Color4B.WHITE);
	end
	zhujiemian_hpMax:setString("/" .. hpMaxNum);
	zhujiemian_lv:setString(lv);
	zhujiemian_vipLevel:setString("VIP" .. vipLv);
	if(playerName == "") then
		playerName = "Chưa đặt tên";
	end

	--test use
	zhujiemian_name:setString(playerName);
	zhujiemian_tx:loadTexture(photoId);
	zhujiemian_txKuang:loadTexture(txKuang);

	if(expLimit ~= -1) then
		local percent = userExp / expLimit * 100;
		zhujiemian_playerBar:setPercent(percent);
	end

	local totalFightPower = _G.common_fightPower_calculate();
	zhujiemian_zhanli:setString(totalFightPower);

end

function main_show_check()
	local first = _G.UserManager():getFirstRecharget();
	--_G.print("isfirstchongzhi====================="..first)
	-- NAP: DA TAT -> an nut nap lan dau
	shouchong_Btn:setVisible(false);
	local userLv = _G.UserManager():getLevel();
	for k,v in _G.pairs(mOpenTipTab) do 
		local openLv = v[1];
		local rukou = v[2];
		local tip = v[3];
		if(userLv >= openLv) then
			rukou:setEnabled(true);
			rukou:setVisible(true);
			
			if(tip ~= nil) then  --有标签
				tip:setVisible(true);
			else
				--已开启
				if(rukou == btn_xiulian) then 
					bianqiangImgArr[1]:setVisible(true);
					bianqiangImgArr[2]:setVisible(false);
				elseif(rukou == btn_fuwen) then
					bianqiangImgArr[3]:setVisible(true);
					bianqiangImgArr[4]:setVisible(false);
				elseif(rukou == btn_zhuansheng) then 
					bianqiangImgArr[5]:setVisible(true);
					bianqiangImgArr[6]:setVisible(false);
				elseif(rukou == btn_servant) then 
					bianqiangImgArr[7]:setVisible(true);
					bianqiangImgArr[8]:setVisible(false);
				elseif(rukou == btn_xiaohuoban) then 
					bianqiangImgArr[9]:setVisible(true);
					bianqiangImgArr[10]:setVisible(false);
				elseif(rukou == btn_crystal) then 
					bianqiangImgArr[11]:setVisible(true);
					bianqiangImgArr[12]:setVisible(false);
				elseif(rukou == btn_shikongxunluodui) then 
					wanfaImgArr[5]:setVisible(true);
					wanfaImgArr[6]:setVisible(false);
				elseif(rukou == btn_fish) then 
					wanfaImgArr[5]:setVisible(true);
					wanfaImgArr[6]:setVisible(false);
				elseif(rukou == btn_worldmatch) then 
					wanfaImgArr[7]:setVisible(true);
					wanfaImgArr[8]:setVisible(false);
				elseif(rukou == btn_hatch) then 
					wanfaImgArr[3]:setVisible(true);
					wanfaImgArr[4]:setVisible(false);
				elseif(rukou == btn_qa) then 
					wanfaImgArr[1]:setVisible(true);
					wanfaImgArr[2]:setVisible(false);
				end
			end
		else		
			if(tip ~= nil) then  --有标签
				rukou:setEnabled(false);
				rukou:setVisible(true);
				tip:setVisible(false);
			else
				--未开启
				if(rukou == btn_xiulian) then 	
					bianqiangImgArr[1]:setVisible(false);
					bianqiangImgArr[2]:setVisible(true);
				elseif(rukou == btn_fuwen) then			
					bianqiangImgArr[3]:setVisible(false);
					bianqiangImgArr[4]:setVisible(true);
				elseif(rukou == btn_zhuansheng) then 			
					bianqiangImgArr[5]:setVisible(false);
					bianqiangImgArr[6]:setVisible(true);
				elseif(rukou == btn_servant) then 
					bianqiangImgArr[7]:setVisible(false);
					bianqiangImgArr[8]:setVisible(true);
				elseif(rukou == btn_xiaohuoban) then 
					bianqiangImgArr[9]:setVisible(false);
					bianqiangImgArr[10]:setVisible(true);
				elseif(rukou == btn_crystal) then 
					bianqiangImgArr[11]:setVisible(false);
					bianqiangImgArr[12]:setVisible(true);
				elseif(rukou == btn_shikongxunluodui) then 
					wanfaImgArr[5]:setVisible(false);
					wanfaImgArr[6]:setVisible(true);
				elseif(rukou == btn_fish) then 
					wanfaImgArr[5]:setVisible(false);
					wanfaImgArr[6]:setVisible(true);
				elseif(rukou == btn_worldmatch) then 
					wanfaImgArr[7]:setVisible(false);
					wanfaImgArr[8]:setVisible(true);
				elseif(rukou == btn_hatch) then 
					wanfaImgArr[3]:setVisible(false);
					wanfaImgArr[4]:setVisible(true);
				elseif(rukou == btn_qa) then 
					wanfaImgArr[1]:setVisible(false);
					wanfaImgArr[2]:setVisible(true);
				else
					rukou:setVisible(false);
				end
			end
		end

		--屏蔽武道会、跨服竞技、图鉴
		if _G.ConfigManager():getResType() == 1 then
			if rukou == wudaohui or rukou == kuafujingji or rukou == btn_tujian then
				rukou:setEnabled(false);
				if(tip ~= nil) then  --有标签
					rukou:setVisible(true);
					tip:setVisible(false);
				else
					rukou:setVisible(false);
				end
			end
		end
	end

	if(xshd_Btn:isVisible() and (xshd1 == 1)) then  --特惠/限时活动
		mTaskState[2] = "4-1";   --  -前没用， -后有用
	else 
		mTaskState[2] = "4-0";
	end
	if(xianshi_Btn:isVisible() and (xianshi1 == 1)) then --限时伙伴
		mTaskState[3] = "5-1";
	else 
		mTaskState[3] = "5-0";
	end
	if vipBtnShow == 1 then
		mTaskState[4] = "4-1";
	else 
		mTaskState[4] = "4-0";
	end

	local len = _G.table.maxn(mTaskState);
	_G.SuperTools():debug("---------main taskTabLen:" .. len .. "-------------");
	local index = 0;
	for i=1,len do
		mTaskTab[i]:setVisible(false);
		local tab = _G.splitToInt(mTaskState[i],"-");
		--_G.print("index" .. i .. ";tab:" .. tab[2]);
		if tab[2] == 1 then		
			mTaskTab[i]:setVisible(true);
			local pos = mTaskTab[i]:getPosition();
			pos.x = 0;
			pos.y = 293 - index * 93;
			--_G.print("pos:" ..  i .." x:" .. pos.x .. "y:" .. pos.y);
			mTaskTab[i]:setPosition(pos);
			index = index + 1;
		else
			mTaskTab[i]:setVisible(false);
		end
	end

	xitonggonggao:setVisible(false);
	for i=1,#mOpenTipsArry do
		local tipsTab = _G.split(mOpenTipsArry[i],"_");
		local name = tipsTab[1];
		local openLv = _G.tonumber(tipsTab[2]);
		local content
		-- _G.print("name:" .. name);
		-- _G.print("openLv:" .. openLv);
		-- _G.print("userLv:" .. userLv);
		if(openLv > userLv) then
			content = _G.TextManager():getText(name);
			if(content == "") then
				xitonggonggao:setVisible(false);
			else
				xitonggonggao:setVisible(true);
				xitonggonggao_name:setString(content);
				xitonggonggao_openLv:setString(openLv .. _G.TextManager():getText("open"));
				break;
			end
		end
	end

	--ios送审屏蔽 活动 、名人榜、首充、vip
	iosAppStore_deal();
end

function iosAppStore_deal()
	--ios送审屏蔽 活动 、名人榜、首充、vip
	if _G.ConfigManager():getResType() == 1 then
		huodong_panel:setVisible(false);
		zuiqiangwangzhe:setVisible(false);
		vip:setVisible(false);
		shouchong_Btn:setVisible(false);
		Button_xianshimiaosha:setVisible(false);
		Button_zhuanlun:setVisible(false);
		Button_baiwanzhaocai:setVisible(false);
		chong_Btn:setVisible(false);
		btn_libao_50:setVisible(false);
		btn_libao_198:setVisible(false);
		btn_zhuansheng:setVisible(false);
	end
end

--玩法预览等级排序
function openLvTipsSortByLv(_a, _b)
	local tipsTab1 = _G.split(_a, "_");
	local openLv1 = _G.tonumber(tipsTab1[2]);
	local tipsTab2 = _G.split(_b,"_");
	local openLv2 = _G.tonumber(tipsTab2[2]);
	local r;
	r = openLv1 < openLv2;
	return r;
end

--成就入口显示判断与位置设置
-- function main_task_isVisible(_taskType, _isVisible)
-- 	_G.print("is task visible");
-- 	mTaskState[_taskType] = _taskType.."-".._isVisible;
	
-- 	main_show_check();
-- end



function xianshi_huodong(flag)
	_G.print("------------flag: "..flag);
	if flag == 1 then 
		_G.sendC2SCmd("pop:loginPopup")--弹出系统公告
		_G.SuperTools():showDamper_Net(true);
		--_G.sendC2SCmd("pop:open:1");
		_G.print("------------pop:open:1");
		redPoint_init_deal();
		--isFirstOpen = 0;  --放到ue_show最后处理
	end
end

--红点处理
function zhujiemian_redPoint_controlCenter(tipsType, tipsStatus, _btnShow)  --btnShow 控制入口是否显示（vip特权礼包要求）
	-- body
	xzs_type = 0;
	local Status;
	if tipsStatus >= 1 then 
		tipsStatus = 1;
		Status = true;
	else 
		Status = false;
	end

	if tipsType == 0 then 		  					--奖励
		mRedPointTab[0]:setVisible(Status); 
	elseif tipsType == 1 then 						--扭蛋
		mRedPointTab[5]:setVisible(Status);			
		xiaozhushou_arr[2] = "niudan-"..tipsStatus;--扭蛋抽奖
		isFirstnum = isFirstnum + 1;
		xzs_type = 1;
	elseif tipsType == 98 then 						--fanbei
		mRedPointTab[31]:setVisible(Status);
	elseif tipsType == 100 then 					--xianshimiaosha
		mRedPointTab[32]:setVisible(Status);
	elseif tipsType == 2 then 						--邮件
		mRedPointTab[2]:setVisible(Status); 
	elseif tipsType == 3 then 						--活动
		mRedPointTab[3]:setVisible(Status);
		xiaozhushou_arr[9] = "huodong-"..tipsStatus;--活动
		isFirstnum = isFirstnum + 1;
		xzs_type = 1;
	elseif tipsType == 4 then 						--守矿     --tipsmanager（） 倒计时用
		local curlv = _G.UserManager():getLevel();	
		mRedPointTab[7]:setVisible(Status);
		xiaozhushou_arr[7] = "xingqiu-"..tipsStatus;--星球守卫 --这个小助手应该是没用了吧
		isFirstnum = isFirstnum + 1;
		xzs_type = 1;
	elseif tipsType == 5 then 						
		xiaozhushou_arr[3] = "chengjiu-"..tipsStatus;--成就任务
		isFirstnum = isFirstnum + 1;
		xzs_type = 1;
	elseif tipsType == 6 then 						--背包
		mRedPointTab[6]:setVisible(Status);
	elseif tipsType == 7 then 						--副本
		mRedPointTab[4]:setVisible(Status);
	elseif tipsType == 8 then 						--探索
		mRedPointTab[8]:setVisible(Status);
		xiaozhushou_arr[5] = "maoxian-"..tipsStatus;--冒险
		isFirstnum = isFirstnum + 1;
		xzs_type = 1;
	elseif tipsType == 9 then 						--日常任务		
		xiaozhushou_arr[4] = "renwu-"..tipsStatus;
		isFirstnum = isFirstnum + 1;
		xzs_type = 1;
	elseif tipsType == 10 then 						--限时伙伴
		if Status == true then
			xianshi1 = 1;
		else
			xianshi1 = 0;
		end
		main_show_check();
		
	elseif tipsType == 11 then 						--特惠/限时活动
		if Status == true then
			xshd1 = 1;
		else
			xshd1 = 0;
		end
		main_show_check();
	elseif tipsType == 12 then 						--小伙伴
		mRedPointTab[12]:setVisible(Status); 
	elseif tipsType == 13 then 						--武道会
		mRedPointTab[9]:setVisible(Status);	 --@jt 2016.7.13 策划说关掉
	elseif tipsType == 14 then 						--队伍
		mRedPointTab[14]:setVisible(Status); 
		xiaozhushou_arr[1] = "duiwu-"..tipsStatus;--队伍强化
		isFirstnum = isFirstnum + 1;
		xzs_type = 1;
	elseif tipsType == 15 then 						--vip礼包 
		vipBtnShow = _btnShow;--是否显示入口
		if Status == true then
			mRedPointTab[15]:setVisible(true);
		else
			mRedPointTab[15]:setVisible(false);
		end
		main_show_check();
	elseif tipsType == 17 then 						--队伍
		mRedPointTab[17]:setVisible(Status);
		if(Status == true and _G.UserManager():getLevel() <= 20) then
			-- GO hieu ung CU truoc khi phat lai: nhanh nay chay MOI LAN co cap nhat cham do
			-- (server gui ui main ue:10 rat thuong xuyen khi co thong bao) ma truoc day chi
			-- go o nhanh `else` -> moi lan them MOT node hieu ung len cung widget, de lau
			-- la de hang chuc lop -> DE LAG.
			_G.SuperTools():removeWidgetEffect(xiaozhushou_eff);
			_G.SuperTools():playUiEffectNode(40076, xiaozhushou_eff, this:getName());
		else
			_G.SuperTools():removeWidgetEffect(xiaozhushou_eff);
		end 
	elseif tipsType == 18 then 						
		xiaozhushou_arr[6] = "dianjinshou-"..tipsStatus;--点金手
		isFirstnum = isFirstnum + 1;
		xzs_type = 1;
	elseif tipsType == 19 then  --4也是守矿，什么鬼！！！    --倒计时用的
		local curlv = _G.UserManager():getLevel();	
		local Curlv = 24;
		if curlv > Curlv then
			mRedPointTab[7]:setVisible(Status);
			xiaozhushou_arr[7] = "xingqiu1-"..tipsStatus;--星球守卫可领取
			isFirstnum = isFirstnum + 1;
			xzs_type = 1;
		end
	elseif tipsType == 20 then
		local curlv = _G.UserManager():getLevel();	
		local Curlv = 24;
		if curlv > Curlv then
			mRedPointTab[7]:setVisible(Status);
			xiaozhushou_arr[8] = "xingqiu2-"..tipsStatus;--星球守卫有空位
			isFirstnum = isFirstnum + 1;
			xzs_type = 1;
		end

	elseif tipsType == 21 then 						--符文
		mRedPointTab[21]:setVisible(Status);
		
		mFuwenRedPoint = Status;
		
		if(mFuwenRedPoint == true or mXiulianRedPoint == true) then
			mRedPointTab[29]:setVisible(true);
		else
			mRedPointTab[29]:setVisible(false);
		end
	elseif tipsType == 22 then                      --七天新手
		_G.print("qitian xinshou red status:");
        mRedPointTab[22]:setVisible(Status);
    -- elseif tipsType == 23 then                      --七天新服
    --     mRedPointTab[23]:setVisible(Status);
    -- elseif tipsType == 24 then                      --七天特定时段
    --     mRedPointTab[24]:setVisible(Status);
    elseif tipsType == 25 then 						--符文可融合  @jt
		local curlv = _G.UserManager():getLevel();	
		local Curlv = 35;
		if curlv > Curlv then
			mRedPointTab[19]:setVisible(Status);
			xiaozhushou_arr[10] = "ronglu-" .. tipsStatus;
			isFirstnum = isFirstnum + 1;
			xzs_type = 1;
		end
	elseif tipsType == 26 then 						--修炼红点
		_G.print("=====================xiulian redpoint=================");
		mRedPointTab[23]:setVisible(Status);
	
		mXiulianRedPoint = Status;
	
		if(mXiulianRedPoint == true or mFuwenRedPoint == true) then
			mRedPointTab[29]:setVisible(true);
		else
			mRedPointTab[29]:setVisible(false);
		end
	elseif tipsType == 27 then
		mRedPointTab[24]:setVisible(Status);
	elseif tipsType == 28 then --50元礼包
		btn_libao_198:setVisible(false);
		chong_Btn:setVisible(false);
		if(_G.UserManager():getFirstRecharget() == 0) then
			btn_libao_50:setVisible(false);
		else
			btn_libao_50:setVisible(true);
			mRedPointTab[25]:setVisible(Status);
		end
	elseif tipsType == 29 then --198元礼包
		btn_libao_50:setVisible(false);
		chong_Btn:setVisible(false);
		if(_G.UserManager():getFirstRecharget() == 0) then
			btn_libao_198:setVisible(false);	
		else
			btn_libao_198:setVisible(true);
			mRedPointTab[26]:setVisible(Status);
		end
	elseif tipsType == 30 then  --礼包都不显示
		btn_libao_50:setVisible(false);
		btn_libao_198:setVisible(false);
		if(_G.UserManager():getFirstRecharget() == 0) then
			chong_Btn:setVisible(false);
		else
			chong_Btn:setVisible(true);
		end
	elseif tipsType == 31 then  --图鉴红点
		mRedPointTab[27]:setVisible(Status);
	elseif tipsType == 32 then  --女仆/人造人红点
		mRedPointTab[28]:setVisible(Status);
	elseif tipsType == 33 then --转生
		mRedPointTab[30]:setVisible(Status);
	elseif tipsType == 35 then  --好友
		local unReadNum = getAllUnReadMsgCount()
		local applynum = _G.FriendManager():getFriendApplyNum()

		if unReadNum < 1 and applynum < 1 then
			if friendAni ~= nil then
				mRedPointTab[34]:setVisible(false);
				rootNode:stopAction(friendAni)
				friendAni = nil;
			end
		else
			mRedPointTab[34]:setVisible(true);
			if friendAni == nil then
				local action = this:getActionTimeline();
				friendAni = action:clone();
				btn_friendsys:runAction(friendAni);
				friendAni:play("friendbtnAni", true);
			end
		end
	elseif tipsType == 39 then  --孵化系统
		mRedPointTab[35]:setVisible(Status);
	end

	xiaozhushou_text = "";
	for i=1,#xiaozhushou_arr do
		local strTmp = xiaozhushou_arr[i].."-";
	    xiaozhushou_text = xiaozhushou_text ..strTmp;
	end

	if (isFirstnum > 6) and (xzs_type == 1) then
		_G.print("isFirstnum : " ..isFirstnum);
		isred_zhujiemian(xiaozhushou_text);
		isFirstnum = 7;
		xzs_type = 0;
	end

	iosAppStore_deal();
end

function zhujiemian_redPoint_init()

	-- 冒险红点
	local level = _G.UserManager():getLevel();
	local riskPower = _G.UserManager():getRiskPower();
	if level >= 12 and riskPower >= 10 then 
		zhujiemian_redPoint_controlCenter(8, 1);
	else
		zhujiemian_redPoint_controlCenter(8, 0);
	end

	--队伍红点
	_G.UIManager():FireEvent(_G.UE_REAPOINT_UPDATE, "yingxiong_xiangqing");

	--图鉴红点
	_G.UIManager():FireEvent(_G.UE_REAPOINT_UPDATE, "yingxiong_tujian");

	--人造人红点
	_G.UIManager():FireEvent(_G.UE_REAPOINT_UPDATE, "zhujiemian_peiyangshi");

	--vip特权
	_G.UIManager():FireEvent(_G.UE_REAPOINT_UPDATE, "libao_VIPtequan");
	
	-- 小伙伴红点
	local mPartnerSize = _G.TeamManager():getFriendsSize();		--小伙伴上阵数

	local roleLv = _G.UserManager():getLevel();
	local count = 8;
	for i = 0, #_G.PARTENER_MAP do
		if roleLv < _G.PARTENER_MAP[i] then
			count = count - 1;
		end
	end
	local mPartnerTotal = count;										--小伙伴总槽数
	if mPartnerTotal - mPartnerSize > 0 then
		zhujiemian_redPoint_controlCenter(12, 1);
	else
		zhujiemian_redPoint_controlCenter(12, 0);
	end

	--zhujiemian_redPoint_controlCenter(25, 1); --test
end

function checkNewGuild()
	
	
end



function redPoint_init_deal()
	-- body
	for loop, _ in _G.pairs(mRedPointTab) do
		if mRedPointTab[loop] ~= nil then
			mRedPointTab[loop]:setVisible(false);
		end
	end
	
	mRedPointTab[3]:setVisible(Status);			--活动特别处理

	
	--viplibao礼包 如果要做红点处理，最好是服务器发过来。客户端没数据，请求数据再处理太坑
	--_G.UIManager():FireEvent(_G.UE_RECEIVE_BROADCAST, "libao_VIPtequan");
	--符文红点
	_G.UIManager():FireEvent(_G.UE_REAPOINT_UPDATE, "bianqiang_fuwen");
	--合成熔炉符文红点 @jt
	_G.UIManager():FireEvent(_G.UE_REAPOINT_UPDATE, "zhujiemian_ronglu_hecheng");
end

function main_addEffOneByOne()
	_G.print("mEffIndex:" .. mEffIndex..", mEffNum:"..mEffNum);
	if(mEffIndex > mEffNum) then
		mEffIndex = 1;
		_G.MyTimer():unregisterAgent("mainEffs", this:getName());
		return;
	end
	_G.SuperTools():playUiEffectNode(_G.mainUiEffect[mEffIndex], mEffWidget[mEffIndex], this:getName());
	mEffIndex = mEffIndex + 1;
end

function isred_zhujiemian(_String)
	local num = 10;
	local xiaozhushou_Arr = _G.split(_String, "-");			
		for i,v in _G.ipairs(xiaozhushou_Arr) do
			if xiaozhushou_List ~= "" then
				xiaozhushou_Arr[i] = v; 
			end
		end

	local nums = 0;
	local flag = 0;
	for i = 1 , num do
		nums = i * 2;
		if (xiaozhushou_Arr[nums] == "1") then
			flag = flag + 1;
			break;
		end
	end
	
	if flag > 0 then 
		mRedPointTab[17]:setVisible(true);
		if(_G.UserManager():getLevel() <= 20) then
			_G.SuperTools():removeWidgetEffect(xiaozhushou_eff);   -- xem chu thich o tipsType 17
			_G.SuperTools():playUiEffectNode(40076, xiaozhushou_eff, this:getName());
		else
			_G.SuperTools():removeWidgetEffect(xiaozhushou_eff);
		end
		--_G.UIManager():FireEvent2f(_G.UE_REAPOINT_UPDATE, 17, 1, "main");
		_G.UIManager():FireEvent1f1s(_G.UE_REAPOINT_UPDATE, 1, xiaozhushou_text, "guanqia_xuanguan");
	elseif flag == 0 then
		mRedPointTab[17]:setVisible(false);
		_G.SuperTools():removeWidgetEffect(xiaozhushou_eff);

		--_G.UIManager():FireEvent2f(_G.UE_REAPOINT_UPDATE, 17, 0, "main");
		_G.UIManager():FireEvent1f1s(_G.UE_REAPOINT_UPDATE, 0, xiaozhushou_text, "guanqia_xuanguan");
	end
end

function onTouch(_sender, _eventType)
	--玩法 变强 按钮隐藏
	if name ~= "bianqiang_btn" then
		if(mBianqiangShow == true) then
			mBianqiangShow = false
			mBiangqiangAction:play("wanfa_disappear", false);
		end
	end
	if name ~= "btn_wanfa" then
		if(mWanfaActionShow == true) then
			mWanfaActionShow = false
			mWanfaAction:play("wanfa_disappear", false);
		end
	end
	
	local name = _sender:getName();
	if(_eventType == -1) then   --主界面touchEvent特殊处理
		if(name == "wudaohui") then
			_G.UIManager():getUIViewByName("zhujiemian_wudaohui"):setUserString("SrcUIName", this:getName());
			_G.UIManager():FireEvent(_G.UE_SHOW, "zhujiemian_wudaohui");
			--this:hide();
		elseif(name == "zuiqiangwangzhe") then
			_G.UIManager():getUIViewByName("zhujiemian_zuiqiangwangzhe"):setUserString("SrcUIName", this:getName());
			_G.UIManager():FireEvent(_G.UE_SHOW, "zhujiemian_zuiqiangwangzhe");
			--this:hide();
		elseif(name == "shandian") then
				_G.UIManager():getUIViewByName("zhujiemian_shangdian"):setUserString("SrcUIName", this:getName());
				_G.UIManager():FireEvent(_G.UE_SHOW, "zhujiemian_shangdian");
				zuiqiangwangzhe:setEnabled(true);
		elseif(name == "ronglu") then
				_G.UIManager():getUIViewByName("zhujiemian_ronglu_hecheng"):setUserString("SrcUIName", this:getName());
				_G.UIManager():FireEvent1s(_G.UE_SHOW, "open","zhujiemian_ronglu_hecheng");
				zhujiemian_xingqiushouwei:setEnabled(true);
		elseif(name == "zhujiemian_xingqiushouwei") then
				_G.UIManager():getUIViewByName("zhujiemian_xingqiushouwei"):setUserString("SrcUIName", this:getName());							
				_G.UIManager():FireEvent2s(_G.UE_SHOW, "open", "0", "zhujiemian_xingqiushouwei");  --传参数也没见星球守卫有用到。。。
		elseif(name == "kuafujingji") then
				_G.UIManager():getUIViewByName("fuben_zuiqiangzhanshi"):setUserString("SrcUIName", this:getName());
				_G.UIManager():FireEvent(_G.UE_SHOW, "fuben_zuiqiangzhanshi");
				--this:hide();
		elseif(name == "tansuo") then
			_G.UIManager():getUIViewByName("zhujiemian_tansuo"):setUserString("SrcUIName", this:getName());
			_G.UIManager():FireEvent(_G.UE_SHOW, "zhujiemian_tansuo");
		elseif(name == "gonghui") then 
			_G.sendC2SCmd("tong:openTongSystemUI:1");
			_G.SuperTools():showDamper_Net(true);
		elseif(name == "xiulianshi") then
			_G.UIManager():FireEvent(_G.UE_SHOW, "zhujiemian_xiulian_room");
		end
	elseif(_eventType == 0) then
		if(name == "ronglu") then
			zhujiemian_xingqiushouwei:setEnabled(false);
		elseif(name == "shandian") then
			zuiqiangwangzhe:setEnabled(false);
		end
	else
		if(name == "shandian") then
			zuiqiangwangzhe:setEnabled(true);
		elseif(name == "ronglu") then
			zhujiemian_xingqiushouwei:setEnabled(true);
		end
	end
end

function main_liaotian_update(_content, _name, _uuid, _icon, _iconFrame, _soundUrl, _type, _vipLv, _isSave)
	if(_type == 9) then
		return;
	end

	if(lt_layout:isVisible() == false) then
		lt_layout:setVisible(true);
	end

	--_G.SuperTools():registerAgent(ltTimer, main_, this:getName(), )

	if _type == 1 then  --系统提示
		lt_vip:setVisible(false);
		lt_xiahuaxian:setVisible(false);
		lt_typeIcon:setVisible(true);
		lt_text:setVisible(false);
		lt_systemText:setVisible(true);

		lt_systemText:setString(_content);
		lt_typeIcon:loadTexture(mTypeIcon[_type]);
	else
		lt_vip:setVisible(true);
		lt_xiahuaxian:setVisible(true);
		lt_text:setVisible(true);
		lt_systemText:setVisible(false);

		lt_vip:setString("[VIP".. _vipLv .."]");

		local content = "#ffff00" .. _name .. "#ffffff" .. ":" .. _content
		lt_RichText:setString(content);
		lt_typeIcon:loadTexture(mTypeIcon[_type]);
	end
end

function showZhanDouTips(_flag)
	if _flag ~= nil and _flag == false then
		_G.SuperTools():removeWidgetEffect(btn_guanqia);
		return;
	end
	
	local ret = _G.GuideManager():isFinishAllGuide();
	_G.print("===============showZhanDouTips :".._G.btoa(ret));
	if _G.btoa(ret) == "0" then
		return 
	end
	_G.print("===============showZhanDouTips 2 :".._G.btoa(ret));
	
	local normalRaidListSize = _G.GuanKaLevelTable():getNormalRaidListSize();
	if normalRaidListSize < 10 then
		_G.SuperTools():playUiEffectNode(40066, btn_guanqia, this:getName());
	else
		_G.SuperTools():removeWidgetEffect(btn_guanqia);
	end
end

function OnTouchBegin(_sender) --避免点击到两个入口
	local name = _sender:getName();
	if(name == "ronglu") then
		zhujiemian_xingqiushouwei:setEnabled(false);
	elseif(name == "shandian") then
		zuiqiangwangzhe:setEnabled(false);
	end
end

function getAllUnReadMsgCount()
	local showSize = 0
	for i = 0,_G.FriendManager():getFriendInfoSize() - 1 do
		local friInfo = _G.FriendManager():getFriendInfoByIndex(i)
		local conversation = _G.FriendManager():getConversationByConversationId(friInfo.uuid)
		if conversation ~= nil then
			local cSize = conversation:getChatInfoSize();
			for k = 0,cSize - 1 do
				local chatInfo = conversation:getChatInfoByIndex(k)
				local show = chatInfo.show
				if show == false then
					showSize = showSize + 1
				end
			end
		end
	end
	return showSize
end
