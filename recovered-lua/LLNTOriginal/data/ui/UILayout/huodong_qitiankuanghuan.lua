local DAY_BTN_NORMAL_ID = 10304;
local DAY_BTN_PRESS_ID = 10305;
local GROUP_BTN_NORMAL_ID = 10308;
local GROUP_BTN_TOP_PRESS_ID = 10309;
local GROUP_BTN_BOTTOM_PRESS_ID = 10311;
local GROUP_BTN_PRESS_ID = 10310;
local QIANWANG_ID = 8403;
local LINGQU_ID = 8095;
local TOTAL_HUODONG_COUNT = 70;

local qitianDayBtnAry = {};
local qitianDayLockAry = {};
local qitianDayRedPoint = {};
local qitianGroupBtnAry = {};
local qitianGroupNameAry = {};
local qitianGroupImgAry = {};
local qitianGroupRedPoint = {};
local qitianTaskAry = {};

local taskItemLayout = nil;
local mCurDay = -1; --当前选中day
local mNowDay = -1; --目前是第几天
local mCurGroup = 1;
local mTaskType = -1;
local mCanGetFinalReward = 0; --0:不可领取 1:可领取
local mIsGetFinalReward = 0; --0:未领取 1：已领取

--英雄预览
local mFinalRewardId = nil;
local mFinalRewardStarLv = nil;

--倒计时
local mLeftTime = -1;
local qtkh_Timer = "qtkh_Timer";

local mRewardId = nil;

local mIsNeedShow = true;

local mIsFirstQianwang = true;
local rootNode;
local qitian_score;
local qitian_lingqu;
local qitian_yilingqu;
local qitian_jindu;
local qitian_daojishi;
local qitian_list
local qitian_jindutiao

local taskTab = {};
local firstQiwangPos = 0;

function init()
	rootNode = this:getLayout();
	--DAY
	qitianDayBtnAry[1] = _G.CTypeCast:findButton(rootNode, "qitian_day_1");
	qitianDayBtnAry[2] = _G.CTypeCast:findButton(rootNode, "qitian_day_2");
	qitianDayBtnAry[3] = _G.CTypeCast:findButton(rootNode, "qitian_day_3");
	qitianDayBtnAry[4] = _G.CTypeCast:findButton(rootNode, "qitian_day_4");
	qitianDayBtnAry[5] = _G.CTypeCast:findButton(rootNode, "qitian_day_5");
	qitianDayBtnAry[6] = _G.CTypeCast:findButton(rootNode, "qitian_day_6");
	qitianDayBtnAry[7] = _G.CTypeCast:findButton(rootNode, "qitian_day_7");

	--dayLock
	qitianDayLockAry[1] = _G.CTypeCast:findImageView(rootNode, "qitian_lock_1");
	qitianDayLockAry[2] = _G.CTypeCast:findImageView(rootNode, "qitian_lock_2");
	qitianDayLockAry[3] = _G.CTypeCast:findImageView(rootNode, "qitian_lock_3");
	qitianDayLockAry[4] = _G.CTypeCast:findImageView(rootNode, "qitian_lock_4");
	qitianDayLockAry[5] = _G.CTypeCast:findImageView(rootNode, "qitian_lock_5");
	qitianDayLockAry[6] = _G.CTypeCast:findImageView(rootNode, "qitian_lock_6");
	qitianDayLockAry[7] = _G.CTypeCast:findImageView(rootNode, "qitian_lock_7");

	--GROUP
	qitianGroupBtnAry[1] = _G.CTypeCast:findButton(rootNode, "qitian_group_1");
	qitianGroupBtnAry[2] = _G.CTypeCast:findButton(rootNode, "qitian_group_2");
	qitianGroupBtnAry[3] = _G.CTypeCast:findButton(rootNode, "qitian_group_3");
	qitianGroupBtnAry[4] = _G.CTypeCast:findButton(rootNode, "qitian_group_4");

	qitianGroupNameAry[1] = _G.CTypeCast:findText(rootNode, "qitian_groupName_1");
	qitianGroupNameAry[2] = _G.CTypeCast:findText(rootNode, "qitian_groupName_2");
	qitianGroupNameAry[3] = _G.CTypeCast:findText(rootNode, "qitian_groupName_3");
	qitianGroupNameAry[4] = _G.CTypeCast:findText(rootNode, "qitian_groupName_4");

	qitianGroupImgAry[1] = _G.CTypeCast:findImageView(rootNode, "qitian_groupImg_1");
	qitianGroupImgAry[2] = _G.CTypeCast:findImageView(rootNode, "qitian_groupImg_2");
	qitianGroupImgAry[3] = _G.CTypeCast:findImageView(rootNode, "qitian_groupImg_3");
	qitianGroupImgAry[4] = _G.CTypeCast:findImageView(rootNode, "qitian_groupImg_4");

	qitianDayRedPoint[1] = _G.CTypeCast:findImageView(rootNode, "qitian_dayRedPoint_1");
	qitianDayRedPoint[2] = _G.CTypeCast:findImageView(rootNode, "qitian_dayRedPoint_2");
	qitianDayRedPoint[3] = _G.CTypeCast:findImageView(rootNode, "qitian_dayRedPoint_3");
	qitianDayRedPoint[4] = _G.CTypeCast:findImageView(rootNode, "qitian_dayRedPoint_4");
	qitianDayRedPoint[5] = _G.CTypeCast:findImageView(rootNode, "qitian_dayRedPoint_5");
	qitianDayRedPoint[6] = _G.CTypeCast:findImageView(rootNode, "qitian_dayRedPoint_6");
	qitianDayRedPoint[7] = _G.CTypeCast:findImageView(rootNode, "qitian_dayRedPoint_7");

	qitianGroupRedPoint[1] = _G.CTypeCast:findImageView(rootNode, "qitian_groupRedPoint_1");
	qitianGroupRedPoint[2] = _G.CTypeCast:findImageView(rootNode, "qitian_groupRedPoint_2");
	qitianGroupRedPoint[3] = _G.CTypeCast:findImageView(rootNode, "qitian_groupRedPoint_3");
	qitianGroupRedPoint[4] = _G.CTypeCast:findImageView(rootNode, "qitian_groupRedPoint_4");

	qitian_score = _G.CTypeCast:findText(rootNode, "qitian_score");
	qitian_lingqu = _G.CTypeCast:findButton(rootNode, "qitian_lingqu");
	qitian_yilingqu = _G.CTypeCast:findImageView(rootNode, "qitian_yilingqu");
	qitian_jindu = _G.CTypeCast:findText(rootNode, "qitian_jindu");
	qitian_daojishi = _G.CTypeCast:findText(rootNode, "qitian_daojishi");
	qitian_list = _G.CTypeCast:findListView(rootNode, "qitian_list");
	qitian_jindutiao = _G.CTypeCast:findLoadingBar(rootNode, "qitian_jindutiao");

	qitian_tips_txt = _G.CTypeCast:findText(rootNode, "qitian_tips_txt");
	qitian_lefttime_txt = _G.CTypeCast:findText(rootNode, "qitian_lefttime_txt");
	qitian_score_txt = _G.CTypeCast:findText(rootNode, "qitian_score_txt");

	--TASK
	local layer = _G.UIManager():getUIViewByName("Item_huodong_qitiankuanghuan"):getLayout():findChildByName("itemLayout");
	taskItemLayout = _G.CTypeCast:cast_Layout(layer);

	qitian_tips_txt:setString(_G.TextManager():getText("qitian_tips"))
	qitian_lefttime_txt:setString(_G.TextManager():getText("left_time"))
	qitian_score_txt:setString(_G.TextManager():getText("qitian_score"))
	_G.print("qitian has been inited!!!!");
