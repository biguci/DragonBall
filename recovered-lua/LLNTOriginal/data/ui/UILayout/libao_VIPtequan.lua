--- for zqy --！


local mMaxLv = 16; 											--最高vip等级写死了 若策划修改 记得修改
local libao_Layout = nil;
local libao_item = {};
local rewardItemArr = {};
local strarr = "";

local vip_item = {}
local vip_item_tp = {}
local vip_item_num = {}
local vip_item_bg = {}
local vip_item_k = {}

local mTemCount = {};
local mIsTakeReward = false;
local mCanShowUI = false;
local libao_libao = nil;
local nextVip_num = nil;
local curVip = nil;
local vip_Text = nil;
local vip_Bar = nil;
local vip_bg = nil;
local needVipExp_num = nil;

function init()
	vip_item = {}
	vip_item[1] = "vip_item1"
	vip_item[2] = "vip_item2"
	vip_item[3] = "vip_item3"
	vip_item[4] = "vip_item4"
	
	vip_item_tp = {}
	vip_item_tp[1] = "vip_item_tp1"
	vip_item_tp[2] = "vip_item_tp2"
	vip_item_tp[3] = "vip_item_tp3"
	vip_item_tp[4] = "vip_item_tp4"

	vip_item_num = {}
	vip_item_num[1] = "vip_item_num1"
	vip_item_num[2] = "vip_item_num2"
	vip_item_num[3] = "vip_item_num3"
	vip_item_num[4] = "vip_item_num4"

	vip_item_bg = {}
	vip_item_bg[1] = "vip_item_bg1"
	vip_item_bg[2] = "vip_item_bg2"
	vip_item_bg[3] = "vip_item_bg3"
	vip_item_bg[4] = "vip_item_bg4"

	vip_item_k = {}
	vip_item_k[1] = "vip_item_k1"
	vip_item_k[2] = "vip_item_k2"
	vip_item_k[3] = "vip_item_k3"
	vip_item_k[4] = "vip_item_k4"

	local layer = _G.UIManager():getUIViewByName("Item_libao_VIPtequan"):getLayout():findChildByName("itemLayout");
	libao_Layout = _G.CTypeCast:cast_Layout(layer);
	
	local rootNode = this:getLayout();
	libao_libao = _G.CTypeCast:findListView(rootNode, "libao_libao");
	nextVip_num = _G.CTypeCast:findTextBMFont(rootNode, "nextVip_num");
	curVip = _G.CTypeCast:findTextBMFont(rootNode, "curVip");
	vip_Text = _G.CTypeCast:findText(rootNode, "vip_Text");
	vip_Bar = _G.CTypeCast:findLoadingBar(rootNode, "vip_Bar");
	vip_bg = _G.CTypeCast:findImageView(rootNode, "vip_bg");
	needVipExp_num = _G.CTypeCast:findText(rootNode, "needVipExp_num");
	tequan_tips_txt1 = _G.CTypeCast:findText(rootNode, "tequan_tips_txt1");
	tequan_tips_txt2 = _G.CTypeCast:findText(rootNode, "tequan_tips_txt2");

	tequan_tips_txt1:setString(_G.TextManager():getText("recharge_more"))
	tequan_tips_txt2:setString(_G.TextManager():getText("can_be"))
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)

	if _ue == _G.UE_SHOW then
		mCanShowUI = true;
		_G.sendC2SCmd("vip:openVipBagUi:" .. 2); --1: open tequan ui  2：open vipLibao ui 

		-- if this:isShow() == false then   --控件没加载完就弹出了
		-- 	this:show();
		-- end
	elseif _ue == _G.UE_HIDE then
		this:hide();
	elseif _ue == _G.UE_CLOSE then
		this:close();
	elseif _ue == _G.UE_REAPOINT_UPDATE then  --vip等级提升、vip状态更新
		mCanShowUI = false;
		--_G.sendC2SCmd("vip:openVipBagUi:" .. 2);   --和show使用相同cmd导致处理界面显示时有困难
	end

end

function onLoadJson(_result, _jsonString)
	if(_jsonString == nil) then
		return;
	end
	--_g.print("###########vip tequan#########");
	_G.print("vipLibao:_jsonString:" .. _jsonString);
	local content =_G.cjson.decode(_jsonString);
	local info = content["info"];
	mTemCount = {};
	for k, v in _G.ipairs(info) do
		mTemCount[k-1] = v;
	end

	--_g.print("------------: update");
	zhujiemian_isshow();
	if(mCanShowUI == false and this:isShow() == false) then
		return;  --跳过initdata设置控件
	end

	if(mIsTakeReward == true) then
		_G.MyTimer():registerAgent("lingquEff", "qtkh_update", this:getName(), 0.7, 1, false); --不同时刷新界面，用定时
		mIsTakeReward = false;
		return;
	end

	initData();
end

function qtkh_update()
	--_G.UIManager():FireEvent1f(_G.UE_UPDATE, mTaskType, "huodong_qitiankuanghuan");
	initData();
	_G.MyTimer():unregisterAgent("lingquEff", this:getName());
