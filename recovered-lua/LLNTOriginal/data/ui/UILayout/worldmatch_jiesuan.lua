local rootNode
local lostpic
local winpic
local txt_myteam
local txt_otherteam

local selfResultTab = {}
local emenyResultTab = {}
local selfHeroTab = {}
local emenyHeroTab = {}
local selfInfoTab = {}
local emenyInfoTab = {}

local WIN_INDEX = 1
local FAIL_INDEX = 2
local resultIconTab = {}

local isWin = false
local selfSaveInfo = ""
local otherSaveInfo = ""
local awardStr = ""

local rank_noChange = nil

function init()
	rootNode = this:getLayout();
	
	lostpic = _G.CTypeCast:findImageView(rootNode,"lostpic")
	winpic = _G.CTypeCast:findImageView(rootNode,"winpic")
	
	resultIconTab[WIN_INDEX] = {}
	resultIconTab[FAIL_INDEX] = {}
	resultIconTab[FAIL_INDEX].pic = 20296
	resultIconTab[WIN_INDEX].pic = 20297
	
	for i = 1, 3 do
		local VS = _G.CTypeCast:findText(rootNode,"VS"..i)
		VS:setString(_G.TextManager():getText2("worldmatch_vs",""..i))
	end
	
	for i = 1, 3 do
		selfResultTab[i] = {}
		selfResultTab[i].result = _G.CTypeCast:findImageView(rootNode,"myheroresult_"..i)
		
		emenyResultTab[i] = {}
		emenyResultTab[i].result = _G.CTypeCast:findImageView(rootNode,"otherheroresult_"..i)
		
		selfHeroTab[i] = {}
		emenyHeroTab[i] = {}
		
		for j =1,4 do
			local index = j + (i - 1) * 4
			
			selfHeroTab[i][j] = {}
			selfHeroTab[i][j].heroBg = _G.CTypeCast:findImageView(rootNode,"myhero_"..index)
			selfHeroTab[i][j].heroIcon = _G.CTypeCast:findImageView(rootNode,"myheroicon_"..index)
			selfHeroTab[i][j].heroKuang = _G.CTypeCast:findImageView(rootNode,"myherokuan_"..index)
			selfHeroTab[i][j].heroLv = _G.CTypeCast:findTextBMFont(rootNode,"myHeroLv_"..index)
			
			emenyHeroTab[i][j] = {}
			emenyHeroTab[i][j].heroBg = _G.CTypeCast:findImageView(rootNode,"otherhero_"..index)
			emenyHeroTab[i][j].heroIcon = _G.CTypeCast:findImageView(rootNode,"otherheroicon_"..index)
			emenyHeroTab[i][j].heroKuang = _G.CTypeCast:findImageView(rootNode,"otherherokuan_"..index)
			emenyHeroTab[i][j].heroLv = _G.CTypeCast:findTextBMFont(rootNode,"otherHeroLv_"..index)
		
			selfHeroTab[i][j].heroBg:loadTexture(_G.itemBackgroundMap[1])
			selfHeroTab[i][j].heroKuang:loadTexture(_G.itemKuangMap[1])
			emenyHeroTab[i][j].heroBg:loadTexture(_G.itemBackgroundMap[1])
			emenyHeroTab[i][j].heroKuang:loadTexture(_G.itemKuangMap[1])
		end
	end
	
	selfInfoTab.name = _G.CTypeCast:findText(rootNode,"txtmyname")
	selfInfoTab.rankTxt = _G.CTypeCast:findText(rootNode,"txtmy")
	selfInfoTab.rank = _G.CTypeCast:findText(rootNode,"txtmyrank")
	selfInfoTab.lv = _G.CTypeCast:findTextBMFont(rootNode,"mylv")
	selfInfoTab.headIcon = _G.CTypeCast:findImageView(rootNode,"myheadicon")
	selfInfoTab.headKuang = _G.CTypeCast:findImageView(rootNode,"myheadkuan")
	selfInfoTab.rankArrow = _G.CTypeCast:findImageView(rootNode,"myRankArrow")
	selfInfoTab.rankBg = _G.CTypeCast:findImageView(rootNode,"myankBg")
	
	emenyInfoTab.name = _G.CTypeCast:findText(rootNode,"txtothername")
	emenyInfoTab.rankTxt = _G.CTypeCast:findText(rootNode,"txtother")
	emenyInfoTab.rank = _G.CTypeCast:findText(rootNode,"txtotherrank")
	emenyInfoTab.lv = _G.CTypeCast:findTextBMFont(rootNode,"otherlv")
	emenyInfoTab.headIcon = _G.CTypeCast:findImageView(rootNode,"otherheadicon")
	emenyInfoTab.headKuang = _G.CTypeCast:findImageView(rootNode,"otherheadkuan")
	emenyInfoTab.rankArrow = _G.CTypeCast:findImageView(rootNode,"otherRankArrow")
	emenyInfoTab.rankBg = _G.CTypeCast:findImageView(rootNode,"otherrankBg")
	
	selfInfoTab.rankTxt:setString(_G.TextManager():getText("worldmatch_jiesuan_myRank"))
	emenyInfoTab.rankTxt:setString(_G.TextManager():getText("worldmatch_jiesuan_otherRank"))
	
	local data_btn_txt = _G.CTypeCast:findText(rootNode,"data_btn_txt")
	local confirm_btn_txt = _G.CTypeCast:findText(rootNode,"confirm_btn_txt")
	
	data_btn_txt:setString(_G.TextManager():getText("jiesuan_shibaitxtshuju"))
	confirm_btn_txt:setString(_G.TextManager():getText("jiesuan_shibaitxtok"))
	
	rank_noChange = _G.CTypeCast:findText(rootNode,"rank_noChange")
	rank_noChange:setString(_G.TextManager():getText("worldmatch_rank_noChange"))
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)
	if _ue == _G.UE_SHOW then
		this:show();
	elseif _ue == _G.UE_HIDE then
		this:hide();
	end
