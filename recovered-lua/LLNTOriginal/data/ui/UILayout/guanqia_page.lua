--普通章节id:200~259
--精英章节id:300~359
local NORMAL_BUTTON_PRESS_ID = 10047;
local NORMAL_BUTTON_NORMAL_ID = 10046;
local JINGYING_BUTTON_PRESS_ID = 10045;
local JINGYING_BUTTON_NORMAL_ID = 10044;


local mCurLevelId = nil;
local mCurChapterId = nil;
local mCurChapterIndex = -1;
local mChapterItemLayout = nil;
local mIsJingYing = false;
local mChapterCount = 0;
local mIsJingYingOpen = false;
local mGuanqiaPageView = nil;

local mChapterEff = nil;
local rootNode;
local gq_pageView_normal;
local btn_team_redpoint;
local gq_normalBtn = nil;
local gq_jingyingBtn = nil;
local team_redpoint_flag = false;

function init()
	rootNode = this:getLayout();
	gq_pageView_normal = _G.CTypeCast:findPageView(rootNode, "gq_pageView_normal");
	btn_team_redpoint = _G.CTypeCast:findImageView(rootNode, "btn_team_redpoint");

	local layer = _G.UIManager():getUIViewByName("Item_guanqia_page"):getLayout():findChildByName("itemLayout");
	mChapterItemLayout = _G.CTypeCast:cast_Layout(layer);

	gq_pageView_normal:setCustomScrollThreshold(0.1);

	gq_normalBtn = _G.CTypeCast:findButton(rootNode, "gq_normalBtn");
	gq_jingyingBtn = _G.CTypeCast:findButton(rootNode, "gq_jingyingBtn");
end

function onLuaEvent(_ue, _arg0, _arg1)
	if(_ue == _G.UE_SHOW) then
		_G.AudioManager():playBackgroundSound("fight1", true);
		showSingleGuide(false);
		if(_arg0 ~= nil) then
			mCurChapterIndex = _arg0;
		else
			mCurChapterIndex = -1;
		end
		initChaptersData();
		jingying_unLockCheck();
		this:show();
		btn_team_redpoint:setVisible(team_redpoint_flag);

		local srcUIName = this:getUserString("SrcUIName", false);
		if(srcUIName ~= nil) then
			if(srcUIName == "huodong_qitiankuanghuan" or srcUIName == "jiangli" ) then
				_G.UIManager():FireEvent(_G.UE_HIDE, srcUIName);
				_G.UIManager():FireEvent(_G.UE_HIDE, "main");
			else
				_G.UIManager():FireEvent(_G.UE_HIDE, srcUIName);
			end
		end
	elseif(_ue == _G.UE_HIDE) then
		_G.AudioManager():stopBackgroundSound(true);
		_G.SuperTools():removeUIEffect(this:getName());
		this:hide();
	elseif(_ue == _G.UE_SHOW2) then
		initChaptersData();
		jingying_unLockCheck();
		this:show();
	elseif(_ue == _G.UE_REAPOINT_UPDATE) then
		if _arg0 == 0 then
			team_redpoint_flag = false;
		elseif _arg0 == 1 then
			team_redpoint_flag = true;
		end
		if(this:isShow()) then
			btn_team_redpoint:setVisible(team_redpoint_flag);
		end
	elseif(_ue == _G.UE_UPDATE_DATA) then
		mCurChapterIndex = -1;
	end
end

