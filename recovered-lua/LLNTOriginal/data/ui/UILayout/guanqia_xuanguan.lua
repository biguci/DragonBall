local mCurChapterId		= 200;
local mBaseLevelId		= nil;
local mChapteterData 	= nil;
local mLevelListSize	= 0;
local mLevelItemsData	= {};  --0开始
local mBaoXiang			= {};
local mStarNum			= 0;
local mStartPos			= 0;
local mLoadingBar		= nil;
local mHp				= 0;
local mSelLevelIndex    = 0;

local mIsWin 			= 0;  --是否获胜，用于决定是否有关卡缓慢上升动画
local action 			= nil;
local mBoxActionAry   	= {};
local mBuchongtiliCMD   = nil;

local xiaozhushou_text = "";

local showGuideWidgets = {};
local xg_diamond
local xg_hp
local xg_hpMax
local gq_xg_itemList
local goto_other_panel
local xiaozhushou_Btn_redpoint

local Red_Status;
local mTipsAction;
local gq_rewardTips;
local gq_rewardTipsText;

function init()
	local rootNode = this:getLayout();
	xg_diamond = _G.CTypeCast:findText(rootNode, "xg_diamond");
	xg_hp = _G.CTypeCast:findText(rootNode, "xg_hp");
	xg_hpMax = _G.CTypeCast:findText(rootNode, "xg_hpMax");
	gq_xg_itemList = _G.CTypeCast:findListView(rootNode, "gq_xg_itemList");
	goto_other_panel = _G.CTypeCast:findLayout(rootNode, "goto_other_panel");
	xiaozhushou_Btn_redpoint = _G.CTypeCast:findImageView(rootNode, "xiaozhushou_Btn_redpoint");
	gq_rewardTips= _G.CTypeCast:findImageView(rootNode, "gq_rewardTips")
	gq_rewardTipsText= _G.CTypeCast:findText(rootNode, "gq_rewardTipsText")
	meitili_txt = _G.CTypeCast:findText(rootNode, "meitili_txt")

	action = this:getActionTimeline();

	--初始化宝箱
	for i=1, 3 do 
		mBaoXiang[i] = {};
		mBaoXiang[i].bx 	= _G.CTypeCast:findButton(rootNode, "gq_xg_bx_" .. i);
		mBaoXiang[i].text   = _G.CTypeCast:findText(rootNode, "gq_xg_bx_text_" .. i);
		mBaoXiang[i].status = 0;
		mBaoXiang[i].rewardId = -1;
		mBaoXiang[i].needStar = 10 * i;
		mBaoXiang[i].eff = nil;
	end

	mBaoXiang[1].normal = 5140;
	mBaoXiang[1].pressed = 5141;
	mBaoXiang[2].normal = 5142;
	mBaoXiang[2].pressed = 5143;
	mBaoXiang[3].normal = 5144;
	mBaoXiang[3].pressed = 5145;

	--初始化loadingBar
	mLoadingBar = _G.CTypeCast:findLoadingBar(rootNode, "gq_xg_loadingBar");

	--mCurChapterId = 200; --默认为普通第一章ID
	
	--体力补充panel
	goto_other_panel:setVisible(false);

	for i=1,3 do
		mBaoXiang[i].bx:stopAllActions();
		mBoxActionAry[i] = action:clone();
		mBaoXiang[i].bx:runAction(mBoxActionAry[i]);
	end

	gq_rewardTips:stopAllActions();
	mTipsAction = action:clone();
	gq_rewardTips:runAction(mTipsAction);

	meitili_txt:setString(_G.TextManager():getText("havenopower"))
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)
	if _ue == _G.UE_SHOW then  --进入界面或者战斗结束->显示界面
		goto_other_panel:setVisible(false);
		if(_arg0 ~= -1) then  		--主界面进入关卡选关使用的是当前已打关卡，
			mCurChapterId = _arg0;  --而战斗返回关卡选关使用的是进入战斗前的关卡（传-1参数）
			mIsWin = 0;
		else
			mIsWin = _arg1;  --0 fail  1 win
		end
		_G.print("curChapter:" .. mCurChapterId);
		initData(mCurChapterId);

		_G.battle_setFightType(1); --设置当前战斗类型
		_G.MyTimer():registerAgent("showGuideTips", "showGuideTips", this:getName(), 0.2, 1);
		this:show();

	elseif _ue == _G.UE_HIDE then
		_G.SuperTools():removeUIEffect(this:getName());
		this:hide();
	elseif _ue == _G.UE_RECEIVE_BROADCAST then

	elseif(_ue == _G.UE_REAPOINT_UPDATE) then
		Red_Status = _G.tonumber(_arg0);
		xiaozhushou_text = _arg1;
	elseif(_ue == _G.UE_UPDATE) then  --扫荡完成->更新界面
		--_G.print("update xuangguan: arg0:" .. _arg0 .. "; mSelLevelIndex:" .. mSelLevelIndex);
		if(_arg0 == 1) then --加个参数，弹出冒险/体力补充窗口专用
			goto_other_panel:setVisible(true);
			return;
		elseif (_arg0 == "FinishGuild_UpdateTips") then
			showGuideTips();
			return;
		end
		if(mSelLevelIndex ~= -1) then
			updateData();
		end
	end