end

function onLuaEvent(_ue, _arg0)
	if(_ue == _G.UE_SHOW) then
		mCurDay = -1;
		mNowDay = -1;
		mCurGroup = 1;
		mCanGetFinalReward = 0;
		mIsFirstQianwang = true;
		firstQiwangPos = 0
		mTaskType = _arg0;
		if(false) then  --(da mo lai loai 2+3) --类型2、3的七天活动暂时不处理
			return;
		end
		_G.sendC2SCmd("task:actTaskList:" .. mTaskType .. ":" .. -1);
		_G.SuperTools():showDamper_Net(true);
		_G.SuperTools():removeAllCountDown(this:getName());
		--this:show();
	elseif(_ue == _G.UE_HIDE) then
		firstQiwangPos = 0
		qitian_list:removeAllChildren();
		_G.SuperTools():removeAllCountDown(this:getName());
		this:hide();---this:close();
	elseif(_ue == _G.UE_UPDATE_DATA) then
		mCanGetFinalReward = 0;
		mIsFirstQianwang = true;
		firstQiwangPos = 0;
		--mTaskType = _arg0;
		_G.sendC2SCmd("task:actTaskList:" .. mTaskType .. ":" .. mCurDay);
		_G.SuperTools():showDamper_Net(true);
		_G.SuperTools():removeAllCountDown(this:getName());
		--this:show();
	end
end

function onClick(_sender)
	local name = _sender:getName();
	for i=1, 7 do		
		if( name == "qitian_day_" .. i) then
			_G.print("day btn");
			if(mCurDay == i) then
				return;
			end

			if(i > mNowDay) then
				local content = _G.TextManager():getText("timetips");
				_G.UIManager():FireEvent3s(_G.UE_SHOW, content, "", "", "tanchukuang");
				return;
			end

			mCurDay = i;
			mCurGroup = 1;
			_G.sendC2SCmd("task:actTaskList:" .. mTaskType .. ":" .. mCurDay);
			_G.SuperTools():showDamper_Net(true);
			qitian_onClick(mCurDay, mCurGroup);
			return;
		end
	end

	for j=1, 4 do
		if(name == "qitian_group_" .. j) then
			_G.print("mCurGroup " .. mCurGroup);
			_G.print("group btn " .. j);
			if(mCurGroup == j) then
				return;
			end
			mCurGroup = j;
			qitian_onClick(mCurDay, mCurGroup);
			return;
		end
	end

	if(name == "qitian_lingqu") then
		--判断是否可领取先
		if(mCanGetFinalReward == 1) then
			_G.sendC2SCmd("task:takeActReward:" .. mTaskType .. ":" .. mCurDay);
			_G.SuperTools():showDamper_Net(true);
			_G.UIManager():FireEvent1f(_G.UE_UPDATE_DATA, mTaskType, "huodong_qitiankuanghuan");
		else
			local content = _G.TextManager():getText("achievement");
			_G.UIManager():FireEvent3s(_G.UE_SHOW, content, "", "", "tanchukuang");
		end
	end

	if(name == "qitian_back") then
		firstQiwangPos = 0;
		qitian_list:removeAllChildren();
		_G.SuperTools():removeAllCountDown(this:getName());
		this:close();
	elseif(name == "qitian_yingxiongBtn") then
		_G.UIManager():FireEvent1s2f(_G.UE_SHOW, "templateHero", mFinalRewardId, mFinalRewardStarLv, "yingxiong_xiangqing2");
	end
end

function onLoadJson(_result, _jsonSting)
	if(_jsonSting == nil) then
		_G.print("jsonString is null");
		return;
	end

	_G.print("--- qitian kuanghuan ---");
	_G.print("jsonString:" .. _jsonSting);

	local content = _G.cjson.decode(_jsonSting);

	--data parse
	local visibleType = content["visiableType"]; --1:新角色七天活动 2：新服七天活动 3:指定时间段七天活动
	if(visibleType == 1) then
		qitian_initData_newRoleType(content);
	elseif(visibleType == 2) then
		qitian_initData_newServeType(content);
	elseif(visibleType == 3) then
		qitian_initData_specialTimeType(content);
	end
end

