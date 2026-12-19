local leftTime_count = nil
local jackpot_count = nil
local diamond_count = nil
local image_redpoint = nil
local Button_once = nil
local Button_tentimes = nil
local Button_back = nil
local diamond_once_count = nil
local diamond_tentimes_count = nil
local text_jifen_num = nil
local text_probability_count = nil
local Button_Personal = nil
local Button_AllServer = nil
local image_personal = nil
local image_allServer = nil
local image_rewardlist = {}
local image_gridlist = {}
local image_boxlist = {}
local numberList = {}
local itemLayout1 = nil
local itemLayout2 = nil
local list_Personal = nil
local list_AllServer = nil
local rmbOne, rmbTen, key, diamond, count, index = 0, 0, 0, 0, 0, 0
local indexOne = 0 -- 单抽位置
local indexTen = {} -- 十连抽位置
local rewardCount = 24
local indexNum = 1
local fillNum1 = 0
local fillNum2 = 0
local personal_tableView = nil
local allServer_tableView = nil
local personalDraw = nil
local allDraw = nil
local recordOne = 0 -- 单抽点击次数记录
local RichText1 = nil
local RichText2 = nil

function init()

	rootNode = this:getLayout();
	leftTime_count = _G.CTypeCast:findText(rootNode, "leftTime_count")
	leftTime = _G.CTypeCast:findText(rootNode, "leftTime")
	leftTime:setString(_G.TextManager():getText("huodong_time"));
	Text_shop = _G.CTypeCast:findText(rootNode, "Text_shop")
	Text_shop:setString(_G.TextManager():getText("huodong_jifenshop"));
	Text_jifen = _G.CTypeCast:findText(rootNode, "Text_jifen")
	Text_jifen:setString(_G.TextManager():getText("huodong_jifen"));
	probability = _G.CTypeCast:findText(rootNode, "probability")
	probability:setString(_G.TextManager():getText("huodong_gailv"));
	Text_jilu = _G.CTypeCast:findText(rootNode, "Text_jilu")
	Text_jilu:setString(_G.TextManager():getText("huodong_jilu"));
	jackpot = _G.CTypeCast:findText(rootNode, "jackpot")
	jackpot:setString(_G.TextManager():getText("huodong_jiangjin"));
	jackpot_count = _G.CTypeCast:findText(rootNode, "jackpot_count")
	diamond_count = _G.CTypeCast:findText(rootNode, "diamond_count")
	image_redpoint = _G.CTypeCast:findImageView(rootNode, "Image_redpoint")
	Button_once = _G.CTypeCast:findButton(rootNode, "Button_once")
	Button_tentimes = _G.CTypeCast:findButton(rootNode, "Button_tentimes")
	Button_back = _G.CTypeCast:findButton(rootNode, "Button_back")
	diamond_once_count = _G.CTypeCast:findText(rootNode, "diamond_once_count")
	diamond_tentimes_count = _G.CTypeCast:findText(rootNode, "diamond_tentimes_count")
	text_jifen_num = _G.CTypeCast:findText(rootNode, "Text_jifen_num")
	text_probability_count = _G.CTypeCast:findText(rootNode, "probability_count")
	Button_Personal = _G.CTypeCast:findButton(rootNode, "Button_Personal")
	Button_AllServer = _G.CTypeCast:findButton(rootNode, "Button_AllServer")
	image_personal = _G.CTypeCast:findImageView(rootNode, "Image_personal")
	image_allServer = _G.CTypeCast:findImageView(rootNode, "Image_allserver")
 
	image_rewardlist = {}
	for i=1,rewardCount do
		image_rewardlist[i] = _G.CTypeCast:findImageView(rootNode, "Image_reward"..i)
		image_gridlist[i] = _G.CTypeCast:findImageView(rootNode, "Image_grid"..i)
		image_boxlist[i] = _G.CTypeCast:findImageView(rootNode, "Image_box"..i)
		numberList[i] = _G.CTypeCast:findText(rootNode, "Number"..i)
	end

	local layer1 = _G.UIManager():getUIViewByName("Item_bwzcjilu"):getLayout():findChildByName("itemLayout1")
	itemLayout1 = _G.CTypeCast:cast_Layout(layer1)
	local layer2 = _G.UIManager():getUIViewByName("Item_bwzcjilu"):getLayout():findChildByName("itemLayout2")
	itemLayout2 = _G.CTypeCast:cast_Layout(layer2)
	list_Personal = _G.CTypeCast:findListView(rootNode, "ListView_Personal")
	list_Personal:setVisible(true)
	list_Personal:setEnabled(true)
	Button_Personal:setEnabled(false)
	image_personal:loadTexture("40040")
	list_AllServer = _G.CTypeCast:findListView(rootNode, "ListView_AllServer")
	list_AllServer:setVisible(false)
	list_AllServer:setEnabled(false)
	Button_AllServer:setEnabled(true)
	image_allServer:loadTexture("40011")
	fillNum1 = _G.math.floor(list_Personal:getContentSize().height / itemLayout1:getContentSize().height)
	fillNum2 = _G.math.floor(list_AllServer:getContentSize().height / itemLayout2:getContentSize().height)
	
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)

	if _ue == _G.UE_SHOW then
		_G.sendC2SCmd("millionMoney:openUi")
		_G.ThirdPlatformManager():debug("------------------sendC2SCmd: millionMoney:openUi----------------------");
	elseif _ue == _G.UE_HIDE then
		this:hide()
	end

