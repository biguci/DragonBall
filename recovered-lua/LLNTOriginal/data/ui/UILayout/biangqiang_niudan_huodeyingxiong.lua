
local curHeroBasicProp = nil;
local mStar = {};

local rootNode
local heroName
local heroSpine
local huode_eff

function init()
	rootNode = this:getLayout();
	heroName = _G.CTypeCast:findText(rootNode, "heroName");
	heroSpine = _G.CTypeCast:findImageView(rootNode, "heroSpine"); 
	huode_eff = _G.CTypeCast:findLayout(rootNode, "huode_eff");
	img_rare = _G.CTypeCast:findImageView(rootNode, "img_rare"); 
	
	for i = 1, 7 do
		mStar[i] = _G.CTypeCast:findImageView(rootNode, "star_"..i);
	end
	
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)

	if _ue == _G.UE_SHOW then
		_G.print("==============huode yingxiong UE_SHOW=======");
		initData(_arg0);
		
	elseif _ue == _G.UE_HIDE then
		this:close();
	end

end

function onLoadJson(_result, _jsonString)
	_G.print("==============huode yingxiong loadjson=======");

	if(_jsonString == nil) then
		return;
	end

	_G.print("huodeyingxiong jsonString:" .. _jsonString);

	local isRare = true;
	local content = _G.cjson.decode(_jsonString);
	local _type = content["type"];--关卡宝箱 0
	
	local heroId = -1;
	if _type == 0 then
		local heroAwards = content["heroAwards"];
		for k,v in _G.pairs(heroAwards) do
			heroId = v["v"];
			break;
		end
	elseif _type == 1 then	-- 图鉴 1
		local heroAwards = content["heroAwards"];
		for k,v in _G.pairs(heroAwards) do
			heroId = v["v"];
			break;
		end
		--判断是否稀有
		curHeroBasicProp = _G.HeroTable():getItemById(heroId);
		if curHeroBasicProp ~= nil then
			isRare = _G.itob(curHeroBasicProp.isValue);
		end
	else
		_G.print("==================== fuck fuck fuck  onLoadJson");
		return;
	end
	initData(heroId, isRare);
end

function onClick(_sender)
	local name = _sender:getName();
	if name == "btn_back" then
		_G.AudioManager():playBackgroundSound("home", true);
		this:close();
	end
	
end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	--_sender 对应list , _touchSender 对应点中的控件 

end

function initData(_heroTId, _isRare)
--	_G.print("==========  _heroTId:".._heroTId);
	curHeroBasicProp = _G.HeroTable():getItemById(_heroTId);
	if curHeroBasicProp == nil then return end
	
	_G.SuperTools():removeAllSpine(heroSpine);
	_G.SuperTools():displaySpine(heroSpine, curHeroBasicProp.cardSpineId, "action0", 1.1);
	
	heroName:setString(curHeroBasicProp.name);
	_G.AudioManager():playBackgroundSound("win", false);

	local star = curHeroBasicProp.defaultStar;
	_G.print("---star:" .. star);
	local index = 1;
	for i=1, star do
		mStar[i]:setVisible(true);
		index = index + 1;
	end

	for j=index, 7 do
		mStar[j]:setVisible(false);
	end

	_G.SuperTools():playUiEffectNode(40072, huode_eff, this:getName());
	
	if _isRare ~= nil then
		img_rare:setVisible(_isRare);
		_G.print("==========  _isRare:".._G.btoa(_isRare));
	else	
		img_rare:setVisible(true);
	end
	
	this:show();
end

