--- for zqy --！


local mVipLv;
local mMinLv;
local mMaxLv;
local wantTakeGift = -1;
local currvipLv;   --当前所处的特权页面的viplv
local mTimes = 0; --兑换次数

local vip_item = {}
local vip_item_tp = {}
local vip_item_num = {}
local vip_item_bg = {}
local vip_item_k = {}

local rootNode 
local currVip_num
local vip_tequan_money
local vip_tequan_zuanshi
local vip_tequan_tl
local vip_tequan_tlMax
local needVipExp_num
local nextVip_num
local vip_Text
local vip_Bar
local spical_vipCurrText
local libao_vipCurrText
local VipFlag
local vipSpical_takeBtn
local tequan_cost
local tequan_times
local vipSpical_preBtn
local vipSpical_nextBtn
local vip_Content_list = nil;
local needVipExp_bg
local vip_Content

local leftLayoutTab = {}
local rightLayoutTab = {}
local hasHandleIphoneX = false

function init()
	rootNode = this:getLayout();

	currVip_num = _G.CTypeCast:findTextBMFont(rootNode, "currVip_num");
	vip_tequan_money = _G.CTypeCast:findText(rootNode, "vip_tequan_money");
	vip_tequan_zuanshi = _G.CTypeCast:findText(rootNode, "vip_tequan_zuanshi");
	vip_tequan_tl = _G.CTypeCast:findText(rootNode, "vip_tequan_tl");
	vip_tequan_tlMax = _G.CTypeCast:findText(rootNode, "vip_tequan_tlMax");
	needVipExp_num = _G.CTypeCast:findText(rootNode, "needVipExp_num");
	nextVip_num = _G.CTypeCast:findTextBMFont(rootNode, "nextVip_num");
	vip_Text = _G.CTypeCast:findText(rootNode, "vip_Text");
	vip_Bar = _G.CTypeCast:findLoadingBar(rootNode, "vip_Bar");
	spical_vipCurrText = _G.CTypeCast:findTextBMFont(rootNode, "spical_vipCurrText");
	libao_vipCurrText = _G.CTypeCast:findTextBMFont(rootNode, "libao_vipCurrText");
	VipFlag = _G.CTypeCast:findImageView(rootNode, "VipFlag");
	vipSpical_takeBtn = _G.CTypeCast:findButton(rootNode, "vipSpical_takeBtn");
	tequan_cost = _G.CTypeCast:findTextBMFont(rootNode, "tequan_cost");
	tequan_times = _G.CTypeCast:findText(rootNode, "tequan_times");
	vipSpical_preBtn = _G.CTypeCast:findButton(rootNode, "vipSpical_preBtn");
	vipSpical_nextBtn = _G.CTypeCast:findButton(rootNode, "vipSpical_nextBtn");

	vip_Content_list = _G.CTypeCast:findScrollView(rootNode, "vip_Content_list");
	needVipExp_bg = _G.CTypeCast:findImageView(rootNode, "needVipExp_bg");
	vip_Content = _G.CTypeCast:findText(rootNode, "vip_Content");
	tequan_tips_txt1 = _G.CTypeCast:findText(rootNode, "tequan_tips_txt1");
	tequan_tips_txt2 = _G.CTypeCast:findText(rootNode, "tequan_tips_txt2");

	mMaxLv = _G.VIP_MAX_LV; 		--最高vip等级写死了 若策划修改 记得修改
	mMinLv = 1

	vip_item[0] = _G.CTypeCast:findLayout(rootNode, "vip_item0");
	vip_item[1] = _G.CTypeCast:findLayout(rootNode, "vip_item1");
	vip_item[2] = _G.CTypeCast:findLayout(rootNode, "vip_item2");
	vip_item[3] = _G.CTypeCast:findLayout(rootNode, "vip_item3");
	
	vip_item_tp[0] = _G.CTypeCast:findImageView(rootNode, "vip_item_tp0")
	vip_item_tp[1] = _G.CTypeCast:findImageView(rootNode, "vip_item_tp1")
	vip_item_tp[2] = _G.CTypeCast:findImageView(rootNode, "vip_item_tp2")
	vip_item_tp[3] = _G.CTypeCast:findImageView(rootNode, "vip_item_tp3")

	vip_item_num[0] = _G.CTypeCast:findTextBMFont(rootNode, "vip_item_num0")
	vip_item_num[1] = _G.CTypeCast:findTextBMFont(rootNode, "vip_item_num1")
	vip_item_num[2] = _G.CTypeCast:findTextBMFont(rootNode, "vip_item_num2")
	vip_item_num[3] = _G.CTypeCast:findTextBMFont(rootNode, "vip_item_num3")

	vip_item_bg[0] = _G.CTypeCast:findImageView(rootNode, "vip_item_bg0")
	vip_item_bg[1] = _G.CTypeCast:findImageView(rootNode, "vip_item_bg1")
	vip_item_bg[2] = _G.CTypeCast:findImageView(rootNode, "vip_item_bg2")
	vip_item_bg[3] = _G.CTypeCast:findImageView(rootNode, "vip_item_bg3")

	vip_item_k[0] = _G.CTypeCast:findImageView(rootNode, "vip_item_k0")
	vip_item_k[1] = _G.CTypeCast:findImageView(rootNode, "vip_item_k1")
	vip_item_k[2] = _G.CTypeCast:findImageView(rootNode, "vip_item_k2")
	vip_item_k[3] = _G.CTypeCast:findImageView(rootNode, "vip_item_k3")

	tequan_tips_txt1:setString(_G.TextManager():getText("recharge_more"))
	tequan_tips_txt2:setString(_G.TextManager():getText("can_be"))

	rightLayoutTab[1] = vipSpical_nextBtn
	leftLayoutTab[1] = vipSpical_preBtn
	
	if hasHandleIphoneX == false then
		hasHandleIphoneX = true
		_G.IphoneXHandleRight(rightLayoutTab,-40)
		_G.IphoneXHandleLeft(leftLayoutTab,40)
	end

