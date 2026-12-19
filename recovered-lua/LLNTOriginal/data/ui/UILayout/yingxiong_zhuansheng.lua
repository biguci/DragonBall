
local ENTRY = "Entry";
local EMPTY = "Empty"

local itemList = {};

--==============================
local curHeroId = "";
local curHeroProp = nil;
local curHeroBasicProp = nil;
local canSuicide = true;
local stuffDataBack = nil;
local maxRebirthLv = false;
local action = nil;

local btn_emptyPanel = nil;
local rebirthList = {};
local rebirthDataList = {};
local isauto = false;
local my_money = nil;
local cost_money = nil;
local rebirthTab = {};
local curRebirthLv = nil;
local status = nil;
local skillNum = 3
local thisLayout
local haloPos = {}

function init()
	thisLayout = this:getLayout();
	for i=1, skillNum do
		rebirthList[i] = _G.CTypeCast:findImageView(thisLayout, "rebirth_halo"..i );
	end
	haloPos[1] = {{75, 70}, {175, 70}}
	haloPos[2] = {{38, 70}, {125, 70}, {210, 70}}

	btn_emptyPanel = _G.CTypeCast:findButton(thisLayout, "btn_emptyPanel");
	heroAuras = _G.CTypeCast:findImageView(thisLayout, "heroAuras");
	curEmptyIconBg = _G.CTypeCast:findButton(thisLayout, "curEmptyIconBg");
	curEmptyIcon = _G.CTypeCast:findButton(thisLayout, "curEmptyIcon"); 
	curRoleIcon = _G.CTypeCast:findImageView(thisLayout, "curRoleIcon");
	row2_1 = _G.CTypeCast:findText(thisLayout, "row2_1");
	row2_2 = _G.CTypeCast:findText(thisLayout, "row2_2");
	row3_1 = _G.CTypeCast:findText(thisLayout, "row3_1");
	row3_2 = _G.CTypeCast:findText(thisLayout, "row3_2");
	btn_back = _G.CTypeCast:findButton(thisLayout, "btn_back");
	btn_tips = _G.CTypeCast:findButton(thisLayout, "btn_tips");
	btn_auto_rebirth = _G.CTypeCast:findButton(thisLayout, "btn_auto_rebirth");
	btn_rebirth = _G.CTypeCast:findButton(thisLayout, "btn_rebirth");
	btn_rebirthstone = _G.CTypeCast:findButton(thisLayout, "btn_rebirthstone");
	rebirthstone_nums = _G.CTypeCast:findText(thisLayout, "rebirthstone_nums");
	money_consume = _G.CTypeCast:findText(thisLayout, "money_consume"); 
	cur_rebirthLv = _G.CTypeCast:findText(thisLayout, "cur_rebirthLv"); 
	rebirth_odds = _G.CTypeCast:findText(thisLayout, "rebirth_odds"); 
	lucky_loadingbar = _G.CTypeCast:findLoadingBar(thisLayout, "lucky_loadingbar"); 
	lucky_txt = _G.CTypeCast:findText(thisLayout, "lucky_txt"); 
	zscg_panel = _G.CTypeCast:findLayout(thisLayout, "zscg_panel"); 
	hp1 = _G.CTypeCast:findText(thisLayout, "hp1"); 
	hp2 = _G.CTypeCast:findText(thisLayout, "hp2"); 
	attack1 = _G.CTypeCast:findText(thisLayout, "attack1"); 
	attack2 = _G.CTypeCast:findText(thisLayout, "attack2"); 
	background1 = _G.CTypeCast:findImageView(thisLayout, "background1");
	photo1 = _G.CTypeCast:findImageView(thisLayout, "photo1");
	kuang1 = _G.CTypeCast:findImageView(thisLayout, "kuang1");
	background2 = _G.CTypeCast:findImageView(thisLayout, "background2");
	photo2 = _G.CTypeCast:findImageView(thisLayout, "photo2");
	kuang2 = _G.CTypeCast:findImageView(thisLayout, "kuang2");
	hero_name1 = _G.CTypeCast:findText(thisLayout, "hero_name1"); 
	hero_name2 = _G.CTypeCast:findText(thisLayout, "hero_name2"); 
	strengthenLv2 = _G.CTypeCast:findText(thisLayout, "strengthenLv2");
	strengthenLv1 = _G.CTypeCast:findText(thisLayout, "strengthenLv1");
	unlocktips_panel = _G.CTypeCast:findImageView(thisLayout, "unlocktips_panel");
	unlocktips_txt = _G.CTypeCast:findText(thisLayout, "unlocktips_txt");
	skill_name = _G.CTypeCast:findText(thisLayout, "skill_name");
	auto_rebirth_img = _G.CTypeCast:findImageView(thisLayout, "auto_rebirth_img");

	reborn_hp_txt = _G.CTypeCast:findText(thisLayout, "reborn_hp_txt");
	reborn_attack_txt = _G.CTypeCast:findText(thisLayout, "reborn_attack_txt");
	reborn_tips_txt = _G.CTypeCast:findText(thisLayout, "reborn_tips_txt");
	reborn_curlv_txt = _G.CTypeCast:findText(thisLayout, "reborn_curlv_txt");
	reborn_probability_txt = _G.CTypeCast:findText(thisLayout, "reborn_probability_txt");
	cur_cost_txt = _G.CTypeCast:findText(thisLayout, "cur_cost_txt");
	btn_rebirthstone_redPoint = _G.CTypeCast:findImageView(thisLayout, "btn_rebirthstone_redPoint");

	reborn_hp_txt:setString(_G.TextManager():getText("shengming"))
	reborn_attack_txt:setString(_G.TextManager():getText("gongji"))
	reborn_tips_txt:setString(_G.TextManager():getText("reborn_tips"))
	reborn_curlv_txt:setString(_G.TextManager():getText("reborn_curlv"))
	reborn_probability_txt:setString(_G.TextManager():getText("reborn_probability"))
	cur_cost_txt:setString(_G.TextManager():getText("cur_cost"))


	action = this:getActionTimeline();
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)

	if _ue == _G.UE_SHOW then
		this:show();
		isauto = false;
		for i=1, skillNum do
			rebirthList[i]:setVisible(false);
		end
		initData();
		btn_rebirthstone_redPoint:setVisible(status);
	elseif _ue == _G.UE_HIDE then
		this:hide();
	elseif _ue == _G.UE_RECEIVE_BROADCAST then

	elseif _ue == _G.UE_REAPOINT_UPDATE then
		
		if _arg0 == 0 then		
			status = false;
		else 
			status = true;
		end		
	elseif _ue == _G.UE_UPDATE then
		if _arg0 == "updateHero" then
			curHeroId = _arg1;
			_G.sendC2SCmd("hero:openRebirthUI:"..curHeroId);
			_G.SuperTools():removeAllSpine(curRoleIcon);
			_G.SuperTools():removeAllSpine(nextRoleIcon);
			_G.SuperTools():removeWidgetEffect(heroAuras);
			_G.SuperTools():removeWidgetEffect(targetAuras);
			if curHeroId ~= "" then
				curHeroProp = _G.HeroManager():getHeroFromCallMap(curHeroId):getProperty();
				curHeroBasicProp = curHeroProp:getHeroData();
				_G.SuperTools():displaySpine(curRoleIcon, curHeroBasicProp.animationId, "idle");
				_G.SuperTools():displaySpine(nextRoleIcon, curHeroBasicProp.animationId, "idle");
			end	
			updateHero();
			updateMaterial();
		elseif _arg0 == "RebirthLvChange" then
			isauto = false;
			unlockButton();
			auto_rebirth_img:loadTexture("8551")
			_G.MyTimer():unregisterAgent("Key1", this:getName());
			updateHero();
			updateMaterial();
			showResultPanel(true);
		elseif _arg0 == "luckChange" then
			_G.sendC2SCmd("hero:openRebirthUI:"..curHeroId);
			updateHero();
			updateMaterial();
		elseif _arg0 == "increase_money" then
			
			updateMaterial();
		end
	end