end

function onLoadJson(_result, _jsonString)
	if(_jsonString == nil) then
		return;
	end
	
	local isOver = _G.ScriptManager():isBattleOver_L2C(); 
	 _G.ScriptManager():setIsBreakFight(false);
	 if(isOver == true) then
	 	_G.print("over");
	 else
	 	_G.print("not over");
	 	return;
	 end
	 _G.GameMachine():setGameOver(true);	--战斗完成，停止英雄动作播放
	 
	_G.print("worldmatch_jiesuan jsonString:" .. _jsonString);
	local content = _G.cjson.decode(_jsonString);
	
	local mySaveInfo = content["mySaveInfo"] -- 敌人的阵容 和 我方的战斗结果
	local targetSaveInfo    = content["targetSaveInfo"] -- 我方的阵容 和敌人的结果
	initEmenyInfo(mySaveInfo)
	initSelfInfo(targetSaveInfo)
	
	local isWin_num = content["isWin"]
	if isWin_num == 1 then
		isWin = true
		winpic:setVisible(true)
		lostpic:setVisible(false)
		selfInfoTab.rank:setVisible(true)
		selfInfoTab.rankTxt:setVisible(true)
		selfInfoTab.rankArrow:setVisible(true)
		emenyInfoTab.rank:setVisible(true)
		emenyInfoTab.rankTxt:setVisible(true)
		emenyInfoTab.rankArrow:setVisible(true)
		rank_noChange:setVisible(false)
		selfInfoTab.rankBg:setVisible(true)
		emenyInfoTab.rankBg:setVisible(true)
	else
		selfInfoTab.rank:setVisible(false)
		selfInfoTab.rankTxt:setVisible(false)
		selfInfoTab.rankArrow:setVisible(false)
		emenyInfoTab.rank:setVisible(false)
		emenyInfoTab.rankTxt:setVisible(false)
		emenyInfoTab.rankArrow:setVisible(false)
		isWin = false
		winpic:setVisible(false)
		lostpic:setVisible(true)
		rank_noChange:setVisible(true)
		selfInfoTab.rankBg:setVisible(false)
		emenyInfoTab.rankBg:setVisible(false)
	end
	
	local OldRank = content["myRank"] --敌人排名
	local NewRank = content["newRank"] --己方排名
	selfInfoTab.rank:setString(""..NewRank)
	emenyInfoTab.rank:setString(""..OldRank)
	
	if NewRank <= 0 then
		selfInfoTab.rank:setString(_G.TextManager():getText("wdh_norank"))
	end
	if OldRank <= 0 then
		emenyInfoTab.rank:setString(_G.TextManager():getText("wdh_norank"))
	end
	
	this:show();
	
	local dan = content["dan"] --段位
	local newDan = content["newDan"]
	
	--段位是否提升 显示界面
	handleDuanReward(content)
	checkDuan(dan,newDan,OldRank,NewRank)
