
local leftRichText;
local rightRichText;

local mType;
local guideId;
local stepNum = 1;
local showEff = 0;
local mDelayTime = 0;

local isStart = -1;

function init()
	_G.print("*-----------"..this:getName().."    init");
	local thisLayout = this:getLayout();

	xinshouzhandou_panel = _G.CTypeCast:findLayout(thisLayout, "xinshouzhandou_panel");
	left_text_panel = _G.CTypeCast:findLayout(thisLayout, "left_text_panel");
	right_text_panel = _G.CTypeCast:findLayout(thisLayout, "right_text_panel");
	btn_skip = _G.CTypeCast:findButton(thisLayout, "btn_skip");
	
	
	local leftDialogText = _G.CTypeCast:findText(left_text_panel, "hero_text");
	local rightDialogText = _G.CTypeCast:findText(right_text_panel, "hero_text");
	
	leftRichText = _G.RichText:create(leftDialogText);
	rightRichText = _G.RichText:create(rightDialogText);
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2, _arg3, _arg4)

	if _ue == _G.UE_SHOW then
		mType = _arg0;
		
		local serverInfo = _G.ProtocolManager():getServerById(_G.ProtocolManager():getRecentlyServerId());		
		if mType == "xinshouyindao_dialog" then 
			-- guideId = _G.tonumber(_arg1);
			-- local guideStepData = _G.GuideUiTable():getItemById(guideId);
			-- if guideStepData then
				-- xinshouyindao_dialog_deal(guideStepData);
				-- this:show();
				-- if _G.SuperTools():isBelongStringSet(serverInfo.name, _G.TextManager():getText("GuildSkipWhiteList")) == true then--内网服显示跳过，外网服屏蔽跳过
					-- btn_skip:setVisible(true);
				-- else
					-- btn_skip:setVisible(false);
				-- end
			-- else
				-- xinshouyindao_hide();
			-- end
			
		elseif mType == "zhandou_dialog" then 
			local state = _G.tonumber(_arg1);
			
			if state == 0 then
				if _G.GameMachine():isPauseFight() == false then 
					_G.GameMachine():switchPauseFight();   --暂停战斗
				end
				this:show();
				xinshouyindao_updata_dialog();
	--			if _G.SuperTools():isBelongStringSet(serverInfo.name, _G.TextManager():getText("GuildSkipWhiteList")) == true then--内网服显示跳过，外网服屏蔽跳过
					btn_skip:setVisible(true);
	--			else
	--				btn_skip:setVisible(false);
	--			end
			-- else
				-- stepNum = 1;
				-- showEff = 0;
				-- xinshouyindao_hide();
			end
		elseif mType == "xinshouyindao_skill_delay" then   --释放大招后延时执行下一步
			_G.print("skill delay begin "..mDelayTime);
			if mGuidedSkill == true then
				mGuidedSkill = false;
				_G.MyTimer():registerAgent("useInitiativeSkill", "skill_callback", this:getName(), mDelayTime, 1);
			end
			
		elseif mType == "juqing_dialog" then 
			btn_skip:setVisible(false);
			set_juqing_dialog(_arg1, _arg2, _arg3, _arg4);	
			
		elseif mType == "juqing_dialog_start" then   --开始剧情对话
			if _G.GameMachine():isGameOver() == false then
				isStart = _G.tonumber(_arg1);   --0表示关卡开始剧情，1表示关卡结束剧情
				_G.GameMachine():nextDialog(isStart);
				
				btn_skip:setVisible(false);
				left_text_panel:setVisible(false);
				right_text_panel:setVisible(false);
				this:show();
			end
		end
	elseif _ue == _G.UE_HIDE then
		xinshouyindao_hide();
		this:close();
	elseif _ue == _G.UE_UPDATE then 

	elseif _ue == _G.UE_RECEIVE_BROADCAST then
	
	end

end

function xinshouyindao_hide()
	_G.print("---------hide")
	local leftSpine = _G.CTypeCast:findImageView(left_text_panel, "hero_spine");
	local rightSpine = _G.CTypeCast:findImageView(right_text_panel, "hero_spine");
	
	_G.SuperTools():removeAllSpine(leftSpine);
	_G.SuperTools():removeAllSpine(rightSpine);
	
	if _G.GameMachine():isPauseFight() == true then --恢复战斗
		_G.GameMachine():switchPauseFight();
	end
