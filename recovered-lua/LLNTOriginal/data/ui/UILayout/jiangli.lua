
local dailyItemLayout      = nil;
local achieveItemLayout    = nil;
local qiandaoItemLayout    = nil;
local QiandaoListLen       = 0;
local todaySignIn          = nil;
local isdaily              = false;
local isachieve            = false;
local isqiandao            = false;
local isreward			   = false;
local taskslen             = 0;
local qiaodao              = {};
local taskId               = {};
local taskName			   = {};
local taskDesc			   = {};
local taskIcon			   = {};
local taskGoto			   = {};
local taskProgress         = {};
local taskStatus           = {};
local taskGoto2			   = {};
local mType				   = {};
local itemid               = {};
local itemnum    		   = {};
local reward               = {};
local rewardtype1          = {};
local rewardtype2          = {};
local rewardnum1           = {};
local rewardnum2           = {};
local rewardnum3           = {};
local monthCount		   = 0;
local mviplv               = {};
local needAddUp 		   = {};
local curAddUp             = 0;
local canTake              = {};
local canTake1             = 0;
local canTake2             = 0;
local canTake3             = 0;
local canTake4             = 0;
local canTake5             = 0;
local _itemid              = {};
local hyd_baoxiang_open    = {};
local hyd_baoxiang_close   = {};
local hyd_txt              = {};
local hyd_img              = {};
local isGet                = {};
local needhuoyue           = {};
local nowact               = 0;
local taskTab              = {};
local richanFlag		   = 0;
local chengjiuFlag		   = 0;
local qiandaoFlag		   = 0;
local hyd_eff              = {};
local rewardList           = {};
local addUpGifts 		   = {};
local action;
local richText             = nil;
local tips_text				= nil;
local effectId             = {};
local mBoxActionAry   	   = {};
local hyd_baoxiang_btn     = {};
local mBoxActionAry2       = {};
local addup_Btn            = {};

local jiangli_huoyuedu = nil;
local jiangli_leijiqiandao = nil;
local jiangliyulang_panel = nil;
local mGuanhuan = {};
local mQd_baoxiang = {};
local mAddup_txt = {};
local mAddup_img = {};
local qiandao_redpoint = nil;
local chenjiu_redpoint = nil;
local richan_redpoint = nil;
local tips_panel = nil;
local qiandao_list = nil;
local chengjiurenwu_list = nil;
local richangrenwu_list = nil;
local huoyuedu_loadingbar = nil;
local addup_progress = nil;
local needhuoyuedu = nil;
local thisLayout = nil;

local rightLayoutTab = {}

