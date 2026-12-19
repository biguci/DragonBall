--- for zqy --！


local tuoziLayout = nil
local isJoin;

local rootNode
local cur_VipLv
local item_nums
local tcknd_rmb
local pay_onBtn
local cur_Lv
local tuozi_list
local countDown_text
local touzi_countDown

function init()
	rootNode = this:getLayout();

	cur_VipLv = _G.CTypeCast:findText(rootNode, "cur_VipLv");
	item_nums = _G.CTypeCast:findImageView(rootNode, "item_nums");
	tcknd_rmb = _G.CTypeCast:findText(rootNode, "tcknd_rmb");
	pay_onBtn = _G.CTypeCast:findButton(rootNode, "pay_onBtn");
	cur_Lv = _G.CTypeCast:findTextBMFont(rootNode, "cur_Lv");
	tuozi_list = _G.CTypeCast:findListView(rootNode, "tuozi_list");
	countDown_text = _G.CTypeCast:findText(rootNode, "countDown_text");
	touzi_countDown = _G.CTypeCast:findText(rootNode, "touzi_countDown");
	tzjh_tips_txt1 = _G.CTypeCast:findText(rootNode, "tzjh_tips_txt1");
	tzjh_tips_txt2 = _G.CTypeCast:findText(rootNode, "tzjh_tips_txt2");
	tzjh_tips_txt3 = _G.CTypeCast:findText(rootNode, "tzjh_tips_txt3");
	--tzjh_tips_txt4 = _G.CTypeCast:findText(rootNode, "tzjh_tips_txt4");
	tzjh_tips_txt5 = _G.CTypeCast:findText(rootNode, "tzjh_tips_txt5");

	local layer = _G.UIManager():getUIViewByName("Item_yunyinghuodong_touzijihua1"):getLayout():findChildByName("itemLayout");
	tuoziLayout = _G.CTypeCast:cast_Layout(layer);

	tzjh_tips_txt1:setString(_G.TextManager():getText("tzjh_tips1"))
	tzjh_tips_txt2:setString(_G.TextManager():getText("tzjh_tips2"))
	tzjh_tips_txt3:setString(_G.TextManager():getText("tzjh_tips3"))
	countDown_text:setString(_G.TextManager():getText("activity_lefttime"))
	tzjh_tips_txt5:setString(_G.TextManager():getText("tzjh_tips5"))

end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)

	if _ue == _G.UE_SHOW then
		this:show();
	elseif _ue == _G.UE_HIDE then
		_G.SuperTools():removeAllCountDown(this:getName());
		tuozi_list:removeAllItems();
		if(_arg0 == 0) then  --0:切换  1：关闭
			this:hide();	
		else
			this:close();
		end
	elseif _ue == _G.UE_UPDATE then
		if(this:isShow() == false) then
			return;
		end
		_G.sendC2SCmd("invest:open");
	end

end

function onLoadJson(_result, _jsonString)
	initdata(_jsonString);
	--tcknd_rmb:setString("6900")   --私服修改投资计划购买的钻石数
	this:show();
end

