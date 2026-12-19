local hurtItemLayout = 1
local left_Timer = "shijiebosskey";
local mMapBg = nil;
local bloodIconId = {};
local listBg_img = nil;
local sjb_bg = nil;
local shijieboss_back_main = nil;
local sjb_add_btn = nil;
local sjb_des_btn = nil;
local last_total_hurt_txt = nil;
local my_total_hurt_txt = nil;
local player_rank_txt = nil;
local bossSpine = nil;
local isopen = nil;

local leftLayoutTab = {}
local scaleLayoutTab = {}
local rightLayoutTab = {}
local hasHandleIphoneX = false

function init()
	local rootNode = this:getLayout();
	
	-- bg 背景
	sjb_bg = _G.CTypeCast:findImageView(rootNode, "sjb_bg");
	shijieboss_back_main = _G.CTypeCast:findButton(rootNode, "shijieboss_back_main");
	sjb_add_btn = _G.CTypeCast:findButton(rootNode, "sjb_add_btn");
	sjb_des_btn = _G.CTypeCast:findButton(rootNode, "sjb_des_btn");
	last_total_hurt_txt = _G.CTypeCast:findText(rootNode, "last_total_hurt_txt"); 
	my_total_hurt_txt = _G.CTypeCast:findText(rootNode, "my_total_hurt_txt"); 
	player_rank_txt = _G.CTypeCast:findText(rootNode, "player_rank_txt"); 
	bossSpine = _G.CTypeCast:findLayout(rootNode, "bossSpine");
	challenge_btn = _G.CTypeCast:findButton(rootNode, "challenge_btn");
	bossInfoPanel = _G.CTypeCast:findLayout(rootNode, "bossInfoPanel");
	next_blood_loadingBar = _G.CTypeCast:findLoadingBar(rootNode, "next_blood_loadingBar");
	blood_loadingBar = _G.CTypeCast:findLoadingBar(rootNode, "blood_loadingBar");
	blood_txt = _G.CTypeCast:findText(rootNode, "blood_txt"); 
	boss_name_txt = _G.CTypeCast:findText(rootNode, "boss_name_txt");
	boss_lv_txt = _G.CTypeCast:findText(rootNode, "boss_lv_txt");
	boss_leave_time_txt = _G.CTypeCast:findText(rootNode, "boss_leave_time_txt");
	kill_record_btn = _G.CTypeCast:findButton(rootNode, "kill_record_btn");
	inspire_btn =  _G.CTypeCast:findButton(rootNode, "inspire_btn");
	increase_txt = _G.CTypeCast:findText(rootNode, "increase_txt");
	challenge_add_btn = _G.CTypeCast:findButton(rootNode, "challenge_add_btn");
	left_num_txt = _G.CTypeCast:findText(rootNode, "left_num_txt");
	shop_btn = _G.CTypeCast:findButton(rootNode, "shop_btn");
	currencyNum_txt = _G.CTypeCast:findText(rootNode, "currencyNum_txt");
	boss_tips_img = _G.CTypeCast:findImageView(rootNode, "boss_tips_img");
	kill_boss_tip_img = _G.CTypeCast:findImageView(rootNode, "kill_boss_tip_img");
	next_boss_tip_img = _G.CTypeCast:findImageView(rootNode, "next_boss_tip_img");
	boss_arrival_time_txt = _G.CTypeCast:findText(rootNode, "boss_arrival_time_txt");
	hurt_list = _G.CTypeCast:findListView(rootNode, "hurt_list");
	boss_leave_txt_1 = _G.CTypeCast:findText(rootNode, "boss_leave_txt_1");
	boss_leave_txt_2 = _G.CTypeCast:findText(rootNode, "boss_leave_txt_2");
	left_challenge_num_txt = _G.CTypeCast:findText(rootNode, "left_challenge_num_txt");
	current_increase_txt = _G.CTypeCast:findText(rootNode, "current_increase_txt");
	people_txt = _G.CTypeCast:findText(rootNode, "people_txt");
	killPanel = _G.CTypeCast:findLayout(rootNode, "killPanel");
	sjboss_shop_txt = _G.CTypeCast:findText(rootNode, "sjboss_shop_txt");
	kill_record_txt = _G.CTypeCast:findText(rootNode, "kill_record_txt"); 
	inspire_txt = _G.CTypeCast:findText(rootNode, "inspire_txt"); 


	local layer = _G.UIManager():getUIViewByName("Item_shijieboss_shanghaipaihang"):getLayout():findChildByName("itemLayout");
	hurtItemLayout = _G.CTypeCast:cast_Layout(layer);

	bloodIconId[1] = "5070"
	bloodIconId[2] = "5513"
	bloodIconId[3] = "5514"
	bloodIconId[4] = "5515"
	bloodIconId[5] = "5512"

	listBg_img = _G.CTypeCast:findImageView(rootNode, "listBg_img");
	listBg_img:setVisible(false)--击杀信息
	challenge_add_btn:setVisible(false);--增加挑战次数
	--boss_tips_img:setVisible(false);
	boss_leave_txt_1:setVisible(false);
	boss_leave_time_txt:setVisible(false);
	boss_leave_txt_2:setVisible(false);

	left_challenge_num_txt:setString(_G.TextManager():getText("challenge_count"))
	current_increase_txt:setString(_G.TextManager():getText("current_increase"))
	people_txt:setString(_G.TextManager():getText("my_rank"))
	boss_leave_txt_1:setString(_G.TextManager():getText("shijieboss_tips1"))
	boss_leave_txt_2:setString(_G.TextManager():getText("shijieboss_tips2"))
	sjboss_shop_txt:setString(_G.TextManager():getText("sjboss_shop"))
	kill_record_txt:setString(_G.TextManager():getText("sjboss_jsjl"))
	inspire_txt:setString(_G.TextManager():getText("sjboss_inspire"))

	listBg = _G.CTypeCast:findImageView(rootNode,"listBg")
	leftLayoutTab[1] = listBg
	
	rightPanel = _G.CTypeCast:findLayout(rootNode,"rightPanel")
	rightLayoutTab[1] = rightPanel
	
	if hasHandleIphoneX == false then
		hasHandleIphoneX = true
		_G.IphoneXHandleLeft(leftLayoutTab,20)
		_G.IphoneXHandleRight(rightLayoutTab,-20)
	end
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)

	if _ue == _G.UE_SHOW then
		
		if _arg0 == 2 then --更新数据
			isopen = false;
			_G.sendC2SCmd("worldboss:openUi");
		elseif  _arg0 == 3 then --boss全部被击杀
			 _G.print("========================wrong")
			 boss_tips_img:setVisible(true);
			 kill_boss_tip_img:setVisible(true);
			 next_boss_tip_img:setVisible(false);
			 _G.SuperTools():batchSetColor(challenge_btn, _G.MyColor3B.GRAY2);
			 challenge_btn:setVisible(false);
		else
			isopen = true;
			_G.sendC2SCmd("worldboss:openUi");
			_G.battle_setFightType(8);
				
			
		end	
	elseif _ue == _G.UE_HIDE then
		this:hide();
		hasHandleIphoneX = false
	elseif _ue == _G.UE_RECEIVE_BROADCAST then
		
	elseif _ue == _G.UE_UPDATE then 
		if _arg0 == "peaceHz" then
			currencyNum_txt:setString(_G.UserManager():getPeaceMedal());
		else
			boss_leave_txt_1:setVisible(false);
			boss_leave_time_txt:setVisible(false);
			boss_leave_txt_2:setVisible(false);
		end
	
	end

