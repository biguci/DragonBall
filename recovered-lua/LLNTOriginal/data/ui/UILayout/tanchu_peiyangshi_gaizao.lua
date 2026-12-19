-------------data:2016.8.10-------------------------
-------------author:swallow_JT----------------------

local mServantId = -1;
local mServantIndex = 0;
local mServantLv
local mServantHp
local mServantAttack
local mServantGrow
local mServantName
local mServantOpenLv
local mServantMaxLv
local ServantIcon
local mAttrArry = {};
local mStuffsArry = {};
local mServantMoney
local mServantItemCount
local mUnLockCount
local mAction = nil;
local mAction2 = nil;

local peiyang_lv1;
local peiyang_name1;
local peiyang_icon1;
local peiyang_attack1;
local peiyang_hp1;
local peiyang_lv2;
local peiyang_name2;
local peiyang_icon2;
local peiyang_attack2;
local peiyang_hp2;

local peiyang_panel1;
local peiyang_money;
local peiyang_item;
local peiyang_reform_redPoint;
local peiyang_zizhiNumArry1 = {};
local peiyang_zizhiBarArry1 = {};
local peiyang_zizhiTextArry1 = {};
local peiyang_lockArry = {};  --资质锁
local peiyang_skillArry1 = {};
local peiyang_skillKuang1 = {};


local peiyang_panel2;
local peiyang_zizhiNumArry2 = {};
local peiyang_zizhiBarArry2 = {};
local peiyang_zizhiTextArry2 = {};
local peiyang_skillArry2 = {};
local peiyang_skillKuang2 = {};

local peiyang_zizhiNumArry3 = {};
local peiyang_zizhiBarArry3 = {};
local peiyang_zizhiTextArry3 = {};
local peiyang_skillArry3 = {};
local peiyang_skillKuang3 = {};

local peiyang_upArry = {};
local peiyang_downArry = {};

local zizhiTab = {}
local lockStatuTab = {}  --0:lock 1:unlock
local reformCostTab = {}
local skillIdTab = {};

local normalId = 8592;
local okId = 8593;
local goodId = 8594;
local perfectId = 8595;

local compose_tanchukuang
local compose_tips
local compose_check
local compose_cancel
local compose_ok
local isShowTips = true

local mLockSkillIdArry = {};

local rootNode = nil

local hp_zizhi = {}
local attack_zizhi = {}
local grow_zizhi = {}

