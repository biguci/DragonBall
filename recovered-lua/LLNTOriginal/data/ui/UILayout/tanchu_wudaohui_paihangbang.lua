local rankBgId = {};	--排行数字的背景图Id
local bgId = {};	--排行b榜item的背景图Id
local textBgId = {};	--文字的背景图Id
local rankId = {};     --排行榜前三名使用img
local text2BgId = {};  --奖励文字的背景图Id

local btnItemLayout = nil;
local paihangItemLayout = nil;
local btnName = {};
local isFirstOpen = true;
local mCurBtnIndex = 0;

--data save
local idArry = {};
local lvArry = {}; 
local scoreArry = {};
local nameArry = {};
local txArry = {};
local txKuangArry = {};
local rewardAry = {};
local rewardTextAry = {};

local mTableView = nil;
local rootNode
local wdh_phb_btnList
local wdh_phb_rankList

function init()
	rootNode = this:getLayout()
	wdh_phb_btnList = _G.CTypeCast:findListView(rootNode, "wdh_phb_btnList")
	wdh_phb_rankList = _G.CTypeCast:findListView(rootNode, "wdh_phb_rankList")

	rankBgId[1] = 10140;	--排行数字的背景图Id
	rankBgId[2] = 10141;
	rankBgId[3] = 10142;

	bgId[1] = 10137;	--排行b榜item的背景图Id
	bgId[2] = 10138;
	bgId[3] = 10139;
	bgId[4] = 10063;

	textBgId[1] = 10167;	--玩家名字文字的背景图Id
	textBgId[2] = 10166;
	textBgId[3] = 10165;
	textBgId[4] = 10070;

	text2BgId[1] = 10143;	--奖励文字的背景图Id
	text2BgId[2] = 10144;
	text2BgId[3] = 10145;
	text2BgId[4] = 10068;


	rankId[1] = 8136;     --排行榜前三名使用img
	rankId[2] = 8137;
	rankId[3] = 8138;

	btnName[1] = _G.TextManager():getText("wdh_paihang_title");
	btnName[2] = _G.TextManager():getText("level1");
	btnName[3] = _G.TextManager():getText("zhandouli");
	btnName[4] = _G.TextManager():getText("wdh_paihang_title2");

	local layer = _G.UIManager():getUIViewByName("Item_wudaohui_paihangbang1"):getLayout():findChildByName("itemLayout");
	btnItemLayout = _G.CTypeCast:cast_Layout(layer);

	layer = _G.UIManager():getUIViewByName("Item_wudaohui_paihangbang2"):getLayout():findChildByName("itemLayout");
	paihangItemLayout = _G.CTypeCast:cast_Layout(layer);


	--test
	--for i=1,20 do
	--	local newLayout = paihangItemLayout:clone();
	--	wdh_phb_rankList:pushBackCustomItem(newLayout);
	--end

end

function onLuaEvent(_ue, _agr0, _arg1, _arg2)
	if(_ue == _G.UE_SHOW) then
		--this:show();
		wdh_phb_initBtnList();
		_G.sendC2SCmd("pvp:heroCharts");
	elseif(_ue == _G.UE_HIDE) then
		this:hide();
	end
end

