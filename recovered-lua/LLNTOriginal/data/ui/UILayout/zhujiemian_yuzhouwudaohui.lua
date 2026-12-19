local lianSheng_num = nil
local paiming_num = nil
local currentGuan = 0
local curHero_tab = {}
function init()
	local rootNode = this:getLayout();
	yzwdh_displayHero = _G.CTypeCast:findLayout(rootNode, "yzwdh_displayHero");
	yzwdh_pangming_list = _G.CTypeCast:findListView(rootNode, "yzwdh_pangming_list")
	local layer = _G.UIManager():getUIViewByName("Item_yuzhouwudaohui_paiming"):getLayout():findChildByName("itemLayout");
	paimingItemLayout = _G.CTypeCast:cast_Layout(layer);
	
	local Msglayer = _G.UIManager():getUIViewByName("Item_yuzhouwudaohui"):getLayout():findChildByName("itemLayout");
	MsgItemLayout = _G.CTypeCast:cast_Layout(Msglayer);
	Msg_pageView = _G.CTypeCast:findPageView(rootNode, "Msg_pageView");
	Msg_pageView:setCustomScrollThreshold(0.1);
	--_G.SuperTools():removeAllSpine(yzwdh_displayHero);
	--_G.SuperTools():displaySpine(yzwdh_displayHero, ""..1054, "idle", 1.0);
	
	local lianSheng_tips = _G.CTypeCast:findText(rootNode,"lianSheng_tips")
	lianSheng_num = _G.CTypeCast:findText(rootNode,"lianSheng_num")
	local paiming_tips = _G.CTypeCast:findText(rootNode,"paiming_tips")
	paiming_num = _G.CTypeCast:findText(rootNode,"paiming_num")
	local list_paiming = _G.CTypeCast:findText(rootNode,"list_paiming")
	local list_playName = _G.CTypeCast:findText(rootNode,"list_playName")
	local list_zhanli = _G.CTypeCast:findText(rootNode,"list_zhanli")
	local yzwdh_shop_txt = _G.CTypeCast:findText(rootNode,"yzwdh_shop_txt")
	
	yzwdh_shop_txt:setText(_G.TextManager():getText("yzwdh_duihuanshangdian"))
	lianSheng_tips:setText(_G.TextManager():getText("yzwdh_paihangbang_1"))
	paiming_tips:setText(_G.TextManager():getText("yzwdh_paihangbang_2"))
	list_paiming:setText(_G.TextManager():getText("yzwdh_paihangbang_5"))
	list_playName:setText(_G.TextManager():getText("yzwdh_paihangbang_3"))
	list_zhanli:setText(_G.TextManager():getText("yzwdh_paihangbang_4"))
	
	
	for i = 1, 5 do
		curHero_tab[i] = {}
		curHero_tab[i].panel= _G.CTypeCast:findLayout(rootNode, "yzwhd_heroPanel_"..i)
		curHero_tab[i].bg= _G.CTypeCast:findImageView(rootNode, "yzwhd_hero_bg_"..i)
		curHero_tab[i].image= _G.CTypeCast:findImageView(rootNode, "yzwhd_hero_image_"..i)
		curHero_tab[i].frame= _G.CTypeCast:findImageView(rootNode, "yzwhd_hero_frame_"..i)
		curHero_tab[i].hp= _G.CTypeCast:findLoadingBar(rootNode, "yzwhd_hero_hp_"..i)

	end
	
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)
	if _ue == _G.UE_SHOW then
		this:show()
		_G.sendC2SCmd("pvp:universePvp:openUi");
		_G.SuperTools():showDamper_Net(true)
	end
end

function onLoadJson(_result, _jsonString)
	if(_jsonString == nil) then
		return;
	end
	_G.print("yuzhouwudaohui jsonString:" .. _jsonString);
	local content = _G.cjson.decode(_jsonString);
	local curType = content["t"]
	if curType == 0 then
		setPaiHangPang(content)
	elseif curType == 1 then
		setMsgPageView(content)
	end
	_G.battle_setFightType(13);
end

