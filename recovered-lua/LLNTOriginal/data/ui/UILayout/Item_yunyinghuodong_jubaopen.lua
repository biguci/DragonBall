local RMB = 0;
local leftCount = 0;
local m_RMB = 0;
local jbp_Timer = "jbp_key"

local rootNode
local zsfz_touru
local jbp_vip_txt
local touru_all_txt
local huode_all_txt
local jbp_times_txt
local jbp_Effect
local jubaopeng_diamond
local jbp_lefttime

function init()
	rootNode = this:getLayout();
	zsfz_touru = _G.CTypeCast:findText(rootNode, "zsfz_touru");
	jbp_vip_txt = _G.CTypeCast:findText(rootNode, "jbp_vip_txt");
	touru_all_txt = _G.CTypeCast:findText(rootNode, "touru_all_txt");
	huode_all_txt = _G.CTypeCast:findText(rootNode, "huode_all_txt");
	jbp_times_txt = _G.CTypeCast:findText(rootNode, "jbp_times_txt");
	jbp_Effect = _G.CTypeCast:findLayout(rootNode, "jbp_Effect");
	jubaopeng_diamond = _G.CTypeCast:findText(rootNode, "jubaopeng_diamond");
	jbp_lefttime = _G.CTypeCast:findText(rootNode, "jbp_lefttime");
	zsfz_peilian_btn =  _G.CTypeCast:findButton(rootNode, "zsfz_peilian_btn");

	jbp_leftcount_txt = _G.CTypeCast:findText(rootNode, "jbp_leftcount_txt");
	jbp_input_txt = _G.CTypeCast:findText(rootNode, "jbp_input_txt"); 
	jbp_get_txt = _G.CTypeCast:findText(rootNode, "jbp_get_txt");
	jbp_lefttime_txt = _G.CTypeCast:findText(rootNode, "jbp_lefttime_txt");

	jbp_leftcount_txt:setString(_G.TextManager():getText("jbp_leftcount"))
	jbp_input_txt:setString(_G.TextManager():getText("jbp_input"))
	jbp_get_txt:setString(_G.TextManager():getText("jbp_get"))
	jbp_lefttime_txt:setString(_G.TextManager():getText("activity_lefttime"))

end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)

	if _ue == _G.UE_SHOW then
		this:show();
		zsfz_peilian_btn:setEnabled(true);
	elseif _ue == _G.UE_HIDE then
		_G.SuperTools():removeAllCountDown(this:getName());
		this:close();
	elseif _ue == _G.UE_RECEIVE_BROADCAST then
		
	elseif _ue == _G.UE_UPDATE then
		--	jbp_lefttime:setString("活动结束")
	end

end

function onLoadJson(_result, _jsonString)
	_G.print(_jsonString);
	this:show();
	local diamond = _G.UserManager():getRmb();
	jubaopeng_diamond:setString(diamond)
	zsfz_peilian_btn:setEnabled(true);
	local mVipLv = _G.UserManager():getVipLv()
	local content = _G.cjson.decode(_jsonString);
	local rmb = content["rmb"];
	local t = content["t"]
	leftCount = content["leftCount"]
	local used = content["used"]
	local earn = content["earn"]
	local lefttime = content["countDown"]
	_G.SuperTools():removeAllCountDown(this:getName());
	_G.SuperTools():createCountDown(lefttime, jbp_Timer, _G.UE_UPDATE, this:getName(), jbp_lefttime);--倒计时
	RMB = rmb;
	if rmb == 0 then
		zsfz_touru:setString(_G.TextManager():getText("metallurgyed"));
		zsfz_peilian_btn:setColor(_G.Color3B.GRAY);
		_G.SuperTools():setNodeGray(zsfz_peilian_btn,true);
	else
		zsfz_peilian_btn:setColor(_G.Color3B.WHITE);
		_G.SuperTools():setNodeGray(zsfz_peilian_btn,false);
		zsfz_touru:setString(" "..rmb);
	end
	jbp_times_txt:setString(leftCount)
	touru_all_txt:setString(used)
	huode_all_txt:setString(earn)
	jbp_vip_txt:setString("VIP"..mVipLv)
	if t == 0 then
   	    return;
	elseif t == 1 then	
		--zsfz_peilian_btn:setEnabled(false);
		--_G.SuperTools():playUiEffectNode(40037,jbp_Effect)
	end	
	
end

function onClick(_sender)
	local name = _sender:getName();
	if name == "zsfz_peilian_btn" then
		m_RMB = _G.UserManager():getRmb();
		if leftCount <= 0 then 
			_G.UIManager():FireEvent3s(_G.UE_SHOW,_G.TextManager():getText("vipLv"),"","pay:openUi","tanchukuang");
			return;
		end	
		if m_RMB < RMB then 
			_G.UIManager():FireEvent3s(_G.UE_SHOW,_G.TextManager():getText("noRmb"),"","pay:openUi","tanchukuang");
			return;
		end	
		zsfz_peilian_btn:setEnabled(false)
		local effnode = _G.SuperTools():playUiEffectNode(40037,jbp_Effect,"Item_yunyinghuodong_jubaopen","effectFinishCallBack")
		
	elseif name == "jubaopeng_rule" then
		_G.UIManager():FireEvent1s(_G.UE_SHOW,"jubaopeng","tanchu_zuiqiangwangzhe_guizeshuoming");
	elseif name == "jbp_addDiamond" then 
		_G.UIManager():FireEvent(_G.UE_SHOW, "chongzhi");
	end	

end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	--_sender 对应list , _touchSender 对应点中的控件 

end

function effectFinishCallBack(...)
	zsfz_peilian_btn:setEnabled(true)
	_G.sendC2SCmd("activity:navigationUi");
	_G.sendC2SCmd("treasure:rmb")
end	