end

function onLoadJson(_result, _jsonString)

end

function onClick(_sender)
	local name = _sender:getName();
	_G.print("widget name: " .. name);

	--click bx
	for i=1, #mBaoXiang do
		if(_sender == mBaoXiang[i].bx) then
			onClickBaoXiang(i);
			return;
		end
	end

	--click others
	if(name == "btn_back") then
		_G.print("back to guanqia");
		_G.UIManager():FireEvent(_G.UE_SHOW2, "guanqia_page");
		gq_xg_itemList:removeAllItems();
		this:close();
	elseif(name == "xg_diamondBtn") then
		_G.UIManager():FireEvent(_G.UE_SHOW, "chongzhi");
	elseif(name == "xg_hpBtn") then
		local msg = "player:buyPower"
	 	_G.sendC2SCmd(msg);
	 	_G.SuperTools():showDamper_Net(true);
	elseif(name == "xiaozhushou_Btn") then
		_G.UIManager():FireEvent1s(_G.UE_SHOW, xiaozhushou_text, "tanchu_xiaozhushou");
	elseif(name == "goto_other_panel") then
		goto_other_panel:setVisible(false);
	elseif(name == "tili_btn") then
		--保存cmd，在这里发送，因为补充体力弹窗是服务器控制的
		mBuchongtiliCMD = "chapter:sweep:"..2000 ..":"..1;  --实际上并不会去扫荡关卡，因为体力不足，我们要的是弹出体力补充界面，嘻嘻
		_G.sendC2SCmd(mBuchongtiliCMD);
		goto_other_panel:setVisible(false);
	elseif(name == "maoxian_btn") then
		local lv = _G.UserManager():getLevel();
		if(lv >= 12) then
			_G.UIManager():getUIViewByName("zhujiemian_tansuo"):setUserString("SrcUIName", this:getName());
			_G.UIManager():FireEvent(_G.UE_SHOW, "zhujiemian_tansuo");
		else
			local content = _G.TextManager():getText("risk_unlock");
			_G.UIManager():FireEvent3s(_G.UE_SHOW, content, "", "", "tanchukuang");
		end
		goto_other_panel:setVisible(false);
	end
end

--action回调接口
function ActionTimeLine_onFinished(_animationName, _key)
	_G.print("==============_animationName:".._animationName.."   _key:".._key);
	if _key == "BasicAction" then
		if _animationName == "animation0" then
--			_G.MyTimer():registerAgent("showGuideTips", "showGuideTips", this:getName(), 0.2, 1);
		end
	end
end

function onClickBaoXiang(_index)
	_G.print("bxbxbxbxbxbxbxb");
	local status 	= mBaoXiang[_index].status;
	local rewardId 	= mBaoXiang[_index].rewardId;
	local needStar 	= mBaoXiang[_index].needStar;
	local rewardType = _index; 	--乱斗是作为widget的userdata
	
	if(status == 0) then
		--到奖励介绍界面
		if(rewardId ~= -1) then
			_G.print("jieshao reward");
		_G.UIManager():FireEvent4f(_G.UE_SHOW, rewardId, rewardType, needStar, mStarNum, "tanchukuang_qingtongjiangli");	
		else
			_G.print("reward is null");
		end
		return;
	elseif(status == 1) then 
		--到获取奖励界面
		_G.print("get reward:" .. mBaoXiang[_index].pressed);
		mBaoXiang[_index].bx:loadTextureNormal(mBaoXiang[_index].pressed);

		local chapterData = _G.GuanKaChapterTable():getItemById(mCurChapterId);
		local reward = chapterData:getChapterReward(_index - 1);
		reward.mStatus = 2;
		mBaoXiang[_index].status = reward.mStatus;

		_G.SuperTools():removeEffectNode(mBaoXiang[_index].eff);
		mBaoXiang[_index].eff = nil;

		if(mBoxActionAry[_index] ~= nil and mBoxActionAry[_index]:isPlaying() == true) then
			mBoxActionAry[_index]:gotoFrameAndPause(0);
		end

		_G.sendC2SCmd("guanGift:takeReward:"..rewardId);
		_G.SuperTools():showDamper_Net(true);

		if(_index == 3) then
			gq_rewardTips:setVisible(false);
		end 
		return;
	elseif(status == 2) then
		_G.print("reward has been lingqu")
		--_G.UIManager():FireEvent3s("已经领取", "", "", "tanchukuang");
		return;
	end
