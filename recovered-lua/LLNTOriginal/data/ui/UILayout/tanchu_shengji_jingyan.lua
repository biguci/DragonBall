

local itemList = {};
local itemEntry = {};

local curHeroId = "";
local curHeroProp = nil;
local curHeroBasicProp = nil;

local curIndex = -1;

function init()
	local thisLayout = this:getLayout();

	curHeroLv = _G.CTypeCast:findText(thisLayout, "curHeroLv");
	expLoading = _G.CTypeCast:findLoadingBar(thisLayout, "expLoading");
	expStr = _G.CTypeCast:findText(thisLayout, "expStr");
	btn_back = _G.CTypeCast:findButton(thisLayout, "btn_back");
	
	for i = 0, 3 do
		itemList[i] = {};
		
		itemList[i][0] = _G.CTypeCast:findButton(thisLayout, "btn_item_"..(i + 1));
		itemList[i][1] = _G.CTypeCast:findImageView(thisLayout, "itemBg_"..(i + 1));
		itemList[i][2] = _G.CTypeCast:findImageView(thisLayout, "itemIcon_"..(i + 1));
		itemList[i][3] = _G.CTypeCast:findImageView(thisLayout, "itemBorder_"..(i + 1));
		itemList[i][4] = _G.CTypeCast:findTextBMFont(thisLayout, "temNum_"..(i + 1));
		
		itemEntry[i] = {};
		itemEntry[i][0] = nil;	--药水属性
		itemEntry[i][1] = nil;	--药水基础属性
		itemEntry[i][2] = -1;	--绑定物品格的下标
	end
	level_tips_txt = _G.CTypeCast:findText(thisLayout, "level_tips_txt"); 

	level_tips_txt:setString(_G.TextManager():getText("levelup_tips"))
	
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)

	if _ue == _G.UE_SHOW then
		this:show();
		curHeroId = _arg0;
		initData();
	elseif _ue == _G.UE_HIDE then
		this:hide();
	elseif _ue == _G.UE_RECEIVE_BROADCAST then
		
	elseif _ue == _G.UE_UPDATE then
		if this:isShow() == false then
			return;
		end
		if _arg0 == "updateItem" then
			updateWupin();
		elseif _arg0 == "expChange" then
			updateLoading();
		elseif _arg0 == "lvChange" then
			updateLoading();
		end
		--精灵界面更新
		_G.UIManager():FireEvent1s(_G.UE_UPDATE, "updateCurHeroLv", "zhujiemian_hero");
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
	end
end

function onTouch(_sender, _type)
	local name = _sender:getName();
	--0 begin  1 move  2 end  3 cancel
	if _G.SuperTools():hasTag(name, "btn_item") == true then
		curIndex = _G.SuperTools():getNumByWidgetName(name, "_") - 1;
		-- GIU NUT: moi nhip truoc day uong DUNG 1 binh -> phai giu rat lau, va moi lenh
		-- server day lai ca danh sach tuong (acc nhieu tuong nang vai MB) nen GIAT/LAG.
		-- Nay cham = 1 binh (van chinh xac), giu lau thi so binh moi nhip tang dan.
		if _type == 0 then
			mHoldTick = 0;
		end
		if _G.SuperTools():setDribble(_type, "useItem", this) == true then
			mHoldTick = (mHoldTick or 0) + 1;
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
	local teamLv = _G.UserManager():getLevel();
	local curLv = curHeroProp:getLevel();
	local curExp = curHeroProp:getExp();
	local data = _G.ExpTable():getExpDataByLv(curLv); -- + 1
	
--	if curLv >= teamLv then
		--达到队伍上限
--		curExp = data.heroExp;
--	end
	
	curHeroLv:setString("LV "..curLv.."/"..teamLv);
	expStr:setString(curExp.."/"..data.heroExp);
	expLoading:setPercent((curExp / data.heroExp) * 100);
	
	local srcUIName = this:getUserString("SrcUIName");
	if srcUIName == "beibao" then
		_G.UIManager():FireEvent1s1f(_G.UE_UPDATE, "updateHeroLv", curLv, srcUIName);
	end
	
