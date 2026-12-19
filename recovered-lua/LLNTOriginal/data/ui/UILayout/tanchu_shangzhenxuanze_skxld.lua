
local heroItemLayout = nil;
local heroItemUseItemLayout = nil;
local heroItem = nil;
local useType = "";
local curTeamSeat = -1;
local hasSelectHeroId = "";
local useItemId = -1;     --使用的物品bagId
local useItemSec = -1;    --使用物品的类别
local lastIndex = -1;     --点击英雄的索引
local lastHeroItem = nil; --点击英雄控件
local allHeroDataTab = {}; --记录英雄信息
local heroTableView = nil;
local size = -1;
local curHeroId = nil;

local isNeedJumpNiuDan = true;

--local isFromYZWDH = false  --是否宇宙武道会替换上阵英雄
local isFromSKXLD  = false   --是否来自时空巡逻队的
--local heroInfo = nil
local nameUpId = nil;
local isReplaceMember = false; --是否下阵
function init()
	local thisLayout = this:getLayout();
	heroList = _G.CTypeCast:findListView(thisLayout, "heroList");
	btn_back = _G.CTypeCast:findButton(thisLayout, "btn_back");
	
	local layer = _G.UIManager():getUIViewByName("Item_shangzhenxuanze_skxld"):getLayout():findChildByName("itemLayout");
	heroItemLayout = _G.CTypeCast:cast_Layout(layer);
	local heroLv = _G.CTypeCast:findText(heroItemLayout, "heroLv");
	_G.RichText:create(heroLv);
	
	layer = _G.UIManager():getUIViewByName("Item_yingxiong_jingyan"):getLayout():findChildByName("itemLayout");
	heroItemUseItemLayout = _G.CTypeCast:cast_Layout(layer);
	heroLv = _G.CTypeCast:findText(heroItemUseItemLayout, "heroLv");
	_G.RichText:create(heroLv);
	
	heroItem = heroItemLayout;
	uuid = _G.UserManager():getUuid();

end

function onLuaEvent(_ue, _arg0, _arg1, _arg2,_arg3)

	if _ue == _G.UE_SHOW then
		this:show();
		isReplaceMember = false;
		_G.print("++++++++++++++++++++++++++++++++===show");
		useType = _arg0;
		curHeroId =  _arg3;
		_G.print("++++++++++++++++++++++++++++++++===curHeroId"..curHeroId);
		--isFromYZWDH = false
		isFromSKXLD = true;
		if useType == "newMember" or useType == "replaceMember" then     --上阵或替换英雄
			curTeamSeat = _arg1;
			nameUpId = _arg2;
			heroItem = heroItemLayout;
			if useType == "replaceMember" then --下阵
			   isReplaceMember = true;
			
			-- = _G.TeamManager():isExistInTeam(heroId);
			--if _arg2 ~= nil and _arg2 == "yzwdh" then
				--isFromYZWDH = true
			--else
				--isFromYZWDH = false
			end
		elseif useType == "newFriend" then
			curTeamSeat = _arg1;
			heroItem = heroItemLayout;
		elseif useType == "selectHeroToZhuanShen" then
			hasSelectHeroId = _arg1;
			heroItem = heroItemLayout;
		elseif useType == "increaseExp" then   --对英雄使用经验药水
			useItemId = _arg1;
			useItemSec = _G.tonumber(_arg2);
			heroItem = heroItemUseItemLayout;
		end
		--if isFromYZWDH then
			--_G.sendC2SCmd("pvp:universePvp:heroInfo");
		--else
			--initData();
		--end
		--获取上阵英雄
		--_G.sendC2SCmd("universeTask:sendHeroState:"..uuid);
		 initData();
	elseif _ue == _G.UE_HIDE then
		closeUI();
	elseif _ue == _G.UE_UPDATE then   --使用经验药水后更新
		if _arg0 == "removeListItem" then
		--	heroList:removeAllItems();
			heroList:removeAllChildren();
			heroTableView = nil;
			return;
		elseif _arg0 == "jumpToNiuDan2" then
			jumpToNiuDan();
			return;
		end
	
		local itemId = _G.tonumber(_arg0);        --使用物品的id, 不是bagId
		local itemBase = _G.ItemTable():getItemById(itemId);

		if useItemSec ~= itemBase.category2 then 
			return;
		end
		
		if useItemSec == 103 then       --经验药水
			heroRefresh();
		end
	elseif _ue == _G.UE_RECEIVE_BROADCAST then
		
	end

