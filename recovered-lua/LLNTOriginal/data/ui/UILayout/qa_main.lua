local rootNode
local tip_bg
local answerUseTime
local clickAnswerIdx = -1
local txt_downtime
local txt_answerAllTip 
local btn_box
local btn_startanswer
local Panel_btnchoose
local txt_downtip
local Panel_resultTip
local tip_result
local isChoooseAnswer
local answerState
local hasgetPic

local boxImgTB = {}
local btnChooseTB = {}
local btnResultImg = {}
local dataTB = {}

function init()
	rootNode = this:getLayout();
	
	boxImgTB = {"5040", "5041"}
	btnResultImg = {"20314", "20315"}

	for i=1,4 do
		btnChooseTB[i] = {}
		btnChooseTB[i].btn = _G.CTypeCast:findButton(rootNode, "btnchoose_"..i)
		btnChooseTB[i].btnTxt = _G.CTypeCast:findText(rootNode, "btnchoosetext_"..i)
		btnChooseTB[i].btnGou = _G.CTypeCast:findImageView(rootNode, "btnchoosegou_"..i)
		btnChooseTB[i].btnGou:setVisible(false)
	end
	tip_bg = _G.CTypeCast:findImageView(rootNode, "tip_bg")
	hasgetPic = _G.CTypeCast:findText(rootNode, "hasgetPic")
	hasgetPic:setString(_G.TextManager():getText("santianhaoli2"));

	Panel_resultTip = _G.CTypeCast:findLayout(rootNode, "Panel_resultTip")
	_G.SuperTools():setOpacity(Panel_resultTip, 255)
	
	Panel_btnchoose = _G.CTypeCast:findLayout(rootNode, "Panel_btnchoose")
	txt_downtime = _G.CTypeCast:findText(rootNode, "txt_downtime")
	txt_answerAllTip = _G.CTypeCast:findText(rootNode, "txt_answerAllTip")

	btn_startanswer = _G.CTypeCast:findButton(rootNode, "btn_startanswer")

	local txttitle = _G.CTypeCast:findText(rootNode, "txttitle")
	local txt_getexp = _G.CTypeCast:findText(rootNode, "txt_getexp")
	local txt_getmoney = _G.CTypeCast:findText(rootNode, "txt_getmoney")
	txt_downtip = _G.CTypeCast:findText(rootNode, "txt_downtip")
	local txt_start = _G.CTypeCast:findText(rootNode, "txt_start")
	local ranktxt = _G.CTypeCast:findText(rootNode, "ranktxt")
	local txt_awardTip = _G.CTypeCast:findText(rootNode, "txt_awardTip")
	tip_result = _G.CTypeCast:findText(rootNode, "tip_result")

	btn_box = _G.CTypeCast:findButton(rootNode, "btn_box")

	txttitle:setString(_G.TextManager():getText("qa_title"));
	txt_getexp:setString(_G.TextManager():getText("qa_getexp"));
	txt_getmoney:setString(_G.TextManager():getText("qa_getmoney"));
	txt_downtip:setString(_G.TextManager():getText("qa_downlbl"));
	txt_start:setString(_G.TextManager():getText("qa_btnstartanswer"));
	ranktxt:setString(_G.TextManager():getText("jbs13"));
	txt_awardTip:setString(_G.TextManager():getText("qa_awardTip"));
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)
	if _ue == _G.UE_SHOW then
		answerUseTime = 0
		answerState = -1
		_G.IS_QA_ING = true
		isChoooseAnswer = false
		_G.sendC2SCmd("answer:openUi");
		this:show();
	elseif _ue == _G.UE_HIDE then
		_G.MyTimer():unregisterAgent("answerUseTime_Key", this:getName());
		local srcUIName = this:getUserString("SrcUIName", true);
		_G.print("onLuaEvent  srcUIName:" .. srcUIName);
		if(srcUIName ~= nil) then
			_G.UIManager():FireEvent(_G.UE_SHOW, srcUIName); 
		end
		_G.sendC2SCmd("answer:returnMain");
		
		_G.IS_QA_ING = false;
		this:hide();
	end
end

function onLoadJson(_result, _jsonString)
	if _jsonString == nil then
		return;
	end
	_G.print("---qa main:  ".._jsonString);
	local content = _G.cjson.decode(_jsonString);
	dataTB = content
	initData(content)
end

