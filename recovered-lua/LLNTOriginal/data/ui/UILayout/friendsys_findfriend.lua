local rootNode
local randItem = {} --随机推荐的玩家
local memberItem = {} --队伍
local find_headkuan
local find_head
local find_lv
local find_vip
local find_name
local find_power
local find_union_name
local find_union_lv
local find_union_num
local find_union_power
local txt_zannum
local txt_totalzannum
local conditionlayout = {}
local isClickChoosebtn1, isClickChoosebtn2, isClickChoosebtn3 = false,false,false
local tb_txtchoosebtn = {}
local TextField_input = nil
local resultTextField_input  = nil
local filterNum = 3 --过滤选项个数
local findFriendItem
local findresult_list
local txtchoose = {}
local findLayout
local findresultLayout 
local tbFindResultItem = {}
local btnDownImg
local btnUpImg
local btnStatusImg = {}
local teamInfo = {}
local chooseBtnType1 = 0
local chooseBtnType2 = 0
local chooseBtnType3 = 0
local findResultUid = 0
local txtno
local txtnofind
local txtChooseOne = {}

function init()
	rootNode = this:getLayout();
	local layer = _G.UIManager():getUIViewByName("Item_friendsys_findfriend"):getLayout():findChildByName("itemLayout");
	findFriendItem = _G.CTypeCast:cast_Layout(layer);
	
	tb_txtchoosebtn = {}
	tb_txtchoosebtn[1]={[1] = _G.TextManager():getText("friends_tips19"), 
					[2] = _G.TextManager():getText("friends_tips22"), 
					[3] = _G.TextManager():getText("friends_tips23"), 
					[4] = _G.TextManager():getText("friends_tips24")
				}
					
	tb_txtchoosebtn[2]={[1] = _G.TextManager():getText("friends_tips20"), 
					[2] = _G.TextManager():getText("friends_tips25"), 
					[3] = _G.TextManager():getText("friends_tips26")
				}
	
	tb_txtchoosebtn[3]={[1] = _G.TextManager():getText("friends_tips21"), 
					[2] = _G.TextManager():getText("friends_tips27"), 
					[3] = _G.TextManager():getText("friends_tips28")
				}

	btnDownImg, btnUpImg = "1034", "1027";

	for i=1,filterNum do
		conditionlayout[i] = _G.CTypeCast:findLayout(rootNode, "conditionlayout_"..i);
		conditionlayout[i]:setVisible(false);

		txtchoose[i] = _G.CTypeCast:findText(rootNode, "txtchoosebtn_"..i);
		
		btnStatusImg[i] = _G.CTypeCast:findImageView(rootNode, "choosebtnstatus_"..i);
		btnStatusImg[i]:loadTexture(btnDownImg);
	end

	for k,v in _G.pairs(tb_txtchoosebtn) do
		for k1,v1 in _G.pairs(v) do
			if k1 > 1 then
				local txt = _G.CTypeCast:findText(rootNode, "txtchoose"..k.."_"..k1 - 1);
				txt:setString(v1);
			end
		end
	end

	TextField_input = _G.CTypeCast:findTextField(rootNode, "TextField_input");
	resultTextField_input = _G.CTypeCast:findTextField(rootNode, "resultTextField_input");

	findresult_list = _G.CTypeCast:findListView(rootNode, "findresult_list");
	findLayout = _G.CTypeCast:findLayout(rootNode, "findLayout");
	findresultLayout = _G.CTypeCast:findLayout(rootNode, "findresultLayout");

	local txttodayzan = _G.CTypeCast:findText(rootNode, "txttodayzan");
	local txttotalzan = _G.CTypeCast:findText(rootNode, "txttotalzan");
	local txtadd = _G.CTypeCast:findText(rootNode, "txtadd");
	local txttibu = _G.CTypeCast:findText(rootNode, "txttibu");
	local txtteam = _G.CTypeCast:findText(rootNode, "txtteam");
	local txttitle1 = _G.CTypeCast:findText(rootNode, "txttitle1");
	local txttitle2 = _G.CTypeCast:findText(rootNode, "txttitle2");
	txtno = _G.CTypeCast:findText(rootNode, "txtno");
	txtnofind = _G.CTypeCast:findText(rootNode, "txtnofind");
	txtnofind:setVisible(false)
	local result_txtfind = _G.CTypeCast:findText(rootNode, "result_txtfind");
	local txtfind = _G.CTypeCast:findText(rootNode, "txtfind");
	local txtshuaixuan = _G.CTypeCast:findText(rootNode, "txtshuaixuan");
	local txt_filter = _G.CTypeCast:findText(rootNode, "txt_filter");
	local txt_filter1 = _G.CTypeCast:findText(rootNode, "txt_filter1");

	txttodayzan:setString(_G.TextManager():getText("huozan1"));
	txttotalzan:setString(_G.TextManager():getText("huozan2"));
	txtadd:setString(_G.TextManager():getText("joinhaoyou"));
	txttibu:setString(_G.TextManager():getText("tibuwei"));
	txtteam:setString(_G.TextManager():getText("test_tips"));
	txtno:setString(_G.TextManager():getText("zanwu"));
	txtnofind:setString(_G.TextManager():getText("haoyoushaixuanwujieguo"));
	txttitle1:setString(_G.TextManager():getText("xinggexitong_tips32"));
	txttitle2:setString(_G.TextManager():getText("xinggexitong_tips33"));
	result_txtfind:setString(_G.TextManager():getText("haoyouchazhao"));
	txtfind:setString(_G.TextManager():getText("haoyouchazhao"));
	txtshuaixuan:setString(_G.TextManager():getText("shaixuanxuanze"));
	txt_filter:setString(_G.TextManager():getText("kaishishaixuan"));
	txt_filter1:setString(_G.TextManager():getText("lijichongzhi"));

	showLastChoose();
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)
	if _ue == _G.UE_SHOW then
		findLayout:setVisible(true);
		findresultLayout:setVisible(false);
		TextField_input:setString("")
		resultTextField_input:setString("")
		this:show();
		_G.sendC2SCmd("friend:openSearchUi:0");
	elseif _ue == _G.UE_HIDE then
		this:hide();
	end
