-------------data:2016.8.10-------------------------
-------------author:swallow_JT----------------------

local pys_name;
local pys_heroImg;
local pys_hp;
local pys_attack;
local pys_hpBar;
local pys_attackBar;
local pys_itemNameArry = {};
local pys_itemNumArry = {};
local pys_itemPanelArry={};
local pys_itemBtnArry = {};
local pys_itemBgArry = {};
local pys_itemIconArry = {};
local pys_itemKuangArry = {};
local pys_levelUpEff;
local pys_levelUp_redPoint;
local pys_remodel_redPoint;
local peiyang_money;
local peiyang_remodelOpenText;
local pys_remodelText
local pys_levelUpText

local mServantIndex;
local mServantId;
local mServantLv
local mServantHp;
local mServantAttack
local mServantName;
local mServantOpenLv
local mServantMaxLv
local mServantMaxAttrs
local mServantIcon
local mServantmMoney
local mAttrArry = {}
local mStuffsArry = {};  --所需材料
local mNeedMoney;

local itemEffIdTab = {40120, 40121, 40122};


function init()
	local rootNode = this:getLayout();
	pys_name = _G.CTypeCast:findText(rootNode, "pys_name");
	pys_heroImg = _G.CTypeCast:findImageView(rootNode, "pys_heroImg")
	pys_hp = _G.CTypeCast:findText(rootNode, "pys_hpExp")
	pys_attack = _G.CTypeCast:findText(rootNode, "pys_attackExp")
	pys_hpBar = _G.CTypeCast:findLoadingBar(rootNode, "pys_hpExpBar")
	pys_attackBar = _G.CTypeCast:findLoadingBar(rootNode, "pys_attackExpBar")
	pys_levelUpEff = _G.CTypeCast:findLayout(rootNode, "pys_levelUpEff");
	pys_levelUp_redPoint = _G.CTypeCast:findImageView(rootNode, "pys_levelUp_redPoint");
	pys_remodel_redPoint = _G.CTypeCast:findImageView(rootNode, "pys_remodel_redPoint");
	peiyang_money = _G.CTypeCast:findText(rootNode, "peiyang_money");
	peiyang_remodelOpenText = _G.CTypeCast:findText(rootNode, "peiyang_remodelOpenText");
	pys_remodelText = _G.CTypeCast:findText(rootNode, "pys_remodelText");
	pys_levelUpText = _G.CTypeCast:findText(rootNode, "pys_levelUpText");
	
	for i=1,3 do
		pys_itemNameArry[i] = _G.CTypeCast:findText(rootNode, "pys_itemName".. i);
		pys_itemNumArry[i] = _G.CTypeCast:findText(rootNode, "pys_itemNum".. i);
		pys_itemPanelArry[i] = _G.CTypeCast:findButton(rootNode, "pys_itemPanel".. i);
		--pys_itemBtnArry[i] = _G.CTypeCast:findButton(rootNode, "pys_itemBtn".. i);
		pys_itemBgArry[i] = _G.CTypeCast:findImageView(rootNode, "pys_itemBg".. i);
		pys_itemIconArry[i] = _G.CTypeCast:findImageView(rootNode, "pys_itemIcon".. i);
		pys_itemKuangArry[i] = _G.CTypeCast:findImageView(rootNode, "pys_itemKuang".. i);
	end

	hp_txt = _G.CTypeCast:findText(rootNode, "hp_txt")
	attack_txt = _G.CTypeCast:findText(rootNode, "attack_txt")
	hp_txt:setString(_G.TextManager():getText("shengming"))
	attack_txt:setString(_G.TextManager():getText("gongji"))
end

function onLuaEvent(_ue, _arg0, _arg1) --index, effFlag
	if(_ue == _G.UE_SHOW) then
		mServantIndex = _arg0   --id/index  just one now
		local servantSize = _G.TeamManager():getServantSize();
		_G.print("servant size:" .. servantSize);
		if(mServantIndex < 0 or mServantIndex >= servantSize or mServantIndex == nil) then return end
		initData();
		updateUI();
		this:show();
	elseif(_ue == _G.UE_HIDE) then
		this:close();
	elseif(_ue == _G.UE_UPDATE_DATA) then
		if(this:isShow() == false) then return end
		initData();
		updateUI();
		local gaizaoUI = _G.UIManager():getUIViewByName("tanchu_peiyangshi_gaizao");
		if(gaizaoUI:isShow() == false) then
			_G.SuperTools():playUiEffectNode(40119, pys_levelUpEff);
		end
	elseif(_ue == _G.UE_UPDATE) then
		if(this:isShow() == false) then return end
		initData();
		updateUI();
	elseif(_ue == _G.UE_REAPOINT_UPDATE) then
		--目前只开放一个女仆，索引参数传0，未来开放多个女仆，主界面红点需要遍历所有女仆，传-1
		if(_G.servant_redPointCheck_levelUp(0) == true or _G.servant_redPointCheck_reform(0,0) == true) then 
			_G.UIManager():FireEvent2f(_G.UE_REAPOINT_UPDATE, 32, 1, "main");
		else
			_G.UIManager():FireEvent2f(_G.UE_REAPOINT_UPDATE, 32, 0, "main");
		end
	end
end

function initData()
	local servantInfo = _G.TeamManager():getServantByIndex(mServantIndex);
	if(servantInfo == nil) then return end
	mServantId = servantInfo.id;
	mServantLv = servantInfo.lv;
	_G.print("mServantId:" .. mServantId);
	

	--女仆表
	local servantData  = _G.ServantTable():getItemById(mServantId);
	if(servantData ~= nil) then
		--local id = servantData.id;
		mServantName = servantData.name;
		mServantOpenLv = servantData.openLv
		mServantMaxLv = servantData.maxLv;
		mServantIcon = servantData.icon;
		local maxAttrs = servantData.maxAttrs; --属性最大值 eg:"HP#10000|ATT#1000|GROW#2.0"
		--_G.print("maxAttrs:" ..maxAttrs);
		local maxAttrsTab = _G.split(maxAttrs, "|");
		mAttrArry = {};
		for i,v in _G.ipairs(maxAttrsTab) do
			_G.print("maxAttrs:v:" ..v);
			local tab = _G.split(v, "#");
			mAttrArry[i] = {};
			mAttrArry[i].name = tab[1];
			mAttrArry[i].value = tab[2];
		end
	end
	--_G.print("servant grow:" .. servantInfo.grow);
	mServantGrow = servantInfo.grow / 100 * mAttrArry[3].value;	 
	mServantHp = _G.calculateServantAttrValue(servantInfo.hp, mServantGrow, mServantLv, mAttrArry[1].value);
	mServantAttack = _G.calculateServantAttrValue(servantInfo.attack, mServantGrow, mServantLv, mAttrArry[2].value);

	--女仆升级表
	local servantLevelUpData = _G.ServantLevelUpTable():getItemById(mServantLv+1);
	if(servantLevelUpData ~= nil) then
		local upgradeStuffs = servantLevelUpData.upgradeStuffs;  --升级所需材料 eg:"8041,1|8042,2|8043,3"
		mNeedMoney = _G.tonumber(servantLevelUpData.money);
--		_G.print("upgradeStuffs:" ..upgradeStuffs);
		local upgradeStuffsArry = _G.split(upgradeStuffs, "|");
		mStuffsArry = {};
		for i,v in _G.ipairs(upgradeStuffsArry) do
			--_G.print("upgradeStuffs:v:" ..v);
			local tab = _G.split(v, ",");
			mStuffsArry[i] = {};
			mStuffsArry[i].itemId = tab[1];
			mStuffsArry[i].num = tab[2];
		end
		mServantmMoney = servantLevelUpData.money;
	end
end

function onLoadJson(_result, _jsonString)
	if(_jsonString == nil) then
		return;
	end
	--this:show();
end

function updateUI()
	pys_name:setString(mServantName .. "(" .. _G.TextManager():getText("level1") .. mServantLv .. _G.TextManager():getText("level2") ..")");
	pys_hp:setString(mServantHp);
	pys_attack:setString(mServantAttack);
	pys_heroImg:loadTexture(mServantIcon);
	pys_remodelText:setString(_G.TextManager():getText("reform"));
	pys_levelUpText:setString(_G.TextManager():getText("level_up"));

	local isShowLevelRedPoint = 0;
	for i=1,3 do
		local itemId = mStuffsArry[i].itemId;
		local itemCount = mStuffsArry[i].num;
		local itemBase = _G.ItemTable():getItemById(itemId);
		local photoId = itemBase.photoId;	
		local name = itemBase.name;
		local starLv = itemBase.startLv;
		local frameIcon = _G.getPinjieColor(starLv)
		_G.print("frameIcon:" .. frameIcon);
		local bgIcon = _G.getPinjieBackground(starLv);

		--bgItemCount need calculate
		local bgItemCount = 0;
		_G.BagManager():calculateAllItem(_G.ITEM_TYPE_CONSUME);
		local size = _G.BagManager():getItemByTypeSize();
		_G.print("itemId:" .. itemId);
		for i=0, size-1 do
			local itemSt = _G.BagManager():getItemByIndex(i);
			if(_G.tonumber(itemId) == itemSt.id) then
				_G.print("item num:" .. itemSt.num);
				bgItemCount = bgItemCount + itemSt.num;
			end
		end
		if bgItemCount < _G.tonumber(itemCount) then
			pys_itemNumArry[i]:setColor(_G.Color3B.RED);
		else
			pys_itemNumArry[i]:setColor(_G.Color3B.GREEN);
			isShowLevelRedPoint = isShowLevelRedPoint + 1;
			_G.SuperTools():playUiEffectNode(itemEffIdTab[i], pys_itemPanelArry[i])
		end
		pys_itemNumArry[i]:setString(bgItemCount .. " / " .. itemCount);
		pys_itemNameArry[i]:setString(name);
		pys_itemBgArry[i]:loadTexture(bgIcon);
		pys_itemKuangArry[i]:loadTexture(frameIcon);
		pys_itemIconArry[i]:loadTexture(photoId);
		pys_itemPanelArry[i]:setUserString("itemId", itemId);
	end

	local lv = _G.UserManager():getLevel();
	local money = _G.UserManager():getMoney();
	if(isShowLevelRedPoint == 3 and mServantLv < lv and mServantmMoney <= money) then
		pys_levelUp_redPoint:setVisible(true);
	else
		pys_levelUp_redPoint:setVisible(false);
	end

	if(_G.servant_redPointCheck_reform(0, 0)) then --mServantIndex, 0) == true) then --未来开放多女仆，需要传入当前女仆索引
		pys_remodel_redPoint:setVisible(true);
	else
		pys_remodel_redPoint:setVisible(false);
	end

	local money = _G.UserManager():getMoney();
	peiyang_money:setString(_G.num_length_ctrl(money) .. "/" .. _G.num_length_ctrl(mNeedMoney));

	if(lv < _G.SYS_OPENLV_REMODEL) then
		peiyang_remodelOpenText:setVisible(true);
		local content = _G.TextManager():getText2("nvpuGaizaoLv2", _G.SYS_OPENLV_REMODEL);
		peiyang_remodelOpenText:setString(content);
	else
		peiyang_remodelOpenText:setVisible(false);
	end
end

function  onClick(_sender)
	local name = _sender:getName();
	if(name == "pys_closeBtn") then
		_G.SuperTools():removeUIEffect(this:getName());
		this:close();
		_G.UIManager():FireEvent(_G.UE_SHOW, "main");
	elseif(name == "pys_levelUpBtn") then
		local money = _G.UserManager():getMoney();
		local content
		if(money < mServantmMoney) then
			content = _G.TextManager():getText("notEnoughMoney");
			_G.UIManager():FireEvent3s(_G.UE_SHOW, content, "", "dianjinshou", "tanchukuang");
		elseif(mServantLv == _G.UserManager():getLevel()) then
			content = _G.TextManager():getText("peiyang_levelLimit");  --女仆等级不能超过玩家队伍等级
			_G.UIManager():FireEvent3s(_G.UE_SHOW, content, "", "", "tanchukuang");
		elseif(_G.servant_redPointCheck_levelUp(0) == false) then --mServantIndex --红点条件是金币和材料数量，上一个if已经排除金币
			content = _G.TextManager():getText("nvpuNoItem");
			_G.UIManager():FireEvent3s(_G.UE_SHOW, content, "", "shop:openUi", "tanchukuang");
			_G.print("need item")
		else
			_G.sendC2SCmd("servant:upgradeLv:" .. mServantId);
			_G.print("need other")
		end
	elseif(name == "pys_remodelBtn") then
		-- if(mServantLv < _G.SYS_OPENLV_REMODEL) then
		-- 	local content = _G.TextManager():getText2("nvpuGaizaoLv1", _G.SYS_OPENLV_REMODEL);
		-- 	_G.UIManager():FireEvent3s(_G.UE_SHOW, content, "", "", "tanchukuang");
		-- else
			_G.UIManager():FireEvent1f(_G.UE_SHOW, 0, "tanchu_peiyangshi_gaizao"); --mServantIndex
		--end
	elseif(name == "pys_itemPanel1" or name == "pys_itemPanel2" or name == "pys_itemPanel3") then
		local itemId = _sender:getUserString("itemId");
		_G.UIManager():FireEvent1f(_G.UE_SHOW, _G.tonumber(itemId), "tanchu_tips");
	elseif(name == "btn_help") then
		_G.UIManager():FireEvent1s(_G.UE_SHOW,"peiyangshi","tanchu_zuiqiangwangzhe_guizeshuoming");
	end
end