end

function onLoadJson(_result, _jsonString)
	if _jsonString == nil or _jsonString == "" then
		return;
	end	
	_G.print(_jsonString)
	local content = _G.cjson.decode(_jsonString)
	local mtype = content["type"] 
	local desc = content["desc"];
	if mtype == 1 then   -- 转生失败
		_G.SuperTools():createGradientTips(reborn_probability_txt, desc, 0, 0,"");
	else	
		rebirth_odds:setString(desc);
	end	
end

function onClick(_sender)
	local name = _sender:getName();
	_G.print("==========name:"..name);
	if name == "btn_back" then
		local srcUIName = this:getUserString("SrcUIName");
		_G.print("srcUIName:" .. srcUIName);
		if(srcUIName ~= nil) then
			if(srcUIName == "huodong_qitiankuanghuan") then
				_G.UIManager():FireEvent(_G.UE_UPDATE_DATA, srcUIName);  --update,qitian记录点击的日和组
			else
				_G.UIManager():FireEvent(_G.UE_SHOW, srcUIName);  --战斗结束将所有ui关闭，所以这里用show，不是update
			end
		end
		_G.MyTimer():unregisterAgent("Key1", this:getName());
		isauto = false;
		_G.SuperTools():removeAllSpine(curRoleIcon);
		_G.SuperTools():removeAllSpine(nextRoleIcon);
		_G.SuperTools():removeWidgetEffect(heroAuras);
		_G.SuperTools():removeWidgetEffect(targetAuras);
		this:close();
	elseif name == "curEmptyIconBg" or name == "curRoleIcon" or name == "curEmptyIcon" then
		--打开角色框
		isauto = false;
		_G.MyTimer():unregisterAgent("Key1", this:getName());
		_G.UIManager():FireEvent2s(_G.UE_SHOW, "selectHeroToZhuanShen", curHeroId, "tanchu_shangzhenxuanze_yxhb");
	elseif name == "btn_rebirth" then
		_G.SuperTools():setDelayTimeForBtn(btn_rebirth, 0.5);
		suicide();
	elseif name == "btn_auto_rebirth" then
		if isauto == true then
			isauto = false;
			unlockButton();
			_G.MyTimer():unregisterAgent("Key1", this:getName());
			auto_rebirth_img:loadTexture("8551")
		elseif isauto == false then
			isauto = true;
			suicide();
		end
	elseif _G.SuperTools():hasTag(name, "btn_entry") == true then
		local index = _G.SuperTools():getNumByWidgetName(name, "_") - 1;
		lookDetail(index);
	elseif name == "btn_tips" then
		_G.UIManager():FireEvent1s(_G.UE_SHOW, "hero_zhuansheng", "tanchu_zuiqiangwangzhe_guizeshuoming");
	elseif name == "zscg_panel" then
		showResultPanel(false);
		if (curRebirthLv == 10) then	
			local skill = _G.SkillTable():getItemById(_G.tonumber(rebirthTab[1]));
			_G.UIManager():FireEvent1s(_G.UE_SHOW, skill.id, "jineng_jiesuo");
		elseif 	(curRebirthLv == 20) then
			local skill = _G.SkillTable():getItemById(_G.tonumber(rebirthTab[2]));
			_G.UIManager():FireEvent1s(_G.UE_SHOW, skill.id, "jineng_jiesuo");
		end
	elseif name == "btn_rebirthstone" then
		_G.UIManager():getUIViewByName("zhujiemian_xingqiu_tansuo"):setUserString("SrcUIName", this:getName());
		_G.UIManager():FireEvent(_G.UE_SHOW, "zhujiemian_xingqiu_tansuo");	
	else
		for i=1,skillNum do
			if name == "rebirth_halo"..i then
				_G.print("================")
				if rebirthDataList ~= nil and (i < 0 or i > #rebirthDataList) then
					return;
				end
				_G.UIManager():FireEvent3s(_G.UE_SHOW, curHeroId, rebirthDataList[i], _G.tostring(i*10), "Tips_jineng");
			end	
		end	
	end
end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	--_sender 对应list , _touchSender 对应点中的控件 
	
end


function lockButton( ... )
	-- body
	btn_back:setEnabled(false);
	btn_rebirth:setEnabled(false);
	btn_rebirthstone:setEnabled(false);
	btn_tips:setEnabled(false);
	curEmptyIconBg:setEnabled(false);
end

function unlockButton( ... )
	-- body
	btn_back:setEnabled(true);
	btn_rebirth:setEnabled(true);
	btn_rebirthstone:setEnabled(true);
	btn_tips:setEnabled(true);
	curEmptyIconBg:setEnabled(true);
end
function initData()
	showResultPanel(false);
	cur_rebirthLv:setString("--")
	rebirth_odds:setString("--")
	money_consume:setString("0")
	rebirthstone_nums:setString("0/0")
	lucky_txt:setString("0/0")
	lucky_loadingbar:setPercent(0)
	curHeroId = "";
	curHeroProp = nil;
	curHeroBasicProp = nil;
	row2_1:setString("0");
	row3_1:setString("0");
	row2_2:setString("0");
	row3_2:setString("0");
	--updateHero();
	--updateMaterial();
end

function updateHero()
	curEmptyIcon:setVisible(true);
	-- _G.SuperTools():removeAllSpine(curRoleIcon);
	-- _G.SuperTools():removeAllSpine(nextRoleIcon);
	-- _G.SuperTools():removeWidgetEffect(heroAuras);
	-- _G.SuperTools():removeWidgetEffect(targetAuras);
	

	-- for i=1,2 do
	-- 	rebirthList[i]:setVisible(false);
	-- end	

	if curHeroId ~= "" then
		--curHeroProp = _G.HeroManager():getHeroFromCallMap(curHeroId):getProperty();
		--curHeroBasicProp = curHeroProp:getHeroData();
		--_G.SuperTools():displaySpine(curRoleIcon, curHeroBasicProp.animationId, "idle");
		--_G.SuperTools():displaySpine(nextRoleIcon, curHeroBasicProp.animationId, "idle");
		
		curRebirthLv = curHeroProp:getRebirthLv();
		if curRebirthLv == 20 then
			tmpRebirthLv1 = curRebirthLv
		else	
			tmpRebirthLv1= curRebirthLv+1;
		end
		if curRebirthLv == 0 then
			tmpRebirthLv2 = curRebirthLv+1;
		else
			tmpRebirthLv2 = curRebirthLv;
		end	
		local curLuck = curHeroProp:getLuck();
		_G.print("curRebirthLv==============="..curRebirthLv)
		local data = _G.RebirthTable():getItemByLv(tmpRebirthLv1);
		local curdata = _G.RebirthTable():getItemByLv(tmpRebirthLv2);
		lucky_txt:setString(curLuck.."/"..data.luckLimit)
		lucky_loadingbar:setPercent(curLuck*100/data.luckLimit);
		_G.print("================="..curLuck);
		--播放转生Buff
		if curdata.buffState > 0 then
			if curdata.buffState == 2 then
				_G.SuperTools():removeWidgetEffect(heroAuras);
			end	
			local buffId = _G.SuperTools():splitString(curHeroBasicProp.rebirthBuffEffect, ";", curdata.buffState - 1);
			local bData = _G.BufferTable():getItemById(buffId);
			_G.SuperTools():playUiEffectNode(bData.effIdsStr, heroAuras);
		end
		if curRebirthLv < 2 then
			local buffId = _G.SuperTools():splitString(curHeroBasicProp.rebirthBuffEffect, ";", curdata.buffState);
			local bData = _G.BufferTable():getItemById(buffId);
			_G.SuperTools():playUiEffectNode(bData.effIdsStr, targetAuras);
		end
--		curHeroLv:setString("LV "..curHeroProp:getLevel());
		


		local rebirthStr = curHeroBasicProp.rebirthBuff;
		rebirthTab = _G.split(rebirthStr,";");
		local tmpTab = {};
		local count = 1;
		if (curRebirthLv+1 == 10) then
			local skill = _G.SkillTable():getItemById(_G.tonumber(rebirthTab[1]));
			skill_name:setString(skill.name)
		elseif 	(curRebirthLv+1 == 20 ) then
			local skill = _G.SkillTable():getItemById(_G.tonumber(rebirthTab[2]));
			skill_name:setString(skill.name)
		end	

		for i=1, skillNum do
			rebirthList[i] = _G.CTypeCast:findImageView(thisLayout, "rebirth_halo"..i );
			rebirthList[i]:setVisible(false);
		end

		for i=1,#rebirthTab do
			local skill = _G.SkillTable():getItemById(_G.tonumber(rebirthTab[i]));
			if skill.icon > 0 then
				rebirthList[i]:loadTexture(""..skill.icon);
				rebirthList[i]:setVisible(true);
				if #rebirthTab == 2 then
					rebirthList[i]:setPositionXY(haloPos[1][i][1], haloPos[1][i][2])
				elseif #rebirthTab == 3 then
					rebirthList[i]:setPositionXY(haloPos[2][i][1], haloPos[2][i][2])
				end
					
				tmpTab[count] = rebirthTab[i];
				count = count+1;
			end
			local lockImage = _G.CTypeCast:findImageView(rebirthList[i], "lock");
			if curdata.buffState >=i then
				lockImage:setVisible(false);
			else 
				lockImage:setVisible(true);	
			end	
		end
		if count > 0 then
			rebirthDataList = tmpTab;
		end	
		
		local curPinJie = curHeroProp:getStrengthenLv();
		local curHeroFinalProp = _G.HeroManager():getHeroFromCallMap(curHeroId):getFightDataForView(true);
		local hpMax = curHeroFinalProp.hpMax;
		local phyAttack = curHeroFinalProp.phyAttack;
		row2_1:setString("".._G.math.floor(hpMax));--气血
		row3_1:setString("".._G.math.floor(phyAttack));--攻击 
		
		
		local size = _G.RebirthTable():getSize();
		local maxLv = _G.RebirthTable():getItemByIndex(size - 1).lv;
	
		if curRebirthLv == maxLv then

			row2_2:setString("MAX");
			row3_2:setString("MAX");
			rebirth_odds:setString("--")
			money_consume:setString("0")
			rebirthstone_nums:setString("0/0");
			local btnStr = ""..(curRebirthLv).." ".._G.TextManager():getText("z");
			cur_rebirthLv:setString(btnStr);
		else
			local ret = _G.HeroManager():previewUpgradeHeroRebirthLv(curHeroId, 1);
			local nextHp = _G.SuperTools():splitString(ret, "#", 0);
			local nextAttack = _G.SuperTools():splitString(ret, "#", 1);
--			row1_2:setString(""..(curRebirthLv + 1).._G.TextManager():getText("z").." +"..curPinJie);
			row2_2:setString("".._G.math.floor(_G.tonumber(nextHp)));
			row3_2:setString("".._G.math.floor(_G.tonumber(nextAttack)));
		--	btn_suicide:setVisible(true);
			
			local btnStr = ""..(curRebirthLv).." ".._G.TextManager():getText("z");
			cur_rebirthLv:setString(btnStr);
			
			local numImgId = "5047";
			if curRebirthLv == 1 then
				numImgId = "5101";
			end
	--		rebirthNum:loadTexture(numImgId);
		end
		
		curEmptyIcon:setVisible(false);
	else
	--	btn_suicide:setVisible(false);
	end
end

function updateMaterial()
	--0 -> 1, 1 -> 2
	stuffDataBack = nil;
	btn_rebirthstone_redPoint:setVisible(status);
	
	local curRebirthLv = curHeroProp:getRebirthLv();
	local size = _G.RebirthTable():getSize();
	local maxLv = _G.RebirthTable():getItemByIndex(size - 1).lv;
	maxRebirthLv = false;
	if curRebirthLv == maxLv then
		maxRebirthLv = true;
	end	
	--for i = 0, #itemList[ENTRY] do
	--	itemList[ENTRY][i][0]:setVisible(true);
	--end
	local nums = 0;
		_G.BagManager():calculateAllItem(_G.ITEM_TYPE_CONSUME)
		local size = _G.BagManager():getItemByTypeSize();
		for i=0,size-1 do
			local itemSt = _G.BagManager():getItemByIndex(i);--获取背包列表中的物品信息	
			local itemBase = itemSt.baseData           --获取物品基础属性
			local itemId = itemBase.id;
			if itemId == 8037 then -- -- 是转生石		
				nums = nums + itemSt.num;
				--break;
			end			
		end
	_G.print("rebirthstone num = "..nums)
	local data = nil;
	if curRebirthLv == 20 then
		data = _G.RebirthTable():getItemByLv(curRebirthLv);
	else	
	 	data = _G.RebirthTable():getItemByLv(curRebirthLv + 1);
	end	
	local stuffData = {};
	--local stuffDataSize = _G.SuperTools():splitStringSize(data.stuffStr, ";");
	--for i = 0, stuffDataSize - 1 do
		--local itemData = _G.SuperTools():splitString(data.stuffStr, ";", i);
		--stuffData[i] = {};
		stuffData[0] = _G.SuperTools():splitString(data.stuffStr, ",", 0);
		stuffData[1] = _G.SuperTools():splitString(data.stuffStr, ",", 1);
	--end
	my_money = _G.UserManager():getMoney();
	cost_money = data.money;
	if my_money >= data.money then
		money_consume:setColor(_G.Color3B.WHITE)
	else
		money_consume:setColor(_G.Color3B.RED)
	end	
	money_consume:setString(data.money)
	if _G.tonumber(nums) >= _G.tonumber(stuffData[1]) then
		rebirthstone_nums:setColor(_G.Color3B.YELLOW);
	else
		rebirthstone_nums:setColor(_G.Color3B.RED);
	end	
	rebirthstone_nums:setString(nums.."/"..stuffData[1]);
	if _G.tonumber(stuffData[1]) > _G.tonumber(nums) then
		canSuicide = false;
	else
		canSuicide = true;	
	end	
	stuffDataBack = stuffData;
end

function suicide()
	my_money = _G.UserManager():getMoney();
	if curHeroId == "" then
		isauto = false;
		_G.MyTimer():unregisterAgent("Key1", this:getName());
		_G.MsgBox():addConfirmAgain2("", _G.TextManager():getText("selectHero"), "", "");
		return;
	end
	if canSuicide == false then
		isauto = false;
		_G.MyTimer():unregisterAgent("Key1", this:getName());	-- DUNG han auto (bug cu: timer van ban 0.4s -> spam/treo)
		unlockButton();
		auto_rebirth_img:loadTexture("8551")
		_G.MsgBox():addConfirmAgain2("", _G.TextManager():getText("materialEnough"), "", "");
		return;
	end
	if maxRebirthLv == true then
		isauto = false;
		_G.MyTimer():unregisterAgent("Key1", this:getName());	-- DUNG auto khi da max
		unlockButton();
		auto_rebirth_img:loadTexture("8551")
		_G.MsgBox():addConfirmAgain2("", _G.TextManager():getText("maxRebirthLv"), "", "");
		return;
	end	
	if cost_money > my_money then
		isauto = false;
		_G.MyTimer():unregisterAgent("Key1", this:getName());	-- DUNG auto khi thieu tien
		unlockButton();
		auto_rebirth_img:loadTexture("8551")
		_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("notEnoughMoney"), "", "goldFinger:openUi", "tanchukuang");
		return;
	end	

	copyUpgradeInfo();
	
	--hero:rebirth:要转生的英雄ID
	
	if isauto == true then
		auto_rebirth_img:loadTexture("8597")
		lockButton();
		local msg = "hero:oneKeyRebirth:"..curHeroId;
		_G.print("===========msg:"..msg);
		_G.sendC2SCmd(msg);
		_G.MyTimer():registerAgent("Key1", "suicide", this:getName(), 0.4, 1, false);
	else
		local msg = "hero:oneKeyRebirth:"..curHeroId;
		_G.print("===========msg:"..msg);
		_G.sendC2SCmd(msg);	
	end	
