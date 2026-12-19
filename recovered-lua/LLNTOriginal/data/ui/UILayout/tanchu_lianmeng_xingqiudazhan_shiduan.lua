
local extimeTab = {};
local timeTab = {};
local tChoose2TimeStr = {};
local tTimeStr2Choose = {};
local selectTab = {};
local addcount = 0;
local buyCount;
local cost;
local totalBuyCount;
local hours_txt_tab = {};
function init()
	local rootNode = this:getLayout();
	for i=1,9 do
		extimeTab[i] = _G.CTypeCast:findButton(rootNode, "ex_"..i);

		timeTab[i] = _G.CTypeCast:findButton(rootNode, "time_"..i);
	end	

	for i = 1, 12 do
		tChoose2TimeStr[i] = (10 + i - 1) .. "-" .. (10 + i)
		tTimeStr2Choose[tChoose2TimeStr[i]] = i
	end

	addTime_back = _G.CTypeCast:findButton(rootNode, "addTime_back");
	cost_rmb = _G.CTypeCast:findText(rootNode, "cost_rmb");
	add_hours = _G.CTypeCast:findText(rootNode, "add_hours");
	addTime_ok_Btn = _G.CTypeCast:findButton(rootNode, "addTime_ok_Btn");
	szsd_txt1 = _G.CTypeCast:findText(rootNode, "szsd_txt1");
	szsd_txt2 = _G.CTypeCast:findText(rootNode, "szsd_txt2");
	szsd_txt3 = _G.CTypeCast:findText(rootNode, "szsd_txt3");
	szsd_txt4 = _G.CTypeCast:findText(rootNode, "szsd_txt4");

	szsd_txt1:setString(_G.TextManager():getText("zjsd_tips1"))
	szsd_txt2:setString(_G.TextManager():getText("zjsd_tips2"))
	szsd_txt3:setString(_G.TextManager():getText("zjsd_tips3"))
	szsd_txt4:setString(_G.TextManager():getText("zjsd_tips4"))

	for i=1,18 do 
		hours_txt_tab[i] = _G.CTypeCast:findText(rootNode, "hours_txt"..i);
		hours_txt_tab[i]:setString(_G.TextManager():getText("zjsd_hours"))
	end	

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
	if (_jsonString == nil or _jsonString =="") then
		return;
	end	
	_G.print(_jsonString);
	addcount = 0;
	local content = _G.cjson.decode(_jsonString);
	buyCount = content["buyCount"];
	totalBuyCount = content["totalBuyCount"];
	cost = content["cost"];
	local extraAttUpTimes = content["extraAttUpTimes"];
	for i=1,9 do

		timeTab[i]:setEnabled(true)
	end	
	for k,v in _G.pairs(tChoose2TimeStr) do
		for i,j in _G.pairs(extraAttUpTimes) do
			if v == j then
				timeTab[k]:setEnabled(false);
			end	
		end	
	end	
	for i=1,9 do
		extimeTab[i]:setVisible(false);
	end	
	selectTab = {};
	this:show();
end

function onClick(_sender)
	local name = _sender:getName();
	if name == "addTime_ok_Btn" then
		if totalBuyCount == buyCount then
			this:hide();
		else
			if #selectTab == 0 then
				_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("noselect"), "", "", "tanchukuang");
			else	
				local msg = ""
				for k,v in _G.pairs(selectTab) do
					msg = msg..tChoose2TimeStr[v].."#"
				end
				_G.print("msg"..msg)
				_G.sendC2SCmd("castle:buyAttUpTime:"..msg)
				
			end		
		end	
	elseif name == "addTime_back" then
		--this:hide();
		this:close();
	elseif	_G.SuperTools():hasTag(name, "time") == true then  
		if addcount >= (totalBuyCount-buyCount) then
			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("nomore"), "", "", "tanchukuang");
			return;
		else 
			local index = _G.SuperTools():getNumByWidgetName(name, "_");
			_G.print("index2==================="..index)
			_G.table.insert(selectTab,index);
			extimeTab[index]:setVisible(true);
			addcount = addcount+1;
			Buy_times_Update()
		end	
	elseif	_G.SuperTools():hasTag(name, "ex") == true then  
		local index = _G.SuperTools():getNumByWidgetName(name, "_");
		_G.print("index1==================="..index)
		for k,v in _G.pairs(selectTab) do
			if selectTab[k] == index then
				_G.table.remove(selectTab,k);
			end	
		end	
		extimeTab[index]:setVisible(false);	
		addcount = addcount-1;
		Buy_times_Update()
	end	
end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	--_sender 对应list , _touchSender 对应点中的控件 

end

function Buy_times_Update()
	if addcount == 0 then 
		cost_rmb:setString(cost*1);
		add_hours:setString("1".._G.TextManager():getText("xqdz_shiduan"));
	else
		cost_rmb:setString(cost*addcount);
		add_hours:setString(addcount.._G.TextManager():getText("xqdz_shiduan"));
	end		
end	