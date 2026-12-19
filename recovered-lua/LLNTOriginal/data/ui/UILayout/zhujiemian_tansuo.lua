local rootNode;
local action;

local mAutoLv       = 35
local mAutoVipLv    = 3
local mSweepVipLv   = 8

local isAuto 		= false;
local isRisk 		= false;
local isSweep 		= false;
local isallreward 	= false;
local mSweepVipLv 	= 8
local exp_progress_bar = nil;
local tansuo_Timer = "key";
function init( )
	-- body
	local layer = _G.UIManager():getUIViewByName("Item_tansuo_shiqu2"):getLayout():findChildByName("itemLayout");
	sweepitemlayout = _G.CTypeCast:cast_Layout(layer);
	
	rootNode = this:getLayout();
	action = this:getActionTimeline();

	tansuo_btn_back = _G.CTypeCast:findButton(rootNode, "tansuo_btn_back");
	tansuo_timer_txt = _G.CTypeCast:findText(rootNode, "tansuo_timer_txt");
	power_reply_txt = _G.CTypeCast:findText(rootNode,"power_reply_txt");
	power_full_txt = _G.CTypeCast:findText(rootNode,"power_full_txt");
	riskPower_txt = _G.CTypeCast:findText(rootNode,"riskPower_txt"); 
	zjmts_lv = _G.CTypeCast:findText(rootNode, "zjmts_lv");
	exp_progress_bar = _G.CTypeCast:findLoadingBar(rootNode, "exp_progress_bar");
	zhujiemian_tansuo_sweepBtn = _G.CTypeCast:findCheckBox(rootNode, "zhujiemian_tansuo_sweepBtn");
	zhujiemian_tansuo_autoBtn = _G.CTypeCast:findCheckBox(rootNode, "zhujiemian_tansuo_autoBtn");
	zhujiemian_tansuo_go_Btn = _G.CTypeCast:findButton(rootNode, "zhujiemian_tansuo_go_Btn");
	go_effect = _G.CTypeCast:findLayout(rootNode, "go_effect");
	wukong_spine = _G.CTypeCast:findLayout(rootNode, "wukong_spine");
	zhujiemian_tansuo_rewardPanel2 = _G.CTypeCast:findImageView(rootNode, "zhujiemian_tansuo_rewardPanel2");
	reward_item_bg = _G.CTypeCast:findImageView(rootNode, "reward_item_bg");
	reward_item_icon = _G.CTypeCast:findImageView(rootNode, "reward_item_icon");
	reward_item_kuang = _G.CTypeCast:findImageView(rootNode, "reward_item_kuang");
	reward_item_num = _G.CTypeCast:findTextBMFont(rootNode, "reward_item_num");
	reward_all = _G.CTypeCast:findImageView(rootNode, "reward_all");
	reward_all_shiqu_Btn = _G.CTypeCast:findButton(rootNode, "reward_all_shiqu_Btn");
	zhujiemian_tansuo_rewardPanel = _G.CTypeCast:findLayout(rootNode, "zhujiemian_tansuo_rewardPanel");
	zhujiemian_tansuo_exp = _G.CTypeCast:findText(rootNode, "zhujiemian_tansuo_exp"); 
	zhujiemian_tansuo_money = _G.CTypeCast:findText(rootNode, "zhujiemian_tansuo_money");
	tansuo_crit = _G.CTypeCast:findImageView(rootNode, "tansuo_crit");
	zhujiemian_tansuo_doubleIcon = _G.CTypeCast:findTextBMFont(rootNode, "zhujiemian_tansuo_doubleIcon");
	sweepitem_list = _G.CTypeCast:findListView(rootNode, "sweepitem_list");

	tansuo_energy_txt = _G.CTypeCast:findText(rootNode, "tansuo_energy_txt"); 
	tansuo_sweep_unlock = _G.CTypeCast:findText(rootNode, "tansuo_sweep_unlock"); 
	tansuo_auto_unlock = _G.CTypeCast:findText(rootNode, "tansuo_auto_unlock"); 
	tansuo_reward_tips = _G.CTypeCast:findText(rootNode, "tansuo_reward_tips"); 
	tansuo_rewardall_tips = _G.CTypeCast:findText(rootNode, "tansuo_rewardall_tips"); 
	tansuo_getexp_txt = _G.CTypeCast:findText(rootNode, "tansuo_getexp_txt");  

	tansuo_energy_txt:setString(_G.TextManager():getText("tansuo_energy"))
	tansuo_sweep_unlock:setString(_G.TextManager():getText("tansuo_sweep_unlock"))
	tansuo_auto_unlock:setString(_G.TextManager():getText("tansuo_auto_unlock"))
	tansuo_reward_tips:setString(_G.TextManager():getText("tansuo_reward_tips"))
	tansuo_rewardall_tips:setString(_G.TextManager():getText("tansuo_rewardall_tips"))
	power_reply_txt:setString(_G.TextManager():getText("energy_reply"))
	power_full_txt:setString(_G.TextManager():getText("energy_full"))
	tansuo_getexp_txt:setString(_G.TextManager():getText("tansuo_getexp"))
