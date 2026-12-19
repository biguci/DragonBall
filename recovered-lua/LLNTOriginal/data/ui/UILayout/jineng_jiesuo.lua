

local rootNode
function init()
	rootNode = this:getLayout();
	jiesuo_tips = _G.CTypeCast:findText(rootNode, "jiesuo_tips");
	jinengIcon = _G.CTypeCast:findImageView(rootNode, "jinengIcon"); 
	jiesuo_tips:setString(_G.TextManager():getText("skill_unlock"));
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)

	if _ue == _G.UE_SHOW then
		this:show();
		initData(_arg0);
	elseif _ue == _G.UE_HIDE then
		this:hide();
	elseif _ue == _G.UE_RECEIVE_BROADCAST then
		
	end

end

function onLoadJson(_result, _jsonString)

end

function onClick(_sender)
	local name = _sender:getName();
	if name == "jiesuo_layout" then
		this:hide();
	end
	
end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	--_sender 对应list , _touchSender 对应点中的控件 

end

function initData(_id)
	local skill = _G.SkillTable():getItemById(_id);
	_G.print("==========skill.icon:"..skill.icon);
--	jinengBg
	jinengIcon:loadTexture(""..skill.icon);
	
end