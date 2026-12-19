
local bsIcon = {};
local zqwz_kuang = {};
local bsData = {};
local baoxiang_open = {};
local zqwz_item_panel = {};
local baoxaing_press = {};
local zqwz_kuangx = {};
local zqwz_bg = {};
local subSkinId;
local isfirstopen = true;
local jsonstr = nil;
local userLv = 0;
local mMapBg = nil;
local isMainRedpoint = true;
local baoxiang = {};
local ismobai = nil;

local leftLayoutTab = {}
local rightLayoutTab = {}

function init()

	local layer = _G.UIManager():getUIViewByName("Item_zuiqiangwangzhe_mingdan"):getLayout():findChildByName("itemLayout");
	zuiqiangItem = _G.CTypeCast:cast_Layout(layer);

	local rootNode = this:getLayout();


	--select_btn  = _G.CTypeCast:findButton(rootNode, "select_btn");
	zqwz_Btn = _G.CTypeCast:findButton(rootNode, "zqwz_Btn");
	zqwz_rank_Btn = _G.CTypeCast:findButton(rootNode, "zqwz_rank_Btn");
	zqwz_tips_Btn = _G.CTypeCast:findButton(rootNode, "zqwz_tips_Btn");
	zqwz_touxiang = _G.CTypeCast:findImageView(rootNode, "zqwz_touxiang");
	zqwz_name = _G.CTypeCast:findText(rootNode, "zqwz_name");
	zqwz_server = _G.CTypeCast:findText(rootNode, "zqwz_server");
	zqwz_zdl = _G.CTypeCast:findText(rootNode, "zqwz_zdl");
	yx_back_main =  _G.CTypeCast:findButton(rootNode, "yx_back_main");
	zqwz_spine = _G.CTypeCast:findLayout(rootNode, "zqwz_spine");
	zuiqiang_list = _G.CTypeCast:findListView(rootNode, "zuiqiang_list");
	zqwz_map_bg = _G.CTypeCast:findImageView(rootNode, "zqwz_map_bg");
	zqwz_infoPanel = _G.CTypeCast:findImageView(rootNode, "zqwz_infoPanel"); 
	zuiqiang_listBg = _G.CTypeCast:findImageView(rootNode, "zuiqiang_listBg"); 
	zqwz_BtnText = _G.CTypeCast:findImageView(rootNode, "zqwz_BtnText"); 

	bsIcon[1] = _G.CTypeCast:findButton(rootNode, "zqwz_bsBtn1");
	bsIcon[2] = _G.CTypeCast:findButton(rootNode, "zqwz_bsBtn2");
	bsIcon[3] = _G.CTypeCast:findButton(rootNode, "zqwz_bsBtn3");
	bsIcon[4] = _G.CTypeCast:findButton(rootNode, "zqwz_bsBtn4");
	bsIcon[5] = _G.CTypeCast:findButton(rootNode, "zqwz_bsBtn5");

	zqwz_kuang[1] = _G.CTypeCast:findImageView(rootNode, "zqwz_kuang1");
	zqwz_kuang[2] = _G.CTypeCast:findImageView(rootNode, "zqwz_kuang2");
	zqwz_kuang[3] = _G.CTypeCast:findImageView(rootNode, "zqwz_kuang3");
	zqwz_kuang[4] = _G.CTypeCast:findImageView(rootNode, "zqwz_kuang4");
	zqwz_kuang[5] = _G.CTypeCast:findImageView(rootNode, "zqwz_kuang5");

	zqwz_kuangx[1] = _G.CTypeCast:findImageView(rootNode, "zqwz_kuang11");
	zqwz_kuangx[2] = _G.CTypeCast:findImageView(rootNode, "zqwz_kuang22");
	zqwz_kuangx[3] = _G.CTypeCast:findImageView(rootNode, "zqwz_kuang33");
	zqwz_kuangx[4] = _G.CTypeCast:findImageView(rootNode, "zqwz_kuang44");
	zqwz_kuangx[5] = _G.CTypeCast:findImageView(rootNode, "zqwz_kuang55");

	zqwz_bg[1] = _G.CTypeCast:findImageView(rootNode, "zqwz_bg1");
	zqwz_bg[2] = _G.CTypeCast:findImageView(rootNode, "zqwz_bg2");
	zqwz_bg[3] = _G.CTypeCast:findImageView(rootNode, "zqwz_bg3");
	zqwz_bg[4] = _G.CTypeCast:findImageView(rootNode, "zqwz_bg4");
	zqwz_bg[5] = _G.CTypeCast:findImageView(rootNode, "zqwz_bg5");

	zqwz_item_panel[1] = _G.CTypeCast:findLayout(rootNode, "zqwz_panel1");
	zqwz_item_panel[2] = _G.CTypeCast:findLayout(rootNode, "zqwz_panel2");
	zqwz_item_panel[3] = _G.CTypeCast:findLayout(rootNode, "zqwz_panel3");
	zqwz_item_panel[4] = _G.CTypeCast:findLayout(rootNode, "zqwz_panel4");
	zqwz_item_panel[5] = _G.CTypeCast:findLayout(rootNode, "zqwz_panel5");

	baoxiang_open[1] = "5141"
	baoxiang_open[2] = "5143"
	baoxiang_open[3] = "5145"
	baoxiang_open[4] = "5147"
	baoxiang_open[5] = "5149"

	baoxaing_press[1] = "5140"
	baoxaing_press[2] = "5142"
	baoxaing_press[3] = "5144"
	baoxaing_press[4] = "5146"
	baoxaing_press[5] = "5148"

	for k = 1,5 do
		zqwz_item_panel[k]:setVisible(true);
	end
	
	zuiqiang_listBg = _G.CTypeCast:findImageView(rootNode,"zuiqiang_listBg")
	zqwz_infoPanel = _G.CTypeCast:findImageView(rootNode,"zqwz_infoPanel")
	
	leftLayoutTab[1] = zqwz_rank_Btn
	leftLayoutTab[2] = zqwz_infoPanel
	
	rightLayoutTab[1] = zuiqiang_listBg
	
	_G.IphoneXHandleLeft(leftLayoutTab)
	_G.IphoneXHandleRight(rightLayoutTab)
