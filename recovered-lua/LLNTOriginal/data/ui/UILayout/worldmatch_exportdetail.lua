--[[
	输出详情
--]]
local exportList
local exportItemLayout

local selfSaveInfo = ""
local otherSaveInfo = ""
local SaveInfo = ""

local teamNumImgTab = {}

function init()
	local rootNode = this:getLayout();

	exportList = _G.CTypeCast:findListView(rootNode, "export_list");

	local layer = _G.UIManager():getUIViewByName("Item_worldmatch_export"):getLayout():findChildByName("itemLayout");
	exportItemLayout = _G.CTypeCast:cast_Layout(layer);
	
	teamNumImgTab[1] = 20295
	teamNumImgTab[2] = 20292
	teamNumImgTab[3] = 20293
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)
	if _ue == _G.UE_SHOW then
		selfSaveInfo = _arg0
		otherSaveInfo = _arg1
		showExportInfo()
		this:show();
	elseif _ue == _G.UE_HIDE then
		this:hide();
	end

end

function initSelfDamage()
	--队伍_精灵id,,,_对方的胜负
	--1_10002,0,0,0_-1;2_10002,0,0,0_1;3_0,0,0,0_-1
	local teamTab = {}
	local tmpTab = _G.split(selfSaveInfo,";")
	for i = 1, #tmpTab do
		if tmpTab[i] ~= "" then
			teamTab[i] = {}
			local teamInfoTab = _G.split(tmpTab[i],"_")
		
			teamTab[i].index = teamInfoTab[1] --战斗场次/第几队
			teamTab[i].result = teamInfoTab[3] --战斗结果
			teamTab[i].heroIdTab = _G.split(teamInfoTab[2],",")
		end
		
	end
	
	
	--我方
	myExportList:removeAllItems();
	myExportList:jumpToTop();
	for i = 1,#teamTab do
	
		--己方造成的总伤害
		local allDamage = _G.GameMachine():getWorldMacthEnemyDamageByCount(i - 1)
		allDamage = _G.math.ceil(allDamage)
		if allDamage < 0 then
			allDamage = 0
		end
		_G.print("hero allDamage : "..allDamage)
		
		local result = teamTab[i].result
		local teamIndex = teamTab[i].index
		local heroIdTab = teamTab[i].heroIdTab
		
		--listView
		local newLayout = myExportItemLayout:clone();
		myExportList:pushBackCustomItem(newLayout);	
		local txtteamnum = _G.CTypeCast:findText(newLayout, "txt_myteamnum");
		txtteamnum:setString(_G.TextManager():getText2("worldmatch_dui", i))
		local itemWidgetTB = {}
		for i=1,4 do
			itemWidgetTB[i] = {}
			itemWidgetTB[i].hurtbar = _G.CTypeCast:findLoadingBar(newLayout, "hurtbar"..i);
			itemWidgetTB[i].headKuang = _G.CTypeCast:findImageView(newLayout, "headKuang"..i);
			itemWidgetTB[i].headicon = _G.CTypeCast:findImageView(newLayout, "headicon"..i);
			itemWidgetTB[i].hurtnum = _G.CTypeCast:findText(newLayout, "hurtnum"..i);
			itemWidgetTB[i].panel = _G.CTypeCast:findLayout(newLayout, "mybg"..i);
		end
		
		for j = 1,#heroIdTab do
			local heroId = _G.split(heroIdTab[j],"=")[1]
			local dmg = _G.GameMachine():getWorldHeroDamageByShareIdAndTeamIndex(_G.tonumber(heroId),teamIndex - 1)
			dmg = _G.math.ceil(dmg)
			if dmg < 0 then
				dmg = 0
			end
			_G.print("self: teamIndex,"..teamIndex.. "  heroId,"..heroId.."  dmg,"..dmg)
			
			local hero_st = _G.HeroTable():getItemById(_G.tonumber(heroId))
			if hero_st ~= nil then
			
				local photoId = hero_st.headIcon
				local star = hero_st.defaultStar
				local kuang = _G.heroBackgroundMap[star]
				
				itemWidgetTB[j].panel:setVisible(true)
				itemWidgetTB[j].headicon:loadTexture(photoId)
				itemWidgetTB[j].headKuang:loadTexture(kuang)
				itemWidgetTB[j].hurtnum:setString(""..dmg)
				itemWidgetTB[j].hurtbar:setPercent(dmg / allDamage * 100)
			else
				itemWidgetTB[j].panel:setVisible(false)
			end
		end
	end