function init()
	rootNode = this:getLayout();

	peiyang_name1 = _G.CTypeCast:findText(rootNode, "peiyang_name1");
	peiyang_lv1 = _G.CTypeCast:findText(rootNode, "peiyang_lv1");
	peiyang_icon1 = _G.CTypeCast:findImageView(rootNode, "peiyang_icon1");
	peiyang_attack1 = _G.CTypeCast:findText(rootNode, "peiyang_attack1");
	peiyang_hp1 = _G.CTypeCast:findText(rootNode, "peiyang_hp1");
	peiyang_name2 = _G.CTypeCast:findText(rootNode, "peiyang_name2");
	peiyang_lv2 = _G.CTypeCast:findText(rootNode, "peiyang_lv2");
	peiyang_icon2 = _G.CTypeCast:findImageView(rootNode, "peiyang_icon2");
	peiyang_attack2 = _G.CTypeCast:findText(rootNode, "peiyang_attack2");
	peiyang_hp2 = _G.CTypeCast:findText(rootNode, "peiyang_hp2");
	peiyang_panel1 = _G.CTypeCast:findLayout(rootNode, "peiyang_panel1");
	peiyang_panel2 = _G.CTypeCast:findLayout(rootNode, "peiyang_panel2");
	peiyang_money = _G.CTypeCast:findText(rootNode, "peiyang_money");
 	peiyang_item =  _G.CTypeCast:findText(rootNode, "peiyang_item");
 	peiyang_reform_redPoint =  _G.CTypeCast:findImageView(rootNode, "peiyang_reform_redPoint");

	for i=1,3 do
		--peiyang_lockArry[i] =  _G.CTypeCast:findImageView(rootNode, "peiyang_lock" .. i);
		peiyang_zizhiNumArry1[i] = _G.CTypeCast:findText(rootNode, "peiyang_zizhiNum1_" .. i);
		peiyang_zizhiBarArry1[i] = _G.CTypeCast:findLoadingBar(rootNode, "peiyang_zizhiBar1_" .. i);
		peiyang_zizhiTextArry1[i] = _G.CTypeCast:findImageView(rootNode, "peiyang_zizhiText1_" .. i);

		peiyang_zizhiNumArry2[i] = _G.CTypeCast:findText(rootNode, "peiyang_zizhiNum2_" .. i);
		peiyang_zizhiBarArry2[i] = _G.CTypeCast:findLoadingBar(rootNode, "peiyang_zizhiBar2_" .. i);
		peiyang_zizhiTextArry2[i] = _G.CTypeCast:findImageView(rootNode, "peiyang_zizhiText2_" .. i);

		peiyang_zizhiNumArry3[i] = _G.CTypeCast:findText(rootNode, "peiyang_zizhiNum3_" .. i);
		peiyang_zizhiBarArry3[i] = _G.CTypeCast:findLoadingBar(rootNode, "peiyang_zizhiBar3_" .. i);
		peiyang_zizhiTextArry3[i] = _G.CTypeCast:findImageView(rootNode, "peiyang_zizhiText3_" .. i);
	end

	for j=1,5 do
		--peiyang_skillLockArry[j] = _G.CTypeCast:findImageView(rootNode, "peiyang_skillLock" .. j);
		peiyang_skillArry1[j] = _G.CTypeCast:findImageView(rootNode, "peiyang_skill1_" .. j);
		peiyang_skillArry2[j] = _G.CTypeCast:findImageView(rootNode, "peiyang_skill2_" .. j);
		peiyang_skillArry3[j] = _G.CTypeCast:findImageView(rootNode, "peiyang_skill3_" .. j);
		peiyang_skillKuang1[j] = _G.CTypeCast:findImageView(rootNode, "peiyang_skillKuang1_" .. j);
		peiyang_skillKuang2[j] = _G.CTypeCast:findImageView(rootNode, "peiyang_skillKuang2_" .. j);
		peiyang_skillKuang3[j] = _G.CTypeCast:findImageView(rootNode, "peiyang_skillKuang3_" .. j);
	end

	for k=1,8 do
		peiyang_lockArry[k] =  _G.CTypeCast:findImageView(rootNode, "peiyang_lock" .. k);
	end

	attact_txt = _G.CTypeCast:findText(rootNode, "attact_txt");
	hp_txt = _G.CTypeCast:findText(rootNode, "hp_txt");
	attact_txt2 = _G.CTypeCast:findText(rootNode, "attact_txt2");
	hp_txt2 = _G.CTypeCast:findText(rootNode, "hp_txt2");

	for i=1,3 do 
		hp_zizhi[i] = _G.CTypeCast:findText(rootNode, "hp_zizhi"..i);
		attack_zizhi[i] = _G.CTypeCast:findText(rootNode, "attack_zizhi"..i);
		grow_zizhi[i] = _G.CTypeCast:findText(rootNode, "grow_zizhi"..i);
		hp_zizhi[i]:setString(_G.TextManager():getText("zizhi1"));
		attack_zizhi[i]:setString(_G.TextManager():getText("zizhi2"));
		grow_zizhi[i]:setString(_G.TextManager():getText("zizhi3"));
	end	

	attact_txt:setString(_G.TextManager():getText("gongji"));
	hp_txt:setString(_G.TextManager():getText("shengming"));
	attact_txt2:setString(_G.TextManager():getText("gongji"));
	hp_txt2:setString(_G.TextManager():getText("shengming"));

	for l=1,3 do
		peiyang_upArry[l] = _G.CTypeCast:findImageView(rootNode, "peiyang_up" .. l);
		peiyang_downArry[l] =  _G.CTypeCast:findImageView(rootNode, "peiyang_down" .. l);
	end

	compose_tanchukuang = _G.CTypeCast:findLayout(rootNode, "compose_tanchukuang");
	compose_tanchukuang:setVisible(false);
	compose_tips = _G.CTypeCast:findText(rootNode, "compose_tips");
	compose_check = _G.CTypeCast:findCheckBox(rootNode, "compose_check");
	compose_cancel = _G.CTypeCast:findButton(rootNode, "compose_cancel");
	compose_ok = _G.CTypeCast:findButton(rootNode, "compose_ok");

	local action = this:getActionTimeline();
	mAction = action:clone();
	peiyang_panel2:runAction(mAction);
	mAction2 = action:clone();
	compose_tanchukuang:runAction(mAction2);

