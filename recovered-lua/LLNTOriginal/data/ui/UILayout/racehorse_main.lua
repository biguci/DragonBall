local mRoadArry = {}; 	     --跑道控件
local mPlayerArry = {}; 	 --玩家控件
local mPlayerIconArry = {}; 	 --玩家控件
local mStartPointArry = {};  --起点
local mTargetPointArry = {}; --终点
local mPlayerSize = 4;
local mStartSpeed = {};  --开始速度
local mEndSpeed = {};    --末速度
local mReachCount = 0;   --到达终点个数 第三个到达终点结束比赛
local mBoolReachPlayer = {}; --到达总得玩家
local mDistance = 0;     --跑道长度
local mRankArry = {} ;   --比赛名次
local mIsAddSpeed  = 1;      --是否到达3/4处 开始加速
local mHadTime = 0;                   --已经过了多长时间
local mUpdateTime = 0.2;              --定时器帧数
local mTotalTime  =  30;              --第三个到达终点的时间为
local mAcceleration =  {}; --冲刺加速度
local mAddSpaceTime = 0.1; --冲刺时定时器速度
local mAddSpaceTimeCount = 0;
local mAccelerationTime = 1; --加速度时间
local mHasAccelerationTime = 0; --剩余加速时间

--local mTestLeftTime= 0; --冲刺到结束时间
local mNextCDTimeText; --倒计时
local mNextCDText;
local tips ={};
local mNextRaceCountDownSecond = 0; --比赛倒计时
local mRacingCountDownSecond =0; --比赛剩余时间
local mRacingTotalSecond = 0; --比赛总时长
local mDoladHorseArry ={};
local mDoladFirstSpeedArry ={};
local mRacingDataArr ={};
local mTempleTime = 0;
local mTempleSpeedArr ={};
local mTempleAccelerationArr ={};
local mIsOpen = false; --是否进来赛马界面 
local mCloseBtn ;
local mNextCompetitionLy; --下场比赛倒计时
local mIngCompetitionLy; --已经开赛时间
local mIngCDText;
local mIngCDTimeText;
local txtgold;
local txtlefttimes_num;
local mbtn_close
local mBtn_xiazhu
local mBtn_shixixiazhu
local mBtn_rankPlayer
local mBtn_skip;