end

function onLoadJson(_result, _jsonString)
	-- _G.SuperTools():removeAllCountDown(this:getName());
	--if(this:isShow() == true) then
		
	--end
	
    challenge_btn:setVisible(true);
    
	_G.print("--------------_jsonString: ".._jsonString);

	if _jsonString == nil then
		return;
	end

	local info = _G.cjson.decode(_jsonString);
	if info == nil then
		return;
	end
	local t = info["t"];
	if t == 3 then
		local inspireNum = info["inspire"];
		increase_txt:setString((inspireNum*10).."%");
		return;
	elseif t == 5 then
		local challengeNum = info["challengeTime"];
		left_num_txt:setString(challengeNum);
		return;
	end
	
	local bossId = info["bossId"];
	local bossLv = info["lv"];
	local spineId = info["spineId"];
	local curBlood = info["curBlood"];
	local fullBlood = info["fullBlood"];

	local myDamage = info["myDamage"];
	local lastDamage = info["lastDamage"];
	local myRank = info["myRank"];

	local leftTime = info["leftIime"];
	local leftNum = info["remainTime"];
	local inspireNum = info["inspire"];
	local isKilled = info["isKilled"];
	local playerName = info["name"];
	local isFight = info["isFight"];
	local myBadge = info["myBadge"];

	
	-- if isFight == 1 then
		
	-- end

	-- openServer = info["openServer"];
	-- cdTime = info["cdTime"];
	-- count = info["count"];
	-- buyTime = info["buyTime"];

	local bgId = info["uibgId"];--从服务器获取图片ID
	--更换背景
	if bgId ~= nil then
		if mMapBg ~= nil then 	--已经添加背景图，判断id是否相同，不同直接替换就好了
			local mapid = mMapBg:getMapId();
			if(mapid ~= bgId) then
				mMapBg:setMapId(bgId);
			end
		else
			local mapbg = _G.CMapLayer:createMap(bgId);
			if mapbg ~= nil then
				mMapBg = mapbg;
				sjb_bg:addChild(mapbg, 1);
			end
		end
	end
	
	hurt_list:removeAllItems();
	local rankTab = info["paiming"];--table
	for i=1,#rankTab do
		local playerRank = rankTab[i]["rank"];
		local playerName = rankTab[i]["name"];
		local playerDamage = rankTab[i]["damage"];
		initHurtList(playerRank, playerName, playerDamage);
	end

	initData(bossId, spineId, bossLv, myDamage, lastDamage, curBlood, fullBlood, leftTime, leftNum, inspireNum, myRank, isKilled, playerName, isFight, myBadge);
		