end

function initSelfInfo(_mySaveInfo)
	local playerName = _G.UserManager():getNickName(); 
	local photoId = _G.UserManager():getPlayerIcon() --玩家头像
	local txKuang = _G.UserManager():getPlayerKuang() -- 头像框
	local lv = _G.UserManager():getLevel();
	selfInfoTab.headIcon:loadTexture(photoId)
	selfInfoTab.name:setString(playerName)
	selfInfoTab.lv:setString("LV"..lv)
	selfInfoTab.headKuang:loadTexture(txKuang)

	--1_10002#lv,0,0,0_-1;2_10002,0,0,0_1;3_0,0,0,0_-1
	selfSaveInfo = _mySaveInfo
	local teamTab = {}
	local tmpTab = _G.split(_mySaveInfo,";")
	for i = 1, #tmpTab do
		if tmpTab[i] ~= "" then
			teamTab[i] = {}
			local teamInfoTab = _G.split(tmpTab[i],"_")
		
			teamTab[i].index = teamInfoTab[1] --战斗场次/第几队
			teamTab[i].result = teamInfoTab[3] --战斗结果
			teamTab[i].heroIdTab = _G.split(teamInfoTab[2],",")
		end
		
	end
	
	for i = 1,#teamTab do
		local result = teamTab[i].result
		local teamIndex = teamTab[i].index
		local heroIdTab = teamTab[i].heroIdTab
		
		for j = 1,#heroIdTab do
			local heroId = _G.split(heroIdTab[j],"=")[1]
			
			--local dmg = _G.GameMachine():getWorldHeroDamageByShareIdAndTeamIndex(_G.tonumber(heroId),teamIndex - 1)
			
			--_G.print("self: teamIndex,"..teamIndex.. "  heroId,"..heroId.."  dmg,"..dmg)
			
			local hero_st = _G.HeroTable():getItemById(_G.tonumber(heroId))
			if hero_st ~= nil then
				local heroLv = _G.split(heroIdTab[j],"=")[2]
				local photoId = hero_st.photoId
				local star = hero_st.defaultStar
				local bg = _G.getPinjieBackground(star)
				local kuang = _G.getPinjieColor(star)
				selfHeroTab[i][j].heroIcon:loadTexture(photoId)
				selfHeroTab[i][j].heroKuang:loadTexture(kuang)
				selfHeroTab[i][j].heroBg:loadTexture(bg)
				selfHeroTab[i][j].heroIcon:setVisible(true)
				selfHeroTab[i][j].heroLv:setVisible(true)
				selfHeroTab[i][j].heroLv:setString("LV "..heroLv)
			else
				selfHeroTab[i][j].heroIcon:setVisible(false)
				selfHeroTab[i][j].heroLv:setVisible(false)
			end
		end
		
		local resultIndex = -1
		for k = 1, #selfHeroTab[i] do
			selfHeroTab[i][k].heroBg:setVisible(true)
		end
		if result == "1" then
			--胜
			resultIndex = WIN_INDEX
			emenyResultTab[i].result:setVisible(true)
		elseif result == "-1" then
			--败
			resultIndex = FAIL_INDEX
			emenyResultTab[i].result:setVisible(true)
		else
			--没打
			resultIndex = FAIL_INDEX
			emenyResultTab[i].result:setVisible(false)
			for k = 1, #selfHeroTab[i] do
				selfHeroTab[i][k].heroBg:setVisible(false)
			end
		end
		
		if resultIndex ~= -1 then
			emenyResultTab[i].result:loadTexture(resultIconTab[resultIndex].pic)
		end
	end
	