end

function onLoadJson(_result, _jsonString)
	
	if (_jsonString == nil) then
		return
	end

	_G.SuperTools():debug("huodong_baiwanzhaocai: ".._jsonString)
	local content = _G.cjson.decode(_jsonString)
	local cmdType = _G.tonumber(content["type"])

	if (cmdType == 1) then
	    rmbOne = content["rmbOne"] -- 单抽所需钻石
	    diamond_once_count:setString(rmbOne)

	    rmbTen = content["rmbTen"] -- 十抽所需钻石
	    diamond_tentimes_count:setString(rmbTen)

	    local crossPoint = content["crossPoint"] -- 奖金池
	    jackpot_count:setString(crossPoint)

        diamond = content["rmb"] -- 用户钻石数量
	    diamond_count:setString(diamond)

	    local startTime = _G.tonumber(content["startTime"])
	    local endTime = _G.tonumber(content["endTime"])
	    local nowTime = _G.tonumber(content["nowTime"])
	    setHuodongTime(startTime, nowTime, endTime)

	    local awards = content["awards"]
	    for k,v in _G.pairs(awards) do
		    local itemType = v["t"] -- 奖品类型
 		    local id = v["id"] -- 奖品ID
		    local itemNum = v["v"] -- 奖品数量
		    local itemStartLv = v["s"] -- 奖品品级

		    if (itemType == 4) then -- 道具
		        local itemBase = _G.ItemTable():getItemById(id)
			    image_rewardlist[k]:loadTexture(itemBase.photoId)
			    image_rewardlist[k]:setUserString("itemId", id)
			    numberList[k]:setString("x"..itemNum)
			    if (itemStartLv == 0 or itemStartLv == 1) then
				    image_boxlist[k]:loadTexture("40030")
			        image_gridlist[k]:loadTexture("40031")
			    elseif (itemStartLv == 2) then
				    image_boxlist[k]:loadTexture("40028")
			        image_gridlist[k]:loadTexture("40029")
			    elseif (itemStartLv == 3) then
				    image_boxlist[k]:loadTexture("40026")
			        image_gridlist[k]:loadTexture("40027")
			    elseif (itemStartLv == 4) then
			    	image_boxlist[k]:loadTexture("40024")
			        image_gridlist[k]:loadTexture("40025")
			    elseif (itemStartLv == 5) then
			    	image_boxlist[k]:loadTexture("40022")
			        image_gridlist[k]:loadTexture("40023")
			    elseif (itemStartLv == 6) then
			    	image_boxlist[k]:loadTexture("40020")
			        image_gridlist[k]:loadTexture("40021")
			    elseif (itemStartLv == 7) then
			    	image_boxlist[k]:loadTexture("40018")
			        image_gridlist[k]:loadTexture("40019")
			    end

		    elseif (itemType == 0) then -- 金币
		    	numberList[k]:setString("x"..itemNum)
			    image_rewardlist[k]:loadTexture("5044")
			    image_boxlist[k]:loadTexture("40022")
			    image_gridlist[k]:loadTexture("40023")
			    image_rewardlist[k]:setUserString("itemId", "8717")

		    elseif (itemType == 1) then -- 钻石
		    	numberList[k]:setString("x"..itemNum)
			    image_rewardlist[k]:loadTexture("5030")
			    image_boxlist[k]:loadTexture("40018")
			    image_gridlist[k]:loadTexture("40019")
			    image_rewardlist[k]:setUserString("itemId", "8719")
		    end
	    end

	    personalDraw = content["personalDraw"]
	    local personalSize = #personalDraw
	    if personalSize ~= 0 then
	    	if personal_tableView == nil then
			    personal_tableView = _G.CustomTableView:create(list_Personal, personalSize, itemLayout1, 1, false);
		    else
			    personal_tableView:setCellNum(personalSize);
			    personal_tableView:insertCellAtIndex(personalSize - 1, list_Personal);
		    end
		    if(personalSize > fillNum1) then 
		    	personal_tableView:scrollToTop(list_Personal);
		    end
	    end

		allDraw = content["allDraw"]
		local allSize = #allDraw
		if allSize ~= 0 then
		    if allServer_tableView == nil then
			    allServer_tableView = _G.CustomTableView:create(list_AllServer, allSize, itemLayout2, 1, false);
		    else
			    allServer_tableView:setCellNum(allSize);
			    allServer_tableView:insertCellAtIndex(allSize - 1, list_AllServer);
		    end
		    if(allSize > fillNum2) then 
		    	allServer_tableView:scrollToTop(list_AllServer);
		    end
	    end

	    local number = content["point"]
	    text_jifen_num:setString(number)

	    local chance = content["showChance"]
	    text_probability_count:setString(chance.."%")

	    this:show()

	elseif (cmdType == 2) then
		indexOne = content["indexOne"]

		diamond = content["rmb"]
	    diamond_count:setString(diamond)
	    Button_once:setEnabled(false)
	    Button_back:setEnabled(false)
	    recordOne = recordOne + 1

	    local awards = content["awards"]
	    for k,v in _G.pairs(awards) do
		    local itemType = v["t"] -- 奖品类型
 		    local id = v["id"] -- 奖品ID
		    local itemNum = v["v"] -- 奖品数量
		    local itemStartLv = v["s"] -- 奖品品级

		    if (itemType == 4) then -- 道具
		        local itemBase = _G.ItemTable():getItemById(id)
			    image_rewardlist[k]:loadTexture(itemBase.photoId)
			    image_rewardlist[k]:setUserString("itemId", id)
			    numberList[k]:setString("x"..itemNum)
			    if (itemStartLv == 0 or itemStartLv == 1) then
				    image_boxlist[k]:loadTexture("40030")
			        image_gridlist[k]:loadTexture("40031")
			    elseif (itemStartLv == 2) then
				    image_boxlist[k]:loadTexture("40028")
			        image_gridlist[k]:loadTexture("40029")
			    elseif (itemStartLv == 3) then
				    image_boxlist[k]:loadTexture("40026")
			        image_gridlist[k]:loadTexture("40027")
			    elseif (itemStartLv == 4) then
			    	image_boxlist[k]:loadTexture("40024")
			        image_gridlist[k]:loadTexture("40025")
			    elseif (itemStartLv == 5) then
			    	image_boxlist[k]:loadTexture("40022")
			        image_gridlist[k]:loadTexture("40023")
			    elseif (itemStartLv == 6) then
			    	image_boxlist[k]:loadTexture("40020")
			        image_gridlist[k]:loadTexture("40021")
			    elseif (itemStartLv == 7) then
			    	image_boxlist[k]:loadTexture("40018")
			        image_gridlist[k]:loadTexture("40019")
			    end

		    elseif (itemType == 0) then -- 游戏币
		    	numberList[k]:setString("x"..itemNum)
			    image_rewardlist[k]:loadTexture("5044")
			    image_boxlist[k]:loadTexture("40022")
			    image_gridlist[k]:loadTexture("40023")

		    elseif (itemType == 1) then -- 钻石
		    	numberList[k]:setString("x"..itemNum)
			    image_rewardlist[k]:loadTexture("5030")
			    image_boxlist[k]:loadTexture("40018")
			    image_gridlist[k]:loadTexture("40019")
		    end
	    end

	    local number = content["point"]
	    text_jifen_num:setString(number)

	    bwzc_delay(1)

	elseif (cmdType == 3) then
		indexTen = content["indexTen"]

		diamond = content["rmb"]
	    diamond_count:setString(diamond)
	    Button_tentimes:setEnabled(false)
	    Button_back:setEnabled(false)
	    recordOne = recordOne + 1

	    local awards = content["awards"]
	    for k,v in _G.pairs(awards) do
		    local itemType = v["t"] -- 奖品类型
 		    local id = v["id"] -- 奖品ID
		    local itemNum = v["v"] -- 奖品数量
		    local itemStartLv = v["s"] -- 奖品品级

		    if (itemType == 4) then -- 道具
		        local itemBase = _G.ItemTable():getItemById(id)
			    image_rewardlist[k]:loadTexture(itemBase.photoId)
			    image_rewardlist[k]:setUserString("itemId", id)
			    numberList[k]:setString("x"..itemNum)
			    if (itemStartLv == 0 or itemStartLv == 1) then
				    image_boxlist[k]:loadTexture("40030")
			        image_gridlist[k]:loadTexture("40031")
			    elseif (itemStartLv == 2) then
				    image_boxlist[k]:loadTexture("40028")
			        image_gridlist[k]:loadTexture("40029")
			    elseif (itemStartLv == 3) then
				    image_boxlist[k]:loadTexture("40026")
			        image_gridlist[k]:loadTexture("40027")
			    elseif (itemStartLv == 4) then
			    	image_boxlist[k]:loadTexture("40024")
			        image_gridlist[k]:loadTexture("40025")
			    elseif (itemStartLv == 5) then
			    	image_boxlist[k]:loadTexture("40022")
			        image_gridlist[k]:loadTexture("40023")
			    elseif (itemStartLv == 6) then
			    	image_boxlist[k]:loadTexture("40020")
			        image_gridlist[k]:loadTexture("40021")
			    elseif (itemStartLv == 7) then
			    	image_boxlist[k]:loadTexture("40018")
			        image_gridlist[k]:loadTexture("40019")
			    end

		    elseif (itemType == 0) then -- 游戏币
		    	numberList[k]:setString("x"..itemNum)
			    image_rewardlist[k]:loadTexture("5044")
			    image_boxlist[k]:loadTexture("40022")
			    image_gridlist[k]:loadTexture("40023")

		    elseif (itemType == 1) then -- 钻石
		    	numberList[k]:setString("x"..itemNum)
			    image_rewardlist[k]:loadTexture("5030")
			    image_boxlist[k]:loadTexture("40018")
			    image_gridlist[k]:loadTexture("40019")
		    end
	    end

	    local number = content["point"]
	    text_jifen_num:setString(number)

	    bwzc_delay(10)

	elseif (cmdType == 4) then
		personalDraw = content["personalDraw"]
	    local personalSize = #personalDraw
	    if personalSize ~= 0 then
	    	if personal_tableView == nil then
			    personal_tableView = _G.CustomTableView:create(list_Personal, personalSize, itemLayout1, 1, false);
		    else
			    personal_tableView:setCellNum(personalSize);
			    personal_tableView:insertCellAtIndex(personalSize - 1, list_Personal);
		    end
		    if(personalSize > fillNum1) then 
		    	personal_tableView:scrollToTop(list_Personal);
		    end
	    end

	    allDraw = content["allDraw"]
		local allSize = #allDraw
		if allSize ~= 0 then
		    if allServer_tableView == nil then
			    allServer_tableView = _G.CustomTableView:create(list_AllServer, allSize, itemLayout2, 1, false);
		    else
			    allServer_tableView:setCellNum(allSize);
			    allServer_tableView:insertCellAtIndex(allSize - 1, list_AllServer);
		    end
		    if(allSize > fillNum2) then 
		    	allServer_tableView:scrollToTop(list_AllServer);
		    end
	    end

	elseif (cmdType == 5) then
		local crossPoint = content["crossPoint"]
	    jackpot_count:setString(crossPoint)

	    local chance = content["showChance"]
	    text_probability_count:setString(chance.."%")

	    local awards = content["awards"]
	    for k,v in _G.pairs(awards) do
		    local itemNum = v["v"]
		    numberList[rewardCount]:setString("x"..itemNum)
		end
	end
