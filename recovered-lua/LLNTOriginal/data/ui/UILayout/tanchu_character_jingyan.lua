

local itemList = {};

local curHeroId = "";
local curHeroProp = nil;
local curHeroBasicProp = nil;

function init()
	local thisLayout = this:getLayout();

	curCharacterLv = _G.CTypeCast:findText(thisLayout, "curCharacterLv");
	expLoading = _G.CTypeCast:findLoadingBar(thisLayout, "expLoading");
	expStr = _G.CTypeCast:findText(thisLayout, "expStr");
	btn_back = _G.CTypeCast:findButton(thisLayout, "btn_back");
	
	itemList[0] = _G.CTypeCast:findButton(thisLayout, "btn_item_1");
	itemList[1] = _G.CTypeCast:findImageView(thisLayout, "itemBg_1");
	itemList[2] = _G.CTypeCast:findImageView(thisLayout, "itemIcon_1");
	itemList[3] = _G.CTypeCast:findImageView(thisLayout, "itemBorder_1");
	itemList[4] = _G.CTypeCast:findText(thisLayout, "temNum_1");
	
	level_tips_txt = _G.CTypeCast:findText(thisLayout, "level_tips_txt"); 
	btnkeyuse_txt = _G.CTypeCast:findText(thisLayout, "btnkeyuse_txt"); 
	level_tips_txt:setString(_G.TextManager():getText("levelup_tips"))
	btnkeyuse_txt:setString(_G.TextManager():getText("tanchu_shengji_jingyanbtnkeyuse_txt"))
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)

	if _ue == _G.UE_SHOW then
		this:show();
		local dataTab = _G.split(_arg0,":")
		curHeroId = dataTab[3];
		initData();
	elseif _ue == _G.UE_HIDE then
		this:hide();
	elseif _ue == _G.UE_RECEIVE_BROADCAST then
		
	elseif _ue == _G.UE_UPDATE then
		if this:isShow() == false then
			return;
		end
		if _arg0 == "characterChange" then
			updateLoading();
			updateWupin();
		end
	end

end

function onLoadJson(_result, _jsonString)

end

function onClick(_sender)
	local name = _sender:getName();
	if name == "btn_back" then
		this:hide();
		--刷新一下队伍界面
		_G.UIManager():FireEvent1s(_G.UE_UPDATE, "updateCurHeroLv", "yingxiong_xiangqing");
	elseif name == "btnkeyuse" then
		oneKeyUseItem()
	end
end

function onTouch(_sender, _type)
	local name = _sender:getName();
	--0 begin  1 move  2 end  3 cancel
	if "btn_item_1" == name then
		if _G.SuperTools():setDribble(_type, "useItem", this) == true then
			useItem();
		end
	end
	
end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	--_sender 对应list , _touchSender 对应点中的控件 

end

function initData()
	curHeroProp = _G.HeroManager():getHeroFromCallMap(curHeroId):getProperty();
	curHeroBasicProp = curHeroProp:getHeroData();
	
	updateLoading();
	updateWupin();
end

--刷新loading条
function updateLoading()
	local strengthenLimit = curHeroProp:getStrengthenLv();
	local curLv = curHeroProp:getCharacterLv();
	local curExp = curHeroProp:getCharacterExp();
	local data = _G.ExpTable():getExpDataByLv(curLv);
	
	curCharacterLv:setString("lv"..curLv.."/"..(strengthenLimit - 24));
	expStr:setString(curExp.."/"..data.characterExp);
	expLoading:setPercent((curExp / data.characterExp) * 100);
	_G.AudioManager():playEffect("ui/progressBar");
	
end
--刷新物品
function updateWupin()
	
	local data = _G.BagManager():getItem(8283);
	if data == nil then
		itemList[0]:setVisible(false);
		return
	end
	local baseData = data.baseData;

	itemList[0]:setVisible(true);
	itemList[2]:loadTexture(baseData.photoId);	--icon
	local bgBorder = _G.getPinjieColor(baseData.startLv);
	local bgIcon = _G.getPinjieBackground(baseData.startLv);
	itemList[1]:loadTexture(bgIcon);
	itemList[3]:loadTexture(bgBorder);
	itemList[4]:setString("x"..data.num);		--num
end

--使用药水
function useItem()
	--先判断是否达到最大等级
	local characterLv = curHeroProp:getCharacterLv();
	local strengthenLimit = curHeroProp:getStrengthenLv();
	local maxExp = _G.ExpTable():getExpDataByLv(characterLv).characterExp;
	local curExp = curHeroProp:getCharacterExp();
	
	if characterLv >= strengthenLimit - 24 then
		_G.MsgBox():addConfirmAgain2("", _G.TextManager():getText("xinggexitong_tips11"), "", "");
		return;
	end
	
	local msg = "hero:heroNatureUpdate:"..curHeroId..":1";
	_G.sendC2SCmd(msg);			
end

function oneKeyUseItem()
	--先判断是否达到最大等级
	local characterLv = curHeroProp:getCharacterLv();
	local strengthenLimit = curHeroProp:getStrengthenLv();
	local maxExp = _G.ExpTable():getExpDataByLv(characterLv).characterExp;
	local curExp = curHeroProp:getCharacterExp();
	local data = _G.BagManager():getItem(8283);		
	local baseData = data.baseData;
	if characterLv >= strengthenLimit - 24 then
		_G.MsgBox():addConfirmAgain2("", _G.TextManager():getText("xinggexitong_tips11"), "", "");
		return;
	end

	local tempLv = characterLv
	local totalExp = 0
	while (tempLv < strengthenLimit - 24 ) do
	     totalExp = totalExp + _G.ExpTable():getExpDataByLv(tempLv).characterExp;  --计算升到最高等级，需要的全部经验级
		 tempLv = tempLv + 1
	end
	_G.Print("====totalExp:"..totalExp);
	
	local addExp = curExp;
	local num = _G.math.ceil((totalExp - addExp)/baseData.heroExp)
	if num <= data.num then
        local msg = "hero:heroNatureUpdate:"..curHeroId..":"..num
		_G.print("====msg00:"..msg);
		_G.sendC2SCmd(msg);			
    else	
		local msg = "hero:heroNatureUpdate:"..curHeroId..":"..data.num
		_G.print("====msg11:"..msg);
		_G.sendC2SCmd(msg);
	end
end