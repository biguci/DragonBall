
local bagId;
local mType;
local source;  --记录跳转到这个界面是背包的状态，如果是普通状态退出时要发事件返回背包
local materialId;
local equipCost;
local strengthenLv;
local forgeLv;
local mStrLv = 0;   
local mForgeLv = 0;   -- lv cua PHOI: mon duoc luyen len theo lv CAO HON (luat goc)
local starLv = 0;
local bagIdArr = {};
-- ===== TINH LUYEN: moi lan DUNG 1 trang bi cung sao (user chot), toi da +30 =====
-- Bang cu doi 2/4/5/6 mon tu bac 10/15/20/26 da BO (server config.EQUIP_REFINE_COST
-- cung ve [(0, 1)]).
local REFINE_MOC = {0};
local REFINE_SO  = {1};
local matList = {};          -- danh sach bagId lieu da chon

function refine_can(lv)
	local n = 1;
	for i = 1, #REFINE_MOC do
		if lv >= REFINE_MOC[i] then n = REFINE_SO[i]; end
	end
	return n;
end

function refine_da_chon()
	local n = 0;
	for _ in _G.pairs(matList) do n = n + 1; end
	return n;
end

function refine_co_trong_list(id)
	for _, v in _G.pairs(matList) do
		if v == id then return true; end
	end
	return false;
end
local equipStarTab = {};
local equipAttributeTab = {};
local effArr = {};
local suitAttributeRichText = nil;
local tempFightPower = 0;
local itemId1, itemId2 = 0, 0  --材料1，材料2

local zhuangbeiLayout
local jinglian
local strengthenBackground
local strengthenPhoto
local strengthenKuang
local materialBackground
local materialPhoto
local materialKuang
local selectRoleBtn
local strengthenNextBackground
local strengthenNextPhoto
local strengthenNextKuang
local strLv
local strNextLv
local materialName
local strengthenName
local strengthenNextName
local materialStrengthLv
local strengthenChangePanel
local strengthenLevel
local strengthenNextLevel
local strengthenAttackText
local strengthenHpText
local strengthenAttack
local strengthenNextAttack
local strengthenHp
local strengthenNextHp
local strengthenMoney
local strengthenMaxLevelTips
local strengthenSuccEffect
local duanzao
local forgeBackground
local forgePhoto
local forgeKuang
local forgeLvEffect
local forgeSuccEffect
local forgeHammerSpine
local curForgeLv
local forgeLevel
local forgeAttackText
local forgeHpText
local forgeNextLevel
local forgeAttack
local forgeNextAttack
local forgeHp
local forgeNextHp
local forgeMoney
local oneKeyForgeCostText
local oneKeyForgeBtn
local forgeBtn
local suitAttributeText
local equipStrengthen_redpoint
local equipName
local equipLv
local equipDesc
local equipIcon
local equipStrengthenLv
local rootNode
local suitAttributeScroll

