--- for zqy --！


local curlv;
local isture;
local istured;

local xqsw_hero = {};
local xqsw_heroBg = {};
local xqsw_heroSpine ={};

local xqsw_lock_show = {};

local total_Text = {};
local total_Num = {};

local xqsw_TipBg = {};
local xqsw_Tip = {};

local xqsw_barBg = {};
local xqsw_bar = {};
local xqsw_bar_Text = {};

local btn_sw = {};
local btn_js = {};
local btn_jiasu = {};
local btn_hero = {};
local btn_num = {};

local change = {};
local beishu = {};
local awardDesc = {};

local xqsw_Timer = {};

local rootNode

function init()
	rootNode = this:getLayout();

	curlv = 25
	xqsw_heroSpine[1] = _G.CTypeCast:findLayout(rootNode, "xqsw_heroSpine1");
	xqsw_heroSpine[2] = _G.CTypeCast:findLayout(rootNode, "xqsw_heroSpine2");
	xqsw_heroSpine[3] = _G.CTypeCast:findLayout(rootNode, "xqsw_heroSpine3");
	xqsw_heroSpine[4] = _G.CTypeCast:findLayout(rootNode, "xqsw_heroSpine4");

	xqsw_hero[1] =  _G.CTypeCast:findButton(rootNode, "xqsw_hero1");
	xqsw_hero[2] =  _G.CTypeCast:findButton(rootNode, "xqsw_hero2");
	xqsw_hero[3] =  _G.CTypeCast:findButton(rootNode, "xqsw_hero3");
	xqsw_hero[4] =  _G.CTypeCast:findButton(rootNode, "xqsw_hero4");

	xqsw_heroBg[1] =  _G.CTypeCast:findImageView(rootNode, "xqsw_heroBg1");
	xqsw_heroBg[2] =  _G.CTypeCast:findImageView(rootNode, "xqsw_heroBg2");
	xqsw_heroBg[3] =  _G.CTypeCast:findImageView(rootNode, "xqsw_heroBg3");
	xqsw_heroBg[4] =  _G.CTypeCast:findImageView(rootNode, "xqsw_heroBg4");


	xqsw_lock_show[1] =  _G.CTypeCast:findLayout(rootNode, "xqsw_lock_show1");
	xqsw_lock_show[2] =  _G.CTypeCast:findLayout(rootNode, "xqsw_lock_show2");
	xqsw_lock_show[3] =  _G.CTypeCast:findLayout(rootNode, "xqsw_lock_show3");
	xqsw_lock_show[4] =  _G.CTypeCast:findLayout(rootNode, "xqsw_lock_show4");

	total_Text[1] =  _G.CTypeCast:findText(rootNode, "first_Text1");
	total_Text[2] =  _G.CTypeCast:findText(rootNode, "first_Text2");
	total_Text[3] =  _G.CTypeCast:findText(rootNode, "first_Text3");
	total_Text[4] =  _G.CTypeCast:findText(rootNode, "second_Text1");
	total_Text[5] =  _G.CTypeCast:findText(rootNode, "second_Text2");
	total_Text[6] =  _G.CTypeCast:findText(rootNode, "second_Text3");
	total_Text[7] =  _G.CTypeCast:findText(rootNode, "third_Text1");
	total_Text[8] =  _G.CTypeCast:findText(rootNode, "third_Text2");
	total_Text[9] =  _G.CTypeCast:findText(rootNode, "third_Text3");
	total_Text[10] =  _G.CTypeCast:findText(rootNode, "four_Text1");
	total_Text[11] =  _G.CTypeCast:findText(rootNode, "four_Text2");
	total_Text[12] =  _G.CTypeCast:findText(rootNode, "four_Text3");

	total_Num[1] =  _G.CTypeCast:findText(rootNode, "first_Num1");
	total_Num[2] =  _G.CTypeCast:findText(rootNode, "first_Num2");
	total_Num[3] =  _G.CTypeCast:findText(rootNode, "first_Num3");
	total_Num[4] =  _G.CTypeCast:findText(rootNode, "second_Num1");
	total_Num[5] =  _G.CTypeCast:findText(rootNode, "second_Num2");
	total_Num[6] =  _G.CTypeCast:findText(rootNode, "second_Num3");
	total_Num[7] =  _G.CTypeCast:findText(rootNode, "third_Num1");
	total_Num[8] =  _G.CTypeCast:findText(rootNode, "third_Num2");
	total_Num[9] =  _G.CTypeCast:findText(rootNode, "third_Num3");
	total_Num[10] =  _G.CTypeCast:findText(rootNode, "four_Num1");
	total_Num[11] =  _G.CTypeCast:findText(rootNode, "four_Num2");
	total_Num[12] =  _G.CTypeCast:findText(rootNode, "four_Num3");

	xqsw_TipBg[1] =  _G.CTypeCast:findImageView(rootNode, "xqsw_TipBg1");
	xqsw_TipBg[2] =  _G.CTypeCast:findImageView(rootNode, "xqsw_TipBg2");
	xqsw_TipBg[3] =  _G.CTypeCast:findImageView(rootNode, "xqsw_TipBg3");
	xqsw_TipBg[4] =  _G.CTypeCast:findImageView(rootNode, "xqsw_TipBg4");

	xqsw_Tip[1] =  _G.CTypeCast:findText(rootNode, "xqsw_Tip1");
	xqsw_Tip[2] =  _G.CTypeCast:findText(rootNode, "xqsw_Tip2");
	xqsw_Tip[3] =  _G.CTypeCast:findText(rootNode, "xqsw_Tip3");
	xqsw_Tip[4] =  _G.CTypeCast:findText(rootNode, "xqsw_Tip4");

	xqsw_barBg[1] =  _G.CTypeCast:findImageView(rootNode, "xqsw_barBg1");
	xqsw_barBg[2] =  _G.CTypeCast:findImageView(rootNode, "xqsw_barBg2");
	xqsw_barBg[3] =  _G.CTypeCast:findImageView(rootNode, "xqsw_barBg3");
	xqsw_barBg[4] =  _G.CTypeCast:findImageView(rootNode, "xqsw_barBg4");

	xqsw_bar[1] =  _G.CTypeCast:findLoadingBar(rootNode, "xqsw_bar1");
	xqsw_bar[2] =  _G.CTypeCast:findLoadingBar(rootNode, "xqsw_bar2");
	xqsw_bar[3] =  _G.CTypeCast:findLoadingBar(rootNode, "xqsw_bar3");
	xqsw_bar[4] =  _G.CTypeCast:findLoadingBar(rootNode, "xqsw_bar4");

	xqsw_bar_Text[1] =  _G.CTypeCast:findText(rootNode, "xqsw_bar_Text1");
	xqsw_bar_Text[2] =  _G.CTypeCast:findText(rootNode, "xqsw_bar_Text2");
	xqsw_bar_Text[3] =  _G.CTypeCast:findText(rootNode, "xqsw_bar_Text3");
	xqsw_bar_Text[4] =  _G.CTypeCast:findText(rootNode, "xqsw_bar_Text4");
	xqsw_bar_Text[5] =  _G.CTypeCast:findText(rootNode, "xqsw_bar_Text5");


	btn_sw[1] =  _G.CTypeCast:findButton(rootNode, "btn_sw1");
	btn_sw[2] =  _G.CTypeCast:findButton(rootNode, "btn_sw2");
	btn_sw[3] =  _G.CTypeCast:findButton(rootNode, "btn_sw3");
	btn_sw[4] =  _G.CTypeCast:findButton(rootNode, "btn_sw4");

	btn_js[1] =  _G.CTypeCast:findButton(rootNode, "btn_js1");
	btn_js[2] =  _G.CTypeCast:findButton(rootNode, "btn_js2");
	btn_js[3] =  _G.CTypeCast:findButton(rootNode, "btn_js3");
	btn_js[4] =  _G.CTypeCast:findButton(rootNode, "btn_js4");

	btn_jiasu[1] =  _G.CTypeCast:findButton(rootNode, "btn_jiasu1");
	btn_jiasu[2] =  _G.CTypeCast:findButton(rootNode, "btn_jiasu2");
	btn_jiasu[3] =  _G.CTypeCast:findButton(rootNode, "btn_jiasu3");
	btn_jiasu[4] =  _G.CTypeCast:findButton(rootNode, "btn_jiasu4");

	btn_hero[1] =  _G.CTypeCast:findButton(rootNode, "btn_hero1");
	btn_hero[2] =  _G.CTypeCast:findButton(rootNode, "btn_hero2");
	btn_hero[3] =  _G.CTypeCast:findButton(rootNode, "btn_hero3");
	btn_hero[4] =  _G.CTypeCast:findButton(rootNode, "btn_hero4");

	btn_num[1] =  _G.CTypeCast:findTextBMFont(rootNode, "btn_num1");
	btn_num[2] =  _G.CTypeCast:findTextBMFont(rootNode, "btn_num2");
	btn_num[3] =  _G.CTypeCast:findTextBMFont(rootNode, "btn_num3");
	btn_num[4] =  _G.CTypeCast:findTextBMFont(rootNode, "btn_num4");

	change[1] =  _G.CTypeCast:findCheckBox(rootNode, "change1");
	change[2] =  _G.CTypeCast:findCheckBox(rootNode, "change2");
	change[3] =  _G.CTypeCast:findCheckBox(rootNode, "change3");
	change[4] =  _G.CTypeCast:findCheckBox(rootNode, "change4");
	change[5] =  _G.CTypeCast:findCheckBox(rootNode, "change5");
	change[6] =  _G.CTypeCast:findCheckBox(rootNode, "change6");
	change[7] =  _G.CTypeCast:findCheckBox(rootNode, "change7");
	change[8] =  _G.CTypeCast:findCheckBox(rootNode, "change8");
	change[9] =  _G.CTypeCast:findCheckBox(rootNode, "change9");
	change[10] =  _G.CTypeCast:findCheckBox(rootNode, "change10");
	change[11] =  _G.CTypeCast:findCheckBox(rootNode, "change11");
	change[12] =  _G.CTypeCast:findCheckBox(rootNode, "change12");

	xqsw_fuwen_txt = _G.CTypeCast:findText(rootNode, "xqsw_fuwen_txt");
	xusw_tips_txt =  _G.CTypeCast:findText(rootNode, "xusw_tips_txt");
	xusw_tips_txt:setString(_G.TextManager():getText("xusw_tips"))
	xqsw_fuwen_txt:setString(_G.TextManager():getText("rune_set"))

	xqsw_Timer[1] = "xqsw_Timer1";
	xqsw_Timer[2] = "xqsw_Timer2";
	xqsw_Timer[3] = "xqsw_Timer3";
	xqsw_Timer[4] = "xqsw_Timer4";
	xqsw_Timer[5] = "xqsw_Timer5";  --5min刷新一次界面用
	
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)

	if _ue == _G.UE_SHOW then
		_G.sendC2SCmd("mine:openMain");
	elseif _ue == _G.UE_HIDE then
		-- _G.SuperTools():removeAllCountDown(this:getName());
		-- this:hide();
	elseif _ue == _G.UE_RECEIVE_BROADCAST then
		
	elseif _ue == _G.UE_UPDATE then
		for loop = 1 ,4 do
			if _arg0 == xqsw_Timer[loop] then
				_G.SuperTools():removeCountDown(xqsw_Timer[loop], this:getName());
			end
		end
		--_G.UIManager():FireEvent1s(_G.UE_SHOW, "open","zhujiemian_xingqiushouwei");   什么鬼，UE_SHOW都没处理
	end
