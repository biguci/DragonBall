
local uid = nil;
local power = nil;
local msg = "";
function init()
	local rootNode = this:getLayout(); 
	caidan_panel = _G.CTypeCast:findLayout(rootNode, "caidan_panel");
	tishengzhiwei = _G.CTypeCast:findButton(rootNode, "tishengzhiwei");
	jiangdizhiwei = _G.CTypeCast:findButton(rootNode, "jiangdizhiwei");
	tichu = _G.CTypeCast:findButton(rootNode, "tichu");
	chuanwei = _G.CTypeCast:findButton(rootNode, "chuanwei");
	tishengzhiwei_txt = _G.CTypeCast:findText(rootNode, "tishengzhiwei_txt");
	jiangdizhiwei_txt = _G.CTypeCast:findText(rootNode, "jiangdizhiwei_txt");
	tichu_txt = _G.CTypeCast:findText(rootNode, "tichu_txt");
	chuanwei_txt = _G.CTypeCast:findText(rootNode, "chuanwei_txt");

	tishengzhiwei_txt:setString(_G.TextManager():getText("tishengzhiwei_txt"))
	jiangdizhiwei_txt:setString(_G.TextManager():getText("jiangdizhiwei_txt"))
	tichu_txt:setString(_G.TextManager():getText("tichu_txt"))
	chuanwei_txt:setString(_G.TextManager():getText("chuanwei_txt"))			
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)

	if _ue == _G.UE_SHOW then
		this:show();
		uid = _arg0;
		power = _arg1;
	elseif _ue == _G.UE_HIDE then
		this:hide();
	elseif _ue == _G.UE_RECEIVE_BROADCAST then
		
	end

end

function onLoadJson(_result, _jsonString)

end

function onClick(_sender)
	local name = _sender:getName();
	if name == "caidan_panel" then 
		this:hide();
	elseif name == "tishengzhiwei" then
		-- if power == "10" then 
		-- 	local content = _G.TextManager():getText("leader"); 
		-- 	_G.UIManager():FireEvent3s(_G.UE_SHOW, content, "", "", "tanchukuang");
		-- 	return;
		-- end
		msg = "tong:appointTongMember:"..uid..":1";
		_G.sendC2SCmd(msg);
	elseif name == "jiangdizhiwei" then 
		if power == "0" then 
			local content = _G.TextManager():getText("member"); 
			_G.UIManager():FireEvent3s(_G.UE_SHOW, content, "", "", "tanchukuang");
			return;
		end
		msg = "tong:appointTongMember:"..uid..":-1";
		_G.sendC2SCmd(msg);
	elseif name == "tichu" then 
		msg = "tong:expelTongMember:"..uid;
		_G.sendC2SCmd(msg);
	elseif name == "chuanwei" then 	
		msg = "tong:passOnHost:"..uid;
		_G.sendC2SCmd(msg);
	end	
end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	--_sender 对应list , _touchSender 对应点中的控件 

end