end

function onLoadJson(_result, _jsonString)
	if(_jsonString == nil) then
		return;
	end
	_G.print("--- findfriend  _jsonString: ".._jsonString);
	local data = _G.cjson.decode(_jsonString);
	findresult_list:setVisible(true)
	local findResultType = data.type;  --0:打开界面  1:根据名字ID搜索  2:根据条件筛选  3:随机一个玩家
	if findResultType == 0 then
		freshListResult(data);
	elseif findResultType == 1 then
		showFindResultInfo(data)
	elseif findResultType == 2 then
		if #data.friends < 1 then
			findresult_list:removeAllItems();
			findresult_list:setVisible(false)
			txtnofind:setVisible(true)
			return;
		end
		freshListResult(data);
	elseif findResultType == 3 then
		TextField_input:setString(data.name);
		resultTextField_input:setString(TextField_input:getString());
	end
end

function onClick(_sender)
	local name = _sender:getName();
	local index = _G.SuperTools():getNumByWidgetName(name, "_");
	if _G.SuperTools():hasTag(name, "btnadd") then  

	elseif _G.SuperTools():hasTag(name, "choosebtn") then
		if index == 1 then
			isClickChoosebtn1 = not isClickChoosebtn1;
			conditionlayout[1]:setVisible(isClickChoosebtn1);
			if isClickChoosebtn1 then
				btnStatusImg[index]:loadTexture(btnUpImg);
			else 
				btnStatusImg[index]:loadTexture(btnDownImg);
			end
		elseif index == 2 then
			isClickChoosebtn2 = not isClickChoosebtn2;
			conditionlayout[2]:setVisible(isClickChoosebtn2);
			if isClickChoosebtn2 then
				btnStatusImg[index]:loadTexture(btnUpImg);
			else 
				btnStatusImg[index]:loadTexture(btnDownImg);
			end
		elseif index == 3 then
			isClickChoosebtn3 = not isClickChoosebtn3;
			conditionlayout[3]:setVisible(isClickChoosebtn3);
			if isClickChoosebtn3 then
				btnStatusImg[index]:loadTexture(btnUpImg);
			else 
				btnStatusImg[index]:loadTexture(btnDownImg);
			end
		end
	elseif _G.SuperTools():hasTag(name, "btnchoose1") then  
		chooseBtnType1 = index;
		txtchoose[1]:setString(tb_txtchoosebtn[1][index+1]);
		isClickChoosebtn1 = not isClickChoosebtn1;
		conditionlayout[1]:setVisible(isClickChoosebtn1);
	elseif _G.SuperTools():hasTag(name, "btnchoose2") then 
		chooseBtnType2 = index;
		txtchoose[2]:setString(tb_txtchoosebtn[2][index+1]);
		isClickChoosebtn2 = not isClickChoosebtn2;
		conditionlayout[2]:setVisible(isClickChoosebtn2);
	elseif _G.SuperTools():hasTag(name, "btnchoose3") then 
		chooseBtnType3 = index;
		txtchoose[3]:setString(tb_txtchoosebtn[3][index+1]);
		isClickChoosebtn3 = not isClickChoosebtn3;
		conditionlayout[3]:setVisible(isClickChoosebtn3);
	end

	if name == "btn_find" then
		local message = TextField_input:getString();
		if _G.string.len(message) < 1 then
			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("friend_tips3"), "", "", "tanchukuang");
		else
			_G.sendC2SCmd("friend:openSearchUi:1:"..message);
		end
	elseif name == "btn_rand" or name == "result_btnrand" then
		_G.sendC2SCmd("friend:openSearchUi:3");
	elseif name == "btn_filter" then
		_G.print("---chooseBtnType------",chooseBtnType1,chooseBtnType2,chooseBtnType3)
		_G.sendC2SCmd("friend:openSearchUi:2:"..chooseBtnType1..":"..chooseBtnType2..":"..chooseBtnType3);
	elseif name == "btn_reset" then
		for i=1,filterNum do
			conditionlayout[i]:setVisible(false);
			txtchoose[i]:setString(tb_txtchoosebtn[i][1]);
		end
		chooseBtnType1, chooseBtnType2, chooseBtnType3 = 0, 0, 0;
	elseif name == "btn_resultadd" then
		_G.UIManager():FireEvent1s(_G.UE_SHOW, findResultUid, "friendsys_input_applyinfo");
	elseif name == "result_btnfind"then
		local message = resultTextField_input:getString();
		if _G.string.len(message) < 1 then
			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("friend_tips3"), "", "", "tanchukuang");
		else
			_G.sendC2SCmd("friend:openSearchUi:1:"..message);
		end
	end