function init()
	thisLayout = this:getLayout();
	action = this:getActionTimeline();

	local layer = _G.UIManager():getUIViewByName("Item_jiangli_renwu"):getLayout():findChildByName("itemLayout");
	dailyItemLayout = _G.CTypeCast:cast_Layout(layer);

	local layer = _G.UIManager():getUIViewByName("Item_jiangli_renwu"):getLayout():findChildByName("itemLayout");
	achieveItemLayout = _G.CTypeCast:cast_Layout(layer);

	local layer = _G.UIManager():getUIViewByName("Item_jiangli_qiandao"):getLayout():findChildByName("itemLayout");
	qiandaoItemLayout = _G.CTypeCast:cast_Layout(layer);

	hyd_baoxiang_open = {};
	hyd_baoxiang_open[1] = _G.CTypeCast:findImageView(thisLayout, "hyd_baoxiang_open1")
	hyd_baoxiang_open[2] = _G.CTypeCast:findImageView(thisLayout, "hyd_baoxiang_open2")
	hyd_baoxiang_open[3] = _G.CTypeCast:findImageView(thisLayout, "hyd_baoxiang_open3")
	hyd_baoxiang_open[4] = _G.CTypeCast:findImageView(thisLayout, "hyd_baoxiang_open4")

	hyd_baoxiang_close = {}
	hyd_baoxiang_close[1] = _G.CTypeCast:findImageView(thisLayout, "hyd_baoxiang_close1")
	hyd_baoxiang_close[2] = _G.CTypeCast:findImageView(thisLayout, "hyd_baoxiang_close2")
	hyd_baoxiang_close[3] = _G.CTypeCast:findImageView(thisLayout, "hyd_baoxiang_close3")
	hyd_baoxiang_close[4] = _G.CTypeCast:findImageView(thisLayout, "hyd_baoxiang_close4")

	hyd_baoxiang_btn = {}
	hyd_baoxiang_btn[1] = _G.CTypeCast:findLayout(thisLayout, "hyd_baoxiang_btn1")
	hyd_baoxiang_btn[2] = _G.CTypeCast:findLayout(thisLayout, "hyd_baoxiang_btn2")
	hyd_baoxiang_btn[3] = _G.CTypeCast:findLayout(thisLayout, "hyd_baoxiang_btn3")
	hyd_baoxiang_btn[4] = _G.CTypeCast:findLayout(thisLayout, "hyd_baoxiang_btn4")

	addup_Btn = {}
	addup_Btn[1] = _G.CTypeCast:findLayout(thisLayout, "addup_Btn1");
	addup_Btn[2] = _G.CTypeCast:findLayout(thisLayout, "addup_Btn2");
	addup_Btn[3] = _G.CTypeCast:findLayout(thisLayout, "addup_Btn3");
	addup_Btn[4] = _G.CTypeCast:findLayout(thisLayout, "addup_Btn4");
	addup_Btn[5] = _G.CTypeCast:findLayout(thisLayout, "addup_Btn5");

	hyd_txt = {}
	hyd_txt[1] = _G.CTypeCast:findText(thisLayout, "hyd_txt1")
	hyd_txt[2] = _G.CTypeCast:findText(thisLayout, "hyd_txt2")
	hyd_txt[3] = _G.CTypeCast:findText(thisLayout, "hyd_txt3")
	hyd_txt[4] = _G.CTypeCast:findText(thisLayout, "hyd_txt4")

	hyd_img = {}
	hyd_img[1] = _G.CTypeCast:findImageView(thisLayout, "hyd_img1")
	hyd_img[2] = _G.CTypeCast:findImageView(thisLayout, "hyd_img2")
	hyd_img[3] = _G.CTypeCast:findImageView(thisLayout, "hyd_img3")
	hyd_img[4] = _G.CTypeCast:findImageView(thisLayout, "hyd_img4")

	hyd_eff = {}
	hyd_eff[1] = _G.CTypeCast:findLayout(thisLayout, "hyd_eff1")
	hyd_eff[2] = _G.CTypeCast:findLayout(thisLayout, "hyd_eff2")
	hyd_eff[3] = _G.CTypeCast:findLayout(thisLayout, "hyd_eff3")
	hyd_eff[4] = _G.CTypeCast:findLayout(thisLayout, "hyd_eff4")

	mGuanhuan = {};
	mQd_baoxiang = {};
	mAddup_txt = {};
	mAddup_img = {};
	for i=1, 5 do
		mGuanhuan[i] = _G.CTypeCast:findImageView(thisLayout, "guanhuan"..i);
		mQd_baoxiang[i] = _G.CTypeCast:findImageView(thisLayout, "qd_baoxiang"..i);
		mAddup_txt[i] = _G.CTypeCast:findText(thisLayout, "addup_txt"..i);
		mAddup_img[i] = _G.CTypeCast:findImageView(thisLayout, "addup_img"..i);
	end

	jiangli_huoyuedu = _G.CTypeCast:findLayout(thisLayout, "jiangli_huoyuedu");
	jiangli_leijiqiandao = _G.CTypeCast:findLayout(thisLayout, "jiangli_leijiqiandao");
	jiangliyulang_panel = _G.CTypeCast:findLayout(thisLayout, "jiangliyulang_panel");

	qiandao_list = _G.CTypeCast:findListView(thisLayout, "qiandao_list");
	chengjiurenwu_list = _G.CTypeCast:findListView(thisLayout, "chengjiurenwu_list");
	richangrenwu_list = _G.CTypeCast:findListView(thisLayout, "richangrenwu_list");

	renwud_btn_text = _G.CTypeCast:findImageView(thisLayout, "renwud_btn_text");
	renwup_btn_text = _G.CTypeCast:findImageView(thisLayout, "renwup_btn_text");
	qiaodao_btn_text = _G.CTypeCast:findImageView(thisLayout, "qiaodao_btn_text");

	qiandao_redpoint = _G.CTypeCast:findImageView(thisLayout, "qiandao_redpoint");
	--qiandao_redpoint:setVisible(false);

	chenjiu_redpoint = _G.CTypeCast:findImageView(thisLayout, "chenjiu_redpoint");
	--chenjiu_redpoint:setVisible(false);

	richan_redpoint = _G.CTypeCast:findImageView(thisLayout, "richan_redpoint");
	--richan_redpoint:setVisible(false);

	

	rewardList = {}
	for i = 1, 3 do
		rewardList[i] = {};
		--teamItemEntryList[i][-1] = _G.CTypeCast:findImageView(thisLayout, "btn_member_entry_"..(i + 1));
		rewardList[i][0] = _G.CTypeCast:findImageView(thisLayout, "rewardBg_"..i);
		rewardList[i][1] = _G.CTypeCast:findImageView(thisLayout, "rewardIcon_"..i);
		rewardList[i][2] = _G.CTypeCast:findImageView(thisLayout, "rewardKuang_"..i);
		rewardList[i][3] = _G.CTypeCast:findTextBMFont(thisLayout, "rewardCount_"..i);
		rewardList[i][4] = _G.CTypeCast:findLayout(thisLayout, "reward_"..i);
	end

	tips_panel = _G.CTypeCast:findLayout(thisLayout, "tips_panel");
	tips_text = _G.CTypeCast:findText(thisLayout, "tips_text");
	richText = _G.RichText:create(tips_text);

	needhuoyuedu = _G.CTypeCast:findTextBMFont(thisLayout, "needhuoyuedu");
	curhuoyudu = _G.CTypeCast:findTextBMFont(thisLayout, "curhuoyudu");
	tck_renwu_activity_dailyActBtn = _G.CTypeCast:findButton(thisLayout, "tck_renwu_activity_dailyActBtn");
	tck_renwu_activity_achieveMentBtn = _G.CTypeCast:findButton(thisLayout, "tck_renwu_activity_achieveMentBtn");
	tck_renwu_activity_qiaodaoBtn = _G.CTypeCast:findButton(thisLayout, "tck_renwu_activity_qiaodaoBtn");

	huoyuedu_loadingbar = _G.CTypeCast:findLoadingBar(thisLayout, "huoyuedu_loadingbar");
	addup_progress = _G.CTypeCast:findLoadingBar(thisLayout, "addup_progress");
	
	local qiandao = _G.CTypeCast:findLayout(thisLayout,"qiandao")
	local meirirenwu = _G.CTypeCast:findLayout(thisLayout,"meirirenwu")
	local chengjiuyrenwu = _G.CTypeCast:findLayout(thisLayout,"chengjiuyrenwu")
	local Image_3 = _G.CTypeCast:findImageView(thisLayout,"Image_3")
	local Image_33 = _G.CTypeCast:findImageView(thisLayout,"Image_33")
	
	if this:isShow() == false then
		rightLayoutTab[1] = qiandao
		rightLayoutTab[2] = meirirenwu
		rightLayoutTab[3] = chengjiuyrenwu
		rightLayoutTab[4] = Image_3
		rightLayoutTab[5] = Image_33
		_G.IphoneXHandleRight(rightLayoutTab)
	end

	
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)

	if _ue == _G.UE_SHOW then
		if _arg0 == "chengjiu" then
			tips_panel:setVisible(false)
			isdaily = false;
			isachieve = true;
			isqiandao = false;
			_G.CPacketManager:sendC2SCmd("task:taskList");
			tck_renwu_activity_dailyActBtn:setEnabled(true);
			tck_renwu_activity_achieveMentBtn:setEnabled(false);
			tck_renwu_activity_qiaodaoBtn:setEnabled(true);
			jiangli_leijiqiandao:setVisible(false)
			jiangliyulang_panel:setVisible(false)
			renwud_btn_text:loadTexture("8088");
			renwup_btn_text:loadTexture("8091");
			qiaodao_btn_text:loadTexture("8092");
		else	
			tips_panel:setVisible(false)
			_G.SuperTools():removeUIEffect("jiangli");
			isdaily = true;
			isachieve = false;
			isqiandao = false;
			tck_renwu_activity_dailyActBtn:setEnabled(false);
			tck_renwu_activity_achieveMentBtn:setEnabled(true);
			tck_renwu_activity_qiaodaoBtn:setEnabled(true);
			renwud_btn_text:loadTexture("8089");
			renwup_btn_text:loadTexture("8090");
			qiaodao_btn_text:loadTexture("8092");
			_G.CPacketManager:sendC2SCmd("task:dailyTaskList");
			
			for i=1, 5 do
				mGuanhuan[i]:setVisible(false)
			end
			-- guanhuan1:setVisible(false)
			-- guanhuan2:setVisible(false)
			-- guanhuan3:setVisible(false)
			-- guanhuan4:setVisible(false)
			-- guanhuan5:setVisible(false)
			qiandao_list:setVisible(false);
			chengjiurenwu_list:setVisible(false);
			richangrenwu_list:setVisible(true);
			jiangli_huoyuedu:setVisible(true)
			jiangli_leijiqiandao:setVisible(false)
			--jiangliyulang:setVisible(false)
			jiangliyulang_panel:setVisible(false)
		end	
		-- for i=1,4 do 
		-- 	if(mBoxActionAry[i] ~= nil and mBoxActionAry[i]:isPlaying() == true) then
		-- 		mBoxActionAry[i]:gotoFrameAndPause(0);
		-- 	end	
		-- end	
		-- for i=1,5 do 
		-- 	if(mBoxActionAry2[i] ~= nil and mBoxActionAry2[i]:isPlaying() == true) then
		-- 		mBoxActionAry2[i]:gotoFrameAndPause(0);
		-- 	end	
		-- end	
		if this:isShow() == false then
			if action then
				mBoxActionAry = {}
				for i=1,4 do
					mBoxActionAry[i] = action:clone();	
					hyd_baoxiang_btn[i]:runAction(mBoxActionAry[i]);
				end
			end

			if action then
				mBoxActionAry2 = {}
				for i=1,5 do
					mBoxActionAry2[i] = action:clone();	
					addup_Btn[i]:runAction(mBoxActionAry2[i]);
				end
			end
			this:show();
		end	
		updateRedPointWidget();
		
		--addup_progress:setPercent(0);
	elseif _ue == _G.UE_UPDATE then
		_G.CPacketManager:sendC2SCmd("task:dailyTaskList");	
	elseif _ue == _G.UE_HIDE then
		--mBoxActionAry = {};
		this:close();
	elseif _ui == _G.UE_CLOSE then

		this:close();
	elseif _ue == _G.UE_RECEIVE_BROADCAST then
		
	elseif _ue == _G.UE_REAPOINT_UPDATE then
		_arg0 = _G.tonumber(_arg0);
		_arg1 = _G.tonumber(_arg1);
		redPointFlagUpdate(_arg0, _arg1);

		-- if _arg0 == 1 then 
		-- 	richanFlag = _arg1;
		-- 	if _arg1 == 0 then 
		-- 		richan_redpoint:setVisible(false)
		-- 	elseif _arg1 == 1 then 
		-- 		richan_redpoint:setVisible(true)	
		-- 	end
		-- elseif _arg0 == 2 then 
		-- 	chengjiuFlag = _arg1;
		-- 	if _arg1 == 0 then 
		-- 		chenjiu_redpoint:setVisible(false)
		-- 	elseif _arg1 == 1 then 
		-- 		chenjiu_redpoint:setVisible(true)
		-- 	end
		-- elseif _arg0 == 3 then 
		-- 	qiandaoFlag = _arg1;
		-- 	if _arg1 == 0 then 
		-- 		qiandao_redpoint:setVisible(false)
		-- 	elseif _arg1 == 1 then 
		-- 		qiandao_redpoint:setVisible(true)	
		-- 	end		
		-- end	
		zhujiemian_redpoint_deal(richanFlag, chengjiuFlag, qiandaoFlag);
	end

end

function redPointFlagUpdate( type, value )
	-- body
	if type == 1 then 
		richanFlag = value;
	elseif type == 2 then 
		chengjiuFlag = value;
	elseif type == 3 then 
		qiandaoFlag = value;	
	end

	if this:isShow() == true then
		updateRedPointWidget()
	end
end

function updateRedPointWidget()
	-- body
	if richanFlag == 0 then 
		richan_redpoint:setVisible(false)
	elseif richanFlag == 1 then 
		richan_redpoint:setVisible(true)	
	end

	if chengjiuFlag == 0 then 
		chenjiu_redpoint:setVisible(false)
	elseif chengjiuFlag == 1 then 
		chenjiu_redpoint:setVisible(true)
	end

	if qiandaoFlag == 0 then 
		qiandao_redpoint:setVisible(false)
	elseif qiandaoFlag == 1 then 
		qiandao_redpoint:setVisible(true)	
	end		
end

