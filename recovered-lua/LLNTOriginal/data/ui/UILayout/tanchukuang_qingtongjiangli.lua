local mRewardType = -1;
local mRewardTab = {};
local mRewardBgTab = {};
local mRewardIconTab = {};
local mRewardKuangTab = {};
local mRewardCountTab = {};
local mRewardDataTab = {};   --奖励数据
local mRewardStar = {};
local mCurStar = {};
local rootNode
local needStarNum
local starNum

local tck_Logo
local tck_Text1
local tck_Text1
local tck_Text2
local rewardPanel

function init()
	local rootNode = this:getLayout();
	mRewardTab[1] = _G.CTypeCast:findLayout(rootNode, "reward_1");
	mRewardTab[2] = _G.CTypeCast:findLayout(rootNode, "reward_2");
	mRewardTab[3] = _G.CTypeCast:findLayout(rootNode, "reward_3");
	mRewardTab[4] = _G.CTypeCast:findLayout(rootNode, "reward_4");

	mRewardBgTab[1] = _G.CTypeCast:findImageView(rootNode, "rewardBg_1");
	mRewardBgTab[2] = _G.CTypeCast:findImageView(rootNode, "rewardBg_2");
	mRewardBgTab[3] = _G.CTypeCast:findImageView(rootNode, "rewardBg_3");
	mRewardBgTab[4] = _G.CTypeCast:findImageView(rootNode, "rewardBg_4");

	mRewardIconTab[1] = _G.CTypeCast:findImageView(rootNode, "rewardIcon_1");
	mRewardIconTab[2] = _G.CTypeCast:findImageView(rootNode, "rewardIcon_2");
	mRewardIconTab[3] = _G.CTypeCast:findImageView(rootNode, "rewardIcon_3");
	mRewardIconTab[4] = _G.CTypeCast:findImageView(rootNode, "rewardIcon_4");

	mRewardKuangTab[1] = _G.CTypeCast:findImageView(rootNode, "rewardKuang_1");
	mRewardKuangTab[2] = _G.CTypeCast:findImageView(rootNode, "rewardKuang_2");
	mRewardKuangTab[3] = _G.CTypeCast:findImageView(rootNode, "rewardKuang_3");
	mRewardKuangTab[4] = _G.CTypeCast:findImageView(rootNode, "rewardKuang_4");

	mRewardCountTab[1] = _G.CTypeCast:findTextBMFont(rootNode, "rewardCount_1");
	mRewardCountTab[2] = _G.CTypeCast:findTextBMFont(rootNode, "rewardCount_2");
	mRewardCountTab[3] = _G.CTypeCast:findTextBMFont(rootNode, "rewardCount_3");
	mRewardCountTab[4] = _G.CTypeCast:findTextBMFont(rootNode, "rewardCount_4");

	mRewardStar[0] = 10;
	mRewardStar[1] = 20;
	mRewardStar[2] = 30;

	needStarNum = _G.CTypeCast:findTextBMFont(rootNode, "needStarNum");
	starNum = _G.CTypeCast:findTextBMFont(rootNode, "starNum");
	tck_Logo = _G.CTypeCast:findText(rootNode, "tck_Logo")
	tck_Text1 = _G.CTypeCast:findText(rootNode, "tck_Text1")
	tck_Text2 = _G.CTypeCast:findText(rootNode, "tck_Text2")
	rewardPanel = _G.CTypeCast:findLayout(rootNode, "rewardPanel")

	tck_Text2:setString(_G.TextManager():getText("cur_starnums"))
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2, _arg3)
	if(_ue == _G.UE_SHOW) then
		local leixing =_arg0;
		local string = _arg1;
		if leixing ~= "xingshoushouwei" then
			local rewardId = _G.tonumber(_arg0);
			_G.sendC2SCmd("guanGift:openUi:"..rewardId);
			mCurStar = _G.tonumber(_arg3);
		else
			_G.print("string: ".._arg1);
			xingshoushouwei_deal(string);
			this:show();
		end
	elseif(_ue == _G.UE_HIDE) then
		this:hide();
	end


end

