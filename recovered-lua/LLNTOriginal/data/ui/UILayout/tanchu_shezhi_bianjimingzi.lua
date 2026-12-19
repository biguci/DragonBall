local isname;
local iscdkey;


function init()
	local rootNode = this:getLayout();

	bjmz_name_txt = _G.CTypeCast:findText(rootNode, "bjmz_name_txt"); 
	change_name_str = _G.CTypeCast:findTextField(rootNode, "change_name_str"); 
	cdkey_textfield = _G.CTypeCast:findTextField(rootNode, "cdkey_textfield"); 
	bianjimingzi_random = _G.CTypeCast:findButton(rootNode, "bianjimingzi_random");
	bjmz_cdkey_txt = _G.CTypeCast:findText(rootNode, "bjmz_cdkey_txt"); 
	bianjimingzi_ok_Btn = _G.CTypeCast:findButton(rootNode, "bianjimingzi_ok_Btn");
	bianjimingzi_cancle_Btn = _G.CTypeCast:findButton(rootNode, "bianjimingzi_cancle_Btn");
	bianjimingzi_yes_Btn = _G.CTypeCast:findButton(rootNode, "bianjimingzi_yes_Btn");

	bjmz_cdkey_txt:setString(_G.TextManager():getText("cdkey"))
	bjmz_name_txt:setString(_G.TextManager():getText("inputname"))
	change_name_str:setPlaceHolder(_G.TextManager():getText("input_name"))
	cdkey_textfield:setPlaceHolder(_G.TextManager():getText("input_cdkey"))
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)
	_G.print(_arg0);
	if _ue == _G.UE_SHOW then
		this:show();
		if _arg0 == "isname" then
			local nickname = _G.UserManager():getNickName();
			_G.print("nickname================================"..nickname)
			if nickname == "" then
				bianjimingzi_yes_Btn:setVisible(true)
				bianjimingzi_cancle_Btn:setVisible(false)
				bianjimingzi_ok_Btn:setVisible(false)
			else
				bianjimingzi_yes_Btn:setVisible(false)
				bianjimingzi_cancle_Btn:setVisible(true)
				bianjimingzi_ok_Btn:setVisible(true)	
			end	
			isname = true
			iscdkey = false
			bjmz_cdkey_txt:setVisible(false)
			cdkey_textfield:setVisible(false)
			bjmz_name_txt:setVisible(true)
			change_name_str:setVisible(true)
			bianjimingzi_random:setVisible(true)
			local nickname = _G.UserManager():getNickName();
			change_name_str:setString(nickname)
		elseif _arg0 == "iscdkey" then
			bianjimingzi_yes_Btn:setVisible(false)
				bianjimingzi_cancle_Btn:setVisible(true)
				bianjimingzi_ok_Btn:setVisible(true)
			isname = false
			iscdkey = true
			bjmz_name_txt:setVisible(false)
			change_name_str:setVisible(false)	
			bjmz_cdkey_txt:setVisible(true)
			cdkey_textfield:setVisible(true)
			bianjimingzi_random:setVisible(false)
		end	

	elseif _ue == _G.UE_HIDE then
		this:hide();
	elseif _ue == _G.UE_RECEIVE_BROADCAST then
	
	elseif _ue == _G.UE_UPDATE then 
		this:hide();
	end

end

function onLoadJson(_result, _jsonString)	
	if _jsonString == nil then
        return;
    end
    _G.print(_jsonString)
    local content = _G.cjson.decode(_jsonString);
    local name = content["name"]

    change_name_str:setString(name)
end

function onClick(_sender)
	local name = _sender:getName();
	if name == "bianjimingzi_cancle_Btn" then
		local myName = _G.UserManager():getNickName();
		_G.print("myName=========="..myName)
		if myName == "" then
			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("noname"), "", "", "tanchukuang");
			return;
		end	
		this:hide()
	elseif name == "bianjimingzi_yes_Btn" then
		local nickname = change_name_str:getString()
			if nickname == "" then
				_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("nilname"), "", "", "tanchukuang");
				return;
			end	
			_G.print("nickname1........"..nickname)
			_G.CPacketManager:sendC2SCmd("player:modifyName:"..nickname);

	elseif name == "bianjimingzi_ok_Btn" then
		if isname == true then 
			local nickname = change_name_str:getString()
			if nickname == "" then
				_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("nilname"), "", "", "tanchukuang");
				return;
			end	
			_G.print("nickname1........"..nickname)
			_G.CPacketManager:sendC2SCmd("player:modifyName:"..nickname);
		elseif iscdkey == true then 
			local cdkey = cdkey_textfield:getString()
			_G.CPacketManager:sendC2SCmd("cdkey:exchange:"..cdkey);
		end	
		local myName = _G.UserManager():getNickName();
		--if myName ~= "" then
		--	this:hide()
		--end
	elseif name == "bianjimingzi_random" then
		_G.CPacketManager:sendC2SCmd("player:sendRandomName");
		
	end	

end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	--_sender 对应list , _touchSender 对应点中的控件 

end