


function init()
	local rootNode = this:getLayout();
	
	shezhi_close_Btn = _G.CTypeCast:findButton(rootNode, "shezhi_close_Btn");
	sys_setting_Btn = _G.CTypeCast:findButton(rootNode, "sys_setting_Btn");
	team_lv_txt = _G.CTypeCast:findText(rootNode, "team_lv_txt"); 
	team_exp_txt = _G.CTypeCast:findText(rootNode, "team_exp_txt"); 
	hero_maxlv_txt = _G.CTypeCast:findText(rootNode, "hero_maxlv_txt"); 
	play_id_txt = _G.CTypeCast:findText(rootNode, "play_id_txt"); 
	player_name_txt = _G.CTypeCast:findText(rootNode, "player_name_txt");
	name_change_Btn = _G.CTypeCast:findButton(rootNode, "name_change_Btn");
	touxiang_kuang = _G.CTypeCast:findImageView(rootNode, "touxiang_kuang");
	player_icon = _G.CTypeCast:findImageView(rootNode, "player_icon");
	xtxk_Btn = _G.CTypeCast:findButton(rootNode, "xtxk_Btn");
	cdkey_Btn = _G.CTypeCast:findButton(rootNode, "cdkey_Btn");

	ziliao_lv_txt = _G.CTypeCast:findText(rootNode, "ziliao_lv_txt");
	ziliao_exp_txt = _G.CTypeCast:findText(rootNode, "ziliao_exp_txt");
	ziliao_lvlimit_txt = _G.CTypeCast:findText(rootNode, "ziliao_lvlimit_txt");
	ziliao_id_txt = _G.CTypeCast:findText(rootNode, "ziliao_id_txt");

	ziliao_lv_txt:setString(_G.TextManager():getText("ziliao_lv"))
	ziliao_exp_txt:setString(_G.TextManager():getText("ziliao_exp"))
	ziliao_lvlimit_txt:setString(_G.TextManager():getText("ziliao_lvlimit"))
	ziliao_id_txt:setString(_G.TextManager():getText("ziliao_id"))

	if _G.ConfigManager():getResType() == 1 then
		cdkey_Btn:setVisible(false);
	end
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)

	if _ue == _G.UE_SHOW then
		this:show();
		local nickname = _G.UserManager():getNickName();
		local curLv = _G.UserManager():getLevel()
		local expData = _G.ExpTable():getExpDataByLv(curLv)
  		local maxexp = expData.teamExp
   		local curexp = _G.UserManager():getExp() 
		local loginId = _G.UserManager():getLoginId()
		local playericon = _G.UserManager():getPlayerIcon()
		local touxiangkuang = _G.UserManager():getPlayerKuang()
		_G.print("touxiangkuang==========="..touxiangkuang)
		_G.print("playericon........."..playericon)
		if playericon == 4019 then
			playericon = 7018
		end	
		player_name_txt:setText(nickname);
		play_id_txt:setText(loginId);
		team_lv_txt:setText(curLv)
		hero_maxlv_txt:setText(curLv)
		team_exp_txt:setText(curexp.."/"..maxexp)
		player_icon:loadTexture(playericon)
		touxiang_kuang:loadTexture(touxiangkuang)
	elseif _ue == _G.UE_HIDE then
		this:hide();
	elseif _ue == _G.UE_RECEIVE_BROADCAST then
	
	elseif _ue == _G.UE_UPDATE	then 
		local nickname = _G.UserManager():getNickName();
		local playericon = _G.UserManager():getPlayerIcon()
		local touxiangkuang = _G.UserManager():getPlayerKuang()
		player_name_txt:setText(nickname);
		player_icon:loadTexture(playericon)
		touxiang_kuang:loadTexture(touxiangkuang)
	end

end

function onLoadJson(_result, _jsonString)

end

function onClick(_sender)
	local name = _sender:getName();
	if name == "shezhi_close_Btn" then
		--this:hide();
		this:close();
		--_G.UIManager():FireEvent(_G.UE_UPDATE, "main");
	elseif name == "name_change_Btn" then
		_G.UIManager():FireEvent1s(_G.UE_SHOW,"isname", "tanchu_shezhi_bianjimingzi");
	elseif name == "xtxk_Btn" then 
	   -- _G.UIManager():FireEvent(_G.UE_SHOW, "tanchu_shezhi_xuantouxiang");
    	_G.CPacketManager:sendC2SCmd("player:openIconUi")
    	_G.SuperTools():showDamper_Net(true);
	elseif name == "ljdz_Btn" then 
		_G.UIManager():FireEvent3s(_G.UE_SHOW,_G.TextManager():getText("tips")," "," ", "tanchukuang");
	elseif name == "sys_setting_Btn" then 
		_G.CPacketManager:sendC2SCmd("player:systemSettingUi")
		_G.UIManager():FireEvent(_G.UE_SHOW, "tanchu_shezhi_xitong");	
	elseif(name == "cdkey_Btn") then
		_G.UIManager():FireEvent1s(_G.UE_SHOW,"iscdkey", "tanchu_shezhi_bianjimingzi");   	
	end	

end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	--_sender 对应list , _touchSender 对应点中的控件 

end