local mXiazhulayout;
local mcurXiazhuText
local mcurXiazhuHero
local mtip_Bg
local mtip_photo
local mtip_kuang
local mcurXiazhuRmbText
local mcurXiazhuRmb
local mcurXiazhuObbsbText
local mcurXiazhuObbsbNumText
local txttitle;
local ShadeLayout; --遮罩
local Winly= {};
local WinlyAction = {};
local isShowWin = false;
local curFirstIndex = 0;
local mEmojiBg ={};
local mEmojiIcon ={};
local mEmojiIconNormal ={};
local mEmojiIconWin ={};
local mEmojiIconFailed ={};
function init()
	local rootNode = this:getLayout();
	mCloseBtn = _G.CTypeCast:findButton(rootNode, "btn_close");
	tips = {};
	mRoadArry = {};
	mPlayerArry ={};
	mStartPointArry = {};
	mTargetPointArry = {};
	mPlayerIconArry = {};
	WinlyAction = {};
	Winly ={};
	mEmojiBg ={};
    mEmojiIcon ={};
	mEmojiIconNormal = {1,5,6,7,8,9,10,11}; --普通表情
	mEmojiIconWin ={55,21,37,39,40,43,53,54}; --胜利表情
    mEmojiIconFailed ={3,4,18,22,24,25,30,38}; --失败表情
	tips[1] =  _G.TextManager():getText("run_main_tips1") --"下场比赛倒计时:"
	tips[2] = _G.TextManager():getText("run_main_tips2") --"比赛正在进行中..."
	tips[3] = _G.TextManager():getText("run_main_tips3") --"本次下注精灵:"
	tips[4] = _G.TextManager():getText("run_main_tips4") -- "本次下注金额:"
	tips[5] = _G.TextManager():getText("run_main_tips5") --"赔率:"
	tips[6] = _G.TextManager():getText("run_main_tips6") --"下注"
	tips[7] = _G.TextManager():getText("run_main_tips7") --"宝可梦大赛跑"
	tips[8] = _G.TextManager():getText("run_huifang") --"比赛回放中..."
	tips[9] = _G.TextManager():getText("run_xiazhu_time") --"下注倒计时:"
	local action = this:getActionTimeline();
	for i=1, mPlayerSize do
	  mRoadArry[i] = _G.CTypeCast:findImageView(rootNode, "road_"..i);
	  mPlayerArry[i] = _G.CTypeCast:findImageView(rootNode, "tipsplayer_"..i);
	  --mPlayerArry[i]:setVisible(true);
	  mStartPointArry[i] = _G.CTypeCast:findLayout(rootNode, "startPoint_"..i);
	  mTargetPointArry[i] = _G.CTypeCast:findLayout(rootNode, "targetPoint_"..i);
	  mPlayerIconArry[i] = _G.CTypeCast:findImageView(rootNode, "roadPlayer_"..i);
	  Winly[i] = _G.CTypeCast:findLayout(rootNode, "Winly_"..i);
	  Winly[i]:setVisible(false);
	  WinlyAction[i] = action:clone();
	  Winly[i]:runAction(WinlyAction[i]);
	  mEmojiBg[i] = _G.CTypeCast:findImageView(rootNode, "emojiBg_"..i);
	  mEmojiBg[i]:setVisible(false);
      mEmojiIcon[i] = _G.CTypeCast:findImageView(rootNode, "emojiIcon_"..i);
	end
	

	mDistance = mTargetPointArry[1]:getPosition().x;
	mNextCDTimeText = _G.CTypeCast:findText(rootNode,"mNextCDTimeText");
	mNextCDText = _G.CTypeCast:findText(rootNode,"mNextCDText");
	--mNextCDText:setString(tips[1]);
	
	mNextCompetitionLy = _G.CTypeCast:findLayout(rootNode,"mNextCompetitionLy");
    mIngCompetitionLy = _G.CTypeCast:findLayout(rootNode,"mIngCompetitionLy");

	mIngCDText = _G.CTypeCast:findText(rootNode,"mIngCDText");
    txtgold =  _G.CTypeCast:findText(rootNode,"txtgold");
	txtlefttimes_num =  _G.CTypeCast:findText(rootNode,"txtlefttimes_num");
	
	mbtn_close =  _G.CTypeCast:findButton(rootNode,"btn_close");
    mBtn_xiazhu =  _G.CTypeCast:findButton(rootNode,"xiazhuBtn");
    mBtn_shixixiazhu =  _G.CTypeCast:findButton(rootNode,"shixixiazhuBtn");
    mBtn_rankPlayer =  _G.CTypeCast:findButton(rootNode,"rankPlayerBtn");
	mBtn_skip =  _G.CTypeCast:findButton(rootNode,"btn_skip");
	
	mXiazhulayout = _G.CTypeCast:findLayout(rootNode,"xiazhulayout");
    mcurXiazhuText = _G.CTypeCast:findText(rootNode,"curXiazhuText");
    mcurXiazhuHero = _G.CTypeCast:findText(rootNode,"curXiazhuHero");
    mtip_Bg = _G.CTypeCast:findImageView(rootNode,"tip_Bg");
    mtip_photo = _G.CTypeCast:findImageView(rootNode,"tip_photo");
    mtip_kuang = _G.CTypeCast:findImageView(rootNode,"tip_kuang");

    mcurXiazhuRmbText   = _G.CTypeCast:findText(rootNode,"curXiazhuRmbText");
    mcurXiazhuRmb  = _G.CTypeCast:findText(rootNode,"curXiazhuRmb");
    mcurXiazhuObbsbText  = _G.CTypeCast:findText(rootNode,"curXiazhuObbsbText");
    mcurXiazhuObbsbNumText  = _G.CTypeCast:findText(rootNode,"curXiazhuObbsbNumText");
	txtshop  = _G.CTypeCast:findText(rootNode,"txtshop");
	txttitle  = _G.CTypeCast:findText(rootNode,"txttitle");
	txttitle:setString(tips[7]);

	
	txtshop:setString(tips[6]);
	mcurXiazhuText:setString(tips[3]);
	mcurXiazhuRmbText:setString(tips[4]);
	mcurXiazhuObbsbText:setString(tips[5]);
	mXiazhulayout:setVisible(false);
	
	mNextCompetitionLy:setVisible(false);
    mIngCompetitionLy:setVisible(false);
	mBtn_skip:setVisible(false);
	ShadeLayout = _G.CTypeCast:findLayout(rootNode,"ShadeLayout");
	ShadeLayout:setVisible(false);
    setRmbAndMoney();
	isShowWin = false;
end



function onLuaEvent(_ue, _arg0, _arg1, _arg2)
	if _ue == _G.UE_SHOW then
	    local msg = "kursaal:race:openRaceMainUi";
		_G.sendC2SCmd(msg);
		mIsOpen = true;
		mCloseBtn:setVisible(false); --要下发数据才可以退出赛马界面
		this:show();
	elseif _ue == _G.UE_HIDE then
		this:hide();
	elseif _ue == _G.UE_UPDATE then --隐藏赛马
	    --clickStartGame();
		--_G.UIManager():FireEvent1s1f(_G.UE_UPDATE, "hideBtnKey", i, this:getName());
		--_G.UIManager():FireEvent1s(_G.UE_UPDATE,"runeUpdate","zhujiemian_hero")
		if _arg0 == "hideBtnKey" then
			mBtn_xiazhu:setVisible(false);
			return;
		elseif _arg0 == "showBtnKey" then
		    mBtn_xiazhu:setVisible(true);
			return;
	    elseif _arg0 == "resetPosKey" then
		   hidePlayerAndSetPos();
		   showNextCompeteTime();
           hideWinLayoutPos();
           mNextCDText:setString(tips[9]);		   
	       setLeftTime(_G.tonumber(mNextRaceCountDownSecond));
		   return;
		end

	end

end