end

function initEmenyDamage()
	local emeny_teamTab = {}
	local tmpTab = _G.split(otherSaveInfo,";")
	for i = 1, #tmpTab do
		
		if tmpTab[i] ~= "" then
			emeny_teamTab[i] = {}
			local teamInfoTab = _G.split(tmpTab[i],"_")
			emeny_teamTab[i].index = teamInfoTab[1] --战斗场次/第几队
			emeny_teamTab[i].result = teamInfoTab[3] --战斗结果
			emeny_teamTab[i].heroIdTab = _G.split(teamInfoTab[2],",")
		end
		
	end
	--敌方
	otherExportList:removeAllItems();
	otherExportList:jumpToTop();
	for i = 1,#emeny_teamTab do
		--敌方造成的总伤害
		local allDamage = _G.GameMachine():getWorldMacthHeroDamageByCount(i - 1)
		
		allDamage = _G.math.ceil(allDamage)
		if allDamage < 0 then
			allDamage = 0
		end
		_G.print("emeny allDamage : "..allDamage)
		
		local result = emeny_teamTab[i].result
		local teamIndex = emeny_teamTab[i].index
		local heroIdTab = emeny_teamTab[i].heroIdTab
		
		local newLayout = otherExportItemLayout:clone();
		otherExportList:pushBackCustomItem(newLayout);	

		local txtteamnum = _G.CTypeCast:findText(newLayout, "txtotherteamnum");
		txtteamnum:setString(_G.TextManager():getText2("worldmatch_dui", i))
		local itemWidgetTB = {}
		for i=1,4 do
			itemWidgetTB[i] = {}
			itemWidgetTB[i].hurtbar = _G.CTypeCast:findLoadingBar(newLayout, "hurtbar"..i);
			itemWidgetTB[i].headKuang = _G.CTypeCast:findImageView(newLayout, "headKuang"..i);
			itemWidgetTB[i].headicon = _G.CTypeCast:findImageView(newLayout, "headicon"..i);
			itemWidgetTB[i].hurtnum = _G.CTypeCast:findText(newLayout, "hurtnum"..i);
			itemWidgetTB[i].panel = _G.CTypeCast:findLayout(newLayout, "otherbg"..i);
			
		end
		
		for j = 1,#heroIdTab do
			local heroId = _G.split(heroIdTab[j],"=")[1]
			local dmg = _G.GameMachine():getWorldEmenyDamageByShareIdAndTeamIndex(_G.tonumber(heroId),teamIndex - 1)
			dmg = _G.math.ceil(dmg)
			
			if dmg < 0 then
				dmg = 0
			end
			
			_G.print("emeny: teamIndex,"..teamIndex.."  heroId,"..heroId.."  dmg,"..dmg)
			
			local hero_st = _G.HeroTable():getItemById(_G.tonumber(heroId))
			if hero_st ~= nil then
				local photoId = hero_st.headIcon
				local star = hero_st.defaultStar
				local kuang = _G.heroBackgroundMap[star]
				
				itemWidgetTB[j].panel:setVisible(true)
				itemWidgetTB[j].headicon:loadTexture(photoId)
				itemWidgetTB[j].headKuang:loadTexture(kuang)
				itemWidgetTB[j].hurtnum:setString(""..dmg)
				itemWidgetTB[j].hurtbar:setPercent(dmg / allDamage * 100)
			else
				itemWidgetTB[j].panel:setVisible(false)
			end
		end
	end
	
