
local displayHeroTab = {}
local displayHeroActions = {}
local heroYuLanTab = {}

local displayHeroId = {}
local tempHeroId = {}

local isDisplayHero = false
local selectIndex = 0
local middleIndex = 2

function init()
     
	 rootNode = this:getLayout();
	 
	 isDisplayHero = false
	 
	 displayHeroId[1] = 10002
	 displayHeroId[2] = 10003
	 displayHeroId[3] = 10004
	 
	huodong_shijian = _G.CTypeCast:findText(rootNode, "huodong_shijian");
	leftTime_count = _G.CTypeCast:findText(rootNode, "leftTime_count");
	chongzhi_shuoming = _G.CTypeCast:findText(rootNode,"chongzhi_shuoming")
	challegeTime = _G.CTypeCast:findText(rootNode,"challegeTime")
	challegeTimeTips = _G.CTypeCast:findText(rootNode,"challegeTimeTips")
	xunzhang_shuoming = _G.CTypeCast:findText(rootNode,"xunzhang_shuoming")

    chongzhi_shuoming:setString( _G.TextManager():getText("yyhd_saiyarenchuanshuo_tips1"))
    xunzhang_shuoming:setString( _G.TextManager():getText2("yyhd_saiyarenchuanshuo_tips2", "2000"))	
    challegeTimeTips:setString( _G.TextManager():getText("yyhd_saiyarenchuanshuo_tips4"))

	syr_tzyx_spine = _G.CTypeCast:findLayout(rootNode, "syr_tzyx_spine");
	displayHero1 = _G.CTypeCast:findLayout(rootNode, "displayHero1");
	displayHero2 = _G.CTypeCast:findLayout(rootNode, "displayHero2");
	displayHero3 = _G.CTypeCast:findLayout(rootNode, "displayHero3");
	
	heroYuLan1 = _G.CTypeCast:findButton(rootNode, "heroYuLan1");
	heroYuLan2 = _G.CTypeCast:findButton(rootNode, "heroYuLan2");
	heroYuLan3 = _G.CTypeCast:findButton(rootNode, "heroYuLan3");
	
	 _G.SuperTools():removeAllSpine(displayHero1);
	 _G.SuperTools():removeAllSpine(displayHero2);
	 _G.SuperTools():removeAllSpine(displayHero3);
	
	displayHero1:setVisible(false)
	displayHero2:setVisible(false)
	displayHero3:setVisible(false)
	
	displayHeroTab[1] = displayHero1
	displayHeroTab[2] = displayHero2
	displayHeroTab[3] = displayHero3
	
	heroYuLanTab[1] = heroYuLan1
	heroYuLanTab[2] = heroYuLan2
    heroYuLanTab[3] = heroYuLan3
	
	local action = this:getActionTimeline();
	for i=1,3 do
		displayHeroActions[i] = action:clone();
		displayHeroTab[i]:runAction(displayHeroActions[i]);
	end
	
	--[[
	local heroData = _G.HeroTable():getItemById(heroId); 
	local animationId = heroData.animationId;            -- 英雄spine id
	]]
end

function onLuaEvent(_ue, _arg0, _arg1)
     if(_ue == _G.UE_SHOW) then
	 _G.sendC2SCmd("activity:rechangeDraw:openUi");
	  
	 elseif (_ue == _G.UE_UPDATE_DATA) then
	     _G.print("syr_update_data:".._arg0)
	 end

end

function onLoadJson(_result, _jsonString)
	if(_jsonString == nil) then
		return;
	end
	_G.print("huodong_saiyaren == ".._jsonString);
	local content = _G.cjson.decode(_jsonString);
	
	local mType = content["type"]
	local choiceHeroId = content["choiceHeroId"]
	local rechargeRmb = content["rechargeRmb"]
	local drawCount = content["drawCount"]
	local hasCount = content["hasCount"]
	local startTime = _G.tonumber(content["startTime"])
	local endTime = _G.tonumber(content["endTime"])
	local nowTime = _G.tonumber(content["nowTime"])
	local allHero = content["allHero"]
	
	for i = 1, 3 do
	    displayHeroId[i] = allHero[i]["heroId"]
	end
	  this:show();
	  if choiceHeroId == 0 then
	     
	  else
	     for key, value in _G.pairs(displayHeroId) do
		     if value == choiceHeroId then
			     chooseHero(key)
				 break;
			 end
		 end
	  end
	
	local leftCount = hasCount - drawCount
	challegeTime:setText(""..leftCount.." / "..hasCount)
	xunzhang_shuoming:setString( _G.TextManager():getText2("yyhd_saiyarenchuanshuo_tips2", ""..rechargeRmb))	
    challegeTimeTips:setString( _G.TextManager():getText2("yyhd_saiyarenchuanshuo_tips4", ""..leftCount.." / "..hasCount))
	setHuodongTime(startTime, nowTime, endTime)
end