function onLoadJson(_result, _jsonString)
	
	local content = _G.cjson.decode(_jsonString);
	richangrenwu_list:removeAllChildren();
	chengjiurenwu_list:removeAllChildren();
	_G.print(_jsonString)
	-- for i=1,4 do 
	-- 		mBoxActionAry[i]:gotoFrameAndPause(0);	
	-- 	--	thisLayout:stopAction(mBoxActionAry[i])
	-- end	
	-- for i=1,5 do 
	-- 	--	thisLayout:stopAction(mBoxActionAry2[i])
	-- 		mBoxActionAry2[i]:gotoFrameAndPause(0);
	-- end	
	if isdaily == true or isachieve == true then
		_G.print(_jsonString);
		local t = content["t"]
		if t == 2 then 
			if isdaily == true then
				_G.CPacketManager:sendC2SCmd("task:dailyTaskList");
			elseif 	isachieve == true then
				_G.CPacketManager:sendC2SCmd("task:taskList");
			end	
		else
			if isdaily == true or isachieve == true then
				if isdaily == true then
					nowact = content["nowact"]                  --当前活跃度
					rewards = content["rewards"]                --活跃度奖励数组
					huoyuedu_loadingbar:setPercent(nowact);
					
					--_G.SuperTools():removeAllEffNode()
					for k,v in _G.pairs(rewards) do 
						_G.print("k======================"..k)
						_G.print(v["isGet"])
						isGet[k] = v["isGet"]
						needhuoyue[k] = v["need"]
						if v["isGet"] == 0 then 
							if _G.tonumber(nowact) <  _G.tonumber(v["need"]) then
								hyd_baoxiang_open[k]:setVisible(true)
								hyd_baoxiang_close[k]:setVisible(false)
								hyd_txt[k]:setVisible(true)
								hyd_txt[k]:setString(nowact.."/"..v["need"])
								hyd_img[k]:setVisible(false)
							else
								hyd_baoxiang_open[k]:setVisible(true)
								hyd_baoxiang_close[k]:setVisible(false)
								hyd_txt[k]:setVisible(true)
								hyd_txt[k]:setString(_G.TextManager():getText("take"));
								hyd_img[k]:setVisible(false)
								if(mBoxActionAry[k] ~= nil and mBoxActionAry[k]:isPlaying() == false) then				
									_G.print("action play =====================!!!!!!!!!!!!!!!!!!!!!")		
									mBoxActionAry[k]:play("animaBox", true);
								end
								if _G.tonumber(nowact) >= 100 and k==4 then
									_G.SuperTools():playUiEffectNode(40076,hyd_eff[k],"jiangli")
								end
							end	
						elseif v["isGet"] == 1 then 
							hyd_baoxiang_open[k]:setVisible(false)
							hyd_baoxiang_close[k]:setVisible(true)
							hyd_txt[k]:setVisible(false)
							hyd_img[k]:setVisible(true)		

						end 

					end	

				end	
				local tasks = content["tasks"]
				taskTab = tasks;
				taskslen = _G.table.maxn(tasks);
				_G.print("taskslen"..taskslen)
				for i = 1,taskslen do
					local b = tasks[i]
					taskId[i] = b["taskId"]
					taskProgress[i] = b["progress"]
					local rewardTab = b["reward"]
					local rewardTabLen = _G.table.maxn(rewardTab)
					if  rewardTabLen == 3 or rewardTabLen == 2 then
						rewardnum2[i] = rewardTab[2]["v"]
						rewardtype2[i] =  rewardTab[2]["t"]		
					end	
					if rewardTabLen == 3 then
						rewardnum3[i] = rewardTab[3]["v"]
					end	
					rewardtype1[i] =  rewardTab[1]["t"]			
					rewardnum1[i] = rewardTab[1]["v"]
					--_G.print(rewardnum22) 
					if taskProgress[i] == "" or taskProgress[i] == nil then
						taskProgress[i] = "0/1"
					end	
					taskStatus[i] = b["status"];
					if isdaily == true then 
						local tasktable = _G.TaskTable():getItemById(taskId[i]);
						taskName[i] = tasktable.name
						taskDesc[i] = tasktable.desc
						taskGoto[i] = tasktable.m_goto
					    taskGoto2[i] = _G.splitToInt(taskGoto[i], ",");
					    _G.print("taskGoto[i]================="..taskGoto[i])
					elseif 	isachieve == true then 
						local tasktable = _G.PlotTaskTable():getItemById(taskId[i]);
						taskName[i] = tasktable.name
						taskDesc[i] = tasktable.desc
						taskGoto[i] = tasktable.m_goto
						
					end	
				end	
			end	
		end		
	elseif isqiandao == true then
			_G.print(_jsonString)
			
			local month = content["month"]
			monthCount = content["monthCount"]
			todaySignIn = content["todaySignIn"]
			qiandaoFlag = todaySignIn;  
			local desc = content["desc"]
			if desc == "" then 
				tips_panel:setVisible(false)
			else
				tips_panel:setVisible(true)
				richText:setString(desc);
			end	
			if todaySignIn == 0 then 
				qiandao_redpoint:setVisible(true)
				qiandaoFlag = 1;
			elseif todaySignIn == 1 then 
				qiandao_redpoint:setVisible(false)
				qiandaoFlag = 0;
			end	   

		    qiaodao = content["perDayGifts"]
		    
			addUpGifts = content["addUpGifts"]
			curAddUp = content["curAddUp"]
			for k,v in _G.pairs(addUpGifts) do 
				needAddUp[k] = v["needAddUp"]
				canTake[k] = v["canTake"]
			end	
			
			--_G.print("needAddUp........"..needAddUp)
			--_G.print("canTake........"..canTake)
			QiandaoListLen = _G.table.maxn(qiaodao)
			_G.print("QiandaoListLen:"..QiandaoListLen)
			if curAddUp > 0 and curAddUp <= 7  then
				local col = _G.SuperTools():rem(curAddUp,7);
				if col == 1 then
					addup_progress:setPercent(20);
				elseif col == 2 then
					addup_progress:setPercent(40);
				elseif col == 3 then
					addup_progress:setPercent(60);
				elseif col == 4 then	
					addup_progress:setPercent(70);
				elseif col == 5 then
					addup_progress:setPercent(80);
				elseif col == 6 then
					addup_progress:setPercent(90);	
				elseif col == 0 then
					addup_progress:setPercent(100);	
				end
			elseif curAddUp == 0 then
				addup_progress:setPercent(0);		
			elseif curAddUp >7  then
				addup_progress:setPercent(100);							
			end	
			canTake1 = canTake[1]
			canTake2 = canTake[2]
			canTake3 = canTake[3]
			canTake4 = canTake[4]
			canTake5 = canTake[5]
			if curAddUp >= needAddUp[1] then	
				if canTake1 == 0 then
					canTake1 = 2
				end
			end		
					
			if curAddUp >= needAddUp[2] then
				if canTake2 == 0 then
					canTake2 = 2
				end
					
			end
			if curAddUp >= needAddUp[3] then
				if canTake3 == 0 then
					canTake3 = 2
				end
			end		
				
			if curAddUp >= needAddUp[4] then
				if canTake4 == 0 then
					canTake4 = 2
				end
			end		
			if curAddUp >= needAddUp[5] then
				if canTake5 == 0 then
					canTake5 = 2
				end	
						
			end	
			for i = 1,QiandaoListLen do 
				mType[i] = qiaodao[i]["t"]
				mviplv[i] = qiaodao[i]["vipLv"]
				effectId[i] = qiaodao[i]["effId"]
				_G.print(mType[i]);
				if mType[i] == 0 then--游戏币
					_itemid[i] = 0;
					itemid[i] = "5044"
					itemnum[i] = _G.tonumber(qiaodao[i]["v"])
				elseif mType[i] == 1 then--钻石
					_itemid[i] = 1;
					itemid[i] = "5030"
					itemnum[i] = _G.tonumber(qiaodao[i]["v"])
				elseif mType[i] == 2 then--团队经验


				elseif mType[i] == 3 then--体力
					_itemid[i] = 3;
				elseif mType[i] == 4 then--道具	
					_itemid[i] = qiaodao[i]["id"]
					local itemBase = _G.ItemTable():getItemById(_itemid[i]);--获取物品基础属性

					itemid[i] = itemBase.photoId;
					itemnum[i] = _G.tonumber(qiaodao[i]["v"])
				elseif mType[i] == 5 then--英雄
					local heroId = qiaodao[i]["v"]
					_itemid[i] = heroId;
					heroStar = qiaodao[i]["s"]
					_G.print("heroId=================="..heroId)
					local heroData = _G.HeroTable():getItemById(heroId);
					itemid[i] = heroData.photoId
					itemnum[i] = 1
				elseif mType[i] == 8 then--徽章
					_itemid[i] = 8;
					itemid[i] = "5203"
					itemnum[i] = _G.tonumber(qiaodao[i]["v"])
				end

				_G.print(itemid[i])
				if 	_G.tonumber(itemnum[i]) >= 10000 then
					local str = _G.tonumber(itemnum[i])/10000
					itemnum[i] = str.." vạn"
				end	
			end	
			Addup_progress_change()
	end	
		if  isdaily == true then
			_G.print("meiri  renwu  table creat"..taskslen)
			qiandao_list:setVisible(false);
			chengjiurenwu_list:setVisible(false);
			richangrenwu_list:setVisible(true);	
			local tableView = _G.CustomTableView:create(richangrenwu_list, taskslen, achieveItemLayout,1);
		end	 			
		if 	isachieve == true then 
			_G.print("chenjiu  renwu  table creat")
			qiandao_list:setVisible(false);
			chengjiurenwu_list:setVisible(true);
			richangrenwu_list:setVisible(false);	
			local tableView = _G.CustomTableView:create(chengjiurenwu_list, taskslen, dailyItemLayout,1); 
		end	
		if isqiandao == true then
		   initData(_jsonString);
		end
