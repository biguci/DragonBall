local rootNode;
local mXiaZuDesText;
local mXiaZuCoinText;
local mXiaZuGaiLiText;
local mXiaZuResultText;
local mRankName_1;
local mRankName_2;
local mRankName_3;
local mRankName_4;
local mPlayBack_txt;
local mSureBtn_txt;
local mXiaZuResult;
local tips ={};
local mRankArry ={};
local mLoadArry = {};
local mmXiaZuCoin;
local mNoBetLy;
local mBetLy;
local mBetoddsText;
local mBetResultText;
local mRankPlayerArr = {}; --
local mAwardBtn_txt;
local mSureBtn;
local mAwardBtn;
local mResultArr = {};
local failGameText;
function init()
	rootNode = this:getLayout();
	tips ={};
	mResultArr = {};
	tips[1] = _G.TextManager():getText("run_jiesuan_tips1")  --"本次下注的精灵为";  --TODO 加 #{}
	tips[2] = _G.TextManager():getText("run_jiesuan_tips2") --"金额:";
	tips[3] = _G.TextManager():getText("run_jiesuan_tips3") --"赔率:";
	tips[4] = _G.TextManager():getText("run_jiesuan_tips4") --"下注结果:";  --TODO 加 #{}
	mResultArr[1] = _G.TextManager():getText("run_jiesuan_tips5") --"失败";
	mResultArr[2] = _G.TextManager():getText("run_jiesuan_tips6") --"成功";
	tips[7] = _G.TextManager():getText("run_jiesuan_tips7") --"第一名";
	tips[8] = _G.TextManager():getText("run_jiesuan_tips8") --"第二名";
	tips[9] = _G.TextManager():getText("run_jiesuan_tips9") --"第三名";
	tips[10] = _G.TextManager():getText("run_jiesuan_tips10") --"第四名";
	tips[11] = _G.TextManager():getText("run_jiesuan_tips11") --"查看回放";
	tips[12] = _G.TextManager():getText("run_jiesuan_tips12") --"确定";
	tips[13] = _G.TextManager():getText("run_jiesuan_tips13") --"领取";
	tips[14] = _G.TextManager():getText("run_jiesuan_tips14") --"很遗憾，本次竞猜失败，下次继续努力哦";
    tips[15] = _G.TextManager():getText("run_weixiazhu")  --未下注
	mXiaZuCoinText = _G.CTypeCast:findText(rootNode, "mXiaZuCoinText");
	    mXiaZuCoinText:setString(tips[2]);
	mXiaZuGaiLiText = _G.CTypeCast:findText(rootNode, "mXiaZuGaiLiText");
	    mXiaZuGaiLiText:setString(tips[3]);
	--mRankName_1 = _G.CTypeCast:findText(rootNode, "mRankName_1");
	   -- mRankName_1:setString(tips[7]);
	--mRankName_2 = _G.CTypeCast:findText(rootNode, "mRankName_2");
		--mRankName_2:setString(tips[8]);
	--mRankName_3 = _G.CTypeCast:findText(rootNode, "mRankName_3");
		--mRankName_3:setString(tips[9]);
	--mRankName_4 = _G.CTypeCast:findText(rootNode, "mRankName_4");
		--mRankName_4:setString(tips[10]);
	mPlayBack_txt = _G.CTypeCast:findText(rootNode, "mPlayBack_txt");
	    mPlayBack_txt:setString(tips[11]);
	mSureBtn_txt = _G.CTypeCast:findText(rootNode, "mSureBtn_txt");
	    mSureBtn_txt:setString(tips[12]);
	--mXiaZuResult=  _G.CTypeCast:findText(rootNode, "mXiaZuResult");
	   --mXiaZuResult:setString(tips[5]);

	mNoBetLy =  _G.CTypeCast:findLayout(rootNode, "mNoBetLy");
	mBetLy =  _G.CTypeCast:findLayout(rootNode, "mBetLy");
	mmXiaZuCoin = _G.CTypeCast:findText(rootNode, "mXiaZuCoin");  --金额
    mBetoddsText = _G.CTypeCast:findText(rootNode, "mBetoddsText");  --赔率
	mXiaZuDesText = _G.CTypeCast:findText(rootNode, "mXiaZuDesText"); --下注英雄
	mBetResultText = _G.CTypeCast:findText(rootNode, "mXiaZuResultText"); --下注结果
	mAwardBtn_txt = _G.CTypeCast:findText(rootNode, "mAwardBtn_txt"); --领取
	mAwardBtn_txt:setString(tips[13]);
	mSureBtn =  _G.CTypeCast:findButton(rootNode, "mSureBtn"); --确认
    mAwardBtn = _G.CTypeCast:findButton(rootNode, "mAwardBtn"); --领取

	failGameText  = _G.CTypeCast:findText(rootNode, "failGameText"); --领取
	failGameText:setString(tips[15]);
	local title = _G.CTypeCast:findText(rootNode, "title");
	title:setString(_G.TextManager():getText("racehorse_jiesuan"));

	mRankPlayerArr = {};
	for i = 1, 4 do
	  mRankPlayerArr[i] = {};
	  mRankPlayerArr[i]["ly"]  = _G.CTypeCast:findLayout(rootNode, "mRankPlayer_"..i);
	  mRankPlayerArr[i]["img"] = _G.CTypeCast:findImageView(rootNode, "mRankPlayer_img_"..i);
	  mRankPlayerArr[i]["tex"] = _G.CTypeCast:findText(rootNode, "mRankName_"..i); 
	end
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)

	if _ue == _G.UE_SHOW then	
		this:show();
	elseif _ue == _G.UE_HIDE then
		this:close();
	end
