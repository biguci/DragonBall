local singleNumBtnAry = {};
local singleNumTextAry = {};
local doubleNumBtnAry = {};
local doubleNumTextAry = {};

local rootNode
local jingcai_singlePer
local jingcai_singleLoadingBar
local jingcai_doublePer
local jingcai_doubleLoadingBar
local jingcai_singleNum_hasCost
local jingcai_doubleNum_hasCost

function init()
	rootNode = this:getLayout()
	jingcai_singlePer = _G.CTypeCast:findText(rootNode, "jingcai_singlePer");
	jingcai_singleLoadingBar= _G.CTypeCast:findLoadingBar(rootNode, "jingcai_singleLoadingBar");
	jingcai_doublePer = _G.CTypeCast:findText(rootNode, "jingcai_doublePer");
	jingcai_doubleLoadingBar= _G.CTypeCast:findLoadingBar(rootNode, "jingcai_doubleLoadingBar");
	jingcai_singleNum_hasCost= _G.CTypeCast:findText(rootNode, "jingcai_singleNum_hasCost");
	jingcai_doubleNum_hasCost= _G.CTypeCast:findText(rootNode, "jingcai_doubleNum_hasCost");

	singleNumBtnAry[0] = _G.CTypeCast:findButton(rootNode, "jingcai_singleNumBtn_0");
	singleNumBtnAry[1] = _G.CTypeCast:findButton(rootNode, "jingcai_singleNumBtn_1");
	singleNumBtnAry[2] = _G.CTypeCast:findButton(rootNode, "jingcai_singleNumBtn_2");

	singleNumTextAry[0] = _G.CTypeCast:findText(rootNode, "jingcai_singleNumText_0");
	singleNumTextAry[1] = _G.CTypeCast:findText(rootNode, "jingcai_singleNumText_1");
	singleNumTextAry[2] = _G.CTypeCast:findText(rootNode, "jingcai_singleNumText_2");

	doubleNumBtnAry[0] = _G.CTypeCast:findButton(rootNode, "jingcai_doubleNumBtn_0");
	doubleNumBtnAry[1] = _G.CTypeCast:findButton(rootNode, "jingcai_doubleNumBtn_1");
	doubleNumBtnAry[2] = _G.CTypeCast:findButton(rootNode, "jingcai_doubleNumBtn_2");

	doubleNumTextAry[0] = _G.CTypeCast:findText(rootNode, "jingcai_doubleNumText_0");
	doubleNumTextAry[1] = _G.CTypeCast:findText(rootNode, "jingcai_doubleNumText_1");
	doubleNumTextAry[2] = _G.CTypeCast:findText(rootNode, "jingcai_doubleNumText_2");

	myselect_txt1 = _G.CTypeCast:findText(rootNode, "myselect_txt1");
	myselect_txt2 = _G.CTypeCast:findText(rootNode, "myselect_txt2");
	myselect_txt3 = _G.CTypeCast:findText(rootNode, "myselect_txt3");
	single_txt = _G.CTypeCast:findText(rootNode, "single_txt");
	double_txt = _G.CTypeCast:findText(rootNode, "double_txt");

	myselect_txt1:setString(_G.TextManager():getText("myselect_txt1"))
	myselect_txt2:setString(_G.TextManager():getText("myselect_txt2"))
	myselect_txt3:setString(_G.TextManager():getText("myselect_txt3"))
	single_txt:setString(_G.TextManager():getText("single_txt"))
	double_txt:setString(_G.TextManager():getText("double_txt"))
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)

	if _ue == _G.UE_SHOW then
		bagId = _arg0;
		initData();
		this:show();
	elseif _ue == _G.UE_HIDE then
		this:hide();
	elseif _ue == _G.UE_RECEIVE_BROADCAST then
		
	end

end

