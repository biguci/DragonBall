
local shangdianItem = nil;
local showType = nil;
local itemData = {};
local goodsId = {};
local itemId = {};
local itemNum = {};
local itemPrice = {};
local itemCostType = {};
local showNum = {};
local itemShopType = {};
local itemBase = {};
local photoId = {};
local kuangId = {};
local bgId = {};
local starLv = {};
local name = {}; 
local shopType = {};

local m_bladePoint = 0;
local arenapoint = 0;
local m_money = 0;
local m_rmb = 0;
local isfirstopen = true;
local unionrmb = 0;
local peaceMedal = 0;
local manorpower = 0;

local debrisNum = 0  --万能碎片数量
local mShopJson = nil;	-- JSON shop server vua gui (fallback neu C# ShopManager chua parse)

local leftLayoutTab = {}
local rightLayoutTab = {}

--孵化  start--
local hatchBtnTB = {}
local eggpos = -1
local eggid = -1
local hatchBtnFont = {}
--孵化  end--

function init()
	--local shop = _G.ShopManager():getShop(mShopType);
	local rootNode = this:getLayout();
	local layer = _G.UIManager():getUIViewByName("Item_shangdian"):getLayout():findChildByName("itemlayout");
	shangdianItem = _G.CTypeCast:cast_Layout(layer);

	hatchBtnFont[1] = {"20486", "20487"}
	hatchBtnFont[2] = {"20488", "20489"}
	hatchBtnFont[3] = {"20490", "20491"}

	shandian_back_Btn = _G.CTypeCast:findButton(rootNode, "shandian_back_Btn");
	shandian_refresh = _G.CTypeCast:findButton(rootNode, "shandian_refresh");
	shangdian_refresh_icon = _G.CTypeCast:findImageView(rootNode, "shangdian_refresh_icon");
	manorPower = _G.CTypeCast:findLayout(rootNode, "manorPower");
	manorPower_icon = _G.CTypeCast:findImageView(rootNode, "manorPower_icon");
	manorPower_num = _G.CTypeCast:findText(rootNode, "manorPower_num"); 
	peacehz = _G.CTypeCast:findLayout(rootNode, "peacehz");
	peacehz_icon = _G.CTypeCast:findImageView(rootNode, "peacehz_icon");
	peacehz_num = _G.CTypeCast:findText(rootNode, "peacehz_num"); 
	zuanshi = _G.CTypeCast:findLayout(rootNode, "zuanshi");
	zuanshi_icon = _G.CTypeCast:findImageView(rootNode, "zuanshi_icon");
	shangdian_zuanshi_num = _G.CTypeCast:findText(rootNode, "shangdian_zuanshi_num");
	yinxionghuizhang = _G.CTypeCast:findLayout(rootNode, "yinxionghuizhang");
	yxhz_icon = _G.CTypeCast:findImageView(rootNode, "yxhz_icon");
	shangdian_yxhz_num = _G.CTypeCast:findText(rootNode, "shangdian_yxhz_num");
	jumpto_reduce = _G.CTypeCast:findButton(rootNode, "jumpto_reduce");
	huizhang = _G.CTypeCast:findLayout(rootNode, "huizhang");
	hz_icon = _G.CTypeCast:findImageView(rootNode, "hz_icon");
	shangdian_hz_num = _G.CTypeCast:findText(rootNode, "shangdian_hz_num");
	jinbi = _G.CTypeCast:findLayout(rootNode, "jinbi");
	jinbi_icon = _G.CTypeCast:findImageView(rootNode, "jinbi_icon");
	shangdian_jinbi_num =  _G.CTypeCast:findText(rootNode, "shangdian_jinbi_num");
	mysterious_refreshTime = _G.CTypeCast:findTextBMFont(rootNode, "mysterious_refreshTime");
	refresh_time = _G.CTypeCast:findImageView(rootNode, "refresh_time");
	shandian_hz_Btn = _G.CTypeCast:findButton(rootNode, "shandian_hz_Btn");
	shandian_hz_Btn_icon = _G.CTypeCast:findImageView(rootNode, "shandian_hz_Btn_icon");
	shandian_smjs_Btn = _G.CTypeCast:findButton(rootNode, "shandian_smjs_Btn");
	shandian_smjs_Btn_icon = _G.CTypeCast:findImageView(rootNode, "shandian_smjs_Btn_icon");
	shandian_normal_Btn = _G.CTypeCast:findButton(rootNode, "shandian_normal_Btn");
	shandian_normal_Btn_icon = _G.CTypeCast:findImageView(rootNode, "shandian_normal_Btn_icon");
	shandian_sk_Btn_icon = _G.CTypeCast:findImageView(rootNode, "shandian_sk_Btn_icon");
	shandian_sk_Btn = _G.CTypeCast:findButton(rootNode, "shandian_sk_Btn");
	shandian_Btn_Bar = _G.CTypeCast:findImageView(rootNode, "shandian_Btn_Bar");
	hatchBtnLayout = _G.CTypeCast:findImageView(rootNode, "hatchBtnLayout");

	for i=1,3 do
		hatchBtnTB[i] = {}
		hatchBtnTB[i].Btn = _G.CTypeCast:findButton(rootNode, "hatchBtn_"..i);
		hatchBtnTB[i].Txt = _G.CTypeCast:findImageView(rootNode, "tabBtnTxt_"..i);
	end

	refresh_dialog_img = _G.CTypeCast:findImageView(rootNode, "refresh_dialog_img");
	shandian_list = _G.CTypeCast:findListView(rootNode, "shandian_list");
	jifen = _G.CTypeCast:findLayout(rootNode, "jifen");
	shangdian_jifen_num = _G.CTypeCast:findText(rootNode, "shangdian_jifen_num");
	
	rightLayoutTab[1] = shandian_Btn_Bar
	rightLayoutTab[2] = hatchBtnLayout

end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)
	if _ue == _G.UE_SHOW then
		_G.print("---_arg0--", _arg0)
		hatchBtnLayout:setVisible(false)
		if _arg0 == 2 then 
			_G.print("i am kuafujingjichang shop");		
			showType = _arg0
			local msg = "shop:open:"..showType;
			_G.CPacketManager:sendC2SCmd(msg);
			mysterious_refreshTime:setVisible(true)
			refresh_time:setVisible(true)
			refresh_dialog_img:setVisible(true)
			shandian_Btn_Bar:setVisible(false)
			shangdian_refresh_icon:setVisible(false)
			jinbi:setVisible(false)
			jifen:setVisible(false)
			peacehz:setVisible(false);
			yinxionghuizhang:setVisible(false)
			huizhang:setVisible(false)
			manorPower:setVisible(false)
			zuanshi_icon:loadTexture("5264")
			arenapoint = _G.UserManager():getArenaPoint()
			_G.print("arenapoint........."..arenapoint)
			shangdian_zuanshi_num:setText(arenapoint)
			isfirstopen = true;
			--this:show();
		elseif _arg0 == 1 then
			peacehz:setVisible(false);	
			manorPower:setVisible(false)
			jifen:setVisible(false)
			onClick(shandian_normal_Btn)
			--this:show();
		elseif _arg0 == 8 then
			manorPower:setVisible(false)
			shandian_Btn_Bar:setVisible(false);
			jinbi:setVisible(false)
			peacehz:setVisible(false);
			yinxionghuizhang:setVisible(false)
			shangdian_refresh_icon:setVisible(false)
			refresh_dialog_img:setVisible(false)
			jifen:setVisible(false)
			onClick(shandian_hz_Btn)
		--	this:show();	
		elseif _arg0 == 4 then 
			_G.print("i am union shop");
		--	this:show();
			showType = _arg0
			local msg = "shop:open:"..showType;
			_G.CPacketManager:sendC2SCmd(msg);
			mysterious_refreshTime:setVisible(true)
			refresh_time:setVisible(true)
			refresh_dialog_img:setVisible(true)
			shandian_Btn_Bar:setVisible(false)
			shangdian_refresh_icon:setVisible(true)
			jinbi:setVisible(false)
			peacehz:setVisible(false);
			yinxionghuizhang:setVisible(false)
			manorPower:setVisible(false)
			huizhang:setVisible(false)
			jifen:setVisible(false)
			local costcoinid = "8772"
			local costcoinicon = _G.ItemTable():getItemById(costcoinid).photoId;
			zuanshi_icon:loadTexture(costcoinicon)
			unionrmb = _G.UserManager():getUnionRmb()
			_G.print("unionrmb........."..unionrmb)
			shangdian_zuanshi_num:setText(unionrmb)
			isfirstopen = true;

		elseif _arg0 == 9 then                                      --虚空商店
			_G.print("i am shabake's shop");
		--	this:show();
			showType = _arg0
			local msg = "shop:open:"..showType;
			_G.CPacketManager:sendC2SCmd(msg);
			shandian_Btn_Bar:setVisible(false)
			mysterious_refreshTime:setVisible(true)
			refresh_time:setVisible(true)
			refresh_dialog_img:setVisible(true)
			shandian_Btn_Bar:setVisible(false)
			shangdian_refresh_icon:setVisible(true)
			jinbi:setVisible(false)
			peacehz:setVisible(false);
			yinxionghuizhang:setVisible(false)
			huizhang:setVisible(false)
			manorPower:setVisible(true)
			jifen:setVisible(false)
			m_rmb = _G.UserManager():getRmb();
			shangdian_zuanshi_num:setText(m_rmb);
			manorpower = _G.UserManager():getManorIntegral()
			_G.print("manorpower........."..manorpower)
			manorPower_num:setText(manorpower)
			isfirstopen = true;	
		elseif _arg0 == 10 then 
			_G.print("i am shijieboss shop");
		--	this:show();
			showType = _arg0
			local msg = "shop:open:"..showType;
			_G.CPacketManager:sendC2SCmd(msg);
			mysterious_refreshTime:setVisible(true)
			refresh_time:setVisible(true)
			refresh_dialog_img:setVisible(true)
			shandian_Btn_Bar:setVisible(false)
			shangdian_refresh_icon:setVisible(true)
			jinbi:setVisible(false)
			peacehz:setVisible(true);
			yinxionghuizhang:setVisible(false)
			manorPower:setVisible(false)
			huizhang:setVisible(false)
			jifen:setVisible(false)
			local costcoinid = "8961"                    --和平勋章
			local costcoinicon = _G.ItemTable():getItemById(costcoinid).photoId;
			peacehz_icon:loadTexture(costcoinicon)
			zuanshi_icon:loadTexture("5030")
			peaceMedal = _G.UserManager():getPeaceMedal()
			_G.print("peaceMedal........."..peaceMedal)
			peacehz_num:setText(peaceMedal)
			m_rmb = _G.UserManager():getRmb();
			shangdian_zuanshi_num:setText(m_rmb);
			isfirstopen = true;	

		elseif _arg0 == 11 then
			showType = _arg0;	
			local msg = "shop:open:"..showType;
			_G.CPacketManager:sendC2SCmd(msg);
			shandian_Btn_Bar:setVisible(false)
			jinbi:setVisible(true)
			peacehz:setVisible(false);
			yinxionghuizhang:setVisible(false)
			manorPower:setVisible(false)
			huizhang:setVisible(false)
			zuanshi:setVisible(false)
			jifen:setVisible(false)
			shangdian_refresh_icon:setVisible(false)
			refresh_dialog_img:setVisible(false)
			jinbi_icon:loadTexture("5612");
			local tansuoScore = _G.UserManager():getTansuoScore();
			shangdian_jinbi_num:setString(tansuoScore);
			isfirstopen = true;
		elseif _arg0 == 12 then 
			_G.print("i am yuzhouwudaohui shop");
		--	this:show();
			showType = _arg0
			local msg = "shop:open:"..showType;
			_G.CPacketManager:sendC2SCmd(msg);
			mysterious_refreshTime:setVisible(false)
			refresh_time:setVisible(false)
			refresh_dialog_img:setVisible(false)
			shandian_Btn_Bar:setVisible(false)
			shangdian_refresh_icon:setVisible(false)
			jinbi:setVisible(false)
			peacehz:setVisible(true);
			yinxionghuizhang:setVisible(false)
			zuanshi:setVisible(false)
			manorPower:setVisible(false)
			huizhang:setVisible(false)
			jifen:setVisible(false)
			local costcoinid = "8961"                    --和平勋章
			local costcoinicon = 30046 --_G.ItemTable():getItemById(costcoinid).photoId;
			peacehz_icon:loadTexture(costcoinicon)
			zuanshi_icon:loadTexture("5030")
			peacehz_icon:setScale(0.3)
			peacehz_num:setText(0)
			--[[
			local mMoney = 0;
			_G.BagManager():calculateAllItem(_G.ITEM_TYPE_CONSUME)
			local size = _G.BagManager():getItemByTypeSize();
			for i=0,size-1 do
				local itemSt = _G.BagManager():getItemByIndex(i);--获取背包列表中的物品信息	
				local itemBase = itemSt.baseData           --获取物品基础属性
				local itemId = itemBase.id;
				if itemId == 8165 then -- -- 是万能卡		
					mMoney = mMoney + itemSt.num;
					--break;
				end			
			end

			peacehz_num:setText(mMoney)
			]]
			isfirstopen = true
			local msg = "pvp:universePvp:coin"; --获取万能片数量
			_G.CPacketManager:sendC2SCmd(msg);
		elseif _arg0 == 13 then 
			showType = 13
			local msg = "shop:open:"..showType
			_G.CPacketManager:sendC2SCmd(msg)
			jinbi:setVisible(false)
			yinxionghuizhang:setVisible(false)
			huizhang:setVisible(false)
			refresh_dialog_img:setVisible(false)
			shangdian_refresh_icon:setVisible(false)
			shandian_Btn_Bar:setVisible(false)
			zuanshi:setVisible(false)
			manorPower:setVisible(false)
			peacehz:setVisible(false)
			jifen:setVisible(true)
			--this:show();
		elseif _arg0 == 14 or _arg0 == 15 or _arg0 == 16 then 
			--孵化商店	
			m_rmb = _G.UserManager():getRmb();
			shangdian_zuanshi_num:setText(m_rmb);
			refresh_dialog_img:setVisible(false)
			shandian_refresh:setVisible(false)
			hatchBtnLayout:setVisible(true)
			shandian_Btn_Bar:setVisible(false)
			jinbi:setVisible(false)
			yinxionghuizhang:setVisible(false)
			huizhang:setVisible(false)
			refresh_dialog_img:setVisible(false)
			shangdian_refresh_icon:setVisible(false)
			zuanshi:setVisible(true)
			manorPower:setVisible(false)
			peacehz:setVisible(false)
			jifen:setVisible(false)
			isfirstopen = true;
			onClickHatchBtn(_arg0 - 13)
			this:show()
		elseif _arg0 == 7 then
			jinbi:setVisible(false)
			huizhang:setVisible(false)
			yinxionghuizhang:setVisible(false)
			peacehz:setVisible(false)
			manorPower:setVisible(false)
			jifen:setVisible(false)
			onClick(shandian_sk_Btn)
		else	
			showType = 5;
			local msg = "shop:open:"..showType;
			_G.CPacketManager:sendC2SCmd(msg);
			jinbi:setVisible(false)
			yinxionghuizhang:setVisible(false)
			huizhang:setVisible(true)
			mysterious_refreshTime:setVisible(true)
			refresh_time:setVisible(true)
			refresh_dialog_img:setVisible(true)
			shandian_Btn_Bar:setVisible(true)
			zuanshi_icon:loadTexture("5030")
			shandian_normal_Btn_icon:loadTexture("8061")
			shandian_smjs_Btn_icon:loadTexture("8064")
			shandian_hz_Btn_icon:loadTexture("8065")
			shandian_normal_Btn:setEnabled(true)
			shandian_smjs_Btn:setEnabled(false)
			shandian_hz_Btn:setEnabled(true)
			manorPower:setVisible(false)
			peacehz:setVisible(false);
			jifen:setVisible(false)
			shangdian_refresh_icon:setVisible(true)
			hz_icon:loadTexture("5203")
			m_bladePoint = _G.UserManager():getBladePoint();
			shangdian_hz_num:setText(m_bladePoint);
			m_rmb = _G.UserManager():getRmb();
			shangdian_zuanshi_num:setText(m_rmb)
			--this:show();
		end	
	elseif _ue == _G.UE_HIDE then
		this:hide();
	elseif _ue == _G.UE_RECEIVE_BROADCAST then

	elseif _ue == _G.UE_UPDATE then
	--	if this:isShow() == false then 
	--		return;
	--	end
		_G.print("==============jump to this1")
		_G.print(_arg0);
		m_money = _G.UserManager():getMoney();
		m_money = _G.num_length_ctrl(m_money)
		arenapoint = _G.UserManager():getArenaPoint()
		m_bladePoint = _G.UserManager():getBladePoint();
		unionrmb = _G.UserManager():getUnionRmb()
		peaceMedal = _G.UserManager():getPeaceMedal()
		manorpower = _G.UserManager():getManorIntegral()
		if showType == 9 then
			manorPower_num:setString(manorpower)
		end	
		local tansuoScor = _G.UserManager():getTansuoScore();
		local m_rmb = _G.UserManager():getRmb();
		--shangdian_jinbi_num:setText(m_money);
		if _arg0 == "daofengbi" then
			shangdian_hz_num:setText(m_bladePoint)
		elseif _arg0 == "doushibi" then
			shangdian_zuanshi_num:setText(arenapoint);	
		elseif _arg0 == "zuanshi" then
				shangdian_zuanshi_num:setText(m_rmb)
		elseif _arg0 == "money" then
			shangdian_jinbi_num:setText(m_money);	
		elseif _arg0 == "lianmengbi" then 
			shangdian_zuanshi_num:setText(unionrmb);		
		elseif _arg0 == "peaceHz" then 
			peacehz_num:setText(peaceMedal);
		elseif _arg0 == "tansuoScore" then
			shangdian_jinbi_num:setText(tansuoScor);
		elseif _arg0 == "huizhang" then
			local nums = 0;
			_G.BagManager():calculateAllItem(_G.ITEM_TYPE_CONSUME)
			local size = _G.BagManager():getItemByTypeSize();
			for i=0,size-1 do
				local itemSt = _G.BagManager():getItemByIndex(i);--获取背包列表中的物品信息	
				local itemBase = itemSt.baseData           --获取物品基础属性
				local itemId = itemBase.id;
				if itemId == 8897 then -- -- 是英雄徽章		
					nums = nums + itemSt.num;
					--break;
				end			
			end
			_G.print("num.................."..nums);
			shangdian_yxhz_num:setText(nums)
		
		end	
	elseif _ue == _G.UE_SHOW2 then
		
			_G.print("============jump to this2")
			showType = _G.tonumber(_arg0);
			if showType == 12 then
				_G.sendC2SCmd("pvp:universePvp:coin")
			else
				shangdian_initData();
			end
			
	end