end

--动画和特效暂时没有，不处理
function onLuaEvent(_ue, _arg0, _arg1, _arg2)
	if _ue == _G.UE_SHOW then

		_G.SuperTools():displaySpine(wukong_spine, "jiemian_wukong");
		_G.SuperTools():removeAllCountDown(this:getName());
		_G.CPacketManager:sendC2SCmd("mx:openMainUI");
		_G.SuperTools():showDamper_Net(true);
		this:show();
		isAuto = false;		
		isRisk = false;
		isSweep = false;
		zhujiemian_tansuo_sweepBtn:setSelectedState(false)
		zhujiemian_tansuo_autoBtn:setSelectedState(false)
		zhujiemian_tansuo_go_Btn:setEnabled(true)
		local rootNode = this:getLayout();
		reward_all = _G.CTypeCast:findImageView(rootNode, "reward_all");
		zhujiemian_tansuo_rewardPanel2 = _G.CTypeCast:findImageView(rootNode, "zhujiemian_tansuo_rewardPanel2");
		reward_all:setVisible(false);
		zhujiemian_tansuo_rewardPanel2:setVisible(false);
		zhujiemian_tansuo_rewardPanel:setVisible(false);
		_G.print("i am taosuo");
		
		zhujiemian_tansuo_update_power()
		

		local curLv = _G.UserManager():getLevel()
  		local expData = _G.ExpTable():getExpDataByLv(curLv)
  		local maxexp = expData.teamExp
   		local curexp = _G.UserManager():getExp()
		_G.print("curexp........:"..curexp.."maxexp..........:"..maxexp)
		exp_progress_bar:setPercent(curexp*100/maxexp);
		zjmts_lv:setText("LV."..curLv)
	elseif _ue == _G.UE_HIDE then
		_G.SuperTools():removeAllCountDown(this:getName());
		this:hide();
	elseif _ue == _G.UE_RECEIVE_BROADCAST then

	
	elseif _ue == _G.UE_UPDATE then 
		--	_G.SuperTools():removeCountDown(tansuo_Timer, this:getName());
		--_G.CPacketManager:sendC2SCmd("mx:openMainUI");	
		_G.print("cdTime1==================")
			if _arg0 == "auto_cmd" then
            	zjmts_rewards2_C2L();
            elseif _arg0 == "power_update"	then
            	_G.print("update_power")
            	zhujiemian_tansuo_update_power();
            else
            	_G.print("cdTime2==================")
            	--cdTime = 359
            	--zjmts_cd_update(cdTime)
            	_G.CPacketManager:sendC2SCmd("mx:openMainUI");
            	_G.SuperTools():showDamper_Net(true);
            end
	       --[[if _arg0 == "tansuo_reward" then
	       		_G.print("MyTimer")
            	zhujiemian_tansuo_rewardPanel:setVisible(false);
            	zhujiemian_tansuo_rewardPanel2:setVisible(false);
            	zhujiemian_tansuo_go_Btn:setEnabled(true)
            	--reward_all:setVisible(false);
            elseif _arg0 == "auto_cmd" then
            	zjmts_rewards2_C2L();
            elseif _arg0 == "power_update"	then
            	zhujiemian_tansuo_update_power();
			end]]
	end	
	