function onClick(_sender)
	local name = _sender:getName();
	if(name == "gq_back_main") then
		local srcUIName = this:getUserString("SrcUIName", true);
		_G.print("srcUIName:" .. srcUIName);
		if(srcUIName ~= nil) then
			if(srcUIName == "huodong_qitiankuanghuan") then
				_G.UIManager():FireEvent(_G.UE_SHOW, "main");
				_G.UIManager():FireEvent(_G.UE_UPDATE_DATA, srcUIName);  --update,qitian记录点击的日和组
			elseif(srcUIName == "Item_yunyinghuodong_guaguale") then
				_G.UIManager():FireEvent1f(_G.UE_SHOW, _G.YUNYINGHUODONG_GUAGUALEPOS, "huodong_yunyinghuodong");
			else
				_G.UIManager():FireEvent(_G.UE_SHOW, srcUIName);
			end
		end
		mCurChapterIndex = -1;
		_G.SuperTools():removeUIEffect("guanqia_page");
		_G.AudioManager():stopBackgroundSound(true);
		_G.AudioManager():playBackgroundSound("home", true);
		gq_pageView_normal:removeAllPages();
		this:close();
	elseif(name == "Chapter_bg") then --"itemLayout") then
		chapterBtn_onClick(_sender);
	elseif(name == "gq_normalBtn") then
		local secListSize = _G.GuanKaLevelTable():getSecondRaidListSize();
		_G.print("---secondGuanSize:" .. secListSize .. "----");
		if(mIsJingYing == true) then  --_G.GuankaLevelTable():getLevelState() ~= _G.GuanKaLevelTable().LS_NORMAL
			_G.GuanKaLevelTable():setLevelStatus(_G.GuanKaLevelTable().LS_NORMAL);
			mCurChapterIndex = -1;
			initChaptersData();
		end
	elseif(name == "gq_jingyingBtn") then   --_G.GuankaLevelTable():getLevelState() == _G.GuanKaLevelTable().LS_NORMAL
		local secListSize = _G.GuanKaLevelTable():getSecondRaidListSize();
		_G.print("---secondGuanSize:" .. secListSize .. "----");
		if(mIsJingYing == false) then
			if(mIsJingYingOpen == true) then
				_G.GuanKaLevelTable():setLevelStatus(_G.GuanKaLevelTable().LS_SECOND);
				mCurChapterIndex = -1;
				initChaptersData();
			else
				local userLv = _G.UserManager():getLevel();
				local normalGuanSize = _G.GuanKaLevelTable():getNormalRaidListSize();
				if(userLv < _G.SYS_OPENLV_BATTLE) then
					_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("unlockTips"), "", "", "tanchukuang");
				elseif(normalGuanSize < 10) then
					_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("firstlock"), "", "", "tanchukuang");
				end
			end
		end
	elseif(name == "btn_team") then
		_G.UIManager():FireEvent(_G.UE_SHOW, "yingxiong_xiangqing");
	end
end

function onLoadJson(_result, _json)
	
end

--action回调接口
function ActionTimeLine_onFinished(_animationName, _key)
	_G.print("==============_animationName:".._animationName.."   _key:".._key);
	if _key == "BasicAction" then
		if _animationName == "animation0" then
			_G.MyTimer():registerAgent("showSingleGuide", "showSingleGuide", this:getName(), 0.2, 1);
		end
	end
end