function init()
	rootNode = this:getLayout();
	
	zhuangbeiLayout = _G.CTypeCast:findLayout(rootNode, "zhuangbeiLayout");
	jinglian = _G.CTypeCast:findLayout(rootNode, "jinglian");
	strengthenBackground = _G.CTypeCast:findImageView(rootNode, "strengthenBackground");
	strengthenPhoto = _G.CTypeCast:findImageView(rootNode, "strengthenPhoto");
	strengthenKuang = _G.CTypeCast:findImageView(rootNode, "strengthenKuang");
	materialBackground = _G.CTypeCast:findImageView(rootNode, "materialBackground");
	materialPhoto = _G.CTypeCast:findImageView(rootNode, "materialPhoto");
	materialKuang = _G.CTypeCast:findImageView(rootNode, "materialKuang");
	selectRoleBtn = _G.CTypeCast:findButton(rootNode, "selectRoleBtn");
	strengthenNextBackground = _G.CTypeCast:findImageView(rootNode, "strengthenNextBackground");
	strengthenNextPhoto = _G.CTypeCast:findImageView(rootNode, "strengthenNextPhoto");
	strengthenNextKuang = _G.CTypeCast:findImageView(rootNode, "strengthenNextKuang");
	strLv = _G.CTypeCast:findTextBMFont(rootNode, "strLv");
	strNextLv= _G.CTypeCast:findTextBMFont(rootNode, "strNextLv");
	materialName= _G.CTypeCast:findText(rootNode, "materialName");
	strengthenName= _G.CTypeCast:findText(rootNode, "strengthenName");
	strengthenNextName = _G.CTypeCast:findText(rootNode, "strengthenNextName");
	materialStrengthLv= _G.CTypeCast:findTextBMFont(rootNode, "materialStrengthLv");

	strengthenChangePanel= _G.CTypeCast:findLayout(rootNode, "strengthenChangePanel");
	strengthenLevel= _G.CTypeCast:findText(rootNode, "strengthenLevel");
	strengthenNextLevel= _G.CTypeCast:findText(rootNode, "strengthenNextLevel");
	strengthenAttackText= _G.CTypeCast:findText(rootNode, "strengthenAttackText");
	strengthenHpText= _G.CTypeCast:findText(rootNode, "strengthenHpText");
	strengthenAttack= _G.CTypeCast:findTextBMFont(rootNode, "strengthenAttack");
	strengthenNextAttack= _G.CTypeCast:findTextBMFont(rootNode, "strengthenNextAttack");
	strengthenHp= _G.CTypeCast:findTextBMFont(rootNode, "strengthenHp");
	strengthenNextHp= _G.CTypeCast:findTextBMFont(rootNode, "strengthenNextHp");
	strengthenMoney = _G.CTypeCast:findTextBMFont(rootNode, "strengthenMoney");
	strengthenMaxLevelTips= _G.CTypeCast:findText(rootNode, "strengthenMaxLevelTips");
	strengthenSuccEffect= _G.CTypeCast:findLayout(rootNode, "strengthenSuccEffect");

	init2();

end