end  

function onLoadJson(_result, _jsonString)
	
	_G.SuperTools():removeAllCountDown(this:getName());
	if _jsonString == nil then
        return;
    end
    _G.print("_jsonString".._jsonString);
   local content = _G.cjson.decode(_jsonString);
   local t = _G.tonumber(content["t"])
   _G.print("t"..t);
   local curLv = _G.UserManager():getLevel()
   local expData = _G.ExpTable():getExpDataByLv(curLv)
   local maxexp = expData.teamExp
   local curexp = _G.UserManager():getExp()
	_G.print("curexp........:"..curexp.."maxexp..........:"..maxexp)
	exp_progress_bar:setPercent(curexp*100/maxexp);

	zhujiemian_tansuo_update_power()
	zjmts_lv:setText("LV."..curLv)
    --还没特效
    --if isSweep == true then 
	--	displayEffect(zhujiemian_tansuo_effect, "", "4")
    --else 
    --	displayEffect(zhujiemian_tansuo_effect, "", "4")
    --end	 
  
   
    if t == 0 then
		local cdTime = content["lefttime"];	
		local autolv = content["autolv"];	
		local autoviplv = content["autoviplv"];	
		mAutoLv = autolv;
		mAutoVipLv = autoviplv;

		--zhujiemian_tansuo_effect:setVisible(false);

		zjmts_auto_update();
		zjmts_sweep_update();
		if cdTime == 0 then
			cdTime = 359
		end	
		zjmts_cd_update(cdTime);

	elseif t == 1 then 
		local cdTime = content["lefttime"];	
		local exp = content["exp"];	
		local moeny = content["money"];	
		local crit = content["crit"];	--暴击
		local specialTab = content["special"];	---奖励道具		
	
		--zhujiemian_tansuo_update_power()
		zjmts_cd_update(cdTime);
		
		--zhujiemian_tansuo_effect:setVisible(true);
		--zhujiemian_tansuo_rewardPanel2:setVisible(true);
		--zhujiemian_tansuo_tips2:setVisible(false);
		zhujiemian_tansuo_exp:setText("+"..exp);
		zhujiemian_tansuo_money:setText("+"..moeny);
		
		local size = _G.table.maxn(specialTab)
		if size >0 then 	
			--displaySpineOtherTrue(zhujiemian_tansuo_tips_spine, "1029c", "action0", 0.8)
			--zhujiemian_tansuo_tips_spine:setVisible(true)
			--zhujiemian_tansuo_tips:setVisible(true)
			--zhujiemian_tansuo_scale_animation(zhujiemian_tansuo_tips)

			--tansuo_itemW:setVisible(true)
			--tansuo_item_num:setVisible(true)			

			local b = specialTab[1]
			local t = b["t"]
    		local v = b["v"]
    		local id = b["id"]
    		local starLv = b["s"]
    		if starLv == 1 then 
    			reward_item_bg:loadTexture("5249");
    			reward_item_kuang:loadTexture("5256");
    		elseif starLv == 2 then
    			reward_item_bg:loadTexture("5250");
    			reward_item_kuang:loadTexture("5257");
    		elseif starLv == 3 then
    			reward_item_bg:loadTexture("5251");
    			reward_item_kuang:loadTexture("5258");
    		elseif starLv == 4 then
    			reward_item_bg:loadTexture("5252");
    			reward_item_kuang:loadTexture("5259");
    		elseif starLv == 5 then
    			reward_item_bg:loadTexture("5253");
    			reward_item_kuang:loadTexture("5260");
    		elseif starLv == 6 then
    			reward_item_bg:loadTexture("5254");
    			reward_item_kuang:loadTexture("5261");
    		elseif starLv == 7 then	
    			reward_item_bg:loadTexture("5255");
    			reward_item_kuang:loadTexture("5262");
    		end
    		local photoId = 0
    		local frameIcon = 0

			--tansuo_item_num:setCaption(MyGUI.UString("+"..v));

			if t == 4 then --道具
				local itemBase = _G.ItemTable():getItemById(id);--获取物品基础属性;
				local photoId = itemBase.photoId;
				reward_item_icon:loadTexture(photoId)
				reward_item_num:setText("x"..v)
				reward_item_bg:setVisible(true)
    			reward_item_kuang:setVisible(true)
			elseif t == 5 then --英雄	
				local heroData = _G.HeroTable():getItemById(id);
				photoId = heroData.photoId;
				reward_item_icon:loadTexture(photoId)
				reward_item_num:setText("x"..v)
				reward_item_bg:setVisible(true)
    			reward_item_kuang:setVisible(true)
			elseif t == 8 then --徽章
				reward_item_icon:loadTexture("5087")
				reward_item_num:setText("x"..v)
				reward_item_bg:setVisible(false)
    			reward_item_kuang:setVisible(false)
			elseif t == 0 then -- 游戏币
				reward_item_icon:loadTexture("5044")
				reward_item_num:setText("x".._G.num_length_ctrl(v))
				reward_item_bg:setVisible(false)
    			reward_item_kuang:setVisible(false)
			else
				_G.print(" t:"..t)
			end