function onLoadJson(_result, _jsonString)
	if _jsonString == nil then
		return;
	end
	setRmbAndMoney();
	_G.print("---racehorse_main server:  ".._jsonString);
	local content = _G.cjson.decode(_jsonString);
	local _type = content["type"];
	local isOnBet = content["isOnBet"];
	if isOnBet == 1 then --1：有下注 0: 没下注
	   _G.print("isOnBet="..isOnBet);
	   local betRmb =   content["betRmb"]; 
	   local odds = content["odds"]; 
	   local betHeroId =  content["betHeroId"]
	   mXiazhulayout:setVisible(true);
	   local heroData = _G.HeroTable():getItemById(betHeroId);
	   mcurXiazhuHero:setString(heroData.name);
	   local bgIcon = _G.itemBackgroundMap[heroData.defaultStar];
	   mtip_photo:loadTexture(heroData.photoId);
	   local kuangIcon = _G.getPinjieColor(heroData.startLv);
	   mtip_kuang:loadTexture(kuangIcon)
	   mtip_Bg:loadTexture(bgIcon);

	   mcurXiazhuRmb:setString(""..betRmb); --下注金额
	   mcurXiazhuObbsbNumText:setString(""..odds); --赔率
	   --txtshop:setString(tips[9]);
	   mBtn_xiazhu:setVisible(false);
	elseif isOnBet == 0 then
	    mXiazhulayout:setVisible(false);
		txtshop:setString(tips[6]);
		mBtn_xiazhu:setVisible(true);
	end

	
	if _type ==0 then --下场比赛倒计时
	   mCloseBtn:setVisible(true);
	   mNextRaceCountDownSecond = 0;
	   mNextRaceCountDownSecond = content["nextRaceCountDownSecond"];
	   _G.print("-------mNextRaceCountDownSecond="..mNextRaceCountDownSecond);
	   showNextCompeteTime();
	   hidePlayerAndSetPos();
	   local isXiaZhu = content["isXiaZhu"];
	   if isXiaZhu ==0  then --0:下注倒计是  1:比赛倒计时
		  mNextCDText:setString(tips[9]);
	   elseif isXiaZhu ==1 then
	      mNextCDText:setString(tips[1]);
	   end
	   _G.print("-------mNextRaceCountDownSecond END");
	   setLeftTime(_G.tonumber(mNextRaceCountDownSecond));
	  local originPointHero = content["originPointHero"];
	  for k,v in _G.pairs(originPointHero) do --遍历数组
	      local trace =  v["trace"];
		  local heroId = v["heroId"];
		  local heroProp = _G.HeroTable():getItemById(heroId);
		  mPlayerIconArry[trace]:loadTexture(heroProp.headIcon); 
	  end
	elseif _type ==1 then --当前比赛信息
	   mCloseBtn:setVisible(true);
	   showHadCompeteTime();
	   raceHorseArry = {};
	   mDoladFirstSpeedArry = {};
	   mRacingDataArr = {};
	   
	   mRacingCountDownSecond= content["RacingCountDownSecond"]; --比赛剩余时间
	   mRacingTotalSecond = content["RacingTotalSecond"]; --比赛总时长
	   mNextRaceCountDownSecond = content["nextRaceCountDownSecond"];

	   mTotalTime = _G.tonumber(mRacingTotalSecond);
	   mHadTime = _G.tonumber(mRacingTotalSecond) - _G.tonumber(mRacingCountDownSecond);
	   
	   
	   --开始比赛
	    local mRacingData = content["RacingData"];
		local isPlayBack = content["isPlayBack"]; --是否回放 “true”
	    for k,v in _G.pairs(mRacingData) do --遍历数组
		    local mNumber = v["trace"]; 
			mRacingDataArr[mNumber] ={};
			mRacingDataArr[mNumber]["rank"] = v["rank"];
		    mRacingDataArr[mNumber]["heroId"] = v["heroId"];
		    mRacingDataArr[mNumber]["speed"]= v["speed"];
		end
		
	    if isPlayBack == "true" then
		  mBtn_skip:setVisible(true);
		  ShadeLayout:setVisible(true);
		  mIngCDText:setString(tips[8]);
	      --mbtn_close:setVisible(false);
          --mBtn_xiazhu:setVisible(false);
          --mBtn_shixixiazhu:setVisible(false);
          --mBtn_rankPlayer:setVisible(false);
		  
	   else
	      mBtn_skip:setVisible(false);
		  ShadeLayout:setVisible(false);
	      --mbtn_close:setVisible(true);
          --mBtn_xiazhu:setVisible(true);
          --mBtn_shixixiazhu:setVisible(true);
          --mBtn_rankPlayer:setVisible(true);
		  mIngCDText:setString(tips[2]);
	   end
	   
	   --addLeftTime();
	   initGame();
	   calculateOriginalPos();
	   clickStartGame();   
	   showEmoji();
	end 
	
    
end

function setLeftTime(_left)
	if (_left > 0) then
	    --_G.SuperTools():removeAllCountDown(this:getName())
		--_G.SuperTools():createCountDown(_left, "racehorse_leftTime", _G.UE_UPDATE_DATA, this:getName(), mNextCDTimeText);
		createCountDownMy(_left);
	else	
		mNextCDTimeText:setString("00:00:00")
	end

end

function addLeftTime() --已进行时间
         --mTempleTime = mHadTime;
		  --_G.SuperTools():removeAllCountDown(this:getName())
        --_G.MyTimer():unregisterAgent("addLeftTimeKey",this:getName());
        --_G.MyTimer():registerAgent("addLeftTimeKey", "showRaceTime", this:getName(),1, -1, true);  --注册个定时器，大概 1秒检测是否release，否则判定为一直touch
