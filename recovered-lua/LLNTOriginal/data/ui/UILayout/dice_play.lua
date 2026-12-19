--[[
	骰子玩法界面
	1.大小:1大2小 
	2.单双：1单2双
	3围骰 4.全围

--]]
local txt_gemNum
local chooseGemNum = 0
local xiazhutip
local xiazhuNum
local gemNum
local moneyNum
local weishaiList 
local txt_yaoshai
local bigsmall_txt
local SingleDouble_txt
local weishai_txt 
local Panel_xiazhu
local btn_BigSmall
local btn_SingleDouble
local btn_weishai
local gemPic
local reduce_btn3
local reduce_btn2
local reduce_btn
local add_btn
local add_btn2
local add_btn3
local zuanshiBtn
local moneyBtn
local gray_layout
local lefttimeTip
local xiazhu_moneyTip
local xiazhuName
local peilvNum
local shaiziPic2

local ok_Icon
local diceItem1
local diceItem2
local record_list

local choosePlayNum = 0 --选中的值
local choosePlayType = 0  --1.大小 2.单双。3围骰 4.全围
local maxXiaZhu = 1000  --最大下注
local limitCount = 0

local dataTB = {}
local resultTB = {}
local btnTextTB = {}
local shaiziWidget = {}
local shaiPicTB = {}
local btnStatePic = {}

local shaizipicNum = 0  --骰子变化
local timeAddNum = 0 --停止时长
local isYaoShaiIng = false --是否正在摇骰中

local recordItem = nil

function init()
	local rootNode = this:getLayout();
	
	btnTextTB[1] = {_G.TextManager():getText("dice_big"), _G.TextManager():getText("dice_small")}
	btnTextTB[2] = {_G.TextManager():getText("dice_single"), _G.TextManager():getText("dice_double")}
	btnTextTB[3] = {_G.TextManager():getText("dice_wei"), _G.TextManager():getText("dice_quanwei")}

	btnStatePic = {"20477", "20464"} --正常，选中

	--摇骰动画
	shaiPicTB[1] = {"20467", "20469", "20470", "20466", "20465", "20468"}
	shaiPicTB[2] = {"20469", "20465", "20469", "20465", "20466", "20469"}
	shaiPicTB[3] = {"20469", "20467", "20465", "20470", "20468", "20470"}

	for i=1,3 do
		shaiziWidget[i] = _G.CTypeCast:findImageView(rootNode, "shaipic_"..i);
	end

	local layer = _G.UIManager():getUIViewByName("Item_dice_record"):getLayout():findChildByName("itemLayout");
	recordItem = _G.CTypeCast:cast_Layout(layer);

	record_list = _G.CTypeCast:findListView(rootNode, "record_list");
	gemPic = _G.CTypeCast:findImageView(rootNode, "gemPic");

	moneyBtn = _G.CTypeCast:findButton(rootNode, "moneyBtn");
	zuanshiBtn = _G.CTypeCast:findButton(rootNode, "zuanshiBtn");
	
	btn_BigSmall = _G.CTypeCast:findButton(rootNode, "btn_BigSmall");
	btn_SingleDouble = _G.CTypeCast:findButton(rootNode, "btn_SingleDouble");
	btn_weishai = _G.CTypeCast:findButton(rootNode, "btn_weishai");

	lefttimeTip = _G.CTypeCast:findText(rootNode, "lefttimeTip");
	gemNum = _G.CTypeCast:findText(rootNode, "gemNum");
	moneyNum = _G.CTypeCast:findText(rootNode, "moneyNum");
	Panel_xiazhu = _G.CTypeCast:findLayout(rootNode, "Panel_xiazhu");
	shaiziPic2 = _G.CTypeCast:findImageView(rootNode, "shaiziPic2");

	xiazhutip = _G.CTypeCast:findText(rootNode, "xiazhutip");
	xiazhuNum = _G.CTypeCast:findText(rootNode, "xiazhuNum");
	peilvNum = _G.CTypeCast:findText(rootNode, "peilvNum");

	xiazhuName = _G.CTypeCast:findText(rootNode, "xiazhuName");
	xiazhutip:setString(_G.TextManager():getText("dice_xiazhuType"))
	
	SingleDouble_txt = _G.CTypeCast:findText(rootNode, "SingleDouble_txt");
	weishai_txt = _G.CTypeCast:findText(rootNode, "weishai_txt");
	bigsmall_txt = _G.CTypeCast:findText(rootNode, "bigsmall_txt");
	local title = _G.CTypeCast:findText(rootNode, "title");
	local recordTip = _G.CTypeCast:findText(rootNode, "recordTip");
	local xiazhu_moneyTip = _G.CTypeCast:findText(rootNode, "xiazhu_moneyTip");
	local peilvTip = _G.CTypeCast:findText(rootNode, "peilvTip");

	title:setString(_G.TextManager():getText("dice_title"))
	recordTip:setString(_G.TextManager():getText("dice_record"))
	xiazhu_moneyTip:setString(_G.TextManager():getText("dice_xiazhuMoney"))
	peilvTip:setString(_G.TextManager():getText("dice_peiLv"))
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2, _arg3)
	if _ue == _G.UE_SHOW then
		_G.sendC2SCmd("kursaal:openUI:1");
		reset()
		isYaoShaiIng = false
		chooseGemNum = 0
		choosePlayType = 0
		choosePlayNum = 0
		Panel_xiazhu:setVisible(false)

		this:show();
	elseif _ue == _G.UE_UPDATE then
		_G.print("----UE_UPDATE--_arg0, _arg1--", _arg0, _arg1)
		choosePlayNum = _arg1
		choosePlayType = _arg0
		shaiziPic2:setVisible(choosePlayType == 3 and choosePlayNum == 3)
		xiazhuNum:setString(_arg2)
		local diamondNum = _G.UserManager():getRmb();
		gemNum:setString(diamondNum - _arg2)

		if _arg0 == 1 then  --大小
			local str = btnTextTB[_arg0][choosePlayNum]
			bigsmall_txt:setString(str)
			xiazhuName:setString(str)
			getPeiLv(_arg0)
		elseif _arg0 == 2 then --单双
			local str = btnTextTB[_arg0][choosePlayNum]
			SingleDouble_txt:setString(str)
			xiazhuName:setString(str)
			getPeiLv(_arg0)
		elseif _arg0 == 3 then 
			local str 
			if _arg1 == 3 then
				str = btnTextTB[3][1]
				shaiziPic2:loadTexture(_G.smallShai[_arg3])
			else
				str = btnTextTB[3][2]
			end
			getPeiLv(_arg1)
			weishai_txt:setString(str)
			xiazhuName:setString(str)
		end
		clickBtn(_arg0)
	elseif _ue == _G.UE_HIDE then
		this:hide();
	end

