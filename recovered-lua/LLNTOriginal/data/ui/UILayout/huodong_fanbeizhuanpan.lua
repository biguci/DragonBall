--- for zqy --！
local rootNode = nil;
local animation_1 = {};
local animation_2 = {};
local animation_3 = {};
local animation_4 = {};

local Image_1 = {};
local Image_2 = {};
local Image_3 = {};
local Image_4 = {};

local leftTime_count = nil

function init()
	 rootNode = this:getLayout();
    uuid = _G.UserManager():getUuid();
	 animation_1[1] = "animation1";
     animation_1[2] = "animation3";
     animation_1[3] = "animation7";
     animation_1[4] = "animation9";
     animation_1[5] = "animation13";
     animation_1[6] = "animation15";
     	 
     animation_2[1] = "animation4";
	 animation_2[2] = "animation8";
	 animation_2[3] = "animation12";
	 animation_2[4] = "animation16";
	 
	 animation_3[1] = "animation2";
	 animation_3[2] = "animation6";
	 animation_3[3] = "animation11";
	 
	 animation_4[1] = "animation10";
	 animation_4[2] = "animation14";
	 
	 Image_1[1] = "Image_1_1";
	 Image_1[2] = "Image_1_2";
	 Image_1[3] = "Image_1_3";
	 Image_1[4] = "Image_1_4";
	 Image_1[5] = "Image_1_5";
	 Image_1[6] = "Image_1_6";
	 
	 Image_2[1] = "Image_2_1";
	 Image_2[2] = "Image_2_2";
	 Image_2[3] = "Image_2_3";
	 Image_2[4] = "Image_2_4";
	 
	 Image_3[1] = "Image_3_1";
	 Image_3[2] = "Image_3_2";
	 Image_3[3] = "Image_3_3";
	 
	 Image_4[1] = "Image_4_1";
	 Image_4[2] = "Image_4_2";
	 Text_9 = _G.CTypeCast:findText(rootNode, "Text_9");
	Text_money = _G.CTypeCast:findText(rootNode, "Text_money");
	Text_bencixiaohao = _G.CTypeCast:findText(rootNode, "Text_bencixiaohao");
	newText_bencixiaohao = _G.RichText:create(Text_bencixiaohao);
	Text_choujiangcishu = _G.CTypeCast:findText(rootNode, "Text_choujiangcishu");
	newText_choujiangcishu = _G.RichText:create(Text_choujiangcishu);
	Text_zaichongzhi = _G.CTypeCast:findText(rootNode, "Text_zaichongzhi");
	
	Text_zaichongzhi_0 = _G.CTypeCast:findText(rootNode, "Text_zaichongzhi_0");
	
	zhongjianjilu_list = _G.CTypeCast:findListView(rootNode, "zhongjianjilu_list");
	local layer = _G.UIManager():getUIViewByName("Item_zhuanpan"):getLayout():findChildByName("itemLayout");
	zhongjiang_Layout= _G.CTypeCast:cast_Layout(layer);
	 Image_1_1 = _G.CTypeCast:findImageView(rootNode, "Image_1_1");
	 Image_1_2 = _G.CTypeCast:findImageView(rootNode, "Image_1_2");
	 Image_1_3 = _G.CTypeCast:findImageView(rootNode, "Image_1_3");
	 Image_1_4 = _G.CTypeCast:findImageView(rootNode, "Image_1_4");
	 Image_1_5 = _G.CTypeCast:findImageView(rootNode, "Image_1_5");
	 Image_1_6 = _G.CTypeCast:findImageView(rootNode, "Image_1_6");
	 Image_2_1 = _G.CTypeCast:findImageView(rootNode, "Image_2_1");
	 Image_2_2 = _G.CTypeCast:findImageView(rootNode, "Image_2_2");
	 Image_2_3 = _G.CTypeCast:findImageView(rootNode, "Image_2_3");
	 Image_2_4 = _G.CTypeCast:findImageView(rootNode, "Image_2_4");
	 Image_3_1 = _G.CTypeCast:findImageView(rootNode, "Image_3_1");
	 Image_3_2 = _G.CTypeCast:findImageView(rootNode, "Image_3_2");
	 Image_3_3 = _G.CTypeCast:findImageView(rootNode, "Image_3_3");
	 Image_4_1 = _G.CTypeCast:findImageView(rootNode, "Image_4_1");
	 Image_4_2 = _G.CTypeCast:findImageView(rootNode, "Image_4_2");
	 Image_5_1 = _G.CTypeCast:findImageView(rootNode, "Image_5_1");
	 
	 action = this:getActionTimeline();
	 Button_fanbei = _G.CTypeCast:findButton(rootNode, "Button_fanbei");
	leftTime = _G.CTypeCast:findText(rootNode, "leftTime")
	leftTime:setString(_G.TextManager():getText("huodong_time"));
	leftTime_count = _G.CTypeCast:findText(rootNode, "leftTime_count")
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)

	if _ue == _G.UE_SHOW then
		this:show();
		
		
		_G.sendC2SCmd("fanBeiZhuanPan:openUi:"..uuid);
		
		
	elseif _ue == _G.UE_HIDE then
		
	elseif _ue == _G.UE_RECEIVE_BROADCAST then
		
	elseif(_ue == _G.UE_UPDATE_DATA) then
		_G.sendC2SCmd("fanBeiZhuanPan:showAward:"..uuid);
	  _G.sendC2SCmd("fanBeiZhuanPan:openUi:"..uuid);
	  _G.print("syr_update_data:".._arg0);
	end