end

function onLoadJson(_result, _jsonString)
	if(_jsonString == nil) then
		return;
	end
	_G.print("shangzhenyingxiong jsonString:" .. _jsonString);
	--local content = _G.cjson.decode(_jsonString);
	
end

function onClick(_sender)
	local name = _sender:getName();
	if name == "btn_back" then
		closeUI();
	end
	
end

--action回调接口
function ActionTimeLine_onFinished(_animationName, _key)
	_G.print("==============_animationName:".._animationName.."   _key:".._key);
	if _key == "BasicAction" then
		if _animationName == "animation0" then
		   _G.MyTimer():registerAgent("isNeedJumpToNiuDan", "isNeedJumpToNiuDan", this:getName(), 0.2, 1);
		end
	end
end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	--_sender 对应list , _touchSender 对应点中的控件 
	local name = _sender:getName();
	-- if name == "heroList" then
		-- _G.print("sender name = ".._touchSender:getName());
		-- local str = _touchSender:getUserString("MyIndex");
		-- selectItem(_curIndex, _G.tonumber(str), _touchSender);
		
	-- end
end

function setTableViewCell(_layout, _row)
	for i = 0, 2 do
		local index = _row * 3 + i;
		local item = _layout:getChildByName(""..i);
		item = _G.CTypeCast:cast_Layout(item);
		
		if index < size then 		
			heroDataParse(index, item);
		else
			item:setVisible(false);
		end
	end
end

-- function CustomTableViewCell_onTouch(_touchWidget, _row, _itemLayout)
	
	-- local col = _touchWidget:getUserString("MyIndex"); --名字就是列
	-- _G.print("row: " .. _row);
	-- _G.print("col: " .. col);
	-- _G.print("_touchWidget: ".._touchWidget:getName());
	-- local index = _row * 3 + _G.tonumber(col);
	-- selectItem(_row, _G.tonumber(col), _touchWidget, _itemLayout);
-- end

function CustomTableViewCell_onTouch2(_touchWidget, _row, _itemLayout, _touchType)
	local col = _touchWidget:getUserString("MyIndex");
	-- _G.print("row: " .. _row);
	-- _G.print("col: " .. col);
	-- _G.print("_touchWidget: ".._touchWidget:getName());
	local index = _row * 3 + _G.tonumber(col);

	--touchType   0 begin  1 move  2 end  3 cancel

	if useType == "increaseExp" then 
	--	_G.print("----------CustomTableViewCell_onTouch2  piece  touchType " .._touchType);
		lastIndex = index;
		lastHeroItem = _itemLayout;
		_G.print("-----piece  touchType " .._touchType.." row = ".._row.." col = "..col);
		if _G.SuperTools():setDribble(_touchType, "heroIncreaseExp", this) == true then
			heroIncreaseExp();
		end
	else
		if _touchType == 2 then 
			selectItem(_row, _G.tonumber(col), _touchWidget, _itemLayout);
		end
	end
end

function initData()
    _G.print("initData");
	isNeedJumpNiuDan = true;
	_G.TeamManager():updateCallHeroMap();   --不先打开队伍界面的话数组会为空，这里强刷一下数据
	
	_G.print("==================useType:"..useType);
	if useType == "newMember" or useType ==  "replaceMember" then    
		--_G.SuperTools():setValue("_CMType_ChangeTeam", curTeamSeat.."");
		_G.TeamManager():setSkxldBattleLv(_G.SKXLD_LV_MIX);  --设置上阵的最低等级
		_G.TeamManager():setSkxldCurHeroId(curHeroId);  --设置当前的heroid
		_G.TeamManager():setSkxldCurTaskId(nameUpId); --当前任务ID
		_G.TeamManager():setCallMapType(_G._CMType_Skxld); --剔除已经派遣任务的英雄id
	elseif useType == "newFriend" then
		_G.TeamManager():setCallMapType(_G._CMType_ChangeFriends);
	elseif useType == "selectHeroToZhuanShen" then
		_G.SuperTools():setValue("selectHeroToZhuanShen", hasSelectHeroId);
		_G.TeamManager():setCallMapType(_G._CMType_ZhuanShen);
	elseif useType == "increaseExp" then
		_G.TeamManager():setCallMapType(_G._CMType_IncreaseExp);
	end
	
	size = _G.TeamManager():getHeroToCallSize();
	_G.print(" ------------------------ curType heroSize:"..size);
	