end

function initData(_bossId, _spineId, _bossLv, _myTotalDamage, _lastDamage, _curBlood, _fullBlood, _leftTime, _leftNum, _inspireNum, _myRank, _isKilled, _playerName, _isFight, _myBadge)
	
	--怪物信息
	local monster_st = _G.MonsterTable():getItemById(_bossId);
	-- local spineId = monster_st.animation;
	local bossName = monster_st.name;
	_G.SuperTools():removeAllSpine(bossSpine);
	_G.SuperTools():displaySpine(bossSpine, _spineId, "action0", 0.7);

	boss_name_txt:setString(bossName);
	boss_lv_txt:setString("Lv.".._bossLv);
	blood_txt:setString(_G.string.format("%.0f",_curBlood).."/".._G.string.format("%.0f",_fullBlood));
	if _curBlood == _fullBlood then 
		blood_loadingBar:setPercent(100);
	else	
		local curoneBlood = _curBlood;
		while curoneBlood > (_fullBlood/5) do
			curoneBlood = curoneBlood - (_fullBlood/5);
		end	
		blood_loadingBar:setPercent(curoneBlood / (_fullBlood/5)*100);
	end	
	--设置boss血条样式   next_blood_loadingBar
	local bloodValue = worldBoss_getInt((_curBlood/_fullBlood)*100);
	_G.print("====================================-------"..bloodValue)
	next_blood_loadingBar:setVisible(true)
	blood_loadingBar:setVisible(true)	
	--if bloodValue >=100 then 
	--	next_blood_loadingBar:loadTexture(bloodIconId[2],1)
	--	blood_loadingBar:loadTexture(bloodIconId[1],1)
	if 	bloodValue >80 and bloodValue <=100 then 
		next_blood_loadingBar:loadTexture(bloodIconId[2],1)
		blood_loadingBar:loadTexture(bloodIconId[1],1)
	elseif 	bloodValue >60 and bloodValue <=80 then 
		next_blood_loadingBar:loadTexture(bloodIconId[3],1)
		blood_loadingBar:loadTexture(bloodIconId[2],1)
	elseif 	bloodValue >40 and bloodValue <=60 then 
		next_blood_loadingBar:loadTexture(bloodIconId[4],1)
		blood_loadingBar:loadTexture(bloodIconId[3],1)
	elseif 	bloodValue >20 and bloodValue <=40 then 
		next_blood_loadingBar:loadTexture(bloodIconId[5],1)
		blood_loadingBar:loadTexture(bloodIconId[4],1)
	elseif 	bloodValue >0 and bloodValue <=20 then 
		next_blood_loadingBar:setVisible(false)
		blood_loadingBar:loadTexture(bloodIconId[5],1)	
	elseif bloodValue <= 0 then
		next_blood_loadingBar:setVisible(false)
		blood_loadingBar:setVisible(false)	
	end				

	my_total_hurt_txt:setString(_myTotalDamage);
	last_total_hurt_txt:setString(_lastDamage);
	player_rank_txt:setString(_myRank);

	currencyNum_txt:setString(_G.UserManager():getPeaceMedal());

	--倒计时
	_G.SuperTools():removeAllCountDown(this:getName());
	if _leftTime < 0 then
		_G.print("start Tiem222-------------------");
		boss_tips_img:setVisible(true);
		next_boss_tip_img:setVisible(true);
		kill_boss_tip_img:setVisible(false);
		boss_arrival_time_txt:setString("9:00");
		challenge_btn:setVisible(false);
	elseif _leftTime == 0 then
		boss_leave_txt_1:setVisible(false);
		boss_leave_time_txt:setVisible(false);
		boss_leave_txt_2:setVisible(false);
	elseif _leftTime > 0 then
		_G.print("start Tiem-------------------");
		boss_tips_img:setVisible(false)
		kill_boss_tip_img:setVisible(false);
		next_boss_tip_img:setVisible(false);
		boss_leave_txt_1:setVisible(true);
		boss_leave_time_txt:setVisible(true);
		boss_leave_txt_2:setVisible(true);
		_G.SuperTools():createCountDown(_leftTime, left_Timer, _G.UE_UPDATE, this:getName(), boss_leave_time_txt);
	end
	
	--挑战次数
	left_num_txt:setString(_leftNum);
	if _leftNum <= 0 then
		challenge_add_btn:setVisible(true);
	end
	increase_txt:setString((_inspireNum*10).."%");

	--击杀信息
	-- if _curBlood == 0 then
	-- 	listBg_img:setVisible(true)
	-- 	player_name_txt:setString(_playerName);
	-- 	my_hurt_txt:setString(_myTotalDamage);
	-- 	my_rank_txt:setString(_myRank);
	-- 	if _isFight == 1 then
	-- 		-- reward_ badge_txt:setString(_myBadge);
	-- 	else
	-- 		-- reward_ badge_txt:setString(0);
	-- 	end
	-- end

	if _isKilled == 1 then
		_G.print("start Tiem444-------------------");
		boss_tips_img:setVisible(true);
		kill_boss_tip_img:setVisible(true);
		next_boss_tip_img:setVisible(false);
		killPanel:setVisible(true)
		_G.SuperTools():batchSetColor(challenge_btn, _G.MyColor3B.GRAY2);
		challenge_btn:setVisible(false);
	end
	if isopen == true then
		this:show();
		local srcUIName = this:getUserString("SrcUIName", false);
		if(srcUIName ~= nil) then
			if(srcUIName == "huodong_qitiankuanghuan") then
				_G.UIManager():FireEvent(_G.UE_HIDE, srcUIName);
				_G.UIManager():FireEvent(_G.UE_HIDE, "main");
			else
				_G.UIManager():FireEvent(_G.UE_HIDE, srcUIName);
			end
		end
	end
