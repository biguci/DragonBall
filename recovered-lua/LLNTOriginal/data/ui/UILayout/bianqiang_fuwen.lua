--符文槽
--widget
local mItemIcon = {};		--默认符文图id
local mItemKuang = {}; 	--默认符文框图
local mItemAdd = {};		--默认符文添加图   --资源都没有还想要多好看啊~
local mItemIconArry = {};	--符文图
local mItemAddArry = {}; 	--符文加号控件
local mItemKuangArry = {};	--符文按钮
local mItemLvText = {};
local mItemBtnArry = {};
local mItemTishengBtnAry = {};  --精华提升按钮

--local mItemLockArry = {};		--UI上没有
--data
local mItemLvArry = {};			--符文开放等级
local mItemPosArry = {};		--符文位置？
local mItemIdArry = {};			--符文id
local mClickItemIndex = -1;
local mItemInfoArry = {};


--队伍相关数据
local mHeroBtnArry = {};
local mHeroAddArry = {};	--英雄加号控件
local mHeroArry = {};
local mHeroIconArry = {};	--英雄头像
local mHeroKuangArry = {};	--英雄头像框
local mHeroLvArry = {};		--英雄等级
local mHeroSelectArry = {};	--英雄选中框
local mHeroBgArry = {};
local mHeroInfoArry = {};
local mHeroRedPointArry = {};


local mTeamIndex = -1;
local currHeroId = -1;

local shuxingItemLayout = nil;

local mRedPoint = {};  --一键红点
local mRed_flag_zjm = 0;