end

function onLoadJson(_result, _jsonString)
	_G.print("dice main  _jsonString........".._jsonString)
	local content = _G.cjson.decode(_jsonString);
	dataTB = content
	initdata(content);
end

function initdata(data)
	if data.t == 0 then 
		gemNum:setString(data.rmb)
		moneyNum:setString(_G.num_length_ctrl(data.money))
		lefttimeTip:setString("Số lượt chơi còn lại:".. data.limitCount)
		limitCount = data.limitCount
		if not isYaoShaiIng then
			setXiaZhuBtn(true)
		else
			setXiaZhuBtn(false)
			return;
		end
		
		reset()
		_G.table.sort(data.history, function(a,b) return a.index > b.index end)  --从小到大排序
		initRecordLit(data.history)
		Panel_xiazhu:setVisible(false)
	elseif data.t == 1 then  --摇骰结果
		resultTB = data
		choosetype = data.type
		chooseGemNum = data.rmb
		Panel_xiazhu:setVisible(true)
		setXiaZhuBtn(false)
		_G.MyTimer():unregisterAgent("yaoshai", this:getName());
		_G.MyTimer():registerAgent("yaoshai", "playYaoShaiAct", this:getName(), 0.3, -1, true); 
	end
end

function initRecordLit(data)
	record_list:removeAllItems();
	record_list:scrollToTop(0, false)

	for k,v in _G.pairs(data) do
		local newLayout = recordItem:clone();
	    record_list:pushBackCustomItem(newLayout);

		local num = _G.CTypeCast:findText(newLayout, "num"); 
		local xiazhuTypeTxt = _G.CTypeCast:findText(newLayout, "xiazhuTypeTxt"); 
		local xiazhuType = _G.CTypeCast:findText(newLayout, "xiazhuType"); 
		local gemNumTxt = _G.CTypeCast:findText(newLayout, "gemNumTxt"); 
		local dianshuTxt = _G.CTypeCast:findText(newLayout, "dianshuTxt"); 
		local dian1 = _G.CTypeCast:findImageView(newLayout, "dian1"); 
		local dian2 = _G.CTypeCast:findImageView(newLayout, "dian2"); 
		local dian3 = _G.CTypeCast:findImageView(newLayout, "dian3"); 
		local resultTxt = _G.CTypeCast:findText(newLayout, "resultTxt"); 
		local result = _G.CTypeCast:findText(newLayout, "result"); 
		local wei_dian = _G.CTypeCast:findImageView(newLayout, "wei_dian"); 
		local blackLayout = _G.CTypeCast:findLayout(newLayout, "blackLayout"); 

		local mod = _G.math.mod(k, 2)
		blackLayout:setVisible(mod == 0)
		wei_dian:setVisible(false)
		num:setString(k)
		xiazhuTypeTxt:setString(_G.TextManager():getText("dice_xiazhuType"))
		if v.type == 1 or v.type == 2 then
			xiazhuType:setString(btnTextTB[_G.tonumber(v.type)][_G.tonumber(v.number)])
		elseif v.type == 3 then
			wei_dian:setVisible(true)
			xiazhuType:setString(btnTextTB[3][1])
		elseif v.type == 4 then
			xiazhuType:setString(btnTextTB[3][2])
		end
		
		gemNumTxt:setString(v.rmb)
		dianshuTxt:setString(_G.TextManager():getText("dice_curDian"))
		dian1:loadTexture(_G.smallShai[v.one])
		dian2:loadTexture(_G.smallShai[v.two])
		dian3:loadTexture(_G.smallShai[v.three])

		resultTxt:setString(_G.TextManager():getText("dice_result"))
		if v.isWin == 0 then
			result:setString(_G.TextManager():getText("dice_fail2"))
		else
			result:setString(_G.TextManager():getText("dice_win"))
		end
	end