--	heroList:removeAllItems();
	heroList:removeAllChildren();
	heroTableView = _G.CustomTableView:create(heroList, _G.math.ceil(size / 3), heroItem, 3); 
	
	_G.print("===============size:"..size);
	
	-- for i = 0, size - 1 do
		-- local row = i / 3;--行
		-- local col = _G.SuperTools():rem(i, 3);--列
		-- local needItem = nil;
		-- if col == 0 then
			-- local newLayout = _G.SuperTools():buildArrangeLayout(heroItem, 3, 2);
			-- heroList:pushBackCustomItem(newLayout);
			-- needItem = newLayout:getChildByName("0");
		-- else
			-- needItem = heroList:getItem(row):getChildByName(""..col);
		-- end

	-- end
	
--	heroList:jumpToTop();
	
end

function heroDataParse(index, needItem)
	
	needItem:setVisible(true);
	local heroProp = _G.TeamManager():getHeroPropFromCallMap(index);
	local heroBasicProp = heroProp:getHeroData();
	local heroId = heroProp:getInstanceId();
--	_G.print("============size:"..size.."  index:"..index.." heroId:"..heroId);
	--hasTeam heroIcon heroName heroLv <ball1-ball7> noProp prop percentage1 percentage2 btn_left btn_center btn_right
	local hasTeam = needItem:findChildByName("hasTeam");
	local hasJiBan= needItem:findChildByName("hasTeam_1");
	local existShangZhengTeam = _G.TeamManager():isExistShangZheng(heroId); --是否在已上阵但未执行的队伍中
	local existFriendsFlag = _G.TeamManager():isExistInFriends(heroId);
	local heroIcon = _G.CTypeCast:findImageView(needItem, "heroIcon");
	heroIcon:loadTexture(""..heroBasicProp.photoId);--7002
	local heroKuang = _G.CTypeCast:findImageView(needItem, "heroKuang");
	heroKuang:loadTexture(_G.getPinjieColor(heroProp:getStar()));
	local heroBackground = _G.CTypeCast:findImageView(needItem, "heroBackground");
	heroBackground:loadTexture(_G.getPinjieBackground(heroProp:getStar()));
	local heroName = _G.CTypeCast:findText(needItem, "heroName");
	heroName:setString(heroBasicProp.name);--超级赛亚人悟空
