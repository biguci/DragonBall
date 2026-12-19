
function init()
     
	 rootNode = this:getLayout();
	 
	 currentHero = _G.CTypeCast:findLayout(rootNode, "currentHero");
	 bjmz_name_txt = _G.CTypeCast:findText(rootNode, "bjmz_name_txt")
	 heroName = _G.CTypeCast:findText(rootNode, "heroName")
	 heroStar = _G.CTypeCast:findText(rootNode, "heroStar")
	 
end

function onLuaEvent(_ue, _arg0, _arg1)
     if(_ue == _G.UE_SHOW) then
	    _G.print("huanqu_id :".._arg0)
	    setHeroInfo(_arg0)
	    this:show();
	 elseif (_ue == _G.UE_UPDATE_DATA) then
	     _G.print("syr_update_data:".._arg0)
	 end

end

function onLoadJson(_result, _jsonString)
	if(_jsonString == nil) then
		return;
	end
	_G.print("huodong_saiyaren == ".._jsonString);
	local content = _G.cjson.decode(_jsonString);
	local open = _G.tonumber(content["open"])
	local hero = _G.tonumber(content["hero"])
	local star = content["star"]
	if open == 1 then
	    setHeroInfo(hero)
		this:show()
	end
	
end

function onClick(_sender)
	local name = _sender:getName();
	if name == "syr_ok_Btn" then
	    _G.sendC2SCmd("activity:rechangeDraw:takeBigAward:1") 
	elseif name == "syr_cancle_Btn" then
	
	end
    this:close()
end

function setHeroInfo(_heroId)
     local heroData = _G.HeroTable():getItemById(_heroId); 
	 local animationId = heroData.animationId;
	 local name = heroData.name
	 local nn = "Sao : "
	 local star = nn..heroData.defaultStar
     _G.SuperTools():displaySpine(currentHero, ""..animationId, "idle", 1.0);
     heroName:setString(name)
     heroStar:setText(star)	 
	 
	 heroStar:setVisible(false)
	 heroName:setVisible(false)
	 
	 bjmz_name_txt:setString( _G.TextManager():getText2("yyhd_saiyarenchuanshuo_tips6", name))
	
end

function exit()

end
