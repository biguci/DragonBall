
local isMoney = false;
local isRmb = false;
local maxmoney = 0;
local maxrmb = 0;
local d_money = 0;
local d_rmb = 0;
local left_nums_rich_txt = nil;
function init()
	local rootNode = this:getLayout();

	rmb_nums = _G.CTypeCast:findText(rootNode, "rmb_nums"); 
	money_nums = _G.CTypeCast:findText(rootNode, "money_nums");  
	ok_Btn = _G.CTypeCast:findButton(rootNode, "ok_Btn");
	donate_nums = _G.CTypeCast:findText(rootNode, "donate_nums");  
	add_Btn = _G.CTypeCast:findButton(rootNode, "add_Btn");
	minus_Btn = _G.CTypeCast:findButton(rootNode, "minus_Btn");
	max_Btn = _G.CTypeCast:findButton(rootNode, "max_Btn");
	left_nums_txt = _G.CTypeCast:findText(rootNode, "left_nums_txt"); 
	max_nums = _G.CTypeCast:findText(rootNode, "max_nums"); 
	select_money = _G.CTypeCast:findCheckBox(rootNode, "select_money"); 
	select_rmb = _G.CTypeCast:findCheckBox(rootNode, "select_rmb"); 
	unionrmb_nums = _G.CTypeCast:findText(rootNode, "unionrmb_nums"); 
	donate_close = _G.CTypeCast:findButton(rootNode, "donate_close");

	tong_donate_tips = _G.CTypeCast:findText(rootNode, "tong_donate_tips"); 
	tong_donate_txt1 = _G.CTypeCast:findText(rootNode, "tong_donate_txt1"); 
	tong_donate_txt2 = _G.CTypeCast:findText(rootNode, "tong_donate_txt2"); 
	tong_donate_txt3 = _G.CTypeCast:findText(rootNode, "tong_donate_txt3"); 
	tong_donate_txt4 = _G.CTypeCast:findText(rootNode, "tong_donate_txt4"); 
	tong_donate_txt5 = _G.CTypeCast:findText(rootNode, "tong_donate_txt5"); 
	tong_donate_txt6 = _G.CTypeCast:findText(rootNode, "tong_donate_txt6"); 

	tong_donate_tips:setString(_G.TextManager():getText("donate_tips"))
	tong_donate_txt1:setString(_G.TextManager():getText("donate_txt1"))
	tong_donate_txt2:setString(_G.TextManager():getText("donate_txt2"))
	tong_donate_txt3:setString(_G.TextManager():getText("donate_txt4"))
	tong_donate_txt4:setString(_G.TextManager():getText("donate_txt4"))
	tong_donate_txt5:setString(_G.TextManager():getText("donate_txt3"))
	tong_donate_txt6:setString(_G.TextManager():getText("donate_txt4"))

	isMoney = true;
	left_nums_rich_txt = _G.RichText:create(left_nums_txt);

end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)

	if _ue == _G.UE_SHOW then
		this:show();
	elseif _ue == _G.UE_HIDE then
		this:hide(); 
	elseif _ue == _G.UE_RECEIVE_BROADCAST then
		
	elseif _ue == _G.UE_UPDATE then
		update_rmb();
	end

end

function onLoadJson(_result, _jsonString)
	if (_jsonString == nil or _jsonString == "") then 
		return;
	end	
	_G.print(_jsonString);
	local content = _G.cjson.decode(_jsonString);
	maxmoney = content["money"];
	maxrmb = content["rmb"];
	if isMoney == true then 
		max_nums:setString(maxmoney);
	elseif isRmb == true then
		max_nums:setString(maxrmb);
	end	
	isMoney = true
	isRmb = false
	select_money:setSelectedState(true)
	select_rmb:setSelectedState(false)
	donate_nums:setString("0")
	d_money = 0
	d_rmb = 0
	left_nums_rich_txt:setString(_G.TextManager():getText2("maxmoney",maxmoney))
	update_rmb();
	this:show();
end