end

function exit()
	stepNum = 1;
	showEff = 0;
end

function onLoadJson(_result, _jsonString)

end

function onClick(_sender)
	local name = _sender:getName();
	_G.print("sender name = " .. name);
	if name == "xinshouzhandou_panel" then 
		if mType == "zhandou_dialog" then 
			xinshouyindao_updata_dialog();
		elseif mType == "xinshouyindao_dialog" then 
		
		elseif mType == "juqing_dialog" then 
			_G.GameMachine():nextDialog(isStart);
			--展示一个对话后要恢复战斗，不然不会update，下个对话就不会发下来
			if _G.GameMachine():isPauseFight() == true then 
				_G.GameMachine():switchPauseFight();  
			end
		end
	elseif name == "btn_skip" then 
		if mType == "zhandou_dialog" then 
			stepNum = 100;
			xinshouyindao_updata_dialog();
		end
	end
end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	--_sender 对应list , _touchSender 对应点中的控件 

end

-- function xinshouyindao_dialog_deal(guideStepData)
	
	-- local headName = guideStepData.headName;
	-- local spineId = guideStepData.spineId;
	-- spineId = spineId.."c"
	-- local dialogStr = guideStepData.noticeStr;

-- end

function xinshouyindao_updata_dialog()
	
	local dialogData = _G.NewGuideDialogTable():getItemById(stepNum);
	stepNum = stepNum + 1;
	_G.print("stepNum = "..stepNum);
	if dialogData == nil then 
		xinshouyindao_hide();
		stepNum = 1;
		showEff = 0;
		_G.sendC2SCmd("guide:finishFirstPk"); --完成新手战斗
		_G.GameStateManager():NextState(_G.IGameState.GS_MAIN_UI);
	--	_G.UIManager():FireEvent(_G.UE_SHOW, "main");
		_G.print("-------End Game");
		this:close();
	else
		local resID = dialogData.headResID;
		_G.print("resID = "..resID);
		if (resID == "") then 
			xinshouyindao_hide();
			this:hide();

			local heroId = dialogData.heroTempleteId;
			mDelayTime = dialogData.skillDelayTime;
			
			_G.print("hide dialog!!! heroId : "..heroId..", mDelayTime : "..mDelayTime);
			
			if stepNum == 21 then 
				_G.MyTimer():registerAgent("delayTime", "skill_callback", this:getName(), mDelayTime, 1);
				_G.GuideSystemManager():addFightGuideHero(2, 90018, 90022, true);
				return;
			elseif stepNum == 13 then 
				_G.MyTimer():registerAgent("delayTime", "skill_callback", this:getName(), mDelayTime, 1);
				_G.GuideSystemManager():addFightGuideEnemy(200011, 200015);
				return;
			elseif stepNum == 18 then 
				_G.MyTimer():registerAgent("delayTime", "skill_callback", this:getName(), mDelayTime, 1);
				_G.GuideSystemManager():addFightGuideEnemy(200015, 200016, true);
				return;
			elseif stepNum == 24 then 
				_G.MyTimer():registerAgent("delayTime", "skill_callback", this:getName(), mDelayTime, 1);
				_G.GuideSystemManager():addFightGuideEnemy(200016, 200017, true);
				return;
			end

			if heroId ~= 0 then --对话结束，英雄释放大招
				_G.GameMachine():setUpdateRoleFight(true);
				local hero = _G.GameMachine():getHeroByBaseId(heroId);
				if hero ~= nil then 
					hero:addMp(20000);
			if hero:isGroupB() == false then mGuidedSkill = true; end
					_G.print("hero addMp ".. heroId);
					if hero:isGroupB() == true then 
						hero:useInitiativeSkill();
						_G.MyTimer():registerAgent("useInitiativeSkill", "skill_callback", this:getName(), mDelayTime, 1);
						
						_G.print("hero:isGroupB() mDelayTime : "..mDelayTime);
					end
				else
					_G.print("-------hero is nil");
				end
			end

		else
			local name = dialogData.name;
			local dialog = dialogData.dialog;
			local side = dialogData.side; --0为左 1为右
			
			local text_panel = nil;
			if side == 0 then 
				left_text_panel:setVisible(true);
				right_text_panel:setVisible(false);
				text_panel = left_text_panel;
				
				leftRichText:setText(dialog);
			else
				left_text_panel:setVisible(false);
				right_text_panel:setVisible(true);
				text_panel = right_text_panel;
				
				rightRichText:setText(dialog);
			end
			
			local nameText = _G.CTypeCast:findText(text_panel, "hero_name");
			local spineWidget = _G.CTypeCast:findWidget(text_panel, "hero_spine");
			
			nameText:setText(name);
			_G.SuperTools():removeAllSpine(spineWidget);
			_G.SuperTools():displaySpine(spineWidget, resID);
		end
		
	end
