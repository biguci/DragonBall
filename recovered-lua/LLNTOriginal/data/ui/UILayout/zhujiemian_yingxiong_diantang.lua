
local yxdt_back_Btn = nil;
local yxdt_rule_Btn = nil;
local sweep_all_Btn = nil;
local sweep_Btn = nil;
local hero_page = nil;
local lastPageIndex = 0;
local heroTab = {};
local HeroId = nil;
local mtype = nil;
local curPage = 1;
local myLv = 0;
local curHero = -1;
function init()
	local rootNode = this:getLayout();
	yxdt_back_Btn =  _G.CTypeCast:findButton(rootNode, "yxdt_back_Btn");
	yxdt_rule_Btn = _G.CTypeCast:findButton(rootNode, "yxdt_rule_Btn");
	sweep_all_Btn = _G.CTypeCast:findButton(rootNode, "sweep_all_Btn");
	sweep_Btn = _G.CTypeCast:findButton(rootNode, "sweep_Btn");
	hero_page = _G.CTypeCast:findPageView(rootNode, "hero_page");

	local layer = _G.UIManager():getUIViewByName("Item_yingxiong_diantang"):getLayout():findChildByName("itemLayout");
	heroItemLayout = _G.CTypeCast:cast_Layout(layer);

	hero_page:setCustomScrollThreshold(0.1);

end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)

	if _ue == _G.UE_SHOW then
		if _arg0 ~= nil then
			curHero = _arg0;
		end	
		_G.sendC2SCmd("yxdt:openMainUi");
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
	myLv = _G.UserManager():getLevel();
	local content = _G.cjson.decode(_jsonString);
	mtype = content["type"];
	heroTab = content["heros"]
	_G.table.sort(heroTab,hero_sort);

	initHeroData();

	local srcUIName = this:getUserString("SrcUIName");
	if(srcUIName ~= "") then
		_G.UIManager():FireEvent(_G.UE_HIDE, srcUIName);
	else
		_G.UIManager():FireEvent(_G.UE_HIDE, "main");
	end
end

function onClick(_sender)
	local name = _sender:getName();
	if name == "yxdt_back_Btn" then
		local srcUIName = this:getUserString("SrcUIName", true);
		_G.print("srcUIName:" .. srcUIName);
		if srcUIName == "Item_yunyinghuodong_guaguale" then 
			_G.UIManager():FireEvent1f(_G.UE_SHOW, _G.YUNYINGHUODONG_GUAGUALEPOS, "huodong_yunyinghuodong");
		elseif(srcUIName ~= "") then		
			_G.UIManager():FireEvent(_G.UE_SHOW, srcUIName);
		else
			_G.UIManager():FireEvent(_G.UE_SHOW, "main");
		end
		hero_page:removeAllPages();
		curHero = -1;
		this:close();
	elseif name == "yxdt_rule_Btn" then
		_G.UIManager():FireEvent1s(_G.UE_SHOW,"yingxiongdiantang","tanchu_zuiqiangwangzhe_guizeshuoming");
	elseif name == "sweep_all_Btn" then
		_G.sendC2SCmd("yxdt:breakFightAll");
	elseif name == "sweep_Btn" then 
		local index = hero_page:getCurPageIndex();
		local heroId = heroTab[index+1]["hId"]
		_G.print("=============="..heroId)
		_G.sendC2SCmd("yxdt:breakFight:"..heroId)
	elseif name == "select_hero_Btn" then
		selecthero_Btn_onClick(_sender);
	end	
end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	--_sender 对应list , _touchSender 对应点中的控件 

end
function selecthero_Btn_onClick(_sender)
	local index = _sender:getUserString("id");
	_G.print("................."..index)
	index = _G.tonumber(index);
	local curIndex = hero_page:getCurPageIndex();
	_G.print("index:" .. index .. ";curIndex:" .. curIndex);
	if(index == curIndex) then
		local openLv = _G.HeroPalaceTable():getItemById(heroTab[index+1]["hId"]).lv;
		if openLv>myLv then
			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText2("Tips",openLv), "", "", "tanchukuang");
			return;
		end	
		local item = hero_page:getPage(index); 
		_G.UIManager():FireEvent(_G.UE_SHOW, "yingxiong_diantang_nandu");
		HeroId = heroTab[index+1]["hId"];
		local msg = "yxdt:openGuanUi:"..heroTab[index+1]["hId"]
		_G.print(msg)
		_G.sendC2SCmd(msg);
	else
		_G.print("scroll to ..."..index)
		hero_page:scrollToPage(index);  
	end
end	

function initHeroData()
	hero_page:removeAllPages();
	local srcUIName = this:getUserString("SrcUIName");
	_G.print("curHero...................."..curHero)
	if curHero == -1 then
		if (srcUIName == "fuben_zhujiemian" or srcUIName == "jiangli") and (mtype == 0) then
			for i=0,#heroTab-1 do 
				if heroTab[i+1]["num"] ~= 0 then
					curPage = i;
					_G.print("curPage1...................."..curPage)
					break;
				end	
			end	
		end	
	else
		for i=0,#heroTab-1 do 
			if heroTab[i+1]["hId"] == curHero then
				curPage = i;
				_G.print("curPage2...................."..curPage)
				break;
			end	
		end	
	end	
	for i=0,#heroTab-1 do 
		local newLayout = heroItemLayout:clone();
		newLayout = _G.CTypeCast:cast_Layout(newLayout);
		local heroBtn = _G.CTypeCast:findButton(newLayout, "select_hero_Btn");
		heroBtn:setUserString("id", i);
		hero_page:addPage(newLayout);
		dealWithItem(i);	
	end	
	hero_page:setCurPageIndex(curPage);

	_G.battle_setFightType(12);
	if mtype == 1 then
		return;
	end	
	this:show();