function initChaptersData()
	--gq_pageView:removeAllPages();
	mChapterCount = 0;

	--普通/精英状态
	local levelStatus = _G.GuanKaLevelTable():getLevelStatus();
	if(levelStatus == _G.GuanKaLevelTable().LS_NORMAL) then
		mIsJingYing = false;
		--gq_pageView_normal:setVisible(true);
		--gq_pageView_jingying:setVisible(false);
		gq_pageView_normal:removeAllPages();
		--mGuanqiaPageView = gq_pageView_normal;
	else
		mIsJingYing = true
		--gq_pageView_normal:setVisible(false);
		--gq_pageView_jingying:setVisible(true);
		--gq_pageView_jingying:removeAllPages();
		gq_pageView_normal:removeAllPages();
		--mGuanqiaPageView = gq_pageView_jingying;	
	end

	--按钮纹理设置
	if(mIsJingYing == false) then
		gq_normalBtn:loadTextureNormal(NORMAL_BUTTON_PRESS_ID);
		gq_jingyingBtn:loadTextureNormal(JINGYING_BUTTON_NORMAL_ID);
	else
		gq_normalBtn:loadTextureNormal(NORMAL_BUTTON_NORMAL_ID);
		gq_jingyingBtn:loadTextureNormal(JINGYING_BUTTON_PRESS_ID);
	end

	--当前关卡、章节
	if(mIsJingYing == false) then
		--普通关卡判断
		local normalRaidListSize = _G.GuanKaLevelTable():getNormalRaidListSize();
		local destLevelId = nil;
		if(normalRaidListSize > 0) then
			destLevelId = _G.common_openNextLevel_judge(0, normalRaidListSize);  --0：普通 1：精英
		else 
			destLevelId = 2000;  --first levle’s id
		end
		_G.GuanKaLevelTable():setCurLevelId(destLevelId);
	else
		--精英关卡判断
		local secondRaidListSize = _G.GuanKaLevelTable():getSecondRaidListSize();
		local destLevelId = nil;
		if(secondRaidListSize > 0) then
			destLevelId = _G.common_openNextLevel_judge(1, secondRaidListSize);
			_G.print("destLevelId:" .. destLevelId);
			_G.GuanKaLevelTable():setCurLevelId(destLevelId);
		else 
			local chapterId, destLevelId = _G.common_openJingyingNextLevel_judge();
			if destLevelId ~= -1 then
				_G.GuanKaLevelTable():setCurLevelId(destLevelId);
			end
		end
	end

	mCurLevelId = _G.GuanKaLevelTable():getCurLevelId();
	local levelData = _G.GuanKaLevelTable():getItemById(mCurLevelId);
	if(levelData == nil) then 
		return;
	end

	mCurChapterId = levelData.chapterId;

	--精英章节开启需要为完成对应的普通章节
	local normalRaidListSize = _G.GuanKaLevelTable():getNormalRaidListSize();
	local secondChapterMax = _G.math.floor(normalRaidListSize / 10);
	_G.print("secondChapterMax:" .. secondChapterMax);
	_G.print("normalRaidListSize:" .. normalRaidListSize);
	_G.print("mCurChapterId:" .. mCurChapterId);
	-------------------------------------

	--临时处理，限制开放章--  
	if(mIsJingYing == false) then
	    local openNormal = _G.GUANQIA_NORMAL_FIRST_CHAPTERID + _G.GUANQIA_NORMAL_CHAPTERCOUNT - 1
		if(mCurChapterId > openNormal) then  --219 2199
			mCurChapterId = openNormal;
			_G.GuanKaLevelTable():setCurNormalRaidId(openNormal * 10 + 9);
			_G.GuanKaLevelTable():setCurLevelId(openNormal * 10 + 9);
		end
	else
	     local openJing = _G.GUANQIA_JINGYING_FIRST_CHAPTERID + _G.GUANQIA_JINGYING_CHAPTERCOUNT - 1
		if(mCurChapterId > openJing) then
			mCurChapterId = openJing;
			_G.GuanKaLevelTable():setCurSecondRaidId(openJing * 10 + 9);
			_G.GuanKaLevelTable():setCurLevelId(openJing * 10 + 9);
		end

		if(mCurChapterId - _G.GUANQIA_JINGYING_FIRST_CHAPTERID + 1 > secondChapterMax) then
			mCurChapterId = _G.GUANQIA_JINGYING_FIRST_CHAPTERID + secondChapterMax - 1;
			_G.GuanKaLevelTable():setCurSecondRaidId(mCurChapterId * 10 + 9);
			_G.GuanKaLevelTable():setCurLevelId(mCurChapterId * 10 + 9);
		end
	end
	--临时处理，限制在50章-- 