end

function initEmenyInfo(_targetSaveInfo)
	emenyInfoTab.headIcon:loadTexture(_G.Worldmatch_emeny_info.headIcon)
	emenyInfoTab.name:setString(_G.Worldmatch_emeny_info.name)
	emenyInfoTab.lv:setString("LV".._G.Worldmatch_emeny_info.lv)
	emenyInfoTab.headKuang:loadTexture(_G.Worldmatch_emeny_info.iconKuang)

	otherSaveInfo = _targetSaveInfo
	local emeny_teamTab = {}
	local tmpTab = _G.split(_targetSaveInfo,";")
	for i = 1, #tmpTab do
		
		if tmpTab[i] ~= "" then
			emeny_teamTab[i] = {}
			local teamInfoTab = _G.split(tmpTab[i],"_")
			emeny_teamTab[i].index = teamInfoTab[1] --战斗场次/第几队
			emeny_teamTab[i].result = teamInfoTab[3] --战斗结果
			emeny_teamTab[i].heroIdTab = _G.split(teamInfoTab[2],",")
		end
		

	end
	
	for i = 1,#emeny_teamTab do
		local result = emeny_teamTab[i].result
		local teamIndex = emeny_teamTab[i].index
		local heroIdTab = emeny_teamTab[i].heroIdTab
		
		for j = 1,#heroIdTab do
			local heroId = _G.split(heroIdTab[j],"=")[1]
			
			--local dmg = _G.GameMachine():getWorldEmenyDamageByShareIdAndTeamIndex(_G.tonumber(heroId),teamIndex - 1)
			
			--_G.print("emeny: teamIndex,"..teamIndex.."  heroId,"..heroId.."  dmg,"..dmg)
			
			local hero_st = _G.HeroTable():getItemById(_G.tonumber(heroId))
			if hero_st ~= nil then
				local heroLv = _G.split(heroIdTab[j],"=")[2]
				local photoId = hero_st.photoId
				local star = hero_st.defaultStar
				local bg = _G.getPinjieBackground(star)
				local kuang = _G.getPinjieColor(star)
				emenyHeroTab[i][j].heroIcon:loadTexture(photoId)
				emenyHeroTab[i][j].heroKuang:loadTexture(kuang)
				emenyHeroTab[i][j].heroBg:loadTexture(bg)
				emenyHeroTab[i][j].heroIcon:setVisible(true)
				emenyHeroTab[i][j].heroLv:setVisible(true)
				emenyHeroTab[i][j].heroLv:setString("LV "..heroLv)
			else
				emenyHeroTab[i][j].heroIcon:setVisible(false)
				emenyHeroTab[i][j].heroLv:setVisible(false)
			end
		end
		for k = 1, #emenyHeroTab[i] do
			emenyHeroTab[i][k].heroBg:setVisible(true)
		end
		
		local resultIndex = -1
		if result == "1" then
			--胜
			resultIndex = WIN_INDEX
			selfResultTab[i].result:setVisible(true)
		elseif result == "-1" then
			--败
			resultIndex = FAIL_INDEX
			selfResultTab[i].result:setVisible(true)
		else
			--没打
			resultIndex = WIN_INDEX
			selfResultTab[i].result:setVisible(false)
			for k = 1, #emenyHeroTab[i] do
				emenyHeroTab[i][k].heroBg:setVisible(false)
			end
		end
		if resultIndex ~= -1 then
			selfResultTab[i].result:loadTexture(resultIconTab[resultIndex].pic)
		end
	end
