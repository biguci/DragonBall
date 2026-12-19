
local rankBgId1 = 10140;	--排行数字的背景图Id
local rankBgId2 = 10141;
local rankBgId3 = 10142;

local bgId1 	= 10137;	--排行榜item的背景图Id
local bgId2		= 10138;
local bgId3		= 10139;
local bgId4		= 10063;

local textNameBgId1 = 10167;	--name的背景图Id
local textNameBgId2 = 10166;
local textNameBgId3 = 10165;
local textNameBgId4 = 10133;

local textServerBgId1 = 10143;  --服务器名的背景图Id
local textServerBgId2 = 10144;
local textServerBgId3 = 10145;
local textServerBgId4 = 10068;

local rankId1   = 8136;     --排行榜前三名使用img
local rankId2   = 8137;
local rankId3   = 8138;

local btnItemLayout = nil;
local paihangItemLayout = nil;
local btnName = {};
local isFirstOpen = true;
local mCurBtnIndex = 0;

local stepNameArry = {};
local stepIcon = {};
local stepText = {};

local rankArry  = {};
local nameArry = {};
local lvArry = {};
local txArry = {};
local txKuangArry = {};
local stepArry = {};
local fightPowerArry = {};
local winPointArry = {};
local serverIdArry = {};
local serverNameArry = {};

local rootNode
local tanchu_zqzs_phb_stepText
local tanchu_zqzs_phb_stepIcon
local tanchu_zqzs_phb_step
local zqzs_phb_list


function init()
	rootNode = this:getLayout();
	tanchu_zqzs_phb_stepText = _G.CTypeCast:findText(rootNode, "tanchu_zqzs_phb_stepText");
	tanchu_zqzs_phb_stepIcon = _G.CTypeCast:findImageView(rootNode, "tanchu_zqzs_phb_stepIcon");
	tanchu_zqzs_phb_step = _G.CTypeCast:findText(rootNode, "tanchu_zqzs_phb_step");
	zqzs_phb_list = _G.CTypeCast:findListView(rootNode, "zqzs_phb_list");

	layer = _G.UIManager():getUIViewByName("Item_zuiqiangzhanshi_paihangbang"):getLayout():findChildByName("itemLayout");
	paihangItemLayout = _G.CTypeCast:cast_Layout(layer);

	stepIcon[1] = 5303;  
	stepIcon[2] = 5304;
	stepIcon[3] = 5305;
	stepIcon[4] = 5306;
	stepIcon[5] = 5306;
	stepIcon[6] = 5308;
	stepIcon[7] = 5309;

	stepNameArry[1] = _G.TextManager():getText("kuafu_duan1");
	stepNameArry[2] = _G.TextManager():getText("kuafu_duan2");
	stepNameArry[3] = _G.TextManager():getText("kuafu_duan3");
	stepNameArry[4] = _G.TextManager():getText("kuafu_duan4");
	stepNameArry[5] = _G.TextManager():getText("kuafu_duan5");
	stepNameArry[6] = _G.TextManager():getText("kuafu_duan6");
	stepNameArry[7] = _G.TextManager():getText("kuafu_duan7");

	stepText[1] = _G.TextManager():getText("kuafu_panhang1");
	stepText[2] = _G.TextManager():getText("kuafu_panhang2");
	stepText[3] = _G.TextManager():getText("kuafu_panhang3");
	stepText[4] = _G.TextManager():getText("kuafu_panhang4");
	stepText[5] = _G.TextManager():getText("kuafu_panhang5");
	stepText[6] = _G.TextManager():getText("kuafu_panhang6");
	stepText[7] = _G.TextManager():getText("kuafu_panhang7");


end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)
	if(_ue == _G.UE_SHOW) then
		_G.print("index:" .. _arg0);
		local index = _arg0;
		tanchu_zqzs_phb_step:setString(stepNameArry[index]);
		tanchu_zqzs_phb_stepIcon:loadTexture(stepIcon[index]);
		tanchu_zqzs_phb_stepText:setString(stepText[index]);
	elseif(_ue == _G.UE_HIDE) then
		this:hide();
	end
end