end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)

	if _ue == _G.UE_SHOW then
		local id = _G.tonumber(_arg0);
		_G.print("=========== id:"..id .. "============");   --id???
		if id == 1 then 
			wantTakeGift = -1;  --???
			initData(); --cmd，设置兑换次数
			this:show();
		elseif id == 4 then
			this:hide();
		elseif id == 3 then
			vipSpical_updateBottom(wantTakeGift)			
		end		
	elseif _ue == _G.UE_HIDE then
		this:hide();	
	elseif _ue == _G.UE_UPDATE then
		initData();
		wantTakeGift = -1;
	elseif _ue == _G.UE_RECEIVE_BROADCAST then
		if(this:isShow()) then
			vipSpical_updateBottom(currvipLv);
		end
	end

end

function onLoadJson(_result, _jsonString)
	if(_jsonString == nil) then
		return;
	end
	_G.print("this is tequan");
	_G.print("_jsonString:" .. _jsonString);
	local content =_G.cjson.decode(_jsonString);
	local info = content["info"];
	local count = {};
	for k, v in _G.ipairs(info) do --1
		count[k-1] = v;
	end
	--兑换次数
	mTimes = count[currvipLv]["v"];
	tequan_times:setString(_G.TextManager():getText("exchangeNum").. mTimes);
	local currVip = _G.UserManager():getVipLv()
	local vipLv = currvipLv;

	if currVip >= vipLv then    --设置和兑换次数相关的控件

		if mTimes > 0 then					
			VipFlag:setVisible(false);

			vipSpical_takeBtn:setColor(_G.Color3B.WHITE);	
			vipSpical_takeBtn:setVisible(true);
		else
			VipFlag:setVisible(true);
			vipSpical_takeBtn:setVisible(false);
		end
	else 
		VipFlag:setVisible(false);
		vipSpical_takeBtn:setColor(_G.Color3B.GRAY);
		vipSpical_takeBtn:setVisible(true);
	end

	if(vipSpical_takeBtn:isVisible() == true) then
		local viptable =  _G.VipTable():getItemById(vipLv);
		local cost = viptable.vipBagPrice;
		tequan_cost:setString(cost);
	end


	-- local updateType =_G.tonumber(content["resp"]);
	-- if updateType == 0 then  --兑换成功
	-- 	initData();
	-- end

end

function exit()
	hasHandleIphoneX = false
end

function onClick(_sender)
	local name = _sender:getName();
		_G.print("===========onClick name:"..name);
		if name == "vip_back_main" then
			wantTakeGift = -1;
			this:hide();
		elseif name =="vipSpical_preBtn" then
			vipSpical_preBtn_onClicked()
		elseif name =="vipSpical_nextBtn" then
			vipSpical_nextBtn_onClicked()
		elseif name =="chongzhi_btn" then
			_G.UIManager():FireEvent(_G.UE_SHOW, "chongzhi");
		elseif name =="vipSpical_takeBtn" then
			vipSpical_takeBtn_onClicked()
		elseif name == "vip_item0" or name == "vip_item1" or name == "vip_item2" or name == "vip_item3" then
			vip_item_tip(_sender);
		elseif name == "vip_money_btn" or name == "vip_zuanshi_btn" or name == "vip_tl_btn" then
			vip_item_chongzhi(_sender);
		end