end



function createMap()
	--背景图使用map的地图格式
	if(mMapBg == nil) then
		local mapbg = _G.CMapLayer:createMap(1006);
		if mapbg ~= nil then
			mMapBg = mapbg;
			zqwz_map_bg:addChild(mapbg, 1);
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
		_G.SuperTools():removeAllSpine(zqwz_spine);
		isfirstopen = true
		isMainRedpoint = false
		local msg = "mobai:open";
		_G.CPacketManager:sendC2SCmd(msg);
		_G.SuperTools():showDamper_Net(true);
		for k = 1,5 do
			zqwz_item_panel[k]:setVisible(true);
		end	
		--this:show();
	elseif _ue == _G.UE_HIDE then
		this:hide();
		removeMap();
	elseif _ue == _G.UE_RECEIVE_BROADCAST then
		
	--elseif _ue == _G.UE_FIRST_OPEN then
	--	isMainRedpoint = true;
			
	end

end

function exit()
	isMainRedpoint = true;
	removeMap();
end	

function onLoadJson(_result, _jsonString)
		

		jsonstr = _jsonString;
	--	_G.print("_jsonString".._jsonString);
		local content = _G.cjson.decode(_jsonString);
		baoxiang = content["baoxiang"];
		if isMainRedpoint == true then
			ismobai = content["ismobai"];			
			if ismobai == 0 or baoxiang[1]["isget"] == 1 or baoxiang[2]["isget"] == 1 or baoxiang[3]["isget"] == 1 or baoxiang[4]["isget"] == 1 or baoxiang[5]["isget"] == 1 then
				_G.UIManager():FireEvent2f(_G.UE_REAPOINT_UPDATE, 27, 1, "main"); 
			else
				_G.UIManager():FireEvent2f(_G.UE_REAPOINT_UPDATE, 27, 0, "main"); 
			end	
			isMainRedpoint = false;
			this:close();
			return;
		end	
		createMap();
		local isKing  = content["isKing"];
		local actor;
		local score;
		local serverId;
		local icon;
		local name;
		ismobai = content["ismobai"];			
		

		if ismobai == 0 or baoxiang[1]["isget"] == 1 or baoxiang[2]["isget"] == 1 or baoxiang[3]["isget"] == 1 or baoxiang[4]["isget"] == 1 or baoxiang[5]["isget"] == 1 then
			_G.UIManager():FireEvent2f(_G.UE_REAPOINT_UPDATE, 27, 1, "main"); 
		else
			_G.UIManager():FireEvent2f(_G.UE_REAPOINT_UPDATE, 27, 0, "main"); 
		end	
	if isKing == 0 then
		zqwz_infoPanel:setVisible(false);
		zuiqiang_listBg:setVisible(false);		
		--displaySpineOtherTrue(ldzw_spine, "luandouwang", "luandouwang1", 1)
		--ldzw_spine:setVisible(false);
		--ldzw_spine:setVisible(true);
	elseif isKing == 1 then
		name = content["name"];
		icon = content["icon"];
		serverId = content["serverId"];
		score = content["score"];		
		actor = content["actor"];
		userLv = content["Plv"];
		if icon == "4019" then 
			icon = "7016"
		end	
		zqwz_infoPanel:setVisible(true);
		zuiqiang_listBg:setVisible(true);
		zqwz_name:setText(name.."");
		zqwz_server:setText(serverId.."");
		zqwz_zdl:setText(score.."");	
		zqwz_touxiang:loadTexture(icon.."");
	end

	
	local type1 = content["type"];

	if type1 == 0 then
		zqwz_BtnText:loadTexture("8219")
	else
		zqwz_BtnText:loadTexture("")
	end	

	for k,v in _G.pairs(baoxiang) do 
		local isget = v["isget"];
		local num = v["num"];
		local t = v["t"];
		local id = v["id"];
		local v1 = v["v"];
		local s = v["s"];

		bsIcon[k]:setUserString("id",""..k);
		_G.print("test k................."..k)
		if isget == 0 then --0未领取 1可以领取 2已领取
			--bsIcon[k]:setEnabled(false);
			bsIcon[k]:setColor(_G.Color3B.GRAY);
			bsIcon[k]:loadTexturePressed(baoxaing_press[k])
			bsIcon[k]:loadTextureNormal(baoxaing_press[k]);
		elseif  isget == 1 then
			--bsIcon[k]:setEnabled(true);
			bsIcon[k]:setColor(_G.Color3B.WHITE);
			bsIcon[k]:loadTextureNormal(baoxaing_press[k]);
			bsIcon[k]:loadTexturePressed(baoxiang_open[k])
		elseif isget == 2 then
			--bsIcon[k]:setEnabled(true);
			bsIcon[k]:setColor(_G.Color3B.WHITE);
			bsIcon[k]:loadTextureNormal(baoxiang_open[k]);
			bsIcon[k]:loadTexturePressed(baoxiang_open[k])
			bsIcon[k]:setAutoScale(false);
		end
		bsData[k] = isget;
	end

	local step7IdolList = content["step7IdolList"];
	zuiqiang_list:removeAllItems();
	if step7IdolList ~= nil then		
		for k,v in _G.pairs(step7IdolList) do
			local rank = v["rank"];
			local name = v["name"];
			local serverName = v["serverName"];
			local newLayout = zuiqiangItem:clone();
			zuiqiang_list:pushBackCustomItem(newLayout);
			zqwz_rank = _G.CTypeCast:findTextBMFont(newLayout, "zqwz_rank");
			zuiqiang_list_name = _G.CTypeCast:findText(newLayout, "zuiqiang_list_name");
			zuiqiang_list_server = _G.CTypeCast:findText(newLayout, "zuiqiang_list_server");
			zuiqiang_list_name:setText(name);
			zuiqiang_list_server:setText(serverName);		 
			zqwz_rank:setText(rank)
		end
					
	end

	if actor ~= nil then
		local tempHeroScore = 0;
		subSkinId = 0;
		local index = 1;
		for k,v in _G.pairs(actor) do 
			local id = v["tpId"];
			local star = v["star"];
			local heroScore = v["heroScroe"];
			local shuxing = v["shuxing"];
			local rebirthLv = 0;
			local subSpineId = 0;
			for k,b in _G.pairs(shuxing) do
				rebirthLv = b["rebirthLv"];
				subSpineId = _G.tonumber(b["skinId"]);
			end
			local heroData = _G.HeroTable():getItemById(id);
			
			local photoId =  heroData.photoId;
			_G.print("photoId..................."..photoId)
			local kuangIcon = _G.getPinjieColor(star);
 		 	local bgIcon = _G.getPinjieBackground(star);
			
 		 	_G.print("  "..heroScore.."   "..tempHeroScore);
			if heroScore > tempHeroScore then
				heroDataMax = heroData;
				tempHeroScore = heroScore;
				subSkinId = id;
			end

			zqwz_kuangx[k]:loadTexture(kuangIcon);
			zqwz_kuang[k]:loadTexture(photoId);
			zqwz_bg[k]:loadTexture(bgIcon);
			index = index + 1;
		end
		for k = index,5 do
			zqwz_item_panel[k]:setVisible(false);
		end	
		ldzw_spine_update();
	else
		subSkinId = 10002
		ldzw_spine_update();
	end	

	if isfirstopen == true then 
		this:show();
		isfirstopen = false;
	end	
