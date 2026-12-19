local rootNode = nil
local main_layout = nil
local juling_layout = nil
local tujian_layout = nil

local gn_layout_tab = {}
local gn_layout_function = {}  --设置当前页签界面的方法
local TYPE_MAIN = 1  --主界面
local TYPE_JULING = 2 --聚灵
local TYPE_GUANZHU = 3 --灌注
local TYPE_TUJIAN = 4 --图鉴
local curType = 1 --当前显示页签类型

local lv = nil

local leftBtn_tab = {}
local leftBtn_iconId = {}

-- 纯晶主界面相关
local member_entry_tab = {}
local main_hero_sel_index = 1  --主界面当前选择精灵下标
local mMainSelHeroId = ""  --主界面当前选择精灵id
local roleName = nil
local roleJob = nil
local roleShengjie = nil
local jixian_num = nil
--local jiuji_num = nil
local shen_num = nil
local fightPower = nil
local roleIcon = nil
local newRoleName = nil
--local main_title = nil
local txttibu = nil
--local chunjing_skill_next_txt = nil
local main_crystal_icon = nil
local main_empty_tab = {}
local main_equip_tab = {}
local mMainCrystalTab = {}  --纯晶界面 装备位置table
local mMainCrystalInfoTab = {}  --纯晶界面 纯晶信息table
local mMainCrystalShuXingTab = {}  --纯晶界面 纯晶属性table
local mMainCrystalSkillTab = {}  --纯晶界面 纯晶技能table
local main_crystal_icon_tab = {} 
local mAction = nil
local mActions = {}
local mMainStarTab = {}
local mMainheroStarTab = {}
local main_rightteams = nil

 local rightBtnNormal = {};
 local rightBtnPress = {};

--聚灵相关
--local juling_title = nil
local juling_empty_tab = {}
local juling_equip_tab = {}
local juling_r_tips1 = nil
--local juling_r_tips2 = nil
local juling_list = nil
local juling_btn_onkey_jl_txt = nil
local juling_btn_jl_txt = nil
--local juling_lv_txt = nil
--local juling_sel_skill_next_txt = nil
local mJulingTable = nil
local mJulingItemLayout = nil
local mJulingLastItemLayout = nil
local mJulingSelHeroId = ""  --当前聚灵纯晶所属英雄id 如果没有为 ""
local mJulingDataTab = {}
local mJulingRowItemCount = 3
local juling_sel_tips = nil
local juling_sel_tips_bg = nil
local juling_sel_bagId = "" --当前聚灵纯晶背包id 如果没有为 ""
local juling_btn_item_empty = nil
local juling_btn_sel_item = nil
local juling_sel_item_Bg = nil
local juling_sel_item_Icon = nil
local juling_name = nil
local juling_lv = nil
local juling_bar = nil
local juling_preview_bar = nil
local juling_bar_txt = nil
local juling_preview_bar_txt = nil
local juling_sel_shuxing_tab = {}
local juling_curSkillShuoming = nil
local juling_nextSkillShuoming = nil
local juling_nextSkillShuoming_max = nil
local juling_curSkillShuoming_sroll = nil
local juling_nextSkillShuoming_sroll = nil
local mJulingSelMsgTab = {} -- 聚灵右侧选择table
local juling_sel_info_empty_txt = nil
local juling_sel_shuxing_empty_txt = nil
local jl_curSkill_empty = nil
local jl_nextSkill_empty = nil
local juling_r_tips1 = nil
local juling_r_tips2 = nil
--local juling_job = nil
local tanchukuang_juling_layout = nil
local tck_jl_tips = nil
local tck_jl_btn_cancel_txt = nil
local tck_jl_btn_ok_txt = nil
local juling_sel_item_kuang = nil

--图鉴相关
local tujian_item_layout = nil
local tujian_collect_item_layout = nil
local tujian_all_collect_empty = nil
local tujian_chunjing_skill_name = nil
local tujian_chunjing_skill_shuoming = nil
local tujian_collect_shuxing
local tujian_collect_tips = nil
local tujian_collect_num_tips = nil
local tujian_collect_num = nil
local tujian_collect_shuxing_list = nil
local tujian_list = nil
local tujian_list_data = {}  --左侧列表数据
local tujian_job_icon = nil  
local tujian_chunjing_name = nil  
local tujian_chunjing_icon = nil  
local tujian_chunjing_skill_shuoming = nil  
local tujian_collect_shuxing = nil  
local tujian_collect_tips = nil  
local tujian_collect_num = nil  
local tujian_chunjing_bg = nil   
local mTujianRowItemCount = 4
local collectTab = {} --图鉴所有收集属性
local tujian_title = nil 
local tujian_chanchu_tips = nil 
local tujian_chunjing_skill_txt = nil 
local tujian_chunjing_collect_txt = nil 
local tujian_all_collect_txt = nil 
local tujian_collect_num_tips = nil 
local mTujianAction = nil

--灌注相关
local rmb_extra = 300 -- 使用钻石确保品阶的花费
local rmb_guanzhu = 300 -- 灌注的花费
--local guanzhu_title = nil
local guanzhu_change_btnTxt = nil
local guanzhu_empty_table = {}
local guanzhu_equip_table = {}
local guanzhu_shuxing_table = {}
local guanzhu_info_table = {}
local guanzhu_skill_empty_txt = nil
local guanzhu_skill_txt = nil
local guanzhuGo_tips = nil
local guanzhuTips_checkBox = nil
local guanzhuGoBtnTxt = nil
local guanzhuGoRmbTxt = nil
local guanzhuGoRmbIcon = nil
local guanzhu_icon = nil
local guanzhu_icon_r = nil
local mGuanzhu_sel_bagId = "" --灌注当前选择的背包id
local tck_gz_tips = nil 
local no_tips_txt = nil 
local no_tips_check = nil 
local tck_gz_btn_cancel_txt = nil 
local tck_gz_btn_ok_txt = nil 
local tanchukuang_guanzhu_layout = nil --二次确认框
local isShowGuanzhuKuang = true  -- 灌注是否显示二次确认框 
local mGuanzhuAction = nil
local guanzhu_skill_tips = nil
local guanzhu_icon_r_bg = nil
local mGuanzhuStarTab = {}
local crystalkuang = nil

local isSingleHero = false
local mWorldTeamType = _G._WorldTeamType_None  --全国锦标赛阵容
local mWorldTeamTypeStr = ""
local rightBtnTab = {};

local crystal_guize_btn = nil
local rolezhuanjie = nil

function init()
	rootNode = this:getLayout();
	
	local action = this:getActionTimeline();
	mAction = action:clone();
	
	local layer = _G.UIManager():getUIViewByName("Item_crystal_tujian"):getLayout():findChildByName("itemLayout");
	crystalkuang = _G.CTypeCast:findButton(layer, "kuang");
	
	gn_layout_function[TYPE_MAIN] = setMainInfo
	gn_layout_function[TYPE_JULING] = setJuLingInfo
	gn_layout_function[TYPE_GUANZHU] = setGuanZhuInfo
	gn_layout_function[TYPE_TUJIAN] = setTujianInfo
	
	lv = _G.CTypeCast:findText(rootNode, "lv");
	
	rightBtnTab[_G.CRYSTAL_STATE.CHUNJING] = _G.CTypeCast:findButton(rootNode, "chunjing_btn");
	rightBtnTab[_G.CRYSTAL_STATE.JULING] = _G.CTypeCast:findButton(rootNode, "jujing_btn");
	rightBtnTab[_G.CRYSTAL_STATE.GUANZHU] = _G.CTypeCast:findButton(rootNode, "guanzhu_btn");
	rightBtnTab[_G.CRYSTAL_STATE.TUJIAN] = _G.CTypeCast:findButton(rootNode, "tujian_btn");
	
	crystal_guize_btn = _G.CTypeCast:findButton(rootNode, "crystal_guize_btn");
	
	
	rightBtnNormal[_G.CRYSTAL_STATE.CHUNJING] = 10033;
	rightBtnNormal[_G.CRYSTAL_STATE.JULING] = 10242;
	rightBtnNormal[_G.CRYSTAL_STATE.GUANZHU] = 10033;
	rightBtnNormal[_G.CRYSTAL_STATE.TUJIAN] = 10242;
	
	rightBtnPress[_G.CRYSTAL_STATE.CHUNJING] = 10243;
	rightBtnPress[_G.CRYSTAL_STATE.JULING] = 10034;
	rightBtnPress[_G.CRYSTAL_STATE.GUANZHU] = 10243;
	rightBtnPress[_G.CRYSTAL_STATE.TUJIAN] = 10034;
	
	gn_layout_tab[TYPE_MAIN] = _G.CTypeCast:findLayout(rootNode, "main_layout");
	gn_layout_tab[TYPE_JULING] = _G.CTypeCast:findLayout(rootNode, "juling_layout");
	gn_layout_tab[TYPE_GUANZHU] = _G.CTypeCast:findLayout(rootNode, "guanzhu_layout");
	gn_layout_tab[TYPE_TUJIAN] = _G.CTypeCast:findLayout(rootNode, "tujian_layout");
	
	leftBtn_tab[TYPE_MAIN] = {};
	leftBtn_tab[TYPE_MAIN].panel = _G.CTypeCast:findLayout(rootNode, "Panel_chunjing");
	--leftBtn_tab[TYPE_MAIN].sel = _G.CTypeCast:findImageView(rootNode, "chunjing_sel");
	--leftBtn_tab[TYPE_MAIN].normal = _G.CTypeCast:findImageView(rootNode, "chunjing_normal");
	leftBtn_tab[TYPE_MAIN].text = _G.CTypeCast:findText(rootNode, "chunjing_main_text");
	--leftBtn_tab[TYPE_MAIN].icon = _G.CTypeCast:findImageView(rootNode, "chunjing_icon");
	
	leftBtn_tab[TYPE_JULING] = {};
	leftBtn_tab[TYPE_JULING].panel = _G.CTypeCast:findLayout(rootNode, "Panel_juling");
	--leftBtn_tab[TYPE_JULING].sel = _G.CTypeCast:findImageView(rootNode, "juling_sel1");
	--leftBtn_tab[TYPE_JULING].normal = _G.CTypeCast:findImageView(rootNode, "juling_normal");
	leftBtn_tab[TYPE_JULING].text = _G.CTypeCast:findText(rootNode, "juling_text");
	--leftBtn_tab[TYPE_JULING].icon = _G.CTypeCast:findImageView(rootNode, "juling_icon");
	
	leftBtn_tab[TYPE_GUANZHU] = {};
	leftBtn_tab[TYPE_GUANZHU].panel = _G.CTypeCast:findLayout(rootNode, "Panel_guanzhu");
	--leftBtn_tab[TYPE_GUANZHU].sel = _G.CTypeCast:findImageView(rootNode, "guanzhu_sel");
	--leftBtn_tab[TYPE_GUANZHU].normal = _G.CTypeCast:findImageView(rootNode, "guanzhu_normal");
	leftBtn_tab[TYPE_GUANZHU].text = _G.CTypeCast:findText(rootNode, "guanzhu_text");
	--leftBtn_tab[TYPE_GUANZHU].icon = _G.CTypeCast:findImageView(rootNode, "guanzhu_icon_l");
	
	leftBtn_tab[TYPE_TUJIAN] = {};
	leftBtn_tab[TYPE_TUJIAN].panel = _G.CTypeCast:findLayout(rootNode, "Panel_tujian");
	--leftBtn_tab[TYPE_TUJIAN].sel = _G.CTypeCast:findImageView(rootNode, "tujian_sel");
	--leftBtn_tab[TYPE_TUJIAN].normal = _G.CTypeCast:findImageView(rootNode, "tujian_normal");
	leftBtn_tab[TYPE_TUJIAN].text = _G.CTypeCast:findText(rootNode, "tujian_text");
	--leftBtn_tab[TYPE_TUJIAN].icon = _G.CTypeCast:findImageView(rootNode, "tujian_icon");
		
	--[[leftBtn_iconId[TYPE_MAIN] = {}
	leftBtn_iconId[TYPE_MAIN].sel = 40268
	leftBtn_iconId[TYPE_MAIN].normal = 40267
	
	leftBtn_iconId[TYPE_JULING] = {}
	leftBtn_iconId[TYPE_JULING].sel = 99646
	leftBtn_iconId[TYPE_JULING].normal = 99647
	
	leftBtn_iconId[TYPE_GUANZHU] = {}
	leftBtn_iconId[TYPE_GUANZHU].sel = 40106
	leftBtn_iconId[TYPE_GUANZHU].normal = 40105
	
	leftBtn_iconId[TYPE_TUJIAN] = {}
	leftBtn_iconId[TYPE_TUJIAN].sel = 99644
	leftBtn_iconId[TYPE_TUJIAN].normal = 99645
	]]
	initMainWidget()
	initJuLingWidget()
	initTuJianWidget()
	initGuanzhuWidget()
	
	setXcText()
end