end

function onLoadJson(_result, _jsonString)
	if(_jsonString == nil) then
		return;
	end
	initdata(_jsonString);
	
end
function initdata( _jsonString )
	-- body
	_G.print("jsonString:" .. _jsonString);
	local content =_G.cjson.decode(_jsonString);
	_G.print("xingqiushouwei_onLoadJson  ".._jsonString);
	local mineTab = content["mines"]
	local speedUpRmb = content["speedUpCost"];

	xqsw_add_mine(mineTab);

	_G.SuperTools():createCountDown(300, xqsw_Timer[5], _G.UE_SHOW, this:getName(), xqsw_bar_Text[5]);
	if(this:isShow() == false) then
		this:show();
	end

	local srcUIName = this:getUserString("SrcUIName", false);
	if(srcUIName ~= "") then
		_G.UIManager():FireEvent(_G.UE_HIDE, srcUIName);
	else
		_G.UIManager():FireEvent(_G.UE_HIDE, "main");
	end

	local uiview = _G.UIManager():getUIViewByName("bianqiang_fuwen");
	if(uiview:isShow()) then
		uiview:hide();
	end
end

function xqsw_add_mine(mineTab)

	local unlocknum = 0; 
	_G.SuperTools():removeAllCountDown(this:getName());
	for k,v in _G.pairs(mineTab) do
		local id = v["id"]
		local isOpen = _G.tonumber(v["isOpen"])
		local leftTime2 = 0
		local totalTime2 = 0
		awardDesc[k] = v["awardDesc"];

		if 0 == isOpen then -- 未开放
			xqsw_hero[id]:setVisible(false);
			xqsw_heroBg[id]:setVisible(false);
			xqsw_lock_show[id]:setVisible(false);

			local unlockTips = v["unlockTips"];
			xqsw_TipBg[id]:setVisible(true);
			xqsw_Tip[id]:setText(""..unlockTips);

			xqsw_barBg[id]:setVisible(false);
			xqsw_bar_Text[id]:setVisible(false);

			btn_sw[id]:setVisible(false);
			btn_js[id]:setVisible(true);
			btn_jiasu[id]:setVisible(false);
			btn_hero[id]:setVisible(false);

			unlocknum = unlocknum + 1;

		elseif 1 == isOpen then -- 开放
			local inKeepMine = v["inKeepMine"];
			local leftTime = v["leftTime"];
			if inKeepMine == 0 then
				xqsw_hero[id]:setVisible(true);
				xqsw_heroBg[id]:setVisible(true);

				xqsw_lock_show[id]:setVisible(false);
				xqsw_TipBg[id]:setVisible(false);
				xqsw_barBg[id]:setVisible(false);
				xqsw_bar_Text[id]:setVisible(false);

				btn_sw[id]:setVisible(false);
				btn_js[id]:setVisible(false);
				btn_jiasu[id]:setVisible(false);
				btn_hero[id]:setVisible(true);

			elseif inKeepMine == 1 then
				xqsw_hero[id]:setVisible(true);
				xqsw_heroBg[id]:setVisible(true);
				xqsw_TipBg[id]:setVisible(false);

				if leftTime > 0 then -- 剩余时间>0 --  -- 守矿未完成，显示倒计时
					local totalTime = _G.tonumber(v["totalTime"]);
					local speedUpCost = _G.tonumber(v["speedUpCost"]);
					xqsw_barBg[id]:setVisible(true);
					xqsw_bar_Text[id]:setVisible(true);

					xqsw_lock_show[id]:setVisible(false);

					_G.SuperTools():createCountDown(leftTime, xqsw_Timer[id], _G.UE_UPDATE, this:getName(), xqsw_bar_Text[id],xqsw_bar[id],totalTime,true);

					btn_sw[id]:setVisible(false);
					btn_js[id]:setVisible(false);
					btn_jiasu[id]:setVisible(true);
					btn_hero[id]:setVisible(false);
					btn_num[id]:setText(""..speedUpCost);
				else
					btn_sw[id]:setVisible(true);
					btn_js[id]:setVisible(false);
					btn_jiasu[id]:setVisible(false);
					btn_hero[id]:setVisible(false);
						
					xqsw_barBg[id]:setVisible(false);
					xqsw_bar_Text[id]:setString("");

					xqsw_lock_show[id]:setVisible(true);

					local extraCosts = v["extraCosts"];
					local num = {0,3,6,9};
					for g,d in _G.pairs(extraCosts) do
						local times = d["times"];
						local cost = d["cost"];
						total_Text[num[id] + g]:setText(_G.TextManager():getText2("awards_times",times));
						total_Num[num[id] + g]:setText(""..cost);
						beishu[g] = times;
					end

					_G.UIManager():FireEvent2f(_G.UE_REAPOINT_UPDATE, 4, 1, "main");
					_G.UIManager():FireEvent2f(_G.UE_REAPOINT_UPDATE, 19, 1, "main");
				end
			end
		end
	end

	if unlocknum == 3 then
		btn_js[3]:setVisible(false);
		btn_js[4]:setVisible(false);
	elseif unlocknum == 2 then
		btn_js[4]:setVisible(false);
	end
