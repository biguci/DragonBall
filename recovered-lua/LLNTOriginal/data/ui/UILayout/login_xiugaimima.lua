
local isUseShowPsw;

function init()
	local thisLayout = this:getLayout();
	
	Str_account = _G.CTypeCast:findTextField(thisLayout, "Str_account");
	Str_psw = _G.CTypeCast:findTextField(thisLayout, "Str_psw");
	Str_newPsw = _G.CTypeCast:findTextField(thisLayout, "Str_newPsw");
	Str_newPsw2 = _G.CTypeCast:findTextField(thisLayout, "Str_newPsw2");
	
	cb_showPsw = _G.CTypeCast:findCheckBox(thisLayout, "cb_showPsw");
	btn_ok = _G.CTypeCast:findButton(thisLayout, "btn_ok");
	btn_back = _G.CTypeCast:findButton(thisLayout, "btn_back");

	xgmm_txt1 = _G.CTypeCast:findText(thisLayout, "xgmm_txt1");
	xgmm_txt2 = _G.CTypeCast:findText(thisLayout, "xgmm_txt2");
	xgmm_txt3 = _G.CTypeCast:findText(thisLayout, "xgmm_txt3");
	xgmm_txt4 = _G.CTypeCast:findText(thisLayout, "xgmm_txt4");
	xgmm_txt5 = _G.CTypeCast:findText(thisLayout, "xgmm_txt5");

	xgmm_txt1:setString(_G.TextManager():getText("account"))
	xgmm_txt2:setString(_G.TextManager():getText("old_psw"))
	xgmm_txt3:setString(_G.TextManager():getText("new_psw"))
	xgmm_txt4:setString(_G.TextManager():getText("new_psw"))
	xgmm_txt5:setString(_G.TextManager():getText("show_psw"))

	Str_account:setPlaceHolder(_G.TextManager():getText("xgmm_account"));
	Str_psw:setPlaceHolder(_G.TextManager():getText("xgmm_old_psw"))
	Str_newPsw:setPlaceHolder(_G.TextManager():getText("xgmm_new_psw"))
	Str_newPsw2:setPlaceHolder(_G.TextManager():getText("xgmm_new_psw2"))
	
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)

	if _ue == _G.UE_SHOW then
		this:show();
		initData();
	elseif _ue == _G.UE_HIDE then
		this:close();
	elseif _ue == _G.UE_UPDATE then
		if _arg0 == "result" then
			_G.print("============ _arg1:".._arg1);
			--0 成功 其他失败
			if _arg1 == 0 then
				this:close();
				_G.UIManager():FireEvent1s(_G.UE_UPDATE, "cleanOldPsw", "Login");
			end
		end
	elseif _ue == _G.UE_RECEIVE_BROADCAST then
		
	end

end

function onLoadJson(_result, _jsonString)

end

function onClick(_sender)
	local name = _sender:getName();
	_G.print("=========onClick name:"..name);
	if name == "btn_back" then
		this:close();
	elseif name == "btn_ok"	then
		submitResult();
	end
	
end

function onTouch(_sender, _type)
	local name = _sender:getName();
	if _type == 2 or _type == 3 then
		_G.print("=========onTouch name:"..name);
		
		if name == "cb_showPsw" then
			isUseShowPsw = not isUseShowPsw;
			showPsw(isUseShowPsw);
		end
	end
	
end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	--_sender 对应list , _touchSender 对应点中的控件 

end

function initData()
	Str_account:setString("");
	Str_psw:setString("");
	Str_newPsw:setString("");
	Str_newPsw2:setString("");

	isUseShowPsw = true;
	showPsw(true);
	cb_showPsw:setSelectedState(false);
end

function showPsw(_flag)
	local cache = Str_psw:getStringValue();
	local cache2 = Str_newPsw:getStringValue();
	local cache3 = Str_newPsw2:getStringValue();
	
--	_G.print("______cache:"..cache.."   cache2:"..cache2.."   cache3:"..cache3);
	
	Str_psw:setString("");
	Str_newPsw:setString("");
	Str_newPsw2:setString("");
	
	Str_psw:setPasswordEnabled(_flag);
	Str_newPsw:setPasswordEnabled(_flag);
	Str_newPsw2:setPasswordEnabled(_flag);
	
--	_G.print("______Str_psw:".._G.btoi(Str_psw:isPasswordEnabled()).."   Str_newPsw:".._G.btoi(Str_newPsw:isPasswordEnabled()).."   Str_newPsw2:".._G.btoi(Str_newPsw2:isPasswordEnabled()));
	
	Str_psw:setString(cache);
	Str_newPsw:setString(cache2);
	Str_newPsw2:setString(cache3);
end

function submitResult()
	local account = Str_account:getStringValue();
	local oldPsw = Str_psw:getStringValue();
	local newPsw = Str_newPsw:getStringValue();
	local newPsw2 = Str_newPsw2:getStringValue();
	
	if account == "" or oldPsw == "" or newPsw == "" or newPsw2 == "" then
		_G.MsgBox():addConfirmAgain2("", _G.TextManager():getText("tips_empty"), "", "");
		return;
	end
	
	if newPsw ~= newPsw2 then
		_G.MsgBox():addConfirmAgain2("", _G.TextManager():getText("tips_NotTheSamePsw"), "", "");
		return;
	end
	if oldPsw == newPsw then
		_G.MsgBox():addConfirmAgain2("", _G.TextManager():getText("tips_theSamePsw"), "", "");
		return;
	end
	
	_G.ProtocolManager():changePassword(account, oldPsw, newPsw);
end