function qitian_initData_newRoleType(_content)
	--初始化所有成就信息
	_G.print("################## new role 7 day ############################")
	local nowDay = _content["nowDay"];
	if(nowDay > 7) then
		nowDay = 7;
	end
	mNowDay = nowDay;

	--day设置不可点击，置灰
	for i=1,7 do
		if(i <= nowDay) then
			qitianDayLockAry[i]:setVisible(false);
			qitianDayBtnAry[i]:setEnabled(true);
			_G.SuperTools():batchSetColor(qitianDayBtnAry[i], _G.Color3B.WHITE);
		else
			qitianDayLockAry[i]:setVisible(true);
			qitianDayBtnAry[i]:setEnabled(false);
			_G.SuperTools():batchSetColor(qitianDayBtnAry[i], _G.Color3B.GRAY);
		end
	end

	local finalReward = _content["finalReward"];
	mFinalRewardId = finalReward[1]["v"];
	mFinalRewardStarLv = finalReward[1]["s"];
	_G.print("heroid:" .. mFinalRewardId);
	_G.print("starLv:" .. mFinalRewardStarLv);

	local days = _content["days"];
	qitianTaskAry = {};
	for i, d in _G.ipairs(days) do  --天
		local day = d["day"];
		local groups = d["groups"];
		qitianTaskAry[i] = {};
		for j, g in _G.ipairs(groups) do --组
			local groupName = g["groupName"];
			qitianTaskAry[i][j] = {};
			qitianTaskAry[i][j].groupName = groupName;
			--qitianGroupNameAry[j]:setString(groupName);

			local acts = g["acts"];
			
			for k, a in _G.ipairs(acts) do
				local taskId = _G.tonumber(a["taskId"]);
				local status = _G.tonumber(a["status"]);  --需要根据状态将数据排序，已领取放后面
				local progress = a["progress"];
				local reward = a["reward"];

				qitianTaskAry[i][j][k] = {};
				qitianTaskAry[i][j][k].id = taskId;
				qitianTaskAry[i][j][k].status = status;
				qitianTaskAry[i][j][k].temStatus = status;
				qitianTaskAry[i][j][k].progress = progress;
				local plotTaskItem = _G.PlotTaskTable():getItemById(taskId);
				--qitianTaskAry[i][j][k].taskGotoTab = {};-- plotTaskItem.m_goto;  --goto完整字段
				qitianTaskAry[i][j][k].taskGotoTab = _G.splitToInt(plotTaskItem.m_goto, ",");
				qitianTaskAry[i][j][k].rewards = {};

				for l, r in _G.pairs(reward) do
					if(l > 2) then  --奖励展示控制在两个
						break;
					end
					local Type = r["t"];
					local ItemId = -1;
					if(Type == 4) then
						ItemId = r["id"];
					end
					local num = _G.tonumber(r["v"]);
					--_G.print("reward type:" .. Type .. " num:" .. num);

					-- if 0 == Type then 	
					-- 	ItemId = "8717"
					-- elseif 1 == Type then
					-- 	ItemId = "8719"
					-- elseif 4 == Type then
					
					--end
					qitianTaskAry[i][j][k].rewards[l] = {};
					qitianTaskAry[i][j][k].rewards[l].type = Type;
					qitianTaskAry[i][j][k].rewards[l].id = ItemId;
					qitianTaskAry[i][j][k].rewards[l].num = num;
				end
			end
			local groupRedCount = g["groupRedCount"];
			qitianTaskAry[i][j].groupRedCount = groupRedCount;
		end
		local dayRedCount = d["dayRedCount"];
		if(dayRedCount == 0 or i > mNowDay) then
			qitianDayRedPoint[i]:setVisible(false);
		else
			qitianDayRedPoint[i]:setVisible(true);
		end
	end
	--local finishRate = _content["finishRate"];
	-- qitian_jindutiao:setPercent(_G.tonumber(finishRate));
	-- qitian_jindu:setString(finishRate .. "%");
	-- if(finishRate == 100) then
	-- 	mCanGetFinalReward = 1;
	-- 	_G.SuperTools():batchSetColor(qitian_lingqu, _G.Color3B.WHITE);
	-- else
	-- 	mCanGetFinalReward = 0;
	-- 	_G.SuperTools():batchSetColor(qitian_lingqu, _G.Color3B.GRAY);
	-- end
	
	mIsGetFinalReward = _content["actTaskReward"]; --最终奖励是否已领取  0:no 1:yew
	if(mIsGetFinalReward == 1) then
		qitian_lingqu:setVisible(false);
		qitian_yilingqu:setVisible(true);
	else 
		qitian_lingqu:setVisible(true);
		qitian_yilingqu:setVisible(false);
	end

	--显示指定天-组的成就信息
	if(mCurDay ~= -1) then  
		_G.print("go die 1");
		qitian_onClick(mCurDay, mCurGroup);
	else
		mCurDay = mNowDay;
		_G.print("go die 2");
		qitian_onClick(mNowDay, 1);
	end

	mLeftTime = _content["leftSecond"];
	if(mLeftTime > 0) then
		_G.SuperTools():createCountDown(mLeftTime, qtkh_Timer, _G.UE_UPDATE_DATA, this:getName(), qitian_daojishi);
	else	
		qitian_daojishi:setString("0 " .. TextManager():getText("day") .. " 0 " .. TextManager():getText("hour") .. " 0 " .. TextManager():getText("minute") .. " 0 " .. TextManager():getText("second"));
	end

	local curScore = _content["nowScore"];
	local needScore = _content["needScore"];
	qitian_score:setString(needScore);
	qitian_jindu:setString(curScore .. "/" .. needScore);

	local finishRate = curScore / needScore;

	if(finishRate == 1) then
		mCanGetFinalReward = 1;
		_G.SuperTools():batchSetColor(qitian_lingqu, _G.Color3B.WHITE);
	else
		mCanGetFinalReward = 0;
		_G.SuperTools():batchSetColor(qitian_lingqu, _G.Color3B.GRAY);
	end
	qitian_jindutiao:setPercent(finishRate * 100);


	if(this:isShow() == false) then
		this:show();
	end
end

function qitian_initData_newServeType(_content) 

end

function qitian_initData_specialTimeType(_content)

end