end

function onClick(_sender)
	local name = _sender:getName();
	if name == "yx_back_main" then 
		--this:hide();
		_G.SuperTools():removeUIEffect(this:getName());
		chengjiurenwu_list:removeAllItems();
		richangrenwu_list:removeAllItems();
		qiandao_list:removeAllItems();
		_G.SuperTools():removeUIEffect("jiangli");

		local srcUIName = this:getUserString("SrcUIName", true);
		if(srcUIName == "Item_yunyinghuodong_guaguale") then
			_G.UIManager():FireEvent1f(_G.UE_SHOW, _G.YUNYINGHUODONG_GUAGUALEPOS, "huodong_yunyinghuodong");
		else
			_G.UIManager():FireEvent(_G.UE_SHOW,"main");
			zhujiemian_redpoint_deal(richanFlag, chengjiuFlag, qiandaoFlag);
		end

		this:close();

		-- for i=1,4 do 
		-- 	if(mBoxActionAry[i] ~= nil and mBoxActionAry[i]:isPlaying() == true) then
		-- 		mBoxActionAry[i]:gotoFrameAndPause(0);
		-- 	end	
		-- end	
		-- for i=1,5 do 
		-- 	if(mBoxActionAry2[i] ~= nil and mBoxActionAry2[i]:isPlaying() == true) then
		-- 		mBoxActionAry2[i]:gotoFrameAndPause(0);
		-- 	end	
		-- end	
	elseif name == "tck_renwu_activity_dailyActBtn"	then --每日任务
		tips_panel:setVisible(false)
		isdaily = true;
		isachieve = false;
		isqiandao = false;
		_G.CPacketManager:sendC2SCmd("task:dailyTaskList");
		tck_renwu_activity_dailyActBtn:setEnabled(false);
		tck_renwu_activity_achieveMentBtn:setEnabled(true);
		tck_renwu_activity_qiaodaoBtn:setEnabled(true);
		--jiangli_huoyuedu:setVisible(true)
		renwud_btn_text:loadTexture("8089");
		renwup_btn_text:loadTexture("8090");
		qiaodao_btn_text:loadTexture("8092");

	elseif name == "tck_renwu_activity_achieveMentBtn"	then --成就任务
		tips_panel:setVisible(false)
		isdaily = false;
		isachieve = true;
		isqiandao = false;
		_G.CPacketManager:sendC2SCmd("task:taskList");
		tck_renwu_activity_dailyActBtn:setEnabled(true);
		tck_renwu_activity_achieveMentBtn:setEnabled(false);
		tck_renwu_activity_qiaodaoBtn:setEnabled(true);
		
		renwud_btn_text:loadTexture("8088");
		renwup_btn_text:loadTexture("8091");
		qiaodao_btn_text:loadTexture("8092");
		
	elseif name == "tck_renwu_activity_qiaodaoBtn"	then --签到任务	
		
		isdaily = false;
		isachieve = false;
		isqiandao = true;		
		_G.CPacketManager:sendC2SCmd("signIn:open");
		tck_renwu_activity_dailyActBtn:setEnabled(true);
		tck_renwu_activity_achieveMentBtn:setEnabled(true);
		tck_renwu_activity_qiaodaoBtn:setEnabled(false);
		
		renwud_btn_text:loadTexture("8088");
		renwup_btn_text:loadTexture("8090");
		qiaodao_btn_text:loadTexture("8093");
		qiandao_list:jumpToTop();
	elseif name == "jiangli_ok" then
	
		jiangliyulang_panel:setVisible(false)	
	elseif name == "hyd_baoxiang_btn1" then
		if nowact >= needhuoyue[1] then		
			--_G.SuperTools():removeWidgetEffect(hyd_eff1)
			_G.CPacketManager:sendC2SCmd("task:takeHydReward:"..needhuoyue[1]);
			if(mBoxActionAry[1] ~= nil and mBoxActionAry[1]:isPlaying() == true) then
				_G.print("action1 stop============!!!!!!!!!!!!!!!!!!!!!!!")
				mBoxActionAry[1]:gotoFrameAndPause(0);
			end	
		else
			jiangliyulang_panel:setVisible(true)
			--jiangliyulang:setVisible(true)	
			action:play("jiangliyulang", false);
			needhuoyuedu:setString("25")
			curhuoyudu:setString(nowact)
			rewardyulang(1)	
		end	
	elseif name == "hyd_baoxiang_btn2" then
		if nowact >= needhuoyue[2] then
			--_G.SuperTools():removeWidgetEffect(hyd_eff2)
			_G.CPacketManager:sendC2SCmd("task:takeHydReward:"..needhuoyue[2]);
			if(mBoxActionAry[2] ~= nil and mBoxActionAry[2]:isPlaying() == true) then
				mBoxActionAry[2]:gotoFrameAndPause(0);
			end	
		else
			jiangliyulang_panel:setVisible(true)
			--jiangliyulang:setVisible(true)
			action:play("jiangliyulang", false);
			needhuoyuedu:setString("50")
			curhuoyudu:setString(nowact)
			rewardyulang(2)	
		end	
	elseif name == "hyd_baoxiang_btn3" then
		if nowact >= needhuoyue[3] then
			--_G.SuperTools():removeWidgetEffect(hyd_eff3)
			_G.CPacketManager:sendC2SCmd("task:takeHydReward:"..needhuoyue[3]);
			if(mBoxActionAry[3] ~= nil and mBoxActionAry[3]:isPlaying() == true) then
				mBoxActionAry[3]:gotoFrameAndPause(0);
			end	
		else
			jiangliyulang_panel:setVisible(true)
			--jiangliyulang:setVisible(true)
			action:play("jiangliyulang", false);
			needhuoyuedu:setString("75")	
			curhuoyudu:setString(nowact)
			rewardyulang(3)
		end	
	elseif name == "hyd_baoxiang_btn4" then	
		if nowact >= needhuoyue[4] then
			_G.SuperTools():removeWidgetEffect(hyd_eff[4])
			_G.CPacketManager:sendC2SCmd("task:takeHydReward:"..needhuoyue[4]);
			if(mBoxActionAry[4] ~= nil and mBoxActionAry[4]:isPlaying() == true) then
				mBoxActionAry[4]:gotoFrameAndPause(0);
			end
		else
			jiangliyulang_panel:setVisible(true)
			action:play("jiangliyulang", false);
			needhuoyuedu:setString("100")
			curhuoyudu:setString(nowact)
			rewardyulang(4)	
		end	
	elseif name == "addup_Btn1" then	
		if canTake1 == 1 then
		--	_G.SuperTools():removeEffectNode(effnode1)
			_G.CPacketManager:sendC2SCmd("signIn:takeAddUpGift");
			if(mBoxActionAry2[1] ~= nil and mBoxActionAry2[1]:isPlaying() == true) then
				mBoxActionAry2[1]:gotoFrameAndPause(0);
			end	
		elseif 	canTake1 == 0 then 
			jiangliyulang_panel:setVisible(true)
			action:play("jiangliyulang", false);
			needhuoyuedu:setString("1")
			curhuoyudu:setString(curAddUp)
			rewardyulang(1)	
		end
	elseif name == "addup_Btn2" then
		if canTake2 == 1 then
			--_G.SuperTools():removeEffectNode(effnode2)
			_G.CPacketManager:sendC2SCmd("signIn:takeAddUpGift");
			if(mBoxActionAry2[2] ~= nil and mBoxActionAry2[2]:isPlaying() == true) then
				mBoxActionAry2[2]:gotoFrameAndPause(0);
			end	
		elseif 	canTake2 == 0 then 
			jiangliyulang_panel:setVisible(true)
			action:play("jiangliyulang", false);
			needhuoyuedu:setString("2")
			curhuoyudu:setString(curAddUp)
			rewardyulang(2)			
		end	
	elseif name == "addup_Btn3" then
		if canTake3 == 1 then
			--_G.SuperTools():removeEffectNode(effnode3)
			_G.CPacketManager:sendC2SCmd("signIn:takeAddUpGift");	
			if(mBoxActionAry2[3] ~= nil and mBoxActionAry2[3]:isPlaying() == true) then
				mBoxActionAry2[3]:gotoFrameAndPause(0);
			end	
		elseif 	canTake3 == 0 then 
			jiangliyulang_panel:setVisible(true)
			action:play("jiangliyulang", false);
			needhuoyuedu:setString("3")
			curhuoyudu:setString(curAddUp)
			rewardyulang(3)			
		end	
	elseif name == "addup_Btn4" then
		if canTake4 == 1 then
			--_G.SuperTools():removeEffectNode(effnode4)
			_G.CPacketManager:sendC2SCmd("signIn:takeAddUpGift");		
			if(mBoxActionAry2[4] ~= nil and mBoxActionAry2[4]:isPlaying() == true) then
				mBoxActionAry2[4]:gotoFrameAndPause(0);
			end	
		elseif 	canTake4 == 0 then 
			jiangliyulang_panel:setVisible(true)
			action:play("jiangliyulang", false);
			needhuoyuedu:setString("5")
			curhuoyudu:setString(curAddUp)
			rewardyulang(4)	
		end	
	elseif name == "addup_Btn5" then	
		if canTake5 == 1 then
			--_G.SuperTools():removeEffectNode(effnode5)
			_G.CPacketManager:sendC2SCmd("signIn:takeAddUpGift");
			if(mBoxActionAry2[5] ~= nil and mBoxActionAry2[5]:isPlaying() == true) then
				mBoxActionAry2[5]:gotoFrameAndPause(0);
			end	
			addup_progress:setPercent(0);
			canTake1 = 0
			canTake2 = 0
			canTake3 = 0 
			canTake4 = 0
			canTake5 = 0
		elseif 	canTake5 == 0 then 
			jiangliyulang_panel:setVisible(true)
			action:play("jiangliyulang", false);
			needhuoyuedu:setString("7")
			curhuoyudu:setString(curAddUp)
			rewardyulang(5)	
		end	

	elseif(name == "reward_1" or name == "reward_2" or name == "reward_3") then	
		local itemId = _sender:getUserString("itemId");
		_G.UIManager():FireEvent1s(_G.UE_SHOW, itemId, "tanchu_tips");
	end	
