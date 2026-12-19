
local bufftext = {};

function init()
	local rootNode = this:getLayout();

	for i = 1, 8 do
		bufftext[i] = _G.CTypeCast:findText(rootNode, "buff_text"..i);
	end
	buff_current_star_txt = _G.CTypeCast:findText(rootNode, "buff_current_star_txt");
	star_cost = _G.CTypeCast:findText(rootNode, "star_cost");
	buff_panel_close = _G.CTypeCast:findButton(rootNode, "buff_panel_close");
	addbuff1_Btn = _G.CTypeCast:findButton(rootNode, "addbuff1_Btn");
	addbuff2_Btn = _G.CTypeCast:findButton(rootNode, "addbuff2_Btn");
	addbuff3_Btn = _G.CTypeCast:findButton(rootNode, "addbuff3_Btn");
	addbuff4_Btn = _G.CTypeCast:findButton(rootNode, "addbuff4_Btn");
	addbuff5_Btn = _G.CTypeCast:findButton(rootNode, "addbuff5_Btn");
	addbuff6_Btn = _G.CTypeCast:findButton(rootNode, "addbuff6_Btn");
	addbuff7_Btn = _G.CTypeCast:findButton(rootNode, "addbuff7_Btn");
	addbuff8_Btn = _G.CTypeCast:findButton(rootNode, "addbuff8_Btn");

	buff_txt1 = _G.CTypeCast:findText(rootNode, "buff_txt1");
	buff_txt2 = _G.CTypeCast:findText(rootNode, "buff_txt2");
	buff_txt3 = _G.CTypeCast:findText(rootNode, "buff_txt3");
	buff_txt4 = _G.CTypeCast:findText(rootNode, "buff_txt4");
	buff_txt5 = _G.CTypeCast:findText(rootNode, "buff_txt5");
	buff_txt6 = _G.CTypeCast:findText(rootNode, "buff_txt6");
	buff_txt7 = _G.CTypeCast:findText(rootNode, "buff_txt7");
	buff_txt8 = _G.CTypeCast:findText(rootNode, "buff_txt8");

	buff_txt1:setString(_G.TextManager():getText("gongji"));
	buff_txt2:setString(_G.TextManager():getText("shengming"));
	buff_txt3:setString(_G.TextManager():getText("baoji"));
	buff_txt4:setString(_G.TextManager():getText("renxing"));
	buff_txt5:setString(_G.TextManager():getText("mingzhong"));
	buff_txt6:setString(_G.TextManager():getText("shanbi"));
	buff_txt7:setString(_G.TextManager():getText("xixue"));
	buff_txt8:setString(_G.TextManager():getText("fantan"));

	cur_star_txt =  _G.CTypeCast:findText(rootNode, "cur_star_txt");

	cur_star_txt:setString(_G.TextManager():getText("cur_star"));

end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)

	if _ue == _G.UE_SHOW then
		this:show();
		_G.sendC2SCmd("karimTower:openBuff")
	elseif _ue == _G.UE_HIDE then
		this:hide();
	elseif _ue == _G.UE_RECEIVE_BROADCAST then
		
	end

end

function onLoadJson(_result, _jsonString)
	_G.print(_jsonString)
	local content =_G.cjson.decode(_jsonString);
	local curStar = content["curStar"];
	local cost = content["cost"]
	local buffList = {};
	buffList = content["buffList"]
	for k,v in _G.pairs(buffList) do
		local buffId = v["id"]
		local time = _G.tonumber(v["times"])
		local buffs = nil; 
		local buff_st = _G.BufferTable():getItemById(buffId);
		local attributeStr = buff_st.attributeStr;
		local attributeTab = _G.split(attributeStr, ",")

		if (buffId == 1100001) or (buffId == 1100002) then
			--local index = _G.string.find(attributeTab[2],"%%");
			--local str = _G.string.sub(attributeTab[2], 1, index - 1);
			--_G.print("-----str = "..str);
			local attributeTab1 = _G.tonumber(_G.SuperTools():splitString(attributeTab[2], "%",0));
			buffs = attributeTab1*time;
		else
			buffs = (_G.tonumber(attributeTab[2]))*time;
		end	
		if (buffId == 1100001) or (buffId == 1100002) or (buffId == 1100007) or (buffId == 1100008)then
			if time == 0 then
				bufftext[k]:setString("+0");
			else
				bufftext[k]:setString("+"..buffs.."%");
			end
		else
			if time == 0 then
				bufftext[k]:setString("+"..0);
			else
				bufftext[k]:setString("+"..buffs);
			end	
		end	

	end	


	buff_current_star_txt:setString(curStar);
	star_cost:setString(_G.TextManager():getText2("star_cost",cost));
end

function onClick(_sender)
	local name = _sender:getName();
	if name == "buff_panel_close" then
		this:hide();
		_G.sendC2SCmd("karimTower:openMain");
	elseif name == "addbuff1_Btn" then
		_G.sendC2SCmd("karimTower:exchangeBuff:1100001:1")
	elseif name == "addbuff2_Btn" then
		_G.sendC2SCmd("karimTower:exchangeBuff:1100002:1")
	elseif name == "addbuff3_Btn" then
		_G.sendC2SCmd("karimTower:exchangeBuff:1100003:1")
	elseif name == "addbuff4_Btn" then
		_G.sendC2SCmd("karimTower:exchangeBuff:1100004:1")
	elseif name == "addbuff5_Btn" then
		_G.sendC2SCmd("karimTower:exchangeBuff:1100005:1")
	elseif name == "addbuff6_Btn" then
		_G.sendC2SCmd("karimTower:exchangeBuff:1100006:1")
	elseif name == "addbuff7_Btn" then
		_G.sendC2SCmd("karimTower:exchangeBuff:1100007:1")
	elseif name == "addbuff8_Btn" then
		_G.sendC2SCmd("karimTower:exchangeBuff:1100008:1")							

	end	
end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	--_sender 对应list , _touchSender 对应点中的控件 

end