-- function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
-- 	local name = _sender:getName();
-- 	_G.print("name:" .. name);
-- 	if(name == "qitian_list") then
-- 		name2 = _touchSender:getName();
-- 		if(name2 == "item_qitian_btn") then --点击“领取/前往”按钮
-- 			local taskIndex = _curIndex + 1;
-- 			_G.print("mCurDay:" .. mCurDay);
-- 			local status = qitianTaskAry[mCurDay][mCurGroup][taskIndex].status;-- _touchSender:getUserString("type");  --
-- 			local taskId = qitianTaskAry[mCurDay][mCurGroup][taskIndex].id;
-- 			local taskGotoId = qitianTaskAry[mCurDay][mCurGroup][taskIndex].taskGotoTab[1]; --一级界面跳转
-- 			local taskGotoId2 =  qitianTaskAry[mCurDay][mCurGroup][taskIndex].taskGotoTab[2]; --二级界面
-- 			_G.print("task btn: status" .. status .. " taskId:" .. taskId);
-- 			--1：未完成（前往按钮）  0：已完成未领取（领取按钮）  2：已领取（btn隐藏）
-- 			if(status == 1) then 
-- 				qitian_dealwith_btn(1, taskGotoId, taskGotoId2);
-- 			elseif(status ==0) then
-- 				qitian_dealwith_btn(0, taskId, _touchSender);
-- 				_touchSender:setEnabled(false);
-- 			end
-- 		elseif(name2 == "item_qitian_reward_1") then
-- 			local taskIndex = _curIndex + 1;
-- 			_G.print("mCurDay:" .. mCurDay);
-- 			local itemId = qitianTaskAry[mCurDay][mCurGroup][taskIndex].rewards[1].id--qitianTaskAry[mCurDay][mCurGroup][taskIndex].id;
-- 			local itemType =  qitianTaskAry[mCurDay][mCurGroup][taskIndex].rewards[1].type
-- 			_G.print("reward id:" .. itemId);
-- 			if(itemType == 4) then itemType = itemId; end
-- 			_G.UIManager():FireEvent1s(_G.UE_SHOW, itemType, "tanchu_tips");
-- 		end

-- 	end
-- end

