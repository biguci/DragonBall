local joinWay = nil;
local jsonstr = nil;
local curlv = nil;
local startJoinLv = nil;
local endJoinLv = nil;
local icon = nil;
function init()
	local rootNode = this:getLayout();
	join_lv = _G.CTypeCast:findText(rootNode, "join_lv");
	join_lv_up = _G.CTypeCast:findButton(rootNode, "join_lv_up");
	join_lv_down = _G.CTypeCast:findButton(rootNode, "join_lv_down");
	lm_icon = _G.CTypeCast:findImageView(rootNode, "lm_icon");
	icon_change = _G.CTypeCast:findButton(rootNode, "icon_change");
	join_way = _G.CTypeCast:findText(rootNode, "join_way");
	join_way_up = _G.CTypeCast:findButton(rootNode, "join_way_up");
	join_way_down = _G.CTypeCast:findButton(rootNode, "join_way_down");
	change_ok = _G.CTypeCast:findButton(rootNode, "change_ok");

	tong_icon_txt = _G.CTypeCast:findText(rootNode, "tong_icon_txt");
	tong_condition = _G.CTypeCast:findText(rootNode, "tong_condition");
	tong_limitlv = _G.CTypeCast:findText(rootNode, "tong_limitlv");

	tong_icon_txt:setString(_G.TextManager():getText("tong_icon"))
	tong_condition:setString(_G.TextManager():getText("tong_condition"))
	tong_limitlv:setString(_G.TextManager():getText("tong_limitlv"))

end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)

	if _ue == _G.UE_SHOW then
		icon = _arg0;
		lm_icon:loadTexture(icon);

	elseif _ue == _G.UE_HIDE then
		this:hide();
	elseif _ue == _G.UE_RECEIVE_BROADCAST then
		
	end

end

function onLoadJson(_result, _jsonString)
	_G.print(_jsonString);
	if _jsonString == "" then 
		this:hide();
		return;
	end

	jsonstr = _jsonString;
	local content =_G.cjson.decode(_jsonString);
	icon = content["icon"];
	joinWay = content["joinWay"];
	local minJoinLv = content["minJoinLv"];
	startJoinLv = content["startJoinLv"];
	endJoinLv = content["endJoinLv"];
	curlv = minJoinLv;
	lm_icon:loadTexture(icon);
	join_lv:setString(minJoinLv.._G.TextManager():getText("lv"));
	join_way_update();
	this:show();
end

function join_way_update()
	if joinWay == 0 then 
		join_way:setString(_G.TextManager():getText("alljoin"))
	elseif joinWay == 1 then 
	 	join_way:setString(_G.TextManager():getText("examine"))
	elseif joinWay == 2 then 
		join_way:setString(_G.TextManager():getText("cannotjoin"))
	end	

end	

function join_lv_update()
	join_lv:setString(curlv.._G.TextManager():getText("lv"))
end	

function onClick(_sender)
	local name = _sender:getName();
	if name == "chang_panel" then
	--	this:hide();
		this:close();
	elseif name =="icon_change"	then
		_G.UIManager():FireEvent1s(_G.UE_SHOW, jsonstr, "tanchu_lianmeng_xiugaitubiao");
	elseif name == "join_way_down" then
		if joinWay == 0 then 
			return;
		else
			joinWay = joinWay-1;
		end
		join_way_update()
	elseif name == "join_way_up" then
		if joinWay == 2 then 
			return;
		else
			joinWay = joinWay+1;
		end
		join_way_update()
	elseif name == "join_lv_down" then
		if curlv <= startJoinLv then 
			return;
		else
			curlv = curlv-1;
		end	
		join_lv_update()
	elseif name == "join_lv_up" then
		if curlv >= endJoinLv then 
			return;
		else
			curlv = curlv+1;
		end	
		join_lv_update()
	elseif name == "change_ok" then	
		local msg = "tong:updateTongSetting:"..icon..":"..joinWay..":"..curlv;
		_G.sendC2SCmd(msg);
	end 
end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	--_sender 对应list , _touchSender 对应点中的控件 

end