local rootNode
local fw_oneKeyRedPoint
local btn_member_entry
local specialPanel
local memberBg
local memberIcon
local memberBorder
local memberLv
local fw_list
local curHeroProp = nil
function init()
	rootNode = this:getLayout();
	--符文控件初始化
	mItemAddArry[1] = _G.CTypeCast:findImageView(rootNode, "fw_itemAdd1");    --符文位置上的加号
	mItemAddArry[2] = _G.CTypeCast:findImageView(rootNode, "fw_itemAdd2");
	mItemAddArry[3] = _G.CTypeCast:findImageView(rootNode, "fw_itemAdd3");
	mItemAddArry[4] = _G.CTypeCast:findImageView(rootNode, "fw_itemAdd4");
	mItemAddArry[5] = _G.CTypeCast:findImageView(rootNode, "fw_itemAdd5")
	mItemAddArry[6] = _G.CTypeCast:findImageView(rootNode, "fw_itemAdd6");
	mItemAddArry[7] = _G.CTypeCast:findImageView(rootNode, "fw_itemAdd7");
	mItemAddArry[8] = _G.CTypeCast:findImageView(rootNode, "fw_itemAdd8");
	mItemAddArry[9] = _G.CTypeCast:findImageView(rootNode, "fw_itemAdd9");
	mItemAddArry[10] = _G.CTypeCast:findImageView(rootNode, "fw_itemAdd10");
	mItemAddArry[11] = _G.CTypeCast:findImageView(rootNode, "fw_itemAdd11");
	mItemAddArry[12] = _G.CTypeCast:findImageView(rootNode, "fw_itemAdd12");
	mItemAddArry[13] = _G.CTypeCast:findImageView(rootNode, "fw_itemAdd13");
	mItemAddArry[14] = _G.CTypeCast:findImageView(rootNode, "fw_itemAdd14");
	mItemAddArry[15] = _G.CTypeCast:findImageView(rootNode, "fw_itemAdd15");

	mItemIconArry[1] = _G.CTypeCast:findImageView(rootNode, "fw_itemIcon1");   --符文位置上的符文图片
	mItemIconArry[2] = _G.CTypeCast:findImageView(rootNode, "fw_itemIcon2");
	mItemIconArry[3] = _G.CTypeCast:findImageView(rootNode, "fw_itemIcon3");
	mItemIconArry[4] = _G.CTypeCast:findImageView(rootNode, "fw_itemIcon4");
	mItemIconArry[5] = _G.CTypeCast:findImageView(rootNode, "fw_itemIcon5");
	mItemIconArry[6] = _G.CTypeCast:findImageView(rootNode, "fw_itemIcon6");
	mItemIconArry[7] = _G.CTypeCast:findImageView(rootNode, "fw_itemIcon7");
	mItemIconArry[8] = _G.CTypeCast:findImageView(rootNode, "fw_itemIcon8");
	mItemIconArry[9] = _G.CTypeCast:findImageView(rootNode, "fw_itemIcon9");
	mItemIconArry[10] = _G.CTypeCast:findImageView(rootNode, "fw_itemIcon10");
	mItemIconArry[11] = _G.CTypeCast:findImageView(rootNode, "fw_itemIcon11");
	mItemIconArry[12] = _G.CTypeCast:findImageView(rootNode, "fw_itemIcon12");
	mItemIconArry[13] = _G.CTypeCast:findImageView(rootNode, "fw_itemIcon13");
	mItemIconArry[14] = _G.CTypeCast:findImageView(rootNode, "fw_itemIcon14");
	mItemIconArry[15] = _G.CTypeCast:findImageView(rootNode, "fw_itemIcon15");
	
	mItemKuangArry[1] = _G.CTypeCast:findImageView(rootNode, "fw_itemKuang1")  --符文位置上的背景图
	mItemKuangArry[2] = _G.CTypeCast:findImageView(rootNode, "fw_itemKuang2")
	mItemKuangArry[3] = _G.CTypeCast:findImageView(rootNode, "fw_itemKuang3")
	mItemKuangArry[4] = _G.CTypeCast:findImageView(rootNode, "fw_itemKuang4")
	mItemKuangArry[5] = _G.CTypeCast:findImageView(rootNode, "fw_itemKuang5")
	mItemKuangArry[6] = _G.CTypeCast:findImageView(rootNode, "fw_itemKuang6")
	mItemKuangArry[7] = _G.CTypeCast:findImageView(rootNode, "fw_itemKuang7")
	mItemKuangArry[8] = _G.CTypeCast:findImageView(rootNode, "fw_itemKuang8")
	mItemKuangArry[9] = _G.CTypeCast:findImageView(rootNode, "fw_itemKuang9")
	mItemKuangArry[10] = _G.CTypeCast:findImageView(rootNode, "fw_itemKuang10")
	mItemKuangArry[11] = _G.CTypeCast:findImageView(rootNode, "fw_itemKuang11")
	mItemKuangArry[12] = _G.CTypeCast:findImageView(rootNode, "fw_itemKuang12")
	mItemKuangArry[13] = _G.CTypeCast:findImageView(rootNode, "fw_itemKuang13")
	mItemKuangArry[14] = _G.CTypeCast:findImageView(rootNode, "fw_itemKuang14")
	mItemKuangArry[15] = _G.CTypeCast:findImageView(rootNode, "fw_itemKuang15")

	mItemLvText[1] = _G.CTypeCast:findText(rootNode,"fw_openLv1");
	mItemLvText[2] = _G.CTypeCast:findText(rootNode,"fw_openLv2");
	mItemLvText[3] = _G.CTypeCast:findText(rootNode,"fw_openLv3");
	mItemLvText[4] = _G.CTypeCast:findText(rootNode,"fw_openLv4");
	mItemLvText[5] = _G.CTypeCast:findText(rootNode,"fw_openLv5");
	mItemLvText[6] = _G.CTypeCast:findText(rootNode,"fw_openLv6");
	mItemLvText[7] = _G.CTypeCast:findText(rootNode,"fw_openLv7");
	mItemLvText[8] = _G.CTypeCast:findText(rootNode,"fw_openLv8");
	mItemLvText[9] = _G.CTypeCast:findText(rootNode,"fw_openLv9");
	mItemLvText[10] = _G.CTypeCast:findText(rootNode,"fw_openLv10");
	mItemLvText[11] = _G.CTypeCast:findText(rootNode,"fw_openLv11");
	mItemLvText[12] = _G.CTypeCast:findText(rootNode,"fw_openLv12");
	mItemLvText[13] = _G.CTypeCast:findText(rootNode,"fw_openLv13");
	mItemLvText[14] = _G.CTypeCast:findText(rootNode,"fw_openLv14");
	mItemLvText[15] = _G.CTypeCast:findText(rootNode,"fw_openLv15");

	mItemBtnArry[1] = _G.CTypeCast:findButton(rootNode,"fw_itemBtn1");
	mItemBtnArry[2] = _G.CTypeCast:findButton(rootNode,"fw_itemBtn2");
	mItemBtnArry[3] = _G.CTypeCast:findButton(rootNode,"fw_itemBtn3");
	mItemBtnArry[4] = _G.CTypeCast:findButton(rootNode,"fw_itemBtn4");
	mItemBtnArry[5] = _G.CTypeCast:findButton(rootNode,"fw_itemBtn5");
	mItemBtnArry[6] = _G.CTypeCast:findButton(rootNode,"fw_itemBtn6");
	mItemBtnArry[7] = _G.CTypeCast:findButton(rootNode,"fw_itemBtn7");
	mItemBtnArry[8] = _G.CTypeCast:findButton(rootNode,"fw_itemBtn8");
	mItemBtnArry[9] = _G.CTypeCast:findButton(rootNode,"fw_itemBtn9");
	mItemBtnArry[10] = _G.CTypeCast:findButton(rootNode,"fw_itemBtn10");
	mItemBtnArry[11] = _G.CTypeCast:findButton(rootNode,"fw_itemBtn11");
	mItemBtnArry[12] = _G.CTypeCast:findButton(rootNode,"fw_itemBtn12");
	mItemBtnArry[13] = _G.CTypeCast:findButton(rootNode,"fw_itemBtn13");
	mItemBtnArry[14] = _G.CTypeCast:findButton(rootNode,"fw_itemBtn14");
	mItemBtnArry[15] = _G.CTypeCast:findButton(rootNode,"fw_itemBtn15");

	mItemKuang[1] = 5151;
	mItemKuang[2] = 5159;
	mItemKuang[3] = 5167;
	mItemKuang[4] = 5175;

	-- mItemIcon[1] = 5183;
	-- mItemIcon[2] = 5187;
	-- mItemIcon[3] = 5183;
	-- mItemIcon[4] = 5193;

	mItemAdd[1] = 5197;
	mItemAdd[2] = 5198;
	mItemAdd[3] = 5199;
	mItemAdd[4] = 5200;


	--队伍控件初始化
	mHeroIconArry[0] = _G.CTypeCast:findImageView(rootNode, "fw_heroIcon1");  --英雄位置上的头像图
	mHeroIconArry[1] = _G.CTypeCast:findImageView(rootNode, "fw_heroIcon2");
	mHeroIconArry[2] = _G.CTypeCast:findImageView(rootNode, "fw_heroIcon3");
	mHeroIconArry[3] = _G.CTypeCast:findImageView(rootNode, "fw_heroIcon4");
	mHeroIconArry[4] = _G.CTypeCast:findImageView(rootNode, "fw_heroIcon5");

	mHeroKuangArry[0] = _G.CTypeCast:findImageView(rootNode, "fw_heroKuang1"); --英雄位置上的头像框
	mHeroKuangArry[1] = _G.CTypeCast:findImageView(rootNode, "fw_heroKuang2");
	mHeroKuangArry[2] = _G.CTypeCast:findImageView(rootNode, "fw_heroKuang3");
	mHeroKuangArry[3] = _G.CTypeCast:findImageView(rootNode, "fw_heroKuang4");
	mHeroKuangArry[4] = _G.CTypeCast:findImageView(rootNode, "fw_heroKuang5");

	mHeroAddArry[0] = _G.CTypeCast:findImageView(rootNode, "fw_heroAdd1");
	mHeroAddArry[1] = _G.CTypeCast:findImageView(rootNode, "fw_heroAdd2");
	mHeroAddArry[2] = _G.CTypeCast:findImageView(rootNode, "fw_heroAdd3");
	mHeroAddArry[3] = _G.CTypeCast:findImageView(rootNode, "fw_heroAdd4");
	mHeroAddArry[4] = _G.CTypeCast:findImageView(rootNode, "fw_heroAdd5");

	mHeroLvArry[0] = _G.CTypeCast:findTextBMFont(rootNode,"fw_heroLv1");
	mHeroLvArry[1] = _G.CTypeCast:findTextBMFont(rootNode,"fw_heroLv2");
	mHeroLvArry[2] = _G.CTypeCast:findTextBMFont(rootNode,"fw_heroLv3");
	mHeroLvArry[3] = _G.CTypeCast:findTextBMFont(rootNode,"fw_heroLv4");
	mHeroLvArry[4] = _G.CTypeCast:findTextBMFont(rootNode,"fw_heroLv5");

	mHeroSelectArry[0] = _G.CTypeCast:findImageView(rootNode, "fw_heroSelect1");
	mHeroSelectArry[1] = _G.CTypeCast:findImageView(rootNode, "fw_heroSelect2");
	mHeroSelectArry[2] = _G.CTypeCast:findImageView(rootNode, "fw_heroSelect3");
	mHeroSelectArry[3] = _G.CTypeCast:findImageView(rootNode, "fw_heroSelect4");
	mHeroSelectArry[4] = _G.CTypeCast:findImageView(rootNode, "fw_heroSelect5");

	mHeroBtnArry[0] = _G.CTypeCast:findButton(rootNode,"fw_heroBtn1");
	mHeroBtnArry[1] = _G.CTypeCast:findButton(rootNode,"fw_heroBtn2");
	mHeroBtnArry[2] = _G.CTypeCast:findButton(rootNode,"fw_heroBtn3");
	mHeroBtnArry[3] = _G.CTypeCast:findButton(rootNode,"fw_heroBtn4");
	mHeroBtnArry[4] = _G.CTypeCast:findButton(rootNode,"fw_heroBtn5");

	mHeroArry[0] = _G.CTypeCast:findLayout(rootNode, "fw_hero1");
	mHeroArry[1] = _G.CTypeCast:findLayout(rootNode, "fw_hero2");
	mHeroArry[2] = _G.CTypeCast:findLayout(rootNode, "fw_hero3");
	mHeroArry[3] = _G.CTypeCast:findLayout(rootNode, "fw_hero4");
	mHeroArry[4] = _G.CTypeCast:findLayout(rootNode, "fw_hero5");

	mHeroRedPointArry[1] = _G.CTypeCast:findImageView(rootNode,"fw_redPoint_1");
	mHeroRedPointArry[2] = _G.CTypeCast:findImageView(rootNode,"fw_redPoint_2");
	mHeroRedPointArry[3] = _G.CTypeCast:findImageView(rootNode,"fw_redPoint_3");
	mHeroRedPointArry[4] = _G.CTypeCast:findImageView(rootNode,"fw_redPoint_4");
	mHeroRedPointArry[5] = _G.CTypeCast:findImageView(rootNode,"fw_redPoint_5");

	mHeroBgArry[0] = _G.CTypeCast:findImageView(rootNode,"fw_heroBg1");
	mHeroBgArry[1] = _G.CTypeCast:findImageView(rootNode,"fw_heroBg2");
	mHeroBgArry[2] = _G.CTypeCast:findImageView(rootNode,"fw_heroBg3");
	mHeroBgArry[3] = _G.CTypeCast:findImageView(rootNode,"fw_heroBg4");
	mHeroBgArry[4] = _G.CTypeCast:findImageView(rootNode,"fw_heroBg5");
	
	fw_oneKeyRedPoint = _G.CTypeCast:findImageView(rootNode, "fw_oneKeyRedPoint");
	btn_member_entry = _G.CTypeCast:findButton(rootNode, "btn_member_entry");
	specialPanel = _G.CTypeCast:findLayout(rootNode, "specialPanel");
	memberBg = _G.CTypeCast:findImageView(rootNode, "memberBg");
	memberIcon = _G.CTypeCast:findImageView(rootNode, "memberIcon");
	memberBorder = _G.CTypeCast:findImageView(rootNode, "memberBorder");
	memberLv = _G.CTypeCast:findTextBMFont(rootNode, "memberLv");
	fw_list = _G.CTypeCast:findListView(rootNode, "fw_list");
	fuwen_txt1 = _G.CTypeCast:findText(rootNode, "fuwen_txt1");
	fuwen_txt2 = _G.CTypeCast:findText(rootNode, "fuwen_txt2");

	mItemTishengBtnAry[0] = _G.CTypeCast:findImageView(rootNode, "fw_tisheng0");
	mItemTishengBtnAry[1] = _G.CTypeCast:findImageView(rootNode, "fw_tisheng1");
	mItemTishengBtnAry[2] = _G.CTypeCast:findImageView(rootNode, "fw_tisheng2");

	local layer = _G.UIManager():getUIViewByName("Item_fuwen_shuxing"):getLayout():findChildByName("itemLayout");
	shuxingItemLayout = _G.CTypeCast:cast_Layout(layer);

	fuwen_txt1:setString(_G.TextManager():getText("fuwen_zhuanbei"))
	fuwen_txt2:setString(_G.TextManager():getText("fuwen_huode"))

	btn_member_entry:setVisible(false);
	
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)
	if(_ue == _G.UE_SHOW) then
		if _arg0 == "single_hero" then
			currHeroId = _arg1
		else
			local heroId = _G.TeamManager():getHeroIdByIndex(0);
			_G.TeamManager():setCurSelectHero(heroId);
			currHeroId = heroId
		end 
		
		local controlHero = _G.HeroManager():getHeroFromCallMap(currHeroId);
		curHeroProp = controlHero:getProperty();
		
		fuwen_teamHead_init();
		fuwen_team_openUI();	
		this:show();
		fuwen_team_redPoint();
		_G.print("show fuwen");

		local uiview = _G.UIManager():getUIViewByName("zhujiemian_xingqiushouwei");
		if(uiview:isShow()) then
			uiview:hide();
		end
	elseif(_ue == _G.UE_UPDATE) then
		_G.print("update fuwen")
		if _arg0 == "changeTeamMember" then
			local heroId = _G.TeamManager():getHeroIdByIndex(_arg1);
			_G.TeamManager():setCurSelectHero(heroId);
			fuwen_team_redPoint();
			fuwen_teamHead_init();
			fuwen_team_openUI();	
			return;
		end
		
		local heroIndex = _arg0;
		local heroId = _G.TeamManager():getHeroIdByIndex(heroIndex);
		if(heroId ~= "") then
			_G.TeamManager():setCurSelectHero(heroId);
		end
		fuwen_team_redPoint();
		fuwen_teamHead_init();
		fuwen_team_openUI();
	elseif(_ue == _G.UE_BEIBAO_EQUIP_REFINE_SELECT_RUNE) then
		local bagId = _G.tostring(_arg0);
		local flag = _G.tonumber(_arg1);
		_G.print("flag:" .. flag);
		fuwen_replaceRune(bagId, flag);
		fuwen_team_redPoint();
	elseif(_ue == _G.UE_RUNE_UPDATE) then
		local flag = _G.tonumber(_arg0);
		if flag == 1 then
			_G.print("scCmdClientOperate");
			--mLastFP = 0;
			--teamMgr:setPartnerAddProportion();
			fuwen_team_redPoint();
			fuwen_teamHead_init();
			fuwen_team_openUI();
		elseif flag ==0 then
		--	this:showLog("操作符文失败！");
		end
	elseif(_ue == _G.UE_REAPOINT_UPDATE) then
		--计算redFlag
		if (this:isShow() == false) then 
			local isRedPoint = fuwen_team_redPoint();
			if(isRedPoint == true) then
				_G.UIManager():FireEvent2f(_G.UE_REAPOINT_UPDATE, 21, 1, "main"); 
			else
				_G.UIManager():FireEvent2f(_G.UE_REAPOINT_UPDATE, 21, 0, "main");
			end
		end
	elseif(_ue == _G.UE_HIDE) then
		this:hide();
	end