end

function onLuaEvent(_ue, _arg0)
	if(_ue == _G.UE_SHOW) then
		mServantIndex = _arg0;
		if(mServantIndex < 0 or mServantIndex == nil) then return end
		peiyang_panel1:setVisible(true);
		peiyang_panel2:setVisible(false);
		for i=1,8 do
			lockStatuTab[i] = 1;  --0 locl  1:uolock
		end
		initData();
		updateBaseUI();
		this:show();
	elseif(_ue == _G.UE_HIDE) then
		this:close();
	elseif(_ue == _G.UE_UPDATE_DATA) then
		if(this:isShow() == false) then return end
		peiyang_panel1:setVisible(true);
		peiyang_panel2:setVisible(false);
		initData();
		updateBaseUI();
	end
end

function onLoadJson(_result, _jsonString)
	_G.print("--------------peiyanshi gaizao loadjson-----------------");
	if(_jsonString == nil) then
		return;
	end

	if(this:isShow() == false) then return end

	_G.print("_jsonString:" .. _jsonString);
	local content = _G.cjson.decode(_jsonString);
	local t = content["type"];
	local attrs = content["attrs"];
	local grow = _G.tonumber(attrs[3]);
	local attack = _G.tonumber(attrs[2]);
	local hp = _G.tonumber(attrs[1]);
	local skills = content["skills"];	
	_G.print("grow:" .. grow);
	local growRate = grow / 100 * mAttrArry[3].value;
	local hpValue = _G.calculateServantAttrValue(hp, growRate, mServantLv, mAttrArry[1].value);
	local attackValue = _G.calculateServantAttrValue(attack, growRate, mServantLv, mAttrArry[2].value);

	peiyang_attack2:setString(attackValue);
	peiyang_hp2:setString(hpValue);

	--ui
	peiyang_panel1:setVisible(false);
	peiyang_panel2:setVisible(true);

	peiyang_zizhiNumArry3[1]:setString(_G.ftoi(hp / 100 * mAttrArry[1].value) .. "/" .. mAttrArry[1].value );
	peiyang_zizhiBarArry3[1]:setPercent(hp);
	peiyang_zizhiTextArry3[1]:loadTexture(checkZizhi(hp));

	peiyang_zizhiNumArry3[2]:setString(_G.ftoi(attack / 100 * mAttrArry[2].value) .. "/" .. mAttrArry[2].value );
	peiyang_zizhiBarArry3[2]:setPercent(attack);
	peiyang_zizhiTextArry3[2]:loadTexture(checkZizhi(attack));

	peiyang_zizhiNumArry3[3]:setString(grow / 100 * mAttrArry[3].value .. "/" .. mAttrArry[3].value );	
	peiyang_zizhiBarArry3[3]:setPercent(grow);
	peiyang_zizhiTextArry3[3]:loadTexture(checkZizhi(grow));


	for i=1,3 do
		peiyang_upArry[i]:setVisible(false);
		peiyang_downArry[i]:setVisible(false);
	end
	if(hp > mServantHp) then
		peiyang_upArry[1]:setVisible(true);
	elseif(hp < mServantHp) then
		peiyang_downArry[1]:setVisible(true);
	end
	if(attack > mServantAttack) then
		peiyang_upArry[2]:setVisible(true);
	elseif(attack < mServantAttack) then
		peiyang_downArry[2]:setVisible(true);
	end
	if(grow > mServantGrow) then
		peiyang_upArry[3]:setVisible(true);
	elseif(grow < mServantGrow) then
		peiyang_downArry[3]:setVisible(true);
	end



	skillCount = #skills;
	for i=1,skillCount do
		_G.print("skillId:" .. skills[i])
		local skill = _G.SkillTable():getItemById(skills[i]);
		local skillIcon = 13160;
		local skillId = 129501;
		local skillStar = 1;
		if(skill ~= nil) then 
			skillIcon = skill.icon;
			skillId = skill.id;
			skillStar = skill.learnLv;
		end
		peiyang_skillArry3[i]:loadTexture(skillIcon);	
		peiyang_skillArry3[i]:setUserString("skillId", skillId);
		peiyang_skillKuang3[i]:loadTexture(_G.skillKuang[skillStar]);
	end

	for j =skillCount+1,5 do
		peiyang_skillArry3[j]:loadTexture(5567);
		peiyang_skillArry3[j]:setUserString("skillId", 0);
		peiyang_skillKuang3[j]:loadTexture(_G.skillKuang[1]);
	end

	updateReformUI();

	mAction:play("animation1", false);
	_G.MyTimer():registerAgent("gaizaoEff", "playGaizaoEff", this:getName(), 0.8, 1, false);
