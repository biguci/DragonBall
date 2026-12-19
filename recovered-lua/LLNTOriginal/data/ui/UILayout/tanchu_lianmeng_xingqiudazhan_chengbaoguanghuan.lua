
local curAddFactor = {};
local nextAddFactor = {};

function init()
	local rootNode = this:getLayout();
	curAddFactor[1] =_G.CTypeCast:findText(rootNode, "curHp_txt"); 
	curAddFactor[2] = _G.CTypeCast:findText(rootNode, "curAttack1_txt"); 
	curAddFactor[3] = _G.CTypeCast:findText(rootNode, "curAttack2_txt"); 
	nextAddFactor[1] =_G.CTypeCast:findText(rootNode, "nextHp_txt");  
	nextAddFactor[2] =_G.CTypeCast:findText(rootNode, "nextAttack1_txt");   
	nextAddFactor[3] =_G.CTypeCast:findText(rootNode, "nextAttack2_txt");  

	halo_back = _G.CTypeCast:findButton(rootNode, "halo_back");

	xqgh_tips_txt = _G.CTypeCast:findText(rootNode, "xqgh_tips_txt"); 
	xugh_hp_txt = _G.CTypeCast:findText(rootNode, "xugh_hp_txt"); 
	xqgh_attack_txt1 = _G.CTypeCast:findText(rootNode, "xqgh_attack_txt1"); 
	xqgh_attack_txt2 = _G.CTypeCast:findText(rootNode, "xqgh_attack_txt2"); 

	xqgh_tips_txt:setString(_G.TextManager():getText("xqgh_tips"))
	xugh_hp_txt:setString(_G.TextManager():getText("hp_increase"))
	xqgh_attack_txt1:setString(_G.TextManager():getText("xqgh_attack1"))
	xqgh_attack_txt2:setString(_G.TextManager():getText("xqgh_attack2"))
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)

	if _ue == _G.UE_SHOW then
		this:show();
	elseif _ue == _G.UE_HIDE then
		this:hide();
	elseif _ue == _G.UE_RECEIVE_BROADCAST then
		
	end

end

function onLoadJson(_result, _jsonString)
	if(_jsonString == nil or _jsonString == "") then
		return;
	end	
	_G.print(_jsonString)
	local content = _G.cjson.decode(_jsonString);
	local diff = content["diff"];
	local haloAddFactor = content["haloAddFactor"];
	for i=1,3 do 
		curAddFactor[i]:setString(diff.."%")
		nextAddFactor[i]:setString((diff+1).."%");
	end	

	this:show();

end

function onClick(_sender)
	local name = _sender:getName();
	if name == "halo_back" then
		--this:hide();
		this:close();
	end	
end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	--_sender 对应list , _touchSender 对应点中的控件 

end