end

function showRaceTime()
    --mTempleTime = mTempleTime + 1;
    --if _G.tonumber(mTempleTime) >= _G.tonumber(mRacingTotalSecond) then
	   --mTempleTime  = 0;
	   --_G.MyTimer():unregisterAgent("addLeftTimeKey",this:getName());
	--end
	--..mTempleTime.."秒"
	mIngCDText:setString(tips[2]);
end

function onClick(_sender)
     _G.print("------onClick");
	local name = _sender:getName();
	if name == "btn_close" then
		mIsOpen = false;
		this:hide();
		_G.UIManager():FireEvent(_G.UE_SHOW,"main");
	elseif name == "startGameBtn" then --开始游戏
	  _G.print("------startGameBtn");
	  clickStartGame();
	elseif name == "rankPlayerBtn" then --最佳玩家
	    clickrankPlayerBtn();
	elseif name == "xiazhuBtn" then --下注
	  clickXiaZhuBtn();
	elseif name == "shixixiazhuBtn" then --实时下注
	  clickShiShiXiaZhuBtn();
	elseif name == "btnadd_gold" then
	   _G.UIManager():FireEvent(_G.UE_SHOW, "chongzhi");
	elseif name == "btnadd_times" then
	  _G.UIManager():FireEvent(_G.UE_SHOW, "dianjinshou");
	elseif name == "btnhelp" then --TODO
	   _G.UIManager():FireEvent1s(_G.UE_SHOW,"racehorse","tanchu_zuiqiangwangzhe_guizeshuoming"); --提示需要改
	elseif name == "btn_skip" then --跳过
	    _G.MyTimer():unregisterAgent("startGameKey",this:getName());
		_G.MyTimer():unregisterAgent("addLeftTimeKey",this:getName());
		_G.MyTimer():unregisterAgent("mAddSpeedKey",this:getName());
		_G.MyTimer():unregisterAgent("CountDownMyKey",this:getName());
		stopShowRegisterAgent();
	    local msg = "kursaal:race:openPresentation";
        _G.sendC2SCmd(msg);
	end
end

function clickShiShiXiaZhuBtn()
    _G.UIManager():FireEvent(_G.UE_SHOW, "racehorse_realtimebet");
end

function clickrankPlayerBtn()
    _G.UIManager():FireEvent(_G.UE_SHOW, "racehorse_rank");
end

function clickXiaZhuBtn() --下注
    --_G.UIManager():FireEvent(_G.UE_SHOW, "racehorse_xiazhu");
    local msg = "kursaal:race:openBetUi";
   _G.sendC2SCmd(msg);
   --mBtn_xiazhu:setVisible(false);

end

function clickStartGame() --开始游戏
    _G.MyTimer():unregisterAgent("startGameKey",this:getName());
	_G.MyTimer():registerAgent("startGameKey", "startGame", this:getName(),mUpdateTime, -1, true);  --注册个定时器，大概 1秒检测是否release，否则判定为一直touch
end

function initGame()
   --速度
	mStartSpeed = {};
    mStartSpeed[1] = mRacingDataArr[1]["speed"]; --40;  --速度: 8/0.2=40m/s
	mStartSpeed[2] = mRacingDataArr[2]["speed"]; --38;--速度: 7.6/0.2=38m/s
	mStartSpeed[3] = mRacingDataArr[3]["speed"]; --30;  --速度: 6/0.2=30m/s
	mStartSpeed[4] = mRacingDataArr[4]["speed"]; --50; --速度: 10/0.2=50m/s
	
	--冲刺速度
	mEndSpeed = {};
	
	--加速度
	mAcceleration = {};
	mAcceleration[1] = 0;
	mAcceleration[2] = 0;
	mAcceleration[3] = 0;
	mAcceleration[4] = 0;
	
	--名次
	mRankArry[1] = mRacingDataArr[1]["rank"];
	mRankArry[2] = mRacingDataArr[2]["rank"];
	mRankArry[3] = mRacingDataArr[3]["rank"];
	mRankArry[4] = mRacingDataArr[4]["rank"];
	
	mIsAddSpeed  = 1;
	mHadTime = 0;
	mAddSpaceTimeCount = 0;
	isShowWin = false;
	for i=1,4 do
	    local heroProp = _G.HeroTable():getItemById(mRacingDataArr[i]["heroId"]);
	   mPlayerIconArry[i]:loadTexture(heroProp.headIcon); 
	   --mPlayerArry[i]:setVisible(true);
	   mPlayerArry[i]:setPosition(mStartPointArry[i]:getPosition());
	end
end

