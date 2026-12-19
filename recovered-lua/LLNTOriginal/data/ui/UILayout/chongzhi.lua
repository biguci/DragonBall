--- for zqy --！


local mMaxLv = 16;							--最高vip等级写死了 若策划修改 记得修改
local CzItemLayout = nil;
local Chongzhi_Temp_Array = {};

local goodsName = {};
local goodsPrice = {};
local goodsCardId = {};
local extraMsg = {};

local vip_tequan_bg = nil;
local currCZ_num = nil;
local nextCZ_num = nil;
local chongzhi_bar = nil;
local chongzhi_text = nil;
local needCZExp_bg = nil;
local chongzhi_list = nil;
local chongzhi_money_text = nil;
local chongzhi_zuanshi_text = nil;
local chongzhi_tl_text = nil;
local needCZExp_num = nil;

local Image_tishipai = nil;

local tabBtnTB = {}
local tabBtnImg = {}
local curType = 1  -- 1 钻石商城 2 道具商城
local chongzhi_item_timer = "chongzhi_item_timer"
local cz_item_Tips
local cz_item_countDown
local cz_zuanshi_Tips
local cz_item_countDown_time
local itemCardId = {}
local itemBuyType = {}
local itemPrice = {}

function init()
	local rootNode = this:getLayout();

	--选中，未选中
	tabBtnImg[1] = {"20520", "20521"}  
   	tabBtnImg[2] = {"20522", "20523"}

	for i=1,2 do
   		tabBtnTB[i] = {}
   		tabBtnTB[i].Btn = _G.CTypeCast:findButton(rootNode, "shopTabBtn_"..i);
   		tabBtnTB[i].BtnTxt = _G.CTypeCast:findImageView(rootNode, "shopTabBtnText_"..i);
   	end
   	
	local layer = _G.UIManager():getUIViewByName("Item_chongzhi"):getLayout():findChildByName("itemLayout");
	CzItemLayout = _G.CTypeCast:cast_Layout(layer);
   
	vip_tequan_bg = _G.CTypeCast:findImageView(rootNode, "vip_tequan_bg");
	currCZ_num = _G.CTypeCast:findTextBMFont(rootNode, "currCZ_num");
	nextCZ_num = _G.CTypeCast:findTextBMFont(rootNode, "nextCZ_num");
	chongzhi_bar = _G.CTypeCast:findLoadingBar(rootNode, "chongzhi_bar");
	chongzhi_text = _G.CTypeCast:findText(rootNode, "chongzhi_text");
	needCZExp_bg = _G.CTypeCast:findImageView(rootNode, "needCZExp_bg");
	chongzhi_list = _G.CTypeCast:findListView(rootNode, "chongzhi_list");
	chongzhi_money_text = _G.CTypeCast:findText(rootNode, "chongzhi_money_text");
	chongzhi_zuanshi_text = _G.CTypeCast:findText(rootNode, "chongzhi_zuanshi_text");
	chongzhi_tl_text = _G.CTypeCast:findText(rootNode, "chongzhi_tl_text");
	needCZExp_num= _G.CTypeCast:findText(rootNode, "needCZExp_num");
	chingzhi_tips_txt1 = _G.CTypeCast:findText(rootNode, "chingzhi_tips_txt1");
	chingzhi_tips_txt2 = _G.CTypeCast:findText(rootNode, "chingzhi_tips_txt2");

	chingzhi_tips_txt1:setString(_G.TextManager():getText("recharge_more"));
	chingzhi_tips_txt2:setString(_G.TextManager():getText("can_be"));

	Image_tishipai = _G.CTypeCast:findImageView(rootNode, "Image_tishipai");
	desc_text = _G.CTypeCast:findText(rootNode, "desc_text");
	newdesc_text = _G.RichText:create(desc_text);
	newdesc_text:setString(_G.TextManager():getText("huodong_tips3"));
	--ios送审屏蔽 vip进度条、特权
	if _G.ConfigManager():getResType() == 1 then
		vip_tequan_bg:setVisible(false);
	end

	cz_item_Tips = _G.CTypeCast:findText(rootNode, "cz_item_Tips");
	cz_item_countDown = _G.CTypeCast:findText(rootNode, "cz_item_countDown");
	cz_zuanshi_Tips = _G.CTypeCast:findImageView(rootNode, "cz_zuanshi_Tips");
	cz_item_countDown_time = _G.CTypeCast:findText(rootNode, "cz_item_countDown_time");

	cz_item_Tips:setString(_G.TextManager():getText("shop_buyGiftTip"));
	cz_item_countDown:setString(_G.TextManager():getText("chongzhi_item_refresh"));
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)
	if _ue == _G.UE_SHOW then
		if _arg0 ~= nil then
			curType = _arg0
		else
			curType = 1
		end	
		_G.print("-----curType-----", curType)
		onClickTabBtn(curType)
	elseif _ue == _G.UE_HIDE then
		this:hide();
	elseif _ue == _G.UE_RECEIVE_BROADCAST then
		
	elseif(_ue == _G.UE_UPDATE) then
		initData();
	end

end

function onLoadJson(_result, _jsonString)
	local content =_G.cjson.decode(_jsonString);
	_G.print("--- chongzhi_onLoadJson - ".._jsonString);

	initData();
	
	local content =_G.cjson.decode(_jsonString);
	local type1 = content["resp"]
	if type1 == 1 then
		--道具商城
		item_data_deal(_jsonString );
	else
		chongzhi_data_deal(_jsonString );
	end
	
	if this:isShow() == false then
		this:show();
	end
	
	_G.UIManager():FireEvent(_G.UE_HIDE, "tequan");
end