--[[	
	if(mIsJingYing == false) then
		if(mCurChapterId > 269) then  --219 2199
			mCurChapterId = 269;
			_G.GuanKaLevelTable():setCurNormalRaidId(2699);
			_G.GuanKaLevelTable():setCurLevelId(2699);
		end
	else
		if(mCurChapterId > 369) then
			mCurChapterId = 369;
			_G.GuanKaLevelTable():setCurSecondRaidId(3699);
			_G.GuanKaLevelTable():setCurLevelId(3699);
		end

		if(mCurChapterId - _G.GUANQIA_JINGYING_FIRST_CHAPTERID + 1 > secondChapterMax) then
			mCurChapterId = _G.GUANQIA_JINGYING_FIRST_CHAPTERID + secondChapterMax - 1;
			_G.GuanKaLevelTable():setCurSecondRaidId(mCurChapterId * 10 + 9);
			_G.GuanKaLevelTable():setCurLevelId(mCurChapterId * 10 + 9);
		end
	end
]]	-------------------------

	local chapterData = _G.GuanKaChapterTable():getItemById(mCurChapterId);
	if(chapterData == nil) then
		return;
	end

	--加入章节
	--mGuanqiaPageView:removeAllPages();
	gq_pageView_normal:removeAllPages();

	local chapterCount = 0;
	local firstChapterId = -1;
	local curChapterId = -1;
	if(mIsJingYing == false) then
		chapterCount = _G.GUANQIA_NORMAL_CHAPTERCOUNT;
		firstChapterId = _G.GUANQIA_NORMAL_FIRST_CHAPTERID;
	else
		chapterCount = _G.GUANQIA_JINGYING_CHAPTERCOUNT;
		firstChapterId = _G.GUANQIA_JINGYING_FIRST_CHAPTERID;
	end
    _G.print("chapterCount12:" .. chapterCount);
	for i = 0, chapterCount-1 do

		local chapterId = firstChapterId + i;
		local chapterData = _G.GuanKaChapterTable():getItemById(chapterId);
		
		_G.print("chapterId:  " .. chapterId.."mCurChapterId  "..mCurChapterId);
		_G.print("chapterCount12:" .. chapterCount);
		if(chapterData == nil) then
			_G.print("chapterData of index is nil");
			break;
		end

		--未开启章节不加入pageview中
		if(chapterId > mCurChapterId) then
			break;
		end

		--用于判断是否加入精英章节--
		-- _G.print("secondChapterMax:" .. secondChapterMax);
		-- if(mIsJingYing == true) then
		-- 	if(secondChapterMax == 0) then
		-- 		mCurChapterId = nil;
		-- 		return;
		-- 	elseif(i > secondChapterMax) then 
		-- 		mCurChapterId = firstChapterId + i - 1;  --其实是还原id为上一循环的id
		-- 		break;
		-- 	end
		-- end
		----------------------------

		mChapterCount = mChapterCount + 1;  --2016.8.16 累加开启章节数，不过现在看好像是错的

		local newLayout = mChapterItemLayout:clone();
		newLayout = _G.CTypeCast:cast_Layout(newLayout);
		newLayout:setUserString("chapterId", chapterData.id);
		_G.print("findButtonn:1");
		local chapterBtn = _G.CTypeCast:findButton(newLayout, "Chapter_bg");
		chapterBtn:setUserString("chapterIndex", i);
		--mGuanqiaPageView:addPage(newLayout);
		gq_pageView_normal:addPage(newLayout);

		dealWithItem(i);

		-- if(chapterData.id == mCurChapterId) then
		-- 	mCurChapterIndex = i;
		-- 	newLayout:setScale(1.0);
		-- 	guanqia_setItemColor(newLayout, _G.Color3B.WHITE);
		-- else
		-- 	newLayout:setScale(0.8);
		-- 	guanqia_setItemColor(newLayout, _G.Color3B.GRAY);
		-- end

		newLayout:setScale(0.8);
		guanqia_setItemColor(newLayout, _G.Color3B.GRAY);

		local openChapterCount = 0;
		if(mIsJingYing == false) then
			local normalRaidListSize = _G.GuanKaLevelTable():getNormalRaidListSize();
			openChapterCount = _G.math.ceil(normalRaidListSize / 10);
		else
			local secondRaidListSize = _G.GuanKaLevelTable():getSecondRaidListSize();
			openChapterCount = _G.math.ceil(secondRaidListSize / 10);
		end
        _G.print("openChapterCount:" .. openChapterCount.."mCurChapterIndex"..mCurChapterIndex);

		if(mCurChapterIndex > openChapterCount) then  --用于跳转到指定章节 by jt
			_G.print("openChapterCount:" .. openChapterCount);
			mCurChapterIndex = -1;
		end
		if(mCurChapterIndex == -1) then
			if(chapterData.id == mCurChapterId) then
				mCurChapterIndex = i;
				newLayout:setScale(1.0);
				guanqia_setItemColor(newLayout, _G.Color3B.WHITE);
			end
		elseif(i == mCurChapterIndex) then
			newLayout:setScale(1.0);
			guanqia_setItemColor(newLayout, _G.Color3B.WHITE);
		end

		--红点处理 @jt
		local chapterData = _G.GuanKaChapterTable():getItemById(chapterId);
		local isRedPoint = 0;
		for i=1, 3 do
			local reward = chapterData:getChapterReward(i - 1);
			
			if(reward ~= nil) then
			 --	_G.print("needStar = " .. reward.mNeedStar .. "; status = " .. reward.mStatus .. "; rewardId = " .. reward.mId);
			else 
				_G.print("reward is null");
				return;
			end

			--宝箱打开/关闭
			local bxStatus = reward.mStatus;
			if(bxStatus == 1) then
				isRedPoint = 1;
			end
		end

		local chapterRedpoint = _G.CTypeCast:findImageView(newLayout, "Chapter_redpoint");
		if(isRedPoint == 1)then
			chapterRedpoint:setVisible(true);
		else
			chapterRedpoint:setVisible(false);
		end
 	end	

	--滚动到当前章节所在位置
	if(mCurChapterIndex >= 0) then
		--mGuanqiaPageView:setCurPageIndex(mCurChapterIndex); -- scrollToPage(mCurChapterIndex);  --使用pageview的时候会崩溃，原因和update计算pageview位置有关
		gq_pageView_normal:setCurPageIndex(mCurChapterIndex);

		--增加章节控件特效
		--_G.SuperTools():removeUIEffect("guanqia_page");
		--if(mChapterEff == nil) then
			local chapterWidget = gq_pageView_normal:getPage(mCurChapterIndex);--mGuanqiaPageView:getPage(mCurChapterIndex);
			_G.print("chapterIndex:" .. mCurChapterIndex);
			_G.print("findButtonn:2");
			if chapterWidget == nil then return end
			local effWidget = _G.CTypeCast:findButton(chapterWidget, "Chapter_bg");
			mChapterEff = _G.SuperTools():playUiEffectNode(40040, effWidget, this:getName());
			mChapterEff:setLocalZOrder(-1);
		--end
	end
