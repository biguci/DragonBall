local mSaveId;
local open_bgmusic_button = nil;
local close_bgmusic_button = nil;
local open_effmusic_button = nil;
local close_effmusic_button = nil;
local bg_music_text = nil;
local effect_music_text = nil;

function init()
	local rootNode = this:getLayout();
	mSaveId = 0;

	open_bgmusic_button = _G.CTypeCast:findButton(rootNode, "open_bgmusic_button");
	close_bgmusic_button = _G.CTypeCast:findButton(rootNode, "close_bgmusic_button");
	open_effmusic_button = _G.CTypeCast:findButton(rootNode, "open_effmusic_button");
	close_effmusic_button = _G.CTypeCast:findButton(rootNode, "close_effmusic_button");

	bg_music_text = _G.CTypeCast:findText(rootNode, "bg_music_text");
	effect_music_text = _G.CTypeCast:findText(rootNode, "effect_music_text");
	exit_fight_txt = _G.CTypeCast:findText(rootNode, "exit_fight_txt");
	continue_fight_txt = _G.CTypeCast:findText(rootNode, "continue_fight_txt");

	exit_fight_txt:setString(_G.TextManager():getText("exit_fight"))
	continue_fight_txt:setString(_G.TextManager():getText("continue_fight"))
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)

	if _ue == _G.UE_SHOW then
		zhandouzanting_iniSetting();
		mSaveId = _G.tonumber(_arg0);
		this:show();
	elseif _ue == _G.UE_HIDE then
		this:hide();
	elseif _ue == _G.UE_CLOSE then
		this:close();
	elseif _ue == _G.UE_RECEIVE_BROADCAST then
		
	end

end

function onLoadJson(_result, _jsonString)

end

function onClick(_sender)
	local name = _sender:getName();
	if name == "exit_button" then
		exitbtn_onClicked();
		this:close();
	elseif name == "open_bgmusic_button" then --背景音乐开关 开
		bg_music_onClick(false);
	elseif name == "close_bgmusic_button" then --背景音乐开关 关
		bg_music_onClick(true);
	elseif name == "open_effmusic_button" then --音效开关 开
		effect_music_onClick(false);
	elseif name == "close_effmusic_button" then --音效开关 关
		effect_music_onClick(true);
	elseif name == "continue_button" then --继续游戏
		_G:GameMachine():switchPauseFight();
		this:close();
	end
end

function bg_music_onClick( _isEnable )
	-- body
	open_bgmusic_button:setVisible(_isEnable);
	open_bgmusic_button:setEnabled(_isEnable);

	close_bgmusic_button:setVisible(not _isEnable);
	close_bgmusic_button:setEnabled(not _isEnable);

	_G.AudioManager():setPlayBgMusic(_isEnable);
	if _isEnable then
		_G:GameMachine():playFightBgMusic();
	end

	if _isEnable then
		local showMsg = _G.TextManager():getText("open_bg_music");
		bg_music_text:setString(showMsg);
	else
		local showMsg = _G.TextManager():getText("close_bg_music");
		bg_music_text:setString(showMsg);
	end
end

function effect_music_onClick( _isEnable )
	-- body
	open_effmusic_button:setVisible(_isEnable);
	open_effmusic_button:setEnabled(_isEnable);

	close_effmusic_button:setVisible(not _isEnable);
	close_effmusic_button:setEnabled(not _isEnable);

	_G.AudioManager():setPlayEffect(_isEnable);

	if _isEnable then
		local showMsg = _G.TextManager():getText("open_eff_music");
		effect_music_text:setString(showMsg);
	else
		local showMsg = _G.TextManager():getText("close_eff_music");
		effect_music_text:setString(showMsg);
	end
end

-- 初始化音效设置
function zhandouzanting_iniSetting()
	local isEnableBg = _G.AudioManager():getIsPlayBgMusic();
	if isEnableBg then
		local showMsg = _G.TextManager():getText("open_bg_music");
		bg_music_text:setString(showMsg);
	else
		local showMsg = _G.TextManager():getText("close_bg_music");
		bg_music_text:setString(showMsg);
	end

	open_bgmusic_button:setVisible(isEnableBg);
	open_bgmusic_button:setEnabled(isEnableBg);

	close_bgmusic_button:setVisible(not isEnableBg);
	close_bgmusic_button:setEnabled(not isEnableBg);


	local isEnableEff = _G.AudioManager():getIsPlayEffect();
	if isEnableEff then
		local showMsg = _G.TextManager():getText("open_eff_music");
		effect_music_text:setString(showMsg);
	else
		local showMsg = _G.TextManager():getText("close_eff_music");
		effect_music_text:setString(showMsg);
	end

	open_effmusic_button:setVisible(isEnableEff);
	open_effmusic_button:setEnabled(isEnableEff);

	close_effmusic_button:setVisible(not isEnableEff);
	close_effmusic_button:setEnabled(not isEnableEff);
end

-- 退出战斗
function exitbtn_onClicked()
	-- body
	_G.battle_jiesuan_dealByType(false);

	if(_G.Battle_Setting.dfmg_fight_type == 1) then
		_G.sendC2SCmd("guan:cancelFight:"..mSaveId..":"..Battle_Setting.dfmg_fight_type);
	else
		_G.sendC2SCmd("guan:cancelFight:"..mSaveId);
	end
end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	--_sender 对应list , _touchSender 对应点中的控件 

end