local rootNode;
local action;
local rewardIcon = {};
local rewardFrame = {};
local animaOver;
local mTips = {};

local liangmeng_tipsText
local zhandoujiesuan_panel
local sbk_failMoney
local sbk_failScore
local bianqiangtujing
local button_panel
local liangmeng_tipsPanel
local zhandoujiesuan
local shabakejiesuan
local zdjs_zqzs_shibai_money
local zdjs_zqzs_shibai_winPoint
local zdjs_zqzs_shibai_dsb

function init()
	rootNode = this:getLayout();
	action = this:getActionTimeline();

	liangmeng_tipsText = _G.CTypeCast:findText(rootNode, "liangmeng_tipsText");
	zhandoujiesuan_panel = _G.CTypeCast:findLayout(rootNode, "zhandoujiesuan_panel");
	sbk_failMoney = _G.CTypeCast:findText(rootNode, "sbk_failMoney");
	sbk_failScore = _G.CTypeCast:findText(rootNode, "sbk_failScore");
	bianqiangtujing = _G.CTypeCast:findLayout(rootNode, "bianqiangtujing");
	button_panel = _G.CTypeCast:findLayout(rootNode, "button_panel");
	liangmeng_tipsPanel = _G.CTypeCast:findLayout(rootNode, "liangmeng_tipsPanel");
	zhandoujiesuan = _G.CTypeCast:findLayout(rootNode, "zhandoujiesuan");
	shabakejiesuan= _G.CTypeCast:findLayout(rootNode, "shabakejiesuan");
	zdjs_zqzs_shibai_money= _G.CTypeCast:findText(rootNode, "zdjs_zqzs_shibai_money");
	zdjs_zqzs_shibai_winPoint= _G.CTypeCast:findText(rootNode, "zdjs_zqzs_shibai_winPoint");
	zdjs_zqzs_shibai_dsb= _G.CTypeCast:findText(rootNode, "zdjs_zqzs_shibai_dsb");

	shibai_money_txt = _G.CTypeCast:findText(rootNode, "shibai_money_txt");
	shibai_shendian_txt = _G.CTypeCast:findText(rootNode, "shibai_shendian_txt");
	shibai_dsb_txt = _G.CTypeCast:findText(rootNode, "shibai_dsb_txt");

	rewardIcon[1] = icon_image_1;
	rewardIcon[2] = icon_image_2;
	rewardIcon[3] = icon_image_3;

	rewardFrame[1] = icon_frame_1;
	rewardFrame[2] = icon_frame_2;
	rewardFrame[3] = icon_frame_3;

	mTips[0] = _G.TextManager():getText("challenge_invalid")  --"挑战无效";
	mTips[1] = _G.TextManager():getText("challenge_win") --"挑战胜利（##界面erro）";
	mTips[2] = _G.TextManager():getText("challenge_fail")--"挑战失败，再接再厉！";
	mTips[3] = _G.TextManager():getText("challenge_overtime")--"活动时间已过，挑战失败";

	shibai_money_txt:setString(_G.TextManager():getText("sbjs_money"))
	shibai_shendian_txt:setString(_G.TextManager():getText("sbjs_shendian"))
	shibai_dsb_txt:setString(_G.TextManager():getText("sbjs_dsb"))
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)

	if _ue == _G.UE_SHOW then
		this:show();
	elseif _ue == _G.UE_HIDE then
		this:hide();
	elseif _ue == _G.UE_RECEIVE_BROADCAST then
		
	end

end