end

function initData()
	-- body
	vip_bar_update();
	vip_Content_list:scrollToTop(0, false);
	local currVip = _G.UserManager():getVipLv()
	local currExp = _G.UserManager():getVipExp()
	local nextVip = currVip + 1;
	wantTakeGift = currVip;
	_G.print("--- currVip:"..currVip..", currExp "..currExp.." mMaxLv "..mMaxLv);

	if currVip >= mMaxLv then
		currVip_num:setText("VIP"..currVip);
		nextVip_num:setText("VIP"..nextVip-1);
	else
		currVip_num:setText("VIP"..currVip);
		nextVip_num:setText("VIP"..nextVip);
	end

	local viptable = nil;
	local upgradeExp = nil;
	if currVip >= mMaxLv then 												
		--最高等级vip不用upgradeExp
	else
		viptable =  _G.VipTable():getItemById(nextVip);
		upgradeExp = viptable.upgradeExp;	
		_G.print("--- upgradeExp:"..upgradeExp.."--- currExp:"..mMaxLv);
	end

	-- 进度条
	if currVip >= mMaxLv then
		local content = "顶级VIP"	--顶级
		vip_Text:setString(""..content);
		vip_Bar:setPercent(100);
		needVipExp_bg:setVisible(false);
	else
		needVipExp_bg:setVisible(true);
		local percentStr = currExp.."/"..upgradeExp;
		vip_Text:setText(""..percentStr); 
		local percet = (currExp * 100) / upgradeExp;
		vip_Bar:setPercent(percet);
		local needExp = upgradeExp - currExp;
		needVipExp_num:setText(""..needExp);
	end

	if currVip < 16 then
		currVip = currVip + 1;
	end
	mVipLv = currVip
	
	_G.print("open tequan ui; viplv is " .. mVipLv);
	vipSpical_updateBottom(currVip)
end

function vipSpical_updateBottom(vipLv) 

	vip_Content_list:scrollToTop(0, false);
	currvipLv = vipLv;
	vip_bar_update();
	VipFlag:setVisible(false);

	local vip_num = 0; --礼包图标索引

	vip_item[0]:setVisible(false)
	vip_item[1]:setVisible(false)
	vip_item[2]:setVisible(false)
	vip_item[3]:setVisible(false)
	

	vipSpical_preBtn:setVisible(true)
	vipSpical_nextBtn:setVisible(true)

	if vipLv <= mMinLv then
		vipSpical_preBtn:setVisible(false)
	end

	if vipLv >= mMaxLv then
		vipSpical_nextBtn:setVisible(false)
	end

	wantTakeGift = vipLv
	spical_vipCurrText:setText("VIP"..vipLv);
	libao_vipCurrText:setText("VIP"..vipLv);

	local viptable =  _G.VipTable():getItemById(vipLv);
	local descr = viptable.powerContent;
	vip_Content:setText(""..descr)

	local rewardGift =  viptable.powerGift;

	local rewardGiftArr = _G.split(rewardGift, ";");	 --vip礼包内容设置
	for i,v in _G.ipairs(rewardGiftArr) do
		rewardGiftArr[i] = v; 

		if rewardGiftArr[i] ~= "" then
			local rewardItemArr = _G.split(rewardGiftArr[i], ",");
			for j,k in _G.ipairs(rewardItemArr) do
				rewardItemArr[j] = k;
			end	

				if rewardItemArr[1] == "money" then
					vip_item[vip_num]:setVisible(true);
					local itemBase = _G.ItemTable():getItemById("8717");
					local photoId = itemBase.photoId;
					local starLv = itemBase.startLv;
					local kuangIcon = _G.getPinjieColor(starLv);
					local bgIcon = _G.getPinjieBackground(starLv);
					vip_item_tp[vip_num]:loadTexture(""..photoId);
					vip_item_bg[vip_num]:loadTexture(""..bgIcon);
					vip_item_k[vip_num]:loadTexture(""..kuangIcon);

					local money_num = rewardItemArr[2]/10000;
					vip_item_num[vip_num]:setText("x"..money_num.." vạn");
					vip_item[vip_num]:setUserString("id","0");
					vip_num = vip_num + 1;
				elseif rewardItemArr[1] == "hz" then
					vip_item[vip_num]:setVisible(true);
					local itemBase = _G.ItemTable():getItemById("8790");
					local photoId = itemBase.photoId;
					local starLv = itemBase.startLv;
					local kuangIcon = _G.getPinjieColor(starLv);
					local bgIcon = _G.getPinjieBackground(starLv);
					vip_item_tp[vip_num]:loadTexture(""..photoId);
					vip_item_bg[vip_num]:loadTexture(""..bgIcon);
					vip_item_k[vip_num]:loadTexture(""..kuangIcon);
					
					vip_item_num[vip_num]:setText("x"..rewardItemArr[2]);
					vip_item[vip_num]:setUserString("id","3");
					vip_num = vip_num + 1;
				elseif rewardItemArr[1] == "item" then
					vip_item[vip_num]:setVisible(true);
					local itemBase = _G.ItemTable():getItemById(rewardItemArr[2]);
					local photoId = itemBase.photoId;
					local starLv = itemBase.startLv;
					local kuangIcon = _G.getPinjieColor(starLv);
					local bgIcon = _G.getPinjieBackground(starLv);
					vip_item_tp[vip_num]:loadTexture(""..photoId);
					vip_item_bg[vip_num]:loadTexture(""..bgIcon);
					vip_item_k[vip_num]:loadTexture(""..kuangIcon);
					vip_item_num[vip_num]:setText("x"..rewardItemArr[3]);
					vip_item[vip_num]:setUserString("id",""..rewardItemArr[2]);
					vip_num = vip_num + 1;
				end
		end
	end

	_G.print("*************************************************************");
	_G.sendC2SCmd("vip:openVipBagUi:" .. 1);  --1: open tequan ui  2：open vipLibao ui