--			rootNode:runAction(action);
			action:setAnimationEndCallFunc("zhujiemian_tansuo_rewardPanel2", this:getName(), "1");	--播放第一个动画
			action:play("zhujiemian_tansuo_rewardPanel2", false);
			zhujiemian_tansuo_rewardPanel2:setVisible(true);
			zhujiemian_tansuo_rewardPanel:setVisible(true);
			--_G.MyTimer():registerAgent("tansuo_reward",_G.UE_UPDATE,this:getName(),1,1,false);
			--zjmts_rewards_C2L();
		else 
--			rootNode:runAction(action);
			action:setAnimationEndCallFunc("zhujiemian_tansuo_rewardPanel", this:getName(), "1");	--播放第一个动画
			action:play("zhujiemian_tansuo_rewardPanel", false);
			zhujiemian_tansuo_rewardPanel:setVisible(true);
			zhujiemian_tansuo_go_Btn:setEnabled(false)
			--_G.MyTimer():registerAgent("tansuo_reward",_G.UE_UPDATE,this:getName(),1,1,false);
		end
		if 	crit<=1 then 
			tansuo_crit:setVisible(false);
		else
			tansuo_crit:setVisible(true);	
			zhujiemian_tansuo_doubleIcon:setText(crit.."x");
		end
	else
		local cdTime = content["lefttime"];	
		local totalExp = content["totalExp"];	
		local totalMoney = content["totalMoney"];
		local specialTab = content["special"];
		local size = _G.table.maxn(specialTab)
		if size ~= 0 then 