end

function ldzw_spine_update()
	local heroData = _G.HeroTable():getItemById(subSkinId);
	local animationId = heroData.cardSpineId;
	_G.print("subSkinId..............."..subSkinId)
	_G.SuperTools():displaySpine(zqwz_spine, ""..animationId,"action0",0.5);
end	

function onClick(_sender)
	local name = _sender:getName();

	if name == "yx_back_main" then 
		_G.SuperTools():removeAllSpine(zqwz_spine);
		zuiqiang_list:removeAllItems();
	--	redPoint_Update();
		local srcUIName = this:getUserString("SrcUIName", false);
		_G.print("srcUIName:" .. srcUIName);
		if(srcUIName ~= nil) then
			if(srcUIName == "huodong_qitiankuanghuan") then
				_G.UIManager():FireEvent(_G.UE_UPDATE__DATA, srcUIName);  --update,qitian记录点击的日和组
			else
				_G.UIManager():FireEvent(_G.UE_SHOW, srcUIName);  --战斗结束将所有ui关闭，所以这里用show，不是update
			end
		end
		removeMap();
		--this:hide();
		this:close();


		
	elseif name == "zqwz_Btn" then
		local msg = "mobai:mobai";
		_G.CPacketManager:sendC2SCmd(msg);
		_G.SuperTools():showDamper_Net(true);
	elseif name == "zqwz_bsBtn1" then		
			ldzw_item_onClicked(_sender);
	elseif name == "zqwz_bsBtn2" then		
			ldzw_item_onClicked(_sender);
	elseif name == "zqwz_bsBtn3" then		
			ldzw_item_onClicked(_sender);
	elseif name == "zqwz_bsBtn4" then		
			ldzw_item_onClicked(_sender);
	elseif name == "zqwz_bsBtn5" then		
			ldzw_item_onClicked(_sender);	
	elseif name == "zqwz_rank_Btn" then
			_G.UIManager():FireEvent(_G.UE_SHOW, "tanchu_wudaohui_paihangbang");
			--_G.SuperTools():showDamper_Net(true);
	elseif name == "zqwz_tips_Btn" then 
			_G.UIManager():FireEvent1s(_G.UE_SHOW,"zuiqiangzhanshi","tanchu_zuiqiangwangzhe_guizeshuoming");
	elseif name == "zqwz_panel1" then
		zqwz_itemPanel_onClicked(1)
	elseif name == "zqwz_panel2" then
		zqwz_itemPanel_onClicked(2)
	elseif name == "zqwz_panel3" then
		zqwz_itemPanel_onClicked(3)
	elseif name == "zqwz_panel4" then
		zqwz_itemPanel_onClicked(4)
	elseif name == "zqwz_panel5" then	
		zqwz_itemPanel_onClicked(5)
	end	