end
--刷新物品
function updateWupin()
	--清0
	for i = 0, #itemEntry do
		itemEntry[i][0] = nil;	
		itemEntry[i][1] = nil;	
		itemEntry[i][2] = -1;
	end
	
	local isExist = false;
	local size = _G.BagManager():getBagSize();
	for i = 0, size - 1 do
		local data = _G.BagManager():getBagItemByIndex(i);		
		local baseData = data.baseData;
		if baseData.category1 == 1 then	--消耗品
			if baseData.category2 == 103 then	--经验药水
--				_G.print("================yaoshui baseData.color:"..baseData.color);
				itemEntry[baseData.color][0] = data;
				itemEntry[baseData.color][1] = baseData;
				isExist = true;
			end
		end
	end
	if isExist == false then
		--没有药水
		this:hide();
		_G.MsgBox():addConfirmAgain2(_G.TextManager():getText("tips"), _G.TextManager():getText("jumptoshop"), "updateCurHeroLv", "shop:openUi");
		return;
	end
	
	updateWupin2();
end
--刷新物品2
function updateWupin2()
	local count = 0;
	for i = 0, #itemEntry do
		if itemEntry[i][0] ~= nil then
			itemList[count][0]:setVisible(true);
			itemList[count][2]:loadTexture(itemEntry[i][1].photoId);	--icon
			local bgBorder = _G.getPinjieColor(itemEntry[i][1].startLv);
			local bgIcon = _G.getPinjieBackground(itemEntry[i][1].startLv);
			itemList[count][1]:loadTexture(bgIcon);
			itemList[count][3]:loadTexture(bgBorder);
			itemList[count][4]:setString("x"..itemEntry[i][0].num);		--num	
			itemEntry[i][2] = count;									--设置下标
			count = count + 1;--按顺序排列下去
		end
	end
	for i = count, #itemList do
		itemList[i][0]:setVisible(false);
	end
end

--使用药水
local mHoldTick = 0;   -- so nhip da giu nut (dung de tang so binh moi nhip)

function useItem()
	local _index = curIndex;
	--先判断是否达到最大等级
	local heroLv = curHeroProp:getLevel();
	local teamLv = _G.UserManager():getLevel();
	local maxExp = _G.ExpTable():getExpDataByLv(heroLv).heroExp;
	local curExp = curHeroProp:getExp();
	
	if heroLv >= teamLv then
		_G.MsgBox():addConfirmAgain2("", _G.TextManager():getText("heroMaxLvTips"), "", "");
		return;
	end
	
	local canEat = false;          --英雄等级小于团队等级才可使用
	if heroLv < teamLv then
		canEat = true
	elseif heroLv == teamLv then
		if curExp < maxExp then
			canEat = true
		end
	else
		canEat = false
	end
	
--	if canEat == false then 
--		_G.MsgBox():addConfirmAgain2("", _G.TextManager():getText("heroLvOverTeamLv"), "", "");
--		return;
--	end
	
	for i = 0, #itemEntry do
		if itemEntry[i][2] == _index then
			-- so binh moi lan gui: cham dau = 1, giu lau tang dan (server CHI tieu dung
			-- so binh CAN de len toi tran cap, khong an thua).
			local soBinh = 1;
			local tick = mHoldTick or 0;
			if tick > 12 then soBinh = 100;
			elseif tick > 6 then soBinh = 20;
			elseif tick > 2 then soBinh = 5; end
			local conCo = itemEntry[i][0].num or 1;
			if soBinh > conCo then soBinh = conCo; end
			local msg = "item:use:"..itemEntry[i][0].bagId..":"..soBinh..":"..curHeroId;
--			_G.print("====msg:"..msg);
			_G.sendC2SCmd(msg);			
			if itemEntry[i][0].num == 1 then
--				updateWupin();
			end
		end
	end
end