--文本读表
function setXcText()

	leftBtn_tab[TYPE_MAIN].text:setString(_G.TextManager():getText("beibaoCrystal"))
	leftBtn_tab[TYPE_JULING].text:setString(_G.TextManager():getText("crystal_juling"))
	leftBtn_tab[TYPE_GUANZHU].text:setString(_G.TextManager():getText("crystal_guanzhu"))
	leftBtn_tab[TYPE_TUJIAN].text:setString(_G.TextManager():getText("tujianall_title"))
	--main_title = _G.TextManager():getText("beibaoCrystal")
	txttibu:setString(_G.TextManager():getText("beibaotibu"));
	--chunjing_skill_next_txt:setString(_G.TextManager():getText("tanchu_lianmeng_lianmengguanghuantxtnextlv"));
	
	--juling_title:setString(_G.TextManager():getText("crystal_juling"))
	--juling_lv_txt:setString(_G.TextManager():getText("level1")..":")
	--juling_sel_skill_next_txt:setString(_G.TextManager():getText("tanchu_lianmeng_lianmengguanghuantxtnextlv"))
	juling_sel_info_empty_txt:setString(_G.TextManager():getText("zanwu"));
	juling_sel_shuxing_empty_txt:setString(_G.TextManager():getText("zanwu"));
	jl_curSkill_empty:setString(_G.TextManager():getText("zanwu"));
	jl_nextSkill_empty:setString(_G.TextManager():getText("zanwu"));
	juling_r_tips1:setString(_G.TextManager():getText("crystal_juling_r_tips1"));
	--juling_r_tips2:setString(_G.TextManager():getText("crystal_juling_r_tips2"));
	juling_btn_jl_txt:setString(_G.TextManager():getText("crystal_juling"));
	juling_btn_onkey_jl_txt:setString(_G.TextManager():getText("crystal_juling_onekey"));
	
	tujian_title:setString(_G.TextManager():getText("tujianall_title"));
	
	tujian_chunjing_skill_txt:setString(_G.TextManager():getText("crystal_tujian_skill"));
	tujian_chunjing_collect_txt:setString(_G.TextManager():getText("crystal_tujian_collect_att"));
	tujian_all_collect_txt:setString(_G.TextManager():getText("crystal_tujian_all_collect_att"));
	tujian_collect_num_tips:setString(_G.TextManager():getText("crystal_tujian_collect_num_tips"));
	tujian_all_collect_empty:setString(_G.TextManager():getText("zanwu"));
	
	--guanzhu_title:setString(_G.TextManager():getText("crystal_guanzhu"))
	guanzhuGoBtnTxt:setString(_G.TextManager():getText("queding"))
	guanzhu_skill_empty_txt:setString(_G.TextManager():getText("zanwu"))
	
	guanzhu_change_btnTxt:setString(_G.TextManager():getText("crystal_guanzhu_btnChange"))
	guanzhuGo_tips:setString(_G.TextManager():getText2("crystal_guanzhu_goTips",""..rmb_extra))
	
	no_tips_txt:setString(_G.TextManager():getText("denglu_check"))
	tck_gz_btn_cancel_txt:setString(_G.TextManager():getText("zhujiemian_lianmeng_chengyuanselect_txt2"))
	tck_gz_btn_ok_txt:setString(_G.TextManager():getText("queding"))
	mMainCrystalSkillTab.nextSkill_max:setString(_G.TextManager():getText("crystal_lv_max"))
	juling_nextSkillShuoming_max:setString(_G.TextManager():getText("crystal_lv_max"))
	tck_jl_btn_cancel_txt:setText(_G.TextManager():getText("zhujiemian_lianmeng_chengyuanselect_txt2"))
	tck_jl_btn_ok_txt:setText(_G.TextManager():getText("queding"))
	tck_jl_tips:setText(_G.TextManager():getText("crystal_juling_expOver"))
	tujian_collect_tips:setString(_G.TextManager():getText("crystal_tujian_c_tips"))
	guanzhu_skill_tips:setString(_G.TextManager():getText("crystal_guanzhu_tck_skillTips"))
end

function initMainWidget()

	
	for i = 1,5 do
		member_entry_tab[i] = {}
		member_entry_tab[i].btn = _G.CTypeCast:findButton(rootNode,"btn_member_entry_"..i)
		member_entry_tab[i].sel = _G.CTypeCast:findImageView(rootNode,"memberSelectBox_"..i)
		member_entry_tab[i].empty = _G.CTypeCast:findButton(rootNode,"btn_member_"..i)
		member_entry_tab[i].emptyIcon = _G.CTypeCast:findImageView(rootNode,"memberEmpty_"..i)
		member_entry_tab[i].bg = _G.CTypeCast:findImageView(rootNode,"memberBg_"..i)
		member_entry_tab[i].icon = _G.CTypeCast:findImageView(rootNode,"memberIcon_"..i)
		member_entry_tab[i].gou = _G.CTypeCast:findImageView(rootNode,"memberGou_"..i)
		member_entry_tab[i].redPoint = _G.CTypeCast:findImageView(rootNode,"hero_redPoint_"..i)
		member_entry_tab[i].lv = _G.CTypeCast:findText(rootNode,"memberLv_"..i)
		--member_entry_tab[i].herolv = _G.CTypeCast:findText(rootNode,"lv"..i)
		member_entry_tab[i].redPoint:setVisible(false)
	end
	
	for i = 1, 3 do
		mMainCrystalTab[i] = {}
		mMainCrystalTab[i].layout = _G.CTypeCast:findLayout(rootNode,"addChunjing"..i)
		mMainCrystalTab[i].empty = _G.CTypeCast:findButton(rootNode,"btn_chunjing_empty"..i)
		mMainCrystalTab[i].itemBtn = _G.CTypeCast:findButton(rootNode,"btn_chunjing"..i)
		mMainCrystalTab[i].itemBg = _G.CTypeCast:findImageView(rootNode,"addChunjingBg"..i)
		mMainCrystalTab[i].itemkuang = _G.CTypeCast:findImageView(rootNode,"addChunjingkuang"..i)
		mMainCrystalTab[i].itemIcon = _G.CTypeCast:findImageView(rootNode,"addChunjingIcon"..i)
		mMainCrystalTab[i].itemLv = _G.CTypeCast:findText(rootNode,"addChunjingLv"..i)
	end
	
	mMainCrystalInfoTab.name = _G.CTypeCast:findText(rootNode,"chunjing_name")
	mMainCrystalInfoTab.lv = _G.CTypeCast:findText(rootNode,"chunjing_lv")
	mMainCrystalInfoTab.barTxt = _G.CTypeCast:findText(rootNode,"chunjing_bar_txt")
	mMainCrystalInfoTab.bar = _G.CTypeCast:findLoadingBar(rootNode,"chunjing_bar")
	mMainCrystalInfoTab.job = _G.CTypeCast:findImageView(rootNode,"chunjing_job")
	
	for i = 1, 3 do
		mMainCrystalShuXingTab[i] = {}
		mMainCrystalShuXingTab[i].panel = _G.CTypeCast:findLayout(rootNode,"shuxing_layout"..i)
		mMainCrystalShuXingTab[i].name = _G.CTypeCast:findText(rootNode,"shuxing_name"..i)
		mMainCrystalShuXingTab[i].value = _G.CTypeCast:findText(rootNode,"shuxing_value"..i)
		mMainCrystalShuXingTab[i].nextValue = _G.CTypeCast:findText(rootNode,"shuxing_nextValue"..i)
	end
	
	mMainCrystalSkillTab.curSkill = _G.CTypeCast:findText(rootNode,"curSkillShuoming")
	mMainCrystalSkillTab.nextSkill = _G.CTypeCast:findText(rootNode,"nextSkillShuoming")
	mMainCrystalSkillTab.nextSkill_max = _G.CTypeCast:findText(rootNode,"nextSkillShuoming_max")
	--main_title = _G.CTypeCast:findText(rootNode,"main_title")
	
	roleName = _G.CTypeCast:findText(rootNode,"roleName")
	rolezhuanjie = _G.CTypeCast:findText(rootNode,"rolezhuanjie")
	roleJob = _G.CTypeCast:findImageView(rootNode,"roleJob")
	roleIcon = _G.CTypeCast:findImageView(rootNode,"roleIcon")
	roleShengjie = _G.CTypeCast:findText(rootNode,"roleShengjie")
	fightPower = _G.CTypeCast:findTextBMFont(rootNode,"fightPower")
	--jixian_num = _G.CTypeCast:findTextBMFont(rootNode,"jixian_num")
	--jiuji_num = _G.CTypeCast:findTextBMFont(rootNode,"jiuji_num")
	--shen_num = _G.CTypeCast:findTextBMFont(rootNode,"shen_num")
	newRoleName = _G.RichText:create(roleName);
	RoleZhuanJie = _G.RichText:create(rolezhuanjie);
	roleShengjie = _G.RichText:create(roleShengjie);
	
	txttibu = _G.CTypeCast:findText(rootNode,"txttibu");
	--chunjing_skill_next_txt = _G.CTypeCast:findText(rootNode,"chunjing_skill_next_txt");
	
	for i = 1, 3 do
		main_crystal_icon_tab[i] = _G.CTypeCast:findImageView(rootNode,"main_crystal_icon"..i)
		mActions[i] = mAction:clone();
		main_crystal_icon_tab[i]:runAction(mActions[i]);
	end
	
	for i = 1,7 do
		mMainStarTab[i] = _G.CTypeCast:findImageView(rootNode,"chunjing_star_"..i)
		mMainheroStarTab[i] = _G.CTypeCast:findImageView(rootNode,"ball"..i)
	end
	
	
	
	main_empty_tab[1] = mMainCrystalTab[1].empty
	main_empty_tab[2] = mMainCrystalTab[2].empty
	main_empty_tab[3] = mMainCrystalTab[3].empty
	
	main_equip_tab[1] = mMainCrystalTab[1].itemBtn
	main_equip_tab[2] = mMainCrystalTab[2].itemBtn
	main_equip_tab[3] = mMainCrystalTab[3].itemBtn
	--main_equip_tab[4] = _G.CTypeCast:findLayout(rootNode,"chunjing_star_bg")
	--main_equip_tab[5] = mMainCrystalInfoTab.lv
	main_equip_tab[4] = mMainCrystalInfoTab.job
	--main_equip_tab[7] = mMainCrystalInfoTab.name
	--main_equip_tab[8] = mMainCrystalSkillTab.curSkill
	--main_equip_tab[9] = mMainCrystalSkillTab.nextSkill
	main_equip_tab[5] = mMainCrystalSkillTab.nextSkill_max
	--main_equip_tab[11] = mMainCrystalShuXingTab[1].name
	main_equip_tab[6] = mMainCrystalShuXingTab[1].value
	main_equip_tab[7] = mMainCrystalShuXingTab[1].nextValue
	--main_equip_tab[14] = mMainCrystalShuXingTab[2].name
	main_equip_tab[8] = mMainCrystalShuXingTab[2].value
	main_equip_tab[9] = mMainCrystalShuXingTab[2].nextValue
	--main_equip_tab[10] = mMainCrystalShuXingTab[3].name
	main_equip_tab[10] = mMainCrystalShuXingTab[3].value
	main_equip_tab[11] = mMainCrystalShuXingTab[3].nextValue
	
	main_rightteams = _G.CTypeCast:findLayout(rootNode,"main_rightteams")
end

