local tCastleInfo;
local bossbar = {};
local power = nil;
local tRewardType = {}
local itemTab = {};
local content;
local attUp_Richtxt;
local tFocusBtn = {}
local tFocusMark = {}
local progress_txt = {}
local take_awards_txt = {}
function init()
	local rootNode = this:getLayout();

	attUp_txt = _G.CTypeCast:findText(rootNode, "attUp_txt");
	lmfb_back = _G.CTypeCast:findButton(rootNode, "lmfb_back");
	add_time = _G.CTypeCast:findButton(rootNode, "add_time");
	castle_halo = _G.CTypeCast:findButton(rootNode, "castle_halo");
	castle_4 = _G.CTypeCast:findImageView(rootNode, "castle_4");
	left_nums = _G.CTypeCast:findText(rootNode, "left_nums");
	challenge_add_btn = _G.CTypeCast:findButton(rootNode, "challenge_add_btn");
	cur_attUp_panel = _G.CTypeCast:findLayout(rootNode, "cur_attUp_panel");
	cur_attUp_img = _G.CTypeCast:findImageView(rootNode, "cur_attUp_img");
	cur_attUp_panel_txt = _G.CTypeCast:findText(rootNode, "cur_attUp_panel_txt");
	lmfb_tips = _G.CTypeCast:findButton(rootNode, "lmfb_tips");
	damage_rank = _G.CTypeCast:findButton(rootNode, "damage_rank");
	all_take = _G.CTypeCast:findButton(rootNode, "all_take");
	ghfb_redpoint = _G.CTypeCast:findImageView(rootNode, "ghfb_redpoint");

	bossbar[1] = _G.CTypeCast:findLoadingBar(rootNode, "bossbar1");
	bossbar[2] = _G.CTypeCast:findLoadingBar(rootNode, "bossbar2");
	bossbar[3] = _G.CTypeCast:findLoadingBar(rootNode, "bossbar3");
	bossbar[4] = _G.CTypeCast:findLoadingBar(rootNode, "bossbar4");
	for i=1,4 do 
		itemTab[i] = {};
		itemTab[i][0] = _G.CTypeCast:findImageView(rootNode, "item_bg"..i);
		itemTab[i][1] = _G.CTypeCast:findImageView(rootNode, "item_icon"..i);
		itemTab[i][2] = _G.CTypeCast:findImageView(rootNode, "item_kuang"..i);
		itemTab[i][3] = _G.CTypeCast:findTextBMFont(rootNode, "item_nums"..i);
	end
	attUp_Richtxt = _G.RichText:create(attUp_txt);
	--_G.SuperTools():batchSetColor(castle_4, _G.Color3B.GRAY);  -- mo lai thanh tri 4

	tFocusBtn[1] = _G.CTypeCast:findButton(rootNode, "gank_Btn1");
	tFocusBtn[2] = _G.CTypeCast:findButton(rootNode, "gank_Btn2");
	tFocusBtn[3] = _G.CTypeCast:findButton(rootNode, "gank_Btn3");

	tFocusMark[1] = _G.CTypeCast:findImageView(rootNode, "gank_img1");
	tFocusMark[2] = _G.CTypeCast:findImageView(rootNode, "gank_img2");
	tFocusMark[3] = _G.CTypeCast:findImageView(rootNode, "gank_img3");

	for i=1,4 do 
		progress_txt[i] = _G.CTypeCast:findText(rootNode, "progress_txt"..i);
		take_awards_txt[i] = _G.CTypeCast:findText(rootNode, "take_awards_txt"..i);

		progress_txt[i]:setString(_G.TextManager():getText("progress"))
		take_awards_txt[i]:setString(_G.TextManager():getText("take_awards_txt"))
	end	
	left_count_txt = _G.CTypeCast:findText(rootNode, "left_count_txt");
	tong_damge_txt = _G.CTypeCast:findText(rootNode, "tong_damge_txt");
	left_count_txt:setString(_G.TextManager():getText("left_count"))
	tong_damge_txt:setString(_G.TextManager():getText("tong_damge"))