function initData()
	-- body
	chongzhi_bar_update();

	local currVip = _G.UserManager():getVipLv()
	local currExp = _G.UserManager():getVipExp()
	local nextVip = currVip + 1;

	if currVip >= mMaxLv then
		currCZ_num:setText("VIP"..currVip);
		nextCZ_num:setText("VIP"..nextVip-1);
	else
		currCZ_num:setText("VIP"..currVip);
		nextCZ_num:setText("VIP"..nextVip);
	end

	local viptable ;
	local upgradeExp ;
	if currVip >= mMaxLv then 											--若使用最高等级读取VIP表 会报错

	else
		viptable =  _G.VipTable():getItemById(nextVip);
		upgradeExp = viptable.upgradeExp;	
		_G.print("--- upgradeExp:"..upgradeExp.."--- currExp:"..mMaxLv);
	end

	-- 进度条
	if currVip >= mMaxLv then
		local content = _G.TextManager():getText("top_viplv");	--顶级vip
		chongzhi_text:setString(""..content);
		chongzhi_bar:setPercent(100);
		needCZExp_bg:setVisible(false);
	else
		needCZExp_bg:setVisible(true);
		local percentStr = currExp.."/"..upgradeExp;
		chongzhi_text:setText(""..percentStr); 
		local percet = (currExp * 100) / upgradeExp;
		chongzhi_bar:setPercent(percet);
		local needExp = upgradeExp - currExp;
		needCZExp_num:setText(""..needExp);
	end

end

