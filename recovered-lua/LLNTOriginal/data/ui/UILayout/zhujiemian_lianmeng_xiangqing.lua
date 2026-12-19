

local list = nil;
local power = nil;
local redpoint = -1;
function init()
	local rootNode = this:getLayout();
	local layer = _G.UIManager():getUIViewByName("Item_lianmeng_chengyuan"):getLayout():findChildByName("itemlayout");
	ItemLayout = _G.CTypeCast:cast_Layout(layer);

	lm_icon = _G.CTypeCast:findImageView(rootNode, "lm_icon");
	lm_name = _G.CTypeCast:findText(rootNode, "lm_name");
	lm_lv = _G.CTypeCast:findTextBMFont(rootNode, "lm_lv");
	lm_exp_bar = _G.CTypeCast:findLoadingBar(rootNode, "lm_exp_bar");
	lm_exp_percent = _G.CTypeCast:findText(rootNode, "lm_exp_percent");
	lm_host_name = _G.CTypeCast:findText(rootNode, "lm_host_name");
	lm_member_nums = _G.CTypeCast:findText(rootNode, "lm_member_nums");
	lm_zhanli = _G.CTypeCast:findText(rootNode, "lm_zhanli");
	lm_rank = _G.CTypeCast:findText(rootNode, "lm_rank");
	lm_gonggao = _G.CTypeCast:findText(rootNode, "lm_gonggao");
	lm_exit = _G.CTypeCast:findButton(rootNode, "lm_exit");
	lm_rizhi = _G.CTypeCast:findButton(rootNode, "lm_rizhi");
	lm_guanli_Btn = _G.CTypeCast:findButton(rootNode, "lm_guanli_Btn");
	lm_guanli_Btn_redpoint = _G.CTypeCast:findImageView(rootNode, "lm_guanli_Btn_redpoint");
	lm_chenyuan = _G.CTypeCast:findButton(rootNode, "lm_chenyuan");
	lmchengyuan_txt = _G.CTypeCast:findImageView(rootNode, "lmchengyuan_txt");
	lm_xaingqing = _G.CTypeCast:findButton(rootNode, "lm_xaingqing");
	lmxiangqin_txt = _G.CTypeCast:findImageView(rootNode, "lmxiangqin_txt");
	lm_xiangqin_close = _G.CTypeCast:findButton(rootNode, "lm_xiangqin_close");
	lianmengxiangqing = _G.CTypeCast:findLayout(rootNode, "lianmengxiangqing");
	lianmengchengyuan = _G.CTypeCast:findLayout(rootNode, "lianmengchengyuan");
	member_list = _G.CTypeCast:findListView(rootNode, "member_list");

	leader_txt = _G.CTypeCast:findText(rootNode, "leader_txt");
	nums_txt = _G.CTypeCast:findText(rootNode, "nums_txt");
	power_txt = _G.CTypeCast:findText(rootNode, "power_txt");
	rank_txt = _G.CTypeCast:findText(rootNode, "rank_txt");
	lmxq_tab_txt1 = _G.CTypeCast:findText(rootNode, "lmxq_tab_txt1");
	lmxq_tab_txt2 = _G.CTypeCast:findText(rootNode, "lmxq_tab_txt2");
	lmxq_tab_txt3 = _G.CTypeCast:findText(rootNode, "lmxq_tab_txt3");
	lmxq_tab_txt4 = _G.CTypeCast:findText(rootNode, "lmxq_tab_txt4");
	lmxq_tab_txt5 = _G.CTypeCast:findText(rootNode, "lmxq_tab_txt5");

	leader_txt:setString(_G.TextManager():getText("leader_txt"));
	nums_txt:setString(_G.TextManager():getText("nums_txt"));
	power_txt:setString(_G.TextManager():getText("power_txt"));
	rank_txt:setString(_G.TextManager():getText("rank_txt"));
	lmxq_tab_txt1:setString(_G.TextManager():getText("lmxq_name"))
	lmxq_tab_txt2:setString(_G.TextManager():getText("lmxq_position"))
	lmxq_tab_txt3:setString(_G.TextManager():getText("lmxq_gs"))
	lmxq_tab_txt4:setString(_G.TextManager():getText("lmxq_donate"))
	lmxq_tab_txt5:setString(_G.TextManager():getText("lmxq_online"))
	
	if(lm_gonggao:findChildByName("lm_gonggao_richText") == nil) then
		gonggaoRichText = _G.RichText:create(lm_gonggao);
	end
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)

	if _ue == _G.UE_SHOW then
		this:show();
	elseif _ue == _G.UE_HIDE then
		this:hide();
	elseif _ue == _G.UE_RECEIVE_BROADCAST then
	
	elseif _ue == _G.UE_REAPOINT_UPDATE then 
		local pos = _arg0;
		local visble = (_arg1 == 1 and true) or false; --_arg1等于1返回true,否则返回false
		
		if pos == 1 then --联盟管理红点
			lm_guanli_Btn_redpoint:setVisible(visble);
			redpoint = _arg1;
		end
	end