end 

function fuwen_replaceRune(_bagId, _flag)
	local msg = "";
	if(_flag == 1) then  --装上符文
		_G.print("teamIndex:" .. mTeamIndex .. " itemId:" .. mItemIdArry[mClickItemIndex]);
		msg = "item:attachRune:"..currHeroId..":".._bagId..":".. mItemIdArry[mClickItemIndex];
		
		local itemSt = _G.BagManager():getItemByBagId(_bagId);--获取背包列表中的物品信息		
		local itemBase = itemSt.baseData;--获取物品基础属性			
		local secCat = itemBase.category2;
		if secCat == 204 then --是精华
			local photoId = itemBase.photoId;
			
		 	local rune = curHeroProp:getRuneStr(); --退出游戏会调用TeamManager()->clearRune();
			_G.print(" rune =  ".. rune);
			local runeData = _G.split(rune,";");
			for k,v in _G.pairs(runeData) do
				if k > 15 then
					break;
				end
				
				local tab = _G.split(v,"_");						
				if tab[1] ~= nil then						
					if _G.tostring(tab[1]) ~= "0"  then
						local bagId = _G.tostring(tab[1]);
						local itemSt = _G.BagManager():getItemByBagId(bagId);--获取背包列表中的物品信息		
						local itemBase = itemSt.baseData;--获取物品基础属性
						local photoId2 = itemBase.photoId;
						local secCat2 = itemBase.category2;
						if secCat2 == 204 and photoId2 == photoId then
							local content = _G.TextManager():getText("sameType");
							--toastMgr:addConfirmAgain2("aaa", content, "", msg, 1);	--二次确认框
							_G.UIManager():FireEvent3s(_G.UE_SHOW, content, "", msg, "tanchukuang");
							return;
						end
					end
				end
			end				
		end		
	elseif(_flag == 2) then 	--卸下符文
		_G.print("unload rune");
		msg = "item:unAttachRune:"..currHeroId..":".. mItemIdArry[mClickItemIndex];
	end
	if msg ~= "" then
		_G.print("符文 msg = " .. msg);
		_G.print("replace rune in rune jiemian");
		_G.CPacketManager:sendC2SCmd(msg);
	end

