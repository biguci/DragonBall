--- for zqy --！


local mMenuIcon = {};
local mMenuicon = {};
local menuType = -1;
local menuTap = {};
local menuPanel = {};
local mType ;
local niudan_Timer1 = "niudan_Timer1";
local niudan_Timer2 = "niudan_Timer2";
local redflag1 = 0;
local redflag2 = 0;

local equipTicket = 0;
local heroTicket = 0;
local rmb1cost = 250;
local rmb10cost = 2500;
local rmbFreeLeftTime;
local curValue = 0;
local flag = 0;

local wishingList = nil;

local newWishingTips = nil;

local bagleftnums = 0;

local rootNode;
local wishingTips
local nd_itemNums
local nd_rmb1
local nd_rmb2
local nd_cdText1
local nd_cdText2
local nd_cdText3
local wishingProcess
local wishingText
local zhu_logo1
local zhu_logo2
local nd_red1
local nd_red2
local nd_bisongEquip
local zhujiemian_money
local zhujiemian_diamond
local zhujiemian_hp
local niudan_effect
local niudan_bg
local niudan_bg_logo
local xuyuanzhiPanel
local niudan_bgEff

local rightLayouTab = {}

function init()	
	_G.Print("=-=======init ui:"..this:getName());
	
	rootNode = this:getLayout();

	mMenuIcon[0] = "8030";
	mMenuIcon[1] = "8031";
	mMenuIcon[2] = "8026";
	mMenuIcon[3] = "8027";

	mMenuicon[0] = "10247";
	mMenuicon[1] = "10119";
	mMenuicon[2] = "10247";
	mMenuicon[3] = "10119";
	
	menuTap[0] = _G.CTypeCast:findImageView(rootNode, "nd_menuIcon1");
	menuTap[1] = _G.CTypeCast:findImageView(rootNode, "nd_menuIcon2");
	
	nd_menu1 = _G.CTypeCast:findButton(rootNode, "nd_menu1");
	nd_menu2 = _G.CTypeCast:findButton(rootNode, "nd_menu2");

	wishingTips = _G.CTypeCast:findText(rootNode, "wishingTips");
	newWishingTips = _G.RichText:create(wishingTips);

	 nd_itemNums = _G.CTypeCast:findText(rootNode, "nd_itemNums");
	 nd_rmb1 = _G.CTypeCast:findText(rootNode, "nd_rmb1");
	 nd_rmb2 = _G.CTypeCast:findText(rootNode, "nd_rmb2");
	 nd_cdText1 = _G.CTypeCast:findText(rootNode, "nd_cdText1");
	 nd_cdText2 = _G.CTypeCast:findText(rootNode, "nd_cdText2");
	 nd_cdText3 = _G.CTypeCast:findText(rootNode, "nd_cdText3");
	 wishingProcess = _G.CTypeCast:findLoadingBar(rootNode, "wishingProcess");
	 wishingText = _G.CTypeCast:findText(rootNode, "wishingText");
	 zhu_logo1 = _G.CTypeCast:findImageView(rootNode, "zhu_logo1");
	 zhu_logo2 = _G.CTypeCast:findImageView(rootNode, "zhu_logo2");
	 nd_red1 = _G.CTypeCast:findImageView(rootNode, "nd_red1");
	 nd_red2 = _G.CTypeCast:findImageView(rootNode, "nd_red2");
	 nd_bisongEquip = _G.CTypeCast:findLayout(rootNode, "nd_bisongEquip");
	 zhujiemian_money = _G.CTypeCast:findText(rootNode, "zhujiemian_money");
	 zhujiemian_diamond = _G.CTypeCast:findText(rootNode, "zhujiemian_diamond");
	 zhujiemian_hp = _G.CTypeCast:findText(rootNode, "zhujiemian_hp");
	 niudan_effect = _G.CTypeCast:findLayout(rootNode, "niudan_effect");
	 niudan_bg_logo = _G.CTypeCast:findImageView(rootNode, "niudan_bg_logo");
	 niudan_bg = _G.CTypeCast:findImageView(rootNode, "niudan_bg");
	 xuyuanzhiPanel = _G.CTypeCast:findLayout(rootNode, "xuyuanzhiPanel");
	 niudan_bgEff = _G.CTypeCast:findLayout(rootNode, "niudan_bgEff");
	 preview_txt = _G.CTypeCast:findText(rootNode, "preview_txt");
	 niudan_txt1 = _G.CTypeCast:findText(rootNode, "niudan_txt1");
	 niudan_txt2 = _G.CTypeCast:findText(rootNode, "niudan_txt2");
	 preview_txt:setString(_G.TextManager():getText("preview"))
	 niudan_txt1:setString(_G.TextManager():getText("certainly_get"))
	 niudan_txt2:setString(_G.TextManager():getText("s2"))

	 niudan_effect:setEnabled(false);
	 
	Image_33 = _G.CTypeCast:findImageView(rootNode, "Image_33")
	rightLayouTab[1] = Image_33
	