end

function onClick(_sender)

	local name = _sender:getName()
	_G.SuperTools():debug("Button name: "..name)
	if name == "Button_back"  then
		list_Personal:removeAllItems()
		list_AllServer:removeAllItems()
		list_Personal:removeAllChildren()
		list_AllServer:removeAllChildren()
		personal_tableView = nil
		allServer_tableView = nil
	    this:close();
	elseif name == "Button_once" then
		_G.sendC2SCmd("millionMoney:rmbOne")
		_G.SuperTools():showDamper_Net(true)
	elseif name == "Button_tentimes" then
		_G.sendC2SCmd("millionMoney:rmbTen")
		_G.SuperTools():showDamper_Net(true)
	elseif name == "Button_shop" then
		_G.UIManager():getUIViewByName("zhujiemian_shangdian"):setUserString("SrcUIName", this:getName());
		_G.UIManager():FireEvent1f(_G.UE_SHOW, 13, "zhujiemian_shangdian");
	elseif _G.string.find(name, "Image_reward") ~= nil then 
		local index = _G.string.sub(name, 13);
		index = _G.tonumber(index);
		item_detail(index);
	elseif name == "Button_Personal" then
		list_Personal:setVisible(true)
		list_Personal:setEnabled(true)
		list_AllServer:setVisible(false)
		list_AllServer:setEnabled(false)
		Button_Personal:setEnabled(false)
		image_personal:loadTexture("40040")
		Button_AllServer:setEnabled(true)
		image_allServer:loadTexture("40011")
	elseif name == "Button_AllServer" then
		list_Personal:setVisible(false)
		list_Personal:setEnabled(false)
		list_AllServer:setVisible(true)
		list_AllServer:setEnabled(true)
		Button_Personal:setEnabled(true)
		image_personal:loadTexture("40010")
		Button_AllServer:setEnabled(false)
		image_allServer:loadTexture("40039")
	elseif name == "Button_Rule" then
		_G.UIManager():getUIViewByName("tanchu_zuiqiangwangzhe_guizeshuoming"):setUserString("SrcUIName", this:getName());
		_G.UIManager():FireEvent1s(_G.UE_SHOW, "baiwanzhaocai", "tanchu_zuiqiangwangzhe_guizeshuoming");
	end
	