function onClick(_sender)
	local name = _sender:getName();
	_G.print("yzwdh_btn_name:"..name)
	if name == "yzwdh_back" then
		_G.SuperTools():removeAllSpine(yzwdh_displayHero);
		this:hide()
		_G.UIManager():FireEvent(_G.UE_SHOW, "fuben_zhujiemian");
	elseif name == "yzwdh_help" then
		_G.UIManager():FireEvent1s(_G.UE_SHOW, "yuzhouwudaohui", "tanchu_zuiqiangwangzhe_guizeshuoming");
	elseif _G.string.find(name, "reward_bg_") ~= nil then
		local index = _G.string.sub(name, -1);
		_G.print("reward_bg_index:"..index)
	elseif _G.string.find(name, "enemy_hero_bg_") ~= nil then
		local index = _G.string.sub(name, -1);
		_G.print("enemy_hero_bg_index:"..index)
		local heroId =_sender:getUserString("heroId")
		_G.print("enemy_hero_bg_heroId:"..heroId)
		showSpine(heroId)
	elseif name == "Team_Btn" then
		_G.UIManager():getUIViewByName("yingxiong_xiangqing"):setUserString("SrcUIName", this:getName());
		_G.UIManager():FireEvent1s(_G.UE_SHOW, "yzwdh","yingxiong_xiangqing");
	elseif name == "Challege_Btn" then
		local isOk, fightList = _G.getHeroList();
		if(isOk == true) then
			local currentIndex = currentGuan + 1
			_G.sendC2SCmd("pvp:universePvp:fight:" ..currentIndex.. ":" .. fightList);
			_G.UIManager():addFightHideUI("zhujiemian_yuzhouwudaohui");
			_G.UIManager():addFightHideUI("fuben_zhujiemian");
		end
	elseif name == "shopBtn" then
		_G.UIManager():FireEvent1f(_G.UE_SHOW, 12,"zhujiemian_shangdian");
	end
	
end

function PageView_OnTouch(_sender)
	local currentIndex = Msg_pageView:getCurPageIndex()
	if currentGuan == currentIndex then
		return
	end
	currentGuan = currentIndex
	local pageWidget =_sender:getPage(currentGuan)
	_sender = _G.CTypeCast:cast_PageView(_sender);
	local enemy_hero_bg_1 = _G.CTypeCast:findLayout(pageWidget,"enemy_hero_bg_1")
	local heroId = enemy_hero_bg_1:getUserString("heroId")
	showSpine(heroId)
end

function setMsgPageView(_content)
	Msg_pageView:removeAllPages()
	local pkList = _content["pkList"]
	
	for k,v in _G.pairs(pkList) do
		local newMsg = MsgItemLayout:clone()
		newMsg = _G.CTypeCast:cast_Layout(newMsg);
		Msg_pageView:addPage(newMsg)
		setEnemyHero(newMsg,k,v)
		setReward(newMsg)
	end
	Msg_pageView:setCurPageIndex(currentGuan)
	
end

function setEnemyHero(_itemLayout,index,_list)
	local pkCount = _list["pkCount"]
	local change_times = _G.CTypeCast:findText(_itemLayout,"change_times")
	--change_times:setText(pkCount.." / 1")
	change_times:setText(_G.TextManager():getText2("yzwdh_dangqianguanqia",""..index))
	local enemy_name = _G.CTypeCast:findText(_itemLayout, "enemy_name")
	local enemy_txKuang = _G.CTypeCast:findImageView(_itemLayout, "enemy_txKuang")
	local enemy_tx = _G.CTypeCast:findImageView(_itemLayout, "enemy_tx")
	
	local name = _list["name"]
	local icon = _list["icon"]
	local iconFrame = _list["iconFrame"]	
	enemy_name:setText(name)
	enemy_txKuang:loadTexture(iconFrame)
	enemy_tx:loadTexture(icon)
	
	local heros = _list["heros"]
	local enemy_hero_tab = {}
	for i = 1,5 do
		
		enemy_hero_tab[i]= {}
		enemy_hero_tab[i].bg = _G.CTypeCast:findLayout(_itemLayout, "enemy_hero_bg_"..i);
		enemy_hero_tab[i].kuang_bg = _G.CTypeCast:findImageView(_itemLayout, "enemy_hero_kuang_bg_"..i);
		enemy_hero_tab[i].kuang = _G.CTypeCast:findImageView(_itemLayout, "enemy_hero_kuang_"..i);
		enemy_hero_tab[i].tx = _G.CTypeCast:findImageView(_itemLayout, "enemy_hero_tx_"..i);
		
		enemy_hero_tab[i].bg:setVisible(false)
	end
	for i,v in _G.pairs(heros) do
		local heroId = v["heroId"]
		local heroHead = v["heroHead"]
		local starLv = v["star"]
		

		local heroData = _G.HeroTable():getItemById(heroId)
		local photoId =  heroData.photoId;
		local spineId = heroData.cardSpineId;
		if index == currentGuan + 1 and i == 1 then
			showSpine(heroId)
		end
		enemy_hero_tab[i].bg:setUserString("heroId",heroId)
		enemy_hero_tab[i].bg:setVisible(true)
		enemy_hero_tab[i].kuang:loadTexture(_G.getPinjieColor(starLv));
		enemy_hero_tab[i].kuang_bg:loadTexture(_G.getPinjieBackground(starLv));
		enemy_hero_tab[i].tx:loadTexture(heroHead);
	end
	