--			rootNode:runAction(action);
			action:setAnimationEndCallFunc("reward_all", this:getName(), "1");	--播放动画
			action:play("reward_all", false);
			reward_all:setVisible(true);
			zhujiemian_tansuo_exp:setText("+"..totalExp);
			zhujiemian_tansuo_money:setText("+"..totalMoney);
			zhujiemian_tansuo_rewardPanel:setVisible(true);
			tansuo_crit:setVisible(false);
			zjmts_cd_update(cdTime);
			sweepitem_list:removeAllItems();
			for i = 0, size-1  do
				local row = i / 5;
				local col = _G.SuperTools():rem(i, 5);
				local needItem = nil;
				local newLayout = nil;
				local b = specialTab[i+1]
				local mtype = b["t"]
				local id = b["id"]
				local starLv = b["s"]
				local num = b["v"]
				
				if col == 0 then
				    newLayout =  _G.SuperTools():buildArrangeLayout(sweepitemlayout,5,1);
					sweepitem_list:pushBackCustomItem(newLayout);	
					--newLayout:setUserString("qiandaoid", ""..i);				
					needItem = newLayout:getChildByName("0");
				else

					needItem = sweepitem_list:getItem(row):getChildByName(""..col);
					needItem:setVisible(true);
				end	
				yjmx_item_bg =  _G.CTypeCast:findImageView(needItem, "yjmx_item_bg");
				yjmx_item_icon =  _G.CTypeCast:findImageView(needItem, "yjmx_item_icon");
				yjmx_item_kuang =  _G.CTypeCast:findImageView(needItem, "yjmx_item_kuang");
				yjmx_item_num =  _G.CTypeCast:findText(needItem, "yjmx_item_num");
				if mtype == 0 then                                -- money
					yjmx_item_bg:setVisible(false)
		    		yjmx_item_kuang:setVisible(false)
		    		yjmx_item_icon:loadTexture("5044")
		    		yjmx_item_num:setText("x".._G.num_length_ctrl(num))
				elseif mtype == 4 then 	                          --道具
				
					if starLv == 1 then 
		    			yjmx_item_bg:loadTexture("5249");
		    			yjmx_item_kuang:loadTexture("5256");
		    		elseif starLv == 2 then
		    			yjmx_item_bg:loadTexture("5250");
		    			yjmx_item_kuang:loadTexture("5257");
		    		elseif starLv == 3 then
		    			yjmx_item_bg:loadTexture("5251");
		    			yjmx_item_kuang:loadTexture("5258");
		    		elseif starLv == 4 then
		    			yjmx_item_bg:loadTexture("5252");
		    			yjmx_item_kuang:loadTexture("5259");
		    		elseif starLv == 5 then
		    			yjmx_item_bg:loadTexture("5253");
		    			yjmx_item_kuang:loadTexture("5260");
		    		elseif starLv == 6 then
		    			yjmx_item_bg:loadTexture("5254");
		    			yjmx_item_kuang:loadTexture("5261");
		    		elseif starLv == 7 then	
		    			yjmx_item_bg:loadTexture("5245");
		    			yjmx_item_kuang:loadTexture("5262");
		    		end

					local itemBase = _G.ItemTable():getItemById(id);--获取物品基础属性;
					local photoId = itemBase.photoId;
					yjmx_item_num:setText("x".._G.num_length_ctrl(num))
					yjmx_item_icon:loadTexture(photoId)
				elseif mtype == 8 then
					yjmx_item_icon:loadTexture("5087")
					yjmx_item_num:setText("x".._G.num_length_ctrl(num))				
				end
			end	
		else
			--for i=1,size,1 do
				
			--	local b = specialTab[i]
			--	local id = b["id"]
			--	if id == nil then
			--		id = 7300;
			--	end	
			--	this:showLog(id);
			--end
--			rootNode:runAction(action);
			action:setAnimationEndCallFunc("zhujiemian_tansuo_rewardPanel", this:getName(), "1");	--播放第一个动画
			action:play("zhujiemian_tansuo_rewardPanel", false);
			zhujiemian_tansuo_exp:setText("+"..totalExp);
			zhujiemian_tansuo_money:setText("+"..totalMoney);
			zhujiemian_tansuo_rewardPanel:setVisible(true);
			tansuo_crit:setVisible(false);
			--_G.MyTimer():registerAgent("tansuo_reward",_G.UE_UPDATE,this:getName(),1,1,false);
			zjmts_cd_update(cdTime);
		end
    end

end

function onClick(_sender)
	local name = _sender:getName();
	_G.print("click......."..name)
	if name == "tansuo_btn_back" then
		_G.SuperTools():removeSpine(wukong_spine, "jiemian_wukong");
		_G.SuperTools():removeAllCountDown(this:getName());
		_G.SuperTools():removeWidgetEffect(go_effect);
		local srcUIName = this:getUserString("SrcUIName", true);
		_G.print("srcUIName:" .. srcUIName);
		if(srcUIName ~= nil) then
			if(srcUIName == "huodong_qitiankuanghuan") then
				_G.UIManager():FireEvent(_G.UE_UPDATE_DATA, srcUIName);  --update,qitian记录点击的日和组
			elseif(srcUIName == "guanqia_xuanguan") then
				_G.UIManager():FireEvent(_G.UE_UPDATE, srcUIName); 
			elseif srcUIName == "Item_yunyinghuodong_guaguale" then
				_G.UIManager():FireEvent1f(_G.UE_SHOW, _G.YUNYINGHUODONG_GUAGUALEPOS, "huodong_yunyinghuodong");
			else
				_G.UIManager():FireEvent(_G.UE_SHOW, srcUIName);  --战斗结束将所有ui关闭，所以这里用show，不是update
			end
		end
		if isSweep == true and isRisk == true then
			return;
		else	
			isAuto = false;
			this:hide();
			--this:close();
			--_G.MyTimer():registerAgent("Key3", "delay3", this:getName(), 1, 1, false);
			--_G.UIManager():FireEvent(_G.UE_UPDATE,"main");
		end
					
	elseif name == "zhujiemian_tansuo_go_Btn" then
		
		--zhujiemian_tansuo_go_onClicked()
		zjmts_rewards2_C2L()
		if _G.UserManager():getRiskPower()>0 then
			zhujiemian_tansuo_go_Btn:setEnabled(false)
			isRisk = true;
		end	

	elseif name == "reward_all_shiqu_Btn"	then 
		reward_all:setVisible(false);

	elseif name == "zhujiemian_tansuo_rewardPanel" then 
		zhujiemian_tansuo_rewardPanel:setVisible(false)	
	end
		