function qitian_dealwith_btn(_type, _id, _id2)  --_id2 为二级界面id/点击控件
	--0：领取
	--1：前往 
	--……

	local lv = _G.UserManager():getLevel();
	if(_type == 1) then
		_G.print("jump to ui");
		_G.print("qianwang id:" .. _id);
		local qianwangType = _id;
		local qianwangType2 = _id2;
		if qianwangType == 1 then  --普通副本
			_G.UIManager():getUIViewByName("guanqia_page"):setUserString("SrcUIName", this:getName());
			onClick_guanqia_page(qianwangType); --直接拿主界面进关卡的方法

		elseif qianwangType == 2 then 	--精英副本
			_G.UIManager():getUIViewByName("guanqia_page"):setUserString("SrcUIName", this:getName());
			onClick_guanqia_page(qianwangType);	

		elseif qianwangType == 3 then 	--英雄界面（详情）
			_G.UIManager():getUIViewByName("yingxiong_xiangqing"):setUserString("SrcUIName", this:getName());
			_G.UIManager():FireEvent(_G.UE_SHOW, "yingxiong_xiangqing");

		elseif qianwangType == 4 then 	--裂缝飞盘
			local content = _G.TextManager():getText("unlock");
			_G.UIManager():FireEvent3s(_G.UE_SHOW, content, "", "", "tanchukuang");

		elseif qianwangType == 5 then 	--点金手
			_G.UIManager():getUIViewByName("dianjinshou"):setUserString("SrcUIName", this:getName());
			_G.UIManager():FireEvent(_G.UE_SHOW,  "dianjinshou");	

		elseif qianwangType == 6 then 	--抽扭蛋
			_G.UIManager():getUIViewByName("bianqiang_niudan"):setUserString("SrcUIName", this:getName());
			_G.UIManager():FireEvent1f(_G.UE_SHOW, qianwangType2, "bianqiang_niudan");	  --0:daoju 1:yingxiong

		elseif qianwangType == 7 then 	--精神时光屋  --服务器没做等级限制，在客户端
			if(lv >= _G.SYS_OPENLV_SPACE) then
				_G.UIManager():getUIViewByName("fuben_jingshenshiguangwu"):setUserString("SrcUIName", this:getName());
				_G.sendC2SCmd("cwsk:openMainUi");
				_G.SuperTools():showDamper_Net(true);	
			else
				_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText2("lvlimit1",_G.SYS_OPENLV_SPACE), "", "", "tanchukuang");
			end

		elseif qianwangType == 8 then 	--商店
			_G.UIManager():getUIViewByName("zhujiemian_shangdian"):setUserString("SrcUIName", this:getName());
			_G.UIManager():FireEvent1f(_G.UE_SHOW, qianwangType2, "zhujiemian_shangdian");	

		elseif qianwangType == 9 then 	--充值界面
			_G.UIManager():getUIViewByName("chongzhi"):setUserString("SrcUIName", this:getName());
			_G.UIManager():FireEvent(_G.UE_SHOW,  "chongzhi");	

		elseif qianwangType == 10 then 	--竞技场
			if(lv >= _G.SYS_OPENLV_ARENA) then
				_G.UIManager():getUIViewByName("zhujiemian_wudaohui"):setUserString("SrcUIName", this:getName());
				_G.UIManager():FireEvent(_G.UE_SHOW,  "zhujiemian_wudaohui");	
			else
				_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText2("lvlimit2",_G.SYS_OPENLV_ARENA), "", "", "tanchukuang");
			end

		elseif qianwangType == 11 then 	--英雄界面（背包）
			_G.UIManager():getUIViewByName("beibao"):setUserString("SrcUIName", this:getName());
				_G.UIManager():FireEvent1f(_G.UE_SHOW, _G.OPEN_BAG_TYPE.HERO_SELECT_EQUIP, "beibao");	

		elseif qianwangType == 12 then 	--附魔界面
			local content = _G.TextManager():getText("unlock");
			_G.UIManager():FireEvent3s(_G.UE_SHOW, content, "", "", "tanchukuang");

		elseif qianwangType == 13 then 	--挖矿界面
			if(lv >= _G.SYS_OPENLV_MINE) then
				_G.UIManager():getUIViewByName("zhujiemian_xingqiushouwei"):setUserString("SrcUIName", this:getName());
				_G.UIManager():FireEvent1s(_G.UE_SHOW, "open","zhujiemian_xingqiushouwei");	
			else
				local content = _G.TextManager():getText2("lvlimit3",_G.SYS_OPENLV_MINE);
				_G.UIManager():FireEvent3s(_G.UE_SHOW, content, "", "", "tanchukuang");
			end
		elseif qianwangType == 14 then    --背包
			_G.UIManager():getUIViewByName("beibao"):setUserString("SrcUIName", this:getName());
			_G.UIManager():FireEvent1f(_G.UE_SHOW, _G.OPEN_BAG_TYPE.NORMAL_OPEN, "beibao");	

		elseif qianwangType == 15 then 	--刀锋迷宫（卡林塔）
			if(lv >= _G.SYS_OPENLV_KALINTA) then
				_G.UIManager():getUIViewByName("fuben_duohuikalinta"):setUserString("SrcUIName", this:getName());
				_G.UIManager():FireEvent(_G.UE_SHOW, "fuben_duohuikalinta");
			else
				_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText2("lvlimit4",_G.SYS_OPENLV_KALINTA), "", "", "tanchukuang");
			end		

		elseif qianwangType == 16 then 	--队伍界面	
			_G.UIManager():getUIViewByName("yingxiong_xiangqing"):setUserString("SrcUIName", this:getName());
			_G.UIManager():FireEvent(_G.UE_SHOW, "yingxiong_xiangqing");	

		elseif qianwangType == 17 then 	--熔炉界面
			_G.UIManager():getUIViewByName("zhujiemian_ronglu_hecheng"):setUserString("SrcUIName", this:getName());
			_G.UIManager():FireEvent1s(_G.UE_SHOW, "open", "zhujiemian_ronglu_hecheng");	

		elseif qianwangType == 18 then    --冒险
			if(lv >= _G.SYS_OPENLV_RISK) then
				_G.UIManager():getUIViewByName("zhujiemian_tansuo"):setUserString("SrcUIName", this:getName());
				_G.UIManager():FireEvent(_G.UE_SHOW, "zhujiemian_tansuo");
			else
				_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText2("lvlimit5",_G.SYS_OPENLV_RISK), "", "", "tanchukuang");
			end

		elseif qianwangType == 19 then    --限时秒杀  --常驻，子类型无法做等级判断，由服务器下发
			_G.UIManager():getUIViewByName("huodong_yunyinghuodong"):setUserString("SrcUIName", this:getName());
			_G.UIManager():FireEvent1f(_G.UE_SHOW, qianwangType2, "huodong_yunyinghuodong");  --qianwangType2 == 0,运营活动-限时秒杀

		elseif qianwangType == 20 then    --名人榜
			_G.UIManager():getUIViewByName("zhujiemian_zuiqiangwangzhe"):setUserString("SrcUIName", this:getName());
			_G.UIManager():FireEvent(_G.UE_SHOW, "zhujiemian_zuiqiangwangzhe");

		elseif qianwangType == 21 then    --巴比迪飞船
			if(lv >= _G.SYS_OPENLV_QIYU) then
				_G.UIManager():getUIViewByName("fuben_babidifeichuan"):setUserString("SrcUIName", this:getName());
				_G.UIManager():FireEvent(_G.UE_SHOW, "fuben_babidifeichuan");
			else
				_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText2("lvlimit6",_G.SYS_OPENLV_QIYU), "", "", "tanchukuang");
			end

		elseif qianwangType == 22 then    --跨服竞技场
			if(lv >= _G.SYS_OPENLV_KING) then
				_G.UIManager():getUIViewByName("fuben_zuiqiangzhanshi"):setUserString("SrcUIName", this:getName());
				_G.UIManager():FireEvent(_G.UE_SHOW, "fuben_zuiqiangzhanshi");
			else
				_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText2("lvlimit7",_G.SYS_OPENLV_KING), "", "", "tanchukuang");
			end

		elseif qianwangType == 23 then    --转生
			_G.UIManager():getUIViewByName("yingxiong_zhuansheng"):setUserString("SrcUIName", this:getName());
			_G.UIManager():FireEvent(_G.UE_SHOW, "yingxiong_zhuansheng");

		elseif qianwangType == 24 then    --小伙伴
			if(lv >= _G.SYS_OPENLV_PARTNER) then
				_G.UIManager():getUIViewByName("bianqiang_xiaohuoban"):setUserString("SrcUIName", this:getName());
				_G.UIManager():FireEvent1f(_G.UE_SHOW, 0, "bianqiang_xiaohuoban");
			else
				_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText2("lvlimit8",_G.SYS_OPENLV_PARTNER), "", "", "tanchukuang");
			end	

		elseif qianwangType == 25 then    --购买体力
			local msg = "player:buyPower";
	 		_G.sendC2SCmd(msg);
	 		_G.SuperTools():showDamper_Net(true);
	 		_G.UIManager():getUIViewByName("tanchukuang"):setUserString("SrcUIName", this:getName());
		end

	elseif(_type == 0) then
		if(_id ~= nil) then
			_G.print("take reward");
			local sender = _id2;
			local effnode = sender:getParent()
			effnode = _G.CTypeCast:cast_Layout(effnode);
			mRewardId = _id;
			_G.SuperTools():playUiEffectNode(40006,effnode, "huodong_qitiankuanghuan"); --0同时    "qitian_takeReward");  --1、特效回掉
			qitian_takeReward();       	--策划说领取特效和弹窗一起播，我是考虑到弹窗可能在特效还没有播完的时候遮挡了特效，所以用了回调，
										--现在策划说不用管，我就不管了，回调的代码保留
			--_G.SuperTools():playUiEffectNode(40006,effnode);
			--_G.sendC2SCmd("task:takeReward:" .. mRewardId);  --3、播特效同时发cmd		
			--_G.MyTimer():registerAgent("lingquEff", "qtkh_lingqu", this:getName(), 0.5, 1, false);  --2、定时
		end
	end
end

-- function qtkh_lingqu()
-- 	_G.sendC2SCmd("task:takeReward:" .. mRewardId);
-- 	_G.SuperTools():showDamper_Net(true);
-- 	_G.UIManager():FireEvent1f(_G.UE_UPDATE, mTaskType, "huodong_qitiankuanghuan");
-- 	_G.MyTimer():unregisterAgent("lingquEff", this:getName());
-- end