function startGame()

	 --mBoolReachPlayer = {};
	 mReachCount = 0;
	 mHadTime = mHadTime + mUpdateTime; --已经赛马多长时间了
	 
    for i=1,mPlayerSize do
	    local pos = mStartPointArry[i]:getPosition();
		local mTotalS =  pos.x + getCurDis(mHadTime,i);
		
		if mTotalS >= mDistance then --终点
            mPlayerArry[i]:setPosition(mTargetPointArry[i]:getPosition());
			mReachCount =  mReachCount + 1;
			--mBoolReachPlayer[i] = 1;
		else --玩家移动
		    mPlayerArry[i]:setPositionXY(mTotalS,pos.y);
			--mBoolReachPlayer[i] = 0;
		end
		
	end
	
	--for i=1,mPlayerSize do
	    --if mBoolReachPlayer[i] == 1 then
		   -- mReachCount =  mReachCount + 1;
		--end
	--end
	
	if mReachCount == 1 and isShowWin == false then --第一名到达播放动画
	   _G.print("--------win");
	   isShowWin = true;
	   runWinAction();
	   showWinEmoji();
	end
	
	if mReachCount >= 3 then --第三名到达终点 停止比赛
	   _G.print("---------Stop Stop-------");
	   _G.MyTimer():unregisterAgent("startGameKey",this:getName());
	   --打开结算页面
	   if mIsOpen == true then --在赛马界面才show 退去界面就bushow了
	      --_G.UIManager():FireEvent(_G.UE_SHOW, "racehorse_jiesuan");
          local msg = "kursaal:race:openPresentation";
          _G.sendC2SCmd(msg);
		  isShowWin = false;
		  --hideWinLayoutPos();
	   end
	end
end

--求加速度 末速度
 function checkAddSpeed(_t4,_isAdd,_addTime) --1,最快的到达3/4时间 2.当前是否加速时间 1.是 0.否 3.已加速时间
      
	      --根据第三个玩家剩余时间来设置新的速度
		  local nFirstIndex = 0;
		  local nSecondIndex = 0;
		  local nThirdIndex = 0;
		  local nFourthIndex = 0;
		  for i =1, mPlayerSize do
		      if mRankArry[i] == 1 then
			     nFirstIndex = i;
			  elseif mRankArry[i] == 2 then
			     nSecondIndex = i;
			  elseif mRankArry[i] == 3 then
			     nThirdIndex = i;
			  elseif mRankArry[i] == 4 then
			     nFourthIndex = i;
			  end
		  end
		  curFirstIndex = nFirstIndex;
		  --规定冲刺时间 >=8s
	      local leftTime =  mTotalTime - _t4; 
		  --if leftTime <= 8 then
		     --leftTime = 8;
		  --end
		  
		  --第一名
		  local leftDistance1 = mTargetPointArry[nFirstIndex]:getPosition().x -  mStartPointArry[nFirstIndex]:getPosition().x - mStartSpeed[nFirstIndex] * _t4;
		  local firstTime = leftTime - 3;
		  local mSpeed1 = getleftSpeed(leftDistance1, mRacingDataArr[nFirstIndex]["speed"],mAccelerationTime,firstTime);
		  local mAcceleration1 = (mSpeed1 -  mRacingDataArr[nFirstIndex]["speed"])/ mAccelerationTime;  --加速度
		  --_G.print("+++++++++++++mAcceleration1="..mAcceleration1);
		  
		  --第二名
		  local leftDistance2 = mTargetPointArry[nSecondIndex]:getPosition().x -  mStartPointArry[nSecondIndex]:getPosition().x- mStartSpeed[nSecondIndex]* _t4;
		  local firstTime = leftTime - 1;
		  local mSpeed2 = getleftSpeed(leftDistance2,mRacingDataArr[nSecondIndex]["speed"],mAccelerationTime,firstTime);
		  local mAcceleration2 = (mSpeed2 - mRacingDataArr[nSecondIndex]["speed"])/ mAccelerationTime;  --加速度
		  
		  -- _G.print("+++++++++++++mAcceleration2="..mAcceleration2);
		  --第三名
		  local leftDistance3 = mTargetPointArry[nThirdIndex]:getPosition().x -  mStartPointArry[nThirdIndex]:getPosition().x- mStartSpeed[nThirdIndex]* _t4;
		  local firstTime = leftTime;
		  local mSpeed3 = getleftSpeed(leftDistance3,mRacingDataArr[nThirdIndex]["speed"],mAccelerationTime,firstTime);
		  local mAcceleration3 = (mSpeed3 - mRacingDataArr[nThirdIndex]["speed"])/ mAccelerationTime;  --加速度
          --_G.print("+++++++++++++leftDistance3="..leftDistance3);
		  
		  --第四名
		  local leftDistance4 = mTargetPointArry[nFourthIndex]:getPosition().x -  mStartPointArry[nFourthIndex]:getPosition().x- mStartSpeed[nFourthIndex]* _t4;
		  local firstTime = leftTime + 2;
		  local mSpeed4 = getleftSpeed(leftDistance4,mRacingDataArr[nFourthIndex]["speed"],mAccelerationTime,firstTime); --末速度
		  local mAcceleration4 = (mSpeed4 - mRacingDataArr[nFourthIndex]["speed"])/ mAccelerationTime;  --加速度
          --_G.print("+++++++++++++mAcceleration4="..mAcceleration4);
		  
		  mTempleSpeedArr ={};
          mTempleAccelerationArr ={};
         for i =1, mPlayerSize do
		      if mRankArry[i] == 1 then
				 mTempleSpeedArr[i] = mSpeed1;
				 mTempleAccelerationArr[i] = mAcceleration1;
			  elseif mRankArry[i] == 2 then
				 mTempleSpeedArr[i] = mSpeed2;
				 mTempleAccelerationArr[i] = mAcceleration2;
			  elseif mRankArry[i] == 3 then
				 mTempleSpeedArr[i] = mSpeed3;
				 mTempleAccelerationArr[i] = mAcceleration3;
			  elseif mRankArry[i] == 4 then
				mTempleSpeedArr[i] = mSpeed4;
				mTempleAccelerationArr[i] = mAcceleration4;
			  end
		  end

 end