end

function onLoadJson(_result, _jsonString)
	if(_jsonString == nil) then
		return;
	end
	_G.print("shangdian jsonString:" .. _jsonString);
	local content = _G.cjson.decode(_jsonString);
	mShopJson = content;
	debrisNum = content["debris"]
	_G.print("onLoadJson  showType, debrisNum--", showType, debrisNum)
	if showType == 12 then
		peacehz_num:setText(debrisNum)
		shangdian_initData();
	elseif showType == 13 then
		local number = content["point"]
		shangdian_jifen_num:setText(number)
		-- BUG CU: dong duoi bi comment, ma `this:show()` nam TRONG `shangdian_initData`
		-- -> bam "Cua hang diem" o man Trieu Phu thi man khong bao gio mo (va khong ve
		-- hang). Cung loai bug da sua cho nhanh `else`.
		shangdian_initData();
	else
		-- BUG CU: chi type 12/13 moi init -> cac shop khac (5 = shop chinh gan Lien Minh,
		-- 1/2/4/8/9/10/11) nhan JSON nhung KHONG ve item; this:show() nam trong
		-- shangdian_initData nen man khong mo duoc ("nhan khong vao").
		shangdian_initData();
	end
end

function onClick(_sender)
	local name = _sender:getName();

	if _G.SuperTools():hasTag(name, "hatchBtn") == true then  
		local index = _G.SuperTools():getNumByWidgetName(name, "_");
		onClickHatchBtn(index)
    	return
    end

	if name == "shandian_back_Btn" then
		shandian_list:removeAllItems();
		local srcUIName = this:getUserString("SrcUIName", true);
		_G.print("srcUIName:" .. srcUIName);
		if(srcUIName ~= nil) then
			if(srcUIName == "huodong_qitiankuanghuan") then
				_G.UIManager():FireEvent(_G.UE_UPDATE_DATA, srcUIName);  --update,qitian记录点击的日和组
			elseif srcUIName == "hatch_ornament_place" then
				_G.UIManager():FireEvent2f(_G.UE_SHOW, eggid, eggpos, "hatch_ornament_place");
			elseif(srcUIName == "Item_yunyinghuodong_guaguale") then
				_G.UIManager():FireEvent1f(_G.UE_SHOW, _G.YUNYINGHUODONG_GUAGUALEPOS, "huodong_yunyinghuodong");
			else
				_G.UIManager():FireEvent(_G.UE_SHOW, srcUIName);  --战斗结束将所有ui关闭，所以这里用show，不是update
			end
		end
		--this:hide();
		
		_G.UIManager():FireEvent(_G.UE_UPDATE,"tanchu_peiyangshi_gaizao")
		_G.UIManager():FireEvent(_G.UE_UPDATE,"zhujiemian_peiyangshi")
		_G.UIManager():FireEvent(_G.UE_UPDATE,"main");
		this:close();
	elseif name == "shandian_normal_Btn" then
		isfirstopen = true;
		shandian_normal_Btn_icon:loadTexture("8062")
		shandian_smjs_Btn_icon:loadTexture("8063")
		shandian_hz_Btn_icon:loadTexture("8065")
		shandian_sk_Btn_icon:loadTexture("40049")
		shandian_normal_Btn:setEnabled(false)
		shandian_smjs_Btn:setEnabled(true)
		shandian_hz_Btn:setEnabled(true)
		shandian_sk_Btn:setEnabled(true)
		showType = 1;
		_G.print("showType......"..showType)	
		local msg = "shop:open:"..showType;
		_G.CPacketManager:sendC2SCmd(msg);
		local m_rmb = _G.UserManager():getRmb();
		m_money = _G.UserManager():getMoney();
		 m_money = _G.num_length_ctrl(m_money)
		jinbi:setVisible(true)
		huizhang:setVisible(false)
		yinxionghuizhang:setVisible(false)
		shangdian_refresh_icon:setVisible(false)
		mysterious_refreshTime:setVisible(false)
		refresh_time:setVisible(false)
		refresh_dialog_img:setVisible(false)
		hz_icon:loadTexture("5030")
		shangdian_zuanshi_num:setText(m_rmb)
		shangdian_jinbi_num:setText(m_money)
		--shangdian_initData()
	elseif name == "shandian_smjs_Btn" then
		shandian_normal_Btn_icon:loadTexture("8061")
		shandian_smjs_Btn_icon:loadTexture("8064")
		shandian_hz_Btn_icon:loadTexture("8065")
		shandian_sk_Btn_icon:loadTexture("40049")
		shandian_normal_Btn:setEnabled(true)
		shandian_smjs_Btn:setEnabled(false)
		shandian_hz_Btn:setEnabled(true)
		shandian_sk_Btn:setEnabled(true)
		showType = 5;
		local msg = "shop:open:"..showType;
		_G.CPacketManager:sendC2SCmd(msg);
		jinbi:setVisible(false)
		yinxionghuizhang:setVisible(false)
		huizhang:setVisible(true)
		m_bladePoint = _G.UserManager():getBladePoint();
		shangdian_hz_num:setText(m_bladePoint)
		m_rmb = _G.UserManager():getRmb();
		shangdian_zuanshi_num:setText(m_rmb)
		hz_icon:loadTexture("5203")
		shangdian_refresh_icon:setVisible(true)
		mysterious_refreshTime:setVisible(true)
		refresh_time:setVisible(true)
		shandian_list:removeAllItems();
		refresh_dialog_img:setVisible(true)
		--shangdian_initData()
	elseif name == "shandian_hz_Btn" then
		isfirstopen = true;
		shandian_normal_Btn_icon:loadTexture("8061")
		shandian_smjs_Btn_icon:loadTexture("8063")
		shandian_hz_Btn_icon:loadTexture("8066")
		shandian_sk_Btn_icon:loadTexture("40049")
		shandian_normal_Btn:setEnabled(true)
		shandian_smjs_Btn:setEnabled(true)
		shandian_hz_Btn:setEnabled(false)	
		shandian_sk_Btn:setEnabled(true)	
		showType = 8;
		local msg = "shop:open:"..showType;
		_G.CPacketManager:sendC2SCmd(msg);
		jinbi:setVisible(false)
		huizhang:setVisible(false)
		yinxionghuizhang:setVisible(true)
		hz_icon:loadTexture("5087")	
		shangdian_refresh_icon:setVisible(false)
		refresh_dialog_img:setVisible(false)
		shandian_list:removeAllItems();	
		m_rmb = _G.UserManager():getRmb();
		shangdian_zuanshi_num:setText(m_rmb)
		local nums = 0;
		_G.BagManager():calculateAllItem(_G.ITEM_TYPE_CONSUME)
		local size = _G.BagManager():getItemByTypeSize();
		for i=0,size-1 do
			local itemSt = _G.BagManager():getItemByIndex(i);--获取背包列表中的物品信息	
			local itemBase = itemSt.baseData           --获取物品基础属性
			local itemId = itemBase.id;
			if itemId == 8897 then -- -- 是英雄徽章		
				nums = nums + itemSt.num;
				--break;
			end			
		end
		shangdian_yxhz_num:setText(nums)                       --没有英雄徽章id，先把它数量设为0
		--shangdian_initData()
	elseif name == "shandian_refresh" then 
		local msg = "shop:refresh:"..showType;
		_G.CPacketManager:sendC2SCmd(msg);	
		_G.print("refresh")		
	elseif name == "jumpto_reduce" then
			_G.UIManager():FireEvent1s(_G.UE_SHOW,"open", "zhujiemian_ronglu_fenjie");
	elseif name == "shandian_sk_Btn" then
		shandian_normal_Btn_icon:loadTexture("8061")
		shandian_smjs_Btn_icon:loadTexture("8063")
		shandian_hz_Btn_icon:loadTexture("8065")
		shandian_sk_Btn_icon:loadTexture("40048")
		shandian_normal_Btn:setEnabled(true)
		shandian_smjs_Btn:setEnabled(true)
		shandian_hz_Btn:setEnabled(true)
		shandian_sk_Btn:setEnabled(false)
		showType = 7;
		local msg = "shop:open:"..showType;
		_G.CPacketManager:sendC2SCmd(msg);
		jinbi:setVisible(false)
		yinxionghuizhang:setVisible(false)
		huizhang:setVisible(false)
		m_rmb = _G.UserManager():getRmb();
		shangdian_zuanshi_num:setText(m_rmb)
		shangdian_refresh_icon:setVisible(true)
		mysterious_refreshTime:setVisible(true)
		refresh_time:setVisible(true)
		shandian_list:removeAllItems();
		refresh_dialog_img:setVisible(true)
	end	