end

function onLoadJson(_result, _jsonString)
	local content =_G.cjson.decode(_jsonString);
	zhongjianjilu_list:removeAllItems();
	_G.print("---------------- zhuanpan_onLoadJson --------------- ".._jsonString);
	   local type = content["type"]
	  if(type==1)then 
	   local mu = content["mu"]
	   local index = content["index"]
	    if(mu==1)then 
           if(index==1)then   
          action:setAnimationEndCallFunc("animation1", this:getName(), "1"); 
		   rootNode:runAction(action);			
		action:play("animation1", false);
		Image_1_1:setVisible(true);
		Image_1_2:setVisible(false);
		Image_1_3:setVisible(false);
		Image_1_4:setVisible(false);
		Image_1_5:setVisible(false);
		Image_1_6:setVisible(false);
		Image_2_1:setVisible(false);
		Image_2_2:setVisible(false);
		Image_2_3:setVisible(false);
		Image_2_4:setVisible(false);
		Image_3_1:setVisible(false);
		Image_3_2:setVisible(false);
		Image_3_3:setVisible(false);
		Image_4_1:setVisible(false);
		Image_4_2:setVisible(false);
		Image_5_1:setVisible(false);
		 end
		 if(index==2)then    	
action:setAnimationEndCallFunc("animation3", this:getName(), "1");  		 
		   rootNode:runAction(action);			
		action:play("animation3", false);
		Image_1_1:setVisible(false);
		Image_1_2:setVisible(true);
		Image_1_3:setVisible(false);
		Image_1_4:setVisible(false);
		Image_1_5:setVisible(false);
		Image_1_6:setVisible(false);
		Image_2_1:setVisible(false);
		Image_2_2:setVisible(false);
		Image_2_3:setVisible(false);
		Image_2_4:setVisible(false);
		Image_3_1:setVisible(false);
		Image_3_2:setVisible(false);
		Image_3_3:setVisible(false);
		Image_4_1:setVisible(false);
		Image_4_2:setVisible(false);
		Image_5_1:setVisible(false);
		 end 
		 if(index==3)then  
action:setAnimationEndCallFunc("animation7", this:getName(), "1");  		 
		   rootNode:runAction(action);			
		action:play("animation7", false);
		Image_1_1:setVisible(false);
		Image_1_2:setVisible(false);
		Image_1_3:setVisible(true);
		Image_1_4:setVisible(false);
		Image_1_5:setVisible(false);
		Image_1_6:setVisible(false);
		Image_2_1:setVisible(false);
		Image_2_2:setVisible(false);
		Image_2_3:setVisible(false);
		Image_2_4:setVisible(false);
		Image_3_1:setVisible(false);
		Image_3_2:setVisible(false);
		Image_3_3:setVisible(false);
		Image_4_1:setVisible(false);
		Image_4_2:setVisible(false);
		Image_5_1:setVisible(false);
		 end 
		 if(index==4)then   