--开始加速
function mStartAddSpeed()

		 mHasAccelerationTime = _G.tonumber(mAccelerationTime) -  _G.tonumber(_addTime); --剩余加速时间
	    _G.MyTimer():unregisterAgent("mAddSpeedKey",this:getName());
	    _G.MyTimer():registerAgent("mAddSpeedKey", "mAddSpeed", this:getName(),mAddSpaceTime, -1, true);  --注册个定时器，大概 1秒检测是否release mAddSpaceTime=0
	    _G.MyTimer():registerAgent("mAddSpeedKey", "mAddSpeed", this:getName(),mAddSpaceTime, -1, true);  --注册个定时器，大概 1秒检测是否release mAddSpaceTime=0
end
 
function  mAddSpeed() --增速

     mAddSpaceTimeCount = mAddSpaceTimeCount + mAddSpaceTime;
	 
	 if mAddSpaceTimeCount >= mHasAccelerationTime then
	    _G.print("+++++++++++STOP");
		_G.print("+++++++++++STOP++"..mHasAccelerationTime);
	    _G.MyTimer():unregisterAgent("mAddSpeedKey",this:getName()); --停止加速了
		for i=1,mPlayerSize do
		    mAcceleration[i] = 0;
		end
		return;
	 end
     for i=1, mPlayerSize do
	   -- _G.print("mStartSpeed[i]="..mStartSpeed[i]);
		--_G.print("mAcceleration[i]="..mAcceleration[i]);
	    mStartSpeed[i] = mStartSpeed[i] + mAcceleration[i] * mAddSpaceTime;
	 end
end

--返回剩余路程的速度 
function getleftSpeed(_leftDistance,_v10,_t10,_t11) --剩下3/4路程速度(先加上1s后匀速) 1.剩余路程 2.剩余路程时间 3.初始速度 4.初始加速时间 5.剩余路程所需总时间 
   local nSpeed;
   nSpeed = (2.0 * _leftDistance - _v10 * _t10)/(2.0 *_t11 - _t10);
   return nSpeed;
end

function calculateOriginalPos() --开始比赛的时候计算赛马的位置
     --最快赛马跑到 3/4处用时
	 --找出初始速度最快的
	local t1 = _G.tonumber(mRacingCountDownSecond) ; --比赛剩余时间
    local t2 = _G.tonumber(mRacingTotalSecond); --比赛总时长
	local t3 = _G.tonumber(mRacingTotalSecond) - _G.tonumber(mRacingCountDownSecond); --比赛已经过了多长时间

    local t4 = getTabTime();-- 得到3/4时候的时间
	local t5 = t3- t4;
	local templeDis =0;
	mHadTime = t3;
    --mIsAddSpeed = 3;
    --_G.print("--------t3="..t3);
	--_G.print("--------t4="..t4);
	local mLeftTime = _G.tonumber(mRacingTotalSecond) - _G.tonumber(mRacingCountDownSecond); --已经过了多长时间
	for  i=1,4 do
	    templeDis = getCurDis(mLeftTime,i);
		_G.print("++++++++++++templeDis="..templeDis);
		_G.print("++++++++++++x="..mStartPointArry[i]:getPosition().x);
		
		mPlayerArry[i]:setPositionXY(mStartPointArry[i]:getPosition().x + templeDis,mStartPointArry[i]:getPosition().y);
	end
	
end

function getTabTime() --得到3/4时候的时间
    local templeSpeed = mRacingDataArr[1]["speed"];	 
	     for i=2,4 do
	     if templeSpeed < mRacingDataArr[i]["speed"] then
		   templeSpeed = mRacingDataArr[i]["speed"];
		 end
	 end
	local templeL = mTargetPointArry[1]:getPosition().x - mStartPointArry[1]:getPosition().x ;
	--_G.print("---templeL="..templeL);
	templeL= _G.tonumber(templeL* 3/4.0);
	local t4 = _G.tonumber(templeL/templeSpeed);
	return t4;
end

--计算当前位移
function getCurDis(_time,_index) --1.--比赛已经过了多长时间 2._index 跑道下标
    local t3 =  _time; --比赛已经过了多长时间   _G.tonumber(mRacingTotalSecond) - _G.tonumber(mRacingCountDownSecond)
    local t4 = getTabTime();-- 得到3/4时候的时间
    local t5 =_G.math.abs(t3- t4);
	local templeDis =0;
	mHadTime = t3;

	if t3 <= t4 then
	       templeDis = mRacingDataArr[_index]["speed"] * t3;
	elseif t3 -t4 <=1  then
		  checkAddSpeed(_G.tonumber(t4),1,t5) --1,最快的到达3/4时间 2.当前是否加速时间 1.是 0.否 3.已加速时间
		  local a1 = mTempleAccelerationArr[_index]; 
		  templeDis = mRacingDataArr[_index]["speed"] * t4 + mRacingDataArr[_index]["speed"] * t5 + 1/2.0 * a1 * t5 * t5;
    elseif t3 -t4 > 1 then
		  checkAddSpeed(_G.tonumber(t4),0,0) --1,最快的到达3/4时间 2.当前是否加速时间 1.是 0.否 3.已加速时间
		  local v1 = mTempleSpeedArr[_index];
		  local a1 = mTempleAccelerationArr[_index];
		  templeDis = mRacingDataArr[_index]["speed"] * t4 + mRacingDataArr[_index]["speed"] + 1/2.0 * a1 + v1 * (t5 -1);
	end
	
    return templeDis;