end


function onTouch(_sender, _type)
	local name = _sender:getName();

	if _type == 0 then 	 --BEGAN
		_G.print("_type...".._type)
		--checkBox(name)
	elseif _type == 2 then 
		_G.print("_type...".._type)
		checkBox(name)
	elseif _type == 3 then 
		_G.print("_type...".._type)
		checkBox_Cancle(name)
	end



end

function checkBox( name )
	-- body
	if name == "zhujiemian_tansuo_autoBtn" then
			
			local vipLv = _G.UserManager():getVipLv()
			local userLv = _G.UserManager():getLevel()	
			if vipLv >= mAutoVipLv or userLv >= mAutoLv then
				if isAuto == true then
				   isAuto = false;
				else
					isAuto = true;
				end
				zjmts_auto_update();
			else
				local content = _G.TextManager():getText("auto");
				_G.UIManager():FireEvent3s(_G.UE_SHOW,content,"","","tanchukuang");
				zhujiemian_tansuo_autoBtn:setSelectedState(false)
			end
	elseif name == "zhujiemian_tansuo_sweepBtn" then  
			
			local vipLv = _G.UserManager():getVipLv()
			if vipLv >= mSweepVipLv  then
				if isSweep == true then
				   isSweep = false;
				else
				   isSweep = true;			
				end
				zjmts_sweep_update();
			else
				local content = _G.TextManager():getText("sweep_unlock");
				_G.UIManager():FireEvent3s(_G.UE_SHOW,content,"","","tanchukuang");
				zhujiemian_tansuo_sweepBtn:setSelectedState(false)
			end	
	end		
end	

function checkBox_Cancle(name)
	_G.print("i am cancel")
	if name == "zhujiemian_tansuo_autoBtn" then
		_G.print("i am auto")
		local autosele = zhujiemian_tansuo_autoBtn:getSelectedState()
		_G.print(autosele)
		if autosele == true then
			zhujiemian_tansuo_autoBtn:setSelectedState(false)
		elseif	autosele == false then 
			zhujiemian_tansuo_autoBtn:setSelectedState(true)
		end	
			
	elseif name == "zhujiemian_tansuo_sweepBtn" then  
		local sewwpsele = zhujiemian_tansuo_sweepBtn:getSelectedState()
		if sewwpsele == true then
			zhujiemian_tansuo_sweepBtn:setSelectedState(false)
		elseif	sewwpsele == false then 
			zhujiemian_tansuo_sweepBtn:setSelectedState(true)
		end		
		
	end		

end


function zjmts_info_update()
	local lv = _G.CUserManager:getLevel()
	local curexp = _G.CUserManager:getExp()
	--local expData = dataMgr:getExpData(lv)
	--local maxexp = expData:getTeamExp()
	zjmts_lv:setText("Lv:"..lv);
	--zjmts_exp:setText(curexp.."/"..maxexp);
	
	--showPorcessBar(zjmts_expBar, curexp, maxexp, 100);
end


function zjmts_sweep_update()
	if isSweep == true then
		zhujiemian_tansuo_sweepBtn:setSelectedState(true)
		zhujiemian_tansuo_autoBtn:setSelectedState(false)
		isAuto = false
	else
		zhujiemian_tansuo_sweepBtn:setSelectedState(false)	
	end
end