end

function onClick(_sender)
	local name = _sender:getName();
	_G.print("name:" .. name);
--[[	
	for i=0, #mHeroArry do
		if(name == mHeroArry[i]:getName()) then
			fuwen_heroBtn_onClick(i);
			return;
		end
	end
--]]
	for j=1, #mItemBtnArry do 
		if(name == mItemBtnArry[j]:getName()) then
			fuwen_itemBtn_onClick(j);
			return;
		end
	end

	for i=0,2 do
		if(name == mItemTishengBtnAry[i]:getName()) then
			fuwen_itemBtn_onClick(i+13);
			local id = _sender:getUserString("bagId");
			-- local index = 4;
			-- _G.UIManager():FireEvent1f3s(_G.UE_SHOW, _G.OPEN_BAG_TYPE.RUNE_OPEN, "", id, index, "beibao");
			_G.UIManager():FireEvent1s(_G.UE_SHOW, id, "tanchu_fuwen_zengjiajingyan");
			return;
		end
	end

	for k=0, #mHeroBtnArry do 
		if(name == mHeroBtnArry[k]:getName()) then
			fuwen_heroAdd_onClick(k);
			_G.print("#mHeroBtnArry:" .. #mHeroBtnArry);
			return;
		end
	end

	if(name == "fw_yijianzhuangbei") then
		_G.print("one key");
		fuwen_ok_onClicked(_sender);
	elseif(name == "fw_back") then 
		_G.print("hide");

		local isRedPoint = fuwen_team_redPoint();
		if(isRedPoint == true) then
			_G.UIManager():FireEvent2f(_G.UE_REAPOINT_UPDATE, 21, 1, "main"); 
		else
			_G.UIManager():FireEvent2f(_G.UE_REAPOINT_UPDATE, 21, 0, "main");
		end

		local srcUIName = this:getUserString("SrcUIName", true);
		_G.print("srcUIName:" .. srcUIName);
		if(srcUIName ~= "") then
			_G.UIManager():FireEvent(_G.UE_SHOW, srcUIName); 
		else
			_G.UIManager():FireEvent(_G.UE_SHOW, "main"); 
		end

		fw_list:removeAllItems();
		this:close();
	elseif(name == "fw_huode") then
		local content;
		local lv = _G.UserManager():getLevel();
		if(lv < _G.SYS_OPENLV_MINE) then
			content = _G.TextManager():getText("lvLimit");
			_G.UIManager():FireEvent3s(_G.UE_SHOW, content, "", "", "tanchukuang");
			return;
		end

		content = _G.TextManager():getText("guardTips");
		local cmd_ok = "xingqiushouwei:openUi";
		_G.UIManager():FireEvent3s(_G.UE_SHOW, content, "", cmd_ok, "tanchukuang");
	end
end

function exit()

end

function onTouch(_sender, _type)
	local name = _sender:getName();
--	_G.print("=============name:"..name);
	--0 begin  1 move  2 end  3 cancel
	local ret = manegerMoveBtn(_sender, _type, 0,0,0,0);
	if ret == 1 then
		local name = _sender:getName();
		for i=0, #mHeroArry do
			if(name == mHeroArry[i]:getName()) then
				fuwen_heroBtn_onClick(i);
				return;
			end
		end
	end
end

--队伍ui初始化
function fuwen_teamHead_init()
	local teamLv = _G.UserManager():getLevel();
	local teamSize = _G.TeamManager():getMemberNum();
	_G.print("teamLv:" .. teamLv .. " teamSize:" .. teamSize);
	
	for i=0,#mHeroBtnArry do
		local heroId = _G.TeamManager():getHeroIdByIndex(i)
		local unlockLv = _G.TeamSeatUnlockLvMap[i];
		if heroId ~= "" and teamLv >= unlockLv then  			--队伍英雄存在，且队伍等级大于解锁等级
			local controlHero = _G.HeroManager():getHeroFromCallMap(heroId);
			local heroSt = controlHero:getProperty();
  			local heroData = heroSt:getHeroData();
			local photoId =  heroData.photoId; 
			--local subSpineId = heroSt:getUseSubSpineId();
			--local photoId = heroData:getPhotoId(subSpineId);

   			local starLv = heroSt:getStar();			--星阶
			local rebirthLv = heroSt:getRebirthLv();	--转生等级

			local kuangIcon = _G.getPinjieColor(starLv);	
			local lv = heroSt:getLevel();

			local bgId = _G.getPinjieBackground(starLv);

			mHeroArry[i]:setVisible(true);  --fw_hero是icon、lv、kuang的父节点
			mHeroIconArry[i]:loadTexture(photoId);
			mHeroIconArry[i]:setVisible(true);

			mHeroLvArry[i]:setString("LV" .. lv);
			mHeroLvArry[i]:setVisible(true);
		
			mHeroKuangArry[i]:loadTexture(kuangIcon);
			mHeroKuangArry[i]:setVisible(true);

			_G.print("bgid:" .. bgId);
			mHeroBgArry[i]:loadTexture("" .. bgId);
			mHeroBgArry[i]:setVisible(true);

			mHeroBtnArry[i]:setVisible(false);  --fw_button是add的父节点
			
			mHeroInfoArry[i] = {};				
			mHeroInfoArry[i].HeroId = heroId;
			mHeroInfoArry[i].TeamIndex = i;
		else
			if teamLv < unlockLv then
				local content = "curLv is not enough!";
				--mHeroBtnArry[i]:setColor(_G.Color3B.GRAY);
				--mHeroBtnArry[i]:setEnabled(false);
				mHeroAddArry[i]:loadTexture(5072);
			else
				--mHeroBtnArry[i]:setColor(_G.Color3B.WHITE);
				--mHeroBtnArry[i]:setEnabled(true);
				mHeroAddArry[i]:loadTexture(5073);
			end

			mHeroBtnArry[i]:setVisible(true);
			mHeroArry[i]:setVisible(false);

			mHeroInfoArry[i] = {};				
			mHeroInfoArry[i].HeroId = "";
			mHeroInfoArry[i].TeamIndex = i;			
		end
	end	
end

--符文初始化
function fuwen_team_openUI()
	mTeamIndex = -1;
	currHeroId = "";

	local lastSelectedHeroId = _G.TeamManager():getCurSelectHero()  --获得当前选中的英雄
	_G.print("curSelectHero" .. lastSelectedHeroId);

	for i=0,#mHeroBtnArry do
		local heroId = mHeroInfoArry[i].HeroId;
		if heroId ~= "" then
			if lastSelectedHeroId ~= "" then
				if heroId == lastSelectedHeroId then
					fuwen_heroBtn_onClick(i);  --当前选中不为空，遍历所有槽位（5个）,找到当前选中所在的index
					break
				end
			else
				fuwen_heroBtn_onClick(i) --当前选中为空，设置循环中第一个不为空的英雄为选中
				break
			end
		end
	end	
end

--点击上阵英雄
function fuwen_heroBtn_onClick(_index)
	local heroId = mHeroInfoArry[_index].HeroId;
	local teamIndex = mHeroInfoArry[_index].TeamIndex;
	local teamLv = _G.UserManager():getLevel();

	--当前选中英雄 如果已经选过
	_G.print("curheroId" .. currHeroId);
	if currHeroId == heroId then
		_G.print("curheroId doesn't change");
		fuwen_jiemian_update();	
		return
	end

	currHeroId = _G.tostring(heroId);
	mTeamIndex = _G.tonumber(teamIndex);
	_G.TeamManager():setCurSelectHero(currHeroId);
	local controlHero = _G.HeroManager():getHeroFromCallMap(currHeroId)
	curHeroProp = controlHero:getProperty()

	for i=0,#mHeroBtnArry do
		mHeroSelectArry[i]:setVisible(false);
	end
	mHeroSelectArry[mTeamIndex]:setVisible(true);
	
	fuwen_jiemian_update();
end

--点击添加上阵英雄
function fuwen_heroAdd_onClick(_index)
	_G.print("fuck click" .. _index);
	local heroId = mHeroInfoArry[_index].HeroId;
	local teamIndex = mHeroInfoArry[_index].TeamIndex;
	local teamLv = _G.UserManager():getLevel();

	_G.print("heroId" .. heroId);
	if heroId == "" then  
		-- 解锁等级判断
		teamIndex = _G.tonumber(teamIndex);
		local unlockLv = _G.TeamSeatUnlockLvMap[teamIndex];

		if teamLv < unlockLv then     --等级不够弹出提示
			_G.print("wei jie suo");
			local content = _G.TextManager():getText2("lockLv",unlockLv)
			_G.UIManager():FireEvent3s(_G.UE_SHOW, content, "", "", "tanchukuang");
			return
		else
			local heroCallSize = _G.HeroManager():getHeroToCallSize();  --?
			local teamSize = _G.TeamManager():getMemberNum();
			local index = 0;
			for i=0,teamSize-1 do
				local heroId = _G.TeamManager():getHeroIdByIndex(i);
				if heroId ~= "" then
					index = index + 1;
				end
			end
		
			if heroCallSize < index+1 then 
				local content =_G.TextManager():getText("nomorehero");
				--local msg = "drawCard:opne:1";
				_G.UIManager():FireEvent3s(_G.UE_SHOW, content, "", "", "tanchukuang");--msg, "tanchukuang");
				--_G.UIManager():FireEvent(_G.UE_SHOW, "bianqiang_niudan");
			else			 
				_G.print("xuan ze ying xiong");
				_G.UIManager():FireEvent1s1f(_G.UE_SHOW, "newMember", teamIndex, "tanchu_shangzhenxuanze_yxhb");
			end
			return
		end
	end