end

function showHadCompeteTime() --展示比赛已经开赛多久了
	mNextCompetitionLy:setVisible(false);
    mIngCompetitionLy:setVisible(true);
end

function showNextCompeteTime() --展示下一次比赛倒计时
    mNextCompetitionLy:setVisible(true);
	mIngCompetitionLy:setVisible(false);
end

function setRmbAndMoney()
     local zuanshi = _G.tonumber(_G.UserManager():getRmb());
	 local money = _G.UserManager():getMoney();
	 txtgold:setString(zuanshi);
	 txtlefttimes_num:setString(money);
end

function hidePlayerAndSetPos()
     mBtn_skip:setVisible(false);
	 ShadeLayout:setVisible(false);
     for i =1,4 do
	     mPlayerArry[i]:setVisible(false);
		 mPlayerArry[i]:setPosition(mStartPointArry[i]:getPosition());
		 mPlayerArry[i]:setVisible(true);
	 end
end

local startLeftTime = 0;
function createCountDownMy(_leftTime)
     startLeftTime = _leftTime
    _G.MyTimer():unregisterAgent("CountDownMyKey",this:getName());
	_G.MyTimer():registerAgent("CountDownMyKey", "formatSeconds", this:getName(),1, -1, true);  --注册个定时器，大概 1秒检测是否release，否则判定为一直touch  
end

function formatSeconds()  --秒 切换为 时分秒
		 if startLeftTime == 0 then	
            _G.print("------- startLeftTime= END");		 
		 	--_G.MyTimer():unregisterAgent("CountDownMyKey",this:getName());
			--倒计时完
	   	    local msg = "kursaal:race:openRaceMainUi";
		    _G.sendC2SCmd(msg);
			return;
		 elseif startLeftTime < 0 then
		     mNextCDTimeText:setString("00:00:00");
			 return;
		 end

        startLeftTime = startLeftTime - 1;
        local  value  = startLeftTime ;
        local secondTime = value;  --// 秒
        local minuteTime = 0; --// 分
        local hourTime = 0;  --// 小时
        if secondTime > 60  or secondTime == 60 then  --//如果秒数大于60，将秒数转换成整数
            --//获取分钟，除以60取整数，得到整数分钟
            minuteTime = _G.math.floor(secondTime / 60);
           -- //获取秒数，秒数取佘，得到整数秒数
            secondTime = _G.math.floor(secondTime % 60);
            --//如果分钟大于60，将分钟转换成小时
            if minuteTime >  60 or minuteTime == 60 then
                --//获取小时，获取分钟除以60，得到整数小时
                hourTime = _G.math.floor(minuteTime / 60);
                --//获取小时后取佘的分，获取分钟除以60取佘的分
                minuteTime = _G.math.floor(minuteTime % 60);
            end
        end
        local result = _G.math.floor(secondTime);  --"秒"
		 if result < 10 then
		    if result<=0 then
			   result = 0;			   
			end
			result = "0"..result;
		 end
        
		 
		if minuteTime < 10 then
			   minuteTime = "0"..minuteTime;  
		end
		
		if hourTime <= 0 then
		   hourTime = "0"..hourTime;
		end
         result =hourTime..":".. minuteTime ..":" ..result; 
		--_G.print("result="..result);
        --return result;
		mNextCDTimeText:setString(result);
end

function runWinAction()
    local trace = curFirstIndex;
    hideWinLayoutPos();
    Winly[trace]:setVisible(true);
    if WinlyAction[trace]:isPlaying() == false then
        WinlyAction[trace]:play("WinAction_1",false)
    else
        WinlyAction[trace]:resume()
    end
end

function hideWinLayoutPos()
    for i=1,4 do
	  Winly[i]:setVisible(false);
	  Winly[i]:setPositionXY(1446.00,Winly[i]:getPosition().y);
	  WinlyAction[i]:pause();
	end
end


function showEmoji()
   startShowEmojiTime1();
   startShowEmojiTime2();
   startShowEmojiTime3();
   startShowEmojiTime4();
end
------------- 第一跑道随机表情 --------------

function startShowEmojiTime1() --1.随机间隔 --2.展示表情  --3.隐藏 
    local ret = _G.SuperTools():getRandom(8) ;  --0-10
	--_G.print("---------ret="..ret);
	local _key = "startShowEmojiTimeKey1";
	local _callBackFun = "ShowNormalEmoji1";
    _G.MyTimer():unregisterAgent(_key,this:getName());
	_G.MyTimer():registerAgent(_key, _callBackFun, this:getName(), ret, 1, false); 