end

function onClick(_sender)
	local name = _sender:getName();
	local ischange = 0

	if name == "moneyBtn" then 	
		_G.UIManager():getUIViewByName("dianjinshou"):setUserString("SrcUIName", this:getName());						
		_G.UIManager():FireEvent(_G.UE_SHOW, "dianjinshou");
	elseif name == "zuanshiBtn" then 	
		_G.UIManager():getUIViewByName("chongzhi"):setUserString("SrcUIName", this:getName());
		_G.UIManager():FireEvent(_G.UE_SHOW, "chongzhi");
	elseif name == "rule_btn" then
		_G.UIManager():FireEvent1s(_G.UE_SHOW,"diceRule","tanchu_zuiqiangwangzhe_guizeshuoming");
	elseif name == "btn_SingleDouble" then
		_G.UIManager():FireEvent2f(_G.UE_SHOW, 2, limitCount,"dice_xiazhuxuanze");
	elseif name == "btn_weishai" then
		_G.UIManager():FireEvent2f(_G.UE_SHOW, 3, limitCount, "dice_xiazhuxuanze");
	elseif name == "btn_BigSmall" then
		_G.UIManager():FireEvent2f(_G.UE_SHOW, 1, limitCount, "dice_xiazhuxuanze");
	elseif name == "btn_ok" then
		local diamondNum = _G.UserManager():getRmb();
		_G.print("---choosePlayType, choosePlayNum, chooseGemNum---", choosePlayType, choosePlayNum, chooseGemNum)
		-- FIX: truoc day hardcode 1:2:5 -> nguoi choi chon kieu/cuoc nao cung gui 1:2:5.
		_G.sendC2SCmd("kursaal:dice:diceStake:"..choosePlayType..":"..choosePlayNum..":"..chooseGemNum);
	elseif name == "btn_close" then
		if dataTB.type and dataTB.type > 0 then
			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("dice_closeTip"), "", "kursaal:dice:cancel", "tanchukuang");
		else
			_G.MyTimer():unregisterAgent("yaoshai", this:getName());
			_G.UIManager():FireEvent(_G.UE_SHOW, "main");
			this:hide()
		end
	end
end

function getPeiLv(choosetype)
	if choosetype == 1 then  --大小
		peilvNum:setString("1:1")
	elseif choosetype == 2 then  --单双
		peilvNum:setString("1:1")
	elseif choosetype == 3 then  --围骰
		peilvNum:setString("1:150")
	elseif choosetype == 4 then  --全围
		peilvNum:setString("1:24")
	end
