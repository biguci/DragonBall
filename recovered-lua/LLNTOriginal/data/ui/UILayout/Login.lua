local login_eff = nil;
local login_bg = nil;
local btn_login_Third = nil;
local Str_account = nil;
local Str_psw = nil;
local cb_savePsw = nil;
local loginPanel = nil;
local login_logo_img = nil;
local cb_proto = nil;
local prv_procol_txt_a=nil;
local prv_procol_txt_b=nil;
local prv_procol_txt=nil;

function init()
	_G.SuperTools():openMyConsole();--打开我的控制台
	_G.Print("=-=======init ui:"..this:getName());
	
	_G.GuideManager():setMoveTimeDefiniteValue(0.3);
	_G.GuideManager():setMoveTimeChangeValue(0.5);
	
	local thisLayout = this:getLayout();
	Str_account = _G.CTypeCast:findTextField(thisLayout, "Str_account");
	Str_psw = _G.CTypeCast:findTextField(thisLayout, "Str_psw");
	cb_savePsw = _G.CTypeCast:findCheckBox(thisLayout, "cb_savePsw");
	loginPanel = _G.CTypeCast:findLayout(thisLayout, "loginPanel");
	btn_login_Third = _G.CTypeCast:findButton(thisLayout, "btn_login_Third");
	login_bg = _G.CTypeCast:findLayout(thisLayout, "login_bg");
	login_eff = _G.CTypeCast:findLayout(thisLayout, "login_eff");
	account_txt = _G.CTypeCast:findText(thisLayout, "account_txt");
	password_txt = _G.CTypeCast:findText(thisLayout, "password_txt");
	login_txt = _G.CTypeCast:findText(thisLayout, "login_txt");
	remember_psw = _G.CTypeCast:findText(thisLayout, "remember_psw");
	txt_modifyPsw = _G.CTypeCast:findText(thisLayout, "txt_modifyPsw");
	login_logo_img = _G.CTypeCast:findImageView(thisLayout, "login_logo_img");
	cb_proto=_G.CTypeCast:findCheckBox(thisLayout, "cb_prv_procotl");
	prv_procol_txt = _G.CTypeCast:findText(thisLayout, "prv_procol_txt");
	prv_procol_txt_a = _G.CTypeCast:findText(thisLayout, "prv_procol_txt_a");
	prv_procol_txt_b = _G.CTypeCast:findText(thisLayout, "prv_procol_txt_b");

	account_txt:setString(_G.TextManager():getText("account"))
	password_txt:setString(_G.TextManager():getText("password"))
	login_txt:setString(_G.TextManager():getText("click_login"))
	remember_psw:setString(_G.TextManager():getText("remember_psw"))
	txt_modifyPsw:setString(_G.TextManager():getText("modify_psw"))
	Str_account:setPlaceHolder(_G.TextManager():getText("input_account"))
	Str_psw:setPlaceHolder(_G.TextManager():getText("input_psw"))

	local unionId = _G.ThirdPlatformManager():getUnionId().."";
	_G.print("unionId========crazyDon========>"..unionId);

	if (_G.ConfigManager():getResType() == 1 or unionId == "8003" or unionId == "8004" or unionId == "8006" or unionId == "8007" or unionId == "8010" or unionId == "8011") then
		login_logo_img:setVisible(false);
		login_eff:setVisible(false);
	end
end

function exit()
	-- body
	_G.SuperTools():removeUIEffect(this:getName());
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)
	
	if _ue == _G.UE_SHOW then
		this:show();
		_G.ThirdPlatformManager():sendGameStatus("login");
		
		_G.SuperTools():playUiEffectNode(40014,login_bg,this:getName())
		_G.SuperTools():playUiEffectNode(40070,login_eff,this:getName())
		initData();
	elseif _ue == _G.UE_HIDE then
		this:close();
		_G.SuperTools():removeUIEffect(this:getName());
		_G.ThirdPlatformManager():callReLogin("CloseLoginUI");
		
	elseif _ue == _G.UE_RECEIVE_BROADCAST then
		
	elseif _ue == _G.UE_UPDATE then
		if _arg0 == "updateLoginBtn" then
			operateThirdLoginBtn();
		elseif _arg0 == "cleanOldPsw" then
			Str_psw:setString("");
			_G.ProtocolManager():cleanOldPswd();
		end
	end
	
end

function onLoadJson(_result, _jsonString)

end

function onClick(_sender)
	local name = _sender:getName();
	_G.print("---->name:"..name);
	_G.SuperTools():debug("login onclick..");
	
	if name == "btn_login" then
		checkLogin();