--	local heroLv = _G.CTypeCast:findText(needItem, "heroLv");
	local newHeroLv = _G.CTypeCast:findRichText(needItem, "heroLv_richText");
	local msgStr = "Lv."..heroProp:getLevel();
	local heroRebirthLv = heroProp:getRebirthLv();
	local heroStrengthenLv = heroProp:getStrengthenLv();
	if heroRebirthLv > 0 then
		msgStr = msgStr.."  #26fef1"..heroRebirthLv.._G.TextManager():getText("zhuan");
	end
	if heroStrengthenLv > 0 then
		msgStr = msgStr.."  #26fef1+"..heroStrengthenLv;
	end
	newHeroLv:setString(msgStr);
	local heroJob = _G.CTypeCast:findImageView(needItem, "heroJob");
	heroJob:loadTexture(""..heroBasicProp.jobIcon);
		
	local ballList = {};
	for i = 0, 6 do
		ballList[i] = _G.CTypeCast:findImageView(needItem, "ball"..(i + 1));
	end
	setBallNum(ballList, heroProp:getStar());
    local zhangli_des = _G.CTypeCast:findText(needItem, "zhangli_des"); --战力
	local roleFight = _G.CTypeCast:findTextBMFont(needItem, "roleFight"); 
	zhangli_des:setString(_G.TextManager():getText("power"));
	
    
	local curHeroFinalProp = _G.HeroManager():getHeroFromCallMap(heroId):getFightDataForView(true); --显示战力数值
	local fightPower = curHeroFinalProp.fightPower;
	roleFight:setString(fightPower);	
	
	if _G.SuperTools():isBelongStringSet(useType, "newMember,replaceMember,newFriend,selectHeroToZhuanShen") == true then
		local noProp = needItem:findChildByName("noProp");
		local prop = needItem:findChildByName("prop");
		noProp:setVisible(false);
		prop:setVisible(false);
		local percentage1 = _G.CTypeCast:findText(needItem, "percentage1");
		local percentage2 = _G.CTypeCast:findText(needItem, "percentage2");
		percentage1:setVisible(false);
		percentage2:setVisible(false);
		local btn_left = _G.CTypeCast:findButton(needItem, "btn_left");
		local btn_center = _G.CTypeCast:findButton(needItem, "btn_center");
		local btn_right = _G.CTypeCast:findButton(needItem, "btn_right");
			
		local leftIcon = _G.CTypeCast:findImageView(needItem, "leftIcon");
		local centerIcon = _G.CTypeCast:findImageView(needItem, "centerIcon");
		local rightIcon = _G.CTypeCast:findImageView(needItem, "rightIcon");

		local szxz_attack_txt = _G.CTypeCast:findText(needItem, "szxz_attack_txt");
		local szxz_hp_txt = _G.CTypeCast:findText(needItem, "szxz_hp_txt");
		local szxz_noprop_txt = _G.CTypeCast:findText(needItem, "szxz_noprop_txt");
		szxz_attack_txt:setVisible(false);
		szxz_hp_txt:setVisible(false);
		szxz_noprop_txt:setVisible(false);
		
		local propImage = _G.CTypeCast:findImageView(needItem,"propImage")
		local hpImage = _G.CTypeCast:findImageView(needItem,"hpImage")
		local deathLayout = _G.CTypeCast:findLayout(needItem,"deathLayout")
		local hpProgress = _G.CTypeCast:findLoadingBar(needItem,"hpProgress")
		deathLayout:setVisible(false)
		--if isFromYZWDH then
			hpImage:setVisible(false)
			propImage:setVisible(false)
		--else
			--hpImage:setVisible(false)
			--propImage:setVisible(true)			
		--end
		
		szxz_attack_txt:setVisible(false)
		szxz_hp_txt:setVisible(false)
		szxz_noprop_txt:setVisible(false)
			
		if useType == "newMember" or useType == "replaceMember" then    
			--noProp:setVisible(true);
			--prop:setVisible(not noProp:isVisible());
			--percentage1:setString("+10%");
			--percentage2:setString("+10%");
			btn_left:setVisible(false);
			btn_center:setVisible(true);
			btn_right:setVisible(false);
			hasTeam:setVisible(existShangZhengTeam);
			if existShangZhengTeam then
				centerIcon:loadTexture("8143");--下阵图标
				hasJiBan:setVisible(false);
			else
				centerIcon:loadTexture("8142");--上阵图标
				isNeedJumpNiuDan = false;	--有选择,就不用跳转了
				if _G.TeamManager():isExitJiBanHeroList(heroId) then
				   hasJiBan:setVisible(true);
				else 
				   hasJiBan:setVisible(false);
				end
				
			end
			
			--if existTeamFlag then --已在队伍中的都设置不可选择上阵
			    --deathLayout:setVisible(true)
				--btn_center:setVisible(false)
				--needItem:setEnabled(false)
			--end
							
			--local heroIdStr = ""..heroId
			    --_G.print(" -------------heroId:"..heroIdStr)
				--for k,v in _G.pairs(heroInfo) do --正在执行活动的英雄不可以上阵
					--local instantId = v;
					--local heroIdStr = ""..heroId
					--_G.print("instantId:"..instantId);
					--if instantId == heroId then
							--deathLayout:setVisible(true)
							--btn_center:setVisible(false)
							--needItem:setEnabled(false)
						--end
						
				--end
			
			
		elseif useType == "newFriend" then   
			--noProp:setVisible(false);
			--prop:setVisible(not noProp:isVisible());
			btn_left:setVisible(true);
			btn_center:setVisible(false);
			btn_right:setVisible(true);
			hasTeam:setVisible(existTeamFlag);
			leftIcon:loadTexture("8409");
			if existFriendsFlag == false then
				rightIcon:loadTexture("8139");--装上图标
				isNeedJumpNiuDan = false;	--有选择,就不用跳转了
			else	
				rightIcon:loadTexture("8140");--卸下图标
			end
			local str1, str2 = getBuffData(heroProp);
			--percentage1:setString(str1);
			--percentage2:setString(str2);
			
		elseif useType == "selectHeroToZhuanShen" then   
			--noProp:setVisible(true);
			--prop:setVisible(not noProp:isVisible());
			--percentage1:setString("+10%");
			--percentage2:setString("+10%");
			btn_left:setVisible(false);
			btn_center:setVisible(true);
			if hasSelectHeroId == heroId then
				btn_center:setTouchEnabled(false);
				_G.SuperTools():batchSetColor(btn_center, _G.Color3B.GRAY);
			else
				btn_center:setTouchEnabled(true);
				_G.SuperTools():batchSetColor(btn_center, _G.Color3B.WHITE);
			end
			btn_right:setVisible(false);
			hasTeam:setVisible(existTeamFlag);
			centerIcon:loadTexture("8139");			
		end
	end		
		
	if useType == "increaseExp" then   
			
		local curExp = heroProp:getExp();
		local lv = heroProp:getLevel();
		local maxExp = _G.ExpTable():getExpDataByLv(lv).heroExp;
			
		local heroExp = _G.CTypeCast:findLoadingBar(needItem, "heroExp");
		local btn_use = _G.CTypeCast:findButton(needItem, "btn_use");
		local hasTeam = _G.CTypeCast:findImageView(needItem, "hasTeam");
		hasTeam:setVisible(existTeamFlag or existFriendsFlag);			
				
		heroExp:setPercent(curExp * 100 / maxExp);
		btn_use:setVisible(true);
	end
	