end

function ShowNormalEmoji1() --展示
	  local ret = _G.SuperTools():getRandom(8) + 1 ;  --1-8 随机表情
	  mEmojiBg[1]:setVisible(true);
      mEmojiIcon[1]:loadTexture(mEmojiIconNormal[ret]);
	  _G.MyTimer():unregisterAgent("hideKey1",this:getName());
	  _G.MyTimer():registerAgent("hideKey1", "hideKey1", this:getName(), 3.5, 1, false);
end

function hideKey1()
    _G.MyTimer():unregisterAgent("hideKey1",this:getName());
	mEmojiBg[1]:setVisible(false);
	startShowEmojiTime1();
end

------------- 第二跑道随机表情 --------------
function startShowEmojiTime2() --1.随机间隔 --2.展示表情  --3.隐藏 
    local ret = _G.SuperTools():getRandom(8) ;  --0-10
	--_G.print("---------ret="..ret);
	local _key = "startShowEmojiTimeKey2";
	local _callBackFun = "ShowNormalEmoji2";
    _G.MyTimer():unregisterAgent(_key,this:getName());
	_G.MyTimer():registerAgent(_key, _callBackFun, this:getName(), ret, 1, false); 
end

function ShowNormalEmoji2() --展示
	  local ret = _G.SuperTools():getRandom(8) + 1 ;  --1-8 随机表情
	  mEmojiBg[2]:setVisible(true);
      mEmojiIcon[2]:loadTexture(mEmojiIconNormal[ret]);
	  _G.MyTimer():unregisterAgent("hideKey2",this:getName());
	  _G.MyTimer():registerAgent("hideKey2", "hideKey2", this:getName(), 3.5, 1, false);
end

function hideKey2()
    _G.MyTimer():unregisterAgent("hideKey2",this:getName());
	mEmojiBg[2]:setVisible(false);
	startShowEmojiTime2();
end

------------- 第三跑道随机表情 --------------
function startShowEmojiTime3() --1.随机间隔 --2.展示表情  --3.隐藏 
    local ret = _G.SuperTools():getRandom(8) ;  --0-10
	--_G.print("---------ret="..ret);
	local _key = "startShowEmojiTimeKey3";
	local _callBackFun = "ShowNormalEmoji3";
    _G.MyTimer():unregisterAgent(_key,this:getName());
	_G.MyTimer():registerAgent(_key, _callBackFun, this:getName(), ret, 1, false); 
end

function ShowNormalEmoji3() --展示
	  local ret = _G.SuperTools():getRandom(8) + 1 ;  --1-8 随机表情
	  mEmojiBg[3]:setVisible(true);
      mEmojiIcon[3]:loadTexture(mEmojiIconNormal[ret]);
	  _G.MyTimer():unregisterAgent("hideKey3",this:getName());
	 _G.MyTimer():registerAgent("hideKey3", "hideKey3", this:getName(), 3.5, 1, false);
end

function hideKey3()
    _G.MyTimer():unregisterAgent("hideKey3",this:getName());
	mEmojiBg[3]:setVisible(false);
	startShowEmojiTime3();
end

------------- 第四跑道随机表情 --------------
function startShowEmojiTime4() --1.随机间隔 --2.展示表情  --3.隐藏 
    local ret = _G.SuperTools():getRandom(8) ;  --0-10
	--_G.print("---------ret="..ret);
	local _key = "startShowEmojiTimeKey4";
	local _callBackFun = "ShowNormalEmoji4";
    _G.MyTimer():unregisterAgent(_key,this:getName());
	_G.MyTimer():registerAgent(_key, _callBackFun, this:getName(), ret, 1, false); 
end

function ShowNormalEmoji4() --展示
	  local ret = _G.SuperTools():getRandom(8) + 1 ;  --1-8 随机表情
	  mEmojiBg[4]:setVisible(true);
      mEmojiIcon[4]:loadTexture(mEmojiIconNormal[ret]);
	  _G.MyTimer():unregisterAgent("hideKey4",this:getName());
	  _G.MyTimer():registerAgent("hideKey4", "hideKey4", this:getName(), 3.5, 1, false);
end

function hideKey4()
    _G.MyTimer():unregisterAgent("hideKey4",this:getName());
	mEmojiBg[4]:setVisible(false);
	startShowEmojiTime4();
end


function stopShowRegisterAgent()
   for i=1,4 do
	  local _key = "startShowEmojiTimeKey"..i;
	  local _key2 = "hideKey"..i;
      _G.MyTimer():unregisterAgent(_key,this:getName());
      _G.MyTimer():unregisterAgent(_key2,this:getName());
   end
end

function showWinEmoji()
    stopShowRegisterAgent();
    for i =1,4 do
	  mEmojiBg[i]:setVisible(true);
	  if i== curFirstIndex then
	     local ret = _G.SuperTools():getRandom(8) + 1 ;  --1-8 随机表情
         mEmojiIcon[i]:loadTexture(mEmojiIconWin[ret]);
	  else --失败表情
	     local ret = _G.SuperTools():getRandom(8) + 1 ;  --1-8 随机表情
	     mEmojiIcon[i]:loadTexture(mEmojiIconFailed[ret]);
	  end
	end
end