end

function rewardyulang(index)

	local rewardTab = {};
	local yulang_text1 = _G.CTypeCast:findText(this:getLayout(), "yulang_text1");
	local yulang_text2 = _G.CTypeCast:findText(this:getLayout(), "yulang_text2");
	local yulang_text3 = _G.CTypeCast:findText(this:getLayout(), "yulang_text3");

	if isdaily == true then 
		rewardTab = rewards[index]["reward"]
		yulang_text1:setString(_G.TextManager():getText("hyd"))
		yulang_text2:setString(_G.TextManager():getText("cantake"))
		yulang_text3:setString(_G.TextManager():getText("curhyd"))
	elseif isqiandao == true then 
		rewardTab = addUpGifts[index]["awards"]

		yulang_text1:setString(_G.TextManager():getText("qd"))
		yulang_text2:setString(_G.TextManager():getText("cantake2"))
		yulang_text3:setString(_G.TextManager():getText("curday"))
	end	
	for i=1,3 do 
		rewardList[i][4]:setVisible(false);
	end	
	for k,v in _G.pairs(rewardTab) do 
		rewardList[k][4]:setVisible(true);
		if v["t"] == 0 then    --游戏币
			rewardList[k][0]:loadTexture("5253")
			rewardList[k][1]:loadTexture("5044")
			rewardList[k][2]:loadTexture("5260")
			local count = v["v"]
			if count >= 100000 then
				count = count/10000;
			end	
			rewardList[k][3]:setString("x"..count.." vạn")
			rewardList[k][4]:setUserString("itemId",0)

		elseif v["t"] == 1 then    --钻石
			rewardList[k][0]:loadTexture("5252")
			rewardList[k][1]:loadTexture("5030")
			rewardList[k][2]:loadTexture("5259")
			rewardList[k][3]:setString("x"..v["v"])
			rewardList[k][4]:setUserString("itemId",1)
		elseif v["t"] == 8 then    --徽章
			rewardList[k][0]:loadTexture("5252")
			rewardList[k][1]:loadTexture("5203")
			rewardList[k][2]:loadTexture("5259")
			rewardList[k][3]:setString("x"..v["v"])
			rewardList[k][4]:setUserString("itemId",8)	
		elseif v["t"] == 4 then    --道具
			local itemId = v["id"]
			local starlv = v["s"]
			local itemBase = _G.ItemTable():getItemById(itemId);
			local icon = itemBase.photoId;
			local bgId = _G.getPinjieBackground(starlv);
			local iconFrame = _G.getPinjieColor(starlv);
			rewardList[k][0]:loadTexture(bgId)
			rewardList[k][1]:loadTexture(icon)
			rewardList[k][2]:loadTexture(iconFrame)
			rewardList[k][3]:setString("x"..v["v"])
			rewardList[k][4]:setUserString("itemId",itemId)
		end	
	end
end	

function Addup_progress_change()
	if canTake1 == 0 then
		mAddup_txt[1]:setVisible(true);
		mAddup_txt[1]:setText(_G.TextManager():getText("lj1"))
		mAddup_img[1]:setVisible(false);
		mGuanhuan[1]:setVisible(false);
		mQd_baoxiang[1]:setVisible(true);

		-- addup_txt1:setVisible(true)
		-- addup_txt1:setText(_G.TextManager():getText("lj1"));
		-- addup_img1:setVisible(false)
		-- guanhuan1:setVisible(false)
		-- qd_baoxiang1:setVisible(true)
	elseif canTake1 == 1 then
		mAddup_txt[1]:setVisible(true);
		mAddup_txt[1]:setText(_G.TextManager():getText("take"))
		mAddup_img[1]:setVisible(false);
		mQd_baoxiang[1]:setVisible(true);

		-- addup_txt1:setVisible(true)
		-- addup_txt1:setText(_G.TextManager():getText("take"))
		-- addup_img1:setVisible(false)
		-- qd_baoxiang1:setVisible(true)

		if(mBoxActionAry2[1] ~= nil and mBoxActionAry2[1]:isPlaying() == false) then								
			mBoxActionAry2[1]:play("animaBox", true);
		end
	elseif canTake1 == 2 then
		mAddup_txt[1]:setVisible(false);
		mAddup_img[1]:setVisible(true);
		mGuanhuan[1]:setVisible(true);
		mQd_baoxiang[1]:setVisible(false);

		-- addup_txt1:setVisible(false)
		-- addup_img1:setVisible(true)	
		-- guanhuan1:setVisible(true)
		-- qd_baoxiang1:setVisible(false)
	end
	if canTake2 == 0 then
		mAddup_txt[2]:setVisible(true);
		mAddup_txt[2]:setText(_G.TextManager():getText("lj2"))
		mAddup_img[2]:setVisible(false);
		mGuanhuan[2]:setVisible(false);
		mQd_baoxiang[2]:setVisible(true);

		-- addup_txt2:setVisible(true)
		-- addup_txt2:setText(_G.TextManager():getText("lj2"))
		-- addup_img2:setVisible(false)
		-- guanhuan2:setVisible(false)
		-- qd_baoxiang2:setVisible(true)
	elseif canTake2 == 1 then
		mAddup_txt[2]:setVisible(true);
		mAddup_txt[2]:setText(_G.TextManager():getText("take"))
		mAddup_img[2]:setVisible(false);
		mQd_baoxiang[2]:setVisible(true);

		-- addup_txt2:setVisible(true)
		-- addup_txt2:setText(_G.TextManager():getText("take"))
		-- addup_img2:setVisible(false)
		-- qd_baoxiang2:setVisible(true)

		if(mBoxActionAry2[2] ~= nil and mBoxActionAry2[2]:isPlaying() == false) then								
			mBoxActionAry2[2]:play("animaBox", true);
		end
	elseif canTake2 == 2 then
		mAddup_txt[2]:setVisible(false);
		mAddup_img[2]:setVisible(true);
		mGuanhuan[2]:setVisible(true);
		mQd_baoxiang[2]:setVisible(false);

		-- addup_txt2:setVisible(false)
		-- addup_img2:setVisible(true)	
		-- guanhuan2:setVisible(true)
		-- qd_baoxiang2:setVisible(false)
	end	
	if canTake3 == 0 then
		mAddup_txt[3]:setVisible(true);
		mAddup_txt[3]:setText(_G.TextManager():getText("lj3"))
		mAddup_img[3]:setVisible(false);
		mGuanhuan[3]:setVisible(false);
		mQd_baoxiang[3]:setVisible(true);

		-- addup_txt3:setVisible(true)
		-- addup_txt3:setText(_G.TextManager():getText("lj3"))
		-- addup_img3:setVisible(false)
		-- guanhuan3:setVisible(false)
		-- qd_baoxiang3:setVisible(true)
	elseif canTake3 == 1 then
		mAddup_txt[3]:setVisible(true);
		mAddup_txt[3]:setText(_G.TextManager():getText("take"))
		mAddup_img[3]:setVisible(false);
		mQd_baoxiang[3]:setVisible(true);

		-- addup_txt3:setVisible(true)
		-- addup_txt3:setText(_G.TextManager():getText("take"))
		-- addup_img3:setVisible(false)
		-- qd_baoxiang3:setVisible(true)

		if(mBoxActionAry2[3] ~= nil and mBoxActionAry2[3]:isPlaying() == false) then								
			mBoxActionAry2[3]:play("animaBox", true);
		end
	elseif canTake3 == 2 then
		mAddup_txt[3]:setVisible(false);
		mAddup_img[3]:setVisible(true);
		mGuanhuan[3]:setVisible(true);
		mQd_baoxiang[3]:setVisible(false);

		-- addup_txt3:setVisible(false)
		-- addup_img3:setVisible(true)	
		-- guanhuan3:setVisible(true)
		-- qd_baoxiang3:setVisible(false)
	end
	if canTake4 == 0 then
		mAddup_txt[4]:setVisible(true);
		mAddup_txt[4]:setText(_G.TextManager():getText("lj5"))
		mAddup_img[4]:setVisible(false);
		mGuanhuan[4]:setVisible(false);
		mQd_baoxiang[4]:setVisible(true);

		-- addup_txt4:setVisible(true)
		-- addup_txt4:setText(_G.TextManager():getText("lj5"))
		-- addup_img4:setVisible(false)
		-- guanhuan4:setVisible(false)
		-- qd_baoxiang4:setVisible(true)
	elseif canTake4 == 1 then
		mAddup_txt[4]:setVisible(true);
		mAddup_txt[4]:setText(_G.TextManager():getText("take"))
		mAddup_img[4]:setVisible(false);
		mQd_baoxiang[4]:setVisible(true);

		-- addup_txt4:setVisible(true)
		-- addup_txt4:setText(_G.TextManager():getText("take"))
		-- addup_img4:setVisible(false)
		-- qd_baoxiang4:setVisible(true)

		if(mBoxActionAry2[4] ~= nil and mBoxActionAry2[4]:isPlaying() == false) then								
			mBoxActionAry2[4]:play("animaBox", true);
		end
	elseif canTake4 == 2 then
		mAddup_txt[4]:setVisible(false);
		mAddup_img[4]:setVisible(true);
		mGuanhuan[4]:setVisible(true);
		mQd_baoxiang[4]:setVisible(false);

		-- addup_txt4:setVisible(false)
		-- addup_img4:setVisible(true)	
		-- guanhuan4:setVisible(true)
		-- qd_baoxiang4:setVisible(false)
	end
	if canTake5 == 0 then
		mAddup_txt[5]:setVisible(true);
		mAddup_txt[5]:setText(_G.TextManager():getText("lj7"))
		mAddup_img[5]:setVisible(false);
		mGuanhuan[5]:setVisible(false);
		mQd_baoxiang[5]:setVisible(true);

		-- addup_txt5:setVisible(true)
		-- addup_txt5:setText(_G.TextManager():getText("lj7"))
		-- addup_img5:setVisible(false)
		-- guanhuan5:setVisible(false)
		-- qd_baoxiang5:setVisible(true)
	elseif canTake5 == 1 then
		mAddup_txt[5]:setVisible(true);
		mAddup_txt[5]:setText(_G.TextManager():getText("take"))
		mAddup_img[5]:setVisible(false);
		mQd_baoxiang[5]:setVisible(true);

		-- addup_txt5:setVisible(true)
		-- addup_txt5:setText(_G.TextManager():getText("take"))
		-- addup_img5:setVisible(false)
		-- qd_baoxiang5:setVisible(true)

		if(mBoxActionAry2[5] ~= nil and mBoxActionAry2[5]:isPlaying() == false) then								
			mBoxActionAry2[5]:play("animaBox", true);
		end
	end