action:setAnimationEndCallFunc("animation9", this:getName(), "1");	 		 
		   rootNode:runAction(action);			
		action:play("animation9", false);
		Image_1_1:setVisible(false);
		Image_1_2:setVisible(false);
		Image_1_3:setVisible(false);
		Image_1_4:setVisible(true);
		Image_1_5:setVisible(false);
		Image_1_6:setVisible(false);
		Image_2_1:setVisible(false);
		Image_2_2:setVisible(false);
		Image_2_3:setVisible(false);
		Image_2_4:setVisible(false);
		Image_3_1:setVisible(false);
		Image_3_2:setVisible(false);
		Image_3_3:setVisible(false);
		Image_4_1:setVisible(false);
		Image_4_2:setVisible(false);
		Image_5_1:setVisible(false);
		 end 
		  if(index==5)then 
action:setAnimationEndCallFunc("animation13", this:getName(), "1");		  
		   rootNode:runAction(action);			
		action:play("animation13", false);
		Image_1_1:setVisible(false);
		Image_1_2:setVisible(false);
		Image_1_3:setVisible(false);
		Image_1_4:setVisible(false);
		Image_1_5:setVisible(true);
		Image_1_6:setVisible(false);
		Image_2_1:setVisible(false);
		Image_2_2:setVisible(false);
		Image_2_3:setVisible(false);
		Image_2_4:setVisible(false);
		Image_3_1:setVisible(false);
		Image_3_2:setVisible(false);
		Image_3_3:setVisible(false);
		Image_4_1:setVisible(false);
		Image_4_2:setVisible(false);
		Image_5_1:setVisible(false);
		 end 
		if(index==6)then    
action:setAnimationEndCallFunc("animation15", this:getName(), "1");		
		   rootNode:runAction(action);			
		action:play("animation15", false);
		Image_1_1:setVisible(false);
		Image_1_2:setVisible(false);
		Image_1_3:setVisible(false);
		Image_1_4:setVisible(false);
		Image_1_5:setVisible(false);
		Image_1_6:setVisible(true);
		Image_2_1:setVisible(false);
		Image_2_2:setVisible(false);
		Image_2_3:setVisible(false);
		Image_2_4:setVisible(false);
		Image_3_1:setVisible(false);
		Image_3_2:setVisible(false);
		Image_3_3:setVisible(false);
		Image_4_1:setVisible(false);
		Image_4_2:setVisible(false);
		Image_5_1:setVisible(false);
		 end  
		 end
		 if(mu==2)then 
		 if(index==1)then  
action:setAnimationEndCallFunc("animation4", this:getName(), "1");  		 
		   rootNode:runAction(action);			
		action:play("animation4", false);
		Image_1_1:setVisible(false);
		Image_1_2:setVisible(false);
		Image_1_3:setVisible(false);
		Image_1_4:setVisible(false);
		Image_1_5:setVisible(false);
		Image_1_6:setVisible(false);
		Image_2_1:setVisible(true);
		Image_2_2:setVisible(false);
		Image_2_3:setVisible(false);
		Image_2_4:setVisible(false);
		Image_3_1:setVisible(false);
		Image_3_2:setVisible(false);
		Image_3_3:setVisible(false);
		Image_4_1:setVisible(false);
		Image_4_2:setVisible(false);
		Image_5_1:setVisible(false);
		 end  
		if(index==2)then 
action:setAnimationEndCallFunc("animation8", this:getName(), "1");		
		   rootNode:runAction(action);			
		action:play("animation8", false);
		Image_1_1:setVisible(false);
		Image_1_2:setVisible(false);
		Image_1_3:setVisible(false);
		Image_1_4:setVisible(false);
		Image_1_5:setVisible(false);
		Image_1_6:setVisible(false);
		Image_2_1:setVisible(false);
		Image_2_2:setVisible(true);
		Image_2_3:setVisible(false);
		Image_2_4:setVisible(false);
		Image_3_1:setVisible(false);
		Image_3_2:setVisible(false);
		Image_3_3:setVisible(false);
		Image_4_1:setVisible(false);
		Image_4_2:setVisible(false);
		Image_5_1:setVisible(false);
		 end 
		 if(index==3)then 