end

function initData(_chapterId)
	if(_chapterId ~= -1) then
		mCurChapterId = _chapterId;
		_G.print("current chapter is Chapter_" ..  mCurChapterId);
	else 
		_G.print("chapterId is wrong");
		return;
	end

	if(Red_Status == 1) then
		xiaozhushou_Btn_redpoint:setVisible(true);
	else
		xiaozhushou_Btn_redpoint:setVisible(false);
	end

	mStarNum = 0;
	mStartPos = 0;

	mChapteterData = _G.GuanKaChapterTable():getItemById(mCurChapterId);
	if(mChapteterData) then
		mLevelItemsData = {};
		showGuideWidgets = {};
		
		mBaseLevelId 	= _G.GuanKaLevelTable():getBLbyChapterId(mCurChapterId);
		mLevelListSize 	= _G.GuanKaLevelTable():getLCbyChapterId(mCurChapterId);

		local layer = _G.UIManager():getUIViewByName("Item_xuanguan"):getLayout():findChildByName("item_xg_layout");
		layout = _G.CTypeCast:cast_Layout(layer);
	
		local xuanguan_reward_txt = layout:findChildByName("xuanguan_reward_txt")
		local xuanguan_nums_txt = layout:findChildByName("xuanguan_nums_txt")

		xuanguan_reward_txt = _G.CTypeCast:cast_Text(xuanguan_reward_txt);
		xuanguan_nums_txt = _G.CTypeCast:cast_Text(xuanguan_nums_txt);

		xuanguan_reward_txt:setString(_G.TextManager():getText("reward"))  
		xuanguan_nums_txt:setString(_G.TextManager():getText("left_count"))

		gq_xg_itemList:removeAllItems();

		if(mLevelListSize > 0) then
			for i = 0,  mLevelListSize-1 do
				_G.print("add customItem" .. i);
				local newLayout = layout:clone();
				
				--插入新item
				gq_xg_itemList:pushBackCustomItem(newLayout);

				local tiaozhan_btn	= newLayout:findChildByName("item_xg_tiaozhan");
				local saodang_btn	= newLayout:findChildByName("item_xg_saodang");
				local replacehero_btn	= newLayout:findChildByName("item_xg_replacehero");

				showGuideWidgets[i] = tiaozhan_btn;
				
				mLevelItemsData[i] = {};
				mLevelItemsData[i].tiaozhanBtnName 	= tiaozhan_btn:getName();
				mLevelItemsData[i].saodangBtnName 	= saodang_btn:getName();
				mLevelItemsData[i].levelId  		= mBaseLevelId + i;
			end
		end

		--更新list
		if(mLevelListSize > 0) then
			for i=0, mLevelListSize-1 do
				local levelId = mLevelItemsData[i].levelId;
				updateItemData(levelId, 0);
			end
		end

		--定位
		if(mIsWin == 0) then  --刚进入或者失败返回 关卡选关，都不做缓慢上升，直接定位
			_G.print("fail");
			_G.print("mStartPos:" .. mStartPos);	
			if(mStartPos <= 2) then
				gq_xg_itemList:jumpToTop();
				_G.print("jumpToTop");
			elseif(mStartPos > mLevelListSize -2) then
				gq_xg_itemList:jumpToBottom();
				_G.print("jumpToBottom");
			else
				local percent = (mStartPos - 0) / mLevelListSize * 100; 
				gq_xg_itemList:jumpToPercentVertical(percent);
				_G.print("jump as percent");
			end
		else
			_G.print("win");
			if(mStartPos <= 2) then
				gq_xg_itemList:jumpToTop();
			elseif(mStartPos == 10) then
				gq_xg_itemList:jumpToBottom();
			else
				local percent = (mStartPos - 1) / mLevelListSize * 100; 
				gq_xg_itemList:jumpToPercentVertical(percent);
				gq_xg_itemList:scrollToItem(mStartPos- 0, _G.Vec2(0,0), _G.Vec2(0,0), 1.0);
			end
		end




		--更新奖励
		updateReward(_chapterId);

		--更新玩家体力
		local hp = _G.UserManager():getHp();
		local hpMax = _G.UserManager():getHpMax();
		if(hp > hpMax) then
			xg_hp:setTextColor(_G.Color4B.GREEN);
		else
			xg_hp:setTextColor(_G.Color4B.WHITE);
		end
		xg_hp:setString(hp);
		xg_hpMax:setString("/" .. hpMax);

		local diamond = _G.UserManager():getRmb();
		xg_diamond:setString(diamond);
	end