function onLoadJson(_result, _jsonString)
	_G.print("=============qingtong jiangli loadJson=============");
	if(_jsonString == nil) then
		return;
	end

	_G.print("jsonString:" .. _jsonString);
	 local content = _G.cjson.decode(_jsonString);

	tck_Logo:setString(_G.TextManager():getText("task_title"));
	tck_Text1:setVisible(true);
	tck_Text1:setString(_G.TextManager():getText("task_tips"));
	tck_Text2:setVisible(true);
	needStarNum:setVisible(true);
	starNum:setVisible(true);

	--data
	mRewardType =  content["type"];
	needStarNum:setString(mRewardStar[_G.tonumber(mRewardType)]);

	starNum:setString(mCurStar);

	for i=1, 4 do
		mRewardTab[i]:setVisible(false);
	end

	mRewardDataTab = content["guanGifts"];

	local rewSize = #mRewardDataTab;
	if(rewSize == 1) then 
		rewardPanel:setPositionXY(200,190);
	elseif(rewSize == 2) then
		rewardPanel:setPositionXY(160,190);
	elseif(rewSize == 3) then
		rewardPanel:setPositionXY(100,190);
	elseif(rewSize == 4) then
		rewardPanel:setPositionXY(40,190);
	end

	for index=1, #mRewardDataTab do
		if(index > 4) then
			break;
		end

		mRewardTab[index]:setVisible(true);

		local rewType = mRewardDataTab[index]["t"];
		local rewNum = mRewardDataTab[index]["v"];

		if(rewType == 0 or rewType == 1 or rewType == 4 or rewType == 8) then
			local itemId = -1;
			if(rewType == 0) then  --金币
				itemId = 8717;
				mRewardTab[index]:setUserString("itemId", 0);
			elseif(rewType == 1) then --钻石
				itemId = 8719;
				mRewardTab[index]:setUserString("itemId", 1);
			elseif(rewType == 4) then  --道具
				itemId = mRewardDataTab[index]["id"];
				mRewardTab[index]:setUserString("itemId", itemId);
			elseif(rewType == 8) then  --徽章
				itemId = 8721;
				mRewardTab[index]:setUserString("itemId", 8);
			end

			local itemBase = _G.ItemTable():getItemById(itemId);
			local icon = itemBase.photoId;
			local itemStarLv = itemBase.startLv;
			local bgId = _G.getPinjieBackground(itemStarLv);
			local iconFrame = _G.getPinjieColor(itemStarLv);
			mRewardIconTab[index]:loadTexture(icon);
			mRewardKuangTab[index]:loadTexture(iconFrame);
			mRewardBgTab[index]:loadTexture(bgId);
			mRewardCountTab[index]:setString("x" .. _G.num_length_ctrl(rewNum));

			if(rewType == 4) then
				local category2 = itemBase.category2;
				_G.print("category2:" .. category2);
				if(category2 == 125) then  --英雄碎片，加边框特效
					_G.SuperTools():playUiEffectNode(40021, mRewardKuangTab[index], this:getName());  --40021黄色框
				end
			end
		elseif(rewType == 5) then  --英雄类型
			local star = mRewardDataTab[index]["s"];
			local num  = mRewardDataTab[index]["n"];
			local heroData = _G.HeroTable():getItemById(rewNum); --此时rewNum为英雄id
			local icon = heroData.photoId;
			local bgId = _G.getPinjieBackground(star);
			local iconFrame = _G.getPinjieColor(star);
			mRewardIconTab[index]:loadTexture(icon);
			mRewardKuangTab[index]:loadTexture(iconFrame);
			mRewardBgTab[index]:loadTexture(bgId);
			mRewardCountTab[index]:setString("x" .. _G.num_length_ctrl(num));
			mRewardTab[index]:setUserString("itemId", rewNum);
			mRewardTab[index]:setUserString("star", star);
		else
			--nothing
			_G.print("type " .. rewType .. " is wrong");
		end
	end
	this:show();
end

function onClick(_sender)
	local name = _sender:getName();
	if(name == "jiangli_ok") then
		_G.SuperTools():removeUIEffect(this:getName());
		this:hide();
	elseif(name == "reward_1" or name == "reward_2" or name == "reward_3" or name == "reward_4") then
		local itemId = _sender:getUserString("itemId");
		local star = _sender:getUserString("star");
		if(star == nil) then
			_G.UIManager():FireEvent1s(_G.UE_SHOW, itemId, "tanchu_tips");
		else
			_G.UIManager():FireEvent2s(_G.UE_SHOW, itemId, star,"tanchu_tips");
		end
	end
end


--- for zqy --！


function xingshoushouwei_deal(_string)
	-- body
	tck_Logo:setString(_G.TextManager():getText("reward_preview"));
	tck_Text1:setVisible(true);
	tck_Text1:setString(_G.TextManager():getText("xqsw_reward_tips"));
	tck_Text2:setVisible(false);
	needStarNum:setVisible(false);
	starNum:setVisible(false);

	local item_text = _G.split(_string, ";");

		local rewSize = 3; --#item_text;
		for i=1 ,rewSize do
			mRewardTab[i]:setVisible(true);
		end

		for j=rewSize+1, 4 do
			mRewardTab[j]:setVisible(false);
		end
		_G.print(""..rewSize);
		if(rewSize == 1) then 
			rewardPanel:setPositionXY(200,190);
		elseif(rewSize == 2) then
			rewardPanel:setPositionXY(160,190);
		elseif(rewSize == 3) then
			rewardPanel:setPositionXY(100,190);
		elseif(rewSize == 4) then
			rewardPanel:setPositionXY(40,190);
		end
	
	local itemBase;
	local ItemId = "";		
		for i,v in _G.ipairs(item_text) do
			if i > 3 then
				return;
			end
			item_text[i] = v; 

			local item_fuwen = _G.split(item_text[i], ",");

				for k,j in _G.ipairs(item_fuwen) do
					item_fuwen[k] = j;
				end
				
				if item_fuwen[1] == "money" then
					itemBase = _G.ItemTable():getItemById("8717");
					ItemId = "0";
				elseif item_fuwen[1] == "rmb" then
					itemBase = _G.ItemTable():getItemById("8719");
					ItemId = "1";
				elseif item_fuwen[1] == "item" then
					itemBase = _G.ItemTable():getItemById(""..item_fuwen[2]);
					ItemId = item_fuwen[2];
				end

				local photoId = itemBase.photoId;
				local starLv = itemBase.startLv;
				local kuangIcon = _G.getPinjieColor(starLv);
				local bgIcon = _G.getPinjieBackground(starLv);

				mRewardIconTab[i]:loadTexture(photoId);
				mRewardKuangTab[i]:loadTexture(kuangIcon);
				mRewardBgTab[i]:loadTexture(bgIcon);
				mRewardCountTab[i]:setString("");
				mRewardTab[i]:setUserString("itemId", ItemId);

				if i == 4 then
					break;
				end
		end
end