end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	--_sender 对应list , _touchSender 对应点中的控件 
	local name = _sender:getName();
	_G.print("-------------------------"..name)
	if name == "shandian_list" then
		selectItem(_curIndex);
		Buy_onClick( _sender, _curIndex, _touchSender);
	end
end

function Buy_onClick( _sender , _curIndex , _touchSender)
	
	local _curId = shandian_list:getItem(_curIndex);
	local MyIndex =_touchSender:getUserString("MyIndex");
	local index = _curIndex*3+MyIndex;
	_G.print("index, shopType:  ", index, shopType);
	_G.print("goodsId[i]:  "..goodsId[index]);
	if shopType == 5  or shopType == 2 or shopType == 4 or shopType == 10  or shopType == 9 or shopType == 12 then 
		_G.print("canbuy............"..itemNum[index])
		if itemNum[index] > 0 then 
			if shopType == 12 then
				_G.UIManager():FireEvent3f(_G.UE_SHOW, shopType,goodsId[index],debrisNum,"tanchu_goumai_duoge");
			return
		end
			_G.UIManager():FireEvent2f(_G.UE_SHOW, shopType,goodsId[index],"tanchu_goumai_duoge");
		end
	elseif 	shopType == 1 or shopType == 8 or shopType == 11 or shopType == 12 or shopType == 13 or shopType == 7 or shopType == 14 or shopType == 15 or shopType == 16 then   --徽章商店也改成可无限购买
		_G.UIManager():FireEvent2f(_G.UE_SHOW, shopType,goodsId[index],"tanchu_goumai_duoge");
	end	