function initJuLingWidget()

	juling_sel_tip = _G.CTypeCast:findText(rootNode,"juling_sel_tips")
	juling_sel_tips_bg = _G.CTypeCast:findImageView(rootNode,"juling_sel_tips_bg")
	juling_btn_item_empty = _G.CTypeCast:findButton(rootNode,"juling_btn_item_empty")
	juling_btn_sel_item = _G.CTypeCast:findButton(rootNode,"juling_btn_sel_item")
	
	juling_sel_item_Bg = _G.CTypeCast:findImageView(rootNode,"juling_sel_item_Bg")
	juling_sel_item_kuang = _G.CTypeCast:findImageView(rootNode,"juling_sel_item_kuang")
	juling_sel_item_Icon = _G.CTypeCast:findImageView(rootNode,"juling_sel_item_Icon")
	--juling_job = _G.CTypeCast:findImageView(rootNode,"juling_job")
	juling_name = _G.CTypeCast:findText(rootNode,"juling_name")
	juling_lv = _G.CTypeCast:findText(rootNode,"juling_sel_item_Lv")
	juling_bar = _G.CTypeCast:findLoadingBar(rootNode, "juling_bar");
	juling_preview_bar = _G.CTypeCast:findLoadingBar(rootNode, "juling_preview_bar");
	juling_preview_bar_txt = _G.CTypeCast:findText(rootNode,"juling_preview_bar_txt")
	juling_bar_txt = _G.CTypeCast:findText(rootNode,"juling_bar_txt")
	juling_curSkillShuoming = _G.CTypeCast:findText(rootNode,"juling_curSkillShuoming")
	juling_nextSkillShuoming = _G.CTypeCast:findText(rootNode,"juling_nextSkillShuoming")
	juling_nextSkillShuoming_max = _G.CTypeCast:findText(rootNode,"juling_nextSkillShuoming_max")
	juling_curSkillShuoming_sroll = _G.CTypeCast:findScrollView(rootNode, "juling_curSkillShuoming_scroll");
	juling_nextSkillShuoming_sroll = _G.CTypeCast:findScrollView(rootNode, "juling_nextSkillShuoming_scroll");
	
	--juling_curSkillShuoming = _G.RichText:create(juling_curSkillShuoming);
	--juling_nextSkillShuoming = _G.RichText:create(juling_nextSkillShuoming);
	
	for i = 1,3 do
		juling_sel_shuxing_tab[i] = {}
		juling_sel_shuxing_tab[i].layer = _G.CTypeCast:findLayout(rootNode,"juling_sel_shuxing_layout"..i)
		juling_sel_shuxing_tab[i].name = _G.CTypeCast:findText(rootNode,"juling_sel_shuxing_name"..i)
		juling_sel_shuxing_tab[i].value = _G.CTypeCast:findText(rootNode,"juling_sel_shuxing_value"..i)
		juling_sel_shuxing_tab[i].nextValue = _G.CTypeCast:findText(rootNode,"juling_sel_shuxing_nextValue"..i)
	end
	
	local juling_sel_skill_empty_bg = _G.CTypeCast:findLayout(rootNode,"juling_sel_skill_empty_bg")
	local juling_sel_shuxing_empty_bg = _G.CTypeCast:findLayout(rootNode,"juling_sel_shuxing_empty_bg")
	local juling_sel_info_empty_bg = _G.CTypeCast:findLayout(rootNode,"juling_sel_info_empty_bg")
	juling_sel_skill_empty_bg:setVisible(false)
	juling_sel_shuxing_empty_bg:setVisible(false)
	juling_sel_info_empty_bg:setVisible(false)
	
	juling_list = _G.CTypeCast:findListView(rootNode, "juling_list");
	local layer = _G.UIManager():getUIViewByName("Item_beibao_crystal"):getLayout():findChildByName("itemLayout");
	mJulingItemLayout = _G.CTypeCast:cast_Layout(layer);
	
	--juling_title = _G.CTypeCast:findText(rootNode,"juling_title")
	--juling_lv_txt = _G.CTypeCast:findText(rootNode,"juling_lv_txt")
	--juling_sel_skill_next_txt = _G.CTypeCast:findText(rootNode,"juling_sel_skill_next_txt")
	
	juling_sel_info_empty_txt = _G.CTypeCast:findText(rootNode,"juling_sel_info_empty_txt")
	juling_sel_shuxing_empty_txt = _G.CTypeCast:findText(rootNode,"juling_sel_shuxing_empty_txt")
	jl_curSkill_empty = _G.CTypeCast:findText(rootNode,"jl_curSkill_empty")
	jl_nextSkill_empty = _G.CTypeCast:findText(rootNode,"jl_nextSkill_empty")
	juling_r_tips1 = _G.CTypeCast:findText(rootNode,"juling_r_tips1")
	--juling_r_tips2 = _G.CTypeCast:findText(rootNode,"juling_r_tips2")
	juling_btn_onkey_jl_txt = _G.CTypeCast:findText(rootNode,"juling_btn_onkey_jl_txt")
	juling_btn_jl_txt = _G.CTypeCast:findText(rootNode,"juling_btn_jl_txt")
	
	tanchukuang_juling_layout = _G.CTypeCast:findLayout(rootNode,"tanchukuang_juling_layout")
	tck_jl_tips = _G.CTypeCast:findText(rootNode,"tck_jl_tips")
	tck_jl_btn_cancel_txt = _G.CTypeCast:findText(rootNode,"tck_jl_btn_cancel_txt")
	tck_jl_btn_ok_txt = _G.CTypeCast:findText(rootNode,"tck_jl_btn_ok_txt")
	
	juling_empty_tab[1] = juling_btn_item_empty
	
	--juling_equip_tab[1] = juling_lv_txt
	juling_equip_tab[1] = juling_lv
	--juling_equip_tab[3] = juling_job
	juling_equip_tab[2] = juling_name
	juling_equip_tab[3] = juling_sel_tip
	--juling_equip_tab[6] = juling_sel_shuxing_tab[1].name
	--juling_equip_tab[7] = juling_sel_shuxing_tab[2].name
	--juling_equip_tab[8] = juling_sel_shuxing_tab[3].name
	juling_equip_tab[4] = juling_sel_shuxing_tab[1].value
	juling_equip_tab[5] = juling_sel_shuxing_tab[2].value
	juling_equip_tab[6] = juling_sel_shuxing_tab[3].value
	juling_equip_tab[7] = juling_sel_shuxing_tab[1].nextValue
	juling_equip_tab[8] = juling_sel_shuxing_tab[2].nextValue
	juling_equip_tab[9] = juling_sel_shuxing_tab[3].nextValue
	juling_equip_tab[10] = juling_nextSkillShuoming_max
	--juling_equip_tab[16] = juling_curSkillShuoming_sroll
	--juling_equip_tab[17] = juling_nextSkillShuoming_sroll
	
end

function initTuJianWidget()
	local layer = _G.UIManager():getUIViewByName("Item_crystal_tujian"):getLayout():findChildByName("itemLayout");
	tujian_item_layout = _G.CTypeCast:cast_Layout(layer);
	local layer2 = _G.UIManager():getUIViewByName("Item_crystal_collect_shuxing"):getLayout():findChildByName("itemLayout");
	tujian_collect_item_layout = _G.CTypeCast:cast_Layout(layer2);
	
	tujian_all_collect_empty = _G.CTypeCast:findText(rootNode,"tujian_all_collect_empty")
	tujian_chunjing_skill_name = _G.CTypeCast:findText(rootNode,"tujian_chunjing_skill_name")
	tujian_chunjing_skill_shuoming = _G.CTypeCast:findText(rootNode,"tujian_chunjing_skill_shuoming")
	tujian_collect_shuxing = _G.CTypeCast:findText(rootNode,"tujian_collect_shuxing")
	tujian_collect_tips = _G.CTypeCast:findText(rootNode,"tujian_collect_tips")
	tujian_collect_num_tips = _G.CTypeCast:findText(rootNode,"tujian_collect_num_tips")
	tujian_collect_num = _G.CTypeCast:findText(rootNode,"tujian_collect_num")
	tujian_collect_shuxing_list = _G.CTypeCast:findListView(rootNode,"tujian_collect_shuxing_list")
	tujian_list = _G.CTypeCast:findListView(rootNode,"tujian_list")
	
	tujian_chunjing_name = _G.CTypeCast:findText(rootNode,"tujian_chunjing_name")  
	tujian_chunjing_icon = _G.CTypeCast:findImageView(rootNode,"tujian_chunjing_icon")    
	tujian_chunjing_bg = _G.CTypeCast:findImageView(rootNode,"tujian_chunjing_bg")    
	tujian_job_icon = _G.CTypeCast:findImageView(rootNode,"tujian_job_icon")    
	tujian_title = _G.CTypeCast:findText(rootNode,"tujian_title") 
	tujian_chanchu_tips = _G.CTypeCast:findText(rootNode,"tujian_chanchu_tips") 
	tujian_chunjing_skill_txt = _G.CTypeCast:findText(rootNode,"tujian_chunjing_skill_txt") 
	tujian_chunjing_collect_txt = _G.CTypeCast:findText(rootNode,"tujian_chunjing_collect_txt") 
	tujian_all_collect_txt = _G.CTypeCast:findText(rootNode,"tujian_all_collect_txt") 
	tujian_collect_num_tips = _G.CTypeCast:findText(rootNode,"tujian_collect_num_tips") 
	
	tujian_collect_shuxing = _G.RichText:create(tujian_collect_shuxing)
	
	mTujianAction = mAction:clone()
	tujian_chunjing_icon:runAction(mTujianAction)
	
end

function initGuanzhuWidget()
	--guanzhu_title = _G.CTypeCast:findText(rootNode,"guanzhu_title")
	guanzhu_change_btnTxt = _G.CTypeCast:findText(rootNode,"guanzhu_change_btnTxt")
	guanzhu_skill_empty_txt = _G.CTypeCast:findText(rootNode,"guanzhu_skill_empty_txt")
	guanzhu_skill_txt = _G.CTypeCast:findText(rootNode,"guanzhu_skill_txt")
	guanzhuGo_tips = _G.CTypeCast:findText(rootNode,"guanzhuGo_tips")
	guanzhuTips_checkBox = _G.CTypeCast:findCheckBox(rootNode,"guanzhuTips_checkBox")
	guanzhuGoBtnTxt = _G.CTypeCast:findText(rootNode,"guanzhuGoBtnTxt")
	guanzhuGoRmbTxt = _G.CTypeCast:findText(rootNode,"guanzhuGoRmbTxt")
	guanzhuGoRmbIcon = _G.CTypeCast:findImageView(rootNode,"guanzhuGoRmbIcon")
	guanzhu_icon = _G.CTypeCast:findImageView(rootNode,"guanzhu_icon")
	guanzhu_icon_r = _G.CTypeCast:findImageView(rootNode,"guanzhu_icon_r")
	
	guanzhu_empty_table[1] = guanzhu_skill_empty_txt
	
	guanzhu_equip_table[1] = _G.CTypeCast:findLayout(rootNode,"guanzhu_info_bg")
	guanzhu_equip_table[2] = _G.CTypeCast:findLayout(rootNode,"guanzhu_shuxing_layout")
	guanzhu_equip_table[3] = guanzhu_skill_txt
	
	guanzhu_info_table.heroName = _G.CTypeCast:findText(rootNode,"guanzhu_hero_name")
	guanzhu_info_table.crystalName = _G.CTypeCast:findText(rootNode,"guanzhu_name")
	guanzhu_info_table.lv = _G.CTypeCast:findText(rootNode,"guanzhu_lv")
	guanzhu_info_table.barTxt = _G.CTypeCast:findText(rootNode,"guanzhu_bar_txt")
	guanzhu_info_table.bar = _G.CTypeCast:findLoadingBar(rootNode,"guanzhu_bar")
	guanzhu_info_table.job = _G.CTypeCast:findImageView(rootNode,"guanzhu_job")
	
	for i = 1,3 do
		guanzhu_shuxing_table[i] = {}
		guanzhu_shuxing_table[i].panel = _G.CTypeCast:findLayout(rootNode,"guanzhu_layout"..i)
		guanzhu_shuxing_table[i].name = _G.CTypeCast:findText(rootNode,"guanzhu_name"..i)
		guanzhu_shuxing_table[i].value = _G.CTypeCast:findText(rootNode,"guanzhu_value"..i)
	end
	guanzhuGoRmbTxt:setString(""..rmb_guanzhu)
	
	tck_gz_tips = _G.CTypeCast:findText(rootNode,"tck_gz_tips")
	no_tips_txt = _G.CTypeCast:findText(rootNode,"no_tips_txt")
	no_tips_check = _G.CTypeCast:findCheckBox(rootNode,"no_tips_check")
	tck_gz_btn_cancel_txt = _G.CTypeCast:findText(rootNode,"tck_gz_btn_cancel_txt")
	tck_gz_btn_ok_txt = _G.CTypeCast:findText(rootNode,"tck_gz_btn_ok_txt")
	guanzhu_skill_tips = _G.CTypeCast:findText(rootNode,"guanzhu_skill_tips")
	tanchukuang_guanzhu_layout = _G.CTypeCast:findLayout(rootNode,"tanchukuang_guanzhu_layout")

	tanchukuang_guanzhu_layout:setVisible(false)
	
	mGuanzhuAction = mAction:clone()
	guanzhu_icon:runAction(mGuanzhuAction)
	
	for i = 1,7 do
		mGuanzhuStarTab[i] = _G.CTypeCast:findImageView(rootNode,"guanzhu_star_"..i)
	end
	guanzhu_icon_r_bg = _G.CTypeCast:findLayout(rootNode,"guanzhu_icon_r_bg")
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2,_arg3)
	if _ue == _G.UE_SHOW then
		main_hero_sel_index = 1
		curType = _arg0
		local type1 = _arg0;
		
			if type1 == _G.OPEN_BAG_TYPE.NORMAL_OPEN then
			--if _arg1 == nil then 
				--beibao_right_btns_state_change(_G.CRYSTAL_STATE.CHUNJING, true);
			--else 
				--beibao_right_btns_state_change(_G.tonumber(_arg1), true);
			--end
		end
		
		isSingleHero = false
		if _arg1 == "single_hero" then
			isSingleHero = true
			mMainSelHeroId = _arg2
			
			if _arg3 == "isWorldAttact" then
				mWorldTeamType = _G._WorldTeamType_Attack
				mWorldTeamTypeStr = _arg3
			elseif _arg3 == "isWorldDefend" then
				mWorldTeamType = _G._WorldTeamTypes_Defend
				mWorldTeamTypeStr = _arg3
			else
				mWorldTeamType = _G._WorldTeamType_None
				mWorldTeamTypeStr = ""
			end
		end
		
		showGnLayout()
		this:show();
	elseif _ue == _G.UE_HIDE then
		this:hide();
	elseif _ue == _G.UE_UPDATE then
		if _arg0 == "newMember" or _arg0 == "replaceMember" then
			main_hero_sel_index = _G.tonumber(_arg1) + 1;
			setRightMemberInfo()
			setSelHero();
		elseif _arg0 == "juling_selItem" then  --纯晶选择界面返回
			juling_sel_bagId = _arg1
			updatJulingLeftInfo()
		elseif _arg1 == "crystal_equip_change" then  --纯晶装备 卸载结果返回
			local pos = _arg0
			local heroIdStr = _arg2
			local bagId = _arg3
			
			if mMainSelHeroId == heroIdStr then
				updateChunJingRightInfo(true)
			end
			
			if isSingleHero then
				_G.UIManager():FireEvent1s(_G.UE_UPDATE,"crystal_equip_change","zhujiemian_hero")
			end
			
		elseif _arg0 == "crystal_juling_upgrade" then
			updatJulingLeftInfo()
			if isSingleHero then
				_G.UIManager():FireEvent1s(_G.UE_UPDATE,"crystal_juling_upgrade","zhujiemian_hero")
			end
		elseif _arg0 == "guanzhu_selItem" then --纯晶灌注选择界面返回
			mGuanzhu_sel_bagId = _arg1
			updateGuanzhuShowInfo()
		elseif _arg0 == "crystal_guanzhu_success" then --纯晶灌注成功 使用新的
			mGuanzhu_sel_bagId = _arg1
			updateGuanzhuShowInfo()
			if isSingleHero then
				_G.UIManager():FireEvent1s(_G.UE_UPDATE,"crystal_guanzhu_success","zhujiemian_hero")
			end
		end
	end