end

function initHurtList(_rank, _playerName, _hurtValue)
	local newLayout = hurtItemLayout:clone();
	hurt_list:pushBackCustomItem(newLayout);

	local rank = _G.CTypeCast:findTextBMFont(newLayout, "rank_txtfont");
	local playerName = _G.CTypeCast:findText(newLayout, "player_name_txt");
	local hurtValue = _G.CTypeCast:findText(newLayout, "hurt_value_txt");
	local hurt_txt = _G.CTypeCast:findText(newLayout, "hurt_txt");

	rank:setString(_rank);
	playerName:setString(_playerName);
	hurtValue:setString(_hurtValue);
	hurt_txt:setString(_G.TextManager():getText("sjboss_damge"))
end

function exit()
	removeMap();
end	
function removeMap()
-- body
	if(mMapBg ~= nil) then
		mMapBg:removeFromParent();
		mMapBg = nil;
	end
end

function onClick(_sender)
	local name = _sender:getName();
	_G.print("btnName:"..name);
	if name == "shijieboss_back_main" then--返回
		local srcUIName = this:getUserString("SrcUIName", true);
		_G.print("srcUIName:" .. srcUIName);
		if(srcUIName ~= nil) then
			if(srcUIName == "huodong_qitiankuanghuan") then
				_G.UIManager():FireEvent(_G.UE_SHOW, "main");
				_G.UIManager():FireEvent(_G.UE_UPDATE_DATA, srcUIName);  --update,qitian记录点击的日和组
			else
				_G.UIManager():FireEvent(_G.UE_SHOW, srcUIName);
			end
		end

		removeMap();
		this:close();
		hasHandleIphoneX = false
	elseif name == "kill_record_btn" then --击杀记录
		_G.sendC2SCmd("worldboss:openkillboss")
		--_G.UIManager():FireEvent(_G.UE_SHOW, "tanchu_shijieboss_jishajilu");
	elseif name == "inspire_btn" then --鼓舞
		local challengeNum = left_num_txt:getString();
		_G.print("num:"..challengeNum);
		if _G.tonumber(challengeNum) <= 0 then
			local content = _G.TextManager():getText("shijieboss_inspire");
			_G.UIManager():FireEvent3s(_G.UE_SHOW, content, "","worldboss:inspire:0", "tanchukuang");
		else
			_G.sendC2SCmd("worldboss:inspire:0");	
		end
	elseif name == "challenge_add_btn" then -- 增加挑战次数
		_G.sendC2SCmd("worldboss:buyCount:0");
		_G.SuperTools():showDamper_Net(true);
	elseif name == "challenge_btn" then --挑战
		_G.print("=========================!!!!!!!!!!!!!!!!!!   1");
		_G.SuperTools():showDamper_Net(true);
		_G.SuperTools():setDelayTimeForBtn(challenge_btn, 0.5);
		_G.print("=========================!!!!!!!!!!!!!!!!!!   2");
		_G.sendC2SCmd("worldboss:challenge");
		--保存进入战斗前需要隐藏的脚本名，战斗加载过程中会隐藏
		_G.UIManager():addFightHideUI("fuben_shijieboss");

	elseif name == "sjb_des_btn" then -- 规则说明
		_G.UIManager():FireEvent1s(_G.UE_SHOW, "shijieboss", "tanchu_zuiqiangwangzhe_guizeshuoming");
	elseif name == "shop_btn" then --商店
		_G.UIManager():FireEvent1f(_G.UE_SHOW, 10,"zhujiemian_shangdian");
	end
end

function worldBoss_getInt(x)
	local numstr = ""..x;
	local numstrNew = "";
	for loop = 1, _G.string.len(numstr) do
		local numA = _G.string.sub(numstr,loop,loop);
		if numA ~= "." then
			local num = _G.tonumber(""..numA);
			if num >= 0 and num <= 9 then
				numstrNew = numstrNew..num;
			end
		else
			break;
		end
	end
	return _G.tonumber(""..numstrNew);
end


function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	--_sender 对应list , _touchSender 对应点中的控件 

end