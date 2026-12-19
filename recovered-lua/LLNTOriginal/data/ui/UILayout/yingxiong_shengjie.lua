
local conversionValueList = {0, 0, 100, 500, 2500, 12500, 62500};--对应星级

local roleItemLayout = nil;
local heroItemLayout = nil;
local pieceItemLayout = nil;

local curHeroId = "";
local curHeroProp = nil;
local curHeroBasicProp = nil;
local materialType = "";

local rootNode;
local action;
--===============================
local curHeroTable = nil;
local curHeroTableStatus = nil;
local curPieceTabNum = nil;
local json = {};

local lastRow = 0;
local lastCol = 0;
local lastItem = nil;
local lastTouchWidget = nil;
local tableView = nil;
local lastStrengtrhenLv = 0;
local finalStrengthenLv = 0;
local finalAddExp = 0;
local finalChangeExp = 0;
local curPercent = 0;
local curCost = 0;

local lastItemLayout_hero = nil;--上一个选中的英雄卡牌(现已改成了只能选一个)
local lastIndex_hero = -1;--上一个选中的英雄下标

--===============================
local curSelectHeroId = "";

--===============================
local Sum_coin = 0;
local Sum_addExp = 0;

--================结算变量异步赋值==================
local result_StrengthenLvTemp = "";
local result_addHPTemp = "";
local result_addAttackTemp = "";
local result_StrengthenLv = "";
local result_addHP = "";
local result_addAttack = "";

local result_StrengthenLimitTemp = "";
local result_StrengthenLimit = "";

local progressBar_tp = nil;
local progressText_tp = nil;
local progressExtraText_tp = nil;

local rightLayoutTab = {}
local Panel_1_0 = nil
local Image_5 = nil


function init()
	local thisLayout = this:getLayout();
	
	list = _G.CTypeCast:findListView(thisLayout, "list");
	shengjie_Layout = _G.CTypeCast:findLayout(thisLayout, "shengjie_Layout");
	curRoleIcon = _G.CTypeCast:findImageView(thisLayout, "curRoleIcon");
	materialPanel = _G.CTypeCast:findLayout(thisLayout, "materialPanel");
	btn_RoleEntry = _G.CTypeCast:findButton(thisLayout, "btn_RoleEntry");
	
	row1_1 = _G.CTypeCast:findText(thisLayout, "row1_1");
	row1_2 = _G.CTypeCast:findText(thisLayout, "row1_2");
	row2_1 = _G.CTypeCast:findText(thisLayout, "row2_1");
	row2_2 = _G.CTypeCast:findText(thisLayout, "row2_2");
	row3_1 = _G.CTypeCast:findText(thisLayout, "row3_1");
	row3_2 = _G.CTypeCast:findText(thisLayout, "row3_2");
	costMoney = _G.CTypeCast:findText(thisLayout, "costMoney");
	
	btn_upgradeClass = _G.CTypeCast:findButton(thisLayout, "btn_upgradeClass");
	btn_autoSelect = _G.CTypeCast:findButton(thisLayout, "btn_autoSelect");
	
	xqsw_barBg1 = _G.CTypeCast:findImageView(thisLayout, "xqsw_barBg1");
	previewProgressBar = _G.CTypeCast:findLoadingBar(thisLayout, "previewProgressBar");
	progressBar = _G.CTypeCast:findLoadingBar(thisLayout, "progressBar");
	expEffect = _G.CTypeCast:findLayout(thisLayout, "expEffect");
	progressText = _G.CTypeCast:findText(thisLayout, "progressText");
	progressExtraText = _G.CTypeCast:findText(thisLayout, "progressExtraText");
	tupo_Layout = _G.CTypeCast:findLayout(thisLayout, "tupo_Layout");
	left_Title = _G.CTypeCast:findImageView(thisLayout, "left_Title");
	
	left_Title = _G.CTypeCast:findImageView(thisLayout, "left_Title");
	curRoleIcon_tp = _G.CTypeCast:findImageView(thisLayout, "curRoleIcon_tp");
	btn_tupo = _G.CTypeCast:findButton(thisLayout, "btn_tupo");
	topo_materialPanel = _G.CTypeCast:findLayout(thisLayout, "topo_materialPanel");
	btn_item_entry_tp = _G.CTypeCast:findButton(thisLayout, "btn_item_entry_tp");
	itemBg_tp = _G.CTypeCast:findImageView(thisLayout, "itemBg_tp");
	itemIcon_tp = _G.CTypeCast:findImageView(thisLayout, "itemIcon_tp");
	itemBorder_tp = _G.CTypeCast:findImageView(thisLayout, "itemBorder_tp");
	itemLv_tp = _G.CTypeCast:findTextBMFont(thisLayout, "itemLv_tp");
	strengthenLvBg_tp = _G.CTypeCast:findImageView(thisLayout, "strengthenLvBg_tp");
	strengthenLv_tp = _G.CTypeCast:findText(thisLayout, "strengthenLv_tp");
	btn_item_tp = _G.CTypeCast:findButton(thisLayout, "btn_item_tp");
	
	itemEmpty_tp = _G.CTypeCast:findImageView(thisLayout, "itemEmpty_tp");
	costMoney_tp = _G.CTypeCast:findText(thisLayout, "costMoney_tp");
	curLimit_tp = _G.CTypeCast:findText(thisLayout, "curLimit_tp");
	nextLimit_tp = _G.CTypeCast:findText(thisLayout, "nextLimit_tp");
	curStrengthen_tp = _G.CTypeCast:findText(thisLayout, "curStrengthen_tp");
	nextStrengthen_tp = _G.CTypeCast:findText(thisLayout, "nextStrengthen_tp");
	
	btn_back = _G.CTypeCast:findButton(thisLayout, "btn_back");
	btn_tips = _G.CTypeCast:findButton(thisLayout, "btn_tips");
	btn_hero = _G.CTypeCast:findButton(thisLayout, "btn_hero");
	hero_textImage = _G.CTypeCast:findImageView(thisLayout, "hero_textImage");
	btn_piece = _G.CTypeCast:findButton(thisLayout, "btn_piece");
	piece_textImage = _G.CTypeCast:findImageView(thisLayout, "piece_textImage");
	
	sjcg_panel = _G.CTypeCast:findLayout(thisLayout, "sjcg_panel");
	sjcg_panel2 = _G.CTypeCast:findLayout(thisLayout, "sjcg_panel2");
	yx_title = _G.CTypeCast:findImageView(thisLayout, "yx_title");
	hp1 = _G.CTypeCast:findText(thisLayout, "hp1");
	hp2 = _G.CTypeCast:findText(thisLayout, "hp2");
	attack1 = _G.CTypeCast:findText(thisLayout, "attack1");
	attack2 = _G.CTypeCast:findText(thisLayout, "attack2");
	heroStrengthenLimit_Panel = _G.CTypeCast:findImageView(thisLayout, "heroStrengthenLimit_Panel");
	strengthenLimit1 = _G.CTypeCast:findText(thisLayout, "strengthenLimit1");
	
	strengthenLimit2 = _G.CTypeCast:findText(thisLayout, "strengthenLimit2");
	background1 = _G.CTypeCast:findImageView(thisLayout, "background1");
	photo1 = _G.CTypeCast:findImageView(thisLayout, "photo1");
	kuang1 = _G.CTypeCast:findImageView(thisLayout, "kuang1");
	background2 = _G.CTypeCast:findImageView(thisLayout, "background2");
	photo2 = _G.CTypeCast:findImageView(thisLayout, "photo2");
	kuang2 = _G.CTypeCast:findImageView(thisLayout, "kuang2");
	
	strengthenLv1 = _G.CTypeCast:findText(thisLayout, "strengthenLv1");
	strengthenLv2 = _G.CTypeCast:findText(thisLayout, "strengthenLv2");
	
	hero_name1 = _G.CTypeCast:findText(thisLayout, "hero_name1");
	hero_name2 = _G.CTypeCast:findText(thisLayout, "hero_name2");

	progressBar_tp = _G.CTypeCast:findLoadingBar(thisLayout, "progressBar_tp");
	progressText_tp = _G.CTypeCast:findText(thisLayout, "progressText_tp");
	
	progressExtraText_tp = _G.CTypeCast:findText(thisLayout, "progressExtraText_tp");
	
	hero_hp_panel = _G.CTypeCast:findImageView(thisLayout, "hero_hp_panel");
	hero_attack_panel = _G.CTypeCast:findImageView(thisLayout, "hero_attack_panel");

    --  UI中文字设置 ---
	upgradeClass_txt = _G.CTypeCast:findText(thisLayout, "upgradeClass_txt");
	autoSelect_txt = _G.CTypeCast:findText(thisLayout, "autoSelect_txt");
	tupo_txt = _G.CTypeCast:findText(thisLayout, "tupo_txt");
	sjcg_hp_txt = _G.CTypeCast:findText(thisLayout, "sjcg_hp_txt");
	sjcg_attack_txt = _G.CTypeCast:findText(thisLayout, "sjcg_attack_txt");
	sjcg_lvlimit_txt = _G.CTypeCast:findText(thisLayout, "sjcg_lvlimit_txt");
	onclick_tips_txt = _G.CTypeCast:findText(thisLayout, "onclick_tips_txt");
	
	upgradeClass_txt:setString(_G.TextManager():getText("shengjie_up"))
	autoSelect_txt:setString(_G.TextManager():getText("shengjie_select"))
	tupo_txt:setString(_G.TextManager():getText("shengjie_tupo"))
	sjcg_hp_txt:setString(_G.TextManager():getText("shengming"))
	sjcg_attack_txt:setString(_G.TextManager():getText("gongji"))
	sjcg_lvlimit_txt:setString(_G.TextManager():getText("strengthen_limit"))
	onclick_tips_txt:setString(_G.TextManager():getText("onclick_tips"))