end

function onLoadJson(_result, _jsonString)
	_G.print("===========_jsonString:".._jsonString);
	local content = _G.cjson.decode(_jsonString);
end

function onClick(_sender)
	local name = _sender:getName();
	if name == "tujian_back_btn" or name == "juling_btn_back" or name == "main_btn_back" or name == "guanzhu_btn_back" then	
		this:close();
	elseif name == "chunjing_btn" then 
		curType = TYPE_MAIN
		showGnLayout()
	elseif name == "jujing_btn" then 
		curType = TYPE_JULING
		showGnLayout()
	elseif name == "guanzhu_btn" then
		curType = TYPE_GUANZHU
		showGnLayout()
	elseif name == "tujian_btn" then
		curType = TYPE_TUJIAN
		showGnLayout()
	elseif _G.SuperTools():hasTag(name, "btn_chunjing_empty") == true then
		local index = _G.string.gsub(name,"btn_chunjing_empty","")
		_G.UIManager():FireEvent3s(_G.UE_SHOW, "crystal_equip",""..index, ""..mMainSelHeroId ,"tanchu_crystal_choose");
	elseif _G.SuperTools():hasTag(name, "btn_chunjing") == true then
		local index = _G.string.gsub(name,"btn_chunjing","")
		_G.UIManager():FireEvent3s(_G.UE_SHOW, "crystal_equip",""..index, ""..mMainSelHeroId ,"tanchu_crystal_choose");
	elseif name == "juling_btn_sel_item" or name == "juling_btn_item_empty" then
		_G.UIManager():FireEvent2s(_G.UE_SHOW, "crystal_juling", juling_sel_bagId,"tanchu_crystal_choose");
	elseif name == "juling_btn_onkey_jl" then
		_G.UIManager():FireEvent1s(_G.UE_SHOW, ""..juling_sel_bagId, "tanchu_crystal_bacth");
	elseif name == "juling_btn_jl" then
		jujing_go(true)
	elseif name == "guanzhu_change_btn" then
		_G.UIManager():FireEvent2s(_G.UE_SHOW, "crystal_guanzhu", ""..mGuanzhu_sel_bagId ,"tanchu_crystal_choose");
	elseif name == "guanzhuGoBtn" then
		guanzhuGo()
	elseif name == "tck_gz_btn_cancel" then
		tanchukuang_guanzhu_layout:setVisible(false)
	elseif name == "tck_gz_btn_ok" then
		tanchukuang_guanzhu_layout:setVisible(false)
		local state = no_tips_check:getSelectedState()
		isShowGuanzhuKuang = not state
		sendGuanzhuCmd()
	elseif name == "tck_jl_btn_cancel" then
		tanchukuang_juling_layout:setVisible(false)
	elseif name == "tck_jl_btn_ok" then
		jujing_go(false)
		tanchukuang_juling_layout:setVisible(false)
	elseif name == "crystal_guize_btn" then
		_G.UIManager():FireEvent1s(_G.UE_SHOW, "crystal_guize_shuo", "tanchu_zuiqiangwangzhe_guizeshuoming");
	end
end

function beibao_right_btns_state_change(state, forceRefresh)	
	if forceRefresh ~= true then
		if state == mCurState then 
			return;
		end
	end
	_G.Print("change state "..state);
	mCurState = state;
	mCurItem = nil;
	mCurBagId = -1;
	mCurIndex = -1;
	
	for loop =1, #rightBtnTab do
		if mCurState == loop then
		--	listViewTab[loop]:setVisible(true);
			--rightBtnText[loop]:loadTexture(rightTextSelected[loop]);
			--rightLoadDataFunc[loop]();       --调用相应的加载函数加载右侧物品数据
			rightBtnTab[loop]:loadTextureNormal(rightBtnPress[loop]);    
			rightBtnTab[loop]:loadTexturePressed(rightBtnNormal[loop]);   
			rightBtnTab[loop]:restoreLastContentSize();       --加载图片后，图片大小会变成原图大小，需要重新设置成原来的大小
		--	listViewTab[loop]:scrollToTop(0, false);
		else
		--	listViewTab[loop]:setVisible(false);
			--rightBtnText[loop]:loadTexture(rightTextNormal[loop]);
			rightBtnTab[loop]:loadTextureNormal(rightBtnNormal[loop]);   
			rightBtnTab[loop]:loadTexturePressed(rightBtnPress[loop]); 
			rightBtnTab[loop]:restoreLastContentSize();       --加载图片后，图片大小会变成原图大小，需要重新设置成原来的大小
		end
	
	end
end

function onTouch(_sender, _type)
	local name = _sender:getName();
	if _G.SuperTools():hasTag(name, "btn_member") == true or _G.SuperTools():hasTag(name, "btn_member_entry") == true then
		local index = _G.SuperTools():getNumByWidgetName(name, "_") - 1;
		
		if index == main_hero_sel_index - 1 then
			return
		end
		
		if index < _G.TeamManager():getMemberNum() then
				--该位置有人,点击无效
			main_hero_sel_index = index + 1;
			setSelHero()
			return;
		end
		--判断是否解锁
		local teamLv = _G.UserManager():getLevel();
		if teamLv < _G.TeamSeatUnlockLvMap[index] then
			local str = _G.TeamSeatUnlockLvMap[index].."";
			_G.MsgBox():addConfirmAgain2("", _G.TextManager():getText2("Tips", str), "", "");
			return;
		end
		_G.UIManager():getUIViewByName("tanchu_shangzhenxuanze_yxhb"):setUserString("SrcUIName", this:getName());

		_G.UIManager():FireEvent2s(_G.UE_SHOW, "newMember", ""..index, "tanchu_shangzhenxuanze_yxhb");
	elseif name == "guanzhuTips_checkBox" and _type == 2 then
		guanzhu_check_click()
	end
end

--页签切换
function showGnLayout()
	_G.Print("curType : "..curType)
	
	for i = 1,#gn_layout_tab do
		gn_layout_tab[i]:setVisible(false)
	end
	gn_layout_tab[curType]:setVisible(true)
	
	for i = 1,#leftBtn_tab do
		--leftBtn_tab[i].sel:setVisible(false)
		--leftBtn_tab[i].normal:setVisible(true)
		--leftBtn_tab[i].icon:loadTexture(leftBtn_iconId[i].normal);
		leftBtn_tab[i].text:setTextColor(_G.MyColor4B.NORMAL);
	end
	--leftBtn_tab[curType].sel:setVisible(true)
	--leftBtn_tab[curType].normal:setVisible(false)
	leftBtn_tab[curType].text:setTextColor(_G.MyColor4B.SEL);
	--leftBtn_tab[curType].icon:loadTexture(leftBtn_iconId[curType].sel);
	
	tanchukuang_juling_layout:setVisible(false)
	gn_layout_function[curType]()
	beibao_right_btns_state_change(curType, true);
end

--设置显示页签内容 start
function setMainInfo()
	setRightMemberInfo()
	setSelHero()
end

function setJuLingInfo()

	local num = _G.TeamManager():getMemberNum();
	mJulingSelHeroId = ""
	juling_sel_bagId = ""
	
	if isSingleHero == false then
		for i = 0,num - 1 do
			local heroId = _G.TeamManager():getHeroIdByIndex(i);
			if heroId ~= "" then
				local heroProp = _G.HeroManager():getHeroFromCallMap(heroId):getProperty();
				local equipCrystalSize = heroProp:getEquipCrystalSize()
				_G.print("equipCrystalSize"..equipCrystalSize)
				if equipCrystalSize > 0 then
					mJulingSelHeroId = heroId
					break
				end
			end
		end
	else
		local heroProp = _G.HeroManager():getHeroFromCallMap(mMainSelHeroId):getProperty();
		local equipCrystalSize = heroProp:getEquipCrystalSize()
		_G.print("equipCrystalSize"..equipCrystalSize)
		if equipCrystalSize > 0 then
			mJulingSelHeroId = mMainSelHeroId
		end
	end
	
	if mJulingSelHeroId == "" then
		for i = 1, #juling_empty_tab do
			juling_empty_tab[i]:setVisible(true)
		end
		for i = 1, #juling_equip_tab do
			juling_equip_tab[i]:setVisible(false)
		end
	else
		for i = 1, #juling_empty_tab do
			juling_empty_tab[i]:setVisible(false)
		end
		for i = 1, #juling_equip_tab do
			juling_equip_tab[i]:setVisible(true)
		end
		
		--默认显示队伍前面精灵的 第一个装备的纯晶
		local heroProp = _G.HeroManager():getHeroFromCallMap(mJulingSelHeroId):getProperty();
		local heroCrystal_St = heroProp:getHeroCrystalByPart(1);
		juling_sel_bagId = heroCrystal_St.mCrystalShareId
	end
	
	updatJulingLeftInfo()
	
end

function setGuanZhuInfo()

	local num = _G.TeamManager():getMemberNum();
	mGuanzhu_sel_bagId = ""
	local curHeroId = ""
	
	if isSingleHero == false then
		for i = 0,num - 1 do
			local heroId = _G.TeamManager():getHeroIdByIndex(i);
			if heroId ~= "" then
				local heroProp = _G.HeroManager():getHeroFromCallMap(heroId):getProperty();
				local equipCrystalSize = heroProp:getEquipCrystalSize()
				if equipCrystalSize > 0 then
					curHeroId = heroId
					break
				end
			end
		end
	else
		local heroProp = _G.HeroManager():getHeroFromCallMap(mMainSelHeroId):getProperty();
		local equipCrystalSize = heroProp:getEquipCrystalSize()
		_G.print("equipCrystalSize"..equipCrystalSize)
		if equipCrystalSize > 0 then
			curHeroId = mMainSelHeroId
		end
	end
	

	if curHeroId == "" then
	else
		--默认显示队伍前面精灵的 第一个装备的纯晶
		local heroProp = _G.HeroManager():getHeroFromCallMap(curHeroId):getProperty();
		local heroCrystal_St = heroProp:getHeroCrystalByPart(1);
		mGuanzhu_sel_bagId = heroCrystal_St.mCrystalShareId
	end
	
	guanzhuTips_checkBox:setSelectedState(false)
	no_tips_check:setSelectedState(false)
	updateGuanzhuShowInfo()
end

function setTujianInfo()
	showTuJianList()
end
--设置显示页签内容 end

--***********主界面显示设置***********
--设置上阵队伍
function setRightMemberInfo()

	if isSingleHero then
		main_rightteams:setVisible(false)
		return
	end
	main_rightteams:setVisible(true)
	
	local teamLv = _G.UserManager():getLevel();
	local num = _G.TeamManager():getMemberNum();
	local size = _G.TeamManager():getTeamCapacity();
	
	for i = 0,#member_entry_tab - 1 do
		if teamLv >= _G.TeamSeatUnlockLvMap[i] then
			if i < num then
				local heroId = _G.TeamManager():getHeroIdByIndex(i);
				if heroId ~= "" then
					local heroProp = _G.HeroManager():getHeroFromCallMap(heroId):getProperty();
					local heroBasicProp = heroProp:getHeroData();
					
					member_entry_tab[i + 1].empty:setVisible(false)
					member_entry_tab[i + 1].btn:setVisible(true)
					member_entry_tab[i + 1].icon:loadTexture(heroBasicProp.photoId)
					member_entry_tab[i + 1].bg:loadTexture("".._G.itemBackgroundMap[heroProp:getStar()])
					member_entry_tab[i + 1].gou:loadTexture(_G.itemKuangMap[heroProp:getStar()])
					member_entry_tab[i + 1].lv:setString("lv "..heroProp:getLevel());
					_G.Print("heroProp:getLevel()++++++======"..heroProp:getLevel())
								
				end
			else
				member_entry_tab[i + 1].empty:setVisible(true)
				member_entry_tab[i + 1].btn:setVisible(false)
				member_entry_tab[i + 1].icon:loadTexture("5073")  --加号
			end
		else
			member_entry_tab[i + 1].empty:setVisible(true)
			member_entry_tab[i + 1].btn:setVisible(false)
			member_entry_tab[i + 1].icon:loadTexture("5072")  --锁
		end
	end
end