function zjmts_auto_update()
	if isAuto == true then
		zhujiemian_tansuo_autoBtn:setSelectedState(true)
		zhujiemian_tansuo_sweepBtn:setSelectedState(false)
		isSweep = false
	else
		zhujiemian_tansuo_autoBtn:setSelectedState(false)		
	end
end



function zjmts_cd_update(cdTime)
	--_G.SuperTools():removeCountDown(tansuo_Timer, this:getName()); -- 清除倒计时队列
	--if cdTime >= 0 then			
		--zhujiemian_tansuo_riskCD:setVisible(true)
	if 	cdTime == 0 then
		cdTime = 359
	end	
	tansuo_timer_txt:setVisible(true)
	_G.SuperTools():removeAllCountDown(this:getName());
	_G.SuperTools():createCountDown(cdTime, tansuo_Timer, _G.UE_UPDATE, this:getName(), tansuo_timer_txt);--倒计时
	zhujiemian_tansuo_update_power();
	--else
		--zhujiemian_tansuo_riskCDPanel:setVisible(false)
	--end
end



function zhujiemian_tansuo_update_power( ... )
	-- body
	
	local riskPowerLimit =  _G.UserManager():getRiskPowerLimit()
	local riskPower = _G.UserManager():getRiskPower()
    --_G.print("riskPower....................:"..riskPower)
	--zhujiemian_tansuo_riskTxt1:setVisible(true);
	--zhujiemian_tansuo_riskTxt2:setVisible(false);
	
	if riskPower >= riskPowerLimit then -- 能量已满
		power_full_txt:setVisible(true)
		_G.SuperTools():removeAllCountDown(this:getName());
		tansuo_timer_txt:setVisible(false)
		power_reply_txt:setVisible(false)
	else
		power_full_txt:setVisible(false)
		tansuo_timer_txt:setVisible(true)
		power_reply_txt:setVisible(true)	
	end
	

	if isAuto == true and riskPower == 0 then--自动没有能量值了
		_G.SuperTools():removeWidgetEffect(go_effect);
		zhujiemian_tansuo_autoBtn:setSelectedState(false);
		isAuto = false;
		--zjmts_goBtn:setEnabled(true);
		--zhujiemian_tansuo_effect:setVisible(false);
		--displayEffect(zhujiemian_tansuo_effect, "", "4")
		zjmts_auto_update();
	end

	local str = riskPower.."/"..riskPowerLimit
	riskPower_txt:setText(str);
end

function zjmts_sweep_go()
	--local riskPower = userMgr:getRiskPower()
	--if riskPower>0 then
	--  zhujiemian_tansuo_rewardPanelFather:setVisible(true);
	--	zhujiemian_tansuo_rewardPanel:setVisible(false);
	--	displaySpineOtherTrue(zhujiemian_tansuo_tips_spine, "1029c", "action0", 0.8)
	--	zhujiemian_tansuo_tips_spine:setVisible(true)
	--	zhujiemian_tansuo_tips2:setVisible(true)
	--	zhujiemian_tansuo_tips:setVisible(false)
	--	createTimerTask(zhujiemian_tansuo_tips_spine, 1, "zjmts_sweeptips");
	--	createTimerTask(zhujiemian_tansuo_tips2, 1, "zjmts_sweeptips");
	--	displayEffect(zhujiemian_tansuo_effect, "40343", "4")
	--	zhujiemian_tansuo_effect:setVisible(true);
	--	createTimerTask(zhujiemian_tansuo_effect, 3, "zjmts_sweep_cmd");
	--else
		_G.print("sweep_go")
		zjmts_sweep_cmd();
	   -- _G.UIManager():FireEvent(_G.UE_SHOW, "tanchu_tansuo_shiqu2");
		--reward_all:setVisible(true)
	--end	
end

function zjmts_sweep_cmd()
	local riskPower = _G.UserManager():getRiskPower();
		if riskPower > 0 then 
			_G.SuperTools():playUiEffectNode(40015, go_effect,"zhujiemian_tansuo");
		end
	_G.print("mx:breakstart")
	local msg = "mx:breakstart"
	_G.CPacketManager:sendC2SCmd(msg);
	_G.SuperTools():showDamper_Net(true);
	--eventSys:pushEvent("GE_LOADING_OPEN");
	isSweep = false
	zjmts_sweep_update();
	