end

function lookDetail(_index)
	if stuffDataBack ~= nil then
		_G.print("===========stuffDataBack[".._index.."][0]:"..stuffDataBack[_index][0]);
--		local itemData = _G.ItemTable():getItemById(stuffDataBack[_index][0]);
		_G.UIManager():FireEvent1s(_G.UE_SHOW, ""..stuffDataBack[_index][0], "tanchu_tips");
	end
end

function copyUpgradeInfo()
	
	local heroIcon = curHeroBasicProp.photoId;
	local heroName = curHeroBasicProp.name;
	local starLv = curHeroProp:getStar();
	local kuangIcon = _G.getPinjieColor(starLv);
   	local bgIcon = _G.getPinjieBackground(starLv);
   	hero_name1:setString(heroName)
   	hero_name2:setString(heroName)
   	photo1:loadTexture(heroIcon)
   	photo2:loadTexture(heroIcon)
   	background1:loadTexture(bgIcon)
   	background2:loadTexture(bgIcon)
   	kuang1:loadTexture(kuangIcon)
   	kuang2:loadTexture(kuangIcon)
	curHeroProp = _G.HeroManager():getHeroFromCallMap(curHeroId):getProperty();
	local curRebirthLv = curHeroProp:getRebirthLv();
	local curPinJie = curHeroProp:getStrengthenLv();
	strengthenLv1:setString(""..curRebirthLv.._G.TextManager():getText("z").." +"..curPinJie);
	strengthenLv2:setString(""..(curRebirthLv + 1).._G.TextManager():getText("z").." +"..curPinJie);
	unlocktips_panel:setVisible(false);
	
	local oldHp = _G.tonumber(row2_1:getString());
	local newHp = _G.tonumber(row2_2:getString());
	hp1:setString(""..newHp);
--	hp2:setString("+"..(newHp - oldHp));
	hp2:setString("+6%");
	
	local oldAttack = _G.tonumber(row3_1:getString());
	local newAttack = _G.tonumber(row3_2:getString());
	attack1:setString(""..newAttack);
--	attack2:setString("+"..(newAttack - oldAttack));
	attack2:setString("+6%");
end

function showResultPanel(_flag)
	if _flag == true then
		_G.print("=======================111111222")
		zscg_panel:setVisible(true);
		_G.SuperTools():playUiEffectNode(40059, zscg_panel)
		action:play("zscg_panel", false);
		if (curRebirthLv == 10) or (curRebirthLv == 20 ) then
			unlocktips_panel:setVisible(true);
			
		end	

	else
		zscg_panel:setVisible(false);
	end
end