--切换精灵
function setSelHero()
--[[kuang
local teamLv = _G.UserManager():getLevel();
local num = _G.TeamManager():getMemberNum();
for i = 0, #member_entry_tab do
			if teamLv >= _G.TeamSeatUnlockLvMap[i] then
				--已开放
				if i < num then
					local heroId = _G.TeamManager():getHeroIdByIndex(i);
					if heroId ~= "" then
	local heroProp = _G.HeroManager():getHeroFromCallMap(heroId):getProperty();
	local heroBasicProp = heroProp:getHeroData();
	member_entry_tab[i].gou:loadTexture("".._G.itemKuangMap[heroProp:getStar()]);
				end
			end
		end
	end
		]]			
					
	for i = 1, #member_entry_tab do
		member_entry_tab[i].sel:setVisible(false)
		member_entry_tab[i].gou:setVisible(true)
	end
	
	member_entry_tab[main_hero_sel_index].sel:setVisible(true)
	member_entry_tab[main_hero_sel_index].gou:setVisible(true)
	
	local heroId = _G.TeamManager():getHeroIdByIndex(main_hero_sel_index - 1);
	
	if isSingleHero then
		heroId = mMainSelHeroId
	else
		mMainSelHeroId = heroId
	end
	
	
	if heroId ~= "" then
		local heroProp = _G.HeroManager():getHeroFromCallMap(heroId):getProperty();
		local heroBasicProp = heroProp:getHeroData();
		local crystalSize = heroProp:getEquipCrystalSize();
		local curHeroFinalProp = _G.HeroManager():getHeroFromCallMap(heroId):getFightDataForView(true);
		
		local power = getFightPower(_G.HeroManager():getHeroFromCallMap(heroId))
		
		fightPower:setString(""..power)
		_G.SuperTools():removeAllSpine(roleIcon);
		_G.SuperTools():displaySpine(roleIcon, heroBasicProp.cardSpineId,"action0",0.8,_G.SPINE_SHOW_CHUNJING,true);
		roleJob:loadTexture(""..heroBasicProp.jobIcon);
		
		local curRebirthLv = heroProp:getRebirthLv();
		local curStrengtrhenLv = heroProp:getStrengthenLv();
	
		local msgStr = " ";
		if curRebirthLv > 0 then
			msgStr = msgStr..curRebirthLv.. _G.TextManager():getText("z");
		end
		if --[[curStrengtrhenLv <= 20 and]] curStrengtrhenLv > 0 then
			msgStr = msgStr.." +"..curStrengtrhenLv
		end
		newRoleName:setString(heroBasicProp.name)
		RoleZhuanJie:setString("#26fef1"..msgStr)
	
		if curStrengtrhenLv > 0 then
			local showLv,color,name = _G.getHeroShowStrengthenLvAndColor(curStrengtrhenLv)
			local contentSize = newRoleName:getRealSize();
			roleShengjie:setString(color..""..name);
			--jixian_num:setString("+"..showLv)
			--jiuji_num:setString("+"..showLv)
			--shen_num:setString("+"..showLv)
		
			roleShengjie:setPositionXY(contentSize.width + 10,13.25)
		
			local contentSize2 = roleShengjie:getRealSize();
			--jixian_num:setPositionXY(contentSize.width + 60 + contentSize2.width + 26,27.05)
			--jiuji_num:setPositionXY(contentSize.width + 60 + contentSize2.width + 26,27.05)
			--shen_num:setPositionXY(contentSize.width + 60 + contentSize2.width + 26,27.05)
		end
	
		--[[if curStrengtrhenLv <= 20 then
			roleShengjie:setVisible(false)
			jixian_num:setVisible(false)
			jiuji_num:setVisible(false)
			shen_num:setVisible(false)
		elseif curStrengtrhenLv <= 30 and curStrengtrhenLv > 20 then
			roleShengjie:setVisible(true)
			jixian_num:setVisible(true)
			jiuji_num:setVisible(false)
			shen_num:setVisible(false)
		elseif curStrengtrhenLv <= 40 and curStrengtrhenLv > 30 then
			roleShengjie:setVisible(true)
			jixian_num:setVisible(false)
			jiuji_num:setVisible(true)
			shen_num:setVisible(false)
		elseif curStrengtrhenLv <= 50 and curStrengtrhenLv > 40 then
			roleShengjie:setVisible(true)
			jixian_num:setVisible(false)
			jiuji_num:setVisible(false)
			shen_num:setVisible(true)
		end]]
	end
	
	updateChunJingRightInfo(false)
end