end

function initData()
	libao_libao:removeAllItems();
	libao_libao:jumpToTop();
	local currVip = _G.UserManager():getVipLv();
	local currExp = _G.UserManager():getVipExp();
	local nextVip = currVip + 1;
	--_g.print("--- currVip:"..currVip..", currExp "..currExp.." mMaxLv "..mMaxLv);

	if currVip >= mMaxLv then
		currVip = mMaxLv;
		nextVip_num:setText("VIP"..mMaxLv);
	else
		nextVip_num:setText("VIP"..nextVip);
	end
	curVip:setText("VIP"..currVip);

	local viptable ;
	local upgradeExp ;
	if currVip >= mMaxLv then

	else
		viptable =  _G.VipTable():getItemById(nextVip);
		upgradeExp = viptable.upgradeExp;
	end

	-- 进度条
	if currVip >= mMaxLv then
		local content = _G.TextManager():getText("topVip"); --"顶级VIP"	--顶级
		vip_Text:setString(""..content);
		vip_Bar:setPercent(100);
		vip_bg:setVisible(false);
	else
		vip_bg:setVisible(true);
		local percentStr = currExp.."/"..upgradeExp;
		vip_Text:setText(""..percentStr); 
		local percet = (currExp * 100) / upgradeExp;
		vip_Bar:setPercent(percet);
		local needExp = upgradeExp - currExp;
		needVipExp_num:setText(""..needExp);
	end

	local xiaozhushou_Arr = _G.split(strarr, "-");
	for i,v in _G.ipairs(xiaozhushou_Arr) do
		xiaozhushou_Arr[i] = _G.tonumber(v); 
	end

	libao_libao:scrollToTop(0, false);
	for loop = 1, 16 do
		local viptable =  _G.VipTable():getItemById(xiaozhushou_Arr[loop]);

		local newLayout = libao_Layout:clone();
		libao_libao:pushBackCustomItem(newLayout);	

		for loop = 1,4 do
			local vip_item = _G.CTypeCast:findLayout(newLayout, vip_item[loop]);
			vip_item:setVisible(false);
		end

		local libao_vipLV = _G.CTypeCast:findTextBMFont(newLayout, "vipLV");
		libao_vipLV:setText("VIP"..xiaozhushou_Arr[loop]);

		local isVipFlag = mTemCount[xiaozhushou_Arr[loop]]["v"]; --_G.UserManager():getVipSetting(xiaozhushou_Arr[loop] - 1);  --改成剩余次数，大于零就显示
		local vipSpical_takeBtn = _G.CTypeCast:findButton(newLayout, "vipSpical_takeBtn");
		local libao_VipFlag = _G.CTypeCast:findImageView(newLayout, "VipFlag");
		local vipSpical_cost = _G.CTypeCast:findTextBMFont(newLayout, "vipSpical_cost");
		local vipSpical_count = _G.CTypeCast:findText(newLayout, "vipSpical_count");
		local vipSpical_discount = _G.CTypeCast:findImageView(newLayout, "vipSpical_discount");

		----_g.print("loop:" .. loop .. ";count:" .. isVipFlag);
		local countContent = _G.TextManager():getText("exchangeNum"); --"可兑换次数:"
		if currVip >= xiaozhushou_Arr[loop] then
			if isVipFlag > 0 then -- 剩余兑换次数不为零
				libao_VipFlag:setVisible(false);
				vipSpical_takeBtn:setColor(_G.Color3B.WHITE);
				vipSpical_takeBtn:setVisible(true);
				vipSpical_takeBtn:setEnabled(true);
				vipSpical_count:setString(countContent..isVipFlag);  --变量名沿用启杨的，现在表示兑换次数，不是bool
				vipSpical_count:setVisible(true);
				vipSpical_discount:setVisible(true)
			else
				libao_VipFlag:setVisible(true);
				vipSpical_takeBtn:setVisible(false);
				vipSpical_count:setVisible(false);
				vipSpical_discount:setVisible(false);
			end
		else 
			libao_VipFlag:setVisible(false);
			vipSpical_takeBtn:setColor(_G.Color3B.GRAY);
			vipSpical_takeBtn:setVisible(true);
			vipSpical_takeBtn:setEnabled(false);
			vipSpical_count:setString(countContent..isVipFlag);  --变量名沿用启杨的，现在表示兑换次数，不是bool
			vipSpical_count:setVisible(true);
			vipSpical_discount:setVisible(true);
		end

		if(vipSpical_takeBtn:isVisible() == true) then
			local cost = viptable.vipBagPrice;
			----_g.print("vipBagPrice:" .. cost);
			vipSpical_cost:setString(cost);
		end

		local rewardGift =  viptable.powerGift;
		local rewardGiftArr = _G.split(rewardGift, ";");
		for i,v in _G.ipairs(rewardGiftArr) do
			libao_item[i] = v;
			if libao_item[i] ~= "" then
				rewardItemArr = _G.split(libao_item[i], ",");
					for j,k in _G.ipairs(rewardItemArr) do
						rewardItemArr[j] = k;
					end
			
			local itemBase;
			local ItemId = "";
			local vip_item_num = _G.CTypeCast:findTextBMFont(newLayout, vip_item_num[i]);
			----_g.print("------------: "..rewardItemArr[1]);
			if rewardItemArr[1] == "money" then
				itemBase = _G.ItemTable():getItemById("8717");
				ItemId = "0";
				local money_num = rewardItemArr[2]/10000;
				local money_str = "x"..money_num.." vạn";
				vip_item_num:setString(""..money_str);
			elseif rewardItemArr[1] == "hz" then
				itemBase = _G.ItemTable():getItemById("8790");
				ItemId = "3";
				vip_item_num:setText("x"..rewardItemArr[2]);
			elseif rewardItemArr[1] == "item" then
				itemBase = _G.ItemTable():getItemById(""..rewardItemArr[2]);
				ItemId = rewardItemArr[2];
				vip_item_num:setText("x"..rewardItemArr[3]);
			end

			local photoId = itemBase.photoId;
			local starLv = itemBase.startLv;
			local kuangIcon = _G.getPinjieColor(starLv);
			local bgIcon = _G.getPinjieBackground(starLv);

			local vip_item_tp = _G.CTypeCast:findImageView(newLayout, vip_item_tp[i]);
			local vip_item_bg = _G.CTypeCast:findImageView(newLayout, vip_item_bg[i]);
			local vip_item_k = _G.CTypeCast:findImageView(newLayout, vip_item_k[i]);
			local vip_item = _G.CTypeCast:findLayout(newLayout, vip_item[i]);
			vip_item:setUserString("id", "id-"..ItemId);
			vipSpical_takeBtn:setUserString("id", "reward-"..xiaozhushou_Arr[loop]);

			vip_item:setVisible(true);
			vip_item_tp:loadTexture(""..photoId);
			vip_item_bg:loadTexture(""..bgIcon);
			vip_item_k:loadTexture(""..kuangIcon);
			end
		end
	end

	if(this:isShow() == false) then  --@jt 2016.7.22 待测
		this:show();  
	end
