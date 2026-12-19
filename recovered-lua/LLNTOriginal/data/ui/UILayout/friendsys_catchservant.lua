local workPlace = {}
local txtretaintimes

function init()
	local rootNode = this:getLayout();
	
	for i=1,3 do
		workPlace[i] = {}
		workPlace[i].txtpos = _G.CTypeCast:findText(rootNode, "txtpos"..i);
		workPlace[i].pic = _G.CTypeCast:findImageView(rootNode, "pic"..i);
		workPlace[i].workingbg = _G.CTypeCast:findImageView(rootNode, "workingbg"..i);
		workPlace[i].completeLayout = _G.CTypeCast:findImageView(rootNode, "completeLayout"..i);
		workPlace[i].txtnexttime = _G.CTypeCast:findText(rootNode, "txtnexttime"..i);
		workPlace[i].txtname = _G.CTypeCast:findText(rootNode, "txtname"..i);
		workPlace[i].txttime = _G.CTypeCast:findText(rootNode, "txttime"..i);
		workPlace[i].txtgemnum = _G.CTypeCast:findText(rootNode, "txtgemnum"..i);

		local txtspeed = _G.CTypeCast:findText(rootNode, "txtspeed"..i);
		local txtcomplete = _G.CTypeCast:findText(rootNode, "txtcomplete"..i);
		local dsctime = _G.CTypeCast:findText(rootNode, "dsctime"..i);
		local dsctnextime = _G.CTypeCast:findText(rootNode, "dsctnextime"..i);

		txtspeed:setString(_G.TextManager():getText("friends_tips1"));
		txtcomplete:setString(_G.TextManager():getText("friends_tips2"));
		dsctime:setString(_G.TextManager():getText("friends_tips3"));
		dsctnextime:setString(_G.TextManager():getText("friends_tips4"));
	end

	txtretaintimes = _G.CTypeCast:findText(rootNode, "txtretaintimes");
	
	local retaintimesdsc = _G.CTypeCast:findText(rootNode, "retaintimesdsc");
	local txtfresh = _G.CTypeCast:findText(rootNode, "txtfresh");

	retaintimesdsc:setString(_G.TextManager():getText("shengyudagongcishu"));
	txtfresh:setString(_G.TextManager():getText("zhujiemian_shangdiantxtFresh"));

	------text
	_G.SuperTools():createCountDown(3000, "lefttime", _G.UE_UPDATE, this:getName(), workPlace[1].txttime);
	_G.SuperTools():createCountDown(10000, "lefttime", _G.UE_UPDATE, this:getName(), workPlace[1].txtnexttime);
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)
	if _ue == _G.UE_SHOW then
		this:show();
	elseif _ue == _G.UE_HIDE then
		this:hide();
	end
end

function onLoadJson(_result, _jsonString)
	if(_jsonString == nil) then
		return;
	end
	local content =_G.cjson.decode(_jsonString);
	initData(content);		
end

function initData(data)
	
end

function onClick(_sender)
	local name = _sender:getName();
	if _G.SuperTools():hasTag(name, "btnBox") == true then 
		local index = _G.SuperTools():getNumByWidgetName(name, "_") ;
		
		return;
	end
	

	if name == "btn_refresh" then

	elseif name == "btn_catchservant_help" then
		
	elseif name == "btnspeed1" then

	elseif name == "btnspeed2" then

	elseif name == "btnspeed3" then	
		
	end
end
