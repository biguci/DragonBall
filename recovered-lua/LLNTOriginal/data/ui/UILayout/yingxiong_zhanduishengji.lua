local rootNode;
local level_panel = nil;
local last_level_value = nil;
local cur_level = nil;

local energy_panel = nil;
local last_energy_value = nil;
local cur_energy_value = nil;

local power_panel = nil;
local last_power_value = nil;
local cur_power_value = nil;

local heroLv_panel = nil;
local last_heroLv_value = nil;
local cur_heroLv_value = nil;

local nowLv = -1;
function init()
	rootNode = this:getLayout();

	level_panel = _G.CTypeCast:findWidget(rootNode, "level_panel");
	last_level_value = _G.CTypeCast:findText(level_panel, "last_level_value");
	cur_level_value = _G.CTypeCast:findText(level_panel, "cur_level_value");

	energy_panel = _G.CTypeCast:findWidget(rootNode, "energy_panel");
	last_energy_value = _G.CTypeCast:findText(energy_panel, "last_energy_value");
	cur_energy_value = _G.CTypeCast:findText(energy_panel, "cur_energy_value");

	power_panel = _G.CTypeCast:findWidget(rootNode, "power_panel");
	last_power_value = _G.CTypeCast:findText(power_panel, "last_power_value");
	cur_power_value = _G.CTypeCast:findText(power_panel, "cur_power_value");

	heroLv_panel = _G.CTypeCast:findWidget(rootNode, "heroLv_panel");
	last_heroLv_value = _G.CTypeCast:findText(heroLv_panel, "last_heroLv_value");
	cur_heroLv_value = _G.CTypeCast:findText(heroLv_panel, "cur_heroLv_value");

	level_text = _G.CTypeCast:findText(rootNode, "level_text");
	energy_text = _G.CTypeCast:findText(rootNode, "energy_text");
	power_text = _G.CTypeCast:findText(rootNode, "power_text");
	heroLv_text = _G.CTypeCast:findText(rootNode, "heroLv_text");
	onclick_tips = _G.CTypeCast:findText(rootNode, "onclick_tips");

	level_text:setString(_G.TextManager():getText("ziliao_lv"))
	energy_text:setString(_G.TextManager():getText("cur_energy"))
	power_text:setString(_G.TextManager():getText("cur_power"))
	heroLv_text:setString(_G.TextManager():getText("herolvlimit"))
	onclick_tips:setString(_G.TextManager():getText("onclick_tips"))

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
	local content = _G.cjson.decode(_jsonString);
	if content == nil then
		return;
	end

	_G.print("-----yingxiong_zhanduishengji-----".._jsonString);

	local preLv = _G.tonumber(content["preLv"]);
	nowLv = _G.tonumber(content["nowLv"]);
	last_level_value:setString(preLv);
	cur_level_value:setString(nowLv);

	local prePower = _G.tonumber(content["prePower"]);
	local nowPower = _G.tonumber(content["nowPower"]);
	last_power_value:setString(prePower);
	cur_power_value:setString(nowPower);

	local preMaxPower = _G.tonumber(content["preMaxPower"]);
	local nowMaxPower = _G.tonumber(content["nowMaxPower"]);
	

	local preHeroMaxLv = _G.tonumber(content["preHeroMaxLv"]);
	local nowHeroMaxLv = _G.tonumber(content["nowHeroMaxLv"]);
	last_heroLv_value:setString(preHeroMaxLv);
	cur_heroLv_value:setString(nowHeroMaxLv);
	
	local preEnergy = _G.tonumber(content["preEnergy"]);
	local nowEnergy = _G.tonumber(content["nowEnergy"]);
	last_energy_value:setString(preEnergy);
	cur_energy_value:setString(nowEnergy);

	this:show();
end

function onClick(_sender)
	local name = _sender:getName();
	
	this:hide();
	_G.UIManager():FireEvent1f(_G.UE_SHOW, nowLv, "jiesuan_gongneng_jiesuo");
end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	--_sender 对应list , _touchSender 对应点中的控件 

end