end

--处理段位提升奖励数据
function handleDuanReward(_content)
	local awards = _content["awards"]
	
	awardStr = ""
	for k,v in _G.pairs(awards) do
		local t = v["t"]
		if t == 4 then --道具
			local id = v["id"]
			local nums = v["v"]
			local itemBase = _G.ItemTable():getItemById(id);--获取物品基础属性;
			local photoId = itemBase.photoId;
			local startlv = itemBase.startLv;			
			local bgIcon = _G.getPinjieBackground(startlv);
			local kuangIcon = _G.getPinjieColor(startlv);
			
			local tmp = photoId.."_"..bgIcon.."_"..kuangIcon.."_"..nums.."_"..id..";"
			awardStr = awardStr..tmp
		elseif 	t == 0 then --金币
			local itemId = 8717
			local itemBase = _G.ItemTable():getItemById("8717");
			local photoId = itemBase.photoId
			local startlv = itemBase.startLv;
			local nums = v["v"];
			if nums > 10000 then
				local tmp = _G.math.ceil(nums/10000).._G.TextManager():getText("ten_thousand");
				nums = tmp 
		    end
			local bgIcon = _G.getPinjieBackground(startlv);
			local kuangIcon = _G.getPinjieColor(startlv);
			
			local tmp = photoId.."_"..bgIcon.."_"..kuangIcon.."_"..nums.."_"..itemId..";"
			awardStr = awardStr..tmp
		elseif 	t == 1 then --钻石
			local itemId = 8719
			local nums = v["v"];
			local itemBase = _G.ItemTable():getItemById(itemId);
			local photoId = itemBase.photoId
			local startLv = itemBase.startLv;
			local bgIcon = _G.getPinjieBackground(startLv);
			local kuangIcon = _G.getPinjieColor(startLv);
			
			local tmp = photoId.."_"..bgIcon.."_"..kuangIcon.."_"..nums.."_"..itemId..";"
			awardStr = awardStr..tmp
		elseif t == 8 then --徽章
			local nums = v["v"];
			local itemId = 8721
			local itemBase = _G.ItemTable():getItemById(itemId);
			local startLv = itemBase.startLv;
			local bgIcon = _G.getPinjieBackground(startLv);
			local kuangIcon = _G.getPinjieColor(startLv);

			local tmp = photoId.."_"..bgIcon.."_"..kuangIcon.."_"..nums.."_"..itemId..";"
			awardStr = awardStr..tmp
		end	
	end	
	
	--_G.print("awardStr : "..awardStr)
end

	--段位是否提升 显示界面
function checkDuan(_oldDuan,_newDuan,_oldRank,_newRank)
	if _oldDuan >= _newDuan then
		return
	end
	
	local duanStr = "".._oldDuan..":".._newDuan
	local rankStr = "".._oldRank..":".._newRank
	_G.UIManager():FireEvent3s(_G.UE_SHOW,duanStr,rankStr, awardStr, "tanchu_worldmatch_improveduan");
end

function onClick(_sender)
	local name = _sender:getName();
	if name == "confirm_btn" then
		this:close();
		_G.battle_jiesuan_dealByType(isWin);	--结算界面逻辑处理
	elseif name == "data_btn" then
		showExport()
	end
end

--显示输出界面
function showExport()
	_G.UIManager():FireEvent2s(_G.UE_SHOW, selfSaveInfo,otherSaveInfo,"worldmatch_exportdetail");
end



