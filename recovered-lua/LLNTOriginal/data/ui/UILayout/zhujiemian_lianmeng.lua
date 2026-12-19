
local cursize = nil;
local lv = nil;
local curexp = nil;
local maxexp = nil;
local mMapBg = nil;

function init()
	--背景图使用map的地图格式
	-- local mapbg = _G.CMapLayer:createMap(3001);
	-- if mapbg ~= nil then
	-- 	mMapBg = mapbg;
	-- 	lianmeng_map_bg:addChild(mapbg, 1);
	-- end
	local rootNode = this:getLayout();
	lm_backBtn = _G.CTypeCast:findButton(rootNode, "lm_backBtn");
	lianmeng_map_bg = _G.CTypeCast:findImageView(rootNode, "lianmeng_map_bg");
	union_limit = _G.CTypeCast:findText(rootNode, "union_limit");
	union_activeness = _G.CTypeCast:findText(rootNode, "union_activeness");
	union_icon = _G.CTypeCast:findImageView(rootNode, "union_icon");
	union_name = _G.CTypeCast:findText(rootNode, "union_name");
	union_lv = _G.CTypeCast:findTextBMFont(rootNode, "union_lv");
	union_exp_loadingbar = _G.CTypeCast:findLoadingBar(rootNode, "union_exp_loadingbar");
	union_exp_percent = _G.CTypeCast:findText(rootNode, "union_exp_percent");
	union_halo = _G.CTypeCast:findButton(rootNode, "union_halo");
	union_war = _G.CTypeCast:findButton(rootNode, "union_war");
	union_member = _G.CTypeCast:findButton(rootNode, "union_member");
	union_shop = _G.CTypeCast:findButton(rootNode, "union_shop");
	union_fuben = _G.CTypeCast:findButton(rootNode, "union_fuben");
	union_donate = _G.CTypeCast:findButton(rootNode, "union_donate");

	tong_member_txt = _G.CTypeCast:findText(rootNode, "tong_member_txt");
	tong_activity_txt = _G.CTypeCast:findText(rootNode, "tong_activity_txt");
	tong_member_txt:setString(_G.TextManager():getText("people_nums"))
	tong_activity_txt:setString(_G.TextManager():getText("activity"))


end

function exit()
	-- body
	removeMap();
end

function createMap()
	--背景图使用map的地图格式
	if(mMapBg == nil) then
		local mapbg = _G.CMapLayer:createMap(3001);
		if mapbg ~= nil then
			mMapBg = mapbg;
			lianmeng_map_bg:addChild(mapbg, 1);
			--_G.UIManager():FireEvent(_G.UE_HIDE, "main");
		end
	end
end

function removeMap()
	-- body
	if(mMapBg ~= nil) then
		mMapBg:removeFromParent();
		mMapBg = nil;
	end
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)

	if _ue == _G.UE_SHOW then
		createMap();
		this:show();
	elseif _ue == _G.UE_HIDE then
		removeMap();
		this:hide();
	elseif _ue == _G.UE_RECEIVE_BROADCAST then
		
	elseif _ue == _G.UE_UPDATE then 
		if this:isShow() == false then 
			return;
		end
		
		local updateType = _arg0;
		if updateType == "lm_lv_update" then --联盟等级更新
			lv = _G.tonumber(_arg1);
			maxexp = _G.tonumber(_arg2);
			union_lv:setString("LV"..lv);
			union_exp_loadingbar:setPercent(curexp*100/maxexp);
			union_exp_percent:setString(curexp.."/"..maxexp)
		elseif updateType == "lm_active_update" then --活跃度更新
			local activeness = _G.tonumber(_arg1);	
			union_activeness:setString(activeness);
		elseif updateType == "lm_exp_update" then --联盟经验更新
			curexp = _G.tonumber(_arg1);
			union_exp_loadingbar:setPercent(curexp*100/maxexp);
			union_exp_percent:setString(curexp.."/"..maxexp)
		elseif updateType == "lm_num_update" then --联盟人数上限更新
			local maxsize = _G.tonumber(_arg1);
			union_limit:setString(cursize.."/"..maxsize);
		end
	end

end

function onLoadJson(_result, _jsonString)
	_G.print(_jsonString);
	createMap();

	this:show();
	_G.UIManager():FireEvent(_G.UE_SHOW, "zhujiemian_lianmeng_jiarulianmeng");
	local content = _G.cjson.decode(_jsonString);
	local name = content["name"];
	local icon = content["icon"];
	local activeness = content["activeness"];
	local rank = _G.tonumber(content["rank"]);
	cursize = content["cursize"];
	local maxsize = content["maxsize"];
	lv = content["lv"];
	curexp = content["curexp"];
	maxexp = content["maxexp"];	

	union_icon:loadTexture(icon);
	union_lv:setString("LV"..lv);
	union_name:setString(name);
	union_limit:setString(cursize.."/"..maxsize);
	union_activeness:setString(activeness);
	union_exp_loadingbar:setPercent(curexp*100/maxexp);
	union_exp_percent:setString(curexp.."/"..maxexp);
end

function onClick(_sender)
	local name = _sender:getName();
	if name == "lm_backBtn" then 
		--this:hide();
		removeMap();
		_G.UIManager():FireEvent(_G.UE_SHOW, "main");
		this:close();
	elseif name == "union_halo" then
		local msg = "tong:openTongHaloUI"
		_G.sendC2SCmd(msg);	
		_G.SuperTools():showDamper_Net(true);
	elseif name == "union_member" then
		local msg = "tong:openTongInfoUI"
		_G.sendC2SCmd(msg);	
		_G.SuperTools():showDamper_Net(true);	
	elseif name == "union_shop" then 
		_G.UIManager():FireEvent1f(_G.UE_SHOW, 4,"zhujiemian_shangdian");
	elseif name == "union_fuben" then 
		--_G.UIManager():FireEvent3s(_G.UE_SHOW, "尚未开放，敬请期待！", "", "", "tanchukuang");	
		--local msg = "castle:openMain" 
		--_G.sendC2SCmd(msg);		
		_G.UIManager():getUIViewByName("zhujiemian_lianmeng_xingqiudazhan"):setUserString("SrcUIName", this:getName());
		_G.UIManager():FireEvent(_G.UE_SHOW,"zhujiemian_lianmeng_xingqiudazhan");
		this:hide();
	elseif name == "union_war" then 
		--_G.UIManager():FireEvent3s(_G.UE_SHOW, "尚未开放，敬请期待！", "", "", "tanchukuang");
		local msg = "tongWar:openMain"
		_G.sendC2SCmd(msg);	
		--_G.UIManager():FireEvent(_G.UE_SHOW,"zhujiemian_lianmeng_zhanzheng");
	elseif name == "union_donate" then 
		local msg = "tong:openDonationUI"
		_G.sendC2SCmd(msg);	
		--_G.UIManager():FireEvent(_G.UE_SHOW,"tanchu_lianmeng_juanxian");
	elseif name == "hero_store" then
		_G.UIManager():FireEvent(_G.UE_SHOW, "yingxiong_cangku");
	end	
end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	--_sender 对应list , _touchSender 对应点中的控件 

end