end



function onLoadJson(_result, _jsonString)
	

	local content = _G.cjson.decode(_jsonString);
	if content == nil then
		return;
	end
    _G.print("---racehorse_jiesuan:  ".._jsonString);
	local content = _G.cjson.decode(_jsonString);
	local _type = content["type"];
	mRankArry = {};
	mLoadArry = {};
	if _type == 0 then --下发没下注的玩家 
	   mRankArry[1] = content["fisrtHero"]; --第一名图片id
	   mRankArry[2] = content["secondHero"];
	   mRankArry[3] = content["thirdHero"];
	   mRankArry[4] = content["forthHero"]; 
	elseif _type == 1 then --下发下注的玩家
       mLoadArry[1] = content["betHeroId"]; --下注英雄
	   mLoadArry[2] = content["betRmb"]; --金额
	   mLoadArry[3] = content["odds"]; --赔率
	   mLoadArry[4] = content["betResult"]; --赔率

	   mRankArry[1] = content["fisrtHero"]; --第一名
	   mRankArry[2] = content["secondHero"];
	   mRankArry[3] = content["thirdHero"];
	   mRankArry[4] = content["forthHero"]; 
	   
	end
	initGame(_type);
	this:show();
	_G.UIManager():FireEvent1s(_G.UE_UPDATE,"resetPosKey","racehorse_main")
end


function initGame(_type)
    if _type == 0 then --没下注
	  mNoBetLy:setVisible(true);
	  mBetLy:setVisible(false);
	  showSureBtn();
	elseif _type == 1 then --下注
	 mNoBetLy:setVisible(false);
	 mBetLy:setVisible(true);
	 if  mLoadArry[4] == 1 then --1:下注失败 2:下注成功
	      showSureBtn();
	 else
	      showAwardBtn();
	end
	    
	 mmXiaZuCoin:setString(mLoadArry[2]); --金额
	 mBetoddsText:setString(mLoadArry[3]); --赔率

	 local mXiaZuDesText = _G.RichText:create(mXiaZuDesText);
	 local xColor = "#D66304";
	 local  heroProp = _G.HeroTable():getItemById(mLoadArry[1]);
	 mXiaZuDesText:setString(tips[1].." "..xColor..heroProp.name); --下注英雄
	 
	 local mBetResultText = _G.RichText:create(mBetResultText);
	 local rColor = "#FFF100";
	 mBetResultText:setString(tips[4]..rColor..mResultArr[mLoadArry[4]]); --下注结果
	end
	
	for i =1,4 do
		_G.SuperTools():removeAllSpine(mRankPlayerArr[i]["img"]);
        local heroData = _G.HeroTable():getItemById(mRankArry[i]); 
	    local animationId = heroData.animationId;            -- 英雄spine id
	    _G.SuperTools():displaySpine(mRankPlayerArr[i]["img"], ""..animationId, "idle", 0.8,_G.SPINE_SHOW_RaceJiesuan,true);
    end
end

function onClick(_sender)
	local name = _sender:getName();
    if name == "mPlayBackBtn" then --查看回放
		 local msg = "kursaal:race:playBack";
		 _G.sendC2SCmd(msg);
		 this:close();
    elseif name == "mSureBtn" then --确定
	    local msg = "kursaal:race:takeAward";
		_G.sendC2SCmd(msg)
        --_G.UIManager():FireEvent3s(_G.UE_SHOW, tips[14], "", "", "tanchukuang");
		this:close();
	elseif name == "mAwardBtn" then --领取
	    local msg = "kursaal:race:takeAward";
		_G.sendC2SCmd(msg);
		this:close();
	end
	
end

function showSureBtn()
  	mSureBtn:setVisible(true);
    mAwardBtn:setVisible(false);
end

function showAwardBtn()
  	mSureBtn:setVisible(false);
    mAwardBtn:setVisible(true);
end





