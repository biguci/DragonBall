local mRewardItemLayout = nil;
local mSweepCount = 0;
local mRootNode = nil;
local mRewardItemTab = {}; --放空间，点击图标的时候用
local mExtTab = {};
local mSaodangItemTab = {};
local saodang_exp; 
local saodang_money;
local saodangRewardList;

function init()
	mRootNode = this:getLayout();

	saodang_exp = _G.CTypeCast:findText(mRootNode, "saodang_exp")
	saodang_money = _G.CTypeCast:findText(mRootNode, "saodang_money")
	saodangRewardList = _G.CTypeCast:findListView(mRootNode, "saodangRewardList")

	local layer = _G.UIManager():getUIViewByName("Item_jiesuan_saodangwancheng"):getLayout():findChildByName("itemLayout");
	mRewardItemLayout = _G.CTypeCast:cast_Layout(layer);	
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2, _arg3)
	if _ue == _G.UE_SHOW then
		this:show();
	end
end

function onLoadJson(_result, _jsonString)
	local content = _G.cjson.decode(_jsonString);
	if content == nil then
		return;
	end

	_G.print("--- saodang wancheng - ".._jsonString);
	this:show();

	--data
	local dropsTab = content["drops"];
	local extTab = content["ext"];  --额外奖励
	mExtTab = extTab;  --onclick用
	local guanId = content["guanId"];
	local sweepCount = content["sweepCount"];
	local teamExp = content["teamExp"];
	local money = content["money"];

	mSweepCount = sweepCount;
	saodang_exp:setString(teamExp);
	saodang_money:setString(money);

	--处理额外掉落物品
	dealWithDrops(dropsTab, extTab);
	

end

function dealWithDrops(_dropTab, _extTab)
	saodangRewardList:removeAllItems();
	mRewardItemTab = {};
	mSaodangItemTab = {};

	local dropsNum = #_dropTab;
	local haveExt = false;  --是否有额外奖励
	if(#_extTab >0) then
		haveExt = true;
		dropsNum = dropsNum + 1;
	end

	--将每一次的item排好
	for i=1, dropsNum do
		-- local col = i / 2;
		-- local row = _G.SuperTools():rem(i, 2);
		-- mSaodangItemTab[i+1] = nil;
		-- mRewardItemTab[i+1] = {};
		-- local newLayout = nil;
		-- if row == 0 then
		--     newLayout =  _G.SuperTools():buildArrangeLayout(mRewardItemLayout,2,0,false);
		-- 	saodangRewardList:pushBackCustomItem(newLayout);								
		-- 	mSaodangItemTab[i+1] = newLayout:getChildByName("0");
		-- else
		-- 	mSaodangItemTab[i+1] = saodangRewardList:getItem(col):getChildByName(""..row);
		-- 	mSaodangItemTab[i+1]:setVisible(true);
		-- end	

		--改版，一行多列
		mRewardItemTab[i] = {};
		local newLayout = mRewardItemLayout:clone();
		mSaodangItemTab[i] = newLayout;
		saodangRewardList:pushBackCustomItem(newLayout);
	end

	--处理每一次的item中具体的奖励item
	for k, v in _G.pairs(_dropTab) do 
		_G.print("k:" .. k);

		local newLayout = mSaodangItemTab[k];
		local saodang_num = _G.CTypeCast:findText(newLayout, "saodang_num");
		saodang_num:setString(_G.TextManager():getText2("guan",k));

		dealWithItem(v, k, newLayout);
	end

	if _G.table.maxn(_extTab) > 0 then
		local k = mSweepCount + 1;

		local newLayout = mSaodangItemTab[k]
		local saodang_num = _G.CTypeCast:findText(newLayout, "saodang_num");
		saodang_num:setString(_G.TextManager():getText("give_extra"));

		dealWithItem(_extTab, k, newLayout);
	end

	saodangRewardList:jumpToLeft();
end

function dealWithItem(_tab, _index, _newLayout)

	for i=1, 4 do 
		mRewardItemTab[_index][i] = {};
		mRewardItemTab[_index][i].layout =  _G.CTypeCast:findLayout(_newLayout, "saodang_reward_" .. i);
		mRewardItemTab[_index][i].layout:setVisible(false);
		mRewardItemTab[_index][i].itemId = -1;
	end

	for a, b in _G.pairs(_tab) do
		if a > 4 then
			break;
		end
		_G.print("a" .. a);

		--data
		mRewardItemTab[_index][a].itemId =  _G.tonumber(b["id"]);  --itemId用于点击奖励弹出详情
		local itemId = _G.tonumber(b["id"]);
		_G.print("itemId" .. itemId);
		local itemAmount = _G.tonumber(b["amout"]);
		local itemBase = _G.ItemTable():getItemById(itemId);
		local photoId = itemBase.photoId;
		local starLv = itemBase.startLv;
		local frameIcon = _G.getPinjieColor(starLv);
		local bgIcon = _G.getPinjieBackground(starLv);

		--widget	
		local saodang_reward_bg = _G.CTypeCast:findImageView(_newLayout, "saodang_reward_bg_" .. a);
		local saodang_reward_kuang = _G.CTypeCast:findImageView(_newLayout, "saodang_reward_kuang_" .. a);
		local saodang_reward_icon = _G.CTypeCast:findImageView(_newLayout, "saodang_reward_icon_" .. a);
		local saodang_reward_count = _G.CTypeCast:findTextBMFont(_newLayout, "saodang_reward_count_" .. a);

		mRewardItemTab[_index][a].layout:setVisible(true);
		saodang_reward_bg:loadTexture(bgIcon);
		saodang_reward_kuang:loadTexture(frameIcon);
		saodang_reward_icon:loadTexture(photoId);
		saodang_reward_count:setString("x" .. itemAmount);
	end
end

function onClick(_sender)
	local name = _sender:getName();
	if(name == "saodang_closeBtn") then
		this:hide();
	elseif(name == "saodang_leftBtn") then
		_G.print("leftMove");
		rewardLeftMove();
	elseif(name == "saodang_rightBtn") then
		_G.print("rightMove");
		rewardRightMove();
	end

	--点击图标
	local count = 0;
	if _G.table.maxn(mExtTab) > 0 then 
		count = mSweepCount + 1;
	else 
		count = mSweepCount;
	end

	for i=1, count do
		for j=1, 3 do
			if(mRewardItemTab[i][j].layout == _sender) then  --itemName == name) then --
				_G.print("get it!");
				local itemId = mRewardItemTab[i][j].itemId;
				_G.print("itemId" .. itemId);
				_G.UIManager():FireEvent1f(_G.UE_SHOW, itemId, "tanchu_tips");
			end
		end
	end

end

function rewardLeftMove()
	-- local index = saodangRewardList:getCurPageIndex();
	-- if(index == 0) then
	-- 	return;
	-- end

	-- index = index -1;
	-- saodangRewardList:scrollToPage(index);
end

function rewardRightMove()
	-- local index = saodangRewardList:getCurPageIndex();

	-- if(index == mSweepCount -1) then
	-- 	return;
	-- end

	-- index = index + 1;
	-- saodangRewardList:scrollToPage(index);
end