end

function setHuodongTime(_startTime, _nowTime, _endTime)
        
	local endTimeTab = _G.os.date("*t",_G.math.ceil(_endTime / 1000))
	local startTimeTab = _G.os.date("*t",_G.math.ceil(_startTime / 1000))
	  
	local endTimeStr = addZero(endTimeTab.year).."-"..addZero(endTimeTab.month).."-"..addZero(endTimeTab.day).." "..addZero(endTimeTab.hour)..":"..addZero(endTimeTab.min)..":"..addZero(endTimeTab.sec)
	local startTimeTimeStr = addZero(startTimeTab.year).."-"..addZero(startTimeTab.month).."-"..addZero(startTimeTab.day).." "..addZero(startTimeTab.hour)..":"..addZero(startTimeTab.min)..":"..addZero(startTimeTab.sec)

	setLeftTime(_G.math.ceil((_endTime - _nowTime) / 1000))

end

function addZero(_arg)

    return (_arg >= 10 and {_arg} or {"0".._arg})[1]

end

function setLeftTime(_left)
     
	_G.SuperTools():debug("bwzc_leftTime".._left)
	if (_left > 0) then
	    _G.SuperTools():removeAllCountDown(this:getName())
		_G.SuperTools():createCountDown(_left, "bwzc_leftTime", _G.UE_UPDATE_DATA, this:getName(), leftTime_count)
	else	
		leftTime_count:setString("00:00:00")
	end