function chongzhi_data_deal(_jsonString )
	-- body
	_G.print("%%%%%%%%%%  chongzhi  json %%%%%%%%%%%%%".._jsonString)
	chongzhi_list:removeAllItems();
	chongzhi_list:jumpToTop();
	local content =_G.cjson.decode(_jsonString);
	local cardTab = content["payGifts"];
    local payType = content["payType"];
	_G.print("yyyyyyyyyyyyyyyyyyyyyyyyyyyyy" .. payType);
	if payType == 0 then  Image_tishipai:setVisible(false);
	_G.print("aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa" .. payType);
	end
	if payType == 1 then  Image_tishipai:setVisible(true);
	end
	for k,v in _G.pairs(cardTab)  do
		local cardId = v["payGiftId"];
		local recommand = v["recommend"];
		local cardType = v["type"];
		local rmbPic = v["rmbPic"];
		local giftpic = v["giftPic"];	
		local pricePic = v["pricePic"];
		local price = v["price"];                                                    -- 价格
		local buyCount = v["buyCount"];                                              -- 购买次数
		local descParams = v["descParams"];
		local rmb = v["rmb"];
		local name = v["name"];
		--if cardType == 4 then  
		local multiple = v["multiple"];
       -- end 
		goodsName[k-1] = name; 						 								 -- 商品名称													
		goodsPrice[k-1] = price; 													 -- 商品价格
		goodsCardId[k-1] = cardId; 													 -- 商品id
		extraMsg[k-1] = "";	 														 -- 部分渠道需要的额外信息

		local dataTab = {};
		for j,i in _G.pairs(descParams) do
			dataTab[j] = i;
			_G.print("dataTab[" .. j .. "] = " .. i);
		end	

		local needItem = nil;
		
		local row = (k-1) / 3;                                                        -- 行
		local col = _G.SuperTools():rem(k-1, 3);                                      -- 列
		local needItem = nil;
		if col == 0 then				
			local newLayout = _G.SuperTools():buildArrangeLayout(CzItemLayout, 3, 6);
			chongzhi_list:pushBackCustomItem(newLayout);
			needItem = newLayout:getChildByName("0");
		else
			needItem = chongzhi_list:getItem(row):getChildByName(""..col);
			needItem:setVisible(true);
		end	
        local tuijianImg = _G.CTypeCast:findImageView(needItem, "tuijianImg");
		local chongzhi_tuijian = _G.CTypeCast:findImageView(needItem, "chongzhi_tuijian");
		local multiple1 = _G.CTypeCast:findTextBMFont(needItem, "multiple1");
		local chongzhi_price = _G.CTypeCast:findTextBMFont(needItem, "chongzhi_price");
		local chongzhi_rmb = _G.CTypeCast:findText(needItem, "chongzhi_rmb");
		local chongzhi_giftPic = _G.CTypeCast:findImageView(needItem, "chongzhi_giftPic");
			
		local chongzhi_cardTypeBg = _G.CTypeCast:findLayout(needItem, "chongzhi_cardTypeBg"); 
		local chongzhi_pricePicBg = _G.CTypeCast:findLayout(needItem, "chongzhi_pricePicBg"); 

		local chongzhi_cardType = _G.CTypeCast:findImageView(needItem, "chongzhi_cardType");
		local chongzhi_item_name = _G.CTypeCast:findText(needItem, "chongzhi_item_name");
		local chongzhi_Text1 = _G.CTypeCast:findText(needItem, "chongzhi_Text1");
		local chongzhi_Text2 = _G.CTypeCast:findText(needItem, "chongzhi_Text2");

		local chongzhi_rmbPic = _G.CTypeCast:findImageView(needItem, "chongzhi_rmbPic");
		local chongzhi_Text3 = _G.CTypeCast:findText(needItem, "chongzhi_Text3"); 

		local chongzhi_countdown_txt = _G.CTypeCast:findText(needItem, "chongzhi_countdown_txt"); 

		chongzhi_countdown_txt:setVisible(false)
		chongzhi_item_name:setVisible(false)

		chongzhi_price:setText("￥"..price);
		chongzhi_giftPic:loadTexture(""..giftpic);
			
		
       
		if cardType == 3 then 																	--礼包
			chongzhi_cardTypeBg:setVisible(false);
			chongzhi_pricePicBg:setVisible(true);
			chongzhi_rmbPic:loadTexture(""..rmbPic);
			chongzhi_rmb:setText(""..rmb.. _G.TextManager():getText("diamond1"));
			if pricePic == "15000" then
				chongzhi_Text3:setText(_G.TextManager():getText("recharge_double"));
			else
				chongzhi_Text3:setText(_G.TextManager():getText("give_extra")..dataTab[1]);
					if recommand == 0 then  																--是否推荐角标
		chongzhi_tuijian:setVisible(false);
		multiple1:setVisible(false);
		tuijianImg:setVisible(false);
	   else
			chongzhi_tuijian:setVisible(false);
			multiple1:setVisible(false);
			tuijianImg:setVisible(true);
			_G.print("multiple1::::::::::::::::::::::::::::::");
		end	
		
			end	
		elseif cardType == 4 then 
			chongzhi_cardTypeBg:setVisible(false);
			chongzhi_pricePicBg:setVisible(true);
			chongzhi_rmbPic:loadTexture(""..rmbPic);
			chongzhi_rmb:setText(""..rmb.. _G.TextManager():getText("diamond1"));
			if pricePic == "15000" then
				chongzhi_Text3:setText(_G.TextManager():getText("recharge_double"));
			
			else
			chongzhi_Text3:setText("");
			--	chongzhi_Text3:setText(_G.TextManager():getText("give_extra")..dataTab[1]);
			
				 if recommand == 0  then  																--是否推荐角标
			chongzhi_tuijian:setVisible(false);
			multiple1:setVisible(false);
			tuijianImg:setVisible(false);
		else
			chongzhi_tuijian:setVisible(true);
			multiple1:setText(multiple.."x");
			tuijianImg:setVisible(false);
		end
			end	
		elseif cardType == 2 then 																--永久卡  目前已除
			chongzhi_cardTypeBg:setVisible(true);
			chongzhi_pricePicBg:setVisible(false);
			chongzhi_cardType:loadTexture("15007");
			chongzhi_Text1:setText(_G.TextManager():getText2("get_everyday",dataTab[1]))
			chongzhi_Text2:setText(_G.TextManager():getText("superposition"));
			chongzhi_rmb:setText(_G.TextManager():getText("permanent_card"));
		elseif cardType == 0 then 																--月卡   目前已除
			chongzhi_cardTypeBg:setVisible(true);
			chongzhi_pricePicBg:setVisible(false);
			chongzhi_cardType:loadTexture("15006");
			chongzhi_Text1:setText(_G.TextManager():getText2("get_everyday",dataTab[1]));
			chongzhi_Text2:setText(_G.TextManager():getText2("canget_perday",dataTab[2]));
			chongzhi_rmb:setText(_G.TextManager():getText("month_card"));
		end


			
		local unionId = _G.ThirdPlatformManager():getUnionId().."";
		_G.print("unionId:"..unionId);

		--各渠道特殊处理 各种需要特殊处理在此添加
		if unionId == "91005" then                                                                      --小米渠道特殊处理 
			Chongzhi_Temp_Array[0] = {"3", "6" .. _G.TextManager():getText("package1"), "6", "longzhu1"};
			Chongzhi_Temp_Array[1] = {"4", "30" .. _G.TextManager():getText("package1"), "30", "longzhu2"};
			Chongzhi_Temp_Array[2] = {"5", "50" .. _G.TextManager():getText("package1"), "50", "longzhu3"};
			Chongzhi_Temp_Array[3] = {"6", "98" .. _G.TextManager():getText("package1"), "98", "longzhu4"};
			Chongzhi_Temp_Array[4] = {"7", "198" .. _G.TextManager():getText("package2"), "198", "longzhu5"};
			Chongzhi_Temp_Array[5] = {"8", "328" .. _G.TextManager():getText("package2"), "328", "longzhu6"};
			Chongzhi_Temp_Array[6] = {"9", "648" .. _G.TextManager():getText("package3"), "648", "longzhu7"};
			Chongzhi_Temp_Array[7] = {"10", "1298" .. _G.TextManager():getText("package3"), "1298", "longzhu8"};
		elseif unionId == "91010" then                                                                      --联想
			Chongzhi_Temp_Array[0] = {"3", "60" .. _G.TextManager():getText("diamond"), "6", "82019"};
			Chongzhi_Temp_Array[1] = {"4", "300" .. _G.TextManager():getText("diamond"), "30", "82020"};
			Chongzhi_Temp_Array[2] = {"5", "500" .. _G.TextManager():getText("diamond"), "50", "82021"};
			Chongzhi_Temp_Array[3] = {"6", "980" .. _G.TextManager():getText("diamond"), "98", "82022"};
			Chongzhi_Temp_Array[4] = {"7", "1980" .. _G.TextManager():getText("diamond"), "198", "82023"};
			Chongzhi_Temp_Array[5] = {"8", "3280" .. _G.TextManager():getText("diamond"), "328", "82024"};
			Chongzhi_Temp_Array[6] = {"9", "6480" .. _G.TextManager():getText("diamond"), "648", "82025"};
			Chongzhi_Temp_Array[7] = {"10", "12980" .. _G.TextManager():getText("diamond"), "1298", "82026"};
		elseif unionId == "91028" then                                                                       --酷派
		    Chongzhi_Temp_Array[0] = {"3", "60" .. _G.TextManager():getText("diamond"), "6", "1"};
			Chongzhi_Temp_Array[1] = {"4", "300" .. _G.TextManager():getText("diamond"), "30", "8"};
			Chongzhi_Temp_Array[2] = {"5", "500" .. _G.TextManager():getText("diamond"), "50", "2"};
			Chongzhi_Temp_Array[3] = {"6", "980" .. _G.TextManager():getText("diamond"), "98", "3"};
			Chongzhi_Temp_Array[4] = {"7", "1980" .. _G.TextManager():getText("diamond"), "198", "4"};
			Chongzhi_Temp_Array[5] = {"8", "3280" .. _G.TextManager():getText("diamond"), "328", "5"};
			Chongzhi_Temp_Array[6] = {"9", "6480" .. _G.TextManager():getText("diamond"), "648", "6"};
			Chongzhi_Temp_Array[7] = {"10", "12980" .. _G.TextManager():getText("diamond"), "1298", "7"};
		elseif unionId == "91051" then                                                                       --快用安卓
		    Chongzhi_Temp_Array[0] = {"3", "60" .. _G.TextManager():getText("diamond"), "6", "1"};
			Chongzhi_Temp_Array[1] = {"4", "300" .. _G.TextManager():getText("diamond"), "30", "2"};
			Chongzhi_Temp_Array[2] = {"5", "500" .. _G.TextManager():getText("diamond"), "50", "3"};
			Chongzhi_Temp_Array[3] = {"6", "980" .. _G.TextManager():getText("diamond"), "98", "4"};
			Chongzhi_Temp_Array[4] = {"7", "1980" .. _G.TextManager():getText("diamond"), "198", "5"};
			Chongzhi_Temp_Array[5] = {"8", "3280" .. _G.TextManager():getText("diamond"), "328", "6"};
			Chongzhi_Temp_Array[6] = {"9", "6480" .. _G.TextManager():getText("diamond"), "648", "7"};
			Chongzhi_Temp_Array[7] = {"10", "12980" .. _G.TextManager():getText("diamond"), "1298", "8"};
		elseif unionId == "91016" then                                                                       --应用汇
		    Chongzhi_Temp_Array[0] = {"3", "60" .. _G.TextManager():getText("diamond"), "6", "1"};
			Chongzhi_Temp_Array[1] = {"4", "300" .. _G.TextManager():getText("diamond"), "30", "2"};
			Chongzhi_Temp_Array[2] = {"5", "500" .. _G.TextManager():getText("diamond"), "50", "3"};
			Chongzhi_Temp_Array[3] = {"6", "980" .. _G.TextManager():getText("diamond"), "98", "4"};
			Chongzhi_Temp_Array[4] = {"7", "1980" .. _G.TextManager():getText("diamond"), "198", "5"};
			Chongzhi_Temp_Array[5] = {"8", "3280" .. _G.TextManager():getText("diamond"), "328", "6"};
			Chongzhi_Temp_Array[6] = {"9", "6480" .. _G.TextManager():getText("diamond"), "648", "7"};
			Chongzhi_Temp_Array[7] = {"10", "12980" .. _G.TextManager():getText("diamond"), "1298", "8"};
		elseif unionId == "91105" then                                                                       --搜狗
		    Chongzhi_Temp_Array[0] = {"3", "60" .. _G.TextManager():getText("diamond"), "6", "1"};
			Chongzhi_Temp_Array[1] = {"4", "300" .. _G.TextManager():getText("diamond"), "30", "2"};
			Chongzhi_Temp_Array[2] = {"5", "500" .. _G.TextManager():getText("diamond"), "50", "3"};
			Chongzhi_Temp_Array[3] = {"6", "980" .. _G.TextManager():getText("diamond"), "98", "4"};
			Chongzhi_Temp_Array[4] = {"7", "1980" .. _G.TextManager():getText("diamond"), "198", "5"};
			Chongzhi_Temp_Array[5] = {"8", "3280" .. _G.TextManager():getText("diamond"), "328", "6"};
			Chongzhi_Temp_Array[6] = {"9", "6480" .. _G.TextManager():getText("diamond"), "648", "7"};
			Chongzhi_Temp_Array[7] = {"10", "12980" .. _G.TextManager():getText("diamond"), "1298", "8"};
		elseif unionId == "91038" then                                                                       --魅族
		    Chongzhi_Temp_Array[0] = {"3", "60" .. _G.TextManager():getText("diamond"), "6", "1"};
			Chongzhi_Temp_Array[1] = {"4", "300" .. _G.TextManager():getText("diamond"), "30", "2"};
			Chongzhi_Temp_Array[2] = {"5", "500" .. _G.TextManager():getText("diamond"), "50", "3"};
			Chongzhi_Temp_Array[3] = {"6", "980" .. _G.TextManager():getText("diamond"), "98", "4"};
			Chongzhi_Temp_Array[4] = {"7", "1980" .. _G.TextManager():getText("diamond"), "198", "5"};
			Chongzhi_Temp_Array[5] = {"8", "3280" .. _G.TextManager():getText("diamond"), "328", "6"};
			Chongzhi_Temp_Array[6] = {"9", "6480" .. _G.TextManager():getText("diamond"), "648", "7"};
			Chongzhi_Temp_Array[7] = {"10", "12980" .. _G.TextManager():getText("diamond"), "1298", "8"};
		elseif unionId == "91065" then                                                                       --朋友玩
		    Chongzhi_Temp_Array[0] = {"3", "60" .. _G.TextManager():getText("diamond"), "6", "1"};
			Chongzhi_Temp_Array[1] = {"4", "300" .. _G.TextManager():getText("diamond"), "30", "2"};
			Chongzhi_Temp_Array[2] = {"5", "500" .. _G.TextManager():getText("diamond"), "50", "3"};
			Chongzhi_Temp_Array[3] = {"6", "980" .. _G.TextManager():getText("diamond"), "98", "4"};
			Chongzhi_Temp_Array[4] = {"7", "1980" .. _G.TextManager():getText("diamond"), "198", "5"};
			Chongzhi_Temp_Array[5] = {"8", "3280" .. _G.TextManager():getText("diamond"), "328", "6"};
			Chongzhi_Temp_Array[6] = {"9", "6480" .. _G.TextManager():getText("diamond"), "648", "7"};
			Chongzhi_Temp_Array[7] = {"10", "12980" .. _G.TextManager():getText("diamond"), "1298", "8"};
		elseif unionId == "91035" then                                                                       --虫虫
		    Chongzhi_Temp_Array[0] = {"3", "60" .. _G.TextManager():getText("diamond"), "6", "1"};
			Chongzhi_Temp_Array[1] = {"4", "300" .. _G.TextManager():getText("diamond"), "30", "2"};
			Chongzhi_Temp_Array[2] = {"5", "500" .. _G.TextManager():getText("diamond"), "50", "3"};
			Chongzhi_Temp_Array[3] = {"6", "980" .. _G.TextManager():getText("diamond"), "98", "4"};
			Chongzhi_Temp_Array[4] = {"7", "1980" .. _G.TextManager():getText("diamond"), "198", "5"};
			Chongzhi_Temp_Array[5] = {"8", "3280" .. _G.TextManager():getText("diamond"), "328", "6"};
			Chongzhi_Temp_Array[6] = {"9", "6480" .. _G.TextManager():getText("diamond"), "648", "7"};
			Chongzhi_Temp_Array[7] = {"10", "12980" .. _G.TextManager():getText("diamond"), "1298", "8"};
		elseif unionId == "91048" then                                                                       --悠悠村
		    Chongzhi_Temp_Array[0] = {"3", "60" .. _G.TextManager():getText("diamond"), "6", "1"};
			Chongzhi_Temp_Array[1] = {"4", "300" .. _G.TextManager():getText("diamond"), "30", "2"};
			Chongzhi_Temp_Array[2] = {"5", "500" .. _G.TextManager():getText("diamond"), "50", "3"};
			Chongzhi_Temp_Array[3] = {"6", "980" .. _G.TextManager():getText("diamond"), "98", "4"};
			Chongzhi_Temp_Array[4] = {"7", "1980" .. _G.TextManager():getText("diamond"), "198", "5"};
			Chongzhi_Temp_Array[5] = {"8", "3280" .. _G.TextManager():getText("diamond"), "328", "6"};
			Chongzhi_Temp_Array[6] = {"9", "6480" .. _G.TextManager():getText("diamond"), "648", "7"};
			Chongzhi_Temp_Array[7] = {"10", "12980" .. _G.TextManager():getText("diamond"), "1298", "8"};
		elseif unionId == "91111" then                                                                       --手盟
		    Chongzhi_Temp_Array[0] = {"3", "60" .. _G.TextManager():getText("diamond"), "6", "1"};
			Chongzhi_Temp_Array[1] = {"4", "300" .. _G.TextManager():getText("diamond"), "30", "2"};
			Chongzhi_Temp_Array[2] = {"5", "500" .. _G.TextManager():getText("diamond"), "50", "3"};
			Chongzhi_Temp_Array[3] = {"6", "980" .. _G.TextManager():getText("diamond"), "98", "4"};
			Chongzhi_Temp_Array[4] = {"7", "1980" .. _G.TextManager():getText("diamond"), "198", "5"};
			Chongzhi_Temp_Array[5] = {"8", "3280" .. _G.TextManager():getText("diamond"), "328", "6"};
			Chongzhi_Temp_Array[6] = {"9", "6480" .. _G.TextManager():getText("diamond"), "648", "7"};
			Chongzhi_Temp_Array[7] = {"10", "12980" .. _G.TextManager():getText("diamond"), "1298", "8"};
		elseif unionId == "91083" then               													     --疯趣
			Chongzhi_Temp_Array[0] = {"3", "1800" .. _G.TextManager():getText("diamond"), "6", "1"};
			Chongzhi_Temp_Array[1] = {"4", "9000" .. _G.TextManager():getText("diamond"), "30", "2"};
			Chongzhi_Temp_Array[2] = {"5", "15000" .. _G.TextManager():getText("diamond"), "50", "3"};
			Chongzhi_Temp_Array[3] = {"6", "29400" .. _G.TextManager():getText("diamond"), "98", "4"};
			Chongzhi_Temp_Array[4] = {"7", "59400" .. _G.TextManager():getText("diamond"), "198", "5"};
			Chongzhi_Temp_Array[5] = {"8", "98400" .. _G.TextManager():getText("diamond"), "328", "6"};
			Chongzhi_Temp_Array[6] = {"9", "194400" .. _G.TextManager():getText("diamond"), "648", "7"};
			Chongzhi_Temp_Array[7] = {"10", "389400" .. _G.TextManager():getText("diamond"), "1298", "8"};
		elseif unionId == "8000" or unionId == "8003" or unionId == "8006" then
			local gId = goodsCardId[k-1];
			if gId==1 then
				--extraMsg[k-1] = extraMsg[k-1]; -- vip月卡
			elseif gId==2 then
				--extraMsg[k-1] = extraMsg[k-1]; -- vip永久卡
			elseif gId==3 then
				extraMsg[k-1] = "WKDLD1"; -- 6元礼包
			elseif gId==4 then
				extraMsg[k-1] = "WKDLD2"; -- 30元礼包
			elseif gId==5 then
				extraMsg[k-1] = "WKDLD3"; -- 50元礼包
			elseif gId==6 then
				extraMsg[k-1] = "WKDLD4"; -- 98元礼包
			elseif gId==7 then
				extraMsg[k-1] = "WKDLD5"; -- 198元大礼包
			elseif gId==8 then
				extraMsg[k-1] = "WKDLD6"; -- 328元大礼包
			elseif gId==9 then
				extraMsg[k-1] = "WKDLD7"; -- 648元超级大礼包
			elseif gId==10 then
				extraMsg[k-1] = "WKDLD8"; -- 1298元超级大礼包
			end
			elseif unionId == "91209" or unionId == "-99"  then
			local gId = goodsCardId[k-1];
			if gId==1 then
				extraMsg[k-1] = "com.13yx.yzqgb.g030"; -- vip月卡
			elseif gId==2 then
				extraMsg[k-1] = "com.13yx.yzqgb.g098"; -- vip永久卡
			elseif gId==3 then
				extraMsg[k-1] = "com.13yx.yzqgb.g6"; -- 6元礼包
			elseif gId==4 then
				extraMsg[k-1] = "com.13yx.yzqgb.g30"; -- 30元礼包
			elseif gId==5 then
				extraMsg[k-1] = "com.13yx.yzqgb.g50"; -- 50元礼包
			elseif gId==6 then
				extraMsg[k-1] = "com.13yx.yzqgb.g98"; -- 98元礼包
			elseif gId==7 then
				extraMsg[k-1] = "com.13yx.yzqgb.g198"; -- 198元大礼包
			elseif gId==8 then
				extraMsg[k-1] = "com.13yx.yzqgb.g328"; -- 328元大礼包
			elseif gId==9 then
				extraMsg[k-1] = "com.13yx.yzqgb.g648"; -- 648元超级大礼包
			elseif gId==10 then
				extraMsg[k-1] = "com.13yx.yzqgb.g1298"; -- 1298元超级大礼包
				
			end
			Chongzhi_Temp_Array[k-1] = {goodsCardId[k-1],goodsName[k-1],goodsPrice[k-1],extraMsg[k-1]};
            if unionId == "8003" or unionId == "8006" then  --即拓第三方支付处理: appstore支付id # 第三方支付id
                if gId==1 then
				   --extraMsg[k-1] = extraMsg[k-1]; -- vip月卡
			    elseif gId==2 then
				   --extraMsg[k-1] = extraMsg[k-1]; -- vip永久卡
			    elseif gId==3 then
				   extraMsg[k-1] = "WKDLD1#7"; -- 6元礼包
			    elseif gId==4 then
				   extraMsg[k-1] = "WKDLD2#6"; -- 30元礼包
			    elseif gId==5 then
				   extraMsg[k-1] = "WKDLD3#5"; -- 50元礼包
			    elseif gId==6 then
				   extraMsg[k-1] = "WKDLD4#4"; -- 98元礼包
			    elseif gId==7 then
				   extraMsg[k-1] = "WKDLD5#3"; -- 198元大礼包
			    elseif gId==8 then
				   extraMsg[k-1] = "WKDLD6#2"; -- 328元大礼包
			    elseif gId==9 then
				   extraMsg[k-1] = "WKDLD7#1"; -- 648元超级大礼包
			    elseif gId==10 then
				   extraMsg[k-1] = "WKDLD8"; -- 1298元超级大礼包
			    end
             end
			Chongzhi_Temp_Array[k-1] = {goodsCardId[k-1],goodsName[k-1],goodsPrice[k-1],extraMsg[k-1]};
		elseif unionId == "8004" then
			local gId = goodsCardId[k-1];
			if gId==1 then
				--extraMsg[k-1] = extraMsg[k-1]; -- vip月卡
			elseif gId==2 then
				--extraMsg[k-1] = extraMsg[k-1]; -- vip永久卡
			elseif gId==3 then
				extraMsg[k-1] = "com.zy.qlyxz2.6"; -- 6元礼包
			elseif gId==4 then
				extraMsg[k-1] = "com.zy.qlyxz2.30"; -- 30元礼包
			elseif gId==5 then
				extraMsg[k-1] = "com.zy.qlyxz2.50"; -- 50元礼包
			elseif gId==6 then
				extraMsg[k-1] = "com.zy.qlyxz2.98"; -- 98元礼包
			elseif gId==7 then
				extraMsg[k-1] = "com.zy.qlyxz2.198"; -- 198元大礼包
			elseif gId==8 then
				extraMsg[k-1] = "com.zy.qlyxz2.328"; -- 328元大礼包
			elseif gId==9 then
				extraMsg[k-1] = "com.zy.qlyxz2.648"; -- 648元超级大礼包
			-- elseif gId==10 then
			-- 	extraMsg[k-1] = "com.zy.qlyxz.1298"; -- 1298元超级大礼包
			end
			Chongzhi_Temp_Array[k-1] = {goodsCardId[k-1],goodsName[k-1],goodsPrice[k-1],extraMsg[k-1]};
		else 																							--无需特殊处理均使用这个
			Chongzhi_Temp_Array[k-1] = {goodsCardId[k-1],goodsName[k-1],goodsPrice[k-1],extraMsg[k-1]};
		end
	end
