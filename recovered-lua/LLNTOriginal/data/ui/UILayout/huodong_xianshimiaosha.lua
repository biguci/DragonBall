
local reward_tab = {};
function init()
	local rootNode = this:getLayout();
    uuid = _G.UserManager():getUuid();
	
    Text_42 = _G.CTypeCast:findText(rootNode, "Text_42"); 
    Text_42_0 = _G.CTypeCast:findText(rootNode, "Text_42_0");
    --newText_42_0 = _G.RichText:create(Text_42_0);	
	daoju_list1 = _G.CTypeCast:findListView(rootNode, "daoju_list1");
	local layer = _G.UIManager():getUIViewByName("Item_daoju_xianshimiaosha"):getLayout():findChildByName("Panel_daoju_item");
	daoju_Layout= _G.CTypeCast:cast_Layout(layer);
	Text_4 = _G.CTypeCast:findText(rootNode, "Text_4");
    --newText_4 = _G.RichText:create(Text_4);	
	Text_4_0 = _G.CTypeCast:findText(rootNode, "Text_4_0");
    --newText_4_0 = _G.RichText:create(Text_4_0);	
	
	Text_42_0:setString(_G.TextManager():getText("huodong_time"));
    Text_4:setString(_G.TextManager():getText("huodong_tips1"));
    Text_4_0:setString(_G.TextManager():getText("huodong_tips2"));
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)

	if _ue == _G.UE_SHOW then
		this:show();
		_G.sendC2SCmd("limitBuy:openUi:"..uuid);
		_G.print("--- xianshimiaosha - 222222222222222222222222222");
		--initData();
	elseif _ue == _G.UE_HIDE then
		
	elseif _ue == _G.UE_RECEIVE_BROADCAST then
		
	elseif(_ue == _G.UE_UPDATE) then
		
	end

end
function initData()

end
function onLoadJson(_result, _jsonString)
	local content =_G.cjson.decode(_jsonString);
	daoju_list1:removeAllItems();
	local startTime = content["startTime"]                
    local endTime = content["endTime"]
	local times = content["nowTime"]
    local limitBuyInfoList = content["limitBuyInfoList"]
	setHuodongTime(startTime,times,endTime);
	  
	_G.print("--- xianshimiaosha_onLoadJson1 - ".._result);
	_G.print("--- xianshimiaosha_onLoadJson2 - ".._jsonString);
	
    for k,j in _G.pairs(limitBuyInfoList) do
	    local oldPrice = j["oldPrice"]
		local newPrice = j["newPrice"];
		local playerBuyCount = j["playerBuyCount"];
		local playerCount = j["playerCount"];
		local serviceBuyCount = j["serviceBuyCount"];
		local serviceCount = j["serviceCount"];
		local buyId = j["buyId"];
		
		local newLayout = daoju_Layout:clone();
				daoju_list1:pushBackCustomItem(newLayout);
				setReward(newLayout,k,j)
		local  Button_goumai2 = _G.CTypeCast:findButton(newLayout, "Button_goumai2");
		Button_goumai2:setUserString("buyId",buyId);
	    local  Text_2 = _G.CTypeCast:findText(newLayout, "Text_2");
		--newText_2 = _G.RichText:create(Text_2);
	    local  Text_2_0 = _G.CTypeCast:findText(newLayout, "Text_2_0");
		--newText_2_0 = _G.RichText:create(Text_2_0);
		local  Text_33 = _G.CTypeCast:findText(newLayout, "Text_33");
		local  Text_32 = _G.CTypeCast:findText(newLayout, "Text_32");
	    Text_2:setString(_G.TextManager():getText("huodong_quanfu")..serviceCount.."/"..serviceBuyCount.._G.TextManager():getText("huodong_ci"));
	    Text_2_0:setString("(".._G.TextManager():getText("huodong_geren")..playerCount.."/"..playerBuyCount..")");
	    Text_33:setString(_G.TextManager():getText("huodong_xianjia"));
		Text_32:setString(_G.TextManager():getText("huodong_yuanjia"));
		local  Text_yuanjia2 = _G.CTypeCast:findText(newLayout, "Text_yuanjia2");
	    local  Text_xianjia2 = _G.CTypeCast:findText(newLayout, "Text_xianjia2");
	    Text_yuanjia2:setText(oldPrice);
	    Text_xianjia2:setText(newPrice);
	  
end		
	  
	  end
	
-- 根据秒数返回时间串
function getTimeString(time)
    local hours = Math.floor(time / 3600)
    local minutes = Math.floor((time % 3600) / 60)
    local seconds = Math.floor(time % 60)
    if(hours < 10) then hours = "0"..hours end
    if(minutes < 10) then  minutes = "0"..minutes end
    if(seconds < 10) then seconds = "0"..seconds end 
    local time = ""..hours..":"..minutes..":"..seconds
    return time
end

function setHuodongTime(_startTime, _nowTime, _endTime)
        
	  local endTimeTab = _G.os.date("*t",_G.math.ceil(_endTime / 1000))
	  local startTimeTab = _G.os.date("*t",_G.math.ceil(_startTime / 1000))
	  
	  local endTimeStr = addZero(endTimeTab.year).."-"..addZero(endTimeTab.month).."-"..addZero(endTimeTab.day).." "..addZero(endTimeTab.hour)..":"..addZero(endTimeTab.min)..":"..addZero(endTimeTab.sec)
	  local startTimeTimeStr = addZero(startTimeTab.year).."-"..addZero(startTimeTab.month).."-"..addZero(startTimeTab.day).." "..addZero(startTimeTab.hour)..":"..addZero(startTimeTab.min)..":"..addZero(startTimeTab.sec)
	  
	  setLeftTime(_G.math.ceil((_endTime - _nowTime) / 1000))
