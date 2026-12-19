

local haloLv = nil;
local maxHaloLv = nil;
local curexp = nil;
local lvupexp = nil;
local dayCount = nil;
function init()
	local rootNode = this:getLayout();
	guanhuan_close = _G.CTypeCast:findButton(rootNode, "guanhuan_close");
	guanhuan_lv = _G.CTypeCast:findTextBMFont(rootNode, "guanhuan_lv");
	guanhuan_exp_bar = _G.CTypeCast:findLoadingBar(rootNode, "guanhuan_exp_bar");
	guanhuan_exp_percent = _G.CTypeCast:findText(rootNode, "guanhuan_exp_percent");
	hp_up = _G.CTypeCast:findText(rootNode, "hp_up");
	hp_next = _G.CTypeCast:findText(rootNode, "hp_next");
	add_exp = _G.CTypeCast:findButton(rootNode, "add_exp");
	guanhuan_lv1 = _G.CTypeCast:findTextBMFont(rootNode, "guanhuan_lv1");
	attack_up = _G.CTypeCast:findText(rootNode, "attack_up");
	attack_next = _G.CTypeCast:findText(rootNode, "attack_next");

	halo_tips = _G.CTypeCast:findText(rootNode, "halo_tips"); 
	halo_hp = _G.CTypeCast:findText(rootNode, "halo_hp"); 
	halo_attack = _G.CTypeCast:findText(rootNode, "halo_attack"); 

	halo_tips:setString(_G.TextManager():getText("halo_tips"))
	halo_hp:setString(_G.TextManager():getText("hp_increase"))
	halo_attack:setString(_G.TextManager():getText("current_increase"))   
	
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
	_G.print(_jsonString);
	this:show();
	local content = _G.cjson.decode(_jsonString);

	haloLv = content["haloLv"];
	maxHaloLv = content["maxHaloLv"];
	curexp = content["curexp"];
	lvupexp = content["lvupexp"];
	local tongLv = content["tongLv"];
	--haloLv = 15;
	--curexp = lvupexp;
	
	local hpUp = content["hpUp"];
	local phyAttackUp = content["phyAttackUp"];
	local mpAttackUp = content["mpAttackUp"];
	local nextHpUp = content["nextHpUp"];
	local nextPhyAttackUp = content["nextPhyAttackUp"];
	local nextMpAttackUp = content["nextMpAttackUp"];
	dayCount = content["dayEquip"];

	guanhuan_lv:setString("LV"..haloLv)
	guanhuan_lv1:setString("LV"..haloLv);
	hp_up:setString(hpUp)
	hp_next:setString(nextHpUp)
	attack_up:setString(phyAttackUp)
	attack_next:setString(nextPhyAttackUp)
	guanhuan_exp_bar:setPercent(curexp*100/lvupexp);
	guanhuan_exp_percent:setString(curexp .."/"..lvupexp);
	--guanhuan_donateTimes:setString("("..dayCount.."/10)");
	_G.UIManager():FireEvent(_G.UE_HIDE, "tanchu_lianmeng_guanghuan_zengjiajingyan");
end

function onClick(_sender)
	local name = _sender:getName();
	if name == "guanhuan_close" then 
		this:hide();
	elseif name == "add_exp" then 
		if dayCount < 10 then 
			_G.UIManager():FireEvent4f(_G.UE_SHOW, haloLv,curexp,lvupexp,10-dayCount, "tanchu_lianmeng_guanghuan_zengjiajingyan");
		else 
			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("reachLimit"), "", "", "tanchukuang");
		end
	end	
end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	--_sender 对应list , _touchSender 对应点中的控件 

end