function init2()
	duanzao = _G.CTypeCast:findLayout(rootNode, "duanzao");
	forgeBackground = _G.CTypeCast:findImageView(rootNode, "forgeBackground");
	forgePhoto = _G.CTypeCast:findImageView(rootNode, "forgePhoto");
	forgeKuang = _G.CTypeCast:findImageView(rootNode, "forgeKuang");
	forgeLvEffect = _G.CTypeCast:findLayout(rootNode, "forgeLvEffect");
	forgeSuccEffect = _G.CTypeCast:findLayout(rootNode, "forgeSuccEffect");
	forgeHammerSpine = _G.CTypeCast:findLayout(rootNode, "forgeHammerSpine");
	curForgeLv  = _G.CTypeCast:findTextBMFont(rootNode, "curForgeLv");
	forgeLevel = _G.CTypeCast:findTextBMFont(rootNode, "forgeLevel");
	forgeAttackText = _G.CTypeCast:findText(rootNode, "forgeAttackText");
	forgeHpText = _G.CTypeCast:findText(rootNode, "forgeHpText");
	forgeNextLevel = _G.CTypeCast:findTextBMFont(rootNode, "forgeNextLevel");
	forgeAttack = _G.CTypeCast:findTextBMFont(rootNode, "forgeAttack");
	forgeNextAttack = _G.CTypeCast:findTextBMFont(rootNode, "forgeNextAttack");
	forgeHp = _G.CTypeCast:findTextBMFont(rootNode, "forgeHp");
	forgeNextHp = _G.CTypeCast:findTextBMFont(rootNode, "forgeNextHp");
	forgeMoney = _G.CTypeCast:findTextBMFont(rootNode, "forgeMoney");
	oneKeyForgeCostText = _G.CTypeCast:findText(rootNode, "oneKeyForgeCostText");
	oneKeyForgeBtn = _G.CTypeCast:findButton(rootNode, "oneKeyForgeBtn");
	forgeBtn = _G.CTypeCast:findButton(rootNode, "forgeBtn");
	suitAttributeText = _G.CTypeCast:findText(rootNode, "suitAttributeText");
	equipStrengthen_redpoint = _G.CTypeCast:findImageView(rootNode, "equipStrengthen_redpoint");

	equipLv = _G.CTypeCast:findTextBMFont(rootNode, "equipLv");
	equipDesc = _G.CTypeCast:findText(rootNode, "equipDesc");
	equipIcon = _G.CTypeCast:findImageView(rootNode, "equipIcon");
	equipName = _G.CTypeCast:findText(rootNode, "equipName");
	equipStrengthenLv = _G.CTypeCast:findTextBMFont(rootNode, "equipStrengthenLv");
	suitAttributeScroll = _G.CTypeCast:findScrollView(rootNode, "suitAttributeScroll");
	jingliang_tips_txt = _G.CTypeCast:findText(rootNode, "jingliang_tips_txt");
	strengthenMoney_txt = _G.CTypeCast:findText(rootNode, "strengthenMoney_txt");
	ForgeLv_txt = _G.CTypeCast:findText(rootNode, "ForgeLv_txt");
	forgeMoney_txt = _G.CTypeCast:findText(rootNode, "forgeMoney_txt");
	for i=1, 7 do
		equipStarTab[i-1] = _G.CTypeCast:findImageView(rootNode, "equipStarIcon"..i);
	end
	for i=1, 5 do 
		equipAttributeTab[i] = _G.CTypeCast:findImageView(rootNode, "equipAttribute"..i);
	end
	
	effArr[1] = 40008;
	effArr[2] = 40009;
	effArr[3] = 40010;
	effArr[4] = 40011;
	effArr[5] = 40012;
	
	jingliang_tips_txt:setString(_G.TextManager():getText("jinglian_tisp"));
	strengthenMaxLevelTips:setString(_G.TextManager():getText("jinglian_perfect"))
	strengthenMoney_txt:setString(_G.TextManager():getText("jldz_cost"))
	ForgeLv_txt:setString(_G.TextManager():getText("forgeLv_txt"))
	forgeAttackText:setString(_G.TextManager():getText("forge_attack"))
	forgeHpText:setString(_G.TextManager():getText("forge_hp"))
	forgeMoney_txt:setString(_G.TextManager():getText("jldz_cost"))
	strengthenHpText:setString(_G.TextManager():getText("shengming"))
	strengthenAttackText:setString(_G.TextManager():getText("gongji"))
	suitAttributeRichText = _G.RichText:create(suitAttributeText);
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2, _arg3)

	if _ue == _G.UE_SHOW then
		mType = _arg0;
		bagId = _arg1;
		source = _arg2;
		
		forgeLvEffect:setVisible(false);
		forgeHammerSpine:setVisible(false);
		forgeSuccEffect:setVisible(false);
	--	strengthenSuccEffect:setVisible(false);
		oneKeyForgeCostText:setVisible(false);
		
		if this:isShow() == false then 
			this:show();
			_G.print("---------------- tempFightPower set 0 ");
			tempFightPower = 0;
			mStrLv = 0;
			mForgeLv = 0;
			mForgeLv = 0;
		end
		
		_G.print("mType = "..mType.." bagId = "..bagId);
		update_left_panel();
		
	elseif _ue == _G.UE_HIDE then
		this:hide();
	elseif _ue == _G.UE_UPDATE then 
		local state = _arg0;
		if state == "select_material" then --选择完精炼材料
			materialId = _G.tostring(_arg1);
			-- CONG DON: moi lan chon them 1 mon cho den khi du so can
			if not refine_co_trong_list(materialId) then
				if refine_da_chon() < refine_can(strengthenLv) then
					matList[#matList + 1] = materialId;
				end
			end
			strengthen_material_update();
		elseif state == "forge_change" then  --下面的这些都是通过协议发的事件
			if mType == "forge" then 
				update_left_panel();
				play_effect();
			end
		elseif state == "strengthen_change" then 
			if mType == "strengthen" then
				update_left_panel();
				play_effect();
			end
		elseif state == "forge_level_up" then 
			local lv = _G.tonumber(_arg1);
			local flag = _G.tonumber(_arg2)
			local money = _G.tonumber(_arg3);
			if lv > 0 and flag == 0 then --锻造成功
				_G.print("-----forge level up +" ..lv);
				
				forgeLvEffect:setVisible(true);
				_G.SuperTools():removeWidgetEffect(forgeLvEffect);
				_G.SuperTools():playUiEffectNode(effArr[lv], forgeLvEffect, this:getName());
				
			elseif lv > 0 and flag == 1 then --一键锻造成功
				_G.print("-----one key forge level up："..lv.."\ncost："..money);
				oneKeyForgeCostText:setVisible(true);
			--	oneKeyForgeCostText:setText("锻造升级：".. lv .."级\n消耗金币：".. money .."");
				oneKeyForgeCostText:setText( _G.TextManager():getText2("oneKeyForgeCost", lv.."#"..money) );
				
				_G.MyTimer():unregisterAgent("oneKeyForge", this:getName());
				_G.MyTimer():registerAgent("oneKeyForge", "oneKeyForgeCostText_animation", this:getName(), 1.5, 1, false); 
			end
		elseif state == "increase_money" then 
			if this:isShow() == false then 
				return;
			end
			
			local money = nil;
			if mType == "forge" then
				money = forgeMoney;
			else
				money = strengthenMoney;
			end
			if has_enough_money(false) == false then 
				money:setColor(_G.Color3B.RED);
			else
				money:setColor(_G.Color3B.WHITE);
			end
		end
	elseif _ue == _G.UE_RECEIVE_BROADCAST then
		
	end

end

function oneKeyForgeCostText_animation()
	oneKeyForgeCostText:setVisible(false);
end

function onLoadJson(_result, _jsonString)

end

function onClick(_sender)
	local name = _sender:getName();
	
	_G.print("sender name = "..name);
	if name == "forge5Btn" then
		forge_n(5);
	elseif name == "forge10Btn" then
		forge_n(10);
	elseif name == "equipForgeBtn" then 
		forge_btn_click();
	elseif name == "equipStrengthenBtn" then 
		strengthen_btn_click();
	elseif name == "backBtn" then 
		exit_forge_strengthen();
	elseif name == "forgeBtn" then 
		confirm_forge_strenghthen();
	elseif name == "strengthenBtn" then 
		confirm_forge_strenghthen();
	elseif name == "oneKeyForgeBtn" then 
		one_key_forge();
	elseif name == "selectRoleBtn" or name == "materialKuang" then   --精炼材料选择  有材料时点击materialKuang 没材料时点击selectRoleBtn
		select_material();
	end
end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	--_sender 对应list , _touchSender 对应点中的控件 

end

function update_left_panel()

	local itemSt = _G.BagManager():getItemByBagId(bagId)
	forgeLv = itemSt.forgeLv; -- 煅造等级
	strengthenLv = itemSt.strengthenLv; --精炼等级
	local itemId = itemSt.id;
	itemId1 = itemId
	local itemBase = itemSt.baseData;--获取物品基础属性
	local itemType = itemBase.type;
	local photoId = itemBase.photoId;	
	local name = itemBase.name;	
	local descr = itemBase.description;
	local salePrice = itemBase.outPrice;
	starLv = itemBase.startLv;
	local attribute = itemBase.attribute;
	local suitId = itemBase.suitId;
	local kuangIcon = _G.getPinjieColor(starLv);
	local bgIcon = _G.getPinjieBackground(starLv);

	--左侧装备属性显示
	local dzRedPoint = _G.can_strengthen(bagId);
	equipStrengthen_redpoint:setVisible(dzRedPoint);
			
	equipName:setText(name);
	equipLv:setText("LV "..forgeLv);
	equipDesc:setText(descr);
	equipIcon:loadTexture(photoId);
	
	setStrengthLv(equipStrengthenLv, strengthenLv);
	_G.setBallStar(equipStarTab, starLv);
	_G.equip_attribute_show(equipAttributeTab, attribute, bagId, forgeLv, strengthenLv);
	local text = _G.equip_suit_text(suitId, bagId);
	suitAttributeRichText:setText(text);
	suitAttributeScroll:setInnerContainerSize(suitAttributeRichText:getContentSize());
	if (suitAttributeRichText:getContentSize().height < suitAttributeScroll:getInnerContainerSize().height) then 
		suitAttributeText:setPositionXY(0, suitAttributeScroll:getInnerContainerSize().height - suitAttributeRichText:getContentSize().height);
	else
		suitAttributeText:setPositionXY(0, 0);
	end
	suitAttributeScroll:scrollToTop(0, false);
	
	--显示结束
	_G.print("-----tempFightPower = "..tempFightPower);
	if tempFightPower == 0 then 
		tempFightPower = bbdz_power();	--战斗力
	end
	_G.print("------tempFightPower = "..tempFightPower);
	
	equipCost = 0;
	--右侧界面显示
	if mType == "forge" then  --锻造
		duanzao:setVisible(true);
		jinglian:setVisible(false);
		
		forgeLevel:setText("Lv." .. forgeLv);
		forgeNextLevel:setText("Lv." .. forgeLv + 1);
		
		forgePhoto:loadTexture(photoId);
		forgeKuang:loadTexture(kuangIcon);
		forgeBackground:loadTexture(bgIcon);
		
		local expData = _G.ExpTable():getExpDataByLv(forgeLv + 1);
		equipCost = expData.equipCost;
		
	elseif mType == "strengthen" then --精炼
		duanzao:setVisible(false);
		jinglian:setVisible(true);
		
	--	strengthenLevel:setText("精炼+"..strengthenLv);
		strengthenLevel:setText( _G.TextManager():getText("strengthen").."+"..strengthenLv );
		
		strengthenPhoto:loadTexture(photoId);
		strengthenKuang:loadTexture(kuangIcon);
		strengthenBackground:loadTexture(bgIcon);
		strengthenName:setText(name);
		setStrengthLv(strLv, strengthenLv);
		
		strengthenNextPhoto:loadTexture(photoId);
		strengthenNextKuang:loadTexture(kuangIcon);
		strengthenNextBackground:loadTexture(bgIcon);
		strengthenNextName:setText(name);
		
		materialKuang:loadTexture(kuangIcon);
		materialBackground:loadTexture(bgIcon);
		
		bagIdArr = {};		
		matList = {};              -- doi mon / luyen xong -> chon lai tu dau
		if strengthenLv >= _G.MAX_STRENGTHEN_EQUIPMENT then --满级 (ban VN ghi cung 10; Brazil dung hang so)
			strengthenChangePanel:setVisible(false);
			strengthenMaxLevelTips:setVisible(true);    --显示装备满级
			selectRoleBtn:setVisible(true);
			materialKuang:setVisible(false);
			materialName:setVisible(false);
			materialStrengthLv:setVisible(false);
			strNextLv:setVisible(false);
			return;
		else
			strengthenChangePanel:setVisible(true);
			strengthenMaxLevelTips:setVisible(false);
			
			_G.BagManager():calculateDuanzao(bagId);
			size = _G.BagManager():getItemByTypeSize();

			local index = 1;			
			for i=0,size-1 do
				local itemSt =  _G.BagManager():getItemByIndex(i);--获取背包列表中的物品信息	
				local bagItemId = itemSt.bagId;
				local itemBase = itemSt.baseData; --获取物品基础属性
				local name = itemBase.name;
				
				if bagItemId ~= bagId then 
					bagIdArr[index] = bagItemId;-- 求出了可以精炼的装备
					index = index + 1;
				end
			end
			
			if #bagIdArr > 0 then
				materialId = bagIdArr[size];  --最后一个材料
				strengthen_material_update();
			else
				selectRoleBtn:setVisible(true);
				materialKuang:setVisible(false);
				materialName:setVisible(false);
				materialStrengthLv:setVisible(false);
			end			
		end
	end	
	
	--显示属性改变和消耗金钱
	money_attribute_update(mType);
	--显示结束
end

--若装备有被穿上，计算当前战斗力
function bbdz_power()
	local itemSt = _G.BagManager():getItemByBagId(bagId);--获取背包列表中的物品信息	
	local heroId = itemSt.heroIdStr;

	if heroId ~= "" then	
		local controlHero = _G.HeroManager():getHeroFromCallMap(heroId);
		local hasAddfightData = controlHero:getFightDataForView(true);	--加装备buff的数据
		local temp = hasAddfightData.fightPower;	--战斗力
	
		return temp;		
	end
	
	return 0;
end

function money_attribute_update(mType)
	
	if mType == "strengthen" then
		-- LUAT GOC: mon duoc luyen HUONG ca cap tinh luyen cua PHOI. Chinh client goc da
		-- cong `mStrLv` o O CHI SO (`strengthenLv+mStrLv+1`) va o GIA VANG
		-- (`getStrengthCost(starLv, strengthenLv+mStrLv)`); rieng cai NHAN "+N" bi bo sot
		-- nen hien "se len +1" roi nhan duoc +11 -> nay cho khop.
		local dzLv = strengthenLv + mStrLv + 1;
		if dzLv > _G.MAX_STRENGTHEN_EQUIPMENT then
			dzLv = _G.MAX_STRENGTHEN_EQUIPMENT;
		end
		
		setStrengthLv(strNextLv, dzLv);
	--	strengthenNextLevel:setText("精炼+"..dzLv);
		strengthenNextLevel:setText( _G.TextManager():getText("strengthen").."+"..dzLv );
		
		_G.print("starLv = "..starLv.." strengthenLv = "..strengthenLv.." mStrLv = "..mStrLv);
		local costData = _G.getStrengthCost(starLv, strengthenLv + mStrLv);
		equipCost = costData.equipCost;	
		
	elseif mType == "forge" then 
		local maxLv = _G.UserManager():getLevel();
		curForgeLv:setText(forgeLv .. "/" .. maxLv);
	end
	
	local fightdata = _G.ItemTable():getAttributeByLv(bagId, forgeLv, strengthenLv,0);
	local attack = fightdata.phyAttack;
	local hp = fightdata.hpMax;
	local fightdata1;
	if mType == "forge" then 
		fightdata1 = _G.ItemTable():getAttributeByLv(bagId, forgeLv+1, strengthenLv,1);
	else
		-- lv cung duoc huong cai CAO HON -> xem truoc phai tinh theo lv do, khong thi
		-- so hien nho hon ket qua that.
		local lvSau = forgeLv;
		if mForgeLv > lvSau then lvSau = mForgeLv; end
		fightdata1 = _G.ItemTable():getAttributeByLv(bagId, lvSau, strengthenLv+mStrLv+1, 1);
	end
	
	local attack1 = fightdata1.phyAttack;
	local hp1 = fightdata1.hpMax;
	
	local attackText = nil; 
	local curAttack = nil;
	local nextAttack = nil;
	local hpText = nil;
	local curHp = nil;
	local nextHp = nil;
	local money = nil;
	
	if mType == "forge" then 
		attackText = forgeAttackText;
		curAttack = forgeAttack;
		nextAttack = forgeNextAttack;
		hpText = forgeHpText;
		curHp = forgeHp;
		nextHp = forgeNextHp;
		money = forgeMoney;
	elseif mType == "strengthen" then 
		attackText = strengthenAttackText;
		curAttack = strengthenAttack;
		nextAttack = strengthenNextAttack;
		hpText = strengthenHpText;
		curHp = strengthenHp;
		nextHp = strengthenNextHp;
		money = strengthenMoney;
	end
	
	if  attack > 0 then -- 攻击
		attackText:setVisible(true);
		curAttack:setVisible(true);
		curAttack:setText("".._G.math.floor(attack));
		nextAttack:setVisible(true);
		nextAttack:setText("".._G.math.floor(attack1));
	else
		attackText:setVisible(false);
		curAttack:setVisible(false);
		nextAttack:setVisible(false);
	end	
	if  hp > 0 then -- 血量
		hpText:setVisible(true);
		curHp:setVisible(true);
		curHp:setText("".._G.math.floor(hp));
		nextHp:setVisible(true);
		nextHp:setText("".._G.math.floor(hp1));
	else
		hpText:setVisible(false);
		curHp:setVisible(false);
		nextHp:setVisible(false);
	end
	
	if has_enough_money(false) == false then 
		money:setColor(_G.Color3B.RED);
	else
		money:setColor(_G.Color3B.WHITE);
	end
	money:setText(equipCost);
end

function strengthen_material_update()
	_G.print("materialId...."..materialId);
	mStrLv = 0;
	mForgeLv = 0;
	local itemSt = _G.BagManager():getItemByBagId(materialId);--获取背包列表中的物品信息	
	local itemBase = itemSt.baseData;--获取物品基础属性
	itemId2 = itemBase.id
	local name = itemBase.name;
	local photoId = itemBase.photoId;
	local kuangIcon = _G.getPinjieColor();
	local bgIcon = _G.getPinjieBackground();
	mStrLv = itemSt.strengthenLv; --精炼等级
	mForgeLv = itemSt.forgeLv;    -- lv phoi (mon se len theo lv cao hon)
	
	local can = refine_can(strengthenLv);
	local da = refine_da_chon();
	selectRoleBtn:setVisible(da < can);      -- con thieu -> van bam chon tiep duoc
	materialKuang:setVisible(true);
	materialName:setVisible(true);
	materialStrengthLv:setVisible(true);
	materialPhoto:loadTexture(photoId);
	if can > 1 then
		materialName:setText(name .. " (" .. da .. "/" .. can .. ")");
	else
		materialName:setText(name);
	end
	setStrengthLv(materialStrengthLv, mStrLv);
	
	money_attribute_update(mType);
end

function has_enough_money( showKuang )
	local money = _G.UserManager():getMoney();
	if money < equipCost then 
		if showKuang == true then 
		--	local content = "金币不足！"; 
			local content = _G.TextManager():getText("notEnoughMoney");
			_G.UIManager():FireEvent3s(_G.UE_SHOW, content, "", "goldFinger:openUi", "tanchukuang");
		end
		return false;
	else
		return true;
	end
end

function can_strengthen()
	if strengthenLv >= _G.MAX_STRENGTHEN_EQUIPMENT then
	--	local content = "这件装备已精练到完美了！";
		local content = _G.TextManager():getText("strengthenPerfect");
		_G.UIManager():FireEvent3s(_G.UE_SHOW, content, "", "", "tanchukuang");
		return false;
	end	
	
	if #bagIdArr < 1 then 
	--	local content = "没有可用的装备材料"; 
		local content = _G.TextManager():getText("noMaterial");
		_G.UIManager():FireEvent3s(_G.UE_SHOW, content, "", "", "tanchukuang");
		return false;
	end
		
	return true;
end

function play_effect()

	if mType == "forge" then --锻造成功
		forgeSuccEffect:setVisible(true);
		forgeHammerSpine:setVisible(true);
		_G.SuperTools():removeWidgetEffect(forgeSuccEffect);
		_G.SuperTools():playUiEffectNode(40007, forgeSuccEffect, this:getName());
		_G.SuperTools():removeSpine(forgeHammerSpine, "zhuangbei_duanzao");
		_G.SuperTools():displaySpine(forgeHammerSpine, "zhuangbei_duanzao");
		
		_G.MyTimer():unregisterAgent("forge", this:getName());
		_G.MyTimer():registerAgent("forge", "update_spine", this:getName(), 1, 1, false);
		
	elseif mType == "strengthen" then --精炼成功
		strengthenSuccEffect:setVisible(true);
		
		_G.SuperTools():removeWidgetEffect(strengthenSuccEffect);
		_G.SuperTools():playUiEffectNode(40013, strengthenSuccEffect, this:getName());
		
		_G.MyTimer():unregisterAgent("strengthen", this:getName());
		_G.MyTimer():registerAgent("strengthen", "strengthen_effect_end", this:getName(), 1.5, 1, false);
	end
	
	local temp = bbdz_power() ;
	_G.print(" power = "..temp.." "..tempFightPower);
	
	if temp > tempFightPower then --战斗力提升了
		local fight = temp - tempFightPower; -- 增加的战斗力
		tempFightPower = temp;
		
		--显示+多少战力 equipStrengthenBtn是定位置用的
		_G.SuperTools():createGradientTips(equipStrengthenBtn, "+"..fight, 250, 300);
	end
end

function update_spine()
	_G.print("spine计时结束");
	forgeHammerSpine:setVisible(false);
	forgeLvEffect:setVisible(false);
	forgeSuccEffect:setVisible(false);
	_G.SuperTools():removeWidgetEffect(forgeSuccEffect);
	_G.SuperTools():removeWidgetEffect(forgeLvEffect);
	_G.SuperTools():removeSpine(forgeHammerSpine, "zhuangbei_duanzao");
end

function strengthen_effect_end()
	strengthenSuccEffect:setVisible(false);
	_G.SuperTools():removeWidgetEffect(strengthenSuccEffect);
end
--锻造 精炼
function confirm_forge_strenghthen()
	local msg = "";
	if mType == "forge" then 
		local lv = _G.UserManager():getLevel();
		if forgeLv >= lv then 
		--	local content = "锻造等级不能超过玩家等级！"; 
			local content = _G.TextManager():getText("forgeLvMax");
			_G.UIManager():FireEvent3s(_G.UE_SHOW, content, "", "", "tanchukuang");
			return;
		end
		
		if has_enough_money(true) == false then 
			return;
		end
		
		msg =  "equip:equipForge:"..bagId;
	elseif mType == "strengthen" then 
		local err1 = has_enough_money(true);
		local err2 = can_strengthen();
		if err1 == false or err2 == false then
			return;
		end	
		
		local can = refine_can(strengthenLv);
		local da = refine_da_chon();
		if da < can then
			local content = _G.TextManager():getText("jinglian_tisp");
			_G.UIManager():FireEvent3s(_G.UE_SHOW,
				content .. " (" .. da .. "/" .. can .. ")", "", "", "tanchukuang");
			return;
		end
		local ds = "";
		for i = 1, #matList do
			if i == 1 then ds = matList[i]; else ds = ds .. "_" .. matList[i]; end
		end
		msg =  "equip:equipStrength:"..bagId..":"..ds;		
	end

	msg = msg..":0";	
	_G.sendC2SCmd(msg);
	
end

-- DUC N CAP (nut +5 / +10 moi them): server nhan tham so 3 >= 2 la so cap can duc,
-- het vang thi dung giua duong (khong bao loi, da duc duoc bao nhieu thi giu).
function forge_n(n)
	local lv = _G.UserManager():getLevel();
	if forgeLv >= lv then
		_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("forgeLvMax"), "", "", "tanchukuang");
		return;
	end
	if has_enough_money(true) == false then
		return;
	end
	_G.sendC2SCmd("equip:equipForge:"..bagId..":"..n);