end

--获取buff数据
function getBuffData(_heroProp)
	local attack_up = "0%";
	local hp_up = "0%";
	if _heroProp ~= nil then
		local str = _heroProp:getStar().."_".._heroProp:getStrengthenLv();
		local pData = _G.PartnerTable():getItemByName(str);
		local bData = _G.BufferTable():getItemById(pData.buffId);
		local size = _G.SuperTools():splitStringSize(bData.attributeStr, ";");
		for i = 0, size - 1 do
			local itemStr = _G.SuperTools():splitString(bData.attributeStr, ";", i);
			if _G.SuperTools():splitString(itemStr, ",", 0) == "attack" then
				attack_up = _G.SuperTools():splitString(itemStr, ",", 1);
			elseif _G.SuperTools():splitString(itemStr, ",", 0) == "hpmaxadd" then
				hp_up = _G.SuperTools():splitString(itemStr, ",", 1);
			end
		end
		
		local rebirthLv = _heroProp:getRebirthLv();
		if rebirthLv > 0 then
			local rebirthData = _G.RebirthTable():getItemByLv(rebirthLv);
			if rebirthData ~= nil then
				local buffTmp = _G.BufferTable():getItemById(rebirthData.extraBuff);
				if buffTmp ~= nil then
					local tempAttackUp, tempHpUp = resolveBuffData(buffTmp.attributeStr);
					attack_up = (_G.tonumber(_G.SuperTools():splitString(attack_up, "%", 0)) + tempAttackUp * 100) .. "%";
					hp_up = (_G.tonumber(_G.SuperTools():splitString(hp_up, "%", 0)) + tempHpUp * 100) .. "%";
				end
			end
		end
		
		--[[
		if rebirthLv == 1 then
			attack_up = (_G.tonumber(_G.SuperTools():splitString(attack_up, "%", 0)) + 0.1 * 100) .. "%";
			hp_up = (_G.tonumber(_G.SuperTools():splitString(hp_up, "%", 0)) + 0.1 * 100) .. "%";
		elseif rebirthLv == 2 then
			attack_up = (_G.tonumber(_G.SuperTools():splitString(attack_up, "%", 0)) + 0.3 * 100) .. "%";
			hp_up = (_G.tonumber(_G.SuperTools():splitString(hp_up, "%", 0)) + 0.3 * 100) .. "%";
		end
		--]]
	end
	-- ===== TU CHAT CAO: Tieu Dong Ban cong 30% thay vi 20% (buff x 1.5) =====
	-- Cung mot khoi nhu bianqiang_xiaohuoban.lua. `getBuffData` co o 5 FILE khac nhau,
	-- va cac man chon tieu dong ban dung BAN RIENG cua no -> va mot file la chua du
	-- (nguoi choi van thay 20%).
	if _heroProp ~= nil then
		local TU_CHAT_CAO_IDS = {[10075]=true,[110075]=true,[210075]=true,[10077]=true,[10079]=true};
		local cao = false;
		local ok, hd = _G.pcall(function() return _heroProp:getHeroData(); end);
		if ok and hd ~= nil then
			local tc = _G.tonumber(hd.intelligence);
			if tc ~= nil and tc >= 43 then cao = true; end
			local hid = _G.tonumber(hd.id);
			if hid ~= nil and TU_CHAT_CAO_IDS[hid] then cao = true; end
		end
		if not cao then
			local ok2, hid2 = _G.pcall(function() return _heroProp:getHeroId(); end);
			if ok2 and hid2 ~= nil and TU_CHAT_CAO_IDS[_G.tonumber(hid2)] then cao = true; end
		end
		if cao then
			local a = _G.tonumber(_G.SuperTools():splitString(attack_up, "%", 0)) or 0;
			local h = _G.tonumber(_G.SuperTools():splitString(hp_up, "%", 0)) or 0;
			attack_up = _G.string.format("%.1f", a * 1.5) .. "%";
			hp_up = _G.string.format("%.1f", h * 1.5) .. "%";
		end
	end
	attack_up = "+"..attack_up;
	hp_up = "+"..hp_up;
	return attack_up, hp_up;