function onClick(_sender)
	local name = _sender:getName();
    _G.print("saiyaren_btn:"..name);
	
	-- 当前正在选择英雄
	if isDisplayHero and (name == "syr_chongzhi_Btn" or name == "syr_xunzhang_Btn" or name == "syr_challegeOne_Btn" or name == "syr_challegeTen_Btn") then
         _G.MsgBox():showSimpleMsg("Vui lòng chọn anh hùng cần chiêu mộ trước");	
	     return
	end
	
	if name == "sya_xiangqing_Btn" then
	    _G.UIManager():FireEvent1s(_G.UE_SHOW,"sya_xiangqing","tanchu_zuiqiangwangzhe_guizeshuoming");
	elseif name == "syr_back"  then
	     this:close();
	elseif name == "syr_tzyx_spine"  then
	     displayHero()
	elseif _G.string.find(name, "displayHero") ~= nil then
	     local num = _G.tonumber(_G.string.sub(name,-1))
	     chooseHero(num)		 
		 _G.sendC2SCmd("activity:rechangeDraw:choiceHero:"..displayHeroId[middleIndex])
	elseif  _G.string.find(name, "heroYuLan") ~= nil then
	     local num = _G.tonumber(_G.string.sub(name,-1))		
	     _G.UIManager():FireEvent1s2f(_G.UE_SHOW, "templateHero", ""..displayHeroId[num], 7, "yingxiong_xiangqing2");
	elseif name == "syr_bg" then
	     if isDisplayHero then
		    isDisplayHero = false
			chooseHero(middleIndex)
		 end
	elseif name == "syr_xunzhang_Btn" then
	     --_G.UIManager():FireEvent1f(_G.UE_SHOW, displayHeroId[middleIndex],"tanchu_saiyaren_huanquyingxiong");
		 _G.sendC2SCmd("activity:rechangeDraw:openBigAward")
	elseif name == "syr_challegeOne_Btn" then
	      _G.sendC2SCmd("activity:rechangeDraw:rmb1")
	elseif name == "syr_challegeTen_Btn" then
	      _G.sendC2SCmd("activity:rechangeDraw:rmb10") 
    elseif name == "syr_chongzhi_Btn" then
	     _G.UIManager():FireEvent(_G.UE_SHOW, "chongzhi");
	end 
	
end

function chooseHero(_index)
   _G.print("_index:".._index)
    syr_tzyx_spine:setVisible(true)
	isDisplayHero = false
	for i=1,3 do
		 displayHeroTab[i]:setVisible(false)
	end
	
	if _index == 0 then
	    _index = 2
	end
	
	if selectIndex == _index then
	--    return
	end
		
	selectIndex = _index
		
	_G.SuperTools():removeAllSpine(syr_tzyx_spine);
    local heroData = _G.HeroTable():getItemById(displayHeroId[_index]); 
	local animationId = heroData.animationId;            -- 英雄spine id
	_G.SuperTools():displaySpine(syr_tzyx_spine, ""..animationId, "idle", 1.0);
	sortDisplayHero()
end

function displayHero()
    syr_tzyx_spine:setVisible(false)
	isDisplayHero = true
	for i=1,3 do
		local heroData = _G.HeroTable():getItemById(displayHeroId[i]); 
	    local animationId = heroData.animationId;
		_G.SuperTools():removeAllSpine(displayHeroTab[i]);
		_G.SuperTools():displaySpine(displayHeroTab[i], ""..animationId, "idle", 1.0);
	    displayHeroActions[i]:play("hero_appear", false); 
		displayHeroTab[i]:setVisible(true)
	    heroYuLanTab[i]:setScale(0.8)
	end
end

function sortDisplayHero()
     displayHeroId[2], displayHeroId[selectIndex] = displayHeroId[selectIndex], displayHeroId[2]
end

function setHuodongTime(_startTime, _nowTime, _endTime)
        
	  local endTimeTab = _G.os.date("*t",_G.math.ceil(_endTime / 1000))
	  local startTimeTab = _G.os.date("*t",_G.math.ceil(_startTime / 1000))
	  
	  local endTimeStr = addZero(endTimeTab.year).."-"..addZero(endTimeTab.month).."-"..addZero(endTimeTab.day).." "..addZero(endTimeTab.hour)..":"..addZero(endTimeTab.min)..":"..addZero(endTimeTab.sec)
	  local startTimeTimeStr = addZero(startTimeTab.year).."-"..addZero(startTimeTab.month).."-"..addZero(startTimeTab.day).." "..addZero(startTimeTab.hour)..":"..addZero(startTimeTab.min)..":"..addZero(startTimeTab.sec)
	  huodong_shijian:setString(startTimeTimeStr.." - "..endTimeStr)
	  setLeftTime(_G.math.ceil((_endTime - _nowTime) / 1000))
end

function addZero(_arg)
    return (_arg >= 10 and {_arg} or {"0".._arg})[1]
end

function setLeftTime(_left)
     
	 _G.print("syr_leftTime".._left)
	if(_left > 0) then
	    _G.SuperTools():removeAllCountDown(this:getName())
		_G.SuperTools():createCountDown(_left, "syr_leftTime", _G.UE_UPDATE_DATA, this:getName(), leftTime_count);
	else	
		leftTime_count:setString("0 " .. TextManager():getText("day") .. " 0 " .. TextManager():getText("hour") .. " 0 " .. TextManager():getText("minute") .. " 0 " .. TextManager():getText("second"));
	end
end

function exit()
    _G.print("saiyaren:exit");
     _G.SuperTools():removeAllSpine(syr_tzyx_spine);
	 _G.SuperTools():removeAllSpine(displayHero1);
	 _G.SuperTools():removeAllSpine(displayHero2);
	 _G.SuperTools():removeAllSpine(displayHero3);
end