end

function onLuaEvent(_ue, _arg0, _arg1)
	
	if _ue == _G.UE_SHOW then		
		_G.IphoneXHandleRight(rightLayouTab) 
		menuType = -1;
		initData(_arg0);		
	elseif _ue == _G.UE_HIDE then
		-- _G.SuperTools():removeAllCountDown(this:getName());
		-- this:hide();
	elseif _ue == _G.UE_RECEIVE_BROADCAST then
		niudan_delay(flag,curValue);
	elseif _ue == _G.UE_UPDATE then  														
		if _arg0 == "niudan_Timer1" then
			_G.SuperTools():removeCountDown(niudan_Timer1, this:getName());
			_G.UIManager():FireEvent(_G.UE_SHOW, "bianqiang_niudan");
		elseif _arg0 == "niudan_Timer2" then
			_G.SuperTools():removeCountDown(niudan_Timer2, this:getName());
			_G.UIManager():FireEvent(_G.UE_SHOW, "bianqiang_niudan");
		elseif _arg0 == "changeWishingHeroTId" then
			updateWishingValue();
		end
	elseif _ue == _G.UE_REAPOINT_UPDATE then 				--_arg0（领取道具） 暂时不用 
		--_G.tonumber(_arg0)
		--_G.tonumber(_arg1)
		--if _arg0 == 1 then 
		--	redflag1 = _arg1;
		--elseif _arg0 == 2 then 
		--	redflag2 = _arg1;
		--end	
		if(this:isShow() == true) then
			return;
		else
			_G.sendC2SCmd("drawCard:open:1");
			_G.sendC2SCmd("drawCard:open:0");	
		end
		
	--	niudan_redpoint_deal(redflag1, redflag2);			--主界面红点
	end	
end

function onClick(_sender)
	local name = _sender:getName();
	_G.print("---->name:"..name);
	
	if name == "nd_back_main"  then
		_G.SuperTools():removeAllCountDown(this:getName());
		
		local srcUIName = this:getUserString("SrcUIName", true);
		_G.print("srcUIName:" .. srcUIName);
		if(srcUIName ~= nil) then
			if(srcUIName == "huodong_qitiankuanghuan") then
				_G.UIManager():FireEvent(_G.UE_UPDATE_DATA, srcUIName);
			elseif(srcUIName == "Item_yunyinghuodong_guaguale") then
				_G.UIManager():FireEvent1f(_G.UE_SHOW, _G.YUNYINGHUODONG_GUAGUALEPOS, "huodong_yunyinghuodong");
			else
				_G.UIManager():FireEvent(_G.UE_SHOW, srcUIName);
			end
		end
		this:close();
		--_G.UIManager():FireEvent(_G.UE_REAPOINT_UPDATE, "yingxiong_xiangqing");  @jt 2016.7.27 为什么要发时间到详情
	elseif name == "nd_btn1" then
		flag = 1
		bagleft_check();			
		if bagleftnums <=30 then
			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("bagFull"), "", "cometoniudan", "tanchukuang");		
		else 		
			niudan_delay(1,curValue);
		end	
	elseif name == "nd_btn2" then
		flag = 2;
		bagleft_check();			
		if bagleftnums <=30 then
			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("bagFull"), "", "cometoniudan", "tanchukuang");		
		else 		
			niudan_delay(2,curValue);
		end	
	elseif name == "nd_btn3" then
		flag = 3;
		bagleft_check();			
		if bagleftnums <=30 then
			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("bagFull"), "", "cometoniudan", "tanchukuang");		
		else 		
			niudan_delay(3,curValue);
		end	
	elseif name == "nd_btn4" then
		flag = 4;
		bagleft_check();			
		if bagleftnums <=30 then
			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("bagFull"), "", "cometoniudan", "tanchukuang");		
		else 		
			niudan_delay(4,curValue);
		end	
	elseif name == "nd_menu1" then
		bianqiang_niudan_menu(0);	
	elseif name == "nd_menu2" then
		bianqiang_niudan_menu(1);	
	elseif name == "zhujiemian_moneyBtn" or name == "zhujiemian_zuanshiBtn" or name == "zhujiemian_hpBtn" then
		nd_bar_onClick(_sender);
	elseif name == "btn_changeWishingHero" then
		pushWishingValueToTarget();
		_G.UIManager():FireEvent(_G.UE_SHOW, "yingxiong_xuyuanxuanze");
	end