end	

function dealWithItem(_index)
	local item = hero_page:getPage(_index);
	if(item == nil) then
		return;
	end
	local hero_spine = _G.CTypeCast:findImageView(item, "hero_spine");
	local hero_sortId = _G.CTypeCast:findText(item, "hero_sortId");
	local hero_name = _G.CTypeCast:findText(item, "hero_name");
	local challenge_count = _G.CTypeCast:findText(item, "challenge_count");
	local left_count_txt = _G.CTypeCast:findText(item, "left_count_txt");
	local item_bg = {};
	local item_frame = {};
	local item_icon = {};
	for i=1,2 do
		item_bg[i] = _G.CTypeCast:findImageView(item, "item_bg"..i);
		item_frame[i] = _G.CTypeCast:findImageView(item, "item_frame"..i);
		item_icon[i] = _G.CTypeCast:findImageView(item, "item_icon"..i);
	end	
	local ball = {};
	for i=1,7 do 
		ball[i] = _G.CTypeCast:findImageView(item, "ball"..i);
	end	
	local limit = heroTab[_index+1]["limit"]
	local num =  heroTab[_index+1]["num"]
	local herodata = _G.HeroTable():getItemById(heroTab[_index+1]["hId"]);
	local herostar = herodata.defaultStar;
	local heroname = dealwithName(herodata.name);
	local animationId = herodata.cardSpineId;
	local awardstr = _G.HeroPalaceTable():getItemById(heroTab[_index+1]["hId"]).awards;
	local openLv = _G.HeroPalaceTable():getItemById(heroTab[_index+1]["hId"]).lv;
	_G.print("========"..awardstr)
	local itemId = nil;

	local awardsTab = _G.split(awardstr, ";")	
	for i=1,#awardsTab do
		local award = _G.split(awardsTab[i], ",")
		if award[1] == "item" then
			itemId = award[2]
		elseif award[1] == "money" then
			itemId = "8717"	
		end		
		local itemBase = _G.ItemTable():getItemById(itemId);
		local photoId = itemBase.photoId;
		local startLv = itemBase.startLv;
		local kuangIcon = _G.getPinjieColor(startLv);
		local bgIcon = _G.getPinjieBackground(startLv);
		item_icon[i]:loadTexture(photoId)
		item_frame[i]:loadTexture(kuangIcon)
		item_bg[i]:loadTexture(bgIcon)
	end	
	if _index == curPage then
		_G.SuperTools():displaySpine(hero_spine, ""..animationId,"action0", 0.7);
		item:setScale(1.0)
		lastPageIndex = _index;
	else
		_G.SuperTools():displaySpine(hero_spine, ""..animationId,"",0.7);
		item:setScale(0.7)
	end	

	hero_sortId:setString(_index+1);
	hero_name:setString(heroname)
	if openLv>myLv then
		left_count_txt:setString(_G.TextManager():getText("open_lv"));
		challenge_count:setString(openLv)
	else	
		left_count_txt:setString(_G.TextManager():getText("left_count"));
		challenge_count:setString(num.."/"..limit)
	end
	for i=1,herostar do
		ball[i]:setVisible(true);
	end	

end

function dealwithName(str)
	local tmpStr1 =  _G.string.gsub(str,"（","");
	local tmpStr2 = _G.string.gsub(tmpStr1,"）","");
	return tmpStr2;
end	

function PageView_OnTouch(_sender)

	_G.print("i'm in pageView");
	local name = _sender:getName();
	_G.print("pageName:" .. name);
	_sender = _G.CTypeCast:cast_PageView(_sender);
	curPage = _sender:getCurPageIndex();
    _G.print("curIndex ===="..hero_page:getCurPageIndex())
	local item = nil;
	local scale = 1.0;
	local color = _G.Color3B.WHITE;
	for i=0, #heroTab-1 do
		item = _sender:getPage(i);
		local hero_spine = _G.CTypeCast:findImageView(item, "hero_spine");
		if(i == _sender:getCurPageIndex()) then		
			local herodata = _G.HeroTable():getItemById(heroTab[i+1]["hId"]);
			local animationId = herodata.cardSpineId;
			if _sender:getCurPageIndex() ~= lastPageIndex then
				_G.SuperTools():removeAllSpine(hero_spine);
				_G.SuperTools():displaySpine(hero_spine, ""..animationId,"action0", 0.7);
			end
			scale = 1.0;
			color = _G.Color3B.WHITE;
			if(item ~= nil) then
				item:setScale(scale);

			end
			hero_page:setCurPageIndex(i)
		elseif(i == lastPageIndex) then
			_G.SuperTools():removeAllSpine(hero_spine);
			local herodata = _G.HeroTable():getItemById(heroTab[i+1]["hId"]);
			local animationId = herodata.cardSpineId;
			_G.SuperTools():displaySpine(hero_spine, ""..animationId,"idle", 0.7);
			scale = 0.7;
			color = _G.Color3B.GRAY;
			if(item ~= nil) then
				item:setScale(scale);
			end
		end
		
		
	end

	lastPageIndex = _sender:getCurPageIndex();

end


function hero_sort(_a,_b)
	--照表里 英雄的开放等级来排
	local openLv1 = _G.HeroPalaceTable():getItemById(_a["hId"]).lv;
	local openLv2 = _G.HeroPalaceTable():getItemById(_b["hId"]).lv;
	return openLv1 < openLv2;
end	