function onLoadJson(_result, _jsonString)
	_G.print("===================wudaohui paihangbang loadjson===========")
	if(_jsonString == nil) then
		return;
	end

	if(_G.Common:isEmpty(_jsonString)) then
		return;
	end

	_G.print("jsonString:" .. _jsonString);

	if(isFirstOpen == true) then
		local item = wdh_phb_btnList:getItem(0);
		local status = item:findChildByName("selectStatus");
		status:setVisible(true);

		isFirstOpen = false;
		mCurBtnIndex = 0;
	end

	--jsonString:{\"lb\":[{\"id\":\"2413954710400000002\",\"name\":\"杞绘诞娆ц晩\",\"iconFrame\":\"1129\",\"icon\":\"4019\",\"gs\":111545422,\"lv\":144},

	local content = _G.cjson.decode(_jsonString);

	local dataArry = content["lb"];

	local tableViewCellNum = #dataArry;

	 for k, info in _G.pairs(dataArry) do   --k:index 
	 	idArry[k] 		= info["id"]; --榜上玩家id
	 	lvArry[k]   	= info["lv"];	--lv
		scoreArry[k] 	= info["gs"]; --积分，乱斗为战力
		nameArry[k] 	= info["name"];	--name
		txArry[k] 		= info["icon"];	-- 头像id
		txKuangArry[k] 	= info["iconFrame"]; --头像框id
		rewardAry[k]    = info["reward"];  --奖励id
		rewardTextAry[k] = info["rewardText"]; --奖励文字
	 end

	mTableView = _G.CustomTableView:create(wdh_phb_rankList, tableViewCellNum, paihangItemLayout, 1);  --table作为child被add到listview上，pushbackCustomItem参数是widget
	
	if (this:isShow() == false) then 
		this:show()
	end
end

function onClick(_sender)
	local name = _sender:getName();
	if(name == "wdh_phb_close") then
		isFirstOpen = true;
	
		local item = wdh_phb_btnList:getItem(mCurBtnIndex);
		local status = item:findChildByName("selectStatus");
		status:setVisible(false);
		wdh_phb_rankList:removeAllChildren();  --因为tableview是作为子节点，无法做为widget被push进listView
		--mTableView:scrollToIndex(10, wdh_phb_rankList);  --

		this:close();
	end
end

function wdh_phb_initBtnList()
	wdh_phb_btnList:removeAllItems();
	for i=1,4 do
		local newLayout = btnItemLayout:clone();
		wdh_phb_btnList:pushBackCustomItem(newLayout);
		
		local nameBtn = newLayout:findChildByName("name");
		nameBtn = _G.CTypeCast:cast_Text(nameBtn);
		nameBtn:setText(btnName[i]);

		local status = newLayout:findChildByName("selectStatus");
		if(i == 1) then
			status:setVisible(true);
		else 
			status:setVisible(false);
		end
	end
end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	_G.print("lastIndex :" .. _lastIndex);
	_G.print("curIndex :" .. _curIndex);
	local name = _sender:getName();
	if(name == "wdh_phb_btnList") then
		mCurBtnIndex = _curIndex;
		wdh_phb_selectBtn(_lastIndex, _curIndex);
	-- elseif(name == "wdh_phb_rankList") then
	-- 	wdh_phb_selectRank(_curIndex);
	end
end

function wdh_phb_selectBtn(_lastIndex, _curIndex)
	--if(_lastIndex == -1) then  	--索引为-1,因为第一次点击，而我们要的效果是第一次默认选第一项
	--	_lastIndex = 0;
	--end

	-- local lastItem = wdh_phb_btnList:getItem(_lastIndex);
	-- if(lastItem ~= nil) then
	-- 	local status = lastItem:findChildByName("selectStatus");
	-- 	status:setVisible(false);
	-- end


	for i=0,3 do
		local item = wdh_phb_btnList:getItem(i);
		local status = item:findChildByName("selectStatus");
		status:setVisible(false);
	end

	local curItem = wdh_phb_btnList:getItem(_curIndex);
	if(curItem ~= nil) then
		local status = curItem:findChildByName("selectStatus");
		status:setVisible(true);

		--sendc2scmd
		if(_curIndex == 0) then
			_G.sendC2SCmd("pvp:heroCharts");
		elseif(_curIndex == 1) then
			_G.sendC2SCmd("chart:view:PlayerLvChartType");
		elseif(_curIndex == 2) then
			_G.sendC2SCmd("chart:view:PlayerGsChartType");
		elseif(_curIndex == 3) then
			_G.sendC2SCmd("chart:view:TongLvChartType");
		end

		wdh_phb_rankList:removeAllChildren();
		--show loading tip
	end
end

function wdh_phb_selectRank(_curIndex)
	_G.print("show hero info at " .. _curIndex);
	local index = _curIndex + 1;
	local id = idArry[index];
	_G.sendC2SCmd("pvp:pkTeamInfo:" .. id);
end

function setTableViewCell(_layout, _index)
	_G.print("tableView fun in lua,index:" .. _index);

	--set widget property
	_index = _index + 1;

	local lvText 	= _layout:findChildByName("wdh_phb_lv");
	local scoreText = _layout:findChildByName("wdh_phb_score");
	local nameText 	= _layout:findChildByName("wdh_phb_name");
	local txImg 	= _layout:findChildByName("wdh_phb_tx");
	local txKuangImg = _layout:findChildByName("wdh_phb_txKuang");
	local rankImg   = _layout:findChildByName("wdh_phb_rank1");
	local rankText  = _layout:findChildByName("wdh_phb_rank2");
	local rankBgImg = _layout:findChildByName("wdh_phb_rankBg");
	local nameBgImg = _layout:findChildByName("wdh_phb_nameBg");
	local boxImg    = _layout:findChildByName("wdh_phb_box");
	local rewardText = _layout:findChildByName("wdh_phb_reward");
	local rewardBgImg = _layout:findChildByName("wdh_phb_rewardBg");
	local bgImg     = _layout:findChildByName("wdh_phb_bg");
	local wdh_phb_power_txt = _layout:findChildByName("wdh_phb_power_txt");

	lvText = _G.CTypeCast:cast_Text(lvText);
	scoreText = _G.CTypeCast:cast_Text(scoreText);
	nameText = _G.CTypeCast:cast_Text(nameText);
	txImg 	= _G.CTypeCast:cast_ImageView(txImg);
	txKuangImg = _G.CTypeCast:cast_ImageView(txKuangImg);
	rankImg   = _G.CTypeCast:cast_ImageView(rankImg);
	rankText  = _G.CTypeCast:cast_TextBMFont(rankText);
	rankBgImg = _G.CTypeCast:cast_ImageView(rankBgImg);
	nameBgImg = _G.CTypeCast:cast_ImageView(nameBgImg);
	boxImg    = _G.CTypeCast:cast_ImageView(boxImg);
	rewardText = _G.CTypeCast:cast_Text(rewardText);
	rewardBgImg = _G.CTypeCast:cast_ImageView(rewardBgImg);
	bgImg = _G.CTypeCast:cast_ImageView(bgImg);
	wdh_phb_power_txt = _G.CTypeCast:cast_Text(wdh_phb_power_txt);

	wdh_phb_power_txt:setString(_G.TextManager():getText("power"))

	local lv = lvArry[_index];
	lvText:setString("Lv." .. lv);
	scoreText:setString(scoreArry[_index]);
	if(nameArry[_index] == "") then
		nameArry[_index] = "Chưa đặt tên";
	end
	nameText:setString(nameArry[_index]);
	if(_G.tonumber(txArry[_index]) < 7000) then
		txArry[_index] = 7507;
	end
	txImg:loadTexture(_G.tonumber(txArry[_index]));
	_G.print(_index .." tx:" .. txArry[_index]);

	--test
	boxImg:loadTexture(15009); --_G.tonumber(reward));
	rewardText:setString("7星英雄卡x1"); --rewardText

	if(txKuangArry[_index] ~= "") then
		_G.print(_index .. " txKuang:" .. txKuangArry[_index]);
		txKuangArry[_index] = _G.tonumber(txKuangArry[_index]);
		if(txKuangArry[_index] < 5000) then
			txKuangArry[_index] = 5016;
		end
		txKuangImg:loadTexture(txKuangArry[_index]);  --无对应资源
		txKuangImg:setVisible(true);
	else
		txKuangImg:setVisible(false);
	end

	--部分ui特殊处理
	if(_index == 1) then  --第一名
		rankImg:setVisible(true);
		rankImg:loadTexture(rankId[1]);

		rankText:setVisible(false);

		rankBgImg:loadTexture(rankBgId[1]);
		rankBgImg:setVisible(true);
		nameBgImg:loadTexture(textBgId[1]);
		rewardBgImg:loadTexture(text2BgId[1]);

		bgImg:loadTexture(bgId[1]);
	elseif(_index == 2) then  --第二名
		rankImg:setVisible(true);
		rankImg:loadTexture(rankId[2]);

		rankText:setVisible(false);

		rankBgImg:loadTexture(rankBgId[2]);
		rankBgImg:setVisible(true);
		nameBgImg:loadTexture(textBgId[2]);
		rewardBgImg:loadTexture(text2BgId[2]);

		bgImg:loadTexture(bgId[2]);
	elseif(_index ==3) then  --第三名
		rankImg:setVisible(true);
		rankImg:loadTexture(rankId[3]);

		rankText:setVisible(false);

		rankBgImg:loadTexture(rankBgId[3]);
		rankBgImg:setVisible(true);
		nameBgImg:loadTexture(textBgId[3]);
		rewardBgImg:loadTexture(text2BgId[3]);

		bgImg:loadTexture(bgId[3]);
	else  --三名之后
		rankImg:setVisible(false);

		rankText:setVisible(true);
		rankText:setText(_G.tostring(_index));

		rankBgImg:setVisible(false);
		nameBgImg:loadTexture(textBgId[4]);
		rewardBgImg:loadTexture(text2BgId[4]);

		bgImg:loadTexture(bgId[4]);
	end

	-- if(mCurBtnIndex == 3) then
	-- 	txImg:setPositionXY(87, 87);
	-- else
	-- 	txImg:setPositionXY(87, 122);
	-- end
end

function CustomTableViewCell_onTouch(_touchWidget, _index)
	_G.print("index: " .. _index);
	local name = _touchWidget:getName();
	_G.print("name:" .. name);
	--TEST
	if(name == "Button_1") then
		_G.print("Congratuation!!!");
	elseif(name == "itemLayout") then
		_G.print("fuck");
		wdh_phb_selectRank(_index);
	end
end