end

function exit()

end

function initData(_type)
	if(_type == nil) then
		_type = 0;
	end
	
	wishingList = nil;
	bianqiang_niudan_menu(_type);
	
end

function bagleft_check()
	if menuType == 0 then               --英雄
		bagleftnums = 1500 - (_G.HeroManager():getHeroPropertySize());
	elseif menuType == 1 then            -- 装备
		bagleftnums = 1500 - (_G.BagManager():getBagSize());
	end	
end	

function bianqiang_niudan_menu(value)
	if menuType == value then
		return
	end
	
	for i=0,1 do
		local m = i*2 + 1;
		if value == i then		
			menuTap[i]:loadTexture(mMenuIcon[m]);
		else
			menuTap[i]:loadTexture(mMenuIcon[m-1]);
		end
	end	
	
	local msg = "";
	menuType = value;
	if menuType == 0 then
		_G.print("drawCard:open:1==========================")
		msg = "drawCard:open:1"											--切换页面 （0英雄和1道具）
		curValue = 1;
		nd_bisongEquip:setVisible(false);
	else
		msg = "drawCard:open:0"
		curValue = 0;
		nd_bisongEquip:setVisible(true);
	end
	
	if msg ~= "" then
		_G.sendC2SCmd(msg);
	end	
	this:show();
end

function bianqiang_niudan_go(value)
	_G.SuperTools():removeWidgetEffect(niudan_effect); --removeUIEffect(this:getName());
	if value == nil then
		value = flag;
	end
	local msg = "";
	local index = value+(mType*4);
	msg = _G.recruitCmdMap[index];
	
	if index == 7 or index == 8 then
		--特殊处理
		local value = _G.ConfigManager():getLastWishingHeroTId();
		msg = msg..":"..value;
		_G.print("=============msg:"..msg);
	end
	
	_G.print( " value = "..value.."     "..mType);
	
		if msg ~= "" then
			_G.sendC2SCmd(msg);
			nd_bar_update();
		end
	
end