end

--解析buff数据
function resolveBuffData(_buffStr)
	--attack,1.5%,1;hpmaxadd,1.5%
	local attackUp = 0;
	local hpmaxaddUp = 0;
	local size = _G.SuperTools():splitStringSize(_buffStr, ";");
	for i = 0, size do
		local item = _G.SuperTools():splitString(_buffStr, ";", i);
		local flag = _G.SuperTools():splitString(item, ",", 0);
		local value = _G.SuperTools():splitString(item, ",", 1);
		if flag == "attack" then
			attackUp = _G.tonumber(_G.SuperTools():splitString(value, "%", 0)) / 100;
		elseif flag == "hpmaxadd" then
			hpmaxaddUp = _G.tonumber(_G.SuperTools():splitString(value, "%", 0)) / 100;
		end
	end
	_G.print("-------resolveBuffData----->attackUp:"..attackUp.."   hpmaxaddUp:"..hpmaxaddUp);
	return attackUp, hpmaxaddUp;
end

--设置龙珠数量
function setBallNum(_list, _num)
	for i = 0, #_list do
		if i < _num then
			_list[i]:loadTexture("5005");
		else
			_list[i]:loadTexture("5006");
		end
	end
end

function selectItem(_row, _col, _touchSender, _itemLayout)
	_G.print("===============_row:".._row.."   _col:".._col);
	local name = _touchSender:getName();
	local index = _row * 3 + _col;
	local heroProp = _G.TeamManager():getHeroPropFromCallMap(index);
	local heroId = heroProp:getInstanceId();
	_G.print("heroId "..heroId);
	
	lastIndex = index;
	lastHeroItem = _itemLayout;
	if useType == "newMember" or useType == "replaceMember" then   --上阵或替换英雄
		local flag = _G.TeamManager():isExistShangZheng(heroId); --是否在派遣队伍中
		local num = _G.TeamManager():getMemberNum();
		--if flag == true and num <= 1 then
			--_G.print("this is last one!!!");
			--_G.MsgBox():addConfirmAgain2("", _G.TextManager():getText("tempEmptyError"), "", "");
			--return;
		--end
		local needUpdateSeat = -1;
		if flag == true then   ----取消派遣英雄
			
			--local seat = _G.TeamManager():quitTeam(heroId);
			--needUpdateSeat = 0; 
		   
			local msg = "universeTask:outIntoHero:"..heroId;
			_G.sendC2SCmd(msg);
			--_G.UIManager():FireEvent1f(_G.UE_UPDATE, 0, "bianqiang_fuwen");
			--_G.UIManager():FireEvent1f(_G.UE_RECEIVE_BROADCAST, 0, "bianqiang_xiulian");  --@jt 

			--_G.GameMachine():clearHeroFightEffect(heroId);	--下阵的时候释放掉战斗里面的英雄技能特效（退出战斗没释放的）
		else  --上阵
			--if useType == "newMember" then
				--派遣英雄
				--local seat = _G.TeamManager():joinTeam(heroId);	
				--needUpdateSeat = seat;
			    local msg = "universeTask:goIntoHero:"..nameUpId..":"..heroId;
				_G.sendC2SCmd(msg);
				--_G.UIManager():FireEvent1f(_G.UE_UPDATE, seat, "bianqiang_fuwen");
				--_G.UIManager():FireEvent1f(_G.UE_RECEIVE_BROADCAST, seat, "bianqiang_xiulian");
			-- elseif useType == "replaceMember" then
				--更换英雄
				--local lastId = _G.TeamManager():setHeroSeating(curTeamSeat, heroId);
				--needUpdateSeat = curTeamSeat;
				--local msg = "player:switchTeamMember:"..heroId..":"..curTeamSeat;
				--_G.sendC2SCmd(msg);
				--_G.UIManager():FireEvent1f(_G.UE_UPDATE, curTeamSeat, "bianqiang_fuwen");
				--_G.UIManager():FireEvent1f(_G.UE_RECEIVE_BROADCAST, curTeamSeat, "bianqiang_xiulian");

				--_G.GameMachine():clearHeroFightEffect(lastId); --下阵的时候释放掉战斗里面的英雄技能特效（退出战斗没释放的）
			--end
		end
		--local uiName = this:getUserString("SrcUIName", true);
		--_G.print("=========update ui:"..uiName.."    useType:"..useType.."   needUpdateSeat:"..needUpdateSeat);
		_G.UIManager():FireEvent2s(_G.UE_UPDATE, useType, ""..needUpdateSeat, uiName);
		closeUI();
		
	elseif useType == "newFriend" then
		if name == "btn_left" then	--强化
			local uiName = this:getUserString("SrcUIName", true);
			_G.UIManager():getUIViewByName("yingxiong_shengjie"):setUserString("SrcUIName", uiName);
			_G.UIManager():FireEvent1s(_G.UE_SHOW, heroId, "yingxiong_shengjie");
		elseif name == "btn_right" then	--放入\卸下
			local existFriendsFlag = _G.TeamManager():isExistInFriends(heroId);
			if existFriendsFlag == false then	--放入
				--判断当前点击进来的位置是否有英雄先
				local curSeatHeroId = _G.TeamManager():getFriendIdByIndex(curTeamSeat);
				if curSeatHeroId ~= "" then
					--移除旧的
					_G.TeamManager():removeFriend(curSeatHeroId);
				end
				local seat = _G.TeamManager():addFriend(heroId);
				if seat ~= -1 then
					local msg = "player:switchSupportMember:"..heroId..":"..seat;
					_G.sendC2SCmd(msg);
				end
			else								--卸下
				local msg = "player:switchSupportMember:"..heroId..":-1"
				_G.sendC2SCmd(msg);
				_G.TeamManager():removeFriend(heroId);
				--特殊处理
				--记录空位之后的英雄ID
				local _emptyTb = {}
				for i = 0, 7 do
					local insId = _G.TeamManager():getFriendIdByIndex(i)
					if insId ~= "" then
						_G.table.insert(_emptyTb, insId)
					end
				end
				_G.TeamManager():clearFriends()
				for i, v in _G.ipairs(_emptyTb) do
					_G.TeamManager():addFriend(v)
				end
			end
			_G.UIManager():FireEvent1s(_G.UE_UPDATE, "updateFriends", "bianqiang_xiaohuoban");
		end
		closeUI();
	elseif useType == "selectHeroToZhuanShen" then
		if name == "btn_center" then
			local heroProp = _G.TeamManager():getHeroPropFromCallMap(index);
			_G.UIManager():FireEvent2s(_G.UE_UPDATE, "updateHero", heroProp:getInstanceId(), "yingxiong_zhuansheng");
		end
		closeUI();
	elseif useType == "increaseExp" then
		heroIncreaseExp();	
		
	end	