function onLoadJson(_result, _jsonString)
	_G.print("--- jiesuan_shibai - ".._jsonString);
	local content = _G.cjson.decode(_jsonString);
	if content == nil then
		return;
	end

	

	_G.print("battle type:" .. _G.Battle_Setting.fightType)

	
	liangmeng_tipsPanel:setVisible(false);

	if _G.Battle_Setting.fightType == 1 then --战斗
		zhandoujiesuan_panel:setVisible(false);
		bianqiangtujing:setVisible(true);
		--jiesuan_shibai_bg:setVisible(true);
		initData();
	elseif _G.Battle_Setting.fightType == 2 or _G.Battle_Setting.fightType == 13 then --武道会（乱斗——竞技场）
		zhandoujiesuan_panel:setVisible(false);
		bianqiangtujing:setVisible(true);
		--jiesuan_shibai_bg:setVisible(true);
		initData();
	elseif _G.Battle_Setting.fightType == 3 or _G.Battle_Setting.fightType == 12 then --精神时光屋（乱斗——错位时空）
		zhandoujiesuan_panel:setVisible(false);
		bianqiangtujing:setVisible(true);
		--jiesuan_shibai_bg:setVisible(true);
		initData();
	elseif _G.Battle_Setting.fightType == 4 then -- 乱斗——刀锋（无）
		initData();
	elseif _G.Battle_Setting.fightType == 5 then --跨服竞技场（乱斗——最强战士）
		jiesuan_shibai_kuafujingjichang(content);

		zhandoujiesuan_panel:setVisible(true);
		zhandoujiesuan:setVisible(true);
		shabakejiesuan:setVisible(false);

		--jiesuan_shibai_bg:setVisible(false);
		bianqiangtujing:setVisible(false);
		initData();
	elseif _G.Battle_Setting.fightType == 6 then --巴比迪飞船（乱斗——奇遇）
		zhandoujiesuan_panel:setVisible(false);
		bianqiangtujing:setVisible(true);
		--jiesuan_shibai_bg:setVisible(true);
		initData();
	elseif _G.Battle_Setting.fightType == 7 then --卡林塔（新）
		zhandoujiesuan_panel:setVisible(false);
		bianqiangtujing:setVisible(true);
		--jiesuan_shibai_bg:setVisible(true);
		initData();
	elseif _G.Battle_Setting.fightType == 9 then         --联盟战争
		zhandoujiesuan_panel:setVisible(false);
		bianqiangtujing:setVisible(true);
		--jiesuan_shibai_bg:setVisible(false);


		local isUseful = content["type"];   --0 挑战无效  1 挑战正常  2 无需挑战直接胜利
		if(isUseful == 0) then --可能要动画
			--Panel_1:setVisible(false);
			liangmeng_tipsPanel:setVisible(true);
			local tips = content["tips"];
			liangmeng_tipsText:setString(tips);
			initData();
		else
			--return;
			liangmeng_tipsPanel:setVisible(false);
			initData();
		end
	elseif _G.Battle_Setting.fightType == 11 then --红绸军
		_G.print("1!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!1111");
		zhandoujiesuan_panel:setVisible(true);
		bianqiangtujing:setVisible(false);

		zhandoujiesuan:setVisible(false);
		shabakejiesuan:setVisible(true);

		local result = _G.tonumber(content["result"]);
		local money = content["money"];
		local score = content["score"];
		if(result ~= 2) then  --0 无效  1 胜利  2  失败  3 时间已过
			liangmeng_tipsPanel:setVisible(true);
			liangmeng_tipsText:setString(mTips[result]);
			shabakejiesuan:setVisible(false);
		else
			liangmeng_tipsPanel:setVisible(false);
			sbk_failMoney:setString("+" .. money);
			sbk_failScore:setString("+" .. score);
		end
		initData(); --决定动画的，所有战斗失败都要有
	end

	this:show();
end

function onClick(_sender)
	local name = _sender:getName();
	if animaOver == false then
		return;
	end
	_G.print(name)
	if name == "left_button" then 	--数据
		_G.UIManager():FireEvent(_G.UE_SHOW, "tanchu_jiesuan_shanghaitongji");
	
	elseif name == "right_button" then --确定
		_G.print("not hide?");
		this:close();
		_G.battle_jiesuan_dealByType(false);	--结算界面逻辑处理

	elseif name == "zhandoujiesuan_panel" then --keyiyou
		-- zhandoujiesuan_panel:setVisible(false);
		-- bianqiangtujing:setVisible(true);
		-- button_panel:setVisible(true);

		-- animaOver = false;
		-- --action:setAnimationEndCallFunc("anima3", this:getName(), "1");	--播放第一个动画
		-- --action:play("anima3", false);

	elseif name == "ronglu_button" then
		_G.UIManager():FireEvent1s(_G.UE_SHOW, "open","zhujiemian_ronglu_hecheng");
	elseif name == "niudan_button" then
		_G.UIManager():FireEvent(_G.UE_SHOW, "bianqiang_niudan");
	elseif name == "zhenrong_button" then
		_G.UIManager():FireEvent(_G.UE_SHOW, "yingxiong_xiangqing");
	elseif(name == "liangmeng_tipsPanel") then
		--this:hide();
		liangmeng_tipsPanel:setVisible(false);
		
	end
end

function initData()
	-- body
	animaOver = false;

	rootNode:stopAllActions();
	rootNode:runAction(action); --退出的时候 stopAllActions ，重新打开就要runAction，不然播不了动画，卡死了。
	action:setAnimationEndCallFunc("animation0", this:getName(), "1");	--播放第一个动画
	action:play("animation0", false);
	_G.AudioManager():playBackgroundSound("false", false);
end

function ActionTimeLine_onFinished(_animationName, _key)
	if(_animationName == "animation0") then
		animaOver = true;
		rootNode:stopAllActions();
	end
	
	-- if _animationName == "anima1" then
	-- 	jiesuan_shibai_bg:setVisible(true);
	-- 	action:setAnimationEndCallFunc("anima2", this:getName(), "2");	--播放第一个动画
	-- 	action:play("anima2", false);

	-- elseif _animationName == "anima2" then
	-- 	animaOver = true;
	-- elseif _animationName == "anima3" then
	-- 	animaOver = true;
	-- 	rootNode:stopAllActions();
	-- end
end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	--_sender 对应list , _touchSender 对应点中的控件 

end

function jiesuan_shibai_kuafujingjichang(_content)
	--local isWin = _content["isWin"];
	local money = _content["money"];
	local dsb = _content["dsb"];
	local count = _content["count"];
	local keepWinPoint = _content["keepWinPoint"];

	zdjs_zqzs_shibai_money:setString("+" .. money);
	zdjs_zqzs_shibai_dsb:setString("+" .. dsb);
	zdjs_zqzs_shibai_winPoint:setString("+" .. count);
	--zdjs_zqzs_shengli_keepWinPoint:setString("+" .. keepWinPoint);	
end