end	

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	--_sender 对应list , _touchSender 对应点中的控件 
	local name = _sender:getName();
	--if name == "richangrenwu_list" then
	--	selectItem(_curIndex);
	--	Jiangli_onClick( _sender, _curIndex, _touchSender);
	if name == "qiandao_list" then 
		selectItem(_curIndex);
		Jiangli_onClick( _sender, _curIndex, _touchSender);
	--elseif name == "chengjiurenwu_list" then 
	--	selectItem(_curIndex);
	--	Jiangli_onClick( _sender, _curIndex, _touchSender);	
	end
end

function Jiangli_onClick( _sender , _curIndex , _touchSender)
	
	local _curId1 = qiandao_list:getItem(_curIndex);
	--local _curId2 = richangrenwu_list:getItem(_curIndex);
	--local _curId3 = chengjiurenwu_list:getItem(_curIndex);
	if isqiandao == true then 
		_G.print("qiandao_onclick".._curIndex)
		local MyIndex =_touchSender:getUserString("MyIndex");
		local index = _curIndex*6+MyIndex;
		reward["reward"] = {}
		_G.table.insert(reward["reward"], qiaodao[index+1])
		local str = _G.cjson.encode(reward);
		needItem = qiandao_list:getItem(_curIndex):getChildByName(MyIndex);
		local itemId = needItem:getUserString("qiandaoid");
		if index >= monthCount then 
			if index == monthCount then 
				if todaySignIn == 0 then
					_G.print("send......cmd")
					_G.CPacketManager:sendC2SCmd("signIn:takePerDayGift");
					_G.UIManager():FireEvent1s(_G.UE_SHOW,str,"tanchukuang_tongyongjiangli"); 
				else
					if index == 1 then
						_G.UIManager():FireEvent2s(_G.UE_SHOW, itemId, heroStar,"tanchu_tips");
					else	
						_G.UIManager():FireEvent1s(_G.UE_SHOW, itemId, "tanchu_tips");
					end	
				end
			else 
				if index == 1 then
					_G.UIManager():FireEvent2s(_G.UE_SHOW, itemId, heroStar,"tanchu_tips");
				else	
					_G.UIManager():FireEvent1s(_G.UE_SHOW, itemId, "tanchu_tips");
				end	
			end	
		end
	end
end


function selectItem(_row)
	if isdaily == true then
		if _row >= richangrenwu_list:getItemCount() or _row < 0 then
			return;
		end
		local item = richangrenwu_list:getItem(_row);
		--  renwu_itemicon =_G.CTypeCast:findImageView(item, "renwu_itemicon");
	elseif isachieve == true then
		if _row >= chengjiurenwu_list:getItemCount() or _row < 0 then
			return;
		end
		local item = chengjiurenwu_list:getItem(_row);
  	elseif isqiandao == true then
  		if _row >= qiandao_list:getItemCount() or _row < 0 then
			return;
		end
		local item = qiandao_list:getItem(_row);
	--  
	end	
end

function initData(_jsonString)
	local content = _G.cjson.decode(_jsonString);
	local tasks = content["tasks"]
	taskTab = tasks;

	if isqiandao == true then
		
		qiandao_list:removeAllItems();
		chengjiurenwu_list:removeAllItems();
		richangrenwu_list:removeAllItems();
		chengjiurenwu_list:setVisible(false);
		richangrenwu_list:setVisible(false);
		qiandao_list:setVisible(true);
		qiandao_list:jumpToTop();
		for i = 0, QiandaoListLen-1  do
			local row = i / 6;
			local col = _G.SuperTools():rem(i, 6);
			local needItem = nil;
			local newLayout = nil;
			if col == 0 then
			    newLayout =  _G.SuperTools():buildArrangeLayout(qiandaoItemLayout,6,-5);
				qiandao_list:pushBackCustomItem(newLayout);	
				--newLayout:setUserString("qiandaoid", ""..i);				
				needItem = newLayout:getChildByName("0");
			else

				needItem = qiandao_list:getItem(row):getChildByName(""..col);
				needItem:setVisible(true);
			end	
			needItem:setUserString("qiandaoid", _itemid[i+1]);

			local qiandao_item_icon = _G.CTypeCast:findImageView(needItem, "qiandao_item_icon");
			local qiandao_vip_text = _G.CTypeCast:findTextBMFont(needItem, "qiandao_vip_text");
			local qiandao_vip_icon = _G.CTypeCast:findImageView(needItem, "qiandao_vip_icon");
			local qiandao_get = _G.CTypeCast:findLayout(needItem, "qiandao_get");
			local qiandao_item_num = _G.CTypeCast:findTextBMFont(needItem, "qiandao_item_num");
			local qiandao_item_kuang = _G.CTypeCast:findImageView(needItem, "qiandao_item_kuang");
			local qiandao_item_bg = _G.CTypeCast:findImageView(needItem, "qiandao_item_bg");
			local guanhuan = _G.CTypeCast:findImageView(needItem,"guanhuan")
			guanhuan:setVisible(false)
			--newLayout:setUserString("qiandaoid", ""..i);
			qiandao_item_icon:loadTexture(itemid[i+1]);
			qiandao_item_num:setText(itemnum[i+1])
			qiandao_vip_text:setVisible(false)
			qiandao_vip_icon:setVisible(false)
			qiandao_get:setVisible(false)
			if effectId[i+1] ~= "" then
				_G.SuperTools():playUiEffectNode(effectId[i+1], qiandao_item_kuang, this:getName());
			end	
			if i == monthCount and todaySignIn == 0 then
				guanhuan:setVisible(true)
			end	
			if mType[i+1] == 0 then 
				_itemid[i+1] = 8717;
				local itemBase = _G.ItemTable():getItemById(_itemid[i+1]);--获取物品基础属性
				starlv = itemBase.startLv
				local mitembgId = _G.getPinjieBackground(starlv);
				local mitemkuangId = _G.getPinjieColor(starlv);
				qiandao_item_kuang:loadTexture(mitemkuangId)
				qiandao_item_bg:loadTexture(mitembgId)
			end	
			if mType[i+1] == 1 then 
				_itemid[i+1] = 8719;
				local itemBase = _G.ItemTable():getItemById(_itemid[i+1]);--获取物品基础属性
				starlv = itemBase.startLv
				local mitembgId = _G.getPinjieBackground(starlv);
				local mitemkuangId = _G.getPinjieColor(starlv);
				qiandao_item_kuang:loadTexture(mitemkuangId)
				qiandao_item_bg:loadTexture(mitembgId)
			end	
			if mType[i+1] == 8 then 
				_itemid[i+1] = 8790;
				local itemBase = _G.ItemTable():getItemById(_itemid[i+1]);--获取物品基础属性
				starlv = itemBase.startLv
				local mitembgId = _G.getPinjieBackground(starlv);
				local mitemkuangId = _G.getPinjieColor(starlv);
				qiandao_item_kuang:loadTexture(mitemkuangId)
				qiandao_item_bg:loadTexture(mitembgId)
			end
			if (mType[i+1] == 4)  then
				local itemBase = _G.ItemTable():getItemById(_itemid[i+1]);--获取物品基础属性
				starlv = itemBase.startLv
				local mitembgId = _G.getPinjieBackground(starlv);
				local mitemkuangId = _G.getPinjieColor(starlv);
				qiandao_item_kuang:loadTexture(mitemkuangId)
				qiandao_item_bg:loadTexture(mitembgId)
			end	
			if mType[i+1] == 5 then
				local mitembgId = _G.getPinjieBackground(heroStar);
				local mitemkuangId = _G.getPinjieColor(heroStar);
				qiandao_item_kuang:loadTexture(mitemkuangId)
				qiandao_item_bg:loadTexture(mitembgId)
			end	
			if mviplv[i+1] ~= 0 then 
				qiandao_vip_text:setText(_G.TextManager():getText2("viplv",mviplv[i+1]))
				qiandao_vip_icon:setVisible(true)
				qiandao_vip_text:setVisible(true)
			end 
			if i < monthCount then 
				qiandao_get:setVisible(true)
			end	
		end
		qiandao_list:jumpToTop();
		jiangli_huoyuedu:setVisible(false);
		jiangli_leijiqiandao:setVisible(true)
	end	