function onLoadJson(_result, _jsonString)
	niudan_effect:setEnabled(false);
	nd_bar_update();
	if _jsonString == nil then
        return;
    end
    _G.print("bianqiang_niudan _jsonString".._jsonString);
	local content = _G.cjson.decode(_jsonString);
   	_G.SuperTools():removeAllCountDown(this:getName());
	mType = _G.tonumber(content["option"]);
	rmbFreeLeftTime = content["rmbFreeLeftTime"]

	local temEquipTicket = content["equip"];
	if(temEquipTicket ~= nil) then
		equipTicket = temEquipTicket;
	end

	local temHeroTicket = content["hero"];
	if(temHeroTicket ~= nil) then
		heroTicket = temHeroTicket;
	end
	
	rmb1cost = content["rmb1cost"]
	rmb10cost = content["rmb10cost"]
	local zhaomuquan = _G.tonumber(content["zhaomuquan"]);	
	local equipFree = content["equipFree"]
	local heroFree = content["heroFree"];
	local wishingData = content["heroBenisons"];											--愿望值数据

	local rmb10EquipTicketCount = _G.tonumber(content["rmb10EquipTicketCount"]);
	local rmb10HeroTicketCount = _G.tonumber(content["rmb10HeroTicketCount"]);
	
	nd_itemNums:setString(zhaomuquan);
	nd_rmb2:setString(""..rmb10cost);
	
	if mType == 1 then --hero
		_G.print("--- rmb10HeroTicketCount : "..rmb10HeroTicketCount)
		if rmb10HeroTicketCount > 0 then
			local itemBase = _G.ItemTable():getItemById("8865");
			local photoId = itemBase.photoId;	
			niudan_bg:setVisible(true);
			niudan_bg_logo:loadTexture(""..photoId);
			nd_rmb2:setString(""..rmb10HeroTicketCount);
		else
			niudan_bg:setVisible(false);
			niudan_bg_logo:loadTexture("5030");
			nd_rmb2:setString(""..rmb10cost);
		end
		nd_itemNums:setString(heroTicket);
		--nd_menu1:setEnabled(false);		 
		--nd_menu2:setEnabled(true);
		nd_menu1:loadTextureNormal("10119")
		nd_menu1:loadTexturePressed("10119")
		nd_menu2:loadTextureNormal("10120")
		nd_menu2:loadTexturePressed("10120")
		nd_menu1:restoreLastContentSize();
		nd_menu2:restoreLastContentSize();
		zhu_logo1:loadTexture("12008");
		zhu_logo2:loadTexture("12008");
	else 	--daoju
		_G.print("--- rmb10EquipTicketCount : "..rmb10EquipTicketCount)
		if rmb10EquipTicketCount > 0 then
			local itemBase = _G.ItemTable():getItemById("8960");
			local photoId = itemBase.photoId;
			niudan_bg:setVisible(true);
			niudan_bg_logo:loadTexture(""..photoId);
			nd_rmb2:setString(""..rmb10EquipTicketCount);
		else
			niudan_bg:setVisible(false);
			niudan_bg_logo:loadTexture("5030");
			nd_rmb2:setString(""..rmb10cost);
		end
		nd_itemNums:setString(equipTicket);
		--nd_menu1:setEnabled(true);
		--nd_menu2:setEnabled(false);
		nd_menu1:loadTextureNormal("10247")
		nd_menu1:loadTexturePressed("10247")
		nd_menu2:loadTextureNormal("10246")
		nd_menu2:loadTexturePressed("10246")
		nd_menu1:restoreLastContentSize();
		nd_menu2:restoreLastContentSize();
		zhu_logo1:loadTexture("12024");
		zhu_logo2:loadTexture("12025");

	end
	
	if rmbFreeLeftTime > 0 then 
		--倒计时
		if mType == 1 then
			_G.SuperTools():createCountDown(rmbFreeLeftTime, niudan_Timer1, _G.UE_UPDATE, this:getName(), nd_cdText1);
			_G.SuperTools():removeCountDown(niudan_Timer2, this:getName());
		else 
			_G.SuperTools():createCountDown(rmbFreeLeftTime, niudan_Timer2, _G.UE_UPDATE, this:getName(), nd_cdText1);
			_G.SuperTools():removeCountDown(niudan_Timer1, this:getName());
		end
			nd_rmb1:setString(""..rmb1cost)		
			nd_cdText2:setString(_G.TextManager():getText("free_after"));
			nd_cdText3:setString("");

	else
		nd_cdText1:setString("")
		nd_cdText2:setString("")
		nd_cdText3:setString(_G.TextManager():getText("free"));
		nd_rmb1:setString(_G.TextManager():getText("free"))
	end   

	--红点处理
	local lv = _G.UserManager():getLevel();
	local isRedPoint1 = false;
	local isRedPoint2 = false;
	if heroFree == 1 or (lv <= 30 and heroTicket > 0) then
		nd_red1:setVisible(true);
		isRedPoint1 = true;
	else
		nd_red1:setVisible(false);
		isRedPoint1 = false;
	end
	
	if equipFree == 1 or (lv <= 30 and equipTicket > 0)then
		nd_red2:setVisible(true);
		isRedPoint2 = true;
	else
		nd_red2:setVisible(false);	
		isRedPoint2 = false;
	end

	if isRedPoint1 == false and isRedPoint2 == false then
		_G.print("==========================================3333333333333333333333333")	
		_G.UIManager():FireEvent2f(_G.UE_REAPOINT_UPDATE, 1, 0, "main");
	else
		_G.UIManager():FireEvent2f(_G.UE_REAPOINT_UPDATE, 1, 1, "main");
	end

	--@jt 2016-6-20-11:30
	-- local lv = _G.UserManager():getLevel();
	-- _G.print("zhaomuquan:" .. zhaomuquan);
	-- if(_G.tonumber(zhaomuquan) > 0 and lv <= 30) then
	-- 	_G.UIManager():FireEvent2f(_G.UE_REAPOINT_UPDATE, 1, 1, "main");
	-- end
	
	wishingList = nil;
	if wishingData ~= nil and _G.tonumber(#wishingData) > 0 then
		wishingList = {};
	end
	for i = 1, #wishingData do
		wishingList[i] = {};
		wishingList[i][0] = wishingData[i]["tpId"];
		wishingList[i][1] = wishingData[i]["curBenison"];
		wishingList[i][2] = wishingData[i]["maxBenison"];
		wishingList[i][3] = wishingData[i]["image"];
	end
		
	updateWishingValue();
	
	if _G.ConfigManager():getResType() ~= 1 then
		_G.SuperTools():playUiEffectNode(40016, niudan_bgEff, this:getName());
	end
end

function nd_bar_update()
	local money = _G.UserManager():getMoney();  -- 游戏币
	local zuanshi = _G.UserManager():getRmb(); -- 钻石
	local tl = _G.UserManager():getHp()
	local mtl = _G.UserManager():getHpMax()

	zhujiemian_money:setText("".._G.num_length_ctrl(money));
	zhujiemian_diamond:setText(""..zuanshi);
	zhujiemian_hp:setText(""..tl.."/"..mtl);
end

function nd_bar_onClick(_sender)
	local name = _sender:getName();
	_G.print("========================name:"..name);

	if name == "zhujiemian_moneyBtn" then
		_G.UIManager():FireEvent(_G.UE_SHOW, "dianjinshou");
		this:hide();
	elseif name == "zhujiemian_zuanshiBtn" then
		_G.UIManager():FireEvent(_G.UE_SHOW, "chongzhi");
		this:hide();
	elseif name == "zhujiemian_hpBtn" then
		local msg = "player:buyPower";
	 	_G.sendC2SCmd(msg);
	 	_G.SuperTools():showDamper_Net(true);
	end
end

function niudan_redpoint_deal(flag1, flag2)								--若需要加入有道具可以免费领取作为红点判断则加入flag1判断
	if flag2 == 0 then 						
								--flag1 为是否有装备龙珠或者英雄龙珠
		_G.UIManager():FireEvent2f(_G.UE_REAPOINT_UPDATE, 1, 0, "main");	
	else
		_G.UIManager():FireEvent2f(_G.UE_REAPOINT_UPDATE, 1, 1, "main");
	end 
end

function niudan_delay(flag ,value)										--特效判断 达到条件则释放特效再发送cmd 否则直接发送cmd 写的比较龊这块      --确实挫
	_G.print("========flag:" .. flag .. ";value:" .. value .. "=========");
	niudan_effect:setEnabled(true);
	local zuanshi = _G.tonumber(_G.UserManager():getRmb());
	
	if value == 1 then
		if flag == 1 then
			if heroTicket > 0 then
				_G.AudioManager():playEffect("ui/drawcard");
				_G.SuperTools():playUiEffectNode(40068, niudan_effect, this:getName());
				_G.MyTimer():registerAgent("oneKeyForge1", "bianqiang_niudan_go", this:getName(), 2.2, 1, false);
			else
				_G.print("=======================no effect =============================")
				bianqiang_niudan_go(1);
				niudan_effect:setEnabled(false);
			end
		elseif flag == 2 then
			if heroTicket > 0 then 
				_G.AudioManager():playEffect("ui/drawcard");
				_G.SuperTools():playUiEffectNode(40068, niudan_effect, this:getName());
				_G.MyTimer():registerAgent("oneKeyForge2", "bianqiang_niudan_go", this:getName(), 2.2, 1, false);
			else
				_G.print("=======================no effect =============================")
				bianqiang_niudan_go(2);
				niudan_effect:setEnabled(false);
			end
		elseif flag == 3 then
			if zuanshi >= _G.tonumber(rmb1cost) or (rmbFreeLeftTime == 0)  then
				_G.AudioManager():playEffect("ui/drawcard");
				_G.SuperTools():playUiEffectNode(40068, niudan_effect, this:getName());
				_G.MyTimer():registerAgent("oneKeyForge3", "bianqiang_niudan_go", this:getName(), 2.2, 1, false);
			else
				_G.print("=======================no effect =============================")
				bianqiang_niudan_go(3);
				niudan_effect:setEnabled(false);
			end
		elseif flag == 4 then
			if zuanshi >= _G.tonumber(rmb10cost) then
				_G.AudioManager():playEffect("ui/drawcard");
				_G.SuperTools():playUiEffectNode(40068, niudan_effect, this:getName());
				_G.MyTimer():registerAgent("oneKeyForge4", "bianqiang_niudan_go", this:getName(), 2.2, 1, false);
			else
				_G.print("=======================no effect =============================")
				bianqiang_niudan_go(4);
				niudan_effect:setEnabled(false);
			end
		end
	elseif value == 0 then
		if flag == 1 then
			if equipTicket > 0 then 
				_G.AudioManager():playEffect("ui/drawcard");
				_G.SuperTools():playUiEffectNode(40068, niudan_effect, this:getName());
				_G.MyTimer():registerAgent("oneKeyForge5", "bianqiang_niudan_go", this:getName(), 2.2, 1, false);
			else
				_G.print("=======================no effect =============================")
				bianqiang_niudan_go(1);
				niudan_effect:setEnabled(false);
			end
		elseif flag == 2 then
			if equipTicket > 0 then 
				_G.AudioManager():playEffect("ui/drawcard");
				_G.SuperTools():playUiEffectNode(40068, niudan_effect, this:getName());
				_G.MyTimer():registerAgent("oneKeyForge6", "bianqiang_niudan_go", this:getName(), 2.2, 1, false);
			else
				_G.print("=======================no effect =============================")
				bianqiang_niudan_go(2);
				niudan_effect:setEnabled(false);
			end
		elseif flag == 3 then
			if zuanshi >= _G.tonumber(rmb1cost) or (rmbFreeLeftTime == 0) then
				_G.AudioManager():playEffect("ui/drawcard");
				_G.SuperTools():playUiEffectNode(40068, niudan_effect, this:getName());
				_G.MyTimer():registerAgent("oneKeyForge7", "bianqiang_niudan_go", this:getName(), 2.2, 1, false);
			else
				_G.print("=======================no effect =============================")
				bianqiang_niudan_go(3);
				niudan_effect:setEnabled(false);
			end
		elseif flag == 4 then
			if zuanshi >= _G.tonumber(rmb10cost) then
				_G.AudioManager():playEffect("ui/drawcard");
				_G.SuperTools():playUiEffectNode(40068, niudan_effect, this:getName());
				_G.MyTimer():registerAgent("oneKeyForge8", "bianqiang_niudan_go", this:getName(), 2.2, 1, false);
			else
				_G.print("=======================no effect =============================");
				bianqiang_niudan_go(4);
				niudan_effect:setEnabled(false);
			end
		end
	end
end

--许愿值操作
function updateWishingValue()
	if menuType == 0 and wishingList ~= nil then
		xuyuanzhiPanel:setVisible(true);
		local value = _G.ConfigManager():getLastWishingHeroTId();
		if value < 0 then
			value = wishingList[1][0];
			_G.ConfigManager():setLastWishingHeroTId(value);
		end
		local isFind = false;--万一还真Tm没找到
		for i = 1, #wishingList do
			if wishingList[i][0] == value then
				wishingProcess:setPercent(wishingList[i][1] / wishingList[i][2] * 100);
				wishingText:setString(wishingList[i][1].."/"..wishingList[i][2]);
				zhu_logo2:loadTexture(wishingList[i][3]);
				
				heroBasicProp = _G.HeroTable():getItemById(value);
				local ret = _G.SuperTools():replaceString(_G.TextManager():getText("wishingTips"), heroBasicProp.name);
				newWishingTips:setString(ret);
				isFind = true;
			end
		end
		if isFind == false then
			--结果真tm没找到了
			_G.ConfigManager():setLastWishingHeroTId(-2);
			updateWishingValue();
		end
	else
		xuyuanzhiPanel:setVisible(false);
	end
end

--push许愿值数据到targetUI
function pushWishingValueToTarget()
	if wishingList ~= nil then
		local target = _G.UIManager():getUIViewByName("yingxiong_xuyuanxuanze");
		target:setUserString("wishingListSize", ""..#wishingList);
		for i = 1, #wishingList do
			target:setUserString("wishingList_"..i, wishingList[i][0]..";".. wishingList[i][1]..";".. wishingList[i][2]);
		end
	end
end