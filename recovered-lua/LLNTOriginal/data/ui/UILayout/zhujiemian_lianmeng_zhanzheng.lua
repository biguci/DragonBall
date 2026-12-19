
local lefttime_key = "lmzz_key";
local isSign;
local stepType;
local canChoose;
function init()
	local rootNode = this:getLayout();	
	lmzz_back = _G.CTypeCast:findButton(rootNode, "lmzz_back");
	type_txt = _G.CTypeCast:findImageView(rootNode, "type_txt");
	rule_txt = _G.CTypeCast:findImageView(rootNode, "rule_txt");
	zqzs_guize = _G.CTypeCast:findText(rootNode, "zqzs_guize"); 
	lefttime =  _G.CTypeCast:findText(rootNode, "lefttime"); 
	sign_up = _G.CTypeCast:findButton(rootNode, "sign_up");
	sign_up_txt = _G.CTypeCast:findImageView(rootNode, "sign_up_txt");
	lmzz_rank = _G.CTypeCast:findButton(rootNode, "lmzz_rank");
	rank_txt =_G.CTypeCast:findImageView(rootNode, "rank_txt");
	reward_tips = _G.CTypeCast:findButton(rootNode, "reward_tips");
	tips_txt = _G.CTypeCast:findImageView(rootNode, "tips_txt");

	zqzs_guizeRichText = _G.RichText:create(zqzs_guize);

end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)

	if _ue == _G.UE_SHOW then
		this:show();
	elseif _ue == _G.UE_HIDE then
		this:hide();
	elseif _ue == _G.UE_RECEIVE_BROADCAST then
	
	elseif _ue == _G.UE_UPDATE then
		_G.MyTimer():registerAgent("Key1", "delay1", this:getName(), 1, 1, false);
		
	end

end
function delay1()
	local msg = "tongWar:openMain"
		_G.sendC2SCmd(msg);
end	
function onLoadJson(_result, _jsonString)
	if (_jsonString == nil or _jsonString == "") then
		return;
	end	
	_G.print(_jsonString)
	local content = _G.cjson.decode(_jsonString);
	local scheduleId = content["scheduleId"];         --赛程ID
	stepType = content["step"]              --赛程类型
	local stepLeftTime = content["stepLeftTime"]      --当前阶段剩余时间
	local subStep = content["subStep"]			--子阶段
	local subStepLeftTime = content["stepLeftTime"]		--子阶段剩余时间
	

	if stepType == "PRELIMINARY_SIGN" then            --初赛报名阶段
		isSign = content["isSign"]                  --是否报名  1已报名  0未报名
		type_txt:loadTexture("8476");
		tips_txt:loadTexture("8479");
		rule_txt:loadTexture("8488");
		if isSign == 0 then
			sign_up_txt:loadTexture("8487")
		elseif isSign == 1 then
			sign_up_txt:loadTexture("8502")
		end	
		zqzs_guizeRichText:setString(_G.TextManager():getText("preliminary_rule"))     

	elseif stepType == "FINALS_SIGN" then             --决赛报名阶段
		canChoose = content["canChoose"]              --是否能选人  1 能 0不能
		local isFinalsTeam = content["isFinalsTeam"]  --是否参赛队伍   1 是  0 否
		if isFinalsTeam == 0 then
			sign_up:setVisible(false);
		else
			sign_up:setVisible(true);	
		end	
		if canChoose == 1 then 
		
			sign_up_txt:loadTexture("8513") 
			--_G.SuperTools():batchSetColor(sign_up, _G.Color3B.WHITE);
		elseif canChoose == 0 then 
			sign_up_txt:loadTexture("8548")
		end	
		type_txt:loadTexture("8484");
		tips_txt:loadTexture("8511")
		rule_txt:loadTexture("8526");                  --没资源cheng
		rank_txt:loadTexture("8512")                   --排名与对阵
		               --挑选战士
		zqzs_guizeRichText:setString(_G.TextManager():getText("final_rule"))                  
	end	

	_G.SuperTools():removeAllCountDown(this:getName());
	_G.SuperTools():createCountDown(subStepLeftTime, lefttime_key, _G.UE_UPDATE, this:getName(), lefttime);--倒计时
	if (this:isShow() == true) then
		return;
	end	
	this:show();
end

function onClick(_sender)
	local name = _sender:getName();
	if name == "lmzz_back" then 
		--this:hide();
		this:close();
		_G.SuperTools():removeAllCountDown(this:getName());
	elseif name == "sign_up" then 
		if stepType == "PRELIMINARY_SIGN" then
			if isSign == 0 then
				_G.UIManager():FireEvent(_G.UE_SHOW,"zhujiemian_lianmeng_baoming");
			elseif isSign == 1 then 
				_G.sendC2SCmd("tongWar:preliminaryCancelSign");
				_G.sendC2SCmd("tongWar:openMain")
			end	
		elseif 	stepType == "FINALS_SIGN" then 
				_G.sendC2SCmd("tongWar:openFinalsChooseMain:0");	
		end	
	elseif name == "lmzz_rank" then 
		if stepType == "PRELIMINARY_SIGN" then
			_G.sendC2SCmd("tongWar:openTongWarRankList");
		elseif 	stepType == "FINALS_SIGN" then 
			_G.UIManager():getUIViewByName("zhujiemian_lianmeng_shijiezhankuang"):setUserString("SrcUIName", this:getName());
			_G.UIManager():FireEvent(_G.UE_SHOW,"zhujiemian_lianmeng_shijiezhankuang");
		end	
	elseif name == "reward_tips" then 
		_G.UIManager():FireEvent1s(_G.UE_SHOW,"preliminary","tanchu_lianmeng_jianglishuoming");

	end	
end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	--_sender 对应list , _touchSender 对应点中的控件 

end