end

function PageView_OnTouch(_sender)
	_G.print("i'm in pageView");
	local name = _sender:getName();
	_G.print("pageName:" .. name);
	_sender = _G.CTypeCast:cast_PageView(_sender);


	local item = nil;
	local scale = 1.0;
	local color = _G.Color3B.WHITE;
	for i=0, mChapterCount-1 do
		if(i == _sender:getCurPageIndex()) then
			mCurChapterIndex = i;
			scale = 1.0;
			color = _G.Color3B.WHITE;
		else
			scale = 0.8;
			color = _G.Color3B.GRAY;
		end
		item = _sender:getPage(i);
		if(item ~= nil) then
			item:setScale(scale);
			guanqia_setItemColor(item, color);
		end
	end

	--_sender:scrollToPage(mCurChapterIndex);

	local chapterWidget = gq_pageView_normal:getPage(mCurChapterIndex); --mGuanqiaPageView:getPage(mCurChapterIndex);
	_G.print("findButtonn:3");
	if(chapterWidget == nil) then return end
	local effWidget = _G.CTypeCast:findButton(chapterWidget, "Chapter_bg");
	if(mChapterEff ~= nil) then
		mChapterEff:removeFromParentAndCleanup(false)
		effWidget:addChild(mChapterEff);
	end
end


function dealWithItem(_index)
	_G.print("dealing with item " .. _index);
	local item = gq_pageView_normal:getPage(_index);--mGuanqiaPageView:getPage(_index);
	if(item == nil) then
		return;
	end

	--data
	local chapterId = item:getUserString("chapterId");
	local chapterData = _G.GuanKaChapterTable():getItemById(chapterId);
	local name = chapterData.name;
	local remark = chapterData.remark;
	local chapterNum = chapterData.chapterNum;
	local isFinished = chapterData.isFinished;
   --	_G.print("chapterId:" .. chapterId .. ";isFinished:" .. isFinished);
	local isOpen = chapterData.isOpen;
	local iconId = chapterData.iconId;
	local bgId = chapterData.resId;

	--widget
	local Chapter_title = _G.CTypeCast:findText(item, "Chapter_title");
	local Chapter_num = _G.CTypeCast:findTextBMFont(item, "Chapter_num");
	local Chapter_starNum = _G.CTypeCast:findTextBMFont(item, "Chapter_starNum");
	local Chapter_icon = _G.CTypeCast:findImageView(item, "Chapter_icon");
	_G.print("findButtonn:4");
	local Chapter_bg = _G.CTypeCast:findButton(item, "Chapter_bg");


	--setting
	_G.print("iconId, bgId:", iconId, bgId);
	Chapter_bg:loadTextureNormal(bgId);
	Chapter_bg:loadTexturePressed(bgId);
	Chapter_bg:restoreLastContentSize();
	Chapter_icon:loadTexture(iconId);
	Chapter_num:setString(chapterNum);
	Chapter_title:setString(name);
	-- if(isFinished == false) then
	-- 	Chapter_starNum:setString("0/30");
	-- else
		local starNum 		= 0;
		local levelCount 	= _G.GuanKaLevelTable():getLCbyChapterId(chapterId);	--LC:Level Count
		local baseLevelId 	= _G.GuanKaLevelTable():getBLbyChapterId(chapterId);    --BL:Base Level
		
		_G.print("levelCount:"..levelCount)
		_G.print("baseLevelId:"..baseLevelId)
		
		for i = 1, levelCount do
			local levelData = _G.GuanKaLevelTable():getItemById(baseLevelId + i -1);
			starNum = starNum +  levelData.grade;--levelData.grade;  目前设置为满星3
		end 
		local starTotalNum  = levelCount * 3;
		local starNumText   = starNum .. "/" .. starTotalNum;
		Chapter_starNum:setString(starNumText);
	--end