end

function onLoadJson(_result, _jsonString)
	_G.print(_jsonString);
	_G.UIManager():FireEvent(_G.UE_HIDE, "tanchu_lianmeng_guanli");
	_G.UIManager():FireEvent(_G.UE_HIDE,  "tanchu_lianmeng_xiugaigonggao");
	this:show();
	lianmengxiangqing:setVisible(true)
	lianmengchengyuan:setVisible(false);
	lm_xaingqing:setEnabled(false);
	lm_chenyuan:setEnabled(true);
	lmxiangqin_txt:loadTexture("8263");
	lmchengyuan_txt:loadTexture("8264");
	local content = _G.cjson.decode(_jsonString);
	local name = content["name"];
	local icon = content["icon"];
	local lv = content["lv"];
	local hostname = content["hostname"];
	local activeness = content["activeness"];
	local purpose = content["purpose"]
	local curexp = content["exp"];
	local maxexp = content["maxexp"];
	local mbsize = content["mbsize"];
	local maxmbsize = content["maxmbsize"];
	local devote = content["devote"];
	local addupdevote = content["addupdevote"];
	local devoteLv = content["devoteLv"];
	power = content["power"];
	local tongId = _G.tostring(content["tongId"]);
	_G.print(tongId);
	local rank = content["rank"];
	local gsp = content["gsp"];
	local devoteexp = content["devoteexp"];
	local maxdevoteexp = content["maxdevoteexp"];
	list = content["list"];
	_G.print("=============================:"..power)
	if _G.tonumber(power) > 0 then
		lm_guanli_Btn:setVisible(true);
		redpoint = content["red"];
		if redpoint == 1 then	--有待审核信息
			lm_guanli_Btn_redpoint:setVisible(true);
		else 
			lm_guanli_Btn_redpoint:setVisible(false);
		end
	else
		lm_guanli_Btn:setVisible(false);
	end	

	lm_icon:loadTexture(icon);
	lm_lv:setString("LV"..lv);
	lm_exp_bar:setPercent(curexp*100/maxexp);
	lm_exp_percent:setString(curexp.."/"..maxexp);
	lm_name:setString(name);
	lm_host_name:setString(hostname);
	lm_member_nums:setString(mbsize.."/"..maxmbsize);
	lm_zhanli:setString(gsp);
	lm_rank:setString(rank);
	if purpose == nil or purpose == "" then 
		gonggaoRichText:setString(_G.TextManager():getText("defaults"));
	else
		gonggaoRichText:setString(purpose);
	end
	member_list_init(list);
end