end

function updateItemData(_levelId, _isSaodang)  --是否扫荡： 0否，1是
	local item = nil;
	local index = 0;
	for i=0, mLevelListSize-1 do 
		if(mLevelItemsData[i].levelId == _levelId) then
			item = gq_xg_itemList:getItem(i);
			index = i;
		end
	end

	local levelData;
	if(item ~= nil) then
		levelData = _G.GuanKaLevelTable():getItemById(_levelId);
	

		if(levelData) then
			local item_xg_touxiang 		= _G.CTypeCast:findImageView(item, "item_xg_touxiang");
			local item_xg_txKuang		= _G.CTypeCast:findImageView(item, "item_xg_txKuang");
			local item_xg_description 	= _G.CTypeCast:findText(item, "item_xg_description");
			local item_xg_power			= _G.CTypeCast:findText(item, "item_xg_power");
			local item_xg_teamexp		= _G.CTypeCast:findText(item, "item_xg_teamexp");
			local item_xg_money			= _G.CTypeCast:findText(item, "item_xg_money");
			local item_xg_reward   		= _G.CTypeCast:findImageView(item, "item_xg_reward");
			local item_xg_rewardNum     = _G.CTypeCast:findText(item, "item_xg_rewardNum");
			local item_xg_sycs			= _G.CTypeCast:findText(item, "item_xg_sycs");
			local item_xg_saodang 		= _G.CTypeCast:findButton(item, "item_xg_saodang");
			local item_xg_replacehero 		= _G.CTypeCast:findButton(item, "item_xg_replacehero");
			local item_xg_tiaozhan 		= _G.CTypeCast:findButton(item, "item_xg_tiaozhan");
			local item_xg_star 	= {};
			item_xg_star[1]		= _G.CTypeCast:findImageView(item, "item_xg_star_1");
			item_xg_star[2]		= _G.CTypeCast:findImageView(item, "item_xg_star_2");
			item_xg_star[3]		= _G.CTypeCast:findImageView(item, "item_xg_star_3");


			--关卡头像
			local icon = _G.SuperTools():itoa(levelData.icon);
			_G.print("tx icon: " .. icon);
			item_xg_touxiang:loadTexture(icon);

			--关卡头像框
			if(levelData.type == 0) then
				item_xg_txKuang:loadTexture(5029);
			else
				item_xg_txKuang:loadTexture(5016);
			end

			--关卡描述
			item_xg_description:setString(levelData.remark);

			--关卡消耗能量
		 	item_xg_power:setString(levelData.power);
		 	_G.print("power:" .. levelData.power);

			--关卡团队经验
			item_xg_teamexp:setString("x" .. levelData.teamExp);

			--关卡金币
			item_xg_money:setString("x" .. levelData.money);

			--关卡奖励3
			local rewardId = _G.GuanKaLevelTable():getRewardId(levelData);   --再从item表里拿imgId
			local itemData = _G.ItemTable():getItemById(rewardId);
			local itemImgId = -1;
			if(itemData ~= nil) then
				itemImgId = itemData.photoId;
			end 
			_G.print("itemImgId :" .. itemImgId);
			if(itemImgId ~= -1) then	
				item_xg_reward:setVisible(true);
				item_xg_rewardNum:setVisible(true);
				item_xg_reward:loadTexture(itemImgId);
				item_xg_reward:setUserString("id", rewardId);
			else
				item_xg_reward:setVisible(false);
				item_xg_rewardNum:setVisible(false);
			end

			--挑战次数
			local fightTimes = levelData.fightTimes; --已打次数
			local fightTotalTimes = 0;  --= levelData.fightTotalTimes; --总次数]
			if(levelData.type == 0) then
			 	fightTotalTimes = 10;
			else 
			 	fightTotalTimes = 30;
			end
			fightTimes = fightTotalTimes - fightTimes; --可打次数
			item_xg_sycs:setString(fightTimes .. "/" .. fightTotalTimes);

			--关卡是否开放
			local isOpen = levelData.isOpen;
			if(isOpen == 1) then
			 	mStartPos = mStartPos + 1;
			 	_G.SuperTools():batchSetColor(item, _G.Color3B.WHITE);
			 	item_xg_sycs:setVisible(true);
			 	item_xg_tiaozhan:setEnabled(true);
			 	item_xg_reward:setEnabled(true);
			 	item_xg_replacehero:setEnabled(true);
			else 
			 	_G.SuperTools():batchSetColor(item, _G.Color3B.GRAY);
			 	item_xg_sycs:setVisible(false);
			 	item_xg_tiaozhan:setEnabled(false);
			 	item_xg_reward:setEnabled(false);
			 	item_xg_replacehero:setEnabled(false);
			end

			 --关卡是否可以扫荡
			local grade = levelData.grade;
			item_xg_saodang:setVisible(grade == 3);
			item_xg_replacehero:setVisible(grade < 3);

			 --关卡的星星
			if(_isSaodang == 0) then
				for i = 1, 3 do 
					if(grade >= i) then
						item_xg_star[i]:loadTexture("5023");
					else 
						item_xg_star[i]:loadTexture("5033");
					end
				end
				mStarNum = mStarNum + grade;
				_G.print("starnum = " .. mStarNum);
			end

		else
			_G.print("levelData is null");
		end
	else
		_G.print("item is null");
	end