end

function setReward(_itemLayout)
	local reward_tab = {}
	for i = 1 , 5 do
		reward_tab[i]= {}
		reward_tab[i].bg = _G.CTypeCast:findLayout(_itemLayout, "reward_bg_"..i);
		reward_tab[i].kuang_bg = _G.CTypeCast:findImageView(_itemLayout, "reward_kuang_bg_"..i);
		reward_tab[i].kuang = _G.CTypeCast:findImageView(_itemLayout, "reward_kuang_"..i);
		reward_tab[i].tx = _G.CTypeCast:findImageView(_itemLayout, "reward_tx_"..i);
		reward_tab[i].bg:setVisible(false)
	end
	for i = 1, 1 do
		reward_tab[i].bg:setVisible(true)
		reward_tab[i].kuang:loadTexture(_G.getPinjieColor(7));
		reward_tab[i].kuang_bg:loadTexture(_G.getPinjieBackground(7));
		reward_tab[i].tx:loadTexture(30046);
	end
end

function setPaiHangPang(_content)
	yzwdh_pangming_list:removeAllItems(); -- 清除数据
	
	local myRank = _content["myRank"]
	local winCount = _content["winCount"]
	currentGuan =_content["currentGuan"]
	local allRank = _content["allRank"]
	
	local heros = _content["heros"]
	
	if winCount < 0 then
		winCount = 0
	end
	
	paiming_num:setText(""..myRank)
	lianSheng_num:setText(""..winCount)
	
 	for k,v in _G.pairs(allRank) do
 		local newLayout = paimingItemLayout:clone();
--		local size = yzwdh_pangming_list:getSize();
--		newLayout:setSize(size.width,40)
		yzwdh_pangming_list:pushBackCustomItem(newLayout);
		paiming_item_rank = _G.CTypeCast:findText(newLayout, "paiming_item_rank");
		paiming_item_score = _G.CTypeCast:findText(newLayout, "paiming_item_score");
		paiming_item_name = _G.CTypeCast:findText(newLayout, "paiming_item_name");

 		local rank = v["rank"]
 		local name = v["name"]
 		local score = v["gsPoint"]
		
		paiming_item_rank:setString(rank)
		paiming_item_score:setString(score)
		paiming_item_name:setString(name)
		
 	end

	for i = 1, 5 do
		curHero_tab[i].panel:setVisible(false)
	end
	
	for k,v in _G.pairs(heros) do
		curHero_tab[k].panel:setVisible(true)
		
		local heroHead = v["heroHead"]
		local star = v["star"]
		local maxHp = _G.tonumber(""..v["maxHp"])
		local currentHp = v["currentHp"]
		local heroId = v["heroId"]
		
		_G.print("maxHp:"..maxHp)
		_G.print("currentHp:"..currentHp)
		
		curHero_tab[k].bg:loadTexture(_G.getPinjieBackground(star));
		curHero_tab[k].frame:loadTexture(_G.getPinjieColor(star));
		curHero_tab[k].image:loadTexture(heroHead);
		if currentHp == -1 then
			curHero_tab[k].hp:setPercent(100)
		else
			curHero_tab[k].hp:setPercent(currentHp*100/maxHp)
		end
		if currentHp == 0 then
			curHero_tab[k].panel:setColor(_G.Color3B.GRAY)
		else
			curHero_tab[k].panel:setColor(_G.Color3B.WHITE)
		end
	end
end

function showSpine(_heroId)
	local heroData = _G.HeroTable():getItemById(_heroId)
	local photoId =  heroData.photoId;
	local animationId = heroData.animationId;
	_G.SuperTools():removeAllSpine(yzwdh_displayHero);
	_G.SuperTools():displaySpine(yzwdh_displayHero, ""..animationId, "idle", 1.0);
end