function updateChunJingRightInfo(_showGradientTips)

	--当前只能装备一个纯晶
	for i = 2,3 do
		mMainCrystalTab[i].layout:setVisible(false)
	end
	
	for i = 1,3 do
		main_crystal_icon_tab[i]:setVisible(false)
	end
	
	
	if mMainSelHeroId == "" then
		return
	end
	local heroProp = _G.HeroManager():getHeroFromCallMap(mMainSelHeroId):getProperty();
	local crystalSize = heroProp:getEquipCrystalSize();		
	local power = getFightPower(_G.HeroManager():getHeroFromCallMap(mMainSelHeroId));
	local lastStr = fightPower:getStringValue();
		if lastStr ~= (""..power) and _showGradientTips then
			local ret = _G.tonumber(power) - _G.tonumber(lastStr);
			if ret > 0 then
				_G.SuperTools():createGradientTips(fightPower, "+"..ret, _G.FIGHTIMG_ID, 0, -180);
			elseif ret < 0 then
				_G.SuperTools():createGradientTips(fightPower, ""..ret, _G.FIGHTIMG_ID, 0, -180);
			end
		end	
	fightPower:setString(""..power)
	lv:setString("LV "..heroProp:getLevel());
	setBallNum(heroProp:getStar());
	if crystalSize <= 0 then
		mMainCrystalInfoTab.barTxt:setText("0/0")
		mMainCrystalInfoTab.bar:setPercent(0)
		
		mMainCrystalInfoTab.name:setString(_G.TextManager():getText("crystal_empty_name"))
		mMainCrystalInfoTab.lv:setString("LV--")
		for i = 1,3 do
			mMainCrystalShuXingTab[i].name:setString(_G.TextManager():getText("crystal_empty_shuxing_"..i))
		end
		mMainCrystalSkillTab.curSkill:setString(_G.TextManager():getText("crystal_empty_skill"))
		mMainCrystalSkillTab.nextSkill:setString(_G.TextManager():getText("crystal_empty_skill"))
		for i = 1,7 do
			if i <= 4 then
				mMainStarTab[i]:loadTexture(5005)
			else
			mMainStarTab[i]:loadTexture(5006)
			end
		end
		
		
		for i = 1, #main_empty_tab do
			main_empty_tab[i]:setVisible(true)
		end
		for i = 1, #main_equip_tab do
			main_equip_tab[i]:setVisible(false)
		end
		return
	end
	for i = 1, #main_empty_tab do
		main_empty_tab[i]:setVisible(false)
	end
	for i = 1, #main_equip_tab do
	_G.Print("main_equip_tab1====="..#main_equip_tab)
	_G.Print("main_equip_tab2====="..i)
		main_equip_tab[i]:setVisible(true)
	end
	
	for i = 1,3 do
		if mActions[i]:isPlaying() == false then
			mActions[i]:pause();
		end
	end
	
	local equipCrystalSize = heroProp:getEquipCrystalSize()
	for i = 1,equipCrystalSize do

		local heroCrystal_St = heroProp:getHeroCrystalByPart(i)
		local crystalBagId = heroCrystal_St.mCrystalShareId
		local itemSt = _G.BagManager():getItemByBagId(crystalBagId)
		local itemBase = itemSt.baseData;--获取物品基础属性
		local photoId = itemBase.photoId;
		local starLv = itemBase.startLv;
		local bgIcon = _G.getPinjieBackground(starLv);
		local kuangIcon = _G.getPinjieColor(starLv);
		_G.Print("kuangIcon+============"..kuangIcon)
		local crystalLv = itemSt.forgeLv;
		
		mMainCrystalTab[i].itemBg:loadTexture(bgIcon)
		mMainCrystalTab[i].itemIcon:loadTexture(photoId)
		mMainCrystalTab[i].itemkuang:loadTexture(kuangIcon)
		mMainCrystalTab[i].itemLv:setString("Lv "..crystalLv)
		
		if mActions[i]:isPlaying() == false then
			mActions[i]:play("crystalFloat", true);
		else
			mActions[i]:resume()
		end
		main_crystal_icon_tab[i]:setVisible(true)
		main_crystal_icon_tab[i]:loadTexture(photoId)
	end
	
	setEquipCrystalInfo(1)
	
end

function setBallNum(_num)
	for i = 1, #mMainheroStarTab do
		if i <= _num then
			mMainheroStarTab[i]:loadTexture("5005");
		else
			mMainheroStarTab[i]:loadTexture("5006");
		end
	end
end

--选择精灵装备的纯晶
function setEquipCrystalInfo(_index)
	local heroProp = _G.HeroManager():getHeroFromCallMap(mMainSelHeroId):getProperty();
	local heroCrystal_St = heroProp:getHeroCrystalByPart(_index)
	local crystalBagId = heroCrystal_St.mCrystalShareId
	local itemSt = _G.BagManager():getItemByBagId(crystalBagId)
	local itemId = itemSt.id;
	local crystalLv = itemSt.forgeLv;
	local crystalCurExp = itemSt.strengthenLv;
	local itemBase = itemSt.baseData;--获取物品基础属性
	local photoId = itemBase.photoId;
	local starLv = itemBase.startLv;
	_G.Print("starLv====="..starLv)
	local name = itemBase.name;
	local bgIcon = _G.getPinjieBackground(starLv);
	local crystalAttributeType = itemBase.crystalAttributeType
	
	mMainCrystalTab[_index].itemBg:loadTexture(bgIcon)
	mMainCrystalTab[_index].itemIcon:loadTexture(photoId)
	mMainCrystalTab[_index].itemLv:setString("Lv "..crystalLv)
	
	mMainCrystalInfoTab.name:setString(name)
	mMainCrystalInfoTab.lv:setString("Lv "..crystalLv)
	
	if crystalAttributeType == 0 then
		mMainCrystalInfoTab.job:loadTexture(5299)
	elseif crystalAttributeType == 1 then
		mMainCrystalInfoTab.job:loadTexture(5300)
	end
	
	for i = 1,#mMainCrystalShuXingTab do
		mMainCrystalShuXingTab[i].panel:setVisible(false)
	end
	
	for i = 1,7 do
		if i <= starLv then
			mMainStarTab[i]:loadTexture(5005)
		else
			mMainStarTab[i]:loadTexture(5006)
		end
	end
	
	local crystalLvData = _G.CrystalLvTable():getCrystalLvDataByIdAndLv(itemId,crystalLv)
	local crystalNextLvData = _G.CrystalLvTable():getCrystalLvDataByIdAndLv(itemId,crystalLv + 1)
	
	if crystalLv >= _G.MAX_CRYSTAL_LV then
		crystalNextLvData = nil
		mMainCrystalInfoTab.barTxt:setString(_G.TextManager():getText("crystal_lv_max"))
		mMainCrystalInfoTab.bar:setPercent(100)
	else
		local nextExp = crystalLvData.exp
		mMainCrystalInfoTab.barTxt:setString(crystalCurExp.."/"..nextExp)
		mMainCrystalInfoTab.bar:setPercent(crystalCurExp/nextExp * 100)
	end
	
	
	if crystalLvData ~= nil then
		local attributeTab = _G.split(crystalLvData.attributeStr,";");
		local attributeNextTab = nil
		if crystalNextLvData ~= nil then
			attributeNextTab = _G.split(crystalNextLvData.attributeStr,";");
		end
		
		for i = 1,#attributeTab do
			mMainCrystalShuXingTab[i].panel:setVisible(true)
			local txtName,value = _G.attribute_str_parse(attributeTab[i])
			--没有下一级 显示max
			local txtNextName,nextValue = txtName,_G.TextManager():getText("crystal_lv_max")
			if _G.MAX_CRYSTAL_LV > crystalLv and attributeNextTab ~= nil then
				txtNextName,nextValue = _G.attribute_str_parse(attributeNextTab[i])
			end
			
			mMainCrystalShuXingTab[i].name:setString(txtName)
			mMainCrystalShuXingTab[i].value:setString(value)
			mMainCrystalShuXingTab[i].nextValue:setString(nextValue)
		end
		
		--当前只有一个技能
		local skillId = crystalLvData:getSkillByIndex(0)
		local skill = _G.SkillTable():getItemById(skillId);
		mMainCrystalSkillTab.curSkill:setString(skill.remark)
		local nextSkillRemark = "???"
		if crystalNextLvData ~= nil then
			local nextSkillId = crystalNextLvData:getSkillByIndex(0)
			local nSkill = _G.SkillTable():getItemById(nextSkillId);
			nextSkillRemark = nSkill.remark
			mMainCrystalSkillTab.nextSkill:setVisible(true)
			mMainCrystalSkillTab.nextSkill_max:setVisible(false)
		else
			mMainCrystalSkillTab.nextSkill:setVisible(false)
			mMainCrystalSkillTab.nextSkill_max:setVisible(true)
		end
		mMainCrystalSkillTab.nextSkill:setString(nextSkillRemark)
	end
end


--***********聚灵显示设置***********
function updatJulingLeftInfo()
	showJulingList()
	if juling_sel_bagId == "" or juling_sel_bagId == "-1" then
		juling_bar:setPercent(0);
		juling_preview_bar:setPercent(0);
		juling_bar_txt:setString("0/0")
		juling_preview_bar_txt:setVisible(false)
		for i =1,3 do
			juling_sel_shuxing_tab[i].name:setString(_G.TextManager():getText("crystal_empty_shuxing_"..i))
		end
		juling_curSkillShuoming:setString(_G.TextManager():getText("crystal_empty_skill"))
		juling_nextSkillShuoming:setString(_G.TextManager():getText("crystal_empty_skill"))
		return
	end
	local itemSt = _G.BagManager():getItemByBagId(juling_sel_bagId)
	local itemId = itemSt.id;
	local crystalLv = itemSt.forgeLv;
	local crystalCurExp = itemSt.strengthenLv;  --当前经验
	local heroIdStr = itemSt.heroIdStr;
	local itemBase = itemSt.baseData;--获取物品基础属性
	local itemType = itemBase.type;
	local photoId = itemBase.photoId;
	local starLv = itemBase.startLv;
	local name = itemBase.name;
	local kuangIcon = _G.getPinjieColor(starLv);
	_G.Print("kuangIcon+============"..kuangIcon)
	local bgIcon = _G.getPinjieBackground(starLv);
	local crystalAttributeType = itemBase.crystalAttributeType
	
	for i = 1, #juling_empty_tab do
		juling_empty_tab[i]:setVisible(false)
	end
	for i = 1, #juling_equip_tab do
		juling_equip_tab[i]:setVisible(true)
	end
	
	juling_sel_item_Bg:loadTexture(bgIcon)
	juling_sel_item_kuang:loadTexture(kuangIcon)
	juling_sel_item_Icon:loadTexture(photoId)
	juling_name:setString(name)
	juling_lv:setString("Lv."..crystalLv)
	juling_bar:setPercent(0);
	juling_bar_txt:setString("0/0")
	
	--[[if crystalAttributeType == 0 then
		juling_job:loadTexture(40514)
	elseif crystalAttributeType == 1 then
		juling_job:loadTexture(40513)
	end
	 ]]
	
	local crystalLvData = _G.CrystalLvTable():getCrystalLvDataByIdAndLv(itemId,crystalLv)
	local crystalNextLvData = _G.CrystalLvTable():getCrystalLvDataByIdAndLv(itemId,crystalLv + 1)
	--纯晶已到最大等级
	if crystalLv > _G.MAX_CRYSTAL_LV then
		juling_bar_txt:setString(_G.TextManager():getText("crystal_lv_max"))
		juling_bar:setPercent(100);
		crystalNextLvData = nil
	else
		local nextExp = crystalLvData.exp  -- 下一级 升级所需经验
		juling_bar:setPercent(crystalCurExp/nextExp * 100);
		juling_bar_txt:setString(crystalCurExp.."/"..nextExp)
	end
	
	if heroIdStr == "" or heroIdStr == "-1" then
		juling_sel_tip:setVisible(false)
	else
		--juling_sel_tips_bg:setVisible(true)
		local controlHero = _G.HeroManager():getHeroFromCallMap(heroIdStr);
		local heroSt = controlHero:getProperty();
		local heroData = heroSt:getHeroData();
		local name = heroData.name;
		local crystal_dress = _G.TextManager():getText("crystal_dress")
		juling_sel_tip:setString(name..crystal_dress)
	end
	
	for i = 1,#juling_sel_shuxing_tab do
		juling_sel_shuxing_tab[i].layer:setVisible(false)
	end


	if crystalLvData ~= nil then
		local attributeTab = _G.split(crystalLvData.attributeStr,";");
		local attributeNextTab = nil
		if crystalNextLvData ~= nil then
			attributeNextTab = _G.split(crystalNextLvData.attributeStr,";");
		end
		
		for i = 1,#attributeTab do
			juling_sel_shuxing_tab[i].layer:setVisible(true)
			local txtName,value = _G.attribute_str_parse(attributeTab[i])
			--没有下一级 显示max
			local txtNextName,nextValue = txtName,_G.TextManager():getText("crystal_lv_max")
			if attributeNextTab ~= nil then
				txtNextName,nextValue = _G.attribute_str_parse(attributeNextTab[i])
			end
			
			juling_sel_shuxing_tab[i].name:setString(txtName)
			juling_sel_shuxing_tab[i].value:setString(value)
			juling_sel_shuxing_tab[i].nextValue:setString(nextValue)
		end
		
		--当前只有一个技能
		local skillId = crystalLvData:getSkillByIndex(0)
		local skill = _G.SkillTable():getItemById(skillId);
		juling_curSkillShuoming:setString(skill.remark)
		local nextSkillRemark = "???"
		if crystalNextLvData ~= nil then
			local nextSkillId = crystalNextLvData:getSkillByIndex(0)
			local nextSkill = _G.SkillTable():getItemById(nextSkillId);
			nextSkillRemark = nextSkill.remark
			juling_nextSkillShuoming_sroll:setVisible(true)
			juling_nextSkillShuoming_max:setVisible(false)
		else
			juling_nextSkillShuoming_sroll:setVisible(false)
			juling_nextSkillShuoming_max:setVisible(true)
		end
		juling_nextSkillShuoming:setString(nextSkillRemark)
		
		--[[
		juling_curSkillShuoming_sroll:setInnerContainerSize(juling_curSkillShuoming:getContentSize());
		if (juling_curSkillShuoming:getContentSize().height < juling_curSkillShuoming_sroll:getInnerContainerSize().height) then 
			juling_curSkillShuoming:setPositionXY(0, juling_curSkillShuoming_sroll:getInnerContainerSize().height - juling_curSkillShuoming:getContentSize().height);
		else
			juling_curSkillShuoming:setPositionXY(0, 0);
		end
		juling_curSkillShuoming_sroll:scrollToTop(0, false);
		
		juling_nextSkillShuoming_sroll:setInnerContainerSize(juling_nextSkillShuoming:getContentSize());
		if (juling_nextSkillShuoming:getContentSize().height < juling_nextSkillShuoming_sroll:getInnerContainerSize().height) then 
			juling_nextSkillShuoming:setPositionXY(0, juling_nextSkillShuoming_sroll:getInnerContainerSize().height - juling_nextSkillShuoming:getContentSize().height);
		else
			juling_nextSkillShuoming:setPositionXY(0, 0);
		end
		juling_nextSkillShuoming_sroll:scrollToTop(0, false);
		]]
	end
	
	updatJulingPerViewBar()
end

function updatJulingPerViewBar()
	local selCount = #mJulingSelMsgTab
	if selCount == 0 then
		juling_preview_bar:setVisible(false)
		juling_preview_bar_txt:setVisible(false)
		return
	end
	juling_preview_bar:setVisible(true)
	juling_preview_bar_txt:setVisible(true)
	
	_G.BagManager():calculateAllItem(_G.ITEM_TYPE_CRYSTAL)
	local allAddExp = 0
	for i = 1,selCount do
		local needItem = mJulingSelMsgTab[i].item
		local bagId = needItem:getUserString("bagId")
		local itemSt = _G.BagManager():getItemByBagId(bagId)
		local crystalLv = itemSt.forgeLv
		local tempId = itemSt.id
		local itemBase = itemSt.baseData
		local addExp = 0
		if itemBase.category2 == 135 then
			addExp = itemBase.heroExp
		else
			local crystalLvData = _G.CrystalLvTable():getCrystalLvDataByIdAndLv(tempId,crystalLv)
			addExp = crystalLvData.addExp
		end
		

		
		allAddExp = allAddExp + addExp
	end
	
	juling_preview_bar_txt:setString("+"..allAddExp)
	
	local selItemSt = _G.BagManager():getItemByBagId(juling_sel_bagId)
	local selItemId = selItemSt.id;
	local selCrystalLv = selItemSt.forgeLv;
	local crystalCurExp = selItemSt.strengthenLv;  --当前经验
	local selCrystalLvData = _G.CrystalLvTable():getCrystalLvDataByIdAndLv(selItemId,selCrystalLv)
	local nextExp = selCrystalLvData.exp
	
	juling_preview_bar:setPercent((allAddExp + crystalCurExp) / nextExp * 100)
end

function showJulingList()
	mJulingSelMsgTab = {}
	_G.BagManager():calculateAllItem(_G.ITEM_TYPE_CRYSTAL);
	local size = _G.BagManager():getItemByTypeSize()
	local bagSize = _G.BagManager():getBagSize();
		
	mJulingDataTab = {};
	local tmpIndex = 1;	
	local allConsumeTmpTab = {}; -- 临时容器
	--纯晶信息
	for i=0,size-1 do
		local itemSt = _G.BagManager():getItemByIndex(i);--获取背包列表中的物品信息	
		local itemId = itemSt.bagId;
		local tempId = itemSt.id
		local starlv = itemSt.baseData.startLv;
		local heroIdStr = itemSt.heroIdStr;
		local crystalOrder = itemSt.baseData.crystalOrder;

		local itemData = {};
		itemData.index = i; -- 索引
		itemData.bagId = itemId; -- id
		itemData.selected = false; -- 是否选中
		itemData.starlv = starlv; -- 装备星级
		itemData.tempId = tempId; -- id
		itemData.crystalOrder = crystalOrder;
		
		_G.print("juling itemId : "..itemId)
		
		--以装备纯晶不在右边显示
		if (heroIdStr == "" or heroIdStr == "-1") and itemId ~= juling_sel_bagId then
			_G.table.insert(allConsumeTmpTab, itemData)
		end
		
	end
	
	--获取晶碎
	_G.BagManager():calculateAllItem(_G.ITEM_TYPE_CONSUME);
	local size2 = _G.BagManager():getItemByTypeSize()
	for i = 1,size2 do
		local itemSt = _G.BagManager():getItemByIndex(i - 1);
		local bagId = itemSt.bagId;
		local baseData = itemSt.baseData;
		local category2 = baseData.category2
		if category2 == 135 then
	
			local itemId = itemSt.bagId;
			local tempId = itemSt.id
			local starlv = itemSt.baseData.startLv;
			local heroIdStr = itemSt.heroIdStr;
			local crystalOrder = itemSt.baseData.crystalOrder;
			
			local itemData = {};
			itemData.index = i; -- 索引
			itemData.bagId = itemId; -- id
			itemData.selected = false; -- 是否选中
			itemData.starlv = starlv; -- 装备星级
			itemData.tempId = tempId; -- id
			itemData.crystalOrder = 999; 
			
			_G.table.insert(allConsumeTmpTab, itemData)
		end
	end
	
	for k,v in _G.pairs(allConsumeTmpTab) do
		mJulingDataTab[tmpIndex] = v;
		tmpIndex = tmpIndex + 1;
	end

	_G.table.sort(mJulingDataTab,table_sort_juling)
	juling_list:removeAllChildren();
	if mJulingDataTab[1] ~= nil then 
		local colNum = _G.math.ceil((#mJulingDataTab)/ mJulingRowItemCount); 
		--_G.print("colNum "..colNum)
		mJulingTable = _G.CustomTableView:create(juling_list, colNum, mJulingItemLayout, mJulingRowItemCount); 
	end
end

function CustomTableViewCell_onTouch2(_touchWidget, _row, _itemLayout, _touchType)
	local col = _touchWidget:getUserString("MyIndex");
	--touchType   0 begin  1 move  2 end  3 cancel
	if _touchType == 2 then 
		selectItem(_row, _G.tonumber(col), _touchWidget, _itemLayout);
	end
end

function setTableViewCell(_layout, _row)
--[[
		--一开始将当前选择设为第一个
	if curSelIndex == 0 and _row == 0 then 
		local item = _layout:getChildByName("0");
		item = _G.CTypeCast:cast_Layout(item);
		curItemLayout = item;
	end
]]
	if curType == TYPE_JULING then
		for i = 0, mJulingRowItemCount - 1 do
			local index = _row * mJulingRowItemCount + i + 1;
			local item = _layout:getChildByName(""..i);
			item = _G.CTypeCast:cast_Layout(item);
			--_G.print("index : "..index)
			if index <= #mJulingDataTab then 
				--聚灵右侧列表
				crystalDataParse(mJulingDataTab[index], item);
			else
				item:setVisible(false);
			end
		end
	end
end

function crystalDataParse(_itemData, needItem)
	-- body
	local bagId = _itemData.bagId;
	local selected = _itemData.selected;

	local itemSt = _G.BagManager():getItemByBagId(bagId);--获取背包列表中的物品信息		
	local itemId = itemSt.id;
	local heroIdStr = itemSt.heroIdStr;
	local itemBase = itemSt.baseData;--获取物品基础属性
	local crystalLv = itemSt.forgeLv;	
	local itemType = itemBase.type;
	local photoId = itemBase.photoId;
	local starLv = itemBase.startLv;
	local kuangIcon = _G.getPinjieColor(starLv);
	local bgIcon = _G.getPinjieBackground(starLv);
	local name = itemBase.name;
	local crystalAttributeType = itemBase.crystalAttributeType;
	local category2 = itemBase.category2;
	
	local jobIconId = 5299
	if crystalAttributeType == 0 then  --物理
		jobIconId = 5299
	elseif crystalAttributeType == 1 then --魔法
		jobIconId = 5300
	end
	
	local photoImage = _G.CTypeCast:findImageView(needItem, "photo");
	local selectImage = _G.CTypeCast:findImageView(needItem, "selected");
	local selectKuang = _G.CTypeCast:findImageView(needItem, "selectedKuang");
	local numText = _G.CTypeCast:findText(needItem, "num");
	local kuangImage = _G.CTypeCast:findImageView(needItem, "kuang");
	local bgImage = _G.CTypeCast:findImageView(needItem, "background");
	local jobIcon = _G.CTypeCast:findImageView(needItem, "jobIcon");
	local nameText = _G.CTypeCast:findText(needItem, "name");
	local heroName = _G.CTypeCast:findText(needItem, "heroName");
	
	photoImage:loadTexture(photoId);
	kuangImage:loadTexture(kuangIcon);
	bgImage:loadTexture(bgIcon);
	jobIcon:loadTexture(jobIconId);
	numText:setText("Lv"..crystalLv);
	
	if category2 == 135 then -- 晶碎
		numText:setVisible(false)
		jobIcon:setVisible(false)
		photoImage:setSize(70,70)
	else
		numText:setVisible(true)
		jobIcon:setVisible(true)
		photoImage:setSize(70,70)
	end
	
	nameText:setText(name);
	
	selectImage:setVisible(false);
	selectKuang:setVisible(_itemData.selected);

	needItem:setUserString("bagId", bagId);
	needItem:setVisible(true);
	
	if heroIdStr == "" or heroIdStr == "-1" then
		heroName:setVisible(false)
	else
		heroName:setVisible(true)
		local controlHero = _G.HeroManager():getHeroFromCallMap(heroIdStr);
		local heroSt = controlHero:getProperty();
		local heroData = heroSt:getHeroData();
		local name = heroData.name;
		heroName:setString(name)
	end
end

function selectItem(_row, _col, _touchWidget, _itemLayout)
	local index = _row * 3 + _col + 1;
	_G.print("selectItem index :"..index)
	
	local selSize = #mJulingSelMsgTab
	local isSec = false  --是否已经选择了
	local removeItem = nil --已经选择的item
	local removeIndex = nil --已经选择的下标
	for i = 1,selSize do
		local selIndex = mJulingSelMsgTab[i].index
		local selItem = mJulingSelMsgTab[i].item
		--已经选择了 
		if selIndex == index then
			isSec = true;
			removeItem = selItem
			removeIndex = selIndex
			_G.table.remove(mJulingSelMsgTab,i)
			break;
		end
	end
	
	if isSec then
		mJulingDataTab[removeIndex].selected = false
		local selectKuang = _G.CTypeCast:findImageView(removeItem, "selectedKuang");
		local selectImage = _G.CTypeCast:findImageView(removeItem, "selected");
		selectKuang:setVisible(false)
		selectImage:setVisible(false)
	else
		mJulingSelMsgTab[selSize + 1] = {}
		mJulingSelMsgTab[selSize + 1].index = index
		mJulingSelMsgTab[selSize + 1].item = _itemLayout
		mJulingDataTab[index].selected = true
		local selectKuang = _G.CTypeCast:findImageView(_itemLayout, "selectedKuang");
		local selectImage = _G.CTypeCast:findImageView(_itemLayout, "selected");
		selectKuang:setVisible(true)
		selectImage:setVisible(true)
	end
	updatJulingPerViewBar()
end

--聚灵 _checkExp 是否检测经验超过了最大
function jujing_go(_checkExp)
	if juling_sel_bagId == "" then
		--请先选择纯晶
		local tips = _G.TextManager():getText("crystal_juling_choose")
		_G.UIManager():FireEvent3s(_G.UE_SHOW, tips, "", "", "tanchukuang");
		return
	end
	if isMaxLv(juling_sel_bagId) and _G.getCanJuLingLevel() >= _G.MAX_CRYSTAL_LV then
		--晶碎已经最大等级
		local tips = _G.TextManager():getText("crystal_juling_maxLv")
		_G.UIManager():FireEvent3s(_G.UE_SHOW, tips, "", "", "tanchukuang");
		return
	end
	if isMaxLv(juling_sel_bagId) then
		--纯晶已经当前聚灵的最大等级
		local tips = _G.TextManager():getText("crystal_tck_jl_tips")
		_G.UIManager():FireEvent3s(_G.UE_SHOW, tips, "", "", "tanchukuang");
		return
	end
	
	local selCount = #mJulingSelMsgTab
	if selCount <= 0 then
		--请先选择材料
		local tips = _G.TextManager():getText("crystal_juling_choose_piece")
		_G.UIManager():FireEvent3s(_G.UE_SHOW, tips, "", "", "tanchukuang");
		return
	end
	
	if _checkExp  and isJulingOverExp() then
		tanchukuang_juling_layout:setVisible(true)
		return
	end
	
	_G.print("selCount : "..selCount)
	local cmdStr = "crystal:crystalStrength:"..juling_sel_bagId..":"
	local useBagIds = ""
	
	local useBagIdTab = {}
	local addCount = 0
	
	local useBagIdTabIndex = 1
	
	for i = 1,selCount do
		local item = mJulingSelMsgTab[i].item
		local bagId = item:getUserString("bagId")
		if useBagIds ~= "" then
			useBagIds = useBagIds.."_"
		end
		useBagIds = useBagIds..bagId
		--_G.print("bagId : "..bagId)
		--_G.print("useBagIds : "..useBagIds)
		addCount = addCount + 1
		useBagIdTab[useBagIdTabIndex] = useBagIds
		if addCount >= 11 then
			addCount = 0
			useBagIdTabIndex = useBagIdTabIndex + 1
			useBagIds = ""
		end
		
	end
	
	for i = 1, #useBagIdTab do
		local finalCmd = cmdStr..useBagIdTab[i]
		_G.print("jujing_go cmd:"..finalCmd)
		_G.sendC2SCmd(finalCmd)
	end
end

--是否到达最大可升级等级
function isMaxLv(_bagId)
	
	if _bagId == nil then
		return false
	end
	
	local isMaxLv = false
	_G.BagManager():calculateAllItem(_G.ITEM_TYPE_CRYSTAL)
	local itemSt = _G.BagManager():getItemByBagId(_bagId)
	local forgeLv = itemSt.forgeLv
	if forgeLv >= _G.getCanJuLingLevel() then
		isMaxLv = true
	end
	
	return isMaxLv
end

--聚灵选择的材料是否超过了最大的经验
function isJulingOverExp()
	local isOver = false
	_G.BagManager():calculateAllItem(_G.ITEM_TYPE_CRYSTAL);
	local curItemSt = _G.BagManager():getItemByBagId(juling_sel_bagId)
	local itemId = curItemSt.id;
	local crystalLv = curItemSt.forgeLv;
	local curExp = curItemSt.strengthenLv;
	
	local allNeedExp = 0
	for i = crystalLv,_G.getCanJuLingLevel() - 1 do
		local crystalLvData = _G.CrystalLvTable():getCrystalLvDataByIdAndLv(itemId,i)
		allNeedExp = crystalLvData.exp + allNeedExp
	end
	
	_G.print("allNeedExp : "..allNeedExp)
	
	local addExp = curExp
	for i = 1,#mJulingSelMsgTab do
		local item = mJulingSelMsgTab[i].item
		local bagId = item:getUserString("bagId")
		local itemSt = _G.BagManager():getItemByBagId(bagId)
		local itemId1 = itemSt.id;
		local crystalLv1 = itemSt.forgeLv;
		local itemBase = itemSt.baseData
		if itemBase.category2 == 135 then --晶碎
			addExp = addExp + itemBase.heroExp
		else
			local crystalLvData = _G.CrystalLvTable():getCrystalLvDataByIdAndLv(itemId1,crystalLv1)
			addExp = addExp + crystalLvData.addExp
		end

		
		if addExp > allNeedExp then
			isOver = true
			break
		end
		
	end
	return isOver;
end

--图鉴列表
function showTuJianList()
	_G.BagManager():calculateAllItem(_G.ITEM_TYPE_CRYSTAL);
	local size = _G.BagManager():getItemByTypeSize()
	local bagSize = _G.BagManager():getBagSize();
		
	tujian_list_data = {};
	local tmpIndex = 1;	
	local allConsumeTmpTab = {}; -- 临时容器

	local allCrystalSize = _G.ItemTable():getCrystalSize()
	_G.print("allCrystalSize : "..allCrystalSize)
	for i = 1,allCrystalSize do
		local crystalBase = _G.ItemTable():getCrystalDataByIndex(i - 1)
		local crystalCanCollect = crystalBase.crystalCanCollect
		
		if crystalCanCollect == 1 then  --可以收集
			local tempId = crystalBase.id
			local crystalAttributeType = crystalBase.crystalAttributeType
			local photoId = crystalBase.photoId;
			local startLv = crystalBase.startLv;
			local name = crystalBase.name;

			_G.print("tempId : "..tempId)
		
			local jobIconId = 5299
			if crystalAttributeType == 0 then  --物理
				jobIconId = 5299
			elseif crystalAttributeType == 1 then --魔法
				jobIconId = 5300
			end
		
			local itemData = {};
			itemData.index = i; -- 索引
			itemData.selected = false; -- 是否选中
			itemData.tempId = tempId; -- id
			itemData.num = 0; --数量
			itemData.jobIcon = jobIconId; 
			itemData.startLv = startLv; 
			itemData.photoId = photoId; 
			itemData.name = name; 
			itemData.crystalLv = 1; 
			itemData.heroIdStr = ""
			itemData.sortId = crystalBase.sortId
			itemData.sourceDescr = crystalBase.sourceDescr
			itemData.layout = nil
			_G.table.insert(allConsumeTmpTab, itemData)
		end
		
	end
	
	for i=0,size-1 do
		local itemSt = _G.BagManager():getItemByIndex(i);--获取背包列表中的物品信息	
		local tempId = itemSt.id

		_G.print("beibao tempId : "..tempId)
		
		for k,v in _G.pairs(allConsumeTmpTab) do
			--背包存在相同的id
			if tempId == v.tempId then
				v.num = v.num + 1
				v.crystalLv = itemSt.forgeLv
				v.heroIdStr = itemSt.heroIdStr
				--_G.table.remove(allConsumeTmpTab,k)
				--_G.table.insert(allConsumeTmpTab, v)
				break
			end
		end
	end
	for k,v in _G.pairs(allConsumeTmpTab) do
		tujian_list_data[tmpIndex] = v;
		tujian_list_data[tmpIndex].index = tmpIndex;
		tmpIndex = tmpIndex + 1;
	end

	_G.table.sort(tujian_list_data,table_sort_tujian)
	
	tujian_list:removeAllChildren()
	for k,v in _G.pairs(tujian_list_data) do
		local newLayout = tujian_item_layout:clone();
		tujian_list:pushBackCustomItem(newLayout);
		local item_name = _G.CTypeCast:findText(newLayout, "item_name");
		local item_num = _G.CTypeCast:findText(newLayout, "item_num");
		local none = _G.CTypeCast:findText(newLayout, "none");
		local Bg = _G.CTypeCast:findImageView(newLayout, "Bg");
		local item_bg = _G.CTypeCast:findImageView(newLayout, "item_bg");
		local kuang = _G.CTypeCast:findImageView(newLayout, "kuang");
		local item_icon = _G.CTypeCast:findImageView(newLayout, "item_icon");
		local job_icon = _G.CTypeCast:findImageView(newLayout, "job_icon");
		--local equipbg = _G.CTypeCast:findImageView(newLayout, "equipbg");
		local equipTxt = _G.CTypeCast:findImageView(newLayout, "equipTxt");
		
		local IconBg = _G.getPinjieBackground(v.startLv);
		local k = _G.getPinjieColor(v.startLv);
		
		item_name:setString(v.name)
		item_num:setString(v.num)
		none:setString(_G.TextManager():getText("crystal_tujian_none"))
		--equipTxt:setString(_G.TextManager():getText("crystal_tujian_equip"))
		item_bg:loadTexture(IconBg)
		kuang:loadTexture(k)
		item_icon:loadTexture(v.photoId)
		job_icon:loadTexture(v.jobIcon)
		
		if v.num == 0 then
			
			none:setVisible(true)
			item_name:setPositionXY(194.75,90.69)
			job_icon:setPositionXY(160.64,91.36)
			--item_bg:setColor(_G.Color3B.GRAY)
			--job_icon:setColor(_G.Color3B.GRAY)
			--item_name:setColor(_G.MyColor3B.GRAY2)
			
		else
			
			none:setVisible(false)
			item_name:setPositionXY(194.75,68.85)
			job_icon:setPositionXY(160.64,69.52)
			--item_bg:setColor(_G.Color3B.WHITE)
			--job_icon:setColor(_G.Color3B.WHITE)
			--item_name:setColor(_G.Color3B.WHITE)
		end
		
		
		if v.heroIdStr ~= "-1" and v.heroIdStr ~= "" then
			equipTxt:setVisible(true)
			--equipbg:setVisible(false) --不显示
		else
			equipTxt:setVisible(false)
		end
		
		newLayout:setUserString("tujian_list_item_id",""..v.tempId)
		v.layer = newLayout
		
	end
	
	--默认显示第一个
	updatTuJianRightInfo(""..tujian_list_data[1].tempId)
end

function updatTuJianRightInfo(_itemId)
	--_G.print("updatTuJianRightInfo : ".._itemId)
	local itemData = nil
	for k,v in _G.pairs(tujian_list_data) do
		local idStr = ""..v.tempId
		if idStr == _itemId then
			itemData = v
			break
		end
	end
	
	for k,v in _G.pairs(tujian_list_data) do
		local Bg = _G.CTypeCast:findImageView(v.layer, "Bg");
		Bg:loadTexture("20375")
	end
	
	local curBg = _G.CTypeCast:findImageView(itemData.layer, "Bg");
	curBg:loadTexture("20376")
		
	if mTujianAction:isPlaying() then
		mTujianAction:pause()
	end
	
	local itemId = itemData.tempId
	local name = itemData.name
	local jobIconId = itemData.jobIcon
	local photoId = itemData.photoId 
	local starLv = itemData.startLv 
	local crystalLv = itemData.crystalLv 
	local kuangIcon = _G.getPinjieBackground(starLv);
	tujian_chunjing_name:setString(name)
	tujian_chunjing_icon:loadTexture(photoId) 
	tujian_chunjing_bg:loadTexture(kuangIcon) 
	tujian_job_icon:loadTexture(jobIconId) 
	tujian_chunjing_bg:setVisible(false)
	
	tujian_chanchu_tips:setString(itemData.sourceDescr);
	
	if mTujianAction:isPlaying() == false then
		mTujianAction:play("tj_crystalFloat",true)
	else
		mTujianAction:resume()
	end
	
	local crystalLvData = _G.CrystalLvTable():getCrystalLvDataByIdAndLv(itemId,crystalLv)
	local skillId = crystalLvData:getSkillByIndex(0)
	local skill = _G.SkillTable():getItemById(skillId);
	
	tujian_chunjing_skill_name:setString(skill.name)
	tujian_chunjing_skill_shuoming:setString(skill.remark)
	
	local itemBase = _G.ItemTable():getItemById(itemId)
	local crystalCollectAtt = itemBase.crystalCollectAtt
	
	local collectAttTab = _G.split(crystalCollectAtt,";")
	
	local crystalCollectAttStr = ""
	for i = 1, #collectAttTab do
		local attName,attValue = _G.attribute_str_parse(collectAttTab[i])
		local sign = "  "
		if crystalCollectAttStr == "" then
			sign = ""
		end
		crystalCollectAttStr = crystalCollectAttStr.."#FFFFFF"..sign..attName.."  #00FF00"..attValue
	end
	
	tujian_collect_shuxing:setString(crystalCollectAttStr)
	
	local tujianDataSize = #tujian_list_data
	local collectNum = 0 
	
	--全部收集属性临时table
	local tempCollectTab = {}
	for k,v in _G.pairs(tujian_list_data) do
		if v.num > 0 then
			collectNum = collectNum + 1
			local itemBase = _G.ItemTable():getItemById(v.tempId)
			local crystalCollectAtt = itemBase.crystalCollectAtt
			local collectAttTab = _G.split(crystalCollectAtt,";")
			for i = 1, #collectAttTab do
				_G.table.insert(tempCollectTab,collectAttTab[i])
			end
		end
	end
	
	--全部收集属性table
	collectTab = {}
	for k,v  in _G.pairs(tempCollectTab) do
		local isAdd = true
		local attTab = _G.split(v,",")
		for n,m  in _G.pairs(collectTab) do
			local attTab2 = _G.split(m,",")
			--属性相同 累加
			if attTab2[1] == attTab[1] then
				local totalValue = 0
				if _G.SuperTools():hasTag(attTab[2],"%") == true then
					local totalValue = _G.tonumber((_G.string.gsub(attTab[2],"%%",""))) +  _G.tonumber((_G.string.gsub(attTab2[2],"%%","")))
					local str = attTab2[1]..","..totalValue.."%"
					_G.table.remove(collectTab,n)
					_G.table.insert(collectTab,str)
				else
					local totalValue = _G.tonumber(attTab[2]) +  _G.tonumber(attTab2[2])
					local str = attTab2[1]..","..totalValue
					_G.table.remove(collectTab,n)
					_G.table.insert(collectTab,str)
				end
				isAdd = false
				break
			end
		end
		if isAdd then
			_G.table.insert(collectTab,v)
		end
	end
	
	tujian_collect_num:setString(collectNum.."/"..tujianDataSize)
	if collectNum == 0 then
		tujian_all_collect_empty:setVisible(true)
	else
		tujian_all_collect_empty:setVisible(false)
		
		tujian_collect_shuxing_list:removeAllChildren();
		for i = 1, #collectTab do
			local row = (i - 1) / mTujianRowItemCount;--行
			local col = _G.SuperTools():rem(i - 1, mTujianRowItemCount);--列
			local needItem = nil;
			if col == 0 then
				local newLayout = _G.SuperTools():buildArrangeLayout(tujian_collect_item_layout, mTujianRowItemCount, col + 1);
				tujian_collect_shuxing_list:pushBackCustomItem(newLayout);
				needItem = newLayout:getChildByName("0");
			else
				needItem = tujian_collect_shuxing_list:getItem(row):getChildByName(""..col);
			end
			needItem:setVisible(true);
			local name = _G.CTypeCast:findText(needItem,"name")
			local value = _G.CTypeCast:findText(needItem,"value")
			
			local nameTxt,valueTxt = _G.attribute_str_parse(collectTab[i])
			name:setString(nameTxt)
			value:setString(valueTxt)
		end
		
	end
end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	--_sender 对应list , _touchSender 对应点中的控件 
	local name = _sender:getName();
	--_G.print("ListView_onTouch : ".._curIndex)
	--_G.print("ListView_onTouch : "..name)
	if name == "tujian_list" then
		local id = _touchSender:getUserString("tujian_list_item_id")
		if id ~= nil then
			updatTuJianRightInfo(id)
		end
	end
end

--聚灵右侧列表排序
function table_sort_juling(a,b)
	--[[
		1）、晶碎（经验材料）优先于纯晶
		2）、品阶高的纯晶优先于品阶低的纯晶
	]]
	return a.crystalOrder > b.crystalOrder
end

--图鉴右侧列表排序
function table_sort_tujian(a,b)
	--[[
		
	]]
	return a.sortId < b.sortId
end

function updateGuanzhuShowInfo()
	--_G.print("mGuanzhu_sel_bagId:"..mGuanzhu_sel_bagId)
	
	if mGuanzhuAction:isPlaying() then
		mGuanzhuAction:pause()
	end
	
	_G.SuperTools():removeWidgetEffect(guanzhu_icon_r_bg);
	
	if mGuanzhu_sel_bagId == "" then
		guanzhu_icon:loadTexture(20341)  -- 显示 ？号
		for i = 1, #guanzhu_empty_table do
			guanzhu_empty_table[i]:setVisible(true)
		end
		for i = 1, #guanzhu_equip_table do
			guanzhu_equip_table[i]:setVisible(false)
		end
		
		guanzhu_skill_empty_txt:setString(_G.TextManager():getText("crystal_empty_skill"))
		return
	else
		for i = 1, #guanzhu_empty_table do
			guanzhu_empty_table[i]:setVisible(false)
		end
		for i = 1, #guanzhu_equip_table do
			guanzhu_equip_table[i]:setVisible(true)
		end
	end
	_G.BagManager():calculateAllItem(_G.ITEM_TYPE_CRYSTAL)
	local itemSt = _G.BagManager():getItemByBagId(mGuanzhu_sel_bagId)
	_G.Print("mGuanzhu_sel_bagId+++++====="..mGuanzhu_sel_bagId)
	local itemBase = itemSt.baseData
	local crystalLv = itemSt.forgeLv
	local itemName = itemBase.name
	local photoId = itemBase.photoId
	local starLv = itemBase.startLv
	local heroIdStr = itemSt.heroIdStr
	local curExp = itemSt.strengthenLv
	_G.Print("curExp+++++====="..curExp)
	local id = itemSt.id
	local crystalAttributeType = itemBase.crystalAttributeType
	
	local crystalLvData = _G.CrystalLvTable():getCrystalLvDataByIdAndLv(id,crystalLv)
	local attributeStr = crystalLvData.attributeStr
	local skillId = crystalLvData:getSkillByIndex(0)
	local skill = _G.SkillTable():getItemById(skillId)
	local upgrassExp = crystalLvData.exp
	
	local controlHero = _G.HeroManager():getHeroFromCallMap(heroIdStr);
	if controlHero ~= nil then
		local heroSt = controlHero:getProperty();
		local heroData = heroSt:getHeroData();
		local name = heroData.name;
		
		guanzhu_info_table.heroName:setString(name.._G.TextManager():getText("crystal_dress"))
	else
		guanzhu_info_table.heroName:setString(_G.TextManager():getText("zanwu"))
	end
	guanzhu_info_table.crystalName:setString(itemName)
	guanzhu_info_table.lv:setString("Lv."..crystalLv)
	guanzhu_info_table.barTxt:setString(""..curExp.."/"..upgrassExp)
	guanzhu_info_table.bar:setPercent(curExp/upgrassExp * 100)
	
	if crystalLv >= _G.MAX_CRYSTAL_LV then
		guanzhu_info_table.barTxt:setString(_G.TextManager():getText("crystal_lv_max"))
		guanzhu_info_table.bar:setPercent(100)
	end
	
	if crystalAttributeType == 0 then
		guanzhu_info_table.job:loadTexture(5299)
	elseif crystalAttributeType == 1 then
		guanzhu_info_table.job:loadTexture(5300)
	end
	
	for i = 1,3 do
		guanzhu_shuxing_table[i].panel:setVisible(false)
	end
	local attributeTab = _G.split(attributeStr,";")
	for i = 1, #attributeTab do
		guanzhu_shuxing_table[i].panel:setVisible(true)
		local txtName,value = _G.attribute_str_parse(attributeTab[i])
		guanzhu_shuxing_table[i].name:setString(txtName)
		guanzhu_shuxing_table[i].value:setString(value)
	end
	
	guanzhu_skill_txt:setString(skill.remark)
	guanzhu_icon:loadTexture(photoId)
	guanzhu_icon_r:loadTexture(photoId)
	
	if mGuanzhuAction:isPlaying() == false then
		mGuanzhuAction:play("gz_crystalFloat",true)
	else
		mGuanzhuAction:resume()
	end
	
	local effect = nil;
	effect = guanzhu_icon_r_bg;
	effect:setPositionXY(46.46,-16.27)
	
	for i = 1,7 do
		if i <= starLv then
			mGuanzhuStarTab[i]:loadTexture("5005")
		else
			mGuanzhuStarTab[i]:loadTexture("5006")
		end
	end
	
	_G.SuperTools():playUiEffectNode(40042, guanzhu_icon_r_bg);
end

function guanzhu_check_click()
	local state = guanzhuTips_checkBox:getSelectedState()
	local cost = rmb_guanzhu
	if state then
		cost = rmb_guanzhu + rmb_extra
	end
	guanzhuGoRmbTxt:setString(""..cost)
end

function guanzhuGo()
	if mGuanzhu_sel_bagId == "" then
		--请选择需要灌注的纯晶
		local tips = _G.TextManager():getText("crystal_guanzhu_choose_piece")
		_G.UIManager():FireEvent3s(_G.UE_SHOW,tips,"","","tanchukuang")
		return
	end
	if isRmbEnough() == false then
		--当前钻石不足以支持本次操作，是否前往补充
		local tips = _G.TextManager():getText("crystal_guanzhu_rmb_less")
		_G.UIManager():FireEvent3s(_G.UE_SHOW, tips, "", "pay:openUi", "tanchukuang");
		return
	end
	
	if isShowGuanzhuKuang then
		tanchukuang_guanzhu_layout:setVisible(true)
		local state = guanzhuTips_checkBox:getSelectedState()
		local tck_tips = _G.TextManager():getText("crystal_guanzhu_tck_tips1")
		if state then
			--local tck_tips2 = _G.TextManager():getText2("crystal_guanzhu_tck_tips2",""..rmb_extra)
			local tck_tips2 = _G.TextManager():getText("crystal_guanzhu_tck_tips2")
			tck_tips = tck_tips.."\n"..tck_tips2
		end
		tck_gz_tips:setString(tck_tips)
	else
		sendGuanzhuCmd()
	end
end

function sendGuanzhuCmd()
--crystal:perfusion:背包ID:是否钻石灌注（0表示不是，1表示钻石灌注）
	local state = guanzhuTips_checkBox:getSelectedState()
	local cmdStr = "crystal:perfusion:"..mGuanzhu_sel_bagId..":0"
	if state then
		cmdStr = "crystal:perfusion:"..mGuanzhu_sel_bagId..":1"
	end
	_G.print("guanzhuGo cmdStr : "..cmdStr)
	_G.sendC2SCmd(cmdStr)
end

function isRmbEnough()
	local isEnough = false
	if curType == TYPE_GUANZHU then
		local state = guanzhuTips_checkBox:getSelectedState()
		local cost = rmb_guanzhu
		if state then
			cost = rmb_guanzhu + rmb_extra
		end
		local hasRmb = _G.UserManager():getRmb()
		if hasRmb >= cost then
			isEnough = true
		end
	end
	return isEnough
end

function getFightPower(_controlHero)
	local hasAddfightData
	if mWorldTeamType == _G._WorldTeamType_Attack or mWorldTeamType == _G._WorldTeamTypes_Defend  then
		local heroProp = _controlHero:getProperty()
		local heroId = heroProp:getInstanceId();
		local temp_teamIndex = _G.WorldTeamManager():getWorldTeamIndex(heroId,mWorldTeamType)
		--更新当前精灵的战力数据
		if temp_teamIndex ~= -1 then
			_G.WorldTeamManager():updateCurTeamTypeAndIndex(mWorldTeamType,temp_teamIndex)
		end
		hasAddfightData = _controlHero:getFightDataForWorldMacth(true,mWorldTeamType,true)
	else
		hasAddfightData = _controlHero:getFightDataForView(true);	--加装备buff的数据
	end
		
	local power = hasAddfightData.fightPower;	--战斗力
	
	return power
end