end		

function selectItem(_row)
	if _row >= shandian_list:getItemCount() or _row < 0 then
		return;
	end
	local item = shandian_list:getItem(_row);
--    renwu_itemicon =_G.CTypeCast:findImageView(item, "renwu_itemicon");
	
end

-- Fallback: doc THANG JSON server (C# CShopManager co the chua parse push shop).
local function shop_from_json(content)
	local items = content["items"] or {};
	local function item_at(_, i)
		local it = items[i + 1];
		if it == nil then return nil end
		return {
			getGoodsId = function() return it.goodsId end,
			getItemId = function() return it.itemId end,
			getNum = function() return it.num end,
			getPrice = function() return it.price end,
			getCostType = function() return it.costType end,
			getShowNum = function() return it.showNum end,
			getShopType = function() return it.shopType or content["type"] or showType end,
		};
	end
	return {
		getShopType = function() return content["type"] or showType end,
		getItemSize = function() return #items end,
		getItem = function(_, i) return item_at(_, i) end,
		getRefreshTime = function() return content["refreshTime"] or "" end,
		getLeftTime = function() return content["leftTime"] or 0 end,
	};
end

function shangdian_initData()
	local shop = _G.ShopManager():getShop(showType);
	if (shop == nil or shop:getItemSize() == 0) and mShopJson ~= nil then
		shop = shop_from_json(mShopJson);	-- dung JSON server truc tiep
	end
	if shop == nil then return end
	_G.print(shop)
	shopType = shop:getShopType();
	_G.print("shopType...."..shopType)
	local itemSize = shop:getItemSize();
	_G.print("itemSize...."..itemSize)
	local refreshTime = shop:getRefreshTime();
	refreshTime = _G.string.sub(refreshTime,6);
	shandian_list:removeAllItems();
	if shopType == 8 or shopType == 2 or shopType == 1 then 
		if isfirstopen == true then
			shandian_list:jumpToTop();
			isfirstopen = false;
		end			
	else 
		shandian_list:jumpToTop();
	end	
	for i = 0,itemSize-1 do 
		 itemData[i] = shop:getItem(i);
		 goodsId[i] = itemData[i]:getGoodsId();
		 itemId[i] = itemData[i]:getItemId();
		 itemNum[i] = itemData[i]:getNum();
		 itemPrice[i] = itemData[i]:getPrice();
		 itemCostType[i] = itemData[i]:getCostType();
		 _G.print("itemCostType:"..itemCostType[i])
		 
		 showNum[i] = itemData[i]:getShowNum();	
		 _G.print("showNum======="..showNum[i])
		 itemShopType[i] = itemData[i]:getShopType();
		 itemBase[i] = _G.ItemTable():getItemById(itemId[i])
		 photoId[i] = itemBase[i].photoId
		 starLv[i] = itemBase[i].startLv;
		 kuangId[i] = _G.getPinjieColor(starLv[i]);
		 bgId[i] = _G.getPinjieBackground(starLv[i]);
		 name[i] = itemBase[i].name
	end	
		mysterious_refreshTime:setText(refreshTime);
	for i = 0, itemSize-1  do
		--local newLayout = shangdianItem:clone();
			local row = i / 3;
			local col = _G.SuperTools():rem(i, 3);
			local needItem = nil;
			local newLayout = nil;
			if col == 0 then
			    newLayout =  _G.SuperTools():buildArrangeLayout(shangdianItem,3,1);
				shandian_list:pushBackCustomItem(newLayout);	
				newLayout:setUserString("qiandaoid", ""..i);				
				needItem = newLayout:getChildByName("0");
			else
				needItem = shandian_list:getItem(row):getChildByName(""..col);
				needItem:setVisible(true);
			end	
			shangdian_item_price = _G.CTypeCast:findTextBMFont(needItem, "shangdian_item_price");
			shangdian_item_name = _G.CTypeCast:findText(needItem, "shangdian_item_name");
			shangdian_item_icon = _G.CTypeCast:findImageView(needItem, "shangdian_item_icon");
			shangdian_item_bg = _G.CTypeCast:findImageView(needItem, "shangdian_item_bg");
			shangdian_item_kuang = _G.CTypeCast:findImageView(needItem, "shangdian_item_kuang");
			shangdian_item_costicon = _G.CTypeCast:findImageView(needItem, "shangdian_item_costicon");
			goods_nums = _G.CTypeCast:findTextBMFont(needItem, "goods_nums");
			soldOut = _G.CTypeCast:findImageView(needItem, "soldOut");
			shandian_buy_Btn = _G.CTypeCast:findButton(needItem, "shandian_buy_Btn");
			if showNum[i] == 1 or showNum[i] == -1 then 
				goods_nums:setVisible(false);
			else
				goods_nums:setText("x"..showNum[i]);
				itemPrice[i] = itemPrice[i]*showNum[i];
			end	
			if shopType == 5  or shopType == 2 or shopType == 4 or shopType == 10 or shopType == 9 or shopType == 12 then
				if itemNum[i] <=0 then
					_G.SuperTools():batchSetColor(needItem,  _G.Color3B.GRAY);
					soldOut:setVisible(true)
					shandian_buy_Btn:setVisible(false)
				end	
			end	
			if itemCostType[i] == 1 then
		 		shangdian_item_costicon:loadTexture("5044");
		 		
		 		local m_money = _G.UserManager():getMoney();
		 		if itemPrice[i] > m_money then
		 			shangdian_item_price:setColor(_G.Color3B.RED)
		 		end	
		 	elseif itemCostType[i] == 2 then
		 		local m_rmb = _G.UserManager():getRmb();
		 		if itemPrice[i] > m_rmb then
		 			shangdian_item_price:setColor(_G.Color3B.RED)
		 		end
		 		shangdian_item_costicon:loadTexture("5030");
		 	elseif itemCostType[i] == 4 then
		 		local m_bladePoint = _G.UserManager():getBladePoint();
		 		if itemPrice[i] > m_bladePoint then
		 			shangdian_item_price:setColor(_G.Color3B.RED)
		 		end
		 		shangdian_item_costicon:loadTexture("5203");
		 	elseif 	itemCostType[i] == 3 then                 --跨服竞技场的货币，斗士币
		 		local arenapoint = _G.UserManager():getArenaPoint()
		 		if itemPrice[i] > arenapoint then
		 			shangdian_item_price:setColor(_G.Color3B.RED)
		 		end
		 		shangdian_item_costicon:loadTexture("5264");
		 	elseif 	itemCostType[i] == 5 then                 --联盟币
		 		local unionrmb = _G.UserManager():getUnionRmb()
		 		if itemPrice[i] > unionrmb then
		 			shangdian_item_price:setColor(_G.Color3B.RED)
		 		end
		 		shangdian_item_costicon:loadTexture("5286");
		 	elseif itemCostType[i] == 8 then
		 		local manorpower = _G.UserManager():getManorIntegral()
		 		if itemPrice[i] > manorpower then 
		 			shangdian_item_price:setColor(_G.Color3B.RED)
		 		end
		 		shangdian_item_costicon:loadTexture("5263");
	 		elseif itemCostType[i] == 9 then
	 			local nums = 0;
				_G.BagManager():calculateAllItem(_G.ITEM_TYPE_CONSUME)
				local size = _G.BagManager():getItemByTypeSize();
				for i=0,size-1 do
					local itemSt = _G.BagManager():getItemByIndex(i);--获取背包列表中的物品信息	
					local itemBase = itemSt.baseData           --获取物品基础属性
					local itemId = itemBase.id;
					if itemId == 8897 then -- -- 是英雄徽章		
						nums = nums + itemSt.num;
						--break;
					end			
				end
	 			if itemPrice[i] > nums then
		 			shangdian_item_price:setColor(_G.Color3B.RED)
		 		end
	 			shangdian_item_costicon:loadTexture("5087");		

	 		elseif 	itemCostType[i] == 10 then                 --和平勋章
		 		local peaceMedal = _G.UserManager():getPeaceMedal()
		 		if itemPrice[i] > peaceMedal then
		 			shangdian_item_price:setColor(_G.Color3B.RED)
		 		end
		 		shangdian_item_costicon:loadTexture("5510");	

		 	elseif	itemCostType[i] == 11 then                 --星球探索积分
		 		local tansuoScore = _G.UserManager():getTansuoScore()
		 		if itemPrice[i] > tansuoScore then
		 			shangdian_item_price:setColor(_G.Color3B.RED)
		 		end
		 		shangdian_item_costicon:loadTexture("5612");
		 	elseif	itemCostType[i] == 12 then                 --宇宙武道会
		 		shangdian_item_costicon:loadTexture("30046");
				shangdian_item_costicon:setScale(0.3)
				
			--[[
				local mMoney = 0;
				_G.BagManager():calculateAllItem(_G.ITEM_TYPE_CONSUME)
				local size = _G.BagManager():getItemByTypeSize();
				for i=0,size-1 do
					local itemSt = _G.BagManager():getItemByIndex(i);--获取背包列表中的物品信息	
					local itemBase = itemSt.baseData           --获取物品基础属性
					local itemId = itemBase.id;
					if itemId == 8165 then -- -- 是万能卡		
						mMoney = mMoney + itemSt.num;
					--break;
					end			
				end
				if itemPrice[i] > mMoney then
		 			shangdian_item_price:setColor(_G.Color3B.RED)
		 		end
				peacehz_num:setText(mMoney)
			]]	
				if itemPrice[i] > debrisNum then
		 			shangdian_item_price:setColor(_G.Color3B.RED)
				end
				--_G.sendC2SCmd("pvp:universePvp:coin")
			elseif itemCostType[i] == 13 then
		 		shangdian_item_costicon:loadTexture("30076");
		 		shangdian_item_costicon:setScale(0.6)
		 	end
			shangdian_item_name:setText(name[i])
			_G.print("photoId[i]........"..photoId[i])
			shangdian_item_icon:loadTexture(photoId[i]);
			shangdian_item_bg:loadTexture(bgId[i])
			shangdian_item_kuang:loadTexture(kuangId[i])
			shangdian_item_price:setText(itemPrice[i])
			this:show();
	end		
end	

--action回调接口
function ActionTimeLine_onFinished(_animationName, _key)
	_G.IphoneXHandleRight(rightLayoutTab)
end

function onClickHatchBtn(idx)
	_G.print("--onClickHatchBtn---idx-----", idx)
	for k,v in _G.pairs(hatchBtnTB) do
		v.Btn:setEnabled(k ~= idx);
		if k == idx then
			v.Txt:loadTexture(hatchBtnFont[k][1])
		else
			v.Txt:loadTexture(hatchBtnFont[k][2])
		end
	end

	if idx == 1 then
		showType = 14;
	elseif idx == 2 then
		showType = 15;
	elseif idx == 3 then
		showType = 16;
	end
	local msg = "shop:open:"..showType;
	_G.CPacketManager:sendC2SCmd(msg);
end
