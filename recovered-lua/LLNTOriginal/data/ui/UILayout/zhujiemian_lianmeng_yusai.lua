
local cdtimes_key = "yusai_key"
local isupdate = false;
function init()
	local rootNode = this:getLayout();	
	lmys_back = _G.CTypeCast:findButton(rootNode, "lmys_back");
	matching =  _G.CTypeCast:findButton(rootNode, "matching");
	my_score = _G.CTypeCast:findText(rootNode, "my_score");
	left_nums = _G.CTypeCast:findText(rootNode, "left_nums");
	cdtimes = _G.CTypeCast:findText(rootNode, "cdtimes");
	mytong_rank = _G.CTypeCast:findButton(rootNode, "mytong_rank");
	rewardtips = _G.CTypeCast:findButton(rootNode, "rewardtips");
	alltongs_rank =_G.CTypeCast:findButton(rootNode, "alltongs_rank");
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)

	if _ue == _G.UE_SHOW then
		this:show();
	elseif _ue == _G.UE_HIDE then
		isupdate = false;
		this:hide();
	elseif _ue == _G.UE_RECEIVE_BROADCAST then

	elseif _ue == _G.UE_UPDATE then
		isupdate = true;
		local msg = "tongWar:openMain"
		_G.sendC2SCmd(msg);	
	end

end

function onLoadJson(_result, _jsonString)
	if (_jsonString == nil or _jsonString == "") then
		return;
	end	
	_G.battle_setFightType(9);
	_G.print(_jsonString);
	local content = _G.cjson.decode(_jsonString);
	local lefttime = content["stepLeftTime"];	--阶段剩余时间
	local stepType = content["step"];            --阶段
	local subStep = content["subStep"]         --子阶段
	local subStepLeftTime = content["subStepLeftTime"]     --子阶段剩余时间
	local isSign = content["isSign"];          --是否报名 1是  0不是 
	local myScore = content["myScore"]
	local leftPkCount = content["leftPkCount"]


	my_score:setString(myScore);
	left_nums:setString(leftPkCount);

	_G.SuperTools():removeAllCountDown(this:getName());
	_G.SuperTools():createCountDown(lefttime, cdtimes_key, _G.UE_UPDATE, this:getName(), cdtimes);--倒计时
	if (isupdate == true) then
		return;
	end	
	this:show();
end

function onClick(_sender)
	local name = _sender:getName();
	if name == "lmys_back" then 
		isupdate = false;
		_G.SuperTools():removeAllCountDown(this:getName());
		--this:hide();
		this:close();

		--有点恶心，先这样吧 @jt 2016.7.28
		local view = _G.UIManager():getUIViewByName("zhujiemian_lianmeng"); 
		view:show();
		_G.sendC2SCmd("tong:openTongSystemUI"); --回到联盟主界面
	elseif name == "matching" then 
		_G.SuperTools():setDelayTimeForBtn(matching, 0.5);
		_G.sendC2SCmd("tongWar:preliminaryFight")
		_G.SuperTools():showDamper_Net(true);
			--保存进入战斗前需要隐藏的脚本名，战斗加载过程中会隐藏
		--
		_G.UIManager():addFightHideUI("zhujiemian_lianmeng_yusai");
		_G.UIManager():addFightHideUI("zhujiemian_lianmeng");
		_G.UIManager():addFightHideUI("main");
	elseif name == "alltongs_rank" then 
		_G.sendC2SCmd("tongWar:openAllTongScoreRankList")
	elseif name == "mytong_rank" then 
		_G.sendC2SCmd("tongWar:openOwnTongScoreRankList");
	elseif name == "rewardtips" then 
		_G.UIManager():FireEvent1s(_G.UE_SHOW,"preliminary","tanchu_lianmeng_jianglishuoming");

	end	
end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	--_sender 对应list , _touchSender 对应点中的控件 

end