end

function updateReward(_chapterId)
	local chapterData = _G.GuanKaChapterTable():getItemById(_chapterId);
	--没有宝箱奖励的数据
	--从场景表里拿到宝箱相关信息 needStar和bxStatus
	_G.print("update reward");

	for i=1,3 do
		if(mBoxActionAry[i] ~= nil and mBoxActionAry[i]:isPlaying() == true) then
			mBoxActionAry[i]:gotoFrameAndPause(0);
		end
	end


	for i=1, #mBaoXiang do
		local reward = chapterData:getChapterReward(i - 1);
		
		if(reward == nil) then
			_G.print("reward is null");
			return	
		end

		--宝箱打开/关闭
		local needStar = reward.mNeedStar;
		local bxStatus = reward.mStatus; --宝箱状态 0: 未达标，1：未领取， 2：已领取
		local rewardId = reward.mId;
		local rewardTips = reward.mTips;
		if(i == 3) then
			if(bxStatus ~= 2) then
				if(rewardTips == "" or rewardTips == nil or rewardTips == "0") then
					gq_rewardTips:setVisible(false);
				else
					gq_rewardTips:setVisible(true);
					_G.print("rewardTips:" .. rewardTips);
					gq_rewardTipsText:setString(rewardTips);
				end
			end
		end

		if(mStarNum >= needStar and bxStatus ~= 2) then 
			_G.print("bx" .. i .. " can be used");
			reward.mStatus = 1;
			bxStatus = reward.mStatus;

			mBaoXiang[i].bx:loadTextureNormal(mBaoXiang[i].normal);  --0: local, 1: plist
			mBaoXiang[i].bx:loadTexturePressed(mBaoXiang[i].pressed);

			--bx可领取特效    特效太卡，现在关掉，换成抖动动画
			--mBaoXiang[i].eff = _G.SuperTools():playUiEffectNode(40043, mBaoXiang[i].bx);
			--mBaoXiang[i].eff:setLocalZOrder(-1);
			if(mBoxActionAry[i] ~= nil and mBoxActionAry[i]:isPlaying() == false) then
				mBoxActionAry[i]:play("animation02", true);
			end

			if(mTipsAction ~= nil  and mTipsAction:isPlaying() == false) then
				mTipsAction:play("animation1", true);
			end

		elseif(mStarNum >= needStar and bxStatus == 2) then
			_G.print("bx" .. i .. " has been used");
			mBaoXiang[i].bx:loadTextureNormal(mBaoXiang[i].pressed); --都是open图
			mBaoXiang[i].bx:loadTexturePressed(mBaoXiang[i].pressed);

			_G.SuperTools():removeEffectNode(mBaoXiang[i].eff);
			mBaoXiang[i].eff = nil;

			if(mBoxActionAry[i] ~= nil and mBoxActionAry[i]:isPlaying() == true) then
				mBoxActionAry[i]:gotoFrameAndPause(0);
			end		

			if(mTipsAction ~= nil and mTipsAction:isPlaying() == true) then
				mTipsAction:gotoFrameAndPause(0);
			end
			if(i == 3) then 
				gq_rewardTips:setVisible(false);
			end
 

		else 
			_G.print("bx" .. i .. " can't be used");
			mBaoXiang[i].bx:loadTextureNormal(mBaoXiang[i].normal); --都是close图
			mBaoXiang[i].bx:loadTexturePressed(mBaoXiang[i].normal);

			_G.SuperTools():removeEffectNode(mBaoXiang[i].eff);
			mBaoXiang[i].eff = nil;

			if(mBoxActionAry[i] ~= nil and mBoxActionAry[i]:isPlaying() == true) then
				mBoxActionAry[i]:gotoFrameAndPause(0);
			end

			if(mTipsAction ~= nil and mTipsAction:isPlaying() == false) then
				mTipsAction:play("animation1", true);
			end
		end

		--宝箱文字
		local bxStr;
		if(mStarNum > needStar) then
			bxStr = needStar .. "/" .. needStar;
		else 
			bxStr = mStarNum .. "/" .. needStar;
		end
		_G.print(bxStr);
		mBaoXiang[i].text:setString(bxStr);

		mBaoXiang[i].status 	= bxStatus;
		mBaoXiang[i].rewardId 	= rewardId;
		mBaoXiang[i].needStar 	= needStar;
	end

	--宝箱loadingBar
	local percent = mStarNum / 30 * 100;
	mLoadingBar:setPercent(percent);