end

function chapterBtn_onClick(_sender)
	local index = _sender:getUserString("chapterIndex");
	index = _G.tonumber(index);
	local curIndex = gq_pageView_normal:getCurPageIndex();--mGuanqiaPageView:getCurPageIndex();
	_G.print("index:" .. index .. ";curIndex:" .. curIndex);

	if(index == curIndex) then
		local item = gq_pageView_normal:getPage(index); --mGuanqiaPageView:getPage(index);
		local chapterId = item:getUserString("chapterId");
		local chapterData = _G.GuanKaChapterTable():getItemById(chapterId);			
		_G.UIManager():getUIViewByName("guanqia_xuanguan"):setUserString("SrcUIName", this:getName());
		_G.UIManager():FireEvent1f(_G.UE_SHOW, chapterId, "guanqia_xuanguan");
		gq_pageView_normal:removeAllPages(); 
		this:hide(); --选关是本地处理，page自己隐藏就好
	else
		mCurChapterIndex = index;
		gq_pageView_normal:scrollToPage(index);  --mGuanqiaPageView:scrollToPage(index);
	end
end

--pageview中的layout不知道为什么不能整体设置颜色，我这里写个方法，对layout中的所有控件设置颜色
function guanqia_setItemColor(_item, _color)
	if(_item ~= nil) then
		local bg = _G.CTypeCast:findButton(_item, "Chapter_bg");
		local icon = _G.CTypeCast:findImageView(_item, "Chapter_icon");
		local img = _G.CTypeCast:findImageView(_item, "Image_5");
		local num = _G.CTypeCast:findTextBMFont(_item, "Chapter_num");

		bg:setColor(_color);
		icon:setColor(_color);
		img:setColor(_color);
		num:setColor(_color);
	end
end

function jingying_unLockCheck()
	local secListSize = _G.GuanKaLevelTable():getSecondRaidListSize();
	_G.print("---secondGuanSize:" .. secListSize .. "----");
	--没有打精英，精英关卡数为1，出现了进入精英关卡但没有章节icon，注掉这段ok
	--if(secListSize > 0) then  
	--	mIsJingYingOpen = true;
	--else
		mIsJingYingOpen = false;

		local chapterId, levelId = _G.common_openJingyingNextLevel_judge();
		if(levelId ~= -1) then
			mIsJingYingOpen = true;
		end
	--end

	if(mIsJingYingOpen == true) then
		gq_jingyingBtn:setColor(_G.Color3B.WHITE);
	else
		gq_jingyingBtn:setColor(_G.Color3B.GRAY);
	end
end

function showSingleGuide(_flag)
	local chapterWidget = gq_pageView_normal:getPage(mCurChapterIndex);
	if chapterWidget == nil then return end
	local effWidget = _G.CTypeCast:findButton(chapterWidget, "Chapter_bg");
	
	if _flag ~= nil and _flag == false then
		_G.SuperTools():removeWidgetEffect(effWidget);
		mChapterEff = nil;
		return;
	end
	
	local ret = _G.GuideManager():isFinishAllGuide();
	_G.print("===============showSingleGuide :".._G.btoa(ret));
	if _G.btoa(ret) == "0" then return end
	
	local fromUIName = this:getUserString("FromUIName", true);
--	if fromUIName ~= "main" then return end
	
	local levelData = _G.GuanKaLevelTable():getItemById(mCurLevelId);
	if levelData == nil then 
		return;
	end
	
	if levelData.chapterId == 200 then
--		_G.GuideSManager():trigger(0, 3, true);
--		_G.SuperTools():removeWidgetEffect(effWidget);
		_G.SuperTools():playUiEffectNode(40066, effWidget, this:getName());
		mChapterEff = _G.SuperTools():playUiEffectNode(40040, effWidget, this:getName());
		mChapterEff:setLocalZOrder(-1);
	else
--		_G.SuperTools():removeWidgetEffect(effWidget);
	end
end