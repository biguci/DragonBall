local mHeroPanelArry = {};
local mHeroIconArry = {};
local mHeroBgArry = {};
local mHeroKuangArry = {};
local mHeroArry = {};
local mHeroHpPanel = {};
local mHeroHp = {};
local mUuId = nil;
local mRank = nil;
local mFrom = 0; --0 武道会 1 竞技场 
local mId = 0;  --保存uuid或者rank值

local rootNode;
local team_gsPanel
local team_playerZongzhanli
local team_tong
local team_tongName
local team_playerName
local team_playerTxKuang
local team_playerIcon
local team_playerLv
local team_server
local team_serverName



function init()
	rootNode = this:getLayout();
	mHeroPanelArry[1] = _G.CTypeCast:findButton(rootNode, "team_hero_1");
	mHeroPanelArry[2] = _G.CTypeCast:findButton(rootNode, "team_hero_2");
	mHeroPanelArry[3] = _G.CTypeCast:findButton(rootNode, "team_hero_3");
	mHeroPanelArry[4] = _G.CTypeCast:findButton(rootNode, "team_hero_4");
	mHeroPanelArry[5] = _G.CTypeCast:findButton(rootNode, "team_hero_5");

	mHeroIconArry[1] =  _G.CTypeCast:findImageView(rootNode, "team_heroIcon_1");
	mHeroIconArry[2] =  _G.CTypeCast:findImageView(rootNode, "team_heroIcon_2");
	mHeroIconArry[3] =  _G.CTypeCast:findImageView(rootNode, "team_heroIcon_3");
	mHeroIconArry[4] =  _G.CTypeCast:findImageView(rootNode, "team_heroIcon_4");
	mHeroIconArry[5] =  _G.CTypeCast:findImageView(rootNode, "team_heroIcon_5");

	mHeroBgArry[1] =  _G.CTypeCast:findImageView(rootNode, "team_heroBg_1");
	mHeroBgArry[2] =  _G.CTypeCast:findImageView(rootNode, "team_heroBg_2");
	mHeroBgArry[3] =  _G.CTypeCast:findImageView(rootNode, "team_heroBg_3");
	mHeroBgArry[4] =  _G.CTypeCast:findImageView(rootNode, "team_heroBg_4");
	mHeroBgArry[5] =  _G.CTypeCast:findImageView(rootNode, "team_heroBg_5");

	mHeroKuangArry[1] =  _G.CTypeCast:findImageView(rootNode, "team_heroKuang_1");
	mHeroKuangArry[2] =  _G.CTypeCast:findImageView(rootNode, "team_heroKuang_2");
	mHeroKuangArry[3] =  _G.CTypeCast:findImageView(rootNode, "team_heroKuang_3");
	mHeroKuangArry[4] =  _G.CTypeCast:findImageView(rootNode, "team_heroKuang_4");
	mHeroKuangArry[5] =  _G.CTypeCast:findImageView(rootNode, "team_heroKuang_5");

	mHeroHpPanel[1] =  _G.CTypeCast:findImageView(rootNode, "team_hpPanel_1");
	mHeroHpPanel[2] =  _G.CTypeCast:findImageView(rootNode, "team_hpPanel_2");
	mHeroHpPanel[3] =  _G.CTypeCast:findImageView(rootNode, "team_hpPanel_3");
	mHeroHpPanel[4] =  _G.CTypeCast:findImageView(rootNode, "team_hpPanel_4");
	mHeroHpPanel[5] =  _G.CTypeCast:findImageView(rootNode, "team_hpPanel_5");

	mHeroHp[1] =  _G.CTypeCast:findLoadingBar(rootNode, "team_hp_1");
	mHeroHp[2] =  _G.CTypeCast:findLoadingBar(rootNode, "team_hp_2");
	mHeroHp[3] =  _G.CTypeCast:findLoadingBar(rootNode, "team_hp_3");
	mHeroHp[4] =  _G.CTypeCast:findLoadingBar(rootNode, "team_hp_4");
	mHeroHp[5] =  _G.CTypeCast:findLoadingBar(rootNode, "team_hp_5");

	team_gsPanel =  _G.CTypeCast:findImageView(rootNode, "team_gsPanel");
	team_playerZongzhanli =  _G.CTypeCast:findText(rootNode, "team_playerZongzhanli");
	team_tong =  _G.CTypeCast:findText(rootNode, "team_tong");
	team_tongName =  _G.CTypeCast:findText(rootNode, "team_tongName");
	team_server = _G.CTypeCast:findText(rootNode, "team_server");
	team_serverName = _G.CTypeCast:findText(rootNode, "team_serverName");
	team_playerName =  _G.CTypeCast:findText(rootNode, "team_playerName");
	team_playerTxKuang =  _G.CTypeCast:findImageView(rootNode, "team_playerTxKuang");
	team_playerIcon =  _G.CTypeCast:findImageView(rootNode, "team_playerIcon");
	team_playerLv =  _G.CTypeCast:findTextBMFont(rootNode, "team_playerLv");

	team_info_txt = _G.CTypeCast:findText(rootNode, "team_info_txt");
	team_power = _G.CTypeCast:findText(rootNode, "team_power");

	team_info_txt:setString(_G.TextManager():getText("team_info"))
	team_power:setString(_G.TextManager():getText("team_power"))
	team_tong:setString(_G.TextManager():getText("team_tong"))
	team_server:setString(_G.TextManager():getText("server4")) --服务区

	
	
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)
	if(_ue == _G.UE_SHOW) then
		if(_arg0 == nil or _arg1 == nil) then return end  --sbk 用
		initData(_arg0, _arg1);

		this:show();
	elseif(_ue == _G.UE_HIDE) then
		this:hide();
	end