end

function updateData()
	--更新item
	if(#mLevelItemsData <=0) then
		return;
	end

	local levelId = mLevelItemsData[mSelLevelIndex].levelId;  --扫荡完调用udpate，挑战完调show
	updateItemData(levelId, 1);

	--更新能量等
	local hp = _G.UserManager():getHp();
	local hpMax = _G.UserManager():getHpMax();
	xg_hp:setString(hp);
	xg_hpMax:setString("/" .. hpMax)

	local diamond = _G.UserManager():getRmb();
	xg_diamond:setString(diamond);

	-- --更新奖励
	-- updateReward(mCurChapterId);
end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	local name = _touchSender:getName();
	_G.print("========ListView_onTouch _lastIndex:".._lastIndex.."  _curIndex:".._curIndex.."  name:"..name);
	if(name == "item_xg_tiaozhan") then
		mSelLevelIndex = _curIndex;
		--关卡数据
		local levelId = mLevelItemsData[_curIndex].levelId;
		local levelData = _G.GuanKaLevelTable():getItemById(levelId);
		local fightTimes = levelData.fightTimes;
		local levelType = levelData.type;
		if(levelType == 0) then
	 		fightTotalTimes = 10;
		else 
	 		fightTotalTimes = 30;
	 	end
		local userHp = _G.UserManager():getHp();
		local needHp = levelData.power;
		local canFightTimes = _G.math.floor(userHp / needHp);
		local teamSize = _G.TeamManager():getMemberNum();
		local str = "";
		local isNull = true;
		for i=0, teamSize-1 do
			local heroId = _G.TeamManager():getHeroIdByIndex(i);
			str = str..heroId;
			if i ~= teamSize-1 then
				str = str.."#";
			end

			if(heroId ~="") then
				isNull = false;
				-- 保存出战英雄的相关信息
				--heroMgr:saveHeroInfoBeforFight(heroId)
			end
		end

		if(isNull) then
			local content = _G.TextManager():getText("nohero");
			_G.UIManager():FireEvent3s(_G.UE_SHOW, content, "", "", "tanchukuang");
			return;
		else
			--体力值判断，更改了体力补充流程
			if(userHp < 10) then
				goto_other_panel:setVisible(true);
			else
				_G.GuanKaLevelTable():setCurLevelId(levelId);
				local fightStr = "chapter:in:"..levelId..":"..str;
				_G.CPacketManager:sendC2SCmd(fightStr);
				
				_G.print("fightStr:"..fightStr);

				_G.SuperTools():showDamper_Net(true);	--显示loading
				
				--保存进入战斗前需要隐藏的脚本名，战斗加载过程中会隐藏
				_G.UIManager():addFightHideUI("guanqia_xuanguan");
				_G.UIManager():addFightHideUI("main");  --选关的时候进入队伍->背包，关闭的时候会导致主界面显示，进入战斗前手动隐藏吧
				return;
			end
		end
	elseif(name == "item_xg_saodang") then
		mSelLevelIndex = _curIndex;
		--关卡数据
		local levelId = mLevelItemsData[mSelLevelIndex].levelId;
		local levelData = _G.GuanKaLevelTable():getItemById(levelId);
		local fightTimes = levelData.fightTimes;
		local levelType = levelData.type;
		if(levelType == 0) then
	 		fightTotalTimes = 10;
		else 
	 		fightTotalTimes = 30;
	 	end
		local userHp = _G.UserManager():getHp();
		local needHp = levelData.power;
		local canFightTimes = _G.math.floor(userHp / needHp);
	
		local leftTimes = fightTotalTimes - fightTimes;
		local times = 10;
		if(canFightTimes > leftTimes or canFightTimes == 0) then   --可打次数大于剩余次数，选择剩余次数；可打次数为0,，选择剩余次数
			canFightTimes = leftTimes;
		end

		if(canFightTimes < times) then
			times = canFightTimes;
		end

		if(times <= 0) then  --挑战剩余0次的时候，应该显示扫荡10次的，但是由于cmd发出去，服务器不会对挑战次数做判断，所以我还是先注释掉
			times = 10;
		end

	--	local content2 = "是否要对当前关卡进行";
	--	local content1 = "次扫荡？";
		local content = _G.TextManager():getText2("sweep",times);
		local okCmd = nil;
		if(userHp < 10) then
			okCmd = "guanqia:tilibuzu";  --体力不足
			mBuchongtiliCMD = "chapter:sweep:"..levelId..":"..times;  --实际上并不会去扫荡关卡，因为体力不足，我们要的是弹出体力补充界面，嘻嘻
		else
			okCmd = "chapter:sweep:"..levelId..":"..times;
		end
		_G.UIManager():FireEvent3s(_G.UE_SHOW, content, "", okCmd, "tanchukuang");
	elseif(name == "item_xg_reward") then
		local itemId = _touchSender:getUserString("id");
		_G.print("itemId:" .. itemId);
		_G.UIManager():FireEvent1s(_G.UE_SHOW, itemId, "tanchu_tips");
	elseif(name == "item_xg_replacehero") then
		local levelId = mLevelItemsData[_curIndex].levelId;
		
		local friendNum = _G.FriendManager():getFriendInfoSize();
		if friendNum < 1 then
			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("friends_tips29"), "", "", "tanchukuang");
		else
			_G.UIManager():FireEvent2s(_G.UE_SHOW, levelId, _curIndex, "friendsys_replacehero");
		end
	end