function qitian_takeReward()
	if(mRewardId ~= nil) then
		_G.sendC2SCmd("task:takeReward:" .. mRewardId);
		_G.SuperTools():showDamper_Net(true);
		--_G.UIManager():FireEvent1f(_G.UE_UPDATE, mTaskType, "huodong_qitiankuanghuan");
		_G.MyTimer():registerAgent("lingquEff", "qtkh_update", this:getName(), 0.7, 1, false); --不同时刷新界面，用定时
	end
end

function qtkh_update()
	_G.UIManager():FireEvent1f(_G.UE_UPDATE_DATA, mTaskType, "huodong_qitiankuanghuan");
	_G.MyTimer():unregisterAgent("lingquEff", this:getName());
end

function qitian_onClick(_day, _group)
	_G.print("day:" .. _day .. " group:" .. _group);

	--mIsFirstQianwang = true;  --作废

	firstQiwangPos = 0;
	qitian_list:removeAllChildren();

	for i=1,7 do
		if(i == _day) then
			qitianDayBtnAry[_day]:loadTextureNormal(DAY_BTN_PRESS_ID);
		else
			qitianDayBtnAry[i]:loadTextureNormal(DAY_BTN_NORMAL_ID);
		end
		qitianDayBtnAry[i]:loadTexturePressed(DAY_BTN_PRESS_ID);
	end

	for j=1, 4 do  --组数可能不为4
		if(j > #qitianTaskAry[_day]) then
			qitianGroupBtnAry[j]:setVisible(false);
		else
			qitianGroupBtnAry[j]:setVisible(true);
			_G.print("j:" .. j);
			local groupName = qitianTaskAry[_day][j].groupName;
			qitianGroupNameAry[j]:setString(groupName);

			local groupRedCount = qitianTaskAry[_day][j].groupRedCount;
			_G.print("groupRedCount：" .. groupRedCount);
			if(groupRedCount == 0) then
				qitianGroupRedPoint[j]:setVisible(false);
			else
				qitianGroupRedPoint[j]:setVisible(true);
			end

			if(j == _group) then
				if(j == 1) then
					qitianGroupImgAry[_group]:loadTexture(GROUP_BTN_TOP_PRESS_ID);
				elseif(j == 4) then
					qitianGroupImgAry[_group]:loadTexture(GROUP_BTN_BOTTOM_PRESS_ID);
				else
					qitianGroupImgAry[_group]:loadTexture(GROUP_BTN_PRESS_ID);
				end
				qitianGroupNameAry[_group]:setColor(_G.Color3B.YELLOW);
			else
				qitianGroupImgAry[j]:loadTexture(GROUP_BTN_NORMAL_ID);
				qitianGroupNameAry[j]:setColor(_G.Color3B.WHITE);
			end
		end
	end

	--tableview优化
	firstQiwangPos = 0;
	qitian_list:removeAllChildren();
	taskTab = qitianTaskAry[_day][_group];
	_G.table.sort(taskTab, qitian_sortTasks);

	for v, k in _G.ipairs(taskTab) do
		if(k.status == 1) then
			firstQiwangPos = v;
			break;
		end 
	end
	local taskslen = _G.table.getn(taskTab);
	local tableView = _G.CustomTableView:create(qitian_list, taskslen, taskItemLayout,1);

	--右侧界面初始化
	-- _G.print("day:" .. _day .. ";group:" .. _group);
	-- local taskTab = qitianTaskAry[_day][_group];
	-- if(taskTab == nil) then
	-- 	_G.print("qitian is nil");
	-- 	return;
	-- end
	-- _G.print("qitian is not nil:" .. taskTab.groupName);
	-- --排序处理
	-- --taskTab = qitian_sortTasks(taskTab);
	-- --_G.table.sort(taskTab, function(a,b) return a.status < b.status end);
	-- _G.table.sort(taskTab, qitian_sortTasks);

	-- for i,k in _G.ipairs(taskTab) do
	-- 	local newLayout = taskItemLayout:clone();
	-- 	qitian_list:pushBackCustomItem(newLayout);

	-- 	--data
	-- 	--_G.print("taskId:" .. k.id);
	-- 	local taskItem = _G.PlotTaskTable():getItemById(k.id);
	-- 	local title = taskItem.desc;
	-- 	local taskGoto = k.taskGoto;
	-- 	--local taskGoto2 = k.goto2;
	-- 	local progress = k.progress;
	-- 	local status = k.status;
	-- 	local rewardTab = k.rewards;

	-- 	--widget
	-- 	local taskTitle = _G.CTypeCast:findText(newLayout, "item_qitian_text");
	-- 	local taskProgress = _G.CTypeCast:findText(newLayout, "item_qitian_percent");
	-- 	local taskBtn = _G.CTypeCast:findButton(newLayout, "item_qitian_btn");
	-- 	taskBtn:setEnabled(true);  --领取后设置为不可用
	-- 	local taskBtnImg = _G.CTypeCast:findImageView(taskBtn, "item_qitian_qianwang");
	-- 	local taskYilingqu = _G.CTypeCast:findImageView(newLayout , "item_qitian_yilingqu"); 
	-- 	local taskReward1 = _G.CTypeCast:findLayout(newLayout, "item_qitian_reward_1");
	-- 	local taskReward2 = _G.CTypeCast:findText(newLayout, "item_qitian_reward_2");
	-- 	local taskRewards = {};
	-- 	taskRewards[1] = taskReward1;
	-- 	taskRewards[2] = taskReward2;

	-- 	--setting
	-- 	taskTitle:setString(title);
	-- 	taskProgress:setString(progress);
	-- 	if(status == 1) then --1：未完成  0：已完成未领取  2：已领取
	-- 		taskYilingqu:setVisible(false);
	-- 		taskBtn:setVisible(true);
	-- 		taskBtnImg:loadTexture(QIANWANG_ID);
	-- 		_G.SuperTools():batchSetColor(newLayout, _G.Color3B.GRAY);
	-- 		if(mIsFirstQianwang == true) then
	-- 			_G.SuperTools():batchSetColor(newLayout, _G.Color3B.WHITE);
	-- 			mIsFirstQianwang = false;
	-- 		end
	-- 	elseif(status == 0) then
	-- 		taskYilingqu:setVisible(false);
	-- 		taskBtn:setVisible(true);
	-- 		taskBtnImg:loadTexture(LINGQU_ID);
	-- 		_G.SuperTools():batchSetColor(newLayout, _G.Color3B.WHITE);
	-- 	elseif(status == 2) then
	-- 		taskYilingqu:setVisible(true);
	-- 		taskBtn:setVisible(false);
	-- 		_G.SuperTools():batchSetColor(newLayout, _G.Color3B.GRAY);
	-- 	end

	-- 	taskRewards[1]:setVisible(false);
	-- 	taskRewards[2]:setVisible(false);
	-- 	for j,v in _G.ipairs(rewardTab) do
	-- 		if(j > 2) then
	-- 			break;
	-- 		end

	-- 		local itemCount = v.num;
	-- 		if(itemCount > 10000) then 
	-- 			itemCount = (itemCount / 10000) .. "万";
	-- 		end
	-- 		local itemType = v.type;
	-- 		local itemId = v.id;

	-- 		if(j == 1) then  --服务器下发奖励顺序和ui顺序反了
	-- 			local taskRewardIcon = _G.CTypeCast:findImageView(taskRewards[1], "shangdian_item_icon");
	-- 			local taskRewardKuang = _G.CTypeCast:findImageView(taskRewards[1], "shangdian_item_kuang");
	-- 			local taskRewardBg = _G.CTypeCast:findImageView(taskRewards[1], "shangdian_item_bg");
	-- 			local taskRewardCount = _G.CTypeCast:findTextBMFont(taskRewards[1], "shangdian_item_count");

	-- 			--reward parse
	-- 			local itemBase = nil;
			
	-- 			if(itemType == 0 or itemType == 1 or itemType == 4) then
	-- 				taskRewards[1]:setVisible(true);
	-- 				if itemType == 0 then 
	-- 					itemBase = _G.ItemTable():getItemById("8717");	
	-- 					itemId = "8717"
	-- 				elseif itemType == 1 then
	-- 					itemBase = _G.ItemTable():getItemById("8719");
	-- 					itemId = "8719"
	-- 				elseif itemType == 4 then
	-- 					itemBase = _G.ItemTable():getItemById(itemId);
	-- 				end
	-- 				local photoId = itemBase.photoId;
	-- 				local starLv = itemBase.startLv;
	-- 				local kuangIcon = _G.getPinjieColor(starLv);
	-- 				local bgIcon = _G.getPinjieBackground(starLv);

	-- 				taskRewardIcon:loadTexture(photoId);
	-- 				taskRewardKuang:loadTexture(kuangIcon);
	-- 				taskRewardBg:loadTexture(bgIcon);
	-- 				taskRewardCount:setString("x" .. itemCount);
	-- 			end
	-- 		elseif(j == 2 and itemType == 14) then
	-- 			--_G.print("this itemType is 14");
	-- 			taskRewards[2]:setVisible(true);
	-- 			taskRewards[2]:setString("积分+" .. itemCount);
	-- 		end
	-- 	end
	-- end

	-- qitian_list:jumpToTop();
end

function onClick_guanqia_page(_qianwangType)
	if(_qianwangType == 1) then 
		local normalRaidListSize = _G.GuanKaLevelTable():getNormalRaidListSize();
		if(normalRaidListSize > 0) then --至少打了一关
			local destLevelId = _G.common_openNextLevel_judge(0, normalRaidListSize);  --0：普通 1：精英
			_G.GuanKaLevelTable():setCurLevelId(destLevelId);
		else 
			local destLevelId 	= 2000;  --first levle’s id
			local levelData = _G.GuanKaLevelTable():getItemById(destLevelId);
			levelData.isOpen = 1;
			_G.GuanKaLevelTable():setCurLevelId(destLevelId);
			--_G.GuanKaLevelTable():setCurNormalRaidId(destLevelId);
			_G.print("set setCurLevelId " .. destLevelId);
		end
		_G.GuanKaLevelTable():setLevelStatus(_G.GuanKaLevelTable().LS_NORMAL);
	else
		local userLv = _G.UserManager():getLevel();
		local normalGuanSize = _G.GuanKaLevelTable():getNormalRaidListSize();
		if(userLv < _G.SYS_OPENLV_BATTLE) then
			local content = _G.TextManager():getText("elite");
			_G.UIManager():FireEvent3s(_G.UE_SHOW, content , "", "", "tanchukuang");
			return;
		elseif(normalGuanSize < 10) then
			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("eliteTips"), "", "", "tanchukuang");
			return;
		end

		local secondRaidListSize = _G.GuanKaLevelTable():getSecondRaidListSize();
		local destLevelId = nil;
		if(secondRaidListSize > 0) then
			destLevelId = _G.common_openNextLevel_judge(1, secondRaidListSize);
			_G.GuanKaLevelTable():setCurLevelId(destLevelId);
		else 
			local chapterId, destLevelId = _G.common_openJingyingNextLevel_judge();
			if destLevelId ~= -1 then
				_G.GuanKaLevelTable():setCurLevelId(destLevelId);
			end
		end
		_G.GuanKaLevelTable():setLevelStatus(_G.GuanKaLevelTable().LS_SECOND);
	end

	_G.UIManager():FireEvent(_G.UE_RUNE_UPDATE, "guanqia_page");   --mCurChapterIndex = -1;
	_G.UIManager():FireEvent(_G.UE_SHOW, "guanqia_page");