end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	local name = _touchSender:getName();
	local uuid = _touchSender:getUserString("friendid")
	if name == "btn_add" then
		_G.UIManager():FireEvent1s(_G.UE_SHOW, uuid, "friendsys_input_applyinfo");
	end
end

function freshListResult(data)
	findresult_list:removeAllItems();
	findresult_list:jumpToTop();

	for k,v in _G.pairs(data.friends) do
		local needItem = nil;
		local row = (k-1) / 3;                                                        -- 行
		local col = _G.SuperTools():rem(k-1, 3);                                      -- 列
		if col == 0 then				
			local newLayout = _G.SuperTools():buildArrangeLayout(findFriendItem, 3, 6);
			findresult_list:pushBackCustomItem(newLayout);
			needItem = newLayout:getChildByName("0");
		else
			needItem = findresult_list:getItem(row):getChildByName(""..col);
			needItem:setVisible(true);
		end	

		local headkuan = _G.CTypeCast:findImageView(needItem, "headkuan");
		local headicon = _G.CTypeCast:findImageView(needItem, "headicon");
		local headlv = _G.CTypeCast:findText(needItem, "headlv");
		local headname = _G.CTypeCast:findText(needItem, "headname");
		local headpower = _G.CTypeCast:findText(needItem, "headpower");
		local txtadd = _G.CTypeCast:findText(needItem, "txtadd");
		local btnadd = _G.CTypeCast:findButton(needItem, "btn_add");
		local txtonlinetime = _G.CTypeCast:findText(needItem, "txtonlinetime");
		
		headkuan:setScale(0.6)
		headicon:setScale(0.8)

		headkuan:loadTexture(v.iconFrame);
		headicon:loadTexture(v.icon);
		headlv:setString("LV"..v.lv);
		headname:setString(v.name);
		headpower:setString(v.gsPoint);
		txtonlinetime:setString(v.offLineTime);
		txtadd:setString(_G.TextManager():getText("joinhaoyou"));
		
		btnadd:setUserString("friendid", v.uuid);
		btnadd:setUserString("friendname", v.name);
	end
end