end

function item_data_deal(_jsonString )
	-- body
	_G.print("%%%%%%%%%%  item  json %%%%%%%%%%%%%".._jsonString)
	chongzhi_list:removeAllItems();
	chongzhi_list:jumpToTop();
	itemCardId = {}
	local content =_G.cjson.decode(_jsonString);
	local cardTab = content["itemGifts"];
	local refreshTime = content["refreshTime"]; --  //当天刷新的剩余时间
	
	if refreshTime > 0 then
		_G.SuperTools():createCountDown(refreshTime / 1000, chongzhi_item_timer, _G.UE_UPDATE, this:getName(), cz_item_countDown_time);
	end
	
	for k,v in _G.pairs(cardTab)  do
		local cardId = v["giftId"]; --礼包充值id
		local name = v["giftName"];  --礼包名
		local price = v["price"]; -- 价格
		local giftpic = v["giftPic"]; --底图1
		local buyCount = v["buyCount"]; --每天限制次数 -1无限制
		local rmbPic = v["rmbPic"]; -- 礼包图标
		local resTime = v["resTime"]; -- 开放购买时间剩余毫秒  只有type =7 的时候才会下发
		local buyType = v["type"]; -- 角标类型 1推荐 2限时 3新品 4超值 5专属 6热卖 7即将上架 8过时
		local typePic = v["typePic"]; -- 角标图片id
		                                                  
		local needItem = nil;
		
		local row = (k-1) / 3;                                                        -- 行
		local col = _G.SuperTools():rem(k-1, 3);                                      -- 列
		local needItem = nil;
		if col == 0 then				
			local newLayout = _G.SuperTools():buildArrangeLayout(CzItemLayout, 3, 6);
			chongzhi_list:pushBackCustomItem(newLayout);
			needItem = newLayout:getChildByName("0");
		else
			needItem = chongzhi_list:getItem(row):getChildByName(""..col);
			needItem:setVisible(true);
		end	
        local tuijianImg = _G.CTypeCast:findImageView(needItem, "tuijianImg");
		local chongzhi_tuijian = _G.CTypeCast:findImageView(needItem, "chongzhi_tuijian");
		local multiple1 = _G.CTypeCast:findTextBMFont(needItem, "multiple1");
		local chongzhi_price = _G.CTypeCast:findTextBMFont(needItem, "chongzhi_price");
		local chongzhi_rmb = _G.CTypeCast:findText(needItem, "chongzhi_rmb");
		local chongzhi_giftPic = _G.CTypeCast:findImageView(needItem, "chongzhi_giftPic");
		local chongzhi_cardTypeBg = _G.CTypeCast:findLayout(needItem, "chongzhi_cardTypeBg"); 
		local chongzhi_pricePicBg = _G.CTypeCast:findLayout(needItem, "chongzhi_pricePicBg"); 
		local chongzhi_Text1 = _G.CTypeCast:findText(needItem, "chongzhi_Text1");
		local chongzhi_Text2 = _G.CTypeCast:findText(needItem, "chongzhi_Text2");
		local chongzhi_rmbPic = _G.CTypeCast:findImageView(needItem, "chongzhi_rmbPic");
		local chongzhi_Text3 = _G.CTypeCast:findText(needItem, "chongzhi_Text3"); 
		local chongzhi_countdown_txt = _G.CTypeCast:findText(needItem, "chongzhi_countdown_txt"); 
		local chongzhi_item_name = _G.CTypeCast:findText(needItem, "chongzhi_item_name"); 
			
		chongzhi_item_name:setString(name)
		chongzhi_cardTypeBg:setVisible(false)
		chongzhi_price:setVisible(false)
		tuijianImg:setVisible(false)
		multiple1:setVisible(false)
		if buyCount == -1 then
			chongzhi_Text3:setVisible(false)
		else
			chongzhi_Text3:setVisible(true)
			
			chongzhi_Text3:setString(_G.TextManager():getText2("chongzhi_item_limit",""..buyCount))
		end
		chongzhi_giftPic:loadTexture(""..giftpic);
		chongzhi_rmbPic:loadTexture(""..rmbPic);
		chongzhi_rmb:setString("￥"..price)
		
		if buyType == 7 then
			chongzhi_countdown_txt:setVisible(true)
			chongzhi_tuijian:setVisible(false)
			if resTime > 0 then
				local showTime = ""
				local resTime_second = _G.math.floor(resTime / 1000)
				local resTime_minute = 0
				local resTime_hours = 0
				local resTime_day = 0
				
				local txt_xc = _G.TextManager():getText("chongzhi_item_refresh_second")
				showTime = ""..resTime_second..txt_xc
				if resTime_second >= 60 then
					txt_xc = _G.TextManager():getText("chongzhi_item_refresh_minute")
					resTime_minute = _G.math.floor(resTime_second/60)
					showTime = ""..resTime_minute..txt_xc
				end
				if resTime_minute >= 60 then
					txt_xc = _G.TextManager():getText("chongzhi_item_refresh_hours")
					resTime_hours = _G.math.floor(resTime_minute/60)
					showTime = ""..resTime_hours..txt_xc
				end
				if resTime_hours >= 24 then
					txt_xc = _G.TextManager():getText("chongzhi_item_refresh_day")
					resTime_day = _G.math.floor(resTime_hours/24)
					showTime = ""..resTime_day..txt_xc
				end
				chongzhi_countdown_txt:setString(showTime)
			end
			
		else
			chongzhi_countdown_txt:setVisible(false)
			chongzhi_tuijian:setVisible(true)
			chongzhi_tuijian:loadTexture(typePic)
		end
		
		itemCardId[k] = cardId
		itemBuyType[k] = buyType
		itemPrice[k] = price
	end