end

--sort tab
function qitian_sortTasks(_a, _b)
	local r;
	if(_a.status == _b.status) then
		r = _a.id < _b.id;
	else
		r = _a.status < _b.status;
	end
	return r;
end

--使用tableview优化
function setTableViewCell(_layout, _index)
	local index = _index + 1;
	local taskItem = _G.PlotTaskTable():getItemById(taskTab[index].id);
	local title = taskItem.desc;
	local taskGoto = taskTab[index].taskGoto;
	--local taskGoto2 = k.goto2;
	local progress = taskTab[index].progress;
	local status = taskTab[index].status;
	local rewardTab = taskTab[index].rewards;

	--widget
	local taskTitle = _G.CTypeCast:findText(_layout, "item_qitian_text");
	local taskProgress = _G.CTypeCast:findText(_layout, "item_qitian_percent");
	local taskBtn = _G.CTypeCast:findButton(_layout, "item_qitian_btn");
	taskBtn:setEnabled(true);  --领取后设置为不可用
	local taskBtnImg = _G.CTypeCast:findImageView(taskBtn, "item_qitian_qianwang");
	local taskYilingqu = _G.CTypeCast:findImageView(_layout , "item_qitian_yilingqu"); 
	local taskReward1 = _G.CTypeCast:findLayout(_layout, "item_qitian_reward_1");
	local taskReward2 = _G.CTypeCast:findText(_layout, "item_qitian_reward_2");
	local taskRewards = {};
	taskRewards[1] = taskReward1;
	taskRewards[2] = taskReward2;

	--setting
	taskTitle:setString(title);
	taskProgress:setString(progress);
	
	if(status == 1) then --1：未完成  0：已完成未领取  2：已领取
		taskYilingqu:setVisible(false);
		taskBtn:setVisible(true);
		taskBtnImg:loadTexture(QIANWANG_ID);
		_G.SuperTools():batchSetColor(_layout, _G.Color3B.GRAY);  --所有item都为灰色了。。2016.7.29
		--if(mIsFirstQianwang == true) then
		if(index == firstQiwangPos) then
			_G.SuperTools():batchSetColor(_layout, _G.Color3B.WHITE);
		--	mIsFirstQianwang = false;
		end
	elseif(status == 0) then
		taskYilingqu:setVisible(false);
		taskBtn:setVisible(true);
		taskBtnImg:loadTexture(LINGQU_ID);
		_G.SuperTools():batchSetColor(_layout, _G.Color3B.WHITE);
		--firstQiwangPos = firstQiwangPos + 1
	elseif(status == 2) then
		taskYilingqu:setVisible(true);
		taskBtn:setVisible(false);
		_G.SuperTools():batchSetColor(_layout, _G.Color3B.GRAY);
	end

	taskRewards[1]:setVisible(false);
	taskRewards[2]:setVisible(false);
	for j,v in _G.ipairs(rewardTab) do
		if(j > 2) then
			break;
		end

		local itemCount = v.num;
		if(itemCount > 10000) then 
			itemCount = (itemCount / 10000) .. _G.TextManager():getText("ten_thousand");
		end
		local itemType = v.type;
		local itemId = v.id;

		if(j == 1) then  --服务器下发奖励顺序和ui顺序反了
			local taskRewardIcon = _G.CTypeCast:findImageView(taskRewards[1], "shangdian_item_icon");
			local taskRewardKuang = _G.CTypeCast:findImageView(taskRewards[1], "shangdian_item_kuang");
			local taskRewardBg = _G.CTypeCast:findImageView(taskRewards[1], "shangdian_item_bg");
			local taskRewardCount = _G.CTypeCast:findTextBMFont(taskRewards[1], "shangdian_item_count");

			--reward parse
			local itemBase = nil;
		
			if(itemType == 0 or itemType == 1 or itemType == 4) then
				taskRewards[1]:setVisible(true);
				if itemType == 0 then 
					itemBase = _G.ItemTable():getItemById("8717");	
					itemId = "8717"
				elseif itemType == 1 then
					itemBase = _G.ItemTable():getItemById("8719");
					itemId = "8719"
				elseif itemType == 4 then
					itemBase = _G.ItemTable():getItemById(itemId);
				end
				local photoId = itemBase.photoId;
				local starLv = itemBase.startLv;
				local kuangIcon = _G.getPinjieColor(starLv);
				local bgIcon = _G.getPinjieBackground(starLv);

				taskRewardIcon:loadTexture(photoId);
				taskRewardKuang:loadTexture(kuangIcon);
				taskRewardBg:loadTexture(bgIcon);
				taskRewardCount:setString("x" .. itemCount);
			end
		elseif(j == 2 and itemType == 14) then
			--_G.print("this itemType is 14");
			taskRewards[2]:setVisible(true);
			taskRewards[2]:setString(_G.TextManager():getText("score_add") .. itemCount);
		end
	end