function initdata(_jsonString)
	_G.SuperTools():removeAllCountDown(this:getName());
	
	tuozi_list:removeAllItems();
	tuozi_list:setScrollBarOpacity(0);
	local content =_G.cjson.decode(_jsonString);
	_G.print("--_jsonString".._jsonString)
	isJoin = content["isJoin"]
	--local leftTime = content["leftTime"]
	local plan = content["plan"]
	local leftTime = content["countDown"];
	local Vip = _G.UserManager():getVipLv()
	local curLv = _G.UserManager():getLevel()

	cur_Lv:setText("LV"..curLv);
	cur_VipLv:setText("V"..Vip.._G.TextManager():getText("privilege"));

	_G.table.sort(plan,function(a,b) return a.lv < b.lv end)            --按等级排序
	local plan_size = _G.table.maxn(plan)
	local isgetreward = 1

	if isJoin == 1 then                                                 --是否参加活动标志
    	isgetreward = 1
    	pay_onBtn:setVisible(false);
    	item_nums:setVisible(false);
    	countDown_text:setVisible(false);
    	touzi_countDown:setString(_G.TextManager():getText("forever"));
	else
		isgetreward = 0
		pay_onBtn:setVisible(true);
		item_nums:setVisible(true);
		countDown_text:setVisible(true);
    	if(leftTime > 0) then  --活动结束时，应该进入不了这个界面
			_G.SuperTools():createCountDown(leftTime, "touziTimer", _G.UE_UPDATE, this:getName(), touzi_countDown);
		else
			return;
		end
	end

	for j=1,plan_size do 												--按是否领取排序 最后排序为（可领取>未领取>已领取>等级）
		for i=1,plan_size-j do
			if plan[i].canGet < plan[i+1].canGet then
				local tmp
				tmp = plan[i]
				plan[i] = plan[i+1]
				plan[i+1] = tmp
			end
		end
	end

	
		for i=1,plan_size do
			local b = plan[i]
			local lv = b["lv"]
			local canGet = b["canGet"]
			local value = b["value"]

			local newLayout = tuoziLayout:clone();
			--tuozi_list:pushBackCustomItem(newLayout);	

			local reward_lv =  _G.CTypeCast:findTextBMFont(newLayout, "reward_lv");
			reward_lv:setText(""..lv);
			local reward_num =  _G.CTypeCast:findTextBMFont(newLayout, "reward_num");
			reward_num:setText(""..value);
			local reward_bg =  _G.CTypeCast:findImageView(newLayout, "reward_bg");
			local reward_logo =  _G.CTypeCast:findLayout(newLayout, "reward_logo");
			local reward_logo1 =  _G.CTypeCast:findImageView(newLayout, "reward_logo1");
			local reward_icon = _G.CTypeCast:findImageView(newLayout, "reward_icon");
			local reward_lv_b =  _G.CTypeCast:findTextBMFont(newLayout, "reward_lv_b");
			local mail_tb1 = _G.CTypeCast:findImageView(newLayout, "mail_tb1");
				if isgetreward == 1 then

					-- 0：已领取  1：未领取  2：可领取
			  			if canGet == 1 then
			  				_G.print("----canGet == 1 ");
							reward_bg:loadTexture("15004");
							newLayout:setEnabled(false);
							reward_bg:setColor(_G.Color3B.GRAY);
							reward_logo:setColor(_G.Color3B.GRAY);
							reward_num:setColor(_G.Color3B.GRAY);
							reward_logo:setVisible(true);
							reward_logo1:setVisible(true);
							reward_num:setVisible(true);
							reward_icon:setVisible(false);
							reward_lv_b:setColor(_G.Color3B.GRAY);
							reward_lv:setColor(_G.Color3B.GRAY);
							mail_tb1:setVisible(true);
							mail_tb1:setColor(_G.Color3B.GRAY);
			  			elseif canGet == 2 then 
			  				_G.print("----canGet == 2 ")
			  				reward_bg:loadTexture("15004");
			  				newLayout:setEnabled(true);
							reward_bg:setColor(_G.Color3B.WHITE);
							reward_logo:setColor(_G.Color3B.WHITE);
							reward_num:setColor(_G.Color3B.WHITE);
							reward_logo:setVisible(true);
							reward_logo1:setVisible(true);
							reward_num:setVisible(true);
							reward_icon:setVisible(false);
							reward_lv_b:setColor(_G.Color3B.WHITE);
							reward_lv:setColor(_G.Color3B.WHITE);
							mail_tb1:setVisible(true);
							mail_tb1:setColor(_G.Color3B.WHITE);
			  			elseif canGet ==0 then
			  				_G.print("----canGet == 0 ");
							reward_bg:loadTexture("15011");
							newLayout:setEnabled(false);
							reward_bg:setColor(_G.Color3B.GRAY);
							reward_logo:setVisible(false);
							reward_logo1:setVisible(false);
							reward_num:setVisible(false);
							reward_icon:setVisible(true);
							mail_tb1:setVisible(false);
			  			end
	  		 	else
			  		reward_bg:loadTexture("15004");
			  		newLayout:setEnabled(false);
					reward_bg:setColor(_G.Color3B.GRAY);
					reward_logo:setColor(_G.Color3B.GRAY);
					reward_num:setColor(_G.Color3B.GRAY);
					reward_logo:setVisible(true);
					reward_logo1:setVisible(true);
					reward_num:setVisible(true);
					reward_icon:setVisible(false);
					reward_lv_b:setColor(_G.Color3B.GRAY);
					reward_lv:setColor(_G.Color3B.GRAY);
			  	end
  			newLayout:setUserString("id", lv);
  			tuozi_list:pushBackCustomItem(newLayout);	
  		end
 
end 

function onClick(_sender)
	local name = _sender:getName();
		_G.print("===========onClick name:"..name);
		if name == "pay_onBtn" then
			_G.CPacketManager:sendC2SCmd("invest:buyreward");
			_G.SuperTools():showDamper_Net(true);
		end
end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	--_sender 对应list , _touchSender 对应点中的控件 
	local name = _sender:getName();
	if (name == "tuozi_list") and (isJoin == 1) then
		local _curId = tuozi_list:getItem(_curIndex);
		local id = _curId:getUserString("id");
		_G.print("========================id:"..id);
		
		_G.sendC2SCmd("activity:navigationUi");
		_G.SuperTools():showDamper_Net(true);
		_G.sendC2SCmd("invest:getreward:"..id);
		_G.SuperTools():showDamper_Net(true);
	end
end