end

function onClick(_sender)
	local name = _sender:getName();
	_G.print("===========onClick name:"..name);

	if _G.SuperTools():hasTag(name, "shopTabBtn") == true then  
  		local index = _G.SuperTools():getNumByWidgetName(name, "_");
  		onClickTabBtn(index)
  		return
  	end
  	
	if name == "chongzhi_back_main" then
		chongzhi_list:removeAllItems();
		this:close();
		local srcUIName = this:getUserString("SrcUIName", true);
		_G.print("srcUIName:" .. srcUIName);
		if(srcUIName ~= nil) then
			if(srcUIName == "huodong_qitiankuanghuan") then
				_G.UIManager():FireEvent(_G.UE_UPDATE_DATA, srcUIName);  --update,qitian记录点击的日和组
			elseif srcUIName == "Item_yunyinghuodong_guaguale" then
					_G.UIManager():FireEvent1f(_G.UE_SHOW, _G.YUNYINGHUODONG_GUAGUALEPOS, "huodong_yunyinghuodong");
			elseif srcUIName == "Playground_Poker" then
				if pokerState == 0 then
					_G.UIManager():FireEvent(_G.UE_SHOW, srcUIName)
				else
					_G.UIManager():FireEvent(_G.UE_SHOW, srcUIName)
					_G.UIManager():FireEvent(_G.UE_UPDATE, srcUIName)
				end
			else
				_G.UIManager():FireEvent(_G.UE_SHOW, srcUIName);  --战斗结束将所有ui关闭，所以这里用show，不是update
			end
		end
	elseif name =="tequan_btn" then
		_G.UIManager():FireEvent1s(_G.UE_SHOW, "1" ,"tequan");
		chongzhi_list:removeAllItems();
		this:hide();
	elseif name =="chongzhi_money" then
		_G.UIManager():FireEvent(_G.UE_SHOW, "dianjinshou");
		chongzhi_list:removeAllItems();
		this:hide();
	elseif name =="chongzhi_zuanshi" then
		_G.UIManager():FireEvent(_G.UE_SHOW, "chongzhi");
	elseif name =="chongzhi_tl" then 
		local msg = "player:buyPower";
 		_G.sendC2SCmd(msg);
 		_G.SuperTools():showDamper_Net(true);
	end