end

function addZero(_arg)
    return (_arg >= 10 and {_arg} or {"0".._arg})[1]
end

function setLeftTime(_left)
     
	 _G.print("syr_leftTime".._left)
	if(_left > 0) then
	    _G.SuperTools():removeAllCountDown(this:getName())
		_G.SuperTools():createCountDown(_left, "syr_leftTime", _G.UE_UPDATE_DATA, this:getName(), Text_42);
	else	
		Text_42:setString("00：00：00：00");
	end
end
function setReward(newLayout,index,_list)
	
	for i = 1 , 3 do
		reward_tab[i]= {}	
        reward_tab[i].bg = _G.CTypeCast:findLayout(newLayout, "vip_item"..i);
		reward_tab[i].kuang_bg = _G.CTypeCast:findImageView(newLayout, "vip_item_bg"..i);
		reward_tab[i].kuang = _G.CTypeCast:findImageView(newLayout, "vip_item_k"..i);
		reward_tab[i].photo = _G.CTypeCast:findImageView(newLayout, "vip_item2_tp"..i);
		reward_tab[i].tx = _G.CTypeCast:findTextBMFont(newLayout, "vip_item2_num"..i);
		reward_tab[i].bg:setVisible(false)	
           		
	end
	
	local rewards = _list["awards"]
	local rewardMsg = getItemMsg(rewards)
	for i,v in _G.pairs(rewardMsg) do
		reward_tab[i].bg:setVisible(true);
		reward_tab[i].kuang_bg:loadTexture(v.bgIcon)
		reward_tab[i].kuang:loadTexture(v.kuangIcon);
		reward_tab[i].photo:loadTexture(v.photoId);
		reward_tab[i].tx:setText("x"..v.num);
		reward_tab[i].bg:setUserString("id",v.itemUserString);
	end
end
 
function getItemMsg(_items)

	itemMsg = {}
    for a,b in _G.pairs(_items) do

		local Type = b["t"];
		local ItemId = b["id"];
		local starLv = b["s"];
		local num = b["v"];
    
		local itemBase;
		local photoId;
		local name;
	    local kuangIcon
		local bgIcon;
		local itemUserString;
	    itemMsg[a] = {}
	
		if 0 == Type then  															--金币
			itemBase = _G.ItemTable():getItemById("8717");	
			ItemId = "8717"
			photoId = itemBase.photoId
			name = itemBase.name 
		elseif 1 == Type then 														--钻石
			itemBase = _G.ItemTable():getItemById("8719");
			ItemId = "8719"
			photoId = itemBase.photoId
			name = itemBase.name
		elseif 4 == Type then 														--道具
			itemBase = _G.ItemTable():getItemById(ItemId);
			photoId = itemBase.photoId
			name = itemBase.name
		elseif 5 == Type then 														--英雄
			local heroData = _G.HeroTable():getItemById(ItemId);
			name = heroData.name;
			photoId =  heroData.photoId;
			itemUserString = "item-"..ItemId.."-"..starLv
		elseif 8 == Type then 														--徽章
			itemBase = _G.ItemTable():getItemById("8721");
			ItemId = "8721";
			photoId = itemBase.photoId
			name = itemBase.name
		elseif 18 == Type then 														--龙魂
			--itemBase = _G.ItemTable():getItemById("8721");
			--ItemId = "8721";
			photoId = "30019"
			name = _G.TextManager():getText("yyhd_longhun_tips6")
		elseif 19 == Type then 														--万能碎片
			--itemBase = _G.ItemTable():getItemById("8721");
			ItemId = "8165";
			photoId = "30046"
			name = _G.TextManager():getText("yzwdh_shengli_jiangli")
			starLv = 7
		end
		if Type~= 5 then
			itemUserString = "item-"..ItemId
		end
		kuangIcon = _G.getPinjieColor(starLv);
		bgIcon = _G.getPinjieBackground(starLv);
		
		itemMsg[a].photoId = photoId
		itemMsg[a].name = name
		itemMsg[a].num = num
		itemMsg[a].kuangIcon = kuangIcon
		itemMsg[a].bgIcon = bgIcon
		itemMsg[a].itemUserString = ItemId
	end
	return itemMsg
end

function onClick(_sender)
	local name = _sender:getName();
		_G.print("===========onClick name:"..name);
	if name == "Button_backva" then
		--_G.UIManager():FireEvent(_G.UE_SHOW, "main");
		--this:hide();
		--daoju_list1:removeAllItems();
		this:close();
		_G.UIManager():FireEvent(_G.UE_SHOW, "main");
		_G.print("===========onClick name:"..name);
		
	elseif name == "Button_goumai2" then
		local buyId  =	_sender:getUserString("buyId");
		  _G.sendC2SCmd("limitBuy:buy:"..buyId..":"..uuid);
		_G.print("===========onClick name:"..buyId); 
	elseif _G.string.find(name,"vip_item") ~= nil then
		local id = _sender:getUserString("id");
		_G.print("===========onClick name:11111111111111111111111111"..id); 
		_G.UIManager():FireEvent1s(_G.UE_SHOW, id, "tanchu_tips"); 
	  
	end	

end