function onLoadJson(_result, _jsonString)
	_G.print("===================zuiqiangzhanshi paihangbang loadjson===========")
	if(_jsonString == nil) then
		return;
	end

	if(_G.Common:isEmpty(_jsonString)) then
		return;
	end

	zqzs_phb_list:removeAllChildren();

	_G.print("jsonString:" .. _jsonString);

	--test,伪造多条记录
	-- _jsonString = "{\"rankList\":[{\"rank\":1,\"name\":\"许杰涛\",\"lv\":100,\"head\":\"7500\",\"headFrame\":\"5029\",\"step\":1,\"gs\":44016,\"point\":40,\"serverId\":104,\"serverName\":\"test\"}," .. 
	-- "{\"rank\":2,\"name\":\"杰涛大魔王\",\"lv\":92,\"head\":\"7503\",\"headFrame\":\"5008\",\"step\":2,\"gs\":44012,\"point\":30,\"serverId\":104,\"serverName\":\"test\"}," ..
	-- "{\"rank\":3,\"name\":\"小魔兽\",\"lv\":93,\"head\":\"7501\",\"headFrame\":\"5016\",\"step\":3,\"gs\":34016,\"point\":30,\"serverId\":104,\"serverName\":\"test\"}," ..
	-- "{\"rank\":4,\"name\":\"魔兽后裔\",\"lv\":95,\"head\":\"7503\",\"headFrame\":\"5008\",\"step\":3,\"gs\":21016,\"point\":10,\"serverId\":104,\"serverName\":\"test\"}]}"; 

	local content = _G.cjson.decode(_jsonString);

	local dataArry = content["rankList"];
	local tableViewCellNum = #dataArry;
	--for k, info in _G.pairs(dataArry) do   --k:index 
	for i=1,#dataArry do
		local info      = dataArry[i];

	 	rankArry[i] 		= info["rank"]; 	--榜上玩家rank  --排名可以不用rank，使用json中先后顺序
	 	nameArry[i] 		= info["name"];	--name
	 	lvArry[i] 		= info["lv"];	--lv
		local tx 		= _G.tonumber(info["head"]);	-- 头像id
		if(tx < 7000) then --乱斗头像资源不存在
			tx = 7507;
		end
		txArry[i] = tx;

		--test
		local txKuang 	= _G.tonumber(info["headFrame"]); --头像框id
		if(txKuang < 5000) then
			txKuang = 5016;
		end
		txKuangArry[i] = txKuang;
		stepArry[i] 		= info["step"]  --段位
		fightPowerArry[i] = info["gs"]  --战力
		winPointArry[i] 	= info["point"]; --胜点
		serverIdArry[i]  = info["serverId"];
		serverNameArry[i]= _G.ProtocolManager():getServerById(serverIdArry[i]).name;
		
	end

	local tableView = _G.CustomTableView:create(zqzs_phb_list, tableViewCellNum, paihangItemLayout, 1);
	zqzs_phb_list:setVisible(true);

	this:show();
end

function onClick(_sender)
	local name = _sender:getName();
	if(name == "zqzs_phb_closeBtn") then
		zqzs_phb_list:removeAllChildren();
		this:close();
	elseif(name == "tanchu_zqzs_phb_jingcaiBtn") then
		_G.print("jingcai");
		_G.sendC2SCmd("skyArena:openGuess");
	end
end

function exit()

end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	_G.print("lastIndex :" .. _lastIndex);
	_G.print("curIndex :" .. _curIndex);
	local name = _sender:getName();
	if(name == "zqzs_phb_list") then
		zqzs_phb_selectRank(_curIndex);
	end
end

function zqzs_phb_selectRank(_curIndex)
	_G.print("show hero info at " .. _curIndex);
	local rank = _curIndex + 1;   
	_G.sendC2SCmd("skyArena:openRankListTeamInfo:"..rank);  --传排名，不同于武道会，武道会传id
end