end

--更新符文界面     
function fuwen_jiemian_update()
	_G.print("mTeamIndex:" .. mTeamIndex)
	if(mTeamIndex ~= -1) then
		if(mRedPoint[mTeamIndex+1] == true) then
			fw_oneKeyRedPoint:setVisible(true);
		else
			fw_oneKeyRedPoint:setVisible(false);
		end
	end
	fw_list:removeAllItems();

	local rune = curHeroProp:getRuneStr();
	_G.print(" rune =  ".. rune);
	local runeData = _G.split(rune,";");
	local attrStr = "";
	local attrData = {0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0};
	local attrNameData = {};
	local userLv = _G.UserManager():getLevel();	
	

	for i=0,2 do
		mItemTishengBtnAry[i]:setVisible(false);
	end

	for k,v in _G.pairs(runeData) do
		if k > 15 then
			break;
		end
		
		local tab = _G.split(v,"_");	
		mItemAddArry[k]:setVisible(true);
		mItemIconArry[k]:setVisible(false);
		mItemLvText[k]:setVisible(false);

		if tab[1] ~= nil then
			--this:showLog(" tab = "..tab[1].."  "..tab[2].."  "..tab[3].."   "..tab[4]);
			--1:bagid  2:id  3:pos  4:lv
			mItemIdArry[k] = tab[2];
			mItemPosArry[k] = tab[3];
			mItemLvArry[k] = tab[4];
			mItemLvText[k]:setString("LV" .. mItemLvArry[k] .. _G.TextManager():getText("fuwen_unlock"));
			local m = _G.math.ceil(k/4);
			
			if mItemLvArry[k]+0 <= userLv then
				mItemBtnArry[k]:setEnabled(true);
			else
				mItemBtnArry[k]:setEnabled(false);
				mItemAddArry[k]:setVisible(false);
				mItemLvText[k]:setVisible(true);
			end			
			   
			if _G.tostring(tab[1]) ~= "0"  then
				local bagId = _G.tostring(tab[1]);
				local itemSt = _G.BagManager():getItemByBagId(bagId);--获取背包列表中的物品信息		
				if(itemSt == nil) then
					_G.print("don't exist this item! bgId is " .. bagId);
					return;
				end
			--	local itemId = itemSt.bagId;   --返回背包id  没用吧
				local itemBase = itemSt.baseData;--获取物品基础属性  之辉做的背包，需要的接口找不到可以找他
				local num = itemSt.num;	
				local itemType = itemBase.type;
				local photoId = itemBase.photoId;
				--local kuangIcon = getItemFrame(itemBase)		
				local name = itemBase.name;		
				local remark = itemBase.useRemark;
				local descr = itemBase.description;
				local salePrice = itemBase.outPrice;  	--卖出价格
				--local useLv = itemBase:getUseLv();
				local starLv = itemBase.startLv;  		--装备等级
				local useTypeTmp = itemBase.useType;				
				local strengthenLv = itemSt.strengthenLv; --精炼等级
				name = _G.equip_name_strengthen(name,strengthenLv);  --返回处理后的精炼等级
				local runeExp = 10000;--itemSt:getRuneExp();
				
				local part = itemBase.part;--部位
				local forgeLv = itemSt.forgeLv;
				local runeData = _G.RuneExpTable():getRuneData(starLv, part);	--第二个参数传入位置，获得框id
				local kuangIcon = runeData.kuang;
				_G.print("fuwen kuang :" .. kuangIcon);
				local secCat2 = itemBase.category2;   --二级类别 101扫荡卷、102附魔粉、103经验药、104兑换金币
				

				local foringLv = 1;
				if secCat2 == 204 then
					foringLv = itemSt.forgeLv; -- 煅造等级

					--精华升级提示
					local levelUpWidget = mItemTishengBtnAry[tab[2]-41];  --pos 或者 k
					if(levelUpWidget == nil) then return end
					--local canJinghuaLvUp = false;
					if(foringLv < _G.RUNE_LV_MAX) then --200级
						_G.BagManager():calculateAllItem(_G.ITEM_TYPE_RUNE);
						local size = _G.BagManager():getItemByTypeSize();
						local runeData = _G.RuneExpTable():getRuneData(starLv, forgeLv);
						local runeMaxExp = runeData.exp;
						local addExp = strengthenLv;
						for i=0,size-1 do
							local tempItemSt = _G.BagManager():getItemByIndex(i);--获取背包列表中的物品信息	
							local tempBagId = tempItemSt.bagId;
							local tempItemBase = tempItemSt.baseData;
							--local tempNum = tempItemSt.num;
							--local tempLv = tempItemSt.forgeLv;
							--local tempPhotoId = tempItemBase.photoId;
							--local tempStarLv = tempItemBase.startLv;
							-- local kuangIcon = _G.getPinjieColor(starLv);
							-- local bgIcon = _G.getPinjieBackground(starLv);
							local tempHeroId = tempItemSt.heroIdStr;
							local tempSecCat2 = tempItemBase.category2;
							local tempHolaExp = tempItemBase.holaExp;     --基础经验数值


							if(bagId ~= tempBagId and tempHolaExp > 0 and (tempHeroId == "" or tempHeroId == "0") and 
								(tempSecCat2 == 204 or tempSecCat2 == 205 or tempSecCat2 == 206)) then
								--canJinghuaLvUp = true;
								addExp = addExp + tempHolaExp;
								if(addExp >= runeData.exp) then
									levelUpWidget:setVisible(true);
									levelUpWidget:setUserString("bagId", bagId);
									break;
								end
							end
						end
					end
				end

				--@jt 2016.8.1 
				--local level = item.forgeLv; 
				--local starLv = itemBase.startLv;
				--local runeData = _G.RuneExpTable():getRuneData(starLv, lv);
				--local maxExp = runeData.exp;
				--local 

				
				--this:showLog(" kuangIcon =  "..starLv.."   "..part);
				mItemKuangArry[k]:loadTexture(kuangIcon);
				mItemIconArry[k]:loadTexture(photoId);		
				mItemAddArry[k]:loadTexture(mItemAdd[m]);		
				mItemIconArry[k]:setVisible(true);
				mItemAddArry[k]:setVisible(false);

				
				local attribute = itemBase.attribute;   --返回功能字串
				data = _G.split(attribute, ";");
				local size = #data;
				
				for i=1,size do
					local tab = _G.split(data[i],",");
					if(secCat2 == 204) then
						local temp = _G.tonumber(tab[2]);
						if temp == nil then
							tab[2] = 0;
						else
							tab[2] = temp + temp*(foringLv-1); 
						end
					end

				--	local tab = _G.split(attribute[i],",");

					if tab[1] == "hpmaxadd" then 
					
						--str = str..col2.."生命 "..col.."+"..tab[2];
						attrNameData[1] = _G.TextManager():getText("fuwenshuxing1");
						
						--local len1 = #tab[2];  --？？何用
						local value = 0;
					
						value = _G.tonumber(tab[2]); 
						attrData[1] = _G.tonumber(attrData[1]) + value;
						--this:showLog(" 生命 = "..attrData[1]);					
						
					elseif tab[1] == "attack" then		
					
						--str = str..col2.."攻击 "..col.."+"..tab[2];
						attrNameData[2] = _G.TextManager():getText("fuwenshuxing2");
						
					--	local len1 = #tab[2];
						local value = 0;
					
						 value = _G.tonumber(tab[2]); ----_G.string.sub(tab[2], 1, len1-1);

						attrData[2] = _G.tonumber(attrData[2]) + value;--value);
						--this:showLog(" 攻击 = "..attrData[2]);
						
						
					elseif tab[1] == "phyarmor" then
						
						--str = str..col2.."物理护甲 "..col.."+"..tab[2];
						attrNameData[3] = _G.TextManager():getText("fuwenshuxing3");
						local value = tab[2]+0;
						attrData[3] = _G.tonumber(attrData[3]) + value;--_G.tonumber(value+value*(foringLv-1));
						--this:showLog("foringLv ="..foringLv.."  "..value);
						--this:showLog(" 物理护甲 = "..attrData[3]);
						
					elseif tab[1] == "mgattack" then
					
						--str = str..col2.."魔法强度 "..col.."+"..tab[2];
						attrNameData[4] = _G.TextManager():getText("fuwenshuxing4");
						local value = tab[2]+0;
						attrData[4] = _G.tonumber(attrData[4]) + tab[2];--_G.tonumber(value+value*(foringLv-1));
						--this:showLog(" 魔法强度 = "..attrData[4]);
						
					elseif tab[1] == "magarmor" then
					
						--str = str..col2.."魔法抗性 "..col.."+"..tab[2];
						attrNameData[5] = _G.TextManager():getText("fuwenshuxing5");
						local value = tab[2]+0;
						attrData[5] = _G.tonumber(attrData[5]) + tab[2];--_G.tonumber(value+value*(foringLv-1));
						--this:showLog(" 魔法抗性 = "..attrData[5]);
						
					elseif tab[1] == "phyignore" then
					
						--str = str..col2.."物理穿透 "..col.."+"..tab[2];
						attrNameData[6] = _G.TextManager():getText("fuwenshuxing6");
						local value = tab[2]+0;
						attrData[6] = _G.tonumber(attrData[6]) + tab[2];--_G.tonumber(value+value*(foringLv-1));
						--this:showLog(" 物理穿透 = "..attrData[6]);
						
					elseif tab[1] == "magignore" then
						
						--str = str..col2.."法术穿透 "..col.."+"..tab[2];
						attrNameData[7] = _G.TextManager():getText("fuwenshuxing7");
						local value = tab[2]+0;
						attrData[7] = _G.tonumber(attrData[7]) + tab[2];--_G.tonumber(value+value*(foringLv-1));
						--this:showLog(" 法术穿透 = "..attrData[7]);
						
					elseif tab[1] == "critrate" then
					
						--str = str..col2.."暴击 "..col.."+"..tab[2];
						attrNameData[8] = _G.TextManager():getText("fuwenshuxing8");
						local value = tab[2]+0;
						attrData[8] = _G.tonumber(attrData[8]) + tab[2];--_G.tonumber(value+value*(foringLv-1));
						--this:showLog(" 暴击 = "..attrData[8]);
						
					elseif tab[1] == "movespeed" then
					
						--str = str..col2.."移动速度 "..col.."+"..tab[2];
						attrNameData[9] = _G.TextManager():getText("fuwenshuxing9");
						local value = tab[2]+0;
						attrData[9] = _G.tonumber(attrData[9]) + tab[2]; --_G.tonumber(value+value*(foringLv-1));
						--this:showLog(" 移动速度 = "..attrData[9]);
						
					elseif tab[1] == "atspeed" then
					
						--str = str..col2.."攻击速度 "..col.."+"..tab[2];
						attrNameData[10] = _G.TextManager():getText("fuwenshuxing10");
						local value = tab[2]+0;
						attrData[10] = _G.tonumber(attrData[10]) + tab[2];--_G.tonumber(value+value*(foringLv-1));
						--this:showLog(" 攻击速度 = "..attrData[10]);
						
					elseif tab[1] == "dodrate" then
					
						--str = str..col2.."闪避 "..col.."+"..tab[2];
						attrNameData[11] = _G.TextManager():getText("fuwenshuxing11");
						local value = tab[2]+0;
						attrData[11] = _G.tonumber(attrData[11]) + tab[2]; --_G.tonumber(value+value*(foringLv-1));
						--this:showLog(" 闪避 = "..attrData[11]);
						
					elseif tab[1] == "tenacity" then
					
						--str = str..col2.."韧性 "..col.."+"..tab[2];
						attrNameData[12] = _G.TextManager():getText("fuwenshuxing12");
						local value = tab[2]+0;
						attrData[12] = _G.tonumber(attrData[12]) + tab[2]; --_G.tonumber(value+value*(foringLv-1));
						--this:showLog(" 韧性 = "..attrData[12]);
						
					elseif tab[1] == "hit" then
					
						--str = str..col2.."命中 "..col.."+"..tab[2];
						attrNameData[13] = _G.TextManager():getText("fuwenshuxing13");
						local value = tab[2]+0;
						attrData[13] = _G.tonumber(attrData[13]) + tab[2]; --_G.tonumber(value+value*(foringLv-1));
						--this:showLog(" 命中 = "..attrData[13]);
						
					elseif tab[1] == "suckhp" then
					
						--str = str..col2.."吸血 "..col.."+"..tab[2];
						attrNameData[14] = _G.TextManager():getText("fuwenshuxing14");
						local value = tab[2]+0;
						attrData[14] = _G.tonumber(attrData[14]) + tab[2];-- _G.tonumber(value+value*(foringLv-1));
						--this:showLog(" 吸血 = "..attrData[14]);
						
					elseif tab[1] == "rebound" then
					
						--str = str..col2.."反弹 "..col.."+"..tab[2];
						attrNameData[15] = _G.TextManager():getText("fuwenshuxing15");
						local value = tab[2]+0;
						attrData[15] = _G.tonumber(attrData[5]) + tab[2];-- _G.tonumber(value+value*(foringLv-1));
						--this:showLog(" 反弹 = "..attrData[15]);
						
					elseif tab[1] == "mpadd" then 
					
						--str = str..col2.."初始能量 "..col.."+"..tab[2];	
						attrNameData[16] = _G.TextManager():getText("fuwenshuxing16");
						local value = tab[2]+0;
						attrData[16] = _G.tonumber(attrData[16]) + tab[2];-- _G.tonumber(value+value*(foringLv-1));
						--this:showLog(" 初始能量 = "..attrData[16]);
					end
				end
			else				
				mItemKuangArry[k]:loadTexture(mItemKuang[m]);  --四种， 红黄蓝紫
			end
		
			--mItemButtonTab[k].__UserData__:setUserString("DataStr", k.."-"..tab[1].."-"..m)		--保存了符文位上符文属性，不论有没有
			mItemInfoArry[k] = {};
			mItemInfoArry[k].DataStr = k .. "-" .. tab[1] .. "-" .. m;
			--_G.print("datastr:" .. mItemInfoArry[k].Datastr);
		end	
	
	end
	
	for k,v in _G.pairs(attrData) do
		if attrData[k] ~= 0 then
			local newLayout = shuxingItemLayout:clone();
			local name = _G.CTypeCast:findText(newLayout, "shuxing_name");
			local value = _G.CTypeCast:findText(newLayout, "shuxing_value");
			--if k == 1 or k == 2 then  --策划改了生命和攻击属性，原来是百分比的
				--name:setString(attrNameData[k]);
				--value:setString(attrData[k] .. "%");

			--else
				name:setString(attrNameData[k]);
				--暴击、命中、闪避、韧性、吸血、反弹 + %
				if(k == 8 or k == 11 or k == 12 or k == 14 or k == 15 or k == 13) then
					value:setString(attrData[k] .. "%");
				else
					value:setString(attrData[k]);
				end
			--end

			fw_list:pushBackCustomItem(newLayout);
		end
	end
	--_G.print("attrStr:" .. attrStr);
	--fw_text:setString("");
	--fw_text:setString(attrStr);
	fw_list:jumpToTop();
	