end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	--_sender 对应list , _touchSender 对应点中的控件 
	local name = _sender:getName();
	if (name == "chongzhi_list") then
		if curType == 1 then
			chongzhi_card_recharge( _sender, _curIndex ,_touchSender);
		else
			item_card_recharge( _sender, _curIndex ,_touchSender);
		end
	end
end

function chongzhi_bar_update()
	local money = _G.UserManager():getMoney();  -- 游戏币
	local zuanshi = _G.UserManager():getRmb(); -- 钻石
	local tl = _G.UserManager():getHp()
	local mtl = _G.UserManager():getHpMax()

	chongzhi_money_text:setText("".._G.num_length_ctrl(money));
	chongzhi_zuanshi_text:setText(""..zuanshi);
	chongzhi_tl_text:setText(""..tl.."/"..mtl);
end



function chongzhi_card_recharge( _sender, _curIndex ,_touchSender)

	--充值界面：点击后买任意档次的价格，提示“充值功能暂未开放哦”
	--此充值功能，屏蔽
	--开启则把提示屏蔽 把下面代码注释去掉即可


	--获取当前的购买的礼包类型
	local _curId = chongzhi_list:getItem(_curIndex);
	local MyIndex =_touchSender:getUserString("MyIndex");
	local index = _curIndex*3+MyIndex;
	
	--发送礼包名、id、价格、附加信息（可以为空）  ps:顺序请参照 Chongzhi_Temp_Array 数组
	if index >= 0 then
		_G.print("recharge goodsName:"..goodsName[index]..",goodsPrice:"..goodsPrice[index]..",goodsCardId"..goodsCardId[index]..",extraMsg:"..extraMsg[index]);
		_G.print("---------------------------index: "..index);
		local t = Chongzhi_Temp_Array;
		_G.print("---------------------------Chongzhi_Temp_Array: "..t[index][3]);
		_G.sendC2SCmd("gm:testpay:".._G.tonumber(t[index][1]));	-- server rieng: khong qua SDK nap the
		_G.SuperTools():showDamper_Net(true);
	end