end

function bwzc_delay(_flag)

	if (_flag == 1) then
		_G.MyTimer():registerAgent("bwzc1", "bwzc_onClicked1", this:getName(), 0.1, -1, false);
	elseif (_flag == 10) then 
		indexNum = 1
		_G.MyTimer():registerAgent("bwzc10", "bwzc_onClicked2", this:getName(), 0.02, -1, false);
	end

end

function bwzc_onClicked1()

    count = count + 1
    index = count % rewardCount
    index = index == 0 and rewardCount or index

    local rewardBox = image_rewardlist[index]
    if rewardBox then
        image_redpoint:setPosition(rewardBox:getPosition())
    end

    if count > rewardCount * recordOne * 2 and index == indexOne then
        _G.MyTimer():unregisterAgent("bwzc1", this:getName());
        _G.sendC2SCmd("millionMoney:showAward")
        Button_once:setEnabled(true)
        Button_back:setEnabled(true)
    end

end

function bwzc_onClicked2()
	count = count + 1
    index = count % rewardCount
    index = index == 0 and rewardCount or index

    local rewardBox = image_boxlist[index]
    if rewardBox then
        image_redpoint:setPosition(rewardBox:getPosition())
    end

    if index == indexTen[indexNum] then
    	image_boxlist[index]:loadTexture("40032")
        _G.MyTimer():unregisterAgent("bwzc10", this:getName());
        indexNum = indexNum + 1
        if (indexNum <= #indexTen) then
        	_G.MyTimer():registerAgent("bwzc10", "bwzc_onClicked2", this:getName(), 0.02, -1, false);
        elseif (indexNum > #indexTen) then
        	_G.sendC2SCmd("millionMoney:showAward")
        	Button_tentimes:setEnabled(true)
        	Button_back:setEnabled(true)
        end
    end

end

function setTableViewCell(_layout, _index)

	if _layout:getName() == "itemLayout1" then
	    local content1 = _G.CTypeCast:findText(_layout, "Personal_text")
	    local info1 = personalDraw[_index + 1]
	    RichText1 = _G.RichText:create(content1, false);
	    RichText1:setString(info1)
    end

    if _layout:getName() == "itemLayout2" then
	    local content2 = _G.CTypeCast:findText(_layout, "AllServer_text")
	    local info2 = allDraw[_index + 1]
	    RichText2 = _G.RichText:create(content2, false);
	    RichText2:setString(info2)
    end

end

function item_detail( index )

	if image_rewardlist[index] ~= nil then 
		local id = image_rewardlist[index]:getUserString("itemId")
		_G.UIManager():FireEvent1f(_G.UE_SHOW, _G.tonumber(id), "tanchu_tips")
	end

end