end

function showGuideTips()
	for i = 0, #showGuideWidgets do
		_G.SuperTools():removeWidgetEffect(showGuideWidgets[i]);
	end
	
	local ret = _G.GuideManager():isFinishAllGuide();
	_G.print("===============showGuideTips :".._G.btoa(ret));
	if _G.btoa(ret) == "0" then return end
	
	local count = 0;
	_G.print("==========mLevelListSize:"..mLevelListSize);
	if mLevelListSize > 0 then
		for i = 0, mLevelListSize - 1 do
			local levelId = mLevelItemsData[i].levelId;
			_G.print("========"..i.."==levelId:"..levelId);
			local levelData = _G.GuanKaLevelTable():getItemById(levelId);
			local isOpen = levelData.isOpen;
			_G.print("========"..i.."==isOpen:"..isOpen);
			if isOpen == 1 then
				count = count + 1;
			end
		end
	end

	local curLevelId = _G.GuanKaLevelTable():getCurLevelId();
	local levelData = _G.GuanKaLevelTable():getItemById(curLevelId);
	if levelData == nil then 
		return;
	end
	
	if levelData.chapterId == 200 and count ~= 0 then
	--	_G.GuideSManager():trigger(count, 3, true);
		_G.SuperTools():playUiEffectNode(40066, showGuideWidgets[count - 1], this:getName());
	end
end