end

function onLoadJson(_result, _jsonString)

end

function onClick(_sender)
	local name = _sender:getName();

	if name == "btnClose" then
		this:hide();
	end
end

function showExportInfo()
	-- initSelfDamage()
	-- initEmenyDamage()

	exportList:removeAllItems();
	exportList:jumpToTop();

	--我方
	local myIndex = 1
	local myTeamTab = {}
	local myTmpTab = _G.split(selfSaveInfo,";")
	for i = 1, #myTmpTab do
		if myTmpTab[i] ~= "" then
			local teamInfoTab = _G.split(myTmpTab[i],"_")
			
			if teamInfoTab[3] ~= "0" then  -- 没打的不显示
				myTeamTab[myIndex] = {}
				myTeamTab[myIndex].index = teamInfoTab[1] --战斗场次/第几队
				myTeamTab[myIndex].result = teamInfoTab[3] --战斗结果
				myTeamTab[myIndex].heroIdTab = _G.split(teamInfoTab[2],",")
				myIndex = myIndex + 1
			end
			
		end
	end

	--敌方
	local emenyIndex = 1
	local emenyTeamTab = {}
	local emenyTmpTab = _G.split(otherSaveInfo,";")
	for i = 1, #emenyTmpTab do
		if emenyTmpTab[i] ~= "" then
			
			local teamInfoTab = _G.split(emenyTmpTab[i],"_")
			if teamInfoTab[3] ~= "0" then  -- 没打的不显示
				emenyTeamTab[emenyIndex] = {}
				emenyTeamTab[emenyIndex].index = teamInfoTab[1] --战斗场次/第几队
				emenyTeamTab[emenyIndex].result = teamInfoTab[3] --战斗结果
				emenyTeamTab[emenyIndex].heroIdTab = _G.split(teamInfoTab[2],",")
				emenyIndex = emenyIndex + 1
			end
			
		end
	end

	for i = 1,#myTeamTab do
		--己方造成的总伤害
		local allMyDamage = _G.GameMachine():getWorldMacthEnemyDamageByCount(i - 1)
		allMyDamage = _G.math.ceil(allMyDamage)
		if allMyDamage < 0 then
			allMyDamage = 0
		end
		_G.print("hero allMyDamage : "..allMyDamage)
		
		local myresult = myTeamTab[i].result
		local myteamIndex = myTeamTab[i].index
		local myheroIdTab = myTeamTab[i].heroIdTab
		
		local emenyresult = emenyTeamTab[i].result
		local emenyteamIndex = emenyTeamTab[i].index
		local emenyheroIdTab = emenyTeamTab[i].heroIdTab

		--listView
		local newLayout = exportItemLayout:clone();
		exportList:pushBackCustomItem(newLayout);	
		local txtteamnum = _G.CTypeCast:findImageView(newLayout, "txt_myteamnum");
		txtteamnum:loadTexture(teamNumImgTab[i])

		local txt_otherteamnum = _G.CTypeCast:findImageView(newLayout, "txt_otherteamnum");
		txt_otherteamnum:loadTexture(teamNumImgTab[i])

		local itemWidgetTB = {}
		for i=1,4 do
			itemWidgetTB[i] = {}
			itemWidgetTB[i].myhurtbar = _G.CTypeCast:findLoadingBar(newLayout, "myhurtbar"..i);
			itemWidgetTB[i].myheadKuang = _G.CTypeCast:findImageView(newLayout, "myheadKuang"..i);
			itemWidgetTB[i].myheadicon = _G.CTypeCast:findImageView(newLayout, "myheadicon"..i);
			itemWidgetTB[i].myhurtnum = _G.CTypeCast:findText(newLayout, "myhurtnum"..i);
			itemWidgetTB[i].mypanel = _G.CTypeCast:findLayout(newLayout, "mybg"..i);
			itemWidgetTB[i].myEX = _G.CTypeCast:findImageView(newLayout, "myEX"..i);

			itemWidgetTB[i].otherhurtbar = _G.CTypeCast:findLoadingBar(newLayout, "otherhurtbar"..i);
			itemWidgetTB[i].otherheadKuang = _G.CTypeCast:findImageView(newLayout, "otherheadKuang"..i);
			itemWidgetTB[i].otherheadicon = _G.CTypeCast:findImageView(newLayout, "otherheadicon"..i);
			itemWidgetTB[i].otherhurtnum = _G.CTypeCast:findText(newLayout, "otherhurtnum"..i);
			itemWidgetTB[i].otherpanel = _G.CTypeCast:findLayout(newLayout, "otherbg"..i);
			itemWidgetTB[i].otherEX = _G.CTypeCast:findImageView(newLayout, "otherEX"..i);
		end
		
		for j = 1,#myheroIdTab do
			--我方
			local myheroId = _G.split(myheroIdTab[j],"=")[1]
			local mydmg = _G.GameMachine():getWorldHeroDamageByShareIdAndTeamIndex(_G.tonumber(myheroId),emenyteamIndex - 1)
			mydmg = _G.math.ceil(mydmg)
			if mydmg < 0 then mydmg = 0 end
			
			local hero_st = _G.HeroTable():getItemById(_G.tonumber(myheroId))
			if hero_st ~= nil then
				local photoId = hero_st.headIcon
				local star = hero_st.defaultStar
				local kuang = _G.heroBackgroundMap[star]
				
				itemWidgetTB[j].mypanel:setVisible(true)
				itemWidgetTB[j].myheadicon:loadTexture(photoId)
				itemWidgetTB[j].myheadKuang:loadTexture(kuang)
				itemWidgetTB[j].myhurtnum:setString(""..mydmg)
				itemWidgetTB[j].myhurtbar:setPercent(mydmg / allMyDamage * 100)
				if hero_st.isColor == 1 then
					itemWidgetTB[j].myEX:setVisible(true)
				else
					itemWidgetTB[j].myEX:setVisible(false)
				end
			else
				itemWidgetTB[j].mypanel:setVisible(false)
			end

			--敌方
			local allEmenyDamage = _G.GameMachine():getWorldMacthHeroDamageByCount(j - 1)
			allEmenyDamage = _G.math.ceil(allEmenyDamage)
			if allEmenyDamage < 0 then
				allEmenyDamage = 0
			end
			
			for j = 1,#emenyheroIdTab do
				local heroId = _G.split(emenyheroIdTab[j],"=")[1]
				local enemydmg = _G.GameMachine():getWorldEmenyDamageByShareIdAndTeamIndex(_G.tonumber(heroId),emenyteamIndex - 1)
				enemydmg = _G.math.ceil(enemydmg)
				
				if enemydmg < 0 then enemydmg = 0 end
								
				local hero_st = _G.HeroTable():getItemById(_G.tonumber(heroId))
				if hero_st ~= nil then
					local photoId = hero_st.headIcon
					local star = hero_st.defaultStar
					local kuang = _G.heroBackgroundMap[star]
					
					itemWidgetTB[j].otherpanel:setVisible(true)
					itemWidgetTB[j].otherheadicon:loadTexture(photoId)
					itemWidgetTB[j].otherheadKuang:loadTexture(kuang)
					itemWidgetTB[j].otherhurtnum:setString(""..enemydmg)
					itemWidgetTB[j].otherhurtbar:setPercent(enemydmg / allEmenyDamage * 100)
					if hero_st.isColor == 1 then
						itemWidgetTB[j].otherEX:setVisible(true)
					else
						itemWidgetTB[j].otherEX:setVisible(false)
					end
				else
					itemWidgetTB[j].otherpanel:setVisible(false)
				end
			end
		end
	end
end