function member_list_init(list)
	member_list:removeAllItems();
	for k,v in _G.pairs(list) do 
		local newLayout = ItemLayout:clone();
		member_list:pushBackCustomItem(newLayout);
		local uid = v["uid"];
		local name = v["name"]
		local lv = v["lv"]
		local icon = v["icon"]
		local iconFrame = v["iconFrame"]
		local power = _G.tonumber(v["power"]) 
		local devote = v["devote"]
		local addupdevote = v["addupdevote"]
		local vipLv = v["vipLv"];    
		local online = v["online"];  --0表示在线，大于0表示离开分钟数
		local gs = v["gs"];
		role_name = _G.CTypeCast:findText(newLayout, "role_name");
		role_position = _G.CTypeCast:findText(newLayout, "role_position");
		role_lv = _G.CTypeCast:findText(newLayout, "role_lv");
		role_zhanli = _G.CTypeCast:findText(newLayout, "role_zhanli");
		role_vipLv = _G.CTypeCast:findTextBMFont(newLayout, "role_vipLv");
		role_txKuang =  _G.CTypeCast:findImageView(newLayout, "role_txKuang");
		role_tx = _G.CTypeCast:findImageView(newLayout, "role_tx");
		role_donate = _G.CTypeCast:findText(newLayout, "role_donate");
		role_online = _G.CTypeCast:findText(newLayout, "role_online");
		impeach_btn = _G.CTypeCast:findButton(newLayout, "impeach_btn");
		impeach_btn:setVisible(false);

		if power == 0 then 
			role_position:setString(_G.TextManager():getText("member2"))
		elseif power == 10 then 
			role_position:setString(_G.TextManager():getText("fit_leader"))		
		elseif power == 20	then
			role_position:setString(_G.TextManager():getText("leader"))
		end	
		role_zhanli:setString(gs)
		role_name:setString(name);
		role_lv:setString("LV."..lv);
		role_vipLv:setString("VIP"..vipLv);
		role_txKuang:loadTexture(iconFrame);
		role_tx:loadTexture(icon);
		role_donate:setString(addupdevote);
		if online == 0 then --在线
			role_online:setString(_G.TextManager():getText("online"));
			_G.SuperTools():batchSetColor(role_txKuang, _G.Color3B.WHITE); 
			_G.SuperTools():batchSetColor(role_vipLv, _G.Color3B.WHITE);  			
		else
			_G.SuperTools():batchSetColor(role_txKuang, _G.Color3B.GRAY);		--头像变暗
			_G.SuperTools():batchSetColor(role_vipLv, _G.Color3B.GRAY);  	
			if online < 60 then --显示分钟
				role_online:setString(online.._G.TextManager():getText("afterminute"));
			else
				local hour = _G.math.floor(online / 60);  
				if hour < 24 then --显示小时
					role_online:setString(hour.._G.TextManager():getText("afterhour"));
				else
					local day = _G.math.floor(hour / 24);
					role_online:setString(day.._G.TextManager():getText("afterday"));
					if power == 20 and day >=3 then
						impeach_btn:setVisible(true);
					end	
				end
			end
		end	
		
	end	
	member_list:jumpToTop();
end	

function onClick(_sender)
	local name = _sender:getName();
	if name == "lm_xiangqin_close" then 
		--this:hide();
		this:close();
	elseif name == "lm_xaingqing" then 
		lianmengxiangqing:setVisible(true)
		lianmengchengyuan:setVisible(false)
		lm_xaingqing:setEnabled(false);
		lm_chenyuan:setEnabled(true);
		lmxiangqin_txt:loadTexture("8263");
		lmchengyuan_txt:loadTexture("8264");
	elseif name == "lm_chenyuan" then 
		lianmengchengyuan:setVisible(true)
		lianmengxiangqing:setVisible(false)
		lm_xaingqing:setEnabled(true);
		lm_chenyuan:setEnabled(false);
		lmxiangqin_txt:loadTexture("8262");
		lmchengyuan_txt:loadTexture("8265");
	elseif name == "lm_guanli_Btn" then
		_G.UIManager():FireEvent2f(_G.UE_SHOW, power, redpoint, "tanchu_lianmeng_guanli");	
	elseif name == "lm_rizhi" then 
		local msg = "tong:openTongEventUI";	
		_G.sendC2SCmd(msg);	
	elseif name == "lm_exit" then
		local msg = "tong:leaveTong";
		_G.sendC2SCmd(msg);		
	end	

end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	--_sender 对应list , _touchSender 对应点中的控件 
	local name = _touchSender:getName();
	_G.print("========================name:"..name);
	if (name == "impeach_btn") then
		_G.print("this is right!!!!!!!!!!!!!!!!")
		_G.sendC2SCmd("tong:impeach")
	end
end