end

function xinshouyindao_fight_over()
	_G.MyTimer():unregisterAgent("delayTime", this:getName());
	_G.MyTimer():unregisterAgent("useInitiativeSkill", this:getName());
	stepNum = 1;
	showEff = 0;
	_G.sendC2SCmd("guide:finishFirstPk");
	_G.GameStateManager():NextState(_G.IGameState.GS_MAIN_UI);
	xinshouyindao_hide();
	this:close();
	_G.print("-------End Game (fight over)");
end

function skill_callback()
	_G.print("skill_callback");
	mType = "zhandou_dialog";
	local dialogData = _G.NewGuideDialogTable():getItemById(stepNum);
	
	if dialogData == nil then 
		stepNum = 1;
		showEff = 0;
		_G.sendC2SCmd("guide:finishFirstPk"); --完成新手战斗
		_G.GameStateManager():NextState(_G.IGameState.GS_MAIN_UI);
	--	_G.UIManager():FireEvent(_G.UE_SHOW, "main");	
		xinshouyindao_hide();
		this:close();
		_G.print("-------End Game");
		return;
	end
	
	local heroId = dialogData.heroTempleteId;
	mDelayTime = dialogData.skillDelayTime;
	
	_G.print("--------skill_callback hero " .. heroId);
	if heroId ~= 0 then --对话结束，英雄释放大招			
		local hero = _G.GameMachine():getHeroByBaseId(heroId);
		
		if hero ~= nil then 
			stepNum = stepNum + 1
			hero:addMp(20000);
			if hero:isGroupB() == false then mGuidedSkill = true; end
					
			if hero:isGroupB() == true then 
				hero:useInitiativeSkill();
				_G.MyTimer():registerAgent("useInitiativeSkill", "skill_callback", this:getName(), mDelayTime, 1);
						
				_G.print("hero:isGroupB() mDelayTime : "..mDelayTime);
			end
		else 
			_G.print("hero is nil");
		end
	else
		this:show();
		xinshouyindao_updata_dialog();
		if _G.GameMachine():isPauseFight() == false then 
			_G.GameMachine():switchPauseFight();   --暂停战斗
		end
	end
end

--设置剧情对话内容
function set_juqing_dialog(dialog, img, name, infoType)
	--暂停战斗
	if _G.GameMachine():isPauseFight() == false then 
		_G.GameMachine():switchPauseFight();
	end
	
	local m_type = _G.tonumber(infoType);
	local text_panel;
	if m_type == 0 then
		left_text_panel:setVisible(true);
		right_text_panel:setVisible(false);
		text_panel = left_text_panel;
		
		leftRichText:setText(dialog);
	else
		left_text_panel:setVisible(false);
		right_text_panel:setVisible(true);
		text_panel = right_text_panel;
		
		rightRichText:setText(dialog);
	end
	
	local nameText = _G.CTypeCast:findText(text_panel, "hero_name");
	local spineWidget = _G.CTypeCast:findWidget(text_panel, "hero_spine");
			
	nameText:setText(name);
	_G.SuperTools():removeAllSpine(spineWidget);
	_G.SuperTools():displaySpine(spineWidget, img);
end