--		_G.SuperTools():setWidgetGray(btn_login, false);
	elseif name == "btn_login_Third" then
		local unionId = _G.ThirdPlatformManager():getUnionId();
		--unionId=91141;
		if unionId >= 191141 then
			--检查有无打钩
			if cb_proto:getSelectedState() ~= true then
				_G.MsgBox():addConfirmAgain2("","Cần tick đồng ý thỏa thuận mới vào được game.","","");
				return;
			end
		end
		_G.ThirdPlatformManager():callReLogin("ClickLoginBtn");
	elseif name == "btn_register" then
		register();
	elseif name == "cb_savePsw" then
--		saveInfo();
	elseif name == "btn_visitorLogin" then
--		_G.SuperTools():setNodeGray(btn_login, false);
        autoLogin();
	elseif name == "txt_modifyPsw" then
		_G.UIManager():FireEvent(_G.UE_SHOW, "login_xiugaimima");
	elseif name == "prv_procol_txt_a" then
		_G.SuperTools():debug("prv_procol_txt_a");
		_G.ThirdPlatformManager():callReLogin("prv_procol_txt_a");
	elseif name == "prv_procol_txt_b" then
		_G.SuperTools():debug("prv_procol_txt_b");
		_G.ThirdPlatformManager():callReLogin("prv_procol_txt_b");
	end
end

function onTouch(_sender, _type)
	local name = _sender:getName();
	if _type == 2 or _type == 3 then
		_G.print("=========onTouch name:"..name);
		if name == "cb_savePsw" then
			local bat = cb_savePsw:getSelectedState();
			saveInfo(bat);
			_G.SuperTools():setValue("dl_nho_mk", bat and "1" or "0");
			if bat ~= true then
				_G.SuperTools():setValue("dl_psw", "");   -- bo tick -> xoa mat khau da nho
			else
				nhoTaiKhoan(Str_account:getString(), Str_psw:getString());
			end
		end
	end
end

function checkLogin()
	local account = Str_account:getString();
	local psw = Str_psw:getString();
	
	_G.print("=====account:"..account);
	_G.print("=====psw:"..psw);
	if psw ~= "" and account ~= "" then
		-- NHO LAI de lan sau tu dien san (nguoi choi chi can bam Dang nhap).
		nhoTaiKhoan(account, psw);
		_G.SuperTools():showDamper_Net(true);
		_G.ProtocolManager():login(account, psw);
	else
		_G.MsgBox():showSimpleMsg(_G.TextManager():getText("info_null"));
	end
	
end

function register()
	local minLen = 6;
	local maxLen = 18;
	local account = Str_account:getString();
	local psw = Str_psw:getString();
	
	if psw ~= "" and account ~= "" then
		local aLen = _G.string.len(account);
		local pLen = _G.string.len(psw);
		_G.print("===aLen:"..aLen.."  pLen:"..pLen);
		if aLen < minLen or aLen > maxLen then
			_G.MsgBox():showSimpleMsg(_G.TextManager():getText2("Tips_account", minLen.."#"..maxLen));
			return;
		end
		if pLen < minLen or pLen > maxLen then
			_G.MsgBox():showSimpleMsg(_G.TextManager():getText2("Tips_psw", minLen.."#"..maxLen));
			return;
		end
		nhoTaiKhoan(account, psw);
		_G.SuperTools():showDamper_Net(true);
		_G.ProtocolManager():registerAccount(account, psw, 1);
	else
		_G.MsgBox():showSimpleMsg(_G.TextManager():getText("info_null"));
	end
end

function initData()
	local ret = _G.ProtocolManager():getLastSavePswStatus();
	-- Mac dinh BAT "luu mat khau" (nguoi choi than phai go lai mat khau moi lan vao).
	-- Da tung bo tick thi ton trong lua chon do (`dl_nho_mk` = "0").
	if _G.SuperTools():getValue("dl_nho_mk") ~= "0" then
		ret = true;
		_G.ProtocolManager():setLastSavePswStatus(true);
	end
	cb_savePsw:setSelectedState(ret);
	
	showInfo();
	isThird();
end

function saveInfo(_flag)
	_G.print("================ _flag:".._G.btoa(_flag));
	_G.ProtocolManager():setLastSavePswStatus(_flag);
end