--	local layer = _G.UIManager():getUIViewByName("Item_beibao_yingxiong"):getLayout():findChildByName("itemLayout");
	local layer = _G.UIManager():getUIViewByName("Item_shengjie_yingxiong"):getLayout():findChildByName("itemLayout");
	heroItemLayout = _G.CTypeCast:cast_Layout(layer);
	
	layer = _G.UIManager():getUIViewByName("Item_shengjie_suipian"):getLayout():findChildByName("itemLayout");
	pieceItemLayout = _G.CTypeCast:cast_Layout(layer);
	
	-- local heroText = _G.CTypeCast:findText(roleItemLayout, "name");
	-- if roleItemLayout:findChildByName("name_richText") == nil then  --beibao也有用这个item,防止重复创建richtext
		-- _G.RichText:create(heroText, true);  --创建英雄名字富文本 控件名为name_richText
	-- end
	cur_attribute_txt = _G.CTypeCast:findText(thisLayout, "cur_attribute_txt");
	next_attribute_txt = _G.CTypeCast:findText(thisLayout, "next_attribute_txt");
	attribute_hp_txt = _G.CTypeCast:findText(thisLayout, "attribute_hp_txt");
	attribute_attack_txt = _G.CTypeCast:findText(thisLayout, "attribute_attack_txt");
	progress_txt = _G.CTypeCast:findText(thisLayout, "progress_txt");
	cur_cost_txt = _G.CTypeCast:findText(thisLayout, "cur_cost_txt");
	select_item_txt = _G.CTypeCast:findText(thisLayout, "select_item_txt");
	select_max_txt = _G.CTypeCast:findText(thisLayout, "select_max_txt");
	limit_txt = _G.CTypeCast:findText(thisLayout, "limit_txt");


	cur_attribute_txt:setString(_G.TextManager():getText("cur_attribute"))
	next_attribute_txt:setString(_G.TextManager():getText("next_attribute"))
	attribute_hp_txt:setString(_G.TextManager():getText("shengming"))
	attribute_attack_txt:setString(_G.TextManager():getText("gongji"))
	progress_txt:setString(_G.TextManager():getText("progress"))
	cur_cost_txt:setString(_G.TextManager():getText("jldz_cost"))
	select_item_txt:setString(_G.TextManager():getText("select_item"))
	select_max_txt:setString(_G.TextManager():getText("select_max"))
	limit_txt:setString(_G.TextManager():getText("strengthen_limit"))

	roleItemLayout = heroItemLayout;
	
	rootNode = this:getLayout();
	action = this:getActionTimeline();
	
	materialPanel:setVisible(false);
	btn_item_tp:setAutoScale(false);
	
	Image_5 = _G.CTypeCast:findImageView(rootNode, "Image_5");
	Panel_1_0 = _G.CTypeCast:findLayout(rootNode, "Panel_1_0");
	rightLayoutTab[1] = Panel_1_0
	rightLayoutTab[2] = Image_5
	_G.IphoneXHandleRight(rightLayoutTab)
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)

	if _ue == _G.UE_SHOW then
		this:show();
		
		curHeroId = _arg0;
		initData();
		sjcg_panel:setVisible(false);
		
	elseif _ue == _G.UE_HIDE then
		closeUI();
		
	elseif _ue == _G.UE_UPDATE then
		if this:isShow() == false then 
			return;
		end
		_G.UIManager():FireEvent1s(_G.UE_UPDATE,"shengjieUpdate","zhujiemian_hero")
		if _arg0 == "resultFlag" then
			--重新再刷新
			local flag = _arg1;
			_G.print("==========flag:"..flag);
			if flag == 0 then	--失败
				_G.MsgBox():addConfirmAgain2("", _G.TextManager():getText("Tips_SJ_Error"), "", "");
			elseif flag == 1 then	--成功(吃经验成功)
				
			elseif flag == 2 then	--询问

			elseif flag == 3 then	--成功(升阶成功)
				showResult();
			end
		elseif _arg0 == "resultFlag2" then
			local flag = _arg1;
			_G.print("==========flag:"..flag);
			if flag == 0 then		--失败
				_G.MsgBox():addConfirmAgain2("", _G.TextManager():getText("Tips_SJ_Error2"), "", "");
			elseif flag == 1 then		--成功
				showResult();
			end
			
		elseif _arg0 == "resultGift" then
			local instanceId = _arg1;
			local num = _arg2;
		elseif _arg0 == "PinJieChange" then
			updateproperty();
			if materialType == "hero" then 
				updateRoleList();
			elseif materialType == "piece" then 
				updatePieceList();
			end
		elseif _arg0 == "strengthenExpChange" then
			updateproperty();
			if materialType == "hero" then 
				updateRoleList();
			elseif materialType == "piece" then 
				updatePieceList();
			end
			play_exp_effect();
		elseif _arg0 == "strengthenLimitChange" then
			
		elseif _arg0 == "sureUpgrade" then
			upgradeClass(true);
		elseif _arg0 == "increase_money" then  --从点金手加钱返回 
			--更新金钱显示
			local curMoney = _G.UserManager():getMoney();
			local cost = _G.tonumber(costMoney:getString());
			cost = cost or 0;  --如果cost为nil 则cost赋为0
			if curMoney < cost then
				costMoney:setColor(_G.Color3B.RED);
				costMoney_tp:setColor(_G.Color3B.RED);
			else
				costMoney:setColor(_G.Color3B.WHITE);
				costMoney_tp:setColor(_G.Color3B.WHITE);
			end
		end
	elseif _ue == _G.UE_RECEIVE_BROADCAST then
		
	end

end

function onLoadJson(_result, _jsonString)

end

function onClick(_sender)
	local name = _sender:getName();
	if name == "btn_back" then
		closeUI();
	elseif name == "btn_upgradeClass" then	
		upgradeClass();
	elseif name == "btn_tupo" then	
		upgradeClass();
	elseif name == "btn_tips" then
		_G.UIManager():FireEvent1s(_G.UE_SHOW, "hero_shengjie", "tanchu_zuiqiangwangzhe_guizeshuoming");
	elseif name == "sjcg_panel" then
		local flag = sjcg_panel:getUserString("onClickFlag")
		if flag == "false" then
			return
		end
		sjcg_panel:setVisible(false);
		updateproperty();
		--关掉结算界面后,检测是否有新技能解锁
		checkNewSkillUnLock();
	elseif name == "btn_autoSelect" then
		--一键选择
		if materialType == "hero" then 
			autoSelectHero();
		elseif materialType == "piece" then 
			autoSelectPiece();
		end
	elseif name == "btn_piece" then 
		changeToPieceType();
		updatePieceList();
		updateproperty();
	elseif name == "btn_hero" then
		if curHeroProp:getStrengthenLv() < _G.MAX_HERO_STRENGTHENLV_CRITICALPOINT then
			_G.MsgBox():addConfirmAgain2("", _G.TextManager():getText2("Tips_tupoOpen", _G.MAX_HERO_STRENGTHENLV_CRITICALPOINT), "", "");
			return;
		end
		changeToHeroType();
		updateRoleList();
		updateproperty();
	end
end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	--_sender 对应list , _touchSender 对应点中的控件 
	local name = _sender:getName();
	-- if name == "list" then
		-- local colStr = _touchSender:getUserString("MyIndex");
		-- selectItem(_curIndex, _G.tonumber(colStr));
	-- end
end

function switchLayout(_type)
	if _type == 0 then
		shengjie_Layout:setVisible(true);
	elseif _type == 1 then
		shengjie_Layout:setVisible(false);
	end
	tupo_Layout:setVisible(not shengjie_Layout:isVisible());