end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	--_sender 对应list , _touchSender 对应点中的控件 
	local name = _touchSender:getName();
	if name == "btn" then 
		-- _G.print("---_lastIndex, _curIndex----", _lastIndex, _curIndex)
		for i=1,6 do
			local lastItem = _sender:getItem(i);
			local sel = lastItem:findChildByName("sel");
			sel:setVisible(false)
		end
		
		local curItem = _sender:getItem(_curIndex);
		local sel = curItem:findChildByName("sel");
		sel:setVisible(true)
		choosePlayNum = _curIndex
		getPeiLv(choosePlayNum)
	end
end

function setXiaZhuBtn(enable)
	btn_BigSmall:setEnabled(enable)
	btn_SingleDouble:setEnabled(enable)
	btn_weishai:setEnabled(enable)
	moneyBtn:setEnabled(enable)
	zuanshiBtn:setEnabled(enable)
end

function reset()
	SingleDouble_txt:setString(_G.TextManager():getText("dice_singledouble"))
	weishai_txt:setString(_G.TextManager():getText("dice_wei"))
	bigsmall_txt:setString(_G.TextManager():getText("dice_size"))

	btn_SingleDouble:loadTextureNormal(btnStatePic[1])
	btn_SingleDouble:loadTexturePressed(btnStatePic[1])
	btn_BigSmall:loadTextureNormal(btnStatePic[1])
	btn_BigSmall:loadTexturePressed(btnStatePic[1])
	btn_weishai:loadTextureNormal(btnStatePic[1])
	btn_weishai:loadTexturePressed(btnStatePic[1])
end

function playYaoShaiAct()
	isYaoShaiIng = true
	shaizipicNum = shaizipicNum + 1
	timeAddNum = timeAddNum + 1
	if shaizipicNum > 6 then
		shaizipicNum = 1
	end

	shaiziWidget[1]:loadTexture(shaiPicTB[1][shaizipicNum])
	shaiziWidget[2]:loadTexture(shaiPicTB[2][shaizipicNum])
	shaiziWidget[3]:loadTexture(shaiPicTB[3][shaizipicNum])

	if timeAddNum > 10 then
		timeAddNum = 0
		isYaoShaiIng = false
		shaiziWidget[1]:loadTexture(_G.bigShai[resultTB.first])
		shaiziWidget[2]:loadTexture(_G.bigShai[resultTB.two])
		shaiziWidget[3]:loadTexture(_G.bigShai[resultTB.three])
		_G.MyTimer():unregisterAgent("yaoshai", this:getName());
		--策划说要停一会再显示结果
		_G.MyTimer():unregisterAgent("showResult", this:getName());
		_G.MyTimer():registerAgent("showResult", "showResultFun", this:getName(), 1.2, 1, false); 
	end
end

function showResultFun()
	setXiaZhuBtn(true)
	local dianshuTB = resultTB.first.."_"..resultTB.two.."_"..resultTB.three;
	-- _G.print("---dianshuTB,type,number, winRmb, rmb------", dianshuTB, resultTB.type, resultTB.number, resultTB.winRmb, resultTB.rmb)
	if resultTB.isWin == 0 then --未中奖
		_G.UIManager():FireEvent4s1f(_G.UE_SHOW, dianshuTB, resultTB.type, resultTB.number, resultTB.winRmb, resultTB.rmb, "dice_fail");
	else
		_G.UIManager():FireEvent4s1f(_G.UE_SHOW, dianshuTB, resultTB.type, resultTB.number, resultTB.winRmb, resultTB.rmb, "dice_win");
	end
	_G.MyTimer():unregisterAgent("showResult", this:getName());
end

function clickBtn(num)
	if num == 1 then
		btn_BigSmall:loadTextureNormal(btnStatePic[2])
		btn_BigSmall:loadTexturePressed(btnStatePic[2])
	elseif num == 2 then
		btn_SingleDouble:loadTextureNormal(btnStatePic[2])
		btn_SingleDouble:loadTexturePressed(btnStatePic[2])
	elseif num == 3 then
		btn_weishai:loadTextureNormal(btnStatePic[2])
		btn_weishai:loadTexturePressed(btnStatePic[2])
	end
end