--	local content = "本次测试不开放充值哦，需要vip和钻石请留意测试福利活动!"
--	_G.UIManager():FireEvent3s(_G.UE_SHOW, content, "", "", "tanchukuang");

end

function onClickTabBtn(idx)
	_G.print("--onClickTabBtn--idx------", idx)
	_G.SuperTools():removeCountDown(chongzhi_item_timer, this:getName());
	curType = idx

	for k,v in _G.pairs(tabBtnTB) do
		if k == idx then
			v.Btn:setEnabled(false)
			v.BtnTxt:loadTexture(tabBtnImg[k][1])
		else
			v.Btn:setEnabled(true)
			v.BtnTxt:loadTexture(tabBtnImg[k][2])
		end
	end

	if idx == 1 then
		--钻石商城
		cz_zuanshi_Tips:setVisible(true)
		cz_item_Tips:setVisible(false)
		cz_item_countDown:setVisible(false)

		_G.sendC2SCmd("pay:openUi");
		_G.SuperTools():showDamper_Net(true);
	else
		--道具商城
		cz_zuanshi_Tips:setVisible(false)
		cz_item_Tips:setVisible(true)
		cz_item_countDown:setVisible(true)

		_G.sendC2SCmd("itemShop:openUi");
		_G.SuperTools():showDamper_Net(true);
	end
end

function item_card_recharge( _sender, _curIndex ,_touchSender)
		--获取当前的购买的礼包类型
	local _curId = chongzhi_list:getItem(_curIndex);
	local MyIndex =_touchSender:getUserString("MyIndex");
	local index = _curIndex*3+MyIndex;
	if index >= 0 then
		_G.print("item_card_recharge : "..index)
		_G.UIManager():FireEvent3f(_G.UE_SHOW,itemCardId[index + 1],itemBuyType[index + 1],itemPrice[index + 1],"tanchukuang_buyItem")
	end
	
end