end

function fuwen_itemBtn_onClick(index)
	--调出背包界面
	_G.print("click item" .. index);
	local dataStr = mItemInfoArry[index].DataStr; --sender.__UserData__:getUserString("DataStr")
	if dataStr ~= "" then
		local dataTab = _G.split(dataStr, "-")  --index_id_group
		mClickItemIndex = _G.tonumber(dataTab[1]);
		local id = _G.tostring(dataTab[2]);
		local index = _G.tonumber(dataTab[3]);
		--eventSys:pushEvent("GE_BEIBAO_JIEMIAN", "", id, index, 9)
		_G.print("mClickItemIndex:" .. mClickItemIndex .. " id:" .. id .. " index" .. index);
		_G.UIManager():FireEvent1f3s(_G.UE_SHOW, _G.OPEN_BAG_TYPE.RUNE_OPEN, "", id, index, "beibao");
	end
end

--一键装备
function fuwen_ok_onClicked(_sender)
	
	local attrStr = _G.BagManager():getOneRune(currHeroId);
	_G.print("attstr:" .. attrStr);
	if attrStr == "0" 	then
		local content = _G.TextManager():getText("noRune");
		_G.UIManager():FireEvent3s(_G.UE_SHOW, content, "", "", "tanchukuang");
	else
		--item:attachRune:上阵位置(1-5):bagId(多个用_分隔):格子Id(多个用_分隔)
		_G.print("one rune");
		_G.CPacketManager:sendC2SCmd("item:attachRune:"..currHeroId..":"..attrStr);
	end