function onLoadJson(_result, _jsonString)
	if(_jsonString == nil) then
		_G.print("jsonString is null");
		return;
	end

	_G.print("---tanchu_zuiqiangzhanshi_jingcai---");
	_G.print("jsonString:" .. _jsonString);

	local content = _G.cjson.decode(_jsonString);

	local singleNum = _G.tonumber(content["single"]);  --猜单人数
	local doubleNum = _G.tonumber(content["double"]);  --猜双人数
	local totalNum  = _G.tonumber(content["total"]);   --参与竞猜总人数
	totalNum = singleNum + doubleNum;

	jingcai_singleLoadingBar:setPercent(singleNum / totalNum * 100);
	jingcai_doubleLoadingBar:setPercent(doubleNum / totalNum * 100);

	local singlePer = 0;
	local doublePer = 0;
	if(totalNum > 0) then
		singlePer = singleNum / totalNum * 100;
		singlePer = _G.math.floor(singlePer);
		doublePer = 100 - singlePer;
	end

	jingcai_singlePer:setString(singlePer .. "%");
	jingcai_doublePer:setString(doublePer .. "%");

	local singleGuess = content["singleGuess"];
	local singleHasCost = _G.tonumber(singleGuess["hasCost"]);
	singleHasCost = (singleHasCost / 10000) .. _G.TextManager():getText("ten_thousand");
	jingcai_singleNum_hasCost:setString(singleHasCost);

	local singelGuessList = singleGuess["guessList"];
	for k,v in _G.pairs(singelGuessList) do
		local index = v["index"];
		local cost = _G.tonumber(v["cost"]);
		cost = (cost / 10000) .. _G.TextManager():getText("ten_thousand");
		local hasGuess = _G.tonumber(v["hasGuess"]);

		singleNumTextAry[index]:setString(cost);
		if(hasGuess == 1) then
			singleNumBtnAry[index]:setEnabled(false);
			_G.SuperTools():batchSetColor(singleNumBtnAry[index], _G.Color3B.GRAY);
		else
			singleNumBtnAry[index]:setEnabled(true);
			_G.SuperTools():batchSetColor(singleNumBtnAry[index], _G.Color3B.WHITE);
		end
	end

	local doubleGuess = content["doubleGuess"];
	local doubleHasCost = _G.tonumber(doubleGuess["hasCost"]);
	doubleHasCost = (doubleHasCost / 10000) .. _G.TextManager():getText("ten_thousand");
	jingcai_doubleNum_hasCost:setString(doubleHasCost);

	local doubleGuessList = doubleGuess["guessList"];
	for k,v in _G.pairs(doubleGuessList) do
		local index = v["index"];
		local cost = _G.tonumber(v["cost"]);
		cost = (cost / 10000) .. _G.TextManager():getText("ten_thousand");
		local hasGuess = _G.tonumber(v["hasGuess"]);

		doubleNumTextAry[index]:setString(cost);
		if(hasGuess == 1) then
			doubleNumBtnAry[index]:setEnabled(false);
			_G.SuperTools():batchSetColor(doubleNumBtnAry[index], _G.Color3B.GRAY);
		else
			doubleNumBtnAry[index]:setEnabled(true);
			_G.SuperTools():batchSetColor(doubleNumBtnAry[index], _G.Color3B.WHITE);
		end
	end

	this:show();
end

function onClick(_sender)
	local name = _sender:getName();
	_G.print("widget name:" .. name);
	
	for i=0,2 do
		if(_sender == singleNumBtnAry[i]) then
			_G.print("singleNumBtn:" .. i);
			_G.sendC2SCmd("skyArena:guess:1:" .. i);
			return;
		end
	end

	for i=0,2 do
		if(_sender == doubleNumBtnAry[i]) then
			_G.print("doubleNumBtn:" .. i);
			_G.sendC2SCmd("skyArena:guess:2:" .. i);
			return;
		end
	end

	if(name == "jingcai_closeBtn") then 
		this:close();
	end
end

function exit()

end