function onClick(_sender)
	local name = _sender:getName();
	if name == "donate_close" then
		this:hide();
	elseif name == "add_Btn" then
		if isMoney == true then
			if d_money < maxmoney then
				d_money = d_money + 10000;
				donate_nums:setString(d_money);
			end	
		elseif isRmb == true then 
			if d_rmb < maxrmb then
				d_rmb = d_rmb + 50;
				donate_nums:setString(d_rmb);
			end	
		end	
	elseif name == "minus_Btn" then	
		if isMoney == true then
			if d_money > 0 then
				d_money = d_money - 10000;
				donate_nums:setString(d_money);
			end	
		elseif isRmb == true then 
			if d_rmb > 0 then
				d_rmb = d_rmb - 50;
				donate_nums:setString(d_rmb);
			end	
		end	
	elseif name == "max_Btn" then 
		if isMoney == true then
			d_money = maxmoney;
			donate_nums:setString(d_money);	
		elseif isRmb == true then 
				d_rmb = maxrmb;
				donate_nums:setString(d_rmb);
		end	
	elseif name == "ok_Btn" then	
		if isMoney == true then 
			local m_money = _G.UserManager():getMoney();
			if d_money > m_money then 
				--_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("notEnoughMoney"), "", "", "tanchukuang");
				_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("notEnoughMoney"), "", "goldFinger:openUi", "tanchukuang");  --二次确认框
			else
				_G.sendC2SCmd("tong:donateMoney:"..d_money)
			end	
		elseif isRmb == true then 
			local m_rmb = _G.UserManager():getRmb();
			if d_rmb > m_rmb then 
				_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("notEnoughRmb"), "", "pay:openUi", "tanchukuang");
			else
				_G.sendC2SCmd("tong:donateRmb:"..d_rmb)
			end	
		end	

	end	

end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	--_sender 对应list , _touchSender 对应点中的控件 

end

function update_rmb()
	local m_money = _G.UserManager():getMoney();
	local m_rmb = _G.UserManager():getRmb();
	local m_unionrmb = _G.UserManager():getUnionRmb();
	money_nums:setString(m_money);
	rmb_nums:setString(m_rmb);
	unionrmb_nums:setString(m_unionrmb);

end	

function onTouch(_sender, _type)
	local name = _sender:getName();

	if _type == 0 then 	 --BEGAN
		_G.print("_type...".._type)
		--checkBox(name)
	elseif _type == 2 then 
		_G.print("_type...".._type)
		checkBox(name)
	elseif _type == 3 then 
		_G.print("_type...".._type)
		checkBox_Cancle(name)
	end


end

function checkBox( name )
	-- body
	if name == "select_money" then
			
		if isMoney == true then
			select_money:setSelectedState(true)
		    return;
		else
			isMoney = true;
		end
		money_select_update();		
	elseif name == "select_rmb" then  
		if isRmb == true then
			select_rmb:setSelectedState(true)
		 	return;
		else
		   isRmb = true;			
		end	
		rmb_select_update();
	end		
end	

function checkBox_Cancle(name)
	_G.print("i am cancel")
	if name == "select_money" then
		_G.print("i am auto")
		local moneysele = select_money:getSelectedState()
		_G.print(moneysele)
		if moneysele == true then
			select_money:setSelectedState(false)
		elseif	moneysele == false then 
			select_money:setSelectedState(true)
		end	
			
	elseif name == "select_rmb" then  
		local rmbsele = select_rmb:getSelectedState()
		if rmbsele == true then
			select_rmb:setSelectedState(false)
		elseif	rmbsele == false then 
			select_rmb:setSelectedState(true)
		end				
	end		
end

function money_select_update()
	if isMoney == true then
		select_money:setSelectedState(true)
		select_rmb:setSelectedState(false)
		d_money = 0;
		donate_nums:setString(d_money);
		left_nums_rich_txt:setString(_G.TextManager():getText2("maxmoney",maxmoney))
		isRmb = false
	else
		select_money:setSelectedState(true)	
	end
end

function rmb_select_update()
	if isRmb == true then
		select_rmb:setSelectedState(true)
		select_money:setSelectedState(false)
		d_rmb = 0;
		donate_nums:setString(d_rmb);
		left_nums_rich_txt:setString(_G.TextManager():getText2("maxrmb",maxrmb))
		isMoney = false
	else
		select_rmb:setSelectedState(true)		
	end
end