end

function zqwz_itemPanel_onClicked(_index)
	
	if _index ~= nil then
		--eventSys:pushEvent("GE_VIEW_OTHER_HERO", "", "", id,userLv);
		_G.UIManager():FireEvent1s2f(_G.UE_SHOW, jsonstr, _index, userLv, "yingxiong_chakanbieren");
	end
end

function ldzw_item_onClicked(_sender)
	local id =_sender:getUserString("id");
	_G.print("id..........."..id)
	if id ~= nil then
		--this:showLog("领取宝箱奖励 = "..id);
		id = id + 0;
		if id > 0 then
			if bsData[id] == 1 then			 --0未领取 1可以领取 2已领取
				local msg = "mobai:award:"..id;
				_G.print(msg);
				_G.CPacketManager:sendC2SCmd(msg);
				_G.SuperTools():showDamper_Net(true);
				bsIcon[id]:loadTextureNormal(baoxiang_open[id]);
				bsIcon[id]:loadTexturePressed(baoxiang_open[id])				
			elseif bsData[id] == 0 then
				local content = _G.TextManager():getText("cannotTake")
				_G.UIManager():FireEvent3s(_G.UE_SHOW, content, "", "", "tanchukuang");
			elseif bsData[id] == 2 then
				
				local content = _G.TextManager():getText("Taked") 
				_G.UIManager():FireEvent3s(_G.UE_SHOW, content, "", "", "tanchukuang");
			end
		end
	end
end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	--_sender 对应list , _touchSender 对应点中的控件 

end
function redPoint_Update()
		if ismobai == 0 or baoxiang[1]["isget"] == 1 or baoxiang[2]["isget"] == 1 or baoxiang[3]["isget"] == 1 or baoxiang[4]["isget"] == 1 or baoxiang[5]["isget"] == 1 then
			_G.UIManager():FireEvent2f(_G.UE_REAPOINT_UPDATE, 27, 1, "main"); 
		else
			_G.UIManager():FireEvent2f(_G.UE_REAPOINT_UPDATE, 27, 0, "main"); 
		end	
end		
