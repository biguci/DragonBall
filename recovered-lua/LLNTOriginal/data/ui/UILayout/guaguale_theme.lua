local hero_page = nil
local mHeroItemLayout = nil

local mCurHeroIndex = 0
local itemNum
local isFirstOpen = 0
local gemprice

local curHero = -1;
local curPage = 1;
local heroTab = {}
local lastPageIndex = 0;

function init()
	local rootNode = this:getLayout();
	
	hero_page = _G.CTypeCast:findPageView(rootNode, "hero_page");
	hero_page:setCustomScrollThreshold(0.1);

	local layer = _G.UIManager():getUIViewByName("Item_guaguale_page"):getLayout():findChildByName("itemLayout");
	mHeroItemLayout = _G.CTypeCast:cast_Layout(layer);

	gemprice = _G.CTypeCast:findText(rootNode, "gemprice");
	local txttip = _G.CTypeCast:findText(rootNode, "txttip");
	txttip:setString(_G.TextManager():getText("guaguale_zhuti"));

	local txt_diamond = _G.CTypeCast:findText(rootNode, "txt_diamond");
	local txt_money = _G.CTypeCast:findText(rootNode, "txt_money");

	txt_diamond:setString(_G.UserManager():getRmb())
	txt_money:setString(_G.num_length_ctrl(_G.UserManager():getMoney()))
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)
	if _ue == _G.UE_SHOW then
		_G.UIManager():FireEvent(_G.UE_HIDE,"guaguale_play");
		_G.sendC2SCmd("ccl:openUi");
		curHero = 0;
	elseif _ue == _G.UE_HIDE then
		this:hide();
	end
end

function onLoadJson(_result, _jsonString)
	if(_jsonString == nil) then
		return;
	end
	_G.print("guaguale  theme : ".._jsonString)
	local content = _G.cjson.decode(_jsonString);
	isFirstOpen = content.isFirstOpen
	_G.UIManager():FireEvent(_G.UE_HIDE,"guaguale_play");
	if content.changeThemeRmbCost < 1 then
		gemprice:setString(_G.TextManager():getText("free"))
	else
		gemprice:setString(content.changeThemeRmbCost)
	end
	
	local mod = _G.math.mod(#content.themeIds, 2)
	if mod == 0 then
		curPage = #content.themeIds/2
	else
		curPage = (#content.themeIds+1)/2
	end

	heroTab = content.themeIds
	initData(content.themeIds)
	this:show();
end

function initData(data)
	hero_page:removeAllPages();

	for i=0,#heroTab-1 do 
		local newLayout = mHeroItemLayout:clone();
		newLayout = _G.CTypeCast:cast_Layout(newLayout);
		hero_page:addPage(newLayout);
		dealWithItem(i);	
	end	
	hero_page:setCurPageIndex(curPage-1);
end

function dealWithItem(_index)
	local item = hero_page:getPage(_index);
	if(item == nil) then
		return;
	end

	local hero_spine = _G.CTypeCast:findLayout(item, "hero_spine");
	local heroData = _G.HeroTable():getItemById(heroTab[_index+1]["heroId"]);
	local animationId = heroData.cardSpineId;
	if _index == curPage-1 then
		_G.SuperTools():displaySpine(hero_spine, ""..animationId,"action0", 0.5);
		item:setScale(1.0)
		lastPageIndex = _index;
	else
		_G.SuperTools():displaySpine(hero_spine, ""..animationId,"",0.3);
		item:setScale(0.7)
	end	

	local heroName = _G.CTypeCast:findText(item, "hero_name");
	heroName:setString(heroData.name)

	local ballTB = {}
	for i=1,7 do
		ballTB[i] = _G.CTypeCast:findImageView(item, "ball"..i);
	end
	_G.setBallStar2(ballTB, heroData.defaultStar);
end

function onClick(_sender)
	local name = _sender:getName();
	if name == "btn_back" then
		local srcUIName = this:getUserString("SrcUIName", true);
		_G.UIManager():FireEvent(_G.UE_SHOW, srcUIName);
		this:hide();
	elseif name == "btn_choose" then
		_G.sendC2SCmd("ccl:chooseTheme:"..curPage);
	elseif name == "help_btn" then
		_G.UIManager():FireEvent1s(_G.UE_SHOW, "guaguale", "tanchu_zuiqiangwangzhe_guizeshuoming");
	elseif name == "zuanshiBtn" then
		_G.UIManager():getUIViewByName("chongzhi"):setUserString("SrcUIName", this:getName());
		_G.UIManager():FireEvent(_G.UE_SHOW, "chongzhi");
	elseif name == "moneyBtn" then
		_G.UIManager():getUIViewByName("dianjinshou"):setUserString("SrcUIName", this:getName());						
		_G.UIManager():FireEvent(_G.UE_SHOW, "dianjinshou");
	end
end

function PageView_OnTouch(_sender)
	local name = _sender:getName();
	_sender = _G.CTypeCast:cast_PageView(_sender);
	curPage = _sender:getCurPageIndex()+1;
	local item = nil;
	local scale = 1.0;
	local color = _G.Color3B.WHITE;
	for i=0, #heroTab-1 do
		item = _sender:getPage(i);
		local hero_spine = _G.CTypeCast:findLayout(item, "hero_spine");
		if(i == _sender:getCurPageIndex()) then		
			local heroData = _G.HeroTable():getItemById(heroTab[i+1]["heroId"]);
			local animationId = heroData.cardSpineId;
			if _sender:getCurPageIndex() ~= lastPageIndex then
				_G.SuperTools():removeAllSpine(hero_spine);
				_G.SuperTools():displaySpine(hero_spine, ""..animationId,"action0", 0.5);
			end
			scale = 1.0;
			color = _G.Color3B.WHITE;
			if(item ~= nil) then
				item:setScale(scale);

			end
			hero_page:setCurPageIndex(i)
		elseif(i == lastPageIndex) then
			_G.SuperTools():removeAllSpine(hero_spine);
			local heroData = _G.HeroTable():getItemById(heroTab[i+1]["heroId"]);
			local animationId = heroData.cardSpineId;
			_G.SuperTools():displaySpine(hero_spine, ""..animationId,"idle", 0.3);
			scale = 0.7;
			color = _G.Color3B.GRAY;
			if(item ~= nil) then
				item:setScale(scale);
			end
		end
	end

	lastPageIndex = _sender:getCurPageIndex();
end