end

function changeToPieceType()
	if materialType == "piece" then 
		return;
	end
	
	materialType = "piece";
	roleItemLayout = pieceItemLayout; 
	btn_hero:setEnabled(true);
	btn_piece:setEnabled(false);
	hero_textImage:loadTexture(8532);--8030
	piece_textImage:loadTexture(8464);	
	switchLayout(0);
	
	_G.SuperTools():removeAllSpine(curRoleIcon_tp);
	_G.SuperTools():removeAllSpine(curRoleIcon);
	_G.SuperTools():displaySpine(curRoleIcon, curHeroBasicProp.animationId, "idle");
	btn_autoSelect:setVisible(true);
	left_Title:loadTexture(8022);
end

function changeToHeroType()
	if materialType == "hero" then 
		return;
	end
		
	materialType = "hero";
	roleItemLayout = heroItemLayout; 
	btn_hero:setEnabled(false);
	btn_piece:setEnabled(true);
	hero_textImage:loadTexture(8533);--8031
	piece_textImage:loadTexture(8463);
	switchLayout(1);
	
	_G.SuperTools():removeAllSpine(curRoleIcon);
	_G.SuperTools():removeAllSpine(curRoleIcon_tp);
	_G.SuperTools():displaySpine(curRoleIcon_tp, curHeroBasicProp.animationId, "idle");
	btn_autoSelect:setVisible(false);--英雄关掉自动选择
	left_Title:loadTexture(8529);
end

function initData()
	lastRow = 0;
	lastCol = 0;
	lastItem = nil;
	lastItemLayout_hero = nil;
	lastIndex_hero = -1;
	materialType = "";
	
	curHeroProp = _G.HeroManager():getHeroFromCallMap(curHeroId):getProperty();
	curHeroBasicProp = curHeroProp:getHeroData();
	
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
	
	local pageRet = JudgePage();
	if pageRet == 0 then
		changeToPieceType();
	elseif pageRet == 1 then
		changeToHeroType();
	end
	
	updateproperty();
	
	if materialType == "piece" then 
		updatePieceList();
	elseif materialType == "hero" then 
		updateRoleList();
	end
end

--刷新属性
function updateproperty()
	
	local curHeroFinalProp = _G.HeroManager():getHeroFromCallMap(curHeroId):getFightDataForView(true);
	local hpMax = curHeroFinalProp.hpMax;
	local phyAttack = curHeroFinalProp.phyAttack;
	local curStar = curHeroProp:getStar();
	local curRebirthLv = curHeroProp:getRebirthLv();
	local curStrengthenLv = curHeroProp:getStrengthenLv();
	local curStrengthenLimit = curHeroProp:getStrengthenLimit();
	local curStrengthenExp = curHeroProp:getStrengthenExp();
	local curMaxStrengthenLv = _G.MAX_HERO_STRENGTHENLV;	--curRebirthData.strengthenLimit;--说已经与转生没任何关系了
	
	tmpHp = _G.math.floor(hpMax);
	tmpAttack = _G.math.floor(phyAttack);
	tmpRebirthLv = curRebirthLv;
	tmpPinJie = curStrengthenLv;
	
	if materialType == "piece" then 
		if curStrengthenLv <= 0 then
			row1_1:setString(curRebirthLv.._G.TextManager():getText("z").." +0");
			result_StrengthenLvTemp = "+0";
		else
			row1_1:setString(curRebirthLv.._G.TextManager():getText("z").." +"..curStrengthenLv);
		end
		row2_1:setString(_G.math.floor(hpMax));
		row3_1:setString(_G.math.floor(phyAttack)); 
		row1_2:setString("0");
		row2_2:setString("0");
		row3_2:setString("0");
		costMoney:setString("0");
		
		if curStrengthenLv >= curMaxStrengthenLv then--达到最大等级	
			local expData = _G.StrengthenCostTable():getStrengthenCostData(curStar, curStrengthenLv);
			progressBar:setPercent(100);
			progressText:setString(expData.strengthenExp.." / "..expData.strengthenExp);
			curPercent = 1;
			previewProgressBar:setVisible(false);
		else
			local expData = _G.StrengthenCostTable():getStrengthenCostData(curStar, curStrengthenLv + 1);
			local nextExp = expData.strengthenExp;
			progressBar:setPercent(curStrengthenExp / nextExp * 100);
			--FCFF03   #A5FF17
			progressText:setString(curStrengthenExp.." / "..nextExp);
			--保存百分比用于进度条特效播放
			curPercent = curStrengthenExp / nextExp;
			previewProgressBar:setVisible(true);
			previewProgressBar:setPercent(curPercent);
		end
		
	elseif materialType == "hero" then 
		curSelectHeroId = "";
		result_StrengthenLvTemp = (tmpRebirthLv + 0).._G.TextManager():getText("z").." +"..tmpPinJie;
		
		btn_item_tp:setVisible(true);
		btn_item_entry_tp:setVisible(false);
		
		strengthenLvBg_tp:setVisible(false);
		
		curLimit_tp:setString(""..curStrengthenLimit);
		nextLimit_tp:setString(""..(curStrengthenLimit + 1));
		curStrengthen_tp:setString(""..curStrengthenLv);
		nextStrengthen_tp:setString(""..(curStrengthenLv + 1));
		
		result_StrengthenLimitTemp = curStrengthenLimit;
		
		if curStrengthenLv >= curMaxStrengthenLv then--达到最大等级	
			local expData = _G.StrengthenCostTable():getStrengthenCostData(curStar, curStrengthenLv);
			progressBar_tp:setPercent(100);
			progressText_tp:setString(expData.strengthenExp.." / "..expData.strengthenExp);
			curPercent = 1;
		else
			local expData = _G.StrengthenCostTable():getStrengthenCostData(curStar, curStrengthenLv + 1);
			local nextExp = expData.strengthenExp;
			progressBar_tp:setPercent(curStrengthenExp / nextExp * 100);
			--FCFF03   #A5FF17
			progressText_tp:setString(curStrengthenExp.." / "..nextExp);
			--保存百分比用于进度条特效播放
			curPercent = curStrengthenExp / nextExp;
		end
	
		progressExtraText_tp:setVisible(false);
		costMoney_tp:setString("0");
	end
	
	
	Sum_addExp = 0;
	Sum_coin = 0;
	updateNewProp(Sum_addExp, Sum_coin);
end

--刷新list
function updateRoleList(_defaultStatus)
	--	list:removeAllItems();
	list:removeAllChildren();

	lastRow = 0;
	lastCol = 0;
	lastItem = nil;
	lastItemLayout_hero = nil;
	
	curHeroTable = nil;
	curHeroTableStatus = {};
	local heroTableTemp = {};
	local count = 0;
	local size = _G.HeroManager():getHeroToCallSize();
	for i = 0, size - 1 do
		local data = _G.HeroManager():getHeroPropFromCallMap(i);
		local heroProp = data:getProperty();
		local id = heroProp:getInstanceId();
		if heroProp:getStar() == curHeroProp:getStar()
			and heroProp:getHeroId() == curHeroProp:getHeroId() then			--同星同英雄(只能吃相同英雄)
			if _G.TeamManager():isExistInTeam(id) == false and _G.TeamManager():isExistInFriends(id) == false and heroProp:getRebirthLv() == 0 and id ~= curHeroId then
				heroTableTemp[count] = data;
				curHeroTableStatus[count] = false;
				if _defaultStatus ~= nil then
					if _defaultStatus[count] == true then
						curHeroTableStatus[count] = true;
					end
				end
				count = count + 1;
			end
		end
	end
	
	_G.print("==== updateRoleList size = "..count);
	--先排序
	curHeroTable = autoHero_Sort(heroTableTemp);
	tableView = _G.CustomTableView:create(list, _G.math.ceil(count / 3), roleItemLayout, 3); 
	_G.print("======= end updateRoleList");
end