end

function onLoadJson(_result, _jsonString)
	 -- body
	if _jsonString == nil then
        return;
    end

    if (_G.Common:isEmpty(jsonString) == true)then
        return;
    end	
    local content = _G.cjson.decode(_jsonString);
	_G.print("rune:".. _jsonString);
end

function fuwen_team_redPoint()
	_G.print("this is rune redpoint check")
	local lv = _G.UserManager():getLevel();
	local num = _G.TeamManager():getMemberNum();
	local isRedPoint = false; --用于主界面红点
	mRedPoint = {};

	for i=0,4 do
		mRedPoint[i+1] = false;
		local heroId = _G.TeamManager():getHeroIdByIndex(i);
		local unlockLv = _G.TeamSeatUnlockLvMap[i];
		if(heroId ~= "" and unlockLv <= lv) then
			local attrStr = _G.BagManager():getOneRune(heroId);
			if attrStr == "0" 	then
				mRedPoint[i+1] = false;
			else
				mRedPoint[i+1] = true;
			end
		elseif(heroId == "" and unlockLv <= lv) then
			mRedPoint[i+1] = true;
		else
			mRedPoint[i+1] = false;
		end
	end

	for j=1,5 do
		if(mRedPoint[j] == true) then
			if(this:isShow()) then
				mHeroRedPointArry[j]:setVisible(true);
				_G.print("redpoint state:true");
			end
			isRedPoint = true;
		else
			if(this:isShow()) then
				mHeroRedPointArry[j]:setVisible(false);
				_G.print("redpoint state:false");
			end
		end
	end

	if(this:isShow()) then
		if(mRedPoint[mTeamIndex+1] == true) then
			fw_oneKeyRedPoint:setVisible(true);
		else
			fw_oneKeyRedPoint:setVisible(false);
		end
	end

	if(_G.UserManager():getLevel() >= _G.SYS_OPENLV_RUNE and isRedPoint == true) then
		isRedPoint = true;
	else
		isRedPoint = false;
	end

	return isRedPoint;