--查找单人结果
function showFindResultInfo(data)
	findResultUid = data.uuid
	findLayout:setVisible(false);
	findresultLayout:setVisible(true);
	
	--查找结果的队伍信息
	for i=1,5 do
		teamInfo[i] = {}
		teamInfo[i].teamheadkuan = _G.CTypeCast:findImageView(rootNode, "teamheadkuan"..i);
		teamInfo[i].teamheadicon = _G.CTypeCast:findImageView(rootNode, "teamheadicon"..i);
		teamInfo[i].txtteampower = _G.CTypeCast:findText(rootNode, "txtteampower"..i);
		teamInfo[i].teamheadborder = _G.CTypeCast:findImageView(rootNode,"teamheadborder"..i)
		teamInfo[i].teamheadkuan:setVisible(false);
	end

	--local headpower = _G.CTypeCast:findText(rootNode,"headpower");
	local viplv = _G.CTypeCast:findTextBMFont(rootNode,"viplv");
	local unionname = _G.CTypeCast:findText(rootNode,"unionname");
	local unionlv = _G.CTypeCast:findText(rootNode,"unionlv");
	local unionnum = _G.CTypeCast:findText(rootNode,"unionnum");
	local headname = _G.CTypeCast:findText(rootNode, "result_headname");
	local headlv = _G.CTypeCast:findText(rootNode,"result_headlv");
	local headkuan = _G.CTypeCast:findImageView(rootNode,"result_headkuan");
	local headicon = _G.CTypeCast:findImageView(rootNode,"result_headicon");
	local txttodayzannum = _G.CTypeCast:findText(rootNode,"txttodayzannum");
	local txttotalzannum = _G.CTypeCast:findText(rootNode,"txttotalzannum");
	local powerLayout = _G.CTypeCast:findLayout(rootNode, "powerLayout");
	local unionbg = _G.CTypeCast:findImageView(rootNode,"unionbg");
	local result_headpower = _G.CTypeCast:findText(rootNode, "result_headpower");

	if data.tongLv == 0 then
		--没有联盟
		unionbg:setVisible(false);
		powerLayout:setPositionXY(-12, 50)
	else
		unionbg:setVisible(true);
		powerLayout:setPositionXY(-12, 75)
	end

	resultTextField_input:setString(TextField_input:getString());
	--headpower:setString(data.gsPoint);
	viplv:setString("VIP"..data.vipLv);
	unionname:setString(data.tongName);
	unionlv:setString("LV"..data.tongLv);
	unionnum:setString(data.tongMembers);
	headname:setString(data.name);
	headlv:setString("LV"..data.lv);
	headkuan:loadTexture(data.iconFrame)
	headicon:loadTexture(data.icon)
	txttodayzannum:setString(data.todayLike);
	txttotalzannum:setString(data.totalLike);
	result_headpower:setString(data.gsPoint)
	local count = 1
	for k,v in _G.pairs(data.heros) do
		teamInfo[count].teamheadkuan:setVisible(true);
		teamInfo[count].teamheadkuan:loadTexture(_G.itemBackgroundMap[v.star]);
		teamInfo[count].teamheadicon:loadTexture(v.heroPhoto);
		teamInfo[count].teamheadborder:loadTexture(_G.itemKuangMap[v.star])
		teamInfo[count].txtteampower:setString(v.gsPoint);
		count = count + 1;
	end

	txtno:setVisible(not teamInfo[5].teamheadkuan:isVisible())
end

function showLastChoose()
	_G.print("--showLastChoose---1,2,3-----",chooseBtnType1,chooseBtnType2,chooseBtnType3)
	if chooseBtnType1 == 0 and chooseBtnType2 == 0 and chooseBtnType3 == 0 then
		txtchoose[1]:setString(tb_txtchoosebtn[1][1]);
		txtchoose[2]:setString(tb_txtchoosebtn[2][1]);
		txtchoose[3]:setString(tb_txtchoosebtn[3][1]);
	else
		txtchoose[1]:setString(tb_txtchoosebtn[1][chooseBtnType1+1]);
		txtchoose[2]:setString(tb_txtchoosebtn[2][chooseBtnType2+1]);
		txtchoose[3]:setString(tb_txtchoosebtn[3][chooseBtnType3+1]);

		isClickChoosebtn1, isClickChoosebtn2, isClickChoosebtn3 = false,false,false
	end
end

