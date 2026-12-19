
local power = nil;
function init()
	local rootNode = this:getLayout(); 
	lm_shezhi = _G.CTypeCast:findButton(rootNode, "lm_shezhi");
	lm_disband = _G.CTypeCast:findButton(rootNode, "lm_disband");
	apply_Btn = _G.CTypeCast:findButton(rootNode, "apply_Btn");
	change_gonggao = _G.CTypeCast:findButton(rootNode, "change_gonggao");
	member_guanli = _G.CTypeCast:findButton(rootNode, "member_guanli");
	lm_guanli_close = _G.CTypeCast:findButton(rootNode, "lm_guanli_close");
	apply_Btn_redpoint =  _G.CTypeCast:findImageView(rootNode, "apply_Btn_redpoint");
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)

	if _ue == _G.UE_SHOW then
		this:show();
		power = _arg0;
		power = power/10;
		if power == 1 then 
			lm_shezhi:setEnabled(false);
			--member_guanli:setEnabled(false);
			lm_disband:setEnabled(false);
			_G.SuperTools():batchSetColor(lm_shezhi, _G.MyColor3B.GRAY);
			--_G.SuperTools():batchSetColor(member_guanli, _G.MyColor3B.GRAY);
			_G.SuperTools():batchSetColor(lm_disband, _G.MyColor3B.GRAY);
		elseif power == 2 then 
			lm_shezhi:setEnabled(true);
			member_guanli:setEnabled(true);
			lm_disband:setEnabled(true);
			_G.SuperTools():batchSetColor(lm_shezhi, _G.Color3B.WHITE);
			_G.SuperTools():batchSetColor(member_guanli, _G.Color3B.WHITE);
			_G.SuperTools():batchSetColor(lm_disband, _G.Color3B.WHITE);
		end	
		
		local redpoint = _arg1;
		if redpoint == 1 then --有审核信息
			apply_Btn_redpoint:setVisible(true);
		else
			apply_Btn_redpoint:setVisible(false);
		end
	elseif _ue == _G.UE_HIDE then
		this:hide();
	elseif _ue == _G.UE_RECEIVE_BROADCAST then
		
	elseif _ue == _G.UE_REAPOINT_UPDATE then 
		local pos = _arg0;
		local visble = (_arg1 == 1 and true) or false; --_arg1等于1返回true,否则返回false
		
		if pos == 1 then --审核红点
			apply_Btn_redpoint:setVisible(visble);
		end
	end

end

function onLoadJson(_result, _jsonString)

end

function onClick(_sender)
	local name = _sender:getName();
	if name == "lm_guanli_close" then 
  		this:hide();
	elseif name == "lm_shezhi" then
		local msg = "tong:openTongSettingUI";
		_G.sendC2SCmd(msg);
	elseif name == "member_guanli" then
		local msg = "tong:openManageMemberUI";
		_G.sendC2SCmd(msg);
	elseif name == "apply_Btn" then
		local msg = "tong:openMemberAuditUI";
		_G.sendC2SCmd(msg);
	elseif name == "change_gonggao" then
		local msg = "tong:openModifyPurposeUI";
		_G.sendC2SCmd(msg);
	elseif name == "lm_disband" then	
		local msg = "tong:reqDissolveTong";
		_G.sendC2SCmd(msg);
	end	
end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	--_sender 对应list , _touchSender 对应点中的控件 

end