end


--========实现拖动按钮,队伍成员交换========
local scopeLeft = 0;
local scopeW = 0;
local scopeTop = 0;
local scopeH = 0;
local beginLeft = 0;
local beginTop = 0;
local deviationValue = 7;	--偏离值，move超过这个范围就是创建分身
local deviationValue2 = -25;	--偏离值，移动的图标在这个偏离值内即可切换队员
local DoubleWidget = nil;
function manegerMoveBtn(_wid, _type, _scopeLeft, _scopeW, _scopeTop, _scopeH)
	--0 begin  1 move  2 end  3 cancel
	if _wid == nil then return -1 end
	if _type == 0 then
		local pos = _wid:getTouchBeganPosition();
		_G.print("===begin===left:"..pos.x.."  top:"..pos.y);
		local worldPos = _wid:getWorldPosition();
		_G.print("===begin===worldPos.x:"..worldPos.x.."  worldPos.y:"..worldPos.y);
		beginLeft = pos.x;
		beginTop = pos.y;
		local parent = _wid:getParent();
		specialPanel:setPosition(parent:getPosition());
		
	elseif _type == 1 then
		local pos = _wid:getTouchMovePosition();
--		_G.print("===move===left:"..pos.x.."  top:"..pos.y);
		if DoubleWidget == nil then
			if _G.math.abs(pos.x - beginLeft) > deviationValue or _G.math.abs(pos.y - beginTop) > deviationValue then
				--创建分身,设置属性
				for i = 0, #mHeroArry do
					if mHeroArry[i]:getName() == _wid:getName() then
						_G.print("============create new widget");
						
						local pos = _wid:getPosition();
						btn_member_entry:setUserString("originalX", pos.x);
						btn_member_entry:setUserString("originalY", pos.y);
						btn_member_entry:setUserString("targetName", _wid:getName());		
								
						DoubleWidget = btn_member_entry;
						DoubleWidget:setPosition(pos);
						DoubleWidget:setVisible(true);
						
						memberBg:loadTexture(mHeroBgArry[i]:getRendererNormal():getSrcFileName());
						memberIcon:loadTexture(mHeroIconArry[i]:getRendererNormal():getSrcFileName());
						memberBorder:loadTexture(mHeroKuangArry[i]:getRendererNormal():getSrcFileName());
						memberLv:setString(mHeroLvArry[i]:getStringValue());
						
					end
				end
			end
		end
		if DoubleWidget ~= nil then
			local size = DoubleWidget:getContentSize();
			DoubleWidget:setPositionXY(pos.x - beginLeft + size.width/4*3, pos.y - beginTop + size.height/4*3);
			local pos2 = DoubleWidget:getWorldPosition();
--			_G.print("===DoubleWidget===x:"..pos2.x.."  y:"..pos2.y);
		end
	elseif _type == 2 then
		if DoubleWidget ~= nil then
			changeTeamMember();
			_G.print("============delete new widget");
			local x = DoubleWidget:getUserString("originalX");
			local y = DoubleWidget:getUserString("originalY");
			DoubleWidget:setPositionXY(_G.tonumber(x), _G.tonumber(y));
			DoubleWidget:setVisible(false);
			DoubleWidget = nil;
		else
			return 1;
		end
	elseif _type == 3 then
		if DoubleWidget ~= nil then
			changeTeamMember();
			_G.print("============delete new widget");
			local x = DoubleWidget:getUserString("originalX");
			local y = DoubleWidget:getUserString("originalY");
			DoubleWidget:setPositionXY(_G.tonumber(x), _G.tonumber(y));
			DoubleWidget:setVisible(false);
			DoubleWidget = nil;
		else
			return 1;
		end
	end
	return 0;
end

--交换小伙伴(重叠面积超过1/3即可 l = left, b = bottom)
function changeTeamMember()
	local DPos = DoubleWidget:getWorldPosition();
	local DSize = DoubleWidget:getContentSize();
	local centerX = DPos.x + DSize.width/2;
	local centerY = DPos.y + DSize.height/2;
	
	local targetName = DoubleWidget:getUserString("targetName");
	for i = 0, #mHeroArry do
		if mHeroArry[i]:isVisible() == true and mHeroArry[i]:getName() ~= targetName then	--确认存在卡牌
			local worldPos = mHeroArry[i]:getWorldPosition();
			local size = mHeroArry[i]:getContentSize();
			local newX = worldPos.x - deviationValue2;
			local newY = worldPos.y - deviationValue2;
			local newW = size.width + deviationValue2*2;
			local newH = size.height + deviationValue2*2;
			
			if centerX > newX and centerX < (newX + newW) then
				if centerY > newY and centerY < (newY + newH) then
					--符合条件,更换位置
					local index = _G.SuperTools():getNumByWidgetName(targetName, "_hero") - 1;
					local heroId = _G.TeamManager():getHeroIdByIndex(index);
					if _G.TeamManager():switchLocation(index, i) == true then
						_G.UIManager():FireEvent1s1f(_G.UE_UPDATE, "changeTeamMember", i, this:getName());
						local msg = "player:switchTeamMember:"..heroId..":"..i;
						_G.sendC2SCmd(msg);
						_G.print("===========change successful!");
					else
						_G.print("===========change fail!");
					end
				end
			end
		end
	end
end