action:setAnimationEndCallFunc("animation12", this:getName(), "1");   		 
		   rootNode:runAction(action);			
		action:play("animation12", false);
		Image_1_1:setVisible(false);
		Image_1_2:setVisible(false);
		Image_1_3:setVisible(false);
		Image_1_4:setVisible(false);
		Image_1_5:setVisible(false);
		Image_1_6:setVisible(false);
		Image_2_1:setVisible(false);
		Image_2_2:setVisible(false);
		Image_2_3:setVisible(true);
		Image_2_4:setVisible(false);
		Image_3_1:setVisible(false);
		Image_3_2:setVisible(false);
		Image_3_3:setVisible(false);
		Image_4_1:setVisible(false);
		Image_4_2:setVisible(false);
		Image_5_1:setVisible(false);
		 end   
		if(index==4)then    
action:setAnimationEndCallFunc("animation16", this:getName(), "1");		
		   rootNode:runAction(action);			
		action:play("animation16", false);
		Image_1_1:setVisible(false);
		Image_1_2:setVisible(false);
		Image_1_3:setVisible(false);
		Image_1_4:setVisible(false);
		Image_1_5:setVisible(false);
		Image_1_6:setVisible(false);
		Image_2_1:setVisible(false);
		Image_2_2:setVisible(false);
		Image_2_3:setVisible(false);
		Image_2_4:setVisible(true);
		Image_3_1:setVisible(false);
		Image_3_2:setVisible(false);
		Image_3_3:setVisible(false);
		Image_4_1:setVisible(false);
		Image_4_2:setVisible(false);
		Image_5_1:setVisible(false);
		 end    
		 end
		if(mu==3)then 
		if(index==1)then    	
action:setAnimationEndCallFunc("animation2", this:getName(), "1");		
		   rootNode:runAction(action);			
		action:play("animation2", false);
		Image_1_1:setVisible(false);
		Image_1_2:setVisible(false);
		Image_1_3:setVisible(false);
		Image_1_4:setVisible(false);
		Image_1_5:setVisible(false);
		Image_1_6:setVisible(false);
		Image_2_1:setVisible(false);
		Image_2_2:setVisible(false);
		Image_2_3:setVisible(false);
		Image_2_4:setVisible(false);
		Image_3_1:setVisible(true);
		Image_3_2:setVisible(false);
		Image_3_3:setVisible(false);
		Image_4_1:setVisible(false);
		Image_4_2:setVisible(false);
		Image_5_1:setVisible(false);
		 end    
		 if(index==2)then   
action:setAnimationEndCallFunc("animation6", this:getName(), "1"); 		 
		   rootNode:runAction(action);			
		action:play("animation6", false);
		Image_1_1:setVisible(false);
		Image_1_2:setVisible(false);
		Image_1_3:setVisible(false);
		Image_1_4:setVisible(false);
		Image_1_5:setVisible(false);
		Image_1_6:setVisible(false);
		Image_2_1:setVisible(false);
		Image_2_2:setVisible(false);
		Image_2_3:setVisible(false);
		Image_2_4:setVisible(false);
		Image_3_1:setVisible(false);
		Image_3_2:setVisible(true);
		Image_3_3:setVisible(false);
		Image_4_1:setVisible(false);
		Image_4_2:setVisible(false);
		Image_5_1:setVisible(false);
		 end  
         if(index==3)then  
action:setAnimationEndCallFunc("animation11", this:getName(), "1");	  		 
		   rootNode:runAction(action);			
		action:play("animation11", false);
		Image_1_1:setVisible(false);
		Image_1_2:setVisible(false);
		Image_1_3:setVisible(false);
		Image_1_4:setVisible(false);
		Image_1_5:setVisible(false);
		Image_1_6:setVisible(false);
		Image_2_1:setVisible(false);
		Image_2_2:setVisible(false);
		Image_2_3:setVisible(false);
		Image_2_4:setVisible(false);
		Image_3_1:setVisible(false);
		Image_3_2:setVisible(false);
		Image_3_3:setVisible(true);
		Image_4_1:setVisible(false);
		Image_4_2:setVisible(false);
		Image_5_1:setVisible(false);
		 end    		 
		end
       if(mu==4)then 
	   if(index==1)then   
