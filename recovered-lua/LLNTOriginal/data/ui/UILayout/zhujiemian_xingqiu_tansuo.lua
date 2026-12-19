
local my_rmb = nil;
local onecost = nil;
local tencost = nil;
local free = nil;
function init()
	local rootNode = this:getLayout();
	xuts_back_btn = _G.CTypeCast:findButton(rootNode, "xuts_back_btn");
	rebirthstone_nums = _G.CTypeCast:findText(rootNode,"rebirthstone_nums");
	score_shop = _G.CTypeCast:findImageView(rootNode,"score_shop");
	tansuo1_btn = _G.CTypeCast:findButton(rootNode, "tansuo1_btn");
	tansuo10_btn = _G.CTypeCast:findButton(rootNode, "tansuo10_btn");
	rmb1_txt = _G.CTypeCast:findText(rootNode,"rmb1_txt");
	rmb10_txt = _G.CTypeCast:findText(rootNode,"rmb10_txt");
	xingqiu_tansuo_bg = _G.CTypeCast:findImageView(rootNode,"xingqiu_tansuo_bg");
	

	xingqiu_tansuo_tips = _G.CTypeCast:findText(rootNode,"xingqiu_tansuo_tips");
	xingqiu_tansuo_tips:setString(_G.TextManager():getText("xingqiu_tansuo_tips"))
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)

	if _ue == _G.UE_SHOW then
		_G.sendC2SCmd("drawCard:openXqtsUI");
		
	elseif _ue == _G.UE_HIDE then
		this:hide();
	elseif _ue == _G.UE_RECEIVE_BROADCAST then
		
	end

end

function onLoadJson(_result, _jsonString)
	if _jsonString == nil or _jsonString == "" then
		return;
	end	
	_G.print(_jsonString);
	local content = _G.cjson.decode(_jsonString);
	local mtype = content["type"];
	free = content["free"];
	local itemCount = content["itemCount"];
	onecost = content["one"];
	tencost = content["ten"];
	my_rmb = _G.UserManager():getRmb();
	rebirthstone_nums:setString(itemCount)
	if free >0 then
		rmb1_txt:setString(_G.TextManager():getText2("freetimes",free))
	else
		rmb1_txt:setString(onecost);
	end	
	rmb10_txt:setString(tencost);
	_G.SuperTools():playUiEffectNode(40110, xingqiu_tansuo_bg,this:getName());
	this:show();
end

function onClick(_sender)
	local name = _sender:getName();
	if name == "tansuo1_btn" then
		tansuo1_btn:setEnabled(false)
		tansuo10_btn:setEnabled(false)
		if free>0 then
			_G.SuperTools():playUiEffectNode(40111, xingqiu_tansuo_bg,this:getName(),"effectDisplayCallBack1");
			return;
		end	
		if onecost > my_rmb then
			_G.UIManager():FireEvent3s(_G.UE_SHOW,_G.TextManager():getText("noRmb"),"","pay:openUi","tanchukuang");
			return;
		end	
		_G.SuperTools():removeWidgetEffect(xingqiu_tansuo_bg);
		_G.SuperTools():playUiEffectNode(40111, xingqiu_tansuo_bg,this:getName(),"effectDisplayCallBack1");
		
	elseif name == "tansuo10_btn" then
		tansuo1_btn:setEnabled(false)
		tansuo10_btn:setEnabled(false)
		if tencost > my_rmb then
			_G.UIManager():FireEvent3s(_G.UE_SHOW,_G.TextManager():getText("noRmb"),"","pay:openUi","tanchukuang");
			return;
		end	
		_G.SuperTools():removeWidgetEffect(xingqiu_tansuo_bg);
		_G.SuperTools():playUiEffectNode(40111, xingqiu_tansuo_bg,this:getName(),"effectDisplayCallBack2");
		
	elseif name == "xuts_back_btn" then
		local srcUIName = this:getUserString("SrcUIName", true);
		if(srcUIName ~= nil) then
			if(srcUIName == "yingxiong_zhuansheng") then
				_G.UIManager():FireEvent1s(_G.UE_UPDATE, "increase_money",srcUIName); 
			end
		end
		_G.SuperTools():removeWidgetEffect(xingqiu_tansuo_bg);
		this:close();
	elseif name == "score_shop" then	
		_G.UIManager():FireEvent1f(_G.UE_SHOW,11, "zhujiemian_shangdian");
	end	

end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	--_sender 对应list , _touchSender 对应点中的控件 

end

function effectDisplayCallBack1()
	tansuo1_btn:setEnabled(true)
	tansuo10_btn:setEnabled(true)
	_G.sendC2SCmd("drawCard:xqtsOne");
end	

function effectDisplayCallBack2()
	tansuo1_btn:setEnabled(true)
	tansuo10_btn:setEnabled(true)
	_G.sendC2SCmd("drawCard:xqtsTen");
end	