end




function setTableViewCell(_layout, _index)
	_index = _index + 1;

	local b = taskTab[_index]	
	local rewardTab = b["reward"]
	local rewardTabLen = _G.table.maxn(rewardTab)
	local renwu_name   = _layout:findChildByName("renwu_name");
	local renwu_desc  = _layout:findChildByName("renwu_desc");
	local renwu_progress = _layout:findChildByName("renwu_progress");
	--local renwu_progress_txt 	= _layout:findChildByName("renwu_progress_txt");
	local renwu_button_text = _layout:findChildByName("renwu_button_text");
	local renwu_goto 	= _layout:findChildByName("renwu_goto");
	local reward_item_icon1 	= _layout:findChildByName("reward_item_icon1");
	local reward_item_icon2 = _layout:findChildByName("reward_item_icon2");
	local reward_item_num1  = _layout:findChildByName("reward_item_num1");
	local reward_item_num2 = _layout:findChildByName("reward_item_num2");
	local renwu_huoyuedu = _layout:findChildByName("renwu_huoyuedu");
	local reward_txt = _layout:findChildByName("reward_txt");

	renwu_name   = _G.CTypeCast:cast_Text(renwu_name);
	renwu_desc  = _G.CTypeCast:cast_Text(renwu_desc);
	renwu_progress = _G.CTypeCast:cast_Text(renwu_progress);
	--renwu_progress_txt = _G.CTypeCast:cast_Text(renwu_progress_txt);
	renwu_button_text = _G.CTypeCast:cast_ImageView(renwu_button_text);
	renwu_goto = _G.CTypeCast:cast_Button(renwu_goto);
	reward_item_icon1 	= _G.CTypeCast:cast_ImageView(reward_item_icon1);
	reward_item_icon2 = _G.CTypeCast:cast_ImageView(reward_item_icon2);
	reward_item_num1 = _G.CTypeCast:cast_Text(reward_item_num1);
	reward_item_num2 = _G.CTypeCast:cast_Text(reward_item_num2);
	renwu_huoyuedu = _G.CTypeCast:cast_Text(renwu_huoyuedu);
	reward_txt = _G.CTypeCast:cast_Text(reward_txt);

	reward_txt:setString(_G.TextManager():getText("reward"))

	if isdaily == true then	
		
		_G.print("taskStatus[_index]============="..taskStatus[_index])
		renwu_goto:setVisible(true);
		reward_item_num2:setVisible(true)
		reward_item_icon2:setVisible(true)
		renwu_huoyuedu:setVisible(true)
	--	renwu_goto:setUserString()
		renwu_button_text:loadTexture("8094")
		--renwu_progress_txt:setVisible(true)
		renwu_progress:setVisible(true)
		if taskStatus[_index] == 0 then				
			if taskGoto[_index] == "0" then 
				renwu_goto:setVisible(false);		
			end			
			renwu_goto:setEnabled(true)
			_G.SuperTools():batchSetColor(_layout, _G.Color3B.WHITE);
		elseif 	taskStatus[_index] == 1 then
				renwu_button_text:loadTexture("8095")
				--renwu_progress_txt:setVisible(false)
				_G.SuperTools():batchSetColor(_layout, _G.Color3B.WHITE);
				renwu_goto:setEnabled(true)
				renwu_progress:setVisible(false)
		elseif  taskStatus[_index] == 2 then
				renwu_button_text:loadTexture("8102")
				renwu_goto:setEnabled(false)
				_G.SuperTools():batchSetColor(_layout, _G.MyColor3B.GRAY);
		end				
			--task_icon = _G.CTypeCast:findImageView(newLayout, "task_icon");
			--task_icon:loadTexture("5127")
			
			renwu_name:setText(""..taskName[_index]);
			renwu_desc:setText(""..taskDesc[_index]);
			renwu_progress:setText(_G.TextManager():getText("progress")..taskProgress[_index]);
			reward_item_icon1:loadTexture("5030")
			reward_item_icon2:setVisible(false)
			reward_item_num2:setVisible(false)
			reward_item_num1:setText(rewardnum1[_index])	

		if rewardtype1[_index] == 0 then   --奖励类型 0：金币 1：钻石 3：体力 4：道具 8：徽章
			reward_item_icon1:loadTexture("5044")
		elseif rewardtype1[_index] == 1 then
			reward_item_icon1:loadTexture("5030")
		elseif rewardtype1[_index] == 3 then 
			reward_item_icon1:loadTexture("5031")
		elseif rewardtype1[_index] == 4 then
			local rewardId =  rewardTab[1]["id"]
			local itemBase = _G.ItemTable():getItemById(rewardId);--获取物品基础属性
			local photoId = itemBase.photoId;

			reward_item_icon1:loadTexture(photoId)

		elseif rewardtype1[_index] == 8 then 
			reward_item_icon1:loadTexture("5203")
		end	
		reward_item_num1:setText(rewardnum1[_index])

		if rewardTabLen == 1 then 
			reward_item_num2:setVisible(false)
			reward_item_icon2:setVisible(false)
			renwu_huoyuedu:setVisible(false)
	--	elseif rewardTabLen == 2 then
	--		reward_item_num2:setVisible(false)
	--		reward_item_icon2:setVisible(false)
	--		renwu_huoyuedu:setVisible(false)	
			
		elseif  rewardTabLen == 3 or rewardTabLen == 2 then 
			if rewardTabLen == 2 then
				renwu_huoyuedu:setVisible(false)
			end	
			reward_item_num2:setVisible(true)
			reward_item_icon2:setVisible(true)
			
			if rewardtype2[_index] == 0 then   --奖励类型 0：金币 1：钻石 3：体力 4：道具 8：徽章
				reward_item_icon2:loadTexture("5044")
			elseif rewardtype2[_index] == 1 then
				reward_item_icon2:loadTexture("5030")
			elseif rewardtype2[_index] == 3 then 
				reward_item_icon2:loadTexture("5031")
			elseif rewardtype2[_index] == 4 then
				local rewardId =  rewardTab[2]["id"]
				local itemBase = _G.ItemTable():getItemById(rewardId);--获取物品基础属性
				local photoId = itemBase.photoId;
				reward_item_icon2:loadTexture(photoId)
			elseif rewardtype2[_index] == 8 then 
				reward_item_icon2:loadTexture("5203")
			end	
			reward_item_num2:setText(rewardnum2[_index])
			if rewardTabLen == 3 then
				renwu_huoyuedu:setVisible(true)
				renwu_huoyuedu:setString(_G.TextManager():getText("hyd2")..rewardnum3[_index])
			end
		end  	
		
		jiangli_huoyuedu:setVisible(true)
		jiangli_leijiqiandao:setVisible(false)
	end
	if isachieve == true then
		
		_G.print("taskStatus[_index]============="..taskStatus[_index])
		renwu_goto:setVisible(true);
		reward_item_num2:setVisible(true)
		reward_item_icon2:setVisible(true)
		renwu_huoyuedu:setVisible(true)
	--	renwu_goto:setUserString()
		renwu_button_text:loadTexture("8094")
		--renwu_progress_txt:setVisible(true)
		renwu_progress:setVisible(true)

		if taskStatus[_index] == 0 then
				
				renwu_goto:setVisible(false);
		
		elseif 	taskStatus[_index] == 1 then
				renwu_button_text:loadTexture("8095")
				--renwu_progress_txt:setVisible(false)
				renwu_progress:setVisible(false)
		elseif  taskStatus[_index] == 2 then
				renwu_button_text:load("8102")
				renwu_goto:setEnabled(false)
		end				
		--task_icon = _G.CTypeCast:findImageView(newLayout, "task_icon");
		--task_icon:loadTexture("5127")
		renwu_huoyuedu:setVisible(false)
		renwu_name:setText(""..taskName[_index]);
		renwu_desc:setText(""..taskDesc[_index]);
		renwu_progress:setText(""..taskProgress[_index]);
		reward_item_icon1:loadTexture("5030")
		reward_item_icon2:setVisible(false)
		reward_item_num2:setVisible(false)
		reward_item_num1:setText(rewardnum1[_index])	

		jiangli_huoyuedu:setVisible(false)
		jiangli_leijiqiandao:setVisible(false)
	end	