end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)

	if _ue == _G.UE_SHOW then
		this:show();
		local msg = "castle:openMain" 
		_G.sendC2SCmd(msg);
		--this:show();
	elseif _ue == _G.UE_HIDE then
		this:hide();
	elseif _ue == _G.UE_RECEIVE_BROADCAST then
		
	end

end

function onLoadJson(_result, _jsonString)

	_G.print(_jsonString)
	content = _G.cjson.decode(_jsonString);
	power = content["power"];
	local leftChallengeCount = content["leftChallengeCount"];
	local totalChallengeCount = content["totalChallengeCount"];
	local currentAttUppercent = content["currentAttUppercent"];
	local defaultAttUppercent = content["attUpPercent"]
	local allTimeAttUpVipLv = content["allTimeAttUpVipLv"]
	local canQuickDraw = content["canQuickDraw"]
	if canQuickDraw == 1 then
		ghfb_redpoint:setVisible(true)
	elseif canQuickDraw == 0 then 
		ghfb_redpoint:setVisible(false)
	end		
	
	local mVipLv = _G.UserManager():getVipLv();
	if mVipLv >= allTimeAttUpVipLv then
		attUp_Richtxt:setString(_G.TextManager():getText2("lmfb_txt1",defaultAttUppercent))
	else
		attUp_Richtxt:setString(_G.TextManager():getText2("lmfb_txt2",defaultAttUppercent))
	end	
	if currentAttUppercent == 0 then
		cur_attUp_panel:setVisible(false);
	else
		cur_attUp_panel:setVisible(true);
		cur_attUp_panel_txt:setString("+"..currentAttUppercent.."%");	
	end	
	tCastleInfo = content["castles"];
	_G.print(#tCastleInfo)
	for k,v in _G.pairs(tCastleInfo) do 
		bossbar[k]:setPercent(v["deadBosses"]*100/v["totalBosses"]);
		if #v["awards"] ~= 0 then
		   tRewardType[k] = v["awards"][1]["t"]
		   local id = v["awards"][1]["id"]
		   local starLv = v["awards"][1]["s"]
		   local nums = v["awards"][1]["v"]
		   local itemBase = _G.ItemTable():getItemById(id);
		   local photoId = itemBase.photoId;
		   local kuangIcon = _G.getPinjieColor(starLv);
    	   local bgIcon = _G.getPinjieBackground(starLv);
    	   _G.print("==============================================!!!!!!!!!!!!!!!!!!"..photoId)
    	   itemTab[k][0]:loadTexture(bgIcon)
    	   itemTab[k][1]:loadTexture(photoId)
    	   itemTab[k][2]:loadTexture(kuangIcon)
    	   itemTab[k][3]:setString("x"..nums)
    	   itemTab[k][1]:setUserString("itemid",id);
    	end   
	end
	
	for i, v in _G.pairs(tFocusBtn) do
      if i == content["focus"] then
        v:setVisible(false)
        tFocusMark[i]:setVisible(true)
      else
        v:setVisible(true)
        tFocusMark[i]:setVisible(false)
      end
      if content["power"] == 0 then --普通成员
        v:setVisible(false)
      end
    end


	left_nums:setString(leftChallengeCount.."/"..totalChallengeCount);
	this:show();
	_G.UIManager():FireEvent(_G.UE_HIDE, "tanchu_lianmeng_xingqiudazhan_shiduan");
end

function onClick(_sender)
	local name = _sender:getName();
	if name == "lmfb_back" then 
		--this:hide();
		local srcUIName = this:getUserString("SrcUIName");
		_G.UIManager():FireEvent(_G.UE_SHOW, srcUIName);
		this:close();
	elseif name == "add_time" then 
		if power ~= 0 then
			_G.sendC2SCmd("castle:openBuyAttUp");
		else
			local msg = "";
			if _G.UserManager():getVipLv() >= content["allTimeAttUpVipLv"] then
				msg = _G.TextManager():getText("lmfb_sd_tips1") .. content["attUpPercent"] .. "%\n"
				if #content["extraAttUpTimes"] ~= 0 then
			        for i, v in _G.pairs(content["extraAttUpTimes"]) do
			          if i == 1 then
			            msg = msg .. v
			          else
			            msg = msg .. "," .. v
			          end
			        end
			        msg = msg .. _G.TextManager():getText("lmfb_sd_tips2") .. 2 * content["attUpPercent"] .. "%"
			    end
		    else
		      	  local tOneUp = {}
			      local tUp2OneId = {}
			      local tTwoUp = {}
			      for i, v in _G.pairs(content["defaultAttUpTimes"]) do
			        _G.table.insert(tOneUp, v)
			        tUp2OneId[v] = #tOneUp
			      end
			      if #content["extraAttUpTimes"] ~= 0 then
			      	
			        for i, v in _G.pairs(content["extraAttUpTimes"]) do
			          if tUp2OneId[v] then
			            _G.table.remove(tOneUp, tUp2OneId[v])
			            for i, v in _G.pairs(tOneUp) do
			              tUp2OneId[v] = i
			            end
			            _G.table.insert(tTwoUp, v)
			          else
			            _G.table.insert(tOneUp, v)
			          end
			        end        
			      end 
			      if #tOneUp ~= 0 then
			      	_G.table.sort(tOneUp,time_sort)
			      	_G.print("jump to this1 ")
			        for i, v in _G.pairs(tOneUp) do
			          if i == 1 then
			            msg = msg .. v
			          else
			            msg = msg .. "," .. v
			          end
			        end
			        msg = msg .. _G.TextManager():getText("lmfb_sd_tips2") .. content["attUpPercent"] .. "%\n" 
			      end       
			      if #tTwoUp ~= 0 then
			      	_G.print("jump to this ")
			      	_G.table.sort(tTwoUp,time_sort)
			        for i, v in _G.pairs(tTwoUp) do
			          if i == 1 then
			            msg = msg .. v
			          else
			            msg = msg .. "," .. v
			          end
			        end
			        msg = msg .. _G.TextManager():getText("lmfb_sd_tips2") .. 2 * content["attUpPercent"] .. "%"
			       end 
			    end
			    _G.UIManager():FireEvent3s(_G.UE_SHOW, msg, "", "", "tanchukuang");  
		end

	elseif name == "castle_halo" then 
  		_G.sendC2SCmd("castle:openHaloTips");
	elseif name == "all_take" then 
		_G.sendC2SCmd("castle:quickDraw");
	elseif name == "damage_rank" then
		_G.sendC2SCmd("castle:openRankList");
	elseif name == "lmfb_tips" then
		_G.UIManager():FireEvent1s(_G.UE_SHOW, "lianmeng_fuben", "tanchu_zuiqiangwangzhe_guizeshuoming");
	elseif _G.SuperTools():hasTag(name, "castle") == true then  	
		local index = _G.SuperTools():getNumByWidgetName(name, "_");
		if index == 4 and tCastleInfo[index] == nil then	-- chi 'coming soon' khi server khong gui castle 4
			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("coming_soon"), "", "", "tanchukuang");
			return;
		else
			_G.UIManager():FireEvent1f(_G.UE_SHOW,tCastleInfo[index]["id"] , "tanchu_lianmeng_xuanguan");
			--local msg = "castle:openCastle:" .. tCastleInfo[index]["id"]
			--_G.sendC2SCmd(msg);
		end	
	elseif name == "challenge_add_btn" then
		_G.sendC2SCmd("castle:buyChallengeCount");			
	end	
	for i=1,4 do 
		if (name =="item_icon" ..i) then
			local id = itemTab[i][1]:getUserString("itemid");
			_G.UIManager():FireEvent1s(_G.UE_SHOW, id, "tanchu_tips");
		end	
	end	
	for i=1,3 do 
		if (name == "gank_Btn"..i ) then
			_G.sendC2SCmd("castle:focus:"..i);
		end	
	end 
end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	--_sender 对应list , _touchSender 对应点中的控件 

end

function time_sort(_a,_b)
	local tab1 = _G.split(_a,"-");
	local tab2 = _G.split(_b,"-");
	return tab1[1]<tab2[1];
end	