action:setAnimationEndCallFunc("animation10", this:getName(), "1");	   
		   rootNode:runAction(action);			
		action:play("animation10", false);
		Image_1_1:setVisible(false);
		Image_1_2:setVisible(false);
		Image_1_3:setVisible(false);
		Image_1_4:setVisible(false);
		Image_1_5:setVisible(false);
		Image_1_6:setVisible(false);
		Image_2_1:setVisible(false);
		Image_2_2:setVisible(false);
		Image_2_3:setVisible(false);
		Image_2_4:setVisible(false);
		Image_3_1:setVisible(false);
		Image_3_2:setVisible(false);
		Image_3_3:setVisible(false);
		Image_4_1:setVisible(true);
		Image_4_2:setVisible(false);
		Image_5_1:setVisible(false);
		 end  
		if(index==2)then    
         action:setAnimationEndCallFunc("animation14", this:getName(), "1");		
		   rootNode:runAction(action);			
		action:play("animation14", false);
		Image_1_1:setVisible(false);
		Image_1_2:setVisible(false);
		Image_1_3:setVisible(false);
		Image_1_4:setVisible(false);
		Image_1_5:setVisible(false);
		Image_1_6:setVisible(false);
		Image_2_1:setVisible(false);
		Image_2_2:setVisible(false);
		Image_2_3:setVisible(false);
		Image_2_4:setVisible(false);
		Image_3_1:setVisible(false);
		Image_3_2:setVisible(false);
		Image_3_3:setVisible(false);
		Image_4_1:setVisible(false);
		Image_4_2:setVisible(true);
		Image_5_1:setVisible(false);
		 end  
	   end
	    if(mu==5)then 
		   if(index==1)then
		   action:setAnimationEndCallFunc("animation5", this:getName(), "1");
		   rootNode:runAction(action);			
		action:play("animation5", false);
		Image_1_1:setVisible(false);
		Image_1_2:setVisible(false);
		Image_1_3:setVisible(false);
		Image_1_4:setVisible(false);
		Image_1_5:setVisible(false);
		Image_1_6:setVisible(false);
		Image_2_1:setVisible(false);
		Image_2_2:setVisible(false);
		Image_2_3:setVisible(false);
		Image_2_4:setVisible(false);
		Image_3_1:setVisible(false);
		Image_3_2:setVisible(false);
		Image_3_3:setVisible(false);
		Image_4_1:setVisible(false);
		Image_4_2:setVisible(false);
		Image_5_1:setVisible(true);
		end   		 
		end
	 _G.print("--- zhuanpan_onLoadJson1 - "..mu);  
	 
	  end 
	   if(type==0)then
	
	_G.print("--- zhuanpan_onLoadJson2 - ".._jsonString);
	
      local rmb = content["Rmb"]
      local count = content["count"]
      local leftRmb = content["leftRmb"]
      local drawRmb = content["drawRmb"]
      local startTime = _G.tonumber(content["startTime"])	
	  local endTime = _G.tonumber(content["endTime"])
	  local nowTime = _G.tonumber(content["curTime"])
	  setHuodongTime(startTime, nowTime, endTime)
	  
      local itemTab = content["drawInfoList"]
	 Text_money:setText(""..rmb);
	 newText_bencixiaohao:setString(_G.TextManager():getText("huodong_xiaohao")..drawRmb);
	 --Text_bencixiaohao:setText("消耗："..drawRmb);
	 newText_choujiangcishu:setString(_G.TextManager():getText("huodong_yongyou")..count.."/3");
	 --Text_choujiangcishu:setText("拥有次数："..count.."/3");
	 if (leftRmb==1) then
	 Text_zaichongzhi:setString(_G.TextManager():getText("huodong_chongzhi2"));
	 --Text_zaichongzhi:setText("充值任意钻");
	 Text_zaichongzhi_0:setString(_G.TextManager():getText("huodong_choujiang1"));
	 end   
	 if(leftRmb>1)then
	 local ret = _G.SuperTools():replaceString(_G.TextManager():getText("huodong_chongzhi1"), leftRmb);
	 Text_zaichongzhi:setString(ret);
	 --Text_zaichongzhi:setText("再充值"..leftRmb.."钻");
	 Text_zaichongzhi_0:setString(_G.TextManager():getText("huodong_choujiang1"));
	 end
	 if(leftRmb==0)then
	  Text_zaichongzhi:setString(_G.TextManager():getText("huodong_choujiang2"));
	 --Text_zaichongzhi:setText("获得抽奖次数");
	 Text_zaichongzhi_0:setString(_G.TextManager():getText("huodong_shangxian"));
	 --Text_zaichongzhi_0:setText("本日已达上限");
	 end
	 
	  for k,v in _G.pairs(itemTab) do
	    local playerName = v["playerName"]
		local multiples = v["multiples"];
	  local newLayout = zhongjiang_Layout:clone();
				zhongjianjilu_list:pushBackCustomItem(newLayout);
	  local item_name_text = _G.CTypeCast:findText(newLayout, "item_name_text");
				local item_beishu_text = _G.CTypeCast:findText(newLayout, "item_beishu_text");
				--newitem_beishu_text = _G.RichText:create(item_beishu_text);
			item_name_text:setText(playerName);	
			item_beishu_text:setString(multiples.._G.TextManager():getText("huodong_bei"));
		
	  end
	  end