end

--对目标英雄使用经验药水
function heroIncreaseExp()
	local heroProp = _G.TeamManager():getHeroPropFromCallMap(lastIndex);
	local item = _G.BagManager():getItemByBagId(useItemId);    --获取经验药水
	if item ~= nil then 
		_G.print("-------------------item num = "..item.num);
		local heroId = heroProp:getInstanceId();
		local heroLv = heroProp:getLevel();
		local teamLv = _G.UserManager():getLevel();
		local maxExp = _G.ExpTable():getExpDataByLv(heroLv).heroExp;
		local curExp = heroProp:getExp();
	
		local canEat = false;          --英雄等级小于团队等级才可使用
		if heroLv < teamLv then
		  	canEat = true
		elseif heroLv == teamLv then
			if curExp < maxExp then
			  	canEat = true
			end
		else
			canEat = false
		end
		
		if canEat == true then 
			local itemNum = 1;
			local msg = "item:use:"..useItemId..":"..itemNum..":"..heroId;
			_G.print("item use msg = "..msg);
			_G.sendC2SCmd(msg);
		else
			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("heroLvOverTeamLv"), "", "", "tanchukuang");
		end
		
	else 
		_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("useOut"), "", "", "tanchukuang");
	end
end

function heroRefresh()
	
	local row = lastIndex / 3;--行
	local col = _G.SuperTools():rem(lastIndex, 3);--列
	local heroProp = _G.TeamManager():getHeroPropFromCallMap(lastIndex);
	
	if lastHeroItem ~= nil and heroProp ~= nil then 
		local heroId = heroProp:getInstanceId();
		local Lv = heroProp:getLevel();
		local maxExp = _G.ExpTable():getExpDataByLv(Lv).heroExp;
		local curExp = heroProp:getExp();
		
		local newHeroLv = _G.CTypeCast:findRichText(lastHeroItem, "heroLv_richText");
		local msgStr = "Lv."..heroProp:getLevel();
		local heroRebirthLv = heroProp:getRebirthLv();
		local heroStrengthenLv = heroProp:getStrengthenLv();
		if heroRebirthLv > 0 then
			msgStr = msgStr.."  #26fef1"..heroRebirthLv.._G.TextManager():getText("zhuan");
		end
		if heroStrengthenLv > 0 then
			msgStr = msgStr.."  #26fef1+"..heroStrengthenLv;
		end
		
		newHeroLv:setText(msgStr);
		
		local heroExp = _G.CTypeCast:findLoadingBar(lastHeroItem, "heroExp");
		local percent = curExp * 100 / maxExp;
		heroExp:setPercent(percent);
		
		_G.SuperTools():removeUIEffect(this:getName());
		--播放增加经验特效
		local expEffect = _G.CTypeCast:findLayout(lastHeroItem, "expEffect");
		local pos = heroExp:getPosition();
		local size = heroExp:getSize();
		--设置特效位置为进度条的末尾，进度条锚点设在最左边
		expEffect:setPositionXY(pos.x + percent / 100 * size.width , pos.y);
		_G.SuperTools():playUiEffectNode(40069, expEffect, this:getName());
		
		local heroKuang = _G.CTypeCast:findImageView(lastHeroItem, "heroKuang");
		_G.SuperTools():playUiEffectNode(40021, heroKuang, this:getName());

		_G.MyTimer():unregisterAgent("levelUp", this:getName());
		_G.MyTimer():registerAgent("levelUp", "levelUp_effect_end", this:getName(), 1.5, 1, false);
	end
end

function levelUp_effect_end()
	_G.SuperTools():removeUIEffect(this:getName());
end

--判断是否无英雄,需要跳转去扭蛋界面
function isNeedJumpToNiuDan()
	if _G.SuperTools():isBelongStringSet(useType, "newMember,newFriend") == true then--replaceMember
		if isNeedJumpNiuDan == true then
			--_G.MsgBox():addConfirmAgain2("", _G.TextManager():getText("jumpTips"), "", "jumpToNiuDan2");
			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("st_secret_tips2"), "", "", "tanchukuang_skxld");
		end
	end
end

function jumpToNiuDan()
	closeUI();
	--_G.UIManager():FireEvent(_G.UE_SHOW, "bianqiang_niudan");
	 --不用去扭蛋了，只是提示一下就好了
	 --_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("st_secret_tips6"), "", "", "tanchukuang_skxld");
end

function closeUI()
	heroList:removeAllChildren();
	this:hide();
	--_G.UIManager():FireEvent1s(_G.UE_UPDATE, "removeListItem", this:getName());
end