end

function onClick(_sender)
	local name = _sender:getName();
	local msg = "";
	_G.print("===========onClick name:"..name);
	if name == "xqsw_back_main" then
		_G.SuperTools():removeAllCountDown(this:getName());
		local srcUIName = this:getUserString("SrcUIName", true);
		_G.print("srcUIName:" .. srcUIName);
		if(srcUIName ~= "") then
			if(srcUIName == "huodong_qitiankuanghuan") then
				_G.UIManager():FireEvent(_G.UE_UPDATE_DATA, srcUIName);  --update,qitian记录点击的日和组
			else
				_G.UIManager():FireEvent(_G.UE_SHOW, srcUIName);  --战斗结束将所有ui关闭，所以这里用show，不是update
			end
		else
			_G.UIManager():FireEvent(_G.UE_SHOW, "main");
		end
		this:close();
	elseif name == "xqsw_tips_Btn" then 
		_G.UIManager():FireEvent1s(_G.UE_SHOW,"xingshoushouwei","tanchu_zuiqiangwangzhe_guizeshuoming");
	elseif(name == "fuwen_xiangqian") then --星球守卫开放等级高于符文
		local heroId = _G.TeamManager():getHeroIdByIndex(0); --默认选择第一个英雄
		if(heroId == "") then
			local content = _G.TextManager():getText("nohero");
			_G.UIManager():FireEvent3s(_G.UE_SHOW, content, "", "", "tanchukuang");
			return;
		end
		_G.TeamManager():setCurSelectHero(heroId);
		_G.UIManager():FireEvent(_G.UE_SHOW, "bianqiang_fuwen");
		--this:hide();
	else
		for loop = 1 ,4 do
			if name == btn_sw[loop]:getName() then 					--领取
				msg = drawAward(loop);
			elseif name == btn_js[loop]:getName() then 				--解锁
				msg = "mine:unLockMine:"..loop;
			elseif name == btn_jiasu[loop]:getName() then 			--加速
				msg = "mine:speedUp:"..loop;
			elseif name == btn_hero[loop]:getName() then 			--派遣
				msg = "mine:keep:"..loop;
			elseif name == xqsw_hero[loop]:getName() then 			--奖励预览
				name = nil;
				_G.print(""..awardDesc[loop]);
				_G.UIManager():FireEvent2s(_G.UE_SHOW, "xingshoushouwei", awardDesc[loop] ,"tanchukuang_qingtongjiangli");	
			end
		end

		if name ~= nil then
			_G.CPacketManager:sendC2SCmd(msg);  
			_G.print("----------"..msg);
			_G.SuperTools():showDamper_Net(true);
		end
	end