end

function zjmts_rewards_C2L(...)
	zhujiemian_tansuo_rewardPanel:setVisible(true)
	_G.print("zjmts_rewards_C2L");
	
	
	
end
	
function zjmts_rewards2_C2L(...)		
	
	if isAuto == true then
		zhujiemian_tansuo_rewardPanel:setVisible(false)
		
		zhujiemian_tansuo_go_onClicked();
		--_G.MyTimer():registerAgent("auto_cmd",_G.UE_UPDATE,this:getName(),2,1,false);

	else	
		zhujiemian_tansuo_go_onClicked();
		isRisk = false;
		zhujiemian_tansuo_go_Btn:setEnabled(true);
		zhujiemian_tansuo_rewardPanel_onClicked();
	end
end

function zhujiemian_tansuo_rewardPanel_onClicked( ... )
	-- body
	if isAuto == false and isRisk == false then		
	
		zhujiemian_tansuo_rewardPanel:setVisible(false)
		--displayEffect(zhujiemian_tansuo_effect, "", "4")
		
	elseif isallreward == true then
		isRisk = false;
		reward_all:setVisible(false);
		
		
		zhujiemian_tansuo_go_Btn:setEnabled(true);
		isallreward = false;
	end
end

function zhujiemian_tansuo_go_onClicked( ... )
	-- body	
	if isSweep == true then
		--zjmts_sweep_cmd();
		--reward_all:setVisible(false)
		zjmts_sweep_go();
	else
		local riskPower = _G.UserManager():getRiskPower();
		if riskPower > 0 then 
			_G.SuperTools():playUiEffectNode(40015, go_effect,"zhujiemian_tansuo");
		end	
		_G.print("GGGGGGGGG")
		_G.MyTimer():registerAgent("ship_go","playShipGoAni",this:getName(),0.3,1,false)		
		local msg = "mx:start"
		_G.CPacketManager:sendC2SCmd(msg);
		_G.SuperTools():showDamper_Net(true);
	end
end	

function playShipGoAni()
	action:setAnimationEndCallFunc("ship_go", this:getName(), "1");	--播放动画
	action:play("ship_go",false)
end

function delay1()
	_G.print("111111111111111")
	zhujiemian_tansuo_go_Btn:setEnabled(true)
	zhujiemian_tansuo_rewardPanel:setVisible(false);
	if isAuto == true then
		zjmts_rewards2_C2L()
	else
		_G.SuperTools():removeWidgetEffect(go_effect);	
	end
end

function delay2()
	_G.print("2222222222222222")
	zhujiemian_tansuo_go_Btn:setEnabled(true)
	zhujiemian_tansuo_rewardPanel2:setVisible(false);
	zhujiemian_tansuo_rewardPanel:setVisible(false);
	if isAuto == true then
		zjmts_rewards2_C2L()
	else
		_G.SuperTools():removeWidgetEffect(go_effect);	
	end
end	


function ActionTimeLine_onFinished(_animationName, _key)
--	_G.print("==============_animationName:".._animationName.."   _key:".._key);
	if _animationName == "zhujiemian_tansuo_rewardPanel" then
				
		--rootNode:stopAllActions();		
		--for i = 0,100000 do
		--	zhujiemian_tansuo_rewardPanel:setVisible(true);
		--end 	
		_G.MyTimer():registerAgent("Key1", "delay1", this:getName(), 0.5, 1, false);
		
		
	elseif _animationName == "zhujiemian_tansuo_rewardPanel2" then		
      
		--rootNode:stopAllActions();
		--for i = 0,150000 do
		--	zhujiemian_tansuo_rewardPanel2:setVisible(true);
		--end 
		_G.MyTimer():registerAgent("Key2", "delay2", this:getName(), 1, 1, false);
		
		
	elseif _animationName  ==  "reward_all"	then
		_G.SuperTools():removeWidgetEffect(go_effect);	
		zhujiemian_tansuo_go_Btn:setEnabled(true)
		--rootNode:stopAllActions();
	end	

end