end

 
function ActionTimeLine_onFinished(_animationName, _key)
	
		_G.SuperTools():createCountDown("1", "syr_leftTime", _G.UE_UPDATE_DATA, this:getName(),Text_9);
	  
	  _G.print("--------------------- zhuanpan_zhuandongtingzhi ----------------------- ");
end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	--_sender 对应list , _touchSender 对应点中的控件 

end

function onClick(_sender)
	local name = _sender:getName();
		_G.print("===========onClick name:"..name);
	if name == "Button_back" then
		this:close();
		_G.UIManager():FireEvent(_G.UE_SHOW, "main");
		elseif name == "Button_tishiguizhe" then
		_G.UIManager():FireEvent1s(_G.UE_SHOW,"fanbeizhuanpan","tanchu_zuiqiangwangzhe_guizeshuoming");
		elseif name == "Button_fanbei" then
		_G.print("===========onClick name:"..name);
		
		_G.sendC2SCmd("fanBeiZhuanPan:draw:"..uuid);
		 
		
	end	

end

function setHuodongTime(_startTime, _nowTime, _endTime)
        
	local endTimeTab = _G.os.date("*t",_G.math.ceil(_endTime / 1000))
	local startTimeTab = _G.os.date("*t",_G.math.ceil(_startTime / 1000))
	  
	local endTimeStr = addZero(endTimeTab.year).."-"..addZero(endTimeTab.month).."-"..addZero(endTimeTab.day).." "..addZero(endTimeTab.hour)..":"..addZero(endTimeTab.min)..":"..addZero(endTimeTab.sec)
	local startTimeTimeStr = addZero(startTimeTab.year).."-"..addZero(startTimeTab.month).."-"..addZero(startTimeTab.day).." "..addZero(startTimeTab.hour)..":"..addZero(startTimeTab.min)..":"..addZero(startTimeTab.sec)

	setLeftTime(_G.math.ceil((_endTime - _nowTime) / 1000))

end

function setLeftTime(_left)
     
	--_G.SuperTools():debug("bwzc_leftTime".._left)
	if (_left > 0) then
	    _G.SuperTools():removeAllCountDown(this:getName())
		_G.SuperTools():createCountDown(_left, "fbzp_leftTime", _G.UE_UPDATE_DATA, this:getName(), leftTime_count)
	else	
		leftTime_count:setString("00:00:00")
	end

end

function addZero(_arg)

    return (_arg >= 10 and {_arg} or {"0".._arg})[1]

end