end

function exit()

end

-- 领取倍数判断
function drawAward(_loop)
	-- body
	local curid = _G.tonumber(_loop);
	local msg = ""
	local curchange = {};

	--判断当前倍数 无则为 1 倍
	if curid == 1 then
		for loop = 1, 3 do
			curchange[loop] = change[loop]:getSelectedState();
			if curchange[loop] == true then
				msg = "mine:drawAward:"..curid..":"..beishu[loop];
			end
			if curchange[1] == false and curchange[2] == false and curchange[3] == false then
				msg = "mine:drawAward:"..curid..":1";
			end
		end
	elseif curid == 2 then
		for loop = 1, 3 do
			curchange[loop]  = change[loop + 3]:getSelectedState();
			if curchange[loop]  == true then
				msg = "mine:drawAward:"..curid..":"..beishu[loop];
			end
			if curchange[1] == false and curchange[2] == false and curchange[3] == false then
				msg = "mine:drawAward:"..curid..":1";
			end
		end
	elseif curid == 3 then
		for loop = 1, 3 do
			curchange[loop]  = change[loop + 6]:getSelectedState();
			if curchange[loop]  == true then
				msg = "mine:drawAward:"..curid..":"..beishu[loop];
			end
			if curchange[1] == false and curchange[2] == false and curchange[3] == false then
				msg = "mine:drawAward:"..curid..":1";
			end
		end
	elseif curid == 4 then
		for loop = 1, 3 do
			curchange[loop]  = change[loop + 9]:getSelectedState();
			if curchange[loop]  == true then
				msg = "mine:drawAward:"..curid..":"..beishu[loop];
			end
			if curchange[1] == false and curchange[2] == false and curchange[3] == false then
				msg = "mine:drawAward:"..curid..":1";
			end
		end
	end

	return msg;
end

-- 定位当前倍数
function onTouch(_sender, _touchEventType)
	-- body
	local change_name = _sender:getName();
	local flag;
	
	--确定当前倍数
	for loop = 1, 12 do
		if change_name == change[loop]:getName() then
			flag = loop;
		end
	end


	--同一位置 只能选择一种倍数 
	if _touchEventType == 0 then 	 --BEGAN
		if (change[flag]:getSelectedState())== true then
			isture = 1;
		else
			isture = 0;
		end
		istured = isture;
		if flag <= 3 then
			for loop = 1, 3 do
				change[loop]:setSelectedState(false);
			end
		elseif flag <= 6 then
			for loop = 1, 3 do
				change[loop + 3]:setSelectedState(false);
			end
		elseif flag <= 9 then
			for loop = 1, 3 do
				change[loop + 6]:setSelectedState(false);
			end
		elseif flag <= 12 then
			for loop = 1, 3 do
				change[loop + 9]:setSelectedState(false);
			end
		end
	elseif _touchEventType == 1 then --MOVED
		isture = istured;
	elseif _touchEventType == 2 then --ENDED
		if isture == 1 then
			change[flag]:setSelectedState(false);
		elseif isture == 0 then
			change[flag]:setSelectedState(true);
		end
	end
end