function initData(data)
	isChoooseAnswer = false
	local question_desc = _G.CTypeCast:findText(rootNode, "question_desc")
	question_desc = _G.RichText:create(question_desc);
	local txt_rightper = _G.CTypeCast:findText(rootNode, "txt_rightper")
	txt_rightper = _G.RichText:create(txt_rightper,true);
	local expNum = _G.CTypeCast:findText(rootNode, "expNum")
	local moneyNum = _G.CTypeCast:findText(rootNode, "moneyNum")

	btn_startanswer:setVisible(data.state == 0)
	txt_downtip:setVisible(data.state ~= 0)

	if data.type == 0 then  --未开始/已全部答完
		answerState = data.state
		txt_answerAllTip:setVisible(answerState == 1)
		Panel_resultTip:setVisible(data.state == 0)
		tip_result:setString(_G.TextManager():getText("qa_startClickTip"))
		question_desc:setVisible(false)
		Panel_btnchoose:setVisible(false)
		expNum:setString(data.exp)
		moneyNum:setString(data.money)
		txt_rightper:setString(_G.TextManager():getText2("qa_rightper", data.turnNum.."#"..data.curNum))
		freshBoxBtnPic(data.awardState)
		if data.awardState == 1 then
			_G.SuperTools():playRotateAct(btn_box, 0.15, 6);
		end
		if data.state == 1 then  --已全部答完
			local hour, minute, second = _G.timeFormat(_G.math.floor(data.finishTime/1000))
			txt_downtime:setString(hour..":"..minute..":"..second)
			_G.MyTimer():unregisterAgent("answer", this:getName());
			_G.MyTimer():unregisterAgent("answerUseTime_Key", this:getName());
		end
	elseif data.type == 1 then  --答题中
		txt_answerAllTip:setVisible(false)
		Panel_resultTip:setVisible(false)
		Panel_btnchoose:setVisible(true)
		question_desc:setVisible(true)
		answerState = 2
		local questionStr = _G.TextManager():getText2("qa_questionNum",(data.curNum+1).."#"..data.num)
		question_desc:setString("#84f321"..questionStr .. "#FFFFFF"..data.title)
		expNum:setString(data.exp)
		moneyNum:setString(data.money)
		txt_rightper:setString(_G.TextManager():getText2("qa_rightper", data.turnNum.."#"..data.curNum))
		btnChooseTB[1].btnTxt:setString(data.option1)
		btnChooseTB[2].btnTxt:setString(data.option2)
		btnChooseTB[3].btnTxt:setString(data.option3)
		btnChooseTB[4].btnTxt:setString(data.option4)
		for i = 1, 4 do btnChooseTB[i].btnGou:setVisible(false) end

		-- 0：不能领取   1：待领取状态  2：已领取状态
		freshBoxBtnPic(data.awardState)
		if data.awardState == 1 then
			_G.SuperTools():playRotateAct(btn_box, 0.15, 6);
		end
	elseif data.type == 2 then  
		if data.awardState == 2 then
			if answerState == 1 then
				txt_answerAllTip:setVisible(true)
			end
			freshBoxBtnPic(data.awardState)
		end
	end

end

function onClick(_sender)
	local name = _sender:getName();

	if _G.SuperTools():hasTag(name, "btnchoose") == true then 
		if isChoooseAnswer then return end
		isChoooseAnswer = true
		local index = _G.SuperTools():getNumByWidgetName(name, "_")
		clickAnswerIdx = index
		btnChooseTB[index].btnGou:setVisible(true)
		if index == dataTB.trueIndex then
			tip_result:setString(_G.TextManager():getText("qa_answerright"))
			btnChooseTB[index].btnGou:loadTexture(btnResultImg[1])
		else
			tip_result:setString(_G.TextManager():getText("qa_answererror"))
			btnChooseTB[index].btnGou:loadTexture(btnResultImg[2])
		end

		Panel_resultTip:setVisible(true)
		setAllChooseBtnEnable(false)
		_G.SuperTools():playFadeAct(Panel_resultTip, 0.2, 2);
		
		_G.MyTimer():unregisterAgent("answer", this:getName());
		_G.MyTimer():registerAgent("answer", "nextQuestion", this:getName(), 2, 1, false);
		return;
	end
	
	if name == "btn_close" then
		if answerState == 2 then  --正在答题
			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("qa_closetip"), "", "close_qa", "tanchukuang");
		else
			_G.MyTimer():unregisterAgent("answerUseTime_Key", this:getName());
			local srcUIName = this:getUserString("SrcUIName", true);
			_G.print("srcUIName:" .. srcUIName);
			if(srcUIName ~= nil) then
				_G.UIManager():FireEvent(_G.UE_SHOW, srcUIName); 
			end
			_G.IS_QA_ING = false;
			_G.sendC2SCmd("answer:returnMain");
			this:hide()
		end
	elseif name == "btn_book" then
		_G.UIManager():FireEvent1s(_G.UE_SHOW, "qa", "tanchu_zuiqiangwangzhe_guizeshuoming");
	elseif name == "btn_rank" then
		_G.UIManager():FireEvent(_G.UE_SHOW, "qa_rank");
	elseif name == "btn_startanswer" then
		_G.sendC2SCmd("answer:startAnswer");
		_G.MyTimer():unregisterAgent("answerUseTime_Key", this:getName());
		_G.MyTimer():registerAgent("answerUseTime_Key", "answerDownTime", this:getName(), 1, -1, true);
	elseif name == "btn_box" then
		_G.sendC2SCmd("answer:darwAward");	--领取
	end
end

function nextQuestion()
	Panel_resultTip:setVisible(false)
	setAllChooseBtnEnable(true)
	_G.sendC2SCmd("answer:option:"..clickAnswerIdx);
end

function answerDownTime()
    local hour, minute, second = _G.timeFormat(answerUseTime)
	txt_downtime:setString(hour..":"..minute..":"..second)
	answerUseTime = answerUseTime + 1
end

function freshBoxBtnPic(state)
	if state == 0 or state == 1 then
		hasgetPic:setVisible(false)
		btn_box:loadTextureNormal(boxImgTB[1])
		btn_box:loadTexturePressed(boxImgTB[1])
		btn_box:loadTextureDisabled(boxImgTB[1])
		btn_box:setEnabled(true)
	else
		hasgetPic:setVisible(true)
		btn_box:loadTextureNormal(boxImgTB[2])
		btn_box:loadTexturePressed(boxImgTB[2])
		btn_box:loadTextureDisabled(boxImgTB[2])
		btn_box:setEnabled(false)
	end
	btn_box:stopAllActions()
end

function setAllChooseBtnEnable(enable)
	for k,v in _G.pairs(btnChooseTB) do
		v.btn:setEnabled(enable)
	end
end