end

function onClick(_sender)
	local name = _sender:getName();
	if name == "libao_back_Btn" then
		--this:hide();
		libao_libao:removeAllItems();
		this:close();
	elseif name == "chongzhi_Btn" then
		this:hide();
		_G.UIManager():FireEvent(_G.UE_SHOW, "chongzhi");
	end
end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	--_sender 对应list , _touchSender 对应点中的控件 
	local str = _touchSender:getUserString("id");
	local rewardsNameArr = _G.split(str, "-");			
	for i,v in _G.ipairs(rewardsNameArr) do
		rewardsNameArr[i] = v; 
	end

	if rewardsNameArr[1]== "id" then
		--_g.print("this is id");
		_G.UIManager():FireEvent1s(_G.UE_SHOW, rewardsNameArr[2] , "tanchu_tips");
	elseif rewardsNameArr[1]== "reward" then
		--_g.print("this is reward");
		--_g.print("reward:" .. rewardsNameArr[2]);
		local msg = "vip:takeVipPowerGift:"..rewardsNameArr[2] .. ":" .. 2;
		_G.CPacketManager:sendC2SCmd(msg);
		_G.SuperTools():showDamper_Net(true);
		mIsTakeReward = true;
	end
end

function zhujiemian_isshow() --主界面红点是否显示
	-- body
	--_g.print("--------------vipKLibao-----------");
	local isShowFlag;  --剩余次数
	local flag = 0;
	local curVipLv = _G.UserManager():getVipLv()
	local btnShow = 1;
	for loop = 1, 16 do
		isShowFlag = _G.tonumber(mTemCount[loop]["v"]); --_G.UserManager():getVipSetting(loop - 1);
		--_g.print("------fuck vip count:" .. isShowFlag);
		if (isShowFlag > 0 and curVipLv >= loop) then  --当前vip等级内，有兑换次数
			flag = 1;
			break;
		end
	end

	if(flag == 0 and curVipLv >= 16) then  --vip最高级，并且没有兑换次数，就隐藏入口
		btnShow = 0;
	end

	_G.UIManager():FireEvent3f(_G.UE_REAPOINT_UPDATE, 15, flag, btnShow, "main");

	--排序为（可领取>未领取>已领取>等级） 
	local str1 = "";
	local str2 = "";
	for loop = 1,16 do
		isShowFlag = mTemCount[loop]["v"];
		if (isShowFlag ~= 0) then       --将有剩余次数的与没有的分开
			local strTmp = loop.."-";
	   		str1 = str1 ..strTmp;
	   	else
	   		local strTmp = loop.."-";
	   		str2 = str2 ..strTmp;
	   	end
	end

	strarr = str1..str2;
	--_g.print("strarr:" .. strarr);
end