end

function onLoadJson(_result, _jsonString)
	_G.print("===================zuiqiangzhanshi paihangbang loadjson===========")
	if(_jsonString == nil) then
		return;
	end

	_G.print("jsonString:" .. _jsonString);
	
	local content = _G.cjson.decode(_jsonString);

	for i=1, 5 do  --沙巴克专用，其他情况隐藏
		mHeroHpPanel[i]:setVisible(false);
	end
	team_gsPanel:setVisible(true);
	team_tong:setVisible(true);
	team_tongName:setVisible(true);
	team_server:setVisible(false);
	team_serverName:setVisible(false);

	mUuId = content["uuid"];  --武道会uuid为string  竞技场rank为int
	mRank = content["rank"];
	mFrom = _G.tonumber(content["from"]); --0:武道会用uuid  1:跨服竞技场用rank
	if(mFrom == 0 and mUuId ~= nil) then
		mId = mUuId;
	elseif(mFrom == 1 and mRank ~= nil) then
		mId = mRank;
	else
		_G.print("error!!!!don't have thip type or value is nil!");
	end

	local playerIconId = _G.tonumber(content["icon"]);
	if(playerIconId < 7000) then 
		playerIconId = 7507;
	end
	local playerName = content["name"];
	local zongzhanli = content["gs"];
	local playerLv = content["lv"];
	local tongName = content["tongName"];
	local txKuang = _G.tonumber(content["iconFrame"]);
	if(txKuang < 5000) then
		txKuang = 5029;
	end
	

	team_playerIcon:loadTexture(playerIconId);
	if(playerName == "") then
		playerName = "Chưa đặt tên";
	end
	team_playerName:setString(playerName);
	--team_playerIconBg:loadTexture();
	team_playerZongzhanli:setString(zongzhanli);
	team_playerLv:setString("LV" .. playerLv);
	--if(from == 0) then --武道会显示联盟，竞技场不显示联盟  //改了，都要
		team_tongName:setVisible(true);
		team_tong:setVisible(true);
		if(tongName == "" or tongName == nil) then
			tongName = _G.TextManager():getText("none");
			team_tongName:setTextColor(_G.Color4B.GRAY);
		else
			team_tongName:setTextColor(_G.Color4B.GREEN);
		end
		team_tongName:setString(tongName);
	--else
	--	team_tongName:setVisible(false);
	--	team_tong:setVisible(false);
	--end

	team_playerTxKuang:loadTexture(txKuang);

	local mHeroArry = content["heros"];
	for i=1, 5 do
		if(i <= #mHeroArry) then
			mHeroPanelArry[i]:setVisible(true);
			local info = mHeroArry[i];
			local heroId = info["heroId"];
			local star = info["star"];
			local skinId = info["skinId"];

			local heroData = _G.HeroTable():getItemById(heroId);   --local photoId = dataMgr:getHeroData(heroId):getPhotoId(skinId); --涉及换皮肤
			local photoId = 7500;
			if(heroData ~= nil) then
				photoId = heroData.photoId;
			end
			local frameIcon = _G.getPinjieColor(star);
			local bgId = _G.getPinjieBackground(star);
			mHeroIconArry[i]:loadTexture(photoId);
			mHeroKuangArry[i]:loadTexture(frameIcon);
			mHeroBgArry[i]:loadTexture(bgId);
		else
			mHeroPanelArry[i]:setVisible(false);
		end
	end

	this:show();
end

function onClick(_sender)
	local name = _sender:getName();
	_G.print("btn name:" .. name);
	if(name == "btn_back") then
		this:close();
		--if(wudaohui ) then 0  elseif(kuafu) then 1
	elseif(name == "team_hero_1") then
		_G.UIManager():FireEvent1s2f(_G.UE_SHOW2, mId, mFrom, 1, "yingxiong_chakanbieren");  --uuid/排名 类型(源界面)  索引  
	elseif(name == "team_hero_2") then
		_G.UIManager():FireEvent1s2f(_G.UE_SHOW2, mId, mFrom, 2, "yingxiong_chakanbieren");  --当mFrom == 2 如何处理
	elseif(name == "team_hero_3") then
		_G.UIManager():FireEvent1s2f(_G.UE_SHOW2, mId, mFrom, 3, "yingxiong_chakanbieren");
	elseif(name == "team_hero_4") then
		_G.UIManager():FireEvent1s2f(_G.UE_SHOW2, mId, mFrom, 4, "yingxiong_chakanbieren");
	elseif(name == "team_hero_5") then
		_G.UIManager():FireEvent1s2f(_G.UE_SHOW2, mId, mFrom, 5, "yingxiong_chakanbieren");
	end
end

function exit()

end

function initData(_heroStr, _heroJson)   --sbk json是客户端拼的
	--deal with _heroStr
	local tab = _G.split(_heroStr,"_");
	local occupierId = tab[1];
	local pointId = tab[2];
	
	team_playerName:setString(tab[3]);
	team_playerLv:setString("LV"..tab[6]);
	
	team_playerIcon:loadTexture(tab[4]);
	team_playerTxKuang:loadTexture(tab[5]);
	local tongName = tab[7]
	--team_tongName:setString(tab[7]);
	team_serverName:setString(tab[8]);

	mId = pointId .. "#" .. occupierId;
	mFrom = 2;

	--deal with _heroJson
	for i=1,5 do
		mHeroHpPanel[i]:setVisible(true);
	end
	team_gsPanel:setVisible(false);  --沙巴克不显示的东西
	team_server:setVisible(true);
	team_serverName:setVisible(true);
	team_tong:setVisible(true);
	team_tongName:setVisible(true);
	if(tongName == "" or tongName == nil) then
		tongName = _G.TextManager():getText("none");
		team_tongName:setTextColor(_G.Color4B.GRAY);
	else
		team_tongName:setTextColor(_G.Color4B.GREEN);
	end
	team_tongName:setString(tongName)


	local content = _G.cjson.decode(_heroJson);

	local heros = content["heros"];
	local index = 1;
	for k,v in _G.pairs(heros) do			
		local tpId = v["tpId"];
		local star = v["star"];
		local skinId = v["skinId"];
		local maxHp = v["maxHp"];
		local currentHp = v["currentHp"];
				
		local heroData = _G.HeroTable():getItemById(tpId);
		local photoId = heroData.photoId;
		local kuangIcon = _G.getPinjieColor(star)
		local bgId = _G.getPinjieBackground(star);
		
		mHeroPanelArry[k]:setVisible(true);
		mHeroIconArry[k]:loadTexture(photoId);
		mHeroKuangArry[k]:loadTexture(kuangIcon);
		mHeroBgArry[k]:loadTexture(bgId);
				
		if currentHp+0 <= 0 then
			mHeroHp[k]:setPercent(0);
			_G.SuperTools():batchSetColor(mHeroPanelArry[k],  _G.Color3B.GRAY);		
		else	
			mHeroHp[k]:setPercent(currentHp / maxHp * 100);
			_G.SuperTools():batchSetColor(mHeroPanelArry[k],  _G.Color3B.WHITE);
		end	
				
		index = index + 1;
	end
	
	for k=index,5 do 
		mHeroPanelArry[k]:setVisible(false);		
	end
end