end	

function CustomTableViewCell_onTouch(_touchWidget, _index)
	_G.print("index: " .. _index);
	--local _curId = richangrenwu_list:getItem(_index);
	--local cell = _G.CustomTableView:tableCellAtIndex(tableView, _index);
	local effnode = _touchWidget:getParent()
	effnode = _G.CTypeCast:cast_ImageView(effnode)
	_index = _index+1;
	local name = _touchWidget:getName();
	

	--TEST
	if(name == "renwu_goto") then
		_G.print("Congratuation!!!");
		if taskStatus[_index] == 0 then
			if taskGoto2[_index][1] == 1 then  --普通副本
				_G.UIManager():getUIViewByName("guanqia_page"):setUserString("SrcUIName", this:getName());
				onClick_guanqia_page(1)									
			elseif taskGoto2[_index][1] == 2 then 	--精英副本
				_G.UIManager():getUIViewByName("guanqia_page"):setUserString("SrcUIName", this:getName());
				onClick_guanqia_page(2)
					
			elseif taskGoto2[_index][1] == 3 then 	--英雄界面
				--_G.UIManager():FireEvent1f(_G.UE_SHOW, _G.OPEN_BAG_TYPE.NORMAL_OPEN, "");	
				--this:hide();
			elseif taskGoto2[_index][1] == 4 then 	--裂缝飞盘
				--_G.UIManager():FireEvent1f(_G.UE_SHOW, _G.OPEN_BAG_TYPE.NORMAL_OPEN, "beibao");	
				--this:hide();
			elseif taskGoto2[_index][1] == 5 then 	--点金手
				_G.UIManager():getUIViewByName("dianjinshou"):setUserString("SrcUIName", this:getName());
				_G.UIManager():FireEvent(_G.UE_SHOW,  "dianjinshou");	
				
			elseif taskGoto2[_index][1] == 6 then 	--抽扭蛋
				_G.UIManager():getUIViewByName("bianqiang_niudan"):setUserString("SrcUIName", this:getName());
				_G.UIManager():FireEvent(_G.UE_SHOW, "bianqiang_niudan");	
				
			elseif taskGoto2[_index][1] == 7 then 	--精神时光屋
				_G.UIManager():getUIViewByName("fuben_jingshenshiguangwu"):setUserString("SrcUIName", this:getName());
				--_G.UIManager():FireEvent(_G.UE_SHOW,  "fuben_jingshenshiguangwu");
				_G.sendC2SCmd("cwsk:openMainUi");	
				
			elseif taskGoto2[_index][1] == 8 then 	--商店
				_G.UIManager():getUIViewByName("zhujiemian_shangdian"):setUserString("SrcUIName", this:getName());
				_G.UIManager():FireEvent(_G.UE_SHOW,  "zhujiemian_shangdian");					
			elseif taskGoto2[_index][1] == 9 then 	--充值界面
				_G.UIManager():getUIViewByName("chongzhi"):setUserString("SrcUIName", this:getName());
				_G.UIManager():FireEvent(_G.UE_SHOW,  "chongzhi");	
				
			elseif taskGoto2[_index][1] == 10 then 	--竞技场
				_G.UIManager():getUIViewByName("zhujiemian_wudaohui"):setUserString("SrcUIName", this:getName());
				_G.UIManager():FireEvent(_G.UE_SHOW,  "zhujiemian_wudaohui");	
				
			elseif taskGoto2[_index][1] == 11 then 	--英雄界面
				_G.UIManager():getUIViewByName("beibao"):setUserString("SrcUIName", this:getName());
				_G.UIManager():FireEvent1f(_G.UE_SHOW, _G.OPEN_BAG_TYPE.HERO_SELECT_EQUIP, "beibao");	
				--this:hide();
			elseif taskGoto2[_index][1] == 12 then 	--附魔界面
				--_G.UIManager():FireEvent1f(_G.UE_SHOW, _G.OPEN_BAG_TYPE.NORMAL_OPEN, "beibao");	
				--this:hide();
			elseif taskGoto2[_index][1] == 13 then 	--挖矿界面
				_G.UIManager():getUIViewByName("zhujiemian_xingqiushouwei"):setUserString("SrcUIName", this:getName());
				_G.UIManager():FireEvent1s(_G.UE_SHOW, "open","zhujiemian_xingqiushouwei");	
				--this:hide();
			elseif taskGoto2[_index][1] == 14 then    --背包
				_G.UIManager():getUIViewByName("beibao"):setUserString("SrcUIName", this:getName());
				_G.UIManager():FireEvent1f(_G.UE_SHOW, _G.OPEN_BAG_TYPE.NORMAL_OPEN, "beibao");	
				
			elseif taskGoto2[_index][1] == 15 then 	--刀锋迷宫
				_G.UIManager():getUIViewByName("fuben_duohuikalinta"):setUserString("SrcUIName", this:getName());
				_G.UIManager():FireEvent(_G.UE_SHOW, "fuben_duohuikalinta");
				--this:hide();
			elseif taskGoto2[_index][1] == 16 then 	--队伍界面	
				_G.UIManager():getUIViewByName("yingxiong_xiangqing"):setUserString("SrcUIName", this:getName());
				_G.UIManager():FireEvent(_G.UE_SHOW, "yingxiong_xiangqing");	
				
			elseif taskGoto2[_index][1] == 17 then 	--熔炉界面
				_G.UIManager():getUIViewByName("zhujiemian_ronglu_hecheng"):setUserString("SrcUIName", this:getName());
				_G.UIManager():FireEvent1s(_G.UE_SHOW, "open", "zhujiemian_ronglu_hecheng");	
				
			elseif taskGoto2[_index][1] == 18 then    --冒险
				_G.UIManager():getUIViewByName("zhujiemian_tansuo"):setUserString("SrcUIName", this:getName());
				_G.UIManager():FireEvent(_G.UE_SHOW, "zhujiemian_tansuo")
			
			elseif taskGoto2[_index][1] == 19 then    --英雄殿堂
				_G.UIManager():getUIViewByName("zhujiemian_yingxiong_diantang"):setUserString("SrcUIName", this:getName());
				_G.UIManager():FireEvent(_G.UE_SHOW, "zhujiemian_yingxiong_diantang")

			end 


		elseif	taskStatus[_index] == 1 then
			_G.print("========================taskid:"..taskId[_index]);
			_G.SuperTools():playUiEffectNode(40006,effnode);
			_G.CPacketManager:sendC2SCmd("task:takeReward:"..taskId[_index]);
		end
	elseif(name == "itemLayout") then
		_G.print("fuck");
		
	end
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
		if(userLv < 30) then
			local content = _G.TextManager():getText("needlv");
			_G.UIManager():FireEvent3s(_G.UE_SHOW, content , "", "", "tanchukuang");
			return;
		elseif(normalGuanSize < 10) then
			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("tips"), "", "", "tanchukuang");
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

function zhujiemian_redpoint_deal(flag1, flag2, flag3)

	if flag1 == 0 and flag2 == 0 and flag3 == 0 then
		_G.UIManager():FireEvent2f(_G.UE_REAPOINT_UPDATE, 0, 0, "main");
	else
		_G.UIManager():FireEvent2f(_G.UE_REAPOINT_UPDATE, 0, 1, "main");
	end
end