function setTableViewCell(_layout, _index)
	--set item ui
	_index = _index + 1;
	local rankImg   = _layout:findChildByName("zqzs_phb_rank1");
	local rankText  = _layout:findChildByName("zqzs_phb_rank2");
	local rankBgImg = _layout:findChildByName("zqzs_phb_rankBg");
	local nameText 	= _layout:findChildByName("zqzs_phb_name");
	local nameBgImg = _layout:findChildByName("zqzs_phb_nameBg");
	local lvText 	= _layout:findChildByName("zqzs_phb_lv");
	local txImg 	= _layout:findChildByName("zqzs_phb_tx");
	local txKuangImg = _layout:findChildByName("zqzs_phb_txKuang");
	local stepText  = _layout:findChildByName("zqzs_phb_step");
	local fightPowerText = _layout:findChildByName("zqzs_phb_fightPower");
	local winPointText = _layout:findChildByName("zqzs_phb_winPoint");
	local serverNameText = _layout:findChildByName("zqzs_phb_serverName");
	local serverNameBgImg = _layout:findChildByName("zqzs_phb_serverNameBg");
	local bgImg     = _layout:findChildByName("zqzs_phb_bg");

	rankImg   = _G.CTypeCast:cast_ImageView(rankImg);
	rankText  = _G.CTypeCast:cast_TextBMFont(rankText);
	rankBgImg = _G.CTypeCast:cast_ImageView(rankBgImg);
	nameText = _G.CTypeCast:cast_Text(nameText);
	nameBgImg = _G.CTypeCast:cast_ImageView(nameBgImg);
	lvText = _G.CTypeCast:cast_Text(lvText);
	txImg 	= _G.CTypeCast:cast_ImageView(txImg);
	txKuangImg = _G.CTypeCast:cast_ImageView(txKuangImg);
	stepText = _G.CTypeCast:cast_Text(stepText);
	fightPowerText = _G.CTypeCast:cast_Text(fightPowerText);
	winPointText = _G.CTypeCast:cast_Text(winPointText);
	serverNameText = _G.CTypeCast:cast_Text(serverNameText);
	serverNameBgImg = _G.CTypeCast:cast_ImageView(serverNameBgImg);
	bgImg = _G.CTypeCast:cast_ImageView(bgImg);

	local name = nameArry[_index];
	if(name == "") then
		name = "Chưa đặt tên";
	end
	nameText:setString(name);
	lvText:setString("Lv." .. lvArry[_index]);
	txImg:loadTexture(txArry[_index]);
	txKuangImg:loadTexture(txKuangArry[_index]);
	stepText:setString(stepNameArry[stepArry[_index]]);
	fightPowerText:setString(fightPowerArry[_index]);
	winPointText:setString(winPointArry[_index]);
	serverNameText:setString(serverNameArry[_index]);

	--部分ui特殊处理
	if(_index == 1) then  --第一名
		rankImg:setVisible(true);
		rankImg:loadTexture(rankId1);

		rankText:setVisible(false);

		rankBgImg:loadTexture(rankBgId1);
		rankBgImg:setVisible(true);

		nameBgImg:loadTexture(textNameBgId1);
		serverNameBgImg:loadTexture(textServerBgId1);

		bgImg:loadTexture(bgId1);
	elseif(_index == 2) then  --第二名
		rankImg:setVisible(true);
		rankImg:loadTexture(rankId2);

		rankText:setVisible(false);

		rankBgImg:loadTexture(rankBgId2);
		rankBgImg:setVisible(true);

		nameBgImg:loadTexture(textNameBgId2);
		serverNameBgImg:loadTexture(textServerBgId2);

		bgImg:loadTexture(bgId2);
	elseif(_index ==3) then  --第三名
		rankImg:setVisible(true);
		rankImg:loadTexture(rankId3);

		rankText:setVisible(false);

		rankBgImg:loadTexture(rankBgId3);
		rankBgImg:setVisible(true);

		nameBgImg:loadTexture(textNameBgId3);
		serverNameBgImg:loadTexture(textServerBgId3);

		bgImg:loadTexture(bgId3);
	else  --三名之后
		rankImg:setVisible(false);

		rankText:setVisible(true);
		rankText:setString(_index);

		rankBgImg:setVisible(false);

		nameBgImg:loadTexture(textNameBgId4);
		serverNameBgImg:loadTexture(textServerBgId4);

		bgImg:loadTexture(bgId4);
	end
end

function CustomTableViewCell_onTouch(_touchWidget, _index)
	_G.print("index: " .. _index);
	local name = _touchWidget:getName();
	_G.print("name" .. name);
	--TEST
	if(name == "Button_1") then
		_G.print("Congratuation!!!");
	elseif(name == "itemLayout") then
		_G.print("fuck");
		zqzs_phb_selectRank(_index);
	elseif(name == "Button_4") then
		_G.print("Button_4");
	end
end