end


function CustomTableViewCell_onTouch(_touchWidget, _index)
	local name = _touchWidget:getName();
	_G.print("name:" .. name);
	if(name == "item_qitian_btn") then  --点击“领取/前往”按钮
		local taskIndex = _index + 1;
		_G.print("mCurDay:" .. mCurDay);
		local status = qitianTaskAry[mCurDay][mCurGroup][taskIndex].status;-- _touchSender:getUserString("type");  --
		local taskId = qitianTaskAry[mCurDay][mCurGroup][taskIndex].id;
		local taskGotoId = qitianTaskAry[mCurDay][mCurGroup][taskIndex].taskGotoTab[1]; --一级界面跳转
		local taskGotoId2 =  qitianTaskAry[mCurDay][mCurGroup][taskIndex].taskGotoTab[2]; --二级界面
		_G.print("task btn: status" .. status .. " taskId:" .. taskId);
		--1：未完成（前往按钮）  0：已完成未领取（领取按钮）  2：已领取（btn隐藏）
		if(status == 1) then 
			qitian_dealwith_btn(1, taskGotoId, taskGotoId2);
		elseif(status ==0) then
			qitian_dealwith_btn(0, taskId, _touchWidget);
			_touchWidget:setEnabled(false);
		end
	elseif(name == "item_qitian_reward_1") then
		local taskIndex = _index + 1;
		_G.print("mCurDay:" .. mCurDay);
		local itemId = qitianTaskAry[mCurDay][mCurGroup][taskIndex].rewards[1].id--qitianTaskAry[mCurDay][mCurGroup][taskIndex].id;
		local itemType =  qitianTaskAry[mCurDay][mCurGroup][taskIndex].rewards[1].type
		_G.print("reward id:" .. itemId);
		if(itemType == 4) then itemType = itemId; end
		_G.UIManager():FireEvent1s(_G.UE_SHOW, itemType, "tanchu_tips");
	end
end