end

-- function ActionTimeLine_onFinished(_animationName, _key)
-- 	_G.print("gaizao's animation!!!!!!!!!!!!!!!!!!");
-- 	if(_animationName == "animation1") then
-- 		--_G.SuperTools():playUiEffectNode(40118, peiyang_icon2);  --不起作用
-- 		--rootNode:stopAllActions();
-- 	end
-- end

function playGaizaoEff()
	_G.MyTimer():unregisterAgent("gaizaoEff", this:getName());	
	_G.SuperTools():playUiEffectNode(40118, peiyang_icon2);
end


--初始化数据
function initData()
	local servantInfo = _G.TeamManager():getServantByIndex(mServantIndex);
	if(servantInfo == nil) then return end
	mServantId = servantInfo.id;
	mServantLv = servantInfo.lv;
	mServantHp = servantInfo.hp;
	mServantAttack = servantInfo.attack;
	mServantGrow = servantInfo.grow;
	local skillCount = _G.TeamManager():getSkillSize(mServantIndex);
	if(skillCount <= 0) then return end 
	skillIdTab = {};
	_G.print("initData:skill count:" .. skillCount);
	for i=1,skillCount do
		skillIdTab[i] = _G.TeamManager():getSkillId(mServantIndex, i-1);
	end

	--女仆表
	local servantData  = _G.ServantTable():getItemById(mServantId);
	if(servantData ~= nil) then
		--local id = servantData.id;
		mServantName = servantData.name;
		mServantOpenLv = servantData.openLv
		mServantMaxLv = servantData.maxLv;
		mServantIcon = servantData.img;
		local maxAttrs = servantData.maxAttrs; --属性最大值 eg:"HP#10000|ATT#1000|GROW#2.0"
		local maxAttrsTab = _G.split(maxAttrs, "|");
		for i,v in _G.ipairs(maxAttrsTab) do
			local tab = _G.split(v, "#");
			mAttrArry[i] = {};
			mAttrArry[i].name = tab[1];
			mAttrArry[i].value = _G.tonumber(tab[2]);
		end
	end
	
	--女仆升级表
	-- local servantLevelUpData = _G.servantLevelUpTable():getItemByLv(lv);
	-- if(servantLevelUpData ~= nil) then
	-- 	local upgradeStuffs = servantLevelUpData.upgradeStuffs;  --升级所需材料 eg:"8041,1|8042,2|8043,3"
	-- 	local upgradeStuffsArry = _G.split(updateStuffs, "|");
	-- 	mStuffsArry = {};
	-- 	for i,v in _G.ipairs(upgradeStuffsArry) do
	-- 		local tab = _G.split(v, ",");
	-- 		mStuffsArry[i] = {};
	-- 		mStuffsArry[i].itemId = tab[1];
	-- 		mStuffsArry[i].num = tab[2];
	-- 	end
	-- 	mServantmMoney = servantLevelUpData.money;
	-- end
end