end


-- pre
function vipSpical_preBtn_onClicked()
	-- body
	_G.print("--- vipSpical_preBtn_onClicked")
	if mVipLv <= mMinLv then
		_G.print("--- mVipLv <= 0")
	else
		mVipLv = mVipLv - 1
		vipSpical_updateBottom(mVipLv);
	end
end

-- next
function vipSpical_nextBtn_onClicked()
	-- body
	if mVipLv == 0 then  											-- 防止vip为0是点击next还是vip 1，vip为0默认显示vip 1
		mVipLv = mVipLv + 1
	end

	if mVipLv >= mMaxLv then
		_G.print("--- mVipLv >= 13")
	else
		mVipLv = mVipLv + 1
		vipSpical_updateBottom(mVipLv)
	end
end

function vipSpical_takeBtn_onClicked()
	local msg = "vip:takeVipPowerGift:"..wantTakeGift .. ":" .. 1;
	_G.print("----------------msg:"..msg);
	_G.CPacketManager:sendC2SCmd(msg);
end

function vip_bar_update()
	local money = _G.UserManager():getMoney();  -- 游戏币
	local zuanshi = _G.UserManager():getRmb(); -- 钻石
	local tl = _G.UserManager():getHp()
	local mtl = _G.UserManager():getHpMax()

	vip_tequan_money:setText("".._G.num_length_ctrl(money));
	vip_tequan_zuanshi:setText(""..zuanshi);
	if(tl >= mtl) then
		vip_tequan_tl:setTextColor(_G.Color4B.GREEN);
	else
		vip_tequan_tl:setTextColor(_G.Color4B.WHITE);
	end
	vip_tequan_tl:setText(""..tl);
	vip_tequan_tlMax:setText("/" .. mtl);
end

function vip_item_tip(_sender)
 	-- body
 	local id = _sender:getUserString("id");
	_G.print("=========== id:"..id);
	_G.UIManager():FireEvent1s(_G.UE_SHOW, id, "tanchu_tips");
end 

function vip_item_chongzhi(_sender)
	local name = _sender:getName();
	_G.print("========================name:"..name);

	if name == "vip_money_btn" then
		_G.UIManager():FireEvent(_G.UE_SHOW, "dianjinshou");
		this:hide();
	elseif name == "vip_zuanshi_btn" then
		_G.UIManager():FireEvent(_G.UE_SHOW, "chongzhi");
		this:hide();
	elseif name == "vip_tl_btn" then
		local msg = "player:buyPower";
	 	_G.sendC2SCmd(msg);
	 	_G.SuperTools():showDamper_Net(true);
	end
end