--角色排序
function autoHero_Sort(_heroList)
	if _heroList == nil then
		return _heroList;
	end
	if #_heroList <= 0 then return _heroList end	--只有一个就不用比较了
	for i = 0, (#_heroList - 1) do
		for k = i + 1, #_heroList do
			local heroProp = _heroList[i]:getProperty();
			local heroBasicProp = heroProp:getHeroData();
			local heroProp2 = _heroList[k]:getProperty();
			local heroBasicProp2 = heroProp2:getHeroData();
			--转生等级,星级,强化,lv,heroid
			local flag, preItem, nextItem = autoHero_Compare(_heroList[i], _heroList[k], heroProp:getRebirthLv(), heroProp2:getRebirthLv());
			if flag == false then	
				local flag, preItem, nextItem = autoHero_Compare(_heroList[i], _heroList[k], heroProp:getStar(), heroProp2:getStar());
				if flag == false then
					local flag, preItem, nextItem = autoHero_Compare(_heroList[i], _heroList[k], heroProp:getStrengthenLv(), heroProp2:getStrengthenLv());
					if flag == false then
						local flag, preItem, nextItem = autoHero_Compare(_heroList[i], _heroList[k], heroProp:getLevel(), heroProp2:getLevel());
						if flag == false then
							local flag, preItem, nextItem = autoHero_Compare(_heroList[i], _heroList[k], heroProp:getHeroId(), heroProp2:getHeroId());
							if flag == true then
								_heroList[i] = preItem;_heroList[k] = nextItem;
							end
						else
							_heroList[i] = preItem;_heroList[k] = nextItem;
						end	
					else
						_heroList[i] = preItem;_heroList[k] = nextItem;
					end		
				else
					_heroList[i] = preItem;_heroList[k] = nextItem;
				end
			else
				_heroList[i] = preItem;_heroList[k] = nextItem;
			end																		
		end
	end
	return _heroList;
end
function autoHero_Compare(preItem, nextItem, preArg, nextArg)
	if preArg > nextArg then
		return true, nextItem, preItem;
	elseif preArg < nextArg then
		return true, preItem, nextItem;
	end
	return false, preItem, nextItem;
end

--刷新碎片列表 refresh为false则不重置curPieceTabNum
function updatePieceList(refresh)
	list:removeAllChildren();

	lastRow = 0;
	lastCol = 0;
	lastItem = nil;
	
	curHeroTable = nil;
	if refresh ~= false then 
		curPieceTabNum = {};
	end
	local pieceTableTemp = {};
	local count = 0;
	local wantStar = nil;
	if curHeroProp ~= nil then wantStar = curHeroProp:getStar(); end
	_G.BagManager():calculateAllItem(_G.ITEM_TYPE_CONSUME);
	local size = _G.BagManager():getItemByTypeSize();
	for i = 0, size - 1 do 
		local data = _G.BagManager():getItemByIndex(i);
		local itemBase = data.baseData;
		local num = data.num;	
		local secCat = itemBase.category2;
		-- TRA LAI NGUYEN BAN: hien MOI The Tien Giai (moi sao). Ban va cu chi cho cung-sao
		-- lam nguoi choi ket o +19: the 7 sao exp qua lon, them 1 the la VUOT tran 20 ->
		-- client chan (updateNewProp tra -1 "da max") nen khong bao gio cham dung 20 de
		-- bam DOT PHA (btn_hero doi strengthenLv >= MAX_HERO_STRENGTHENLV_CRITICALPOINT).
		if secCat == 128 then
				pieceTableTemp[count] = data;
				if refresh ~= false then 
					curPieceTabNum[count] = 0;
				end
				count = count + 1;
		end
	end
	
	_G.print("==== updatePieceList size = "..count);
	--先排序
	--curHeroTable = autoPiece_Sort(pieceTableTemp);
	_G.table.sort(pieceTableTemp, autoPiece_comps); --材料选的都是星级相同的，可以注释掉这个排序
	curHeroTable = pieceTableTemp;
	tableView = _G.CustomTableView:create(list, _G.math.ceil(count / 3), roleItemLayout, 3); 
end

function autoPiece_comps( a, b )
	-- body
	return a.baseData.startLv > b.baseData.startLv;
end

function autoPiece_Sort(pieceList)
	if pieceList == nil then
		return pieceList;
	end
	
	for i = 0, (#pieceList - 1) do
		for k = i + 1, #pieceList do
			local itemBase1 = pieceList[i].baseData;
			local itemBase2 = pieceList[k].baseData;
			
			if itemBase1.startLv > itemBase2.startLv then 
				pieceList[i], pieceList[k] =  pieceList[k],  pieceList[i];
			end
		end
	end
	return pieceList;
end

function setTableViewCell(_layout, _row)
	for i=0, 2 do
		local index = _row * 3 + i;
		local item = _layout:getChildByName(""..i);
		item = _G.CTypeCast:cast_Layout(item);
		
		if index <= #curHeroTable then 		
			if materialType == "hero" then 
				heroDataParse(index, item);
			elseif materialType == "piece" then 
				pieceDataParse(index, item);
			end
		else
			item:setVisible(false);
		end
	end
end

-- function CustomTableViewCell_onTouch(_touchWidget, _row, _itemLayout)
	-- local col = _touchWidget:getUserString("MyIndex");
	-- _G.print("row: " .. _row);
	-- _G.print("col: " .. col);
	-- _G.print("_touchWidget: ".._touchWidget:getName());
	-- local index = _row * 3 + _G.tonumber(col);
	-- selectItem(_row, _G.tonumber(col), _itemLayout, _touchWidget);
-- end

function CustomTableViewCell_onTouch2(_touchWidget, _row, _itemLayout, _touchType)
	local col = _touchWidget:getUserString("MyIndex");
	local index = _row * 3 + _G.tonumber(col);
--	_G.print("----------->_touchWidget: ".._touchWidget:getName());
--	_G.print("----------CustomTableViewCell_onTouch2  piece  touchType " .._touchType);
	--touchType   0 begin  1 move  2 end  3 cancel
	if materialType == "hero" then
		if _touchType == 2 then 
			local startX = _touchWidget:getTouchBeganPosition().x;
			local startY = _touchWidget:getTouchBeganPosition().y;
			local endX = _touchWidget:getTouchEndPosition().x;
			local endY = _touchWidget:getTouchEndPosition().y;
			local ret = _G.math.sqrt(_G.math.pow(_G.math.abs(startX - endX), 2) + _G.math.pow(_G.math.abs(startY - endY), 2));
			if ret < _touchWidget:getSize().width / 4 then 
				selectItem(_row, _G.tonumber(col), _itemLayout, _touchWidget);
			end
		end
	elseif materialType == "piece" then 
	--	_G.print("----------CustomTableViewCell_onTouch2  piece  touchType " .._touchType);
		if _touchType == 2 then
			local startX = _touchWidget:getTouchBeganPosition().x;
			local startY = _touchWidget:getTouchBeganPosition().y;
			local endX = _touchWidget:getTouchEndPosition().x;
			local endY = _touchWidget:getTouchEndPosition().y;
			
			local ret = _G.math.sqrt(_G.math.pow(_G.math.abs(startX - endX), 2) + _G.math.pow(_G.math.abs(startY - endY), 2));
			if ret < _touchWidget:getSize().width / 4 then 
				lastRow = _row;
				lastCol = _G.tonumber(col);
				lastItem = _itemLayout;
				lastTouchWidget = _touchWidget;
				changePiece();
			end
	--[[		
			local guildId = _G.GuideSManager():getCurGuideID();--引导需求
			if _G.SuperTools():setDribble(_touchType, "changePiece", this) == true or guildId == 3 then
				changePiece();
			end
	--]]		
		end
	end
end

function changePiece()
--	if lastItem == nil then return end
	selectItem(lastRow, lastCol, lastItem, lastTouchWidget);
end

function heroDataParse(index, needItem)
	--_G.print("======index:"..index);
	--photo strengthenLv heroLv selected isInTeam
	local status = needItem:findChildByName("selected");
	local status2 = needItem:findChildByName("selectedKuang");
	
	status:setVisible(curHeroTableStatus[index]);
	status2:setVisible(curHeroTableStatus[index]);

	local icon = _G.CTypeCast:findImageView(needItem, "photo");
	local bg = _G.CTypeCast:findImageView(needItem, "background");
	local border = _G.CTypeCast:findImageView(needItem, "kuang");
	local strengthenLv = _G.CTypeCast:findTextBMFont(needItem, "strengthenLv");
	local strengthenLvBg = _G.CTypeCast:findImageView(needItem, "strengthenLvBg");
	
--	local heroLv = _G.CTypeCast:findTextBMFont(needItem, "heroLv");
--	local isInTeam = _G.CTypeCast:findImageView(needItem, "isInTeam");
--	local name = _G.CTypeCast:findRichText(needItem, "name_richText");			
	local name = _G.CTypeCast:findText(needItem, "name");	
--	isInTeam:setVisible(false);
	needItem:setVisible(true);
			
	local data = curHeroTable[index];
	local heroProp = data:getProperty();
	local heroBasicProp = heroProp:getHeroData();
	icon:loadTexture(""..heroBasicProp.photoId);
--	heroLv:setString("LV"..heroProp:getLevel());
	if heroProp:getStrengthenLv() > 0 then 
		strengthenLv:setString("+"..heroProp:getStrengthenLv());
		strengthenLvBg:setVisible(true);
	else
		strengthenLvBg:setVisible(false);
	end
	
	local nameStr = heroBasicProp.name;
	if heroProp:getRebirthLv() > 0 then 
--		nameStr = nameStr .. " #26FEF1"..heroProp:getRebirthLv() .. "转";
	end
	if heroProp:getStrengthenLv() > 0 then 
--		nameStr = nameStr .. " #26FEF1+" .. heroProp:getStrengthenLv();
	end
	
	local expValue = _G.expFormula_HeroUpgradeClass(heroProp:getStar(), heroProp:getStrengthenLv());
	--pp说经验值先打8折
	expValue = _G.tonumber(expValue) * 0.8;
	--折算成狗粮卡数量
	
	local dogFood = expValue / conversionValueList[heroProp:getStar()];
	dogFood = _G.math.floor(dogFood);
--	name:setString(_G.TextManager():getText("Exp").."+"..expValue);
	if dogFood > 0 then
		name:setString(_G.TextManager():getText("returnCard").."x"..dogFood);
	else
		name:setString("");
	end
	bg:loadTexture("".._G.itemBackgroundMap[heroProp:getStar()]);
	border:loadTexture("".._G.itemKuangMap[heroProp:getStar()]);
	
	local ballList = {};
	for i = 0, 6 do
		ballList[i] = _G.CTypeCast:findImageView(needItem, "ball"..(i + 1));
	end
	setBallNum(ballList, heroProp:getStar());
end

function pieceDataParse(index, needItem)
--	_G.print("======index:"..index);
	local data = curHeroTable[index];
	local itemBase = data.baseData;
	local starLv = itemBase.startLv;
	
	local status = needItem:findChildByName("selected");
	local selectedKuang = needItem:findChildByName("selectedKuang");
	local btn_cancel = needItem:findChildByName("btn_cancel");
	
	status:setVisible(data.num <= 1 and curPieceTabNum[index] > 0);
	selectedKuang:setVisible(curPieceTabNum[index] > 0);
	btn_cancel:setVisible(curPieceTabNum[index] > 0)
	
	local icon = _G.CTypeCast:findImageView(needItem, "photo");
	local bg = _G.CTypeCast:findImageView(needItem, "background");
	local border = _G.CTypeCast:findImageView(needItem, "kuang");
	local name = _G.CTypeCast:findText(needItem, "name");
	local panel_numInfo = _G.CTypeCast:findLayout(needItem, "panel_numInfo");
	local numInfo = _G.CTypeCast:findText(needItem, "numInfo");
	needItem:setVisible(true);
	
	--属于单个物品无需显示
	panel_numInfo:setVisible(data.num > 1);
	numInfo:setVisible(data.num > 1);
	btn_cancel:setVisible(data.num > 1);
	
	icon:loadTexture(itemBase.photoId);
	border:loadTexture(_G.getPinjieColor(starLv));
	bg:loadTexture(_G.getPinjieBackground(starLv));
	
	local expValue = 0;
	if data.baseData.category2 == 125 then
		local singleExpValue = _G.expFormula_HeroUpgradeClass(starLv, 0) / 50; -- 单个碎片的经验值 = 对应0阶英雄的经验值 / 合成碎片数
		expValue = singleExpValue * curPieceTabNum[index];
		if expValue == 0 then  --默认显示一个碎片的经验
			expValue = singleExpValue;
		end
	elseif data.baseData.category2 == 128 then
		expValue = _G.StarUpCostTable():getItemById(data.baseData.startLv).m_upgradeHeroStrengthExp;
	end
	name:setString(_G.TextManager():getText("Exp").."+"..expValue);
	numInfo:setString(curPieceTabNum[index].."/"..data.num);
end

--设置选中item
function selectItem(_row, _col, _itemLayout, _touchWidget)	
	local index = _row * 3 + _col;
	if curHeroTable == nil or index > #curHeroTable then
		return;
	end
	local name = _touchWidget:getName();
	_G.print("--------------name:"..name);
		
	if materialType == "hero" then 
		local data = curHeroTable[index];
		if data == nil then return end
		
		local heroProp = data:getProperty();
		local heroBasicProp = heroProp:getHeroData();
	
		--如果是转生英雄,则给予提示
		local rebirthLv = heroProp:getRebirthLv();
		if rebirthLv > 0 then
			_G.MsgBox():addConfirmAgain2("", _G.TextManager():getText("Tips_exceptRebirth"), "", "");
			return;
		end

		if lastItemLayout_hero ~= nil and lastIndex_hero ~= -1 then
			curHeroTableStatus[lastIndex_hero] = false;
			local selected =_G.CTypeCast:findImageView(lastItemLayout_hero, "selected");
			local selectedKuang = _G.CTypeCast:findImageView(lastItemLayout_hero, "selectedKuang");
			selected:setVisible(curHeroTableStatus[lastIndex_hero]);
			selectedKuang:setVisible(curHeroTableStatus[lastIndex_hero]);
		end
		
		if _itemLayout ~= nil then 
			curHeroTableStatus[index] = not curHeroTableStatus[index];
			local selected =_G.CTypeCast:findImageView(_itemLayout, "selected");
			local selectedKuang = _G.CTypeCast:findImageView(_itemLayout, "selectedKuang");
			selected:setVisible(curHeroTableStatus[index]);
			selectedKuang:setVisible(curHeroTableStatus[index]);
		end
		
		lastItemLayout_hero = _itemLayout;
		lastIndex_hero = index;
		
		--设置材料id
		curSelectHeroId = heroProp:getInstanceId();
		
		itemBg_tp:loadTexture("".._G.itemBackgroundMap[heroProp:getStar()]);
		itemIcon_tp:loadTexture(""..heroBasicProp.photoId);
		itemBorder_tp:loadTexture("".._G.itemKuangMap[heroProp:getStar()]);
		itemLv_tp:setString("LV"..heroProp:getLevel());
		
		local strengthenLv = heroProp:getStrengthenLv();
		if strengthenLv > 0 then
			strengthenLvBg_tp:setVisible(true);
			strengthenLv_tp:setString("+"..strengthenLv);
		else
			strengthenLvBg_tp:setVisible(false);
		end
		
		btn_item_tp:setVisible(false);
		btn_item_entry_tp:setVisible(true);
		
		--(新)按表的方式去搜索选中的英雄
		Sum_addExp = 0;
		Sum_coin = 0;
		for i = 0, _G.tonumber(#curHeroTable) do
			if curHeroTableStatus[i] == true then
				local addExp, coin = calculateNewProp(curHeroTable[i]:getInstanceId());
				Sum_addExp = Sum_addExp + addExp;
				Sum_coin = Sum_coin + coin;
			end
		end
		updateNewProp(Sum_addExp, Sum_coin);
		
	elseif materialType == "piece" then 
		local data = curHeroTable[index];
		local itemBase = data.baseData;
		local num = data.num;
		
		if _itemLayout ~= nil then 
			if  name == "btn_cancel" then  --碎片减一
				if curPieceTabNum[index] <= 0 then 
					return;
				end
				curPieceTabNum[index] = curPieceTabNum[index] - 1;
				pieceDataParse(index, _itemLayout);
			else
				--针对不叠加的物品特殊处理
				if num <= 1 then 
					if curPieceTabNum[index] > 0 then
						curPieceTabNum[index] = curPieceTabNum[index] - 1;
					else
						curPieceTabNum[index] = curPieceTabNum[index] + 1;
					end
				else
				--针对叠加的物品特殊处理
					if curPieceTabNum[index] >= num then  --达到上限，无视点击
						return;
					end
					curPieceTabNum[index] = curPieceTabNum[index] + 1;
				end
			end
			pieceDataParse(index, _itemLayout);
		end
		
		Sum_addExp = 0;
		Sum_coin = 0;
		for i = 0, _G.tonumber(#curHeroTable) do
			if curPieceTabNum[i] > 0 then
				local addExp, coin = calculatePieceProp(i);
				Sum_addExp = Sum_addExp + addExp;
				Sum_coin = Sum_coin + coin;
			end
		end
		local ret = updateNewProp(Sum_addExp, Sum_coin);
		if ret == -1 then
			--预览值超上限了,调多一次
			_G.print("=====over preview value!!!!!!");
			_G.MsgBox():addConfirmAgain2("", _G.TextManager():getText2("Tips_maxLevel3", curHeroProp:getStrengthenLimit()), "", "");
			if curPieceTabNum[index] > 0 then
				_G.print("=====true toChange false");
				
				--针对不叠加的物品特殊处理
				if num <= 1 then 
					selectItem(_row, _col, _itemLayout, _touchWidget);
				else
				--针对叠加的物品特殊处理
					local backName = _touchWidget:getName().."";
					_touchWidget:setName("btn_cancel");
					selectItem(_row, _col, _itemLayout, _touchWidget);
					_touchWidget:setName(backName);
				end
			end	
		end
	end
	
	lastRow = _row;
	lastCol = _col;
	lastItem = _itemLayout;
end

function calculateNewProp(_curSelectHeroId)
	local curStar = curHeroProp:getStar();
	local curStrengthenLv = curHeroProp:getStrengthenLv();
	local curRebirthLv = curHeroProp:getRebirthLv();
	local curStrengthenExp = curHeroProp:getStrengthenExp();
	local curRebirthData = _G.RebirthTable():getItemByLv(curRebirthLv);
	local curMaxStrengthenLv = _G.MAX_HERO_STRENGTHENLV;	--curRebirthData.strengthenLimit;--说已经与转生没任何关系了
	
	local data = _G.HeroManager():getHeroFromCallMap(_curSelectHeroId);
	local heroProp = data:getProperty();
	
	local rebirthLv = heroProp:getRebirthLv();
	local star = heroProp:getStar();
	local strengtrhenLv = heroProp:getStrengthenLv();
	
	local expValue = _G.expFormula_HeroUpgradeClass(star, strengtrhenLv);
	local costCoin = _G.StarUpCostTable():getItemById(star).m_heroUpClassCost;--得到材料对应的数据

	return expValue, costCoin;
end

function calculatePieceProp(index)
	local data = curHeroTable[index];
	local itemBase = data.baseData;
	local starLv = itemBase.startLv;
	
	local expValue = 0;
	local costCoin = 0;
	if data.baseData.category2 == 125 then
		local singleExpValue = _G.expFormula_HeroUpgradeClass(starLv, 0) / 50; -- 单个碎片的经验值 = 对应0阶英雄的经验值 / 合成碎片数
		local singleCostCoin = _G.StarUpCostTable():getItemById(starLv).m_heroUpClassCost / 50; --单个碎片的经验值 = 对应0阶英雄的金币 / 合成碎片数
		expValue = singleExpValue * curPieceTabNum[index];
		costCoin = singleCostCoin * curPieceTabNum[index];
	elseif data.baseData.category2 == 128 then
		local singleExpValue = _G.StarUpCostTable():getItemById(data.baseData.startLv).m_upgradeHeroStrengthExp;
		local singleCostCoin = _G.StarUpCostTable():getItemById(starLv).m_heroUpClassCost;
		expValue = singleExpValue * curPieceTabNum[index];
		costCoin = singleCostCoin * curPieceTabNum[index];
	end
	
	return expValue, costCoin;
end

--设置升阶后的预览属性
function updateNewProp(_expValue, _costCoin)
	_G.print("=====function updateNewProp(".._expValue..",".._costCoin..")");
	
	local curStar = curHeroProp:getStar();
	local curStrengthenLv = curHeroProp:getStrengthenLv();
	local curRebirthLv = curHeroProp:getRebirthLv();
	local curStrengthenExp = curHeroProp:getStrengthenExp();
	local curMaxStrengthenLv = _G.MAX_HERO_STRENGTHENLV;
	local curStrengthenLimit = curHeroProp:getStrengthenLimit();
	
	if curStrengthenLimit >= curMaxStrengthenLv then--达到最大上限
		nextLimit_tp:setString("MAX");
	end
	
	if _expValue <= 0 or _costCoin <= 0 then
		--无就显示下一级数据
		if curStrengthenLv >= curStrengthenLimit then--达到最大等级
			row1_2:setString("MAX");
			row2_2:setString("MAX");
			row3_2:setString("MAX");
			
			nextStrengthen_tp:setString("MAX");
		else
			ret = _G.HeroManager():previewUpgradeHeroClass(curHeroId, 1);
			local nextHp = _G.SuperTools():splitString(ret, "#", 0);
			local nextAttack = _G.SuperTools():splitString(ret, "#", 1);
			
			row1_2:setString(curRebirthLv.._G.TextManager():getText("z").." +"..(curStrengthenLv + 1));
			row2_2:setString(_G.math.floor(_G.tonumber(nextHp)));
			row3_2:setString(_G.math.floor(_G.tonumber(nextAttack)));
			
			nextStrengthen_tp:setString(""..(curStrengthenLv + 1));
		end
	
		costMoney:setString("0");
		costMoney:setColor(_G.Color3B.WHITE);
		costMoney_tp:setString("0");
		costMoney_tp:setColor(_G.Color3B.WHITE);
		progressExtraText:setVisible(false);
		progressExtraText_tp:setVisible(false);
		
		local expData_show = _G.StrengthenCostTable():getStrengthenCostData(curStar, curStrengthenLv + 1);
		local nextExp_show = expData_show.strengthenExp;
		previewProgressBar:setPercent(((curStrengthenExp + _expValue) / nextExp_show) * 100);
		return;
	end
	
	local curRebirthData = _G.RebirthTable():getItemByLv(curRebirthLv);
	if curStrengthenLv >= curStrengthenLimit then--达到最大等级
		row1_2:setString("MAX");
		row2_2:setString("MAX");
		row3_2:setString("MAX");
		
		nextStrengthen_tp:setString("MAX");
		return;
	end
	
	progressExtraText:setVisible(true);
	progressExtraText:setString("+".._expValue);
	
	progressExtraText_tp:setVisible(true);
	progressExtraText_tp:setString("+".._expValue);
	
	local expData_show = _G.StrengthenCostTable():getStrengthenCostData(curStar, curStrengthenLv + 1);
	local nextExp_show = expData_show.strengthenExp;
	previewProgressBar:setPercent(((curStrengthenExp + _expValue) / nextExp_show) * 100);
	
	--计算材料经验价值
	finalAddExp = _expValue + curStrengthenExp;	--加上当前已经有的
	local expData = _G.StrengthenCostTable():getItemByAddExp(curStar, curStrengthenLv, finalAddExp);--得到即将达到的目标数据(星级,阶级)
	local resultStar = expData.starLv;
	local resultStrengthenLv = expData.strengthenLv;
	--先判断是否预览超过上限了
	if resultStrengthenLv > curStrengthenLimit then
		_G.print("overide exp!!!!!!!");
		return -1;
	end
	
	finalChangeExp = expData.sum;
	
	--金币计算规则改动()
	local costCoin = _G.coinFormula_HeroUpgradeClass(_expValue);
	costCoin = costCoin + _costCoin;
	
	costMoney:setString(costCoin);
	costMoney_tp:setString(costCoin);
	local curMoney = _G.UserManager():getMoney();
	if curMoney < _G.tonumber(costCoin) then
		costMoney:setColor(_G.Color3B.RED);
		costMoney_tp:setColor(_G.Color3B.RED);
	else
		costMoney:setColor(_G.Color3B.WHITE);
		costMoney_tp:setColor(_G.Color3B.WHITE);
	end
	
	--计算即将达到的目标的属性
	local addClass = resultStrengthenLv - curStrengthenLv;
	finalStrengthenLv = resultStrengthenLv;
	_G.print("=======addClass:"..addClass);

	local finalRebirthLv = curRebirthLv;
	ret = _G.HeroManager():previewUpgradeHeroClass(curHeroId, addClass);

	local nextHp = _G.SuperTools():splitString(ret, "#", 0);
	local nextAttack = _G.SuperTools():splitString(ret, "#", 1);
	nextHp = _G.tonumber(nextHp);
	nextAttack = _G.tonumber(nextAttack);
	
	_G.print("============= resultStrengthenLv:"..resultStrengthenLv);
	row1_2:setString(finalRebirthLv.._G.TextManager():getText("z").." +"..resultStrengthenLv);
	strengthenLv2:setString(finalRebirthLv.._G.TextManager():getText("z").." +"..resultStrengthenLv);
	
	row2_2:setString(_G.math.floor(nextHp));
	local changeHp = nextHp - tmpHp;
	result_addHPTemp = "+".._G.math.floor(changeHp);
	
	row3_2:setString(_G.math.floor(nextAttack));
	local changeAttack = nextAttack - tmpAttack;
	
	result_addAttackTemp = "+".._G.math.floor(changeAttack);
	hp1:setString(_G.math.floor(tmpHp));
	attack1:setString(_G.math.floor(tmpAttack));
	result_StrengthenLvTemp = (tmpRebirthLv + 0).._G.TextManager():getText("z").." +"..tmpPinJie;
	
end

--播放增加经验的进度条特效
function play_exp_effect()
	_G.SuperTools():removeWidgetEffect(expEffect);

	local pos = progressBar:getPosition();
	local size = progressBar:getSize();
	--设置特效位置为进度条的末尾，进度条锚点设在最左边
	expEffect:setPositionXY(pos.x + curPercent * size.width , pos.y);
	_G.SuperTools():playUiEffectNode(40069, expEffect);
end

--设置龙珠数量
function setBallNum(_list, _num)
	for i = 0, #_list do
		if i < _num then
			_list[i]:loadTexture("5005");
		else
			_list[i]:loadTexture("5006");
		end
	end
end

--升阶
function upgradeClass(_flag)
	--判断是否选择了角色
	local isSelect = false;
	local Sum_SelectHeroId = "";
	
	if materialType == "hero" then
		if curHeroProp:getStrengthenLimit() >= _G.MAX_HERO_STRENGTHENLV then
			_G.MsgBox():addConfirmAgain2("", _G.TextManager():getText("Tips_maxLevel2"), "", "");
			return;
		end
		
		for i = 0, _G.tonumber(#curHeroTable) do
			if curHeroTableStatus[i] == true then
				isSelect = true;
				if Sum_SelectHeroId ~= "" then
					Sum_SelectHeroId = Sum_SelectHeroId.."#";
				end
				Sum_SelectHeroId = Sum_SelectHeroId..curHeroTable[i]:getProperty():getInstanceId();
			end
		end
	elseif materialType == "piece" then
		if curHeroProp:getStrengthenLv() >= curHeroProp:getStrengthenLimit() then
			if curHeroProp:getStrengthenLimit() >= _G.MAX_HERO_STRENGTHENLV then
				--什么鬼都满了
				_G.MsgBox():addConfirmAgain2("", _G.TextManager():getText("Tips_maxLevel2"), "", "");
			else
				_G.MsgBox():addConfirmAgain2("", _G.TextManager():getText("Tips_maxLevel"), "", "");
			end
			return;
		end
		
		local curPieceTabNumTemp = {};
		for i = 0, #curPieceTabNum do
			curPieceTabNumTemp[i] = curPieceTabNum[i];
--			_G.print("1----------------->>>>>  curPieceTabNumTemp["..i.."]"..curPieceTabNumTemp[i]);
		end
		
		--排重处理
		if _G.tonumber(#curHeroTable) > 0 then
			for i = 0, _G.tonumber(#curHeroTable) - 1 do
				for j = i + 1, _G.tonumber(#curHeroTable) do
					if curHeroTable[i].id == curHeroTable[j].id and curPieceTabNumTemp[j] > 0 then
						curPieceTabNumTemp[i] = curPieceTabNumTemp[i] + curPieceTabNumTemp[j];
						curPieceTabNumTemp[j] = 0;
					end
				end
			end
		end
		
		for i = 0, _G.tonumber(#curHeroTable) do
			if curPieceTabNumTemp[i] > 0 then
				isSelect = true;
				if _G.tonumber(curPieceTabNumTemp[i]) > 0 then
					if Sum_SelectHeroId ~= "" then
						Sum_SelectHeroId = Sum_SelectHeroId.."#";
					end
					Sum_SelectHeroId = Sum_SelectHeroId..curHeroTable[i].id.."_"..curPieceTabNumTemp[i];
				end
			end
		end
	end
	_G.print("========Sum_SelectHeroId:"..Sum_SelectHeroId)
	if isSelect == false then
		_G.MsgBox():addConfirmAgain2("", _G.TextManager():getText("Tips_SelectFirst"), "", "");
		return;
	end
	
	--判断金币是否足够(吃碎片才判断)
	if materialType == "piece" then
		local curMoney = _G.UserManager():getMoney();
		local cost = _G.tonumber(costMoney:getString());
		if curMoney < cost then
			--_G.MsgBox():addConfirmAgain2("", _G.TextManager():getText("Tips_CoinNotEnough"), "", "");
			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("Tips_CoinNotEnough"), "", "goldFinger:openUi", "tanchukuang");
			return;
		end
	end
	
	if _flag == nil and materialType == "piece" and checkFullLvWithExp() == false then
		_G.MsgBox():addConfirmAgain2("", _G.TextManager():getText2("Tips_overExp", curHeroProp:getStrengthenLimit()..""), "", "askShengJie");
		return;
	end
	
	lastStrengtrhenLv = curHeroProp:getStrengthenLv();
	local msg = "";
	if materialType == "piece" then 
		--hero:upgradeStrength4Item:要升阶的英雄ID:物品集合字符串（格式：碎片ID_数量#碎片ID_数量#碎片ID_数量#...）
		msg =  "hero:upgradeStrength4Item:"..curHeroId..":"..Sum_SelectHeroId;
	elseif materialType == "hero" then 
		--hero:upgradeStrength4Hero:要升阶的英雄ID:被吃的英雄ID
		local isDress , tips = _G.isDressAndTips(Sum_SelectHeroId, 3)
		if isDress then
			_G.UIManager():FireEvent3s(_G.UE_SHOW, tips, "", "", "tanchukuang");
			return
		end
		msg = "hero:upgradeStrength4Hero:"..curHeroId..":"..Sum_SelectHeroId;
	end
	_G.print("===========msg:"..msg);
	_G.sendC2SCmd(msg);
	copyValueToResultUI();
end

--一键选择英雄
function autoSelectHero()
	if curHeroTable[0] == nil then --没有英雄材料
		_G.MsgBox():addConfirmAgain2("", _G.TextManager():getText("Tips_noHero"), "", "");
		return;
	end
	
	Sum_addExp = 0;
	Sum_coin = 0;
	local curStar = curHeroProp:getStar();
	local curStrengthenLv = curHeroProp:getStrengthenLv();
	local curStrengthenExp = curHeroProp:getStrengthenExp();
	local curMoney = _G.UserManager():getMoney();
	local curMaxStrengthenLv = _G.MAX_HERO_STRENGTHENLV;	--curRebirthData.strengthenLimit;--说已经与转生没任何关系了
	
	if curStrengthenLv >= curMaxStrengthenLv then--达到最大等级 
		_G.MsgBox():addConfirmAgain2("", _G.TextManager():getText("Tips_maxLevel"), "", "");
		return;
	end
	
	for i = 0, #curHeroTableStatus do
		curHeroTableStatus[i] = false;
	end
	
	for i = 0, _G.tonumber(#curHeroTable) do
		local data = curHeroTable[i]:getProperty();
		if data:getStar() ~= curStar or data:getHeroId() ~= curHeroProp:getHeroId() then --只能选同星同英雄
			break;
		end
		
		local addExp, coin = calculateNewProp(curHeroTable[i]:getInstanceId());
		
		Sum_addExp = Sum_addExp + addExp;
		Sum_coin = Sum_coin + coin;
		curHeroTableStatus[i] = true;
		
		--判断是否经验超了
		local tempExp = Sum_addExp + curStrengthenExp;	--计算加上当前已经有的
		local expData = _G.StrengthenCostTable():getItemByAddExp(curStar, curStrengthenLv, tempExp);--得到即将达到的目标数据(星级,阶级)
		local resultStrengthenLv = expData.strengthenLv;
		
		if resultStrengthenLv >= _G.MAX_HERO_STRENGTHENLV then
			if tempExp > expData.sum then  --够满级了退出
				break;
			end
		end
		--判断是否金币足够  策划又说不需要判断金币了。。。。。。
		-- local extraCostCoin = _G.coinFormula_HeroUpgradeClass(tempExp);
		-- if curMoney < (Sum_coin + coin + extraCostCoin) then
			-- break;
		-- end
	end

	updateNewProp(Sum_addExp, Sum_coin);
	local tempStatus = curHeroTableStatus;
	updateRoleList(tempStatus);
end

--一键选择碎片
function autoSelectPiece()
	if curHeroTable[0] == nil then --没有英雄碎片
		_G.MsgBox():addConfirmAgain2("", _G.TextManager():getText("Tips_noPiece"), "", "");
		return;
	end

	Sum_addExp = 0;
	Sum_coin = 0;
	local curStar = curHeroProp:getStar();
	local curStrengthenLv = curHeroProp:getStrengthenLv();
	local curStrengthenExp = curHeroProp:getStrengthenExp();
	local curMaxStrengthenLv = curHeroProp:getStrengthenLimit();
	
	if curStrengthenLv >= curMaxStrengthenLv then--达到最大等级
		if curMaxStrengthenLv >= _G.MAX_HERO_STRENGTHENLV then
			--什么鬼都满了
			_G.MsgBox():addConfirmAgain2("", _G.TextManager():getText("Tips_maxLevel2"), "", "");
		else
			_G.MsgBox():addConfirmAgain2("", _G.TextManager():getText("Tips_maxLevel"), "", "");
		end
		return;
	end
		
	for i = 0, #curPieceTabNum do
		curPieceTabNum[i] = 0;
	end
	
	local lastMinValueIndex = -1;
	local lastMinValueExp = 0;
	local lastMinValuecoin = 0;
	--数量限制
	local countLimit = 0;
	for i = 0, _G.tonumber(#curHeroTable) do
		local data = curHeroTable[i].baseData;
--		if data.startLv > 5 then --只选择5星及以下的(去除)
		--	break;
--		end
		
		local addExp, addCoin = 0, 0; --记录该碎片增加的经验与经验
		for j = 0, curHeroTable[i].num do  --每次增加一个
			local itemNum = j;
			curPieceTabNum[i] = itemNum;
			addExp, addCoin = calculatePieceProp(i);
--			_G.print("------> addExp:"..addExp);
			--判断是否经验超了
			local tempExp = Sum_addExp + addExp + curStrengthenExp;	--计算加上当前已经有的
			local expData = _G.StrengthenCostTable():getItemByAddExp(curStar, curStrengthenLv, tempExp);--得到即将达到的目标数据(星级,阶级)
			local resultStrengthenLv = expData.strengthenLv;
--			_G.print("------> resultStrengthenLv:"..resultStrengthenLv.."  curMaxStrengthenLv:"..curMaxStrengthenLv);
--			_G.print("------> tempExp:"..tempExp.."  expData.sum:"..expData.sum);
			if resultStrengthenLv >= curMaxStrengthenLv then
				if tempExp > expData.sum then
					if itemNum > 0 then
						itemNum = itemNum - 1;
					end
					
					if (lastMinValueExp == 0 or lastMinValueExp > addExp) then
						lastMinValueExp = addExp;
						lastMinValuecoin = addCoin;
						lastMinValueIndex = i;
					end
					addExp = 0;
					addCoin = 0;
					curPieceTabNum[i] = itemNum;   --超出经验，到超出经验前
					break;
				end
			end
			--判断是否金币足够  策划又说不需要判断金币了。。。。。。
			-- local extraCostCoin = _G.coinFormula_HeroUpgradeClass(tempExp);
			-- if curMoney < (Sum_coin + addCoin + extraCostCoin) then
				-- break;
			-- end	
			if countLimit + curPieceTabNum[i] >= 20 then
				break;
			end
		end
--		_G.print("------> curPieceTabNum["..i.."]:"..curPieceTabNum[i].."  Sum_addExp:"..Sum_addExp);
		countLimit = countLimit + curPieceTabNum[i];
		
		Sum_addExp = Sum_addExp + addExp;
		Sum_coin = Sum_coin + addCoin;
	end

	--把最小满足升阶的卡片补上
	if lastMinValueIndex ~= -1 then
		--判断是否经验超了
		local tempExp = Sum_addExp + lastMinValueExp;	--计算加上当前已经有的
		local expData = _G.StrengthenCostTable():getItemByAddExp(curStar, curStrengthenLv, tempExp);--得到即将达到的目标数据(星级,阶级)
		local resultStrengthenLv = expData.strengthenLv;
		local flag = true;
		if resultStrengthenLv > curMaxStrengthenLv then
--			if tempExp > expData.sum then
				flag = false;
--			end
		end
		if flag == true then
			_G.print("------11> curPieceTabNum["..lastMinValueIndex.."]:"..curPieceTabNum[lastMinValueIndex].."  Sum_addExp:"..Sum_addExp);
			curPieceTabNum[lastMinValueIndex] = curPieceTabNum[lastMinValueIndex] + 1;
			Sum_addExp = Sum_addExp + lastMinValueExp;
			Sum_coin = Sum_coin + lastMinValuecoin;
			_G.print("------22> curPieceTabNum["..lastMinValueIndex.."]:"..curPieceTabNum[lastMinValueIndex].."  Sum_addExp:"..Sum_addExp);
		end
	end
	
	if Sum_addExp == 0 and Sum_coin == 0 then
		_G.MsgBox():addConfirmAgain2("", _G.TextManager():getText2("Tips_maxLevel3", curHeroProp:getStrengthenLimit()), "", "");
	else
		updateNewProp(Sum_addExp, Sum_coin);
		updatePieceList(false);
	end
	
end

--检测新技能解锁
function checkNewSkillUnLock()
	local curStrengthenLv = curHeroProp:getStrengthenLv();
	local size = curHeroProp:getSkillVecSize();
	for i = 0, size - 1 do
		local skillData = curHeroProp:getSkillInfo(i);
		local skill = _G.SkillTable():getItemById(skillData.mSkillId);
		if skill.learnColor > lastStrengtrhenLv and skill.learnColor <= curStrengthenLv then
			_G.UIManager():FireEvent1s(_G.UE_SHOW, skill.id, "jineng_jiesuo");
			break;
		end
	end
end

--检测是否升满级的会浪费许多经验
function checkFullLvWithExp()
	--只在升到20的时候才判断
	if finalStrengthenLv == curHeroProp:getStrengthenLimit() and finalAddExp > finalChangeExp then
		_G.print("========finalAddExp:"..finalAddExp.."     finalChangeExp:"..finalChangeExp);
		--会浪费
		return false;
	end
	return true;
end

--点击升阶按钮时赋值到结算界面
function copyValueToResultUI()
	result_StrengthenLv = result_StrengthenLvTemp.."";
	result_addHP = result_addHPTemp.."";
	result_addAttack = result_addAttackTemp.."";
	result_StrengthenLimit = result_StrengthenLimitTemp.."";
	
	if materialType == "piece" then 
		
	elseif materialType == "hero" then 
		result_addHP = "0";
		result_addAttack = "0";
	end
end

function showResult()
	sjcg_panel:setVisible(true);
	--_G.SuperTools():playUiEffectNode(40059, sjcg_panel);
	playEffect(40059, sjcg_panel, true);
	action:play("sjcg_panel", false);
	_G.print("=====showResult=====result_StrengthenLv:"..result_StrengthenLv);
	_G.print("=====showResult=====result_addHP:"..result_addHP);
	_G.print("=====showResult=====result_addAttack:"..result_addAttack);
	strengthenLv1:setString(result_StrengthenLv);
	hp2:setString(result_addHP);
	attack2:setString(result_addAttack);
	
	if materialType == "piece" then
		heroStrengthenLimit_Panel:setVisible(false);
		hero_hp_panel:setVisible(true);
		hero_attack_panel:setVisible(true);
		yx_title:loadTexture(8407);
	elseif materialType == "hero" then
		heroStrengthenLimit_Panel:setVisible(true);
		hero_hp_panel:setVisible(false);
		hero_attack_panel:setVisible(false);
		yx_title:loadTexture(8531);
		
		strengthenLv2:setString(strengthenLv1:getString());
		strengthenLimit1:setString(result_StrengthenLimit);
		strengthenLimit2:setString(""..(_G.tonumber(result_StrengthenLimit) + 1));
	end
	
	lockResultUI(sjcg_panel, 2.8)
	
	if materialType == "piece" then	--吃狗粮的页签
		--如果达到max值,但上限没有达到max值,就跳转过去英雄
		if curHeroProp:getStrengthenLv() >= curHeroProp:getStrengthenLimit() then
			onClick(btn_hero);
		end
	elseif materialType == "hero" then	--吃英雄的页签
		--跳转过去狗粮
		onClick(btn_piece);
	end
end

local temp_Id = 0;
local temp_Widget = 0;
function playEffect(_id, _widget, _isMySelf)
	if _isMySelf == nil then
		_G.SuperTools():playUiEffectNode(temp_Id, temp_Widget);
	else
		temp_Id = _id;
		temp_Widget = _widget;
		--定时器
		_G.MyTimer():registerAgent("playEffect", "playEffect", this:getName(), 1, 0.01);
	end
end

--锁住结算界面不让点击
local temp_Widget2 = 0;
function lockResultUI(_widget, _time)
	if _time ~= nil then
		--定时器
		temp_Widget2 = _widget
		temp_Widget2:setUserString("onClickFlag", "false")
		_G.MyTimer():registerAgent("lockResultUI", "lockResultUI", this:getName(), _time, 1);
	else
		temp_Widget2:setUserString("onClickFlag", "true")
	end
end

--进入界面判断进入哪个页签
function JudgePage()
	if curHeroProp:getStrengthenLv() < curHeroProp:getStrengthenLimit() then
		--未满
		return 0;
	else
		return 1;
	end
end

function closeUI()
	_G.SuperTools():removeAllSpine(curRoleIcon_tp);
	_G.SuperTools():removeAllSpine(curRoleIcon);
	
	local uiName = this:getUserString("SrcUIName", true);
	if uiName ~= "" then
		if uiName == "zhujiemian_pingce" then
			_G.UIManager():FireEvent(_G.UE_SHOW, uiName);
		else
			_G.UIManager():FireEvent1s(_G.UE_UPDATE, "updateCurHeroStrengthen", uiName);
		end	
	end
	
	this:close();
end