-- Luu ten + mat khau vao kho ben cua client (song qua tat/mo game). Chi luu khi o
-- "luu mat khau" dang bat; bo tick thi XOA di.
function nhoTaiKhoan(account, psw)
	if cb_savePsw ~= nil and cb_savePsw:getSelectedState() ~= true then
		_G.SuperTools():setValue("dl_psw", "");
		return;
	end
	if account ~= nil and account ~= "" then
		_G.SuperTools():setValue("dl_acc", account);
	end
	if psw ~= nil and psw ~= "" then
		_G.SuperTools():setValue("dl_psw", psw);
	end
end

function showInfo()
	local account = _G.ProtocolManager():getLastLoginAccount();
	_G.print("=====last  account:"..account);
	Str_account:setString(account);
	local ret = _G.ProtocolManager():getLastSavePswStatus();
	if ret == true then
		local psw = _G.ProtocolManager():getLastLoginPswd();
		Str_psw:setString(psw);
	else
		Str_psw:setString("");
	end

	-- DIEN SAN tu kho ben: engine khong phai luc nao cung giu lai mat khau sau khi
	-- thoat game, nen nguoi choi cu phai go lai. Uu tien gia tri engine, thieu thi lay
	-- cai minh da nho.
	local acc_nho = _G.SuperTools():getValue("dl_acc");
	local psw_nho = _G.SuperTools():getValue("dl_psw");
	if (Str_account:getString() == nil or Str_account:getString() == "")
		and acc_nho ~= nil and acc_nho ~= "" then
		Str_account:setString(acc_nho);
	end
	if (Str_psw:getString() == nil or Str_psw:getString() == "")
		and psw_nho ~= nil and psw_nho ~= "" then
		Str_psw:setString(psw_nho);
	end
	
	local tempAccount = _G.ConfigData():getGameConfig("Account");
	local tempPsw = _G.ConfigData():getGameConfig("Psw");
	if tempAccount ~= "" and tempPsw ~= "" then
		Str_account:setString(tempAccount);
		Str_psw:setString(tempPsw);
		_G.print("======use GameConfig!!!");
	end
end

--判断是否第三方登录
function isThird()
	if _G.ThirdPlatformManager():isThirdLogin() then
		loginPanel:setVisible(false);
		btn_login_Third:setVisible(true);
		operateThirdLoginBtn();
		_G.ThirdPlatformManager():callReLogin("OpenLoginUI");
		login_logo_img:setVisible(false);
		cb_proto:setVisible(true);
		prv_procol_txt:setVisible(true);
		prv_procol_txt_a:setVisible(true);
		prv_procol_txt_b:setVisible(true);
	else
		loginPanel:setVisible(true);
		btn_login_Third:setVisible(false);

		-- test
		--loginPanel:setVisible(false);
		--btn_login_Third:setVisible(true);
	end
end

--显示/隐藏loginbtn
function operateThirdLoginBtn()
	if _G.ThirdPlatformManager():isShowUILoginBtn() then
		btn_login_Third:setVisible(true);
	else
		btn_login_Third:setVisible(false);
	end
end

function ActionTimeLine_onFinished(_animationName, _key)
	_G.print("==============_animationName:".._animationName.."   _key:".._key);
	--做自动登录流程
	_G.ThirdPlatformManager():isAutoEntryGame("autoLogin", this:getName());
end

function autoLogin()
	-- ===== GIU TAI KHOAN KHACH QUA MOI LAN MO GAME =====
	-- BUG CU: moi lan tu dang nhap deu sinh ten NGAU NHIEN ("abc"..getRandom()) roi
	-- `register()` -> mo game lan sau la MOT TAI KHOAN MOI => nguoi choi "mat tai khoan".
	-- Nay nho ten VA mat khau vao kho ben cua client (SuperTools setValue/getValue —
	-- cung cho client dung cho cac tuy chon "khong nhac lai", song qua restart),
	-- lan sau dung LAI dung tai khoan do.
	local name = _G.SuperTools():getValue("dl_guest_acc");
	local psw = _G.SuperTools():getValue("dl_guest_psw");
	if name == nil or name == "" then
		local ret = _G.SuperTools():getRandom();
		name = "abc"..ret;
		_G.SuperTools():setValue("dl_guest_acc", name);
	end
	if psw == nil or psw == "" then
		-- luu ca mat khau: neu getGuestPassword() doi theo lan chay thi dang nhap lai
		-- se "sai mat khau" du ten dung.
		psw = _G.SuperTools():getGuestPassword();
		_G.SuperTools():setValue("dl_guest_psw", psw);
	end
	_G.print("=======autoLogin====name:"..name);
	Str_account:setString(name);
	Str_psw:setString(psw);
	
	register();
end