--更新女仆基础属性(ui)
function updateBaseUI()
	peiyang_lv1:setString(_G.TextManager():getText("level1") .. ":" .. mServantLv);
	peiyang_name1:setString(mServantName);
	peiyang_icon1:loadTexture(mServantIcon);

	local growRate = mServantGrow / 100 * mAttrArry[3].value;
	local hp = _G.calculateServantAttrValue(mServantHp, growRate, mServantLv, mAttrArry[1].value);
	local attack = _G.calculateServantAttrValue(mServantAttack, growRate, mServantLv, mAttrArry[2].value);
	
	peiyang_hp1:setString(hp);
	peiyang_attack1:setString(attack)

	peiyang_zizhiNumArry1[1]:setString(_G.ftoi(mServantHp / 100 * mAttrArry[1].value) .. "/" .. mAttrArry[1].value);
	peiyang_zizhiBarArry1[1]:setPercent(mServantHp);
	peiyang_zizhiTextArry1[1]:loadTexture(checkZizhi(mServantHp));

	peiyang_zizhiNumArry1[2]:setString(_G.ftoi(mServantAttack / 100 * mAttrArry[2].value) .. "/" .. mAttrArry[2].value);
	peiyang_zizhiBarArry1[2]:setPercent(mServantAttack);
	peiyang_zizhiTextArry1[2]:loadTexture(checkZizhi(mServantAttack));

	peiyang_zizhiNumArry1[3]:setString(growRate .. "/" .. mAttrArry[3].value);	
	peiyang_zizhiBarArry1[3]:setPercent(mServantGrow);
	peiyang_zizhiTextArry1[3]:loadTexture(checkZizhi(mServantGrow));

	for i=1,8 do --3 attr; 5 skill
		if(lockStatuTab[i] == 0) then
			peiyang_lockArry[i]:loadTexture(5551);
		else
			peiyang_lockArry[i]:loadTexture(5552);
		end
	end

	_G.print("skilltab size:" .. #skillIdTab);
	for i=1,#skillIdTab do
		_G.print("skill id:" .. skillIdTab[i]);
		local skill = _G.SkillTable():getItemById(skillIdTab[i]);
		local skillIcon = 13160;
		local skillId = 129501;
		local skillStar = 1;
		if(skill ~= nil) then 
			skillIcon = skill.icon;
			skillId = skill.id;
			skillStar = skill.learnLv;
		end
		peiyang_skillArry1[i]:loadTexture(skillIcon);	
		peiyang_skillArry1[i]:setUserString("skillId", skillId);
		peiyang_skillKuang1[i]:loadTexture(_G.skillKuang[skillStar]);
		peiyang_lockArry[i+3]:setVisible(true);
	end

	for j = #skillIdTab+1,5 do
		peiyang_skillArry1[j]:loadTexture(5567);
		peiyang_skillArry1[j]:setUserString("skillId", 0);
		peiyang_skillKuang1[j]:loadTexture(_G.skillKuang[1]);
		peiyang_lockArry[j+3]:setVisible(false);
	end

	--改造后技能的位置可能改变，锁的位置也要处理下
	for k=4,8 do --上锁的技能全部解锁
		if(lockStatuTab[k] == 0) then  --上锁
			lockStatuTab[k] = 1;
			peiyang_lockArry[k]:loadTexture(5552);
		end
	end

	for k=4,8 do  --上锁技能改造后可能换了位置，锁的位置也要跟着移动
		for i=1,#mLockSkillIdArry do
			if(mLockSkillIdArry[i] == peiyang_skillArry1[k-3]:getUserString("skillId")) then
				lockStatuTab[k] = 0;
				peiyang_lockArry[k]:loadTexture(5551);
			end
		end
	end

	updateCost();
end

--更新消耗UI
function updateCost()
	mLockCount = 0;
	for i=1,8 do --3 attr; 5 skill
		if(lockStatuTab[i] == 0) then
			mLockCount = mLockCount + 1;
		end
	end

	local costStr = _G.servant_getReformCost(mLockCount);
	local costTab = _G.split(costStr, ";");
	local costMoney = _G.tonumber(costTab[2]);
	mServantMoney = costMoney;
	local itemId = costTab[3];
	local costItemCount = _G.tonumber(costTab[4]);
	mServantItemCount = costItemCount;
	local totalMoney = _G.UserManager():getMoney();

	_G.BagManager():calculateAllItem(_G.ITEM_TYPE_CONSUME);
	local bgItemCount = 0;
	local size = _G.BagManager():getItemByTypeSize();
	for i=0, size-1 do
		local itemSt = _G.BagManager():getItemByIndex(i);
		if(_G.tonumber(itemId) == itemSt.id) then
			bgItemCount = bgItemCount + itemSt.num;
		end
	end

	peiyang_item:setString(bgItemCount .. "/" .. costItemCount);
	peiyang_money:setString(_G.num_length_ctrl(totalMoney) .. "/" .. _G.num_length_ctrl(costMoney));

	--虽然等级条件不符时不会进入该ui，但以防万一，再做一次等级判断
	local userLv = _G.UserManager():getLevel();
	if(totalMoney >= costMoney and bgItemCount >= costItemCount and userLv >= _G.SYS_OPENLV_REMODEL) then
		peiyang_reform_redPoint:setVisible(true);
	else
		peiyang_reform_redPoint:setVisible(false);
	end
end

--更新改造对比中的原属性ui
function updateReformUI()
	local growRate = mServantGrow / 100 * mAttrArry[3].value;
	--local hp = _G.calculateServantAttrValue(mServantHp, growRate, mServantLv, mAttrArry[1].value);
	--local attack = _G.calculateServantAttrValue(mServantAttack, growRate, mServantLv, mAttrArry[2].value);

	--peiyang_attack:setString(attack)
	--peiyang_hp:setString(hp);
	peiyang_lv2:setString(_G.TextManager():getText("level1") ..":" ..  mServantLv);
	peiyang_name2:setString(mServantName);
	peiyang_icon2:loadTexture(mServantIcon);

	peiyang_zizhiNumArry2[1]:setString(_G.ftoi(mServantHp / 100 * mAttrArry[1].value) .. "/" .. mAttrArry[1].value );
	peiyang_zizhiBarArry2[1]:setPercent(mServantHp);
	peiyang_zizhiTextArry2[1]:loadTexture(checkZizhi(mServantHp));

	peiyang_zizhiNumArry2[2]:setString(_G.ftoi(mServantAttack / 100 * mAttrArry[2].value) .. "/" .. mAttrArry[2].value);
	peiyang_zizhiBarArry2[2]:setPercent(mServantAttack);
	peiyang_zizhiTextArry2[2]:loadTexture(checkZizhi(mServantAttack));

	peiyang_zizhiNumArry2[3]:setString(growRate .. "/" .. mAttrArry[3].value);	
	peiyang_zizhiBarArry2[3]:setPercent(mServantGrow);
	peiyang_zizhiTextArry2[3]:loadTexture(checkZizhi(mServantGrow));

	_G.print("skilltab size:" .. #skillIdTab);
	for i=1,#skillIdTab do
		local skill = _G.SkillTable():getItemById(skillIdTab[i]);
		local skillIcon = 13160;
		local skillId = 129501;
		local skillStar = 1;
		if(skill ~= nil) then 
			skillIcon = skill.icon;
			skillId = skill.id;
			skillStar = skill.learnLv;
		end
		peiyang_skillArry2[i]:loadTexture(skillIcon);	
		peiyang_skillArry2[i]:setUserString("skillId", skillId);
		peiyang_skillKuang2[i]:loadTexture(_G.skillKuang[skillStar]);
	end

	for j = #skillIdTab+1,5 do
		peiyang_skillArry2[j]:loadTexture(5567);
		peiyang_skillArry2[j]:setUserString("skillId", 0);
		peiyang_skillKuang2[j]:loadTexture(_G.skillKuang[1]);
	end
end

--构建改造字符串
function constuctReformStr()
	mLockSkillIdArry = {};
	local reformStr = ""

	-- lockStatuTab: 0 = KHOA (giu nguyen), 1 = MO (cho phep cai tao).
	-- Bug cu: dieu kien dao nguoc (==0) -> mac dinh tat ca =1 nen reformStr RONG
	-- => bam Cai tao khong doi gi, bam "Dung ban moi" cung khong doi.
	if(lockStatuTab[1] == 1) then
		reformStr = reformStr .. "HP;";
	end
	if(lockStatuTab[2] == 1) then
		reformStr = reformStr .. "ATT;";
	end
	if(lockStatuTab[3] == 1) then
		reformStr = reformStr .. "GROW;";
	end

	local index = 0;
	for j=4,8 do
		if(lockStatuTab[j] == 1) then
			index = index + 1;
			reformStr = reformStr .. "SKILL_" .. j-4 .. ";";
			mLockSkillIdArry[index] = peiyang_skillArry1[j-3]:getUserString("skillId");
		end
	end
	return reformStr;
end

function  onClick(_sender)
	local name = _sender:getName();
	_G.print("name:" .. name);
	if(name == "peiyang_closeBtn") then
		mLockSkillIdArry = {};
		this:close();
		return;
	elseif(name == "peiyang_reform") then
		local money = _G.UserManager():getMoney();
		local content;
		local userLv = _G.UserManager():getLevel();
		if(userLv < _G.SYS_OPENLV_REMODEL) then
			local content = _G.TextManager():getText2("nvpuGaizaoLv1", _G.SYS_OPENLV_REMODEL);
			_G.UIManager():FireEvent3s(_G.UE_SHOW, content, "", "", "tanchukuang");
		elseif(money < mServantMoney) then
			_G.print("reform money"); 
			content = _G.TextManager():getText("notEnoughMoney");
			_G.UIManager():FireEvent3s(_G.UE_SHOW, content,  "", "dianjinshou", "tanchukuang");
		elseif(_G.servant_redPointCheck_reform(0, mLockCount) == false) then --mServantIndex --红点条件是金币和材料数量，上一个if已经排除金币
			_G.print("reform item");
			content = _G.TextManager():getText("nvpuNoItem");
			_G.UIManager():FireEvent3s(_G.UE_SHOW, content, "", "shop:openUi", "tanchukuang");
		else
			local reformStr = constuctReformStr();
			_G.print("reformStr:" .. reformStr);
			if(isShowTips == false) then
				_G.sendC2SCmd("servant:reform:" .. mServantId .. ":" .. reformStr);
			else
				_G.print("should show checkBox");
				compose_check:setSelectedState(false);
				compose_tanchukuang:setVisible(true);
				compose_tips:setString(_G.TextManager():getText("gaizaoTips"));
				mAction2:play("animation2", false);
			end
		end
	elseif(name == "peiyang_useOld") then
		peiyang_panel1:setVisible(true);
		peiyang_panel2:setVisible(false);
		updateBaseUI();
	elseif(name == "peiyang_useNew") then
		_G.sendC2SCmd("servant:reformConfirm:" .. mServantId);
	end

	for i=1,8 do
		if(name == peiyang_lockArry[i]:getName()) then
			_G.print("lock" .. i);
			if(lockStatuTab[i] == 0) then
				lockStatuTab[i] = 1;
				peiyang_lockArry[i]:loadTexture(5552);
			elseif(lockStatuTab[i] == 1) then
				lockStatuTab[i] = 0;
				peiyang_lockArry[i]:loadTexture(5551);
			end

			updateCost();
		end
	end

	if(peiyang_panel1:isVisible()) then
		for i=1, 5 do
			if(name == peiyang_skillArry1[i]:getName()) then
				local skillId = _sender:getUserString("skillId");
				_G.print("skillId:" .. skillId);
				if(skillId ~= "0") then
					_G.UIManager():FireEvent1f(_G.UE_SHOW, _G.tonumber(skillId), "Tips_jineng");
				end
				return;
			end
		end
	elseif(peiyang_panel2:isVisible()) then
		for i=1, 5 do
			if(name == peiyang_skillArry2[i]:getName()) then
				local skillId = _sender:getUserString("skillId");
				if(skillId ~= "0") then
					_G.UIManager():FireEvent1f(_G.UE_SHOW, _G.tonumber(skillId), "Tips_jineng");
				end
				return;
			elseif(name == peiyang_skillArry3[i]:getName()) then
				local skillId = _sender:getUserString("skillId");
				if(skillId ~= "0") then
					_G.UIManager():FireEvent1f(_G.UE_SHOW, _G.tonumber(skillId), "Tips_jineng");
				end
				return;
			end
		end
	end

	if(name == "compose_cancel") then
		compose_tanchukuang:setVisible(false);
	elseif(name == "compose_ok") then
		local reformStr = constuctReformStr();
		_G.sendC2SCmd("servant:reform:" .. mServantId .. ":" .. reformStr);
		compose_tanchukuang:setVisible(false);
	end
end

--以后用global表
function checkZizhi(_percent)
	if(_percent > 0 and _percent <= 65) then
		return normalId;
	elseif(_percent > 65 and _percent <=80 ) then
		return okId;
	elseif(_percent >80 and _percent <=90) then
		return goodId;
	elseif(_percent >90) then
		return perfectId;
	end
end

function getReformCost(_unLockCount)
	if(_unLockCount < 0 or _unLockCount > 8) then return end
	return reformCostTab[_unLockCount]
end

function onTouch(_sender)
	local name = _sender:getName();
	if(name == "compose_check") then
		compose_check:setSelectedState(isShowTips);
		isShowTips = not isShowTips
	end
end