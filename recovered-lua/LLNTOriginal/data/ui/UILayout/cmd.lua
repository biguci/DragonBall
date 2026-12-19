local cmdPanel = nil;
local cmdContent = nil;

function init()
	local rootNode = this:getLayout();
	cmdPanel = _G.CTypeCast:findLayout(rootNode, "cmdPanel");
	cmdContent = _G.CTypeCast:findTextField(rootNode, "cmdContent");
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)

	if _ue == _G.UE_SHOW then
		-- GM console: TAT (truoc day ep `if true` nen 2 nut cmd/exit hien de len game).
		this:close();
	elseif _ue == _G.UE_HIDE then
		this:hide();
	elseif _ue == _G.UE_RECEIVE_BROADCAST then
		
	end

end

function onLoadJson(_result, _jsonString)

end

function onClick(_sender)
	local name = _sender:getName();
	_G:print("onClick: sender name:"..name);
	if name == "btn_switch" then
		switchPanel();
	elseif name == "btn_cmd" then
		sendCMD();
	elseif name == "btn_exit" then
		_G.GameStateManager():exitGame();
	elseif name == "btn_empty" then
		switchPanel();
	end
end

function switchPanel()
	local ret = cmdPanel:isVisible();
	ret = not ret;
	cmdPanel:setVisible(ret);
end

function sendCMD()
	local str = cmdContent:getString();
	_G.print("====cmd order:"..str);
	_G.CPacketManager:sendC2SCmd(str);
	
end