end

--一键锻造
function one_key_forge()
	local lv = _G.UserManager():getLevel();
	if forgeLv >= lv then 
	--	local content = "锻造等级不能超过玩家等级！"; 
		local content = _G.TextManager():getText("forgeLvMax");
		_G.UIManager():FireEvent3s(_G.UE_SHOW, content, "", "", "tanchukuang");
		return;
	end
		
	if has_enough_money(true) == false then 
		return;
	end

	local msg = "equip:equipForge:"..bagId..":1"		
	_G.sendC2SCmd(msg);
end

--退出界面
function exit_forge_strengthen()
	_G.print("-------exit beibao_duanzao");
	
	_G.SuperTools():removeSpine(forgeHammerSpine, "zhuangbei_duanzao");
	_G.SuperTools():removeUIEffect(this:getName());
	_G.print("------- tempFightPower set 0 ");
	tempFightPower = 0;
	if source == _G.OPEN_BAG_TYPE.NORMAL_OPEN then  --如果从普通状态背包打开，要发事件返回背包。不然在选择过材料后，hide返回的是主界面
		_G.UIManager():FireEvent2f(_G.UE_SHOW, _G.OPEN_BAG_TYPE.NORMAL_OPEN, _G.BAG_STATE.EQUIP, "beibao");
	end
	this:hide();
end

--选择精炼材料
function select_material()
	if can_strengthen() == false then
		return;
	end
	
	_G.UIManager():FireEvent1f2s(_G.UE_SHOW, _G.OPEN_BAG_TYPE.STRENGTHEN_OPEN, "", bagId, "beibao");
end

--锻造按钮
function forge_btn_click()
	if mType == "forge" then 
		return
	end
	
	mType = "forge";
	update_left_panel();
end

--精炼按钮
function strengthen_btn_click()
	if mType == "strengthen" then 
		return
	end
	
	mType = "strengthen";
	update_left_panel();
end

--设置精炼等级
function setStrengthLv(sender, lv)
	sender:setText("+"..lv);
	if lv <= 0 then 
		sender:setVisible(false);
	else
		sender:setVisible(true);
	end
end
