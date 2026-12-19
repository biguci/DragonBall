
local curRebirthLv = nil;
local curStrengtrhenLv = nil;

function init()
	local thisLayout = this:getLayout();
	
	skillName = _G.CTypeCast:findText(thisLayout, "skillName");
	skillContent = _G.CTypeCast:findText(thisLayout, "skillContent");
	jiesuoContent = _G.CTypeCast:findText(thisLayout, "jiesuoContent");
	
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2,_arg3)

	if _ue == _G.UE_SHOW then
		this:show();
		initData(_arg0, _arg1, _arg2,_arg3);
	elseif _ue == _G.UE_HIDE then
		this:hide();
	elseif _ue == _G.UE_RECEIVE_BROADCAST then
		
	end

end

function onLoadJson(_result, _jsonString)

end

function onClick(_sender)
	local name = _sender:getName();
	if name == "btn_emptyPanel" then
		this:close();
	end
end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	--_sender 对应list , _touchSender 对应点中的控件 

end

function initData(heroId, _id, _rebirthLv, _flag)
	
	if _id == nil then
		_id = heroId;
		local skill = _G.SkillTable():getItemById(_id);
		skillName:setString(skill.name);
		skillContent:setString(skill.remark);
		jiesuoContent:setVisible(false);
		return;
	end
    if _flag == nil then
		local curHeroProp = _G.HeroManager():getHeroFromCallMap(heroId):getProperty();
		local curHeroBasicProp = curHeroProp:getHeroData();
		curRebirthLv = curHeroProp:getRebirthLv();
		curStrengtrhenLv = curHeroProp:getStrengthenLv();
	elseif _flag == "zhuanskill" then
		curRebirthLv = heroId;

	elseif _flag == "skill" then
		curStrengtrhenLv = heroId;
	end	
	_G.print("22222skill id is ..".._id);
	local skill = _G.SkillTable():getItemById(_id);
	skillName:setString(skill.name);
	skillContent:setString(skill.remark);
	jiesuoContent:setVisible(false);
	
	if (_rebirthLv ~= nil) and (_rebirthLv ~= "") then 
		_G.print("111111111111");
		if _G.tonumber(curRebirthLv) < _G.tonumber(_rebirthLv) then
			jiesuoContent:setVisible(true);
			jiesuoContent:setString(_G.TextManager():getText2("Tips_zhuansheng", _rebirthLv));
		end
	else
		_G.print("222222222222");
		if _G.tonumber(curStrengtrhenLv) < _G.tonumber(skill.learnColor) then
			jiesuoContent:setVisible(true);
			jiesuoContent:setString(_G.TextManager():getText2("Tips_shengjie", skill.learnColor));
		end
	end
end