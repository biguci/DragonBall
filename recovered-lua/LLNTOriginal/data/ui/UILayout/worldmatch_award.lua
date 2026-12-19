local awardList
local rootNode
local tabBtnTB = {}
local bgTB = {}
local leftbgTB = {}
local rightbgTB = {}
local namebgTB = {}

local scoreItemLayout --积分
local gradeItemLayout --段位

local Panel_score
local Panel_grade

local duan_name
local duan_icon
local txtrank
local txtmyscore
local curScore = 0 --当前积分
local curType = 1 --积分/段位


function init()
	rootNode = this:getLayout();
	
	local layer = _G.UIManager():getUIViewByName("Item_worldmatch_scoreAward"):getLayout():findChildByName("itemLayout");
	scoreItemLayout = _G.CTypeCast:cast_Layout(layer);

	local layer2 = _G.UIManager():getUIViewByName("Item_worldmatch_gradeAward"):getLayout():findChildByName("itemLayout");
	gradeItemLayout = _G.CTypeCast:cast_Layout(layer2);

	bgTB = {"41068", "41067"}
	leftbgTB = {"41070", "41069"}
	rightbgTB = {"41105", "41106"}
	namebgTB = {"40427", "40430"}

	for i=1,2 do
		tabBtnTB[i] = {}
		tabBtnTB[i].tabBtnTxt = _G.CTypeCast:findImageView(rootNode, "tabBtnTxt"..i);
		tabBtnTB[i].tabBtn = _G.CTypeCast:findButton(rootNode, "tabBtn_"..i);
	end
	
	awardList = _G.CTypeCast:findListView(rootNode, "award_list");
	Panel_score = _G.CTypeCast:findLayout(rootNode, "Panel_score");
	Panel_grade = _G.CTypeCast:findLayout(rootNode, "Panel_grade");

	duan_icon = _G.CTypeCast:findImageView(rootNode, "duan_icon");
	duan_name = _G.CTypeCast:findText(rootNode, "duan_name");
	duan_icon:setVisible(false)
	duan_name:setVisible(false)

	local duan_tips = _G.CTypeCast:findText(rootNode, "duan_tips");
	txtrank = _G.CTypeCast:findText(rootNode, "txtrank");

	local rankdsc = _G.CTypeCast:findText(rootNode, "rankdsc");
	local txtfafan = _G.CTypeCast:findText(rootNode, "txtfafan");
	local awarddsc1 = _G.CTypeCast:findText(rootNode, "awarddsc1");
	local awarddsc2 = _G.CTypeCast:findText(rootNode, "awarddsc2");
	local awarddsc3 = _G.CTypeCast:findText(rootNode, "awarddsc3");
	local txtcur = _G.CTypeCast:findText(rootNode, "txtcur");
	txtmyscore = _G.CTypeCast:findText(rootNode, "txtmyscore");
	local txtgetBtn = _G.CTypeCast:findText(rootNode, "btnOneKeyGetTxt");
	local btnOneKeyGet = _G.CTypeCast:findButton(rootNode, "btnOneKeyGet");
	local duandsc = _G.CTypeCast:findText(rootNode, "duandsc");
	 
	duandsc:setString(_G.TextManager():getText("worldmatch_lishizuigao"))
	duan_tips:setString(_G.TextManager():getText("worldmatch_duanweilingqu"))
	rankdsc:setString(_G.TextManager():getText("jbs3"))
	txtfafan:setString(_G.TextManager():getText("jbs4"))

	awarddsc1:setString(_G.TextManager():getText("worldmatch_awardtip1"))
	awarddsc2:setString(_G.TextManager():getText("worldmatch_awardtip2"))
	awarddsc3:setString(_G.TextManager():getText("worldmatch_awardtip3"))
	txtcur:setString(_G.TextManager():getText("jbs6"))

	txtgetBtn:setString(_G.TextManager():getText("yijianlingqu"))
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)
	if _ue == _G.UE_SHOW then
		onClickTabBtn(1)
		this:show();
	elseif _ue == _G.UE_HIDE then
		awardList:removeAllItems();
		awardList:jumpToTop();
		this:hide();
	end
end

function onLoadJson(_result, _jsonString)
	if(_jsonString == nil) then
		return;
	end
	_G.print("award jsonString:" .. _jsonString);
	local content = _G.cjson.decode(_jsonString);
	showAwardInfo(content)
end

function onClick(_sender)
	local name = _sender:getName();
	_G.print("name:  ", name)
	if _G.SuperTools():hasTag(name, "tabBtn") == true then 
		local index = _G.SuperTools():getNumByWidgetName(name, "_");
		onClickTabBtn(index)
		return;
	end

	if _G.SuperTools():hasTag(name, "awarditem") == true then 
		local index = _G.SuperTools():getNumByWidgetName(name, "_");
		local id = _sender:getUserString("id")
		_G.UIManager():FireEvent1s(_G.UE_SHOW, id, "tanchu_tips");
		return;
	end

	if name == "btnClose" then
		_G.UIManager():FireEvent1f(_G.UE_UPDATE, 2, "worldmatch_main");
		awardList:jumpToTop();
		awardList:removeAllItems();
		this:hide()
	elseif name == "btnOneKeyGet" then 
		_G.sendC2SCmd("championships:getIntegrationAwardOneKey")
	end
end

local tabBtnSelImg = {}
local tabBtnNorImg = {}
tabBtnSelImg[1] = "20194"
tabBtnSelImg[2] = "20253"
tabBtnNorImg[1] = "20193"
tabBtnNorImg[2] = "20254"
function onClickTabBtn(idx)
	Panel_score:setVisible(idx == 1)
	Panel_grade:setVisible(idx == 2)
	curType = idx
	if idx == 1 then
		_G.sendC2SCmd("championships:openIntegrationAward") --积分
	else
		_G.sendC2SCmd("championships:openDanAward") --段位
	end
	for k,v in _G.pairs(tabBtnTB) do
		if idx == k then
			v.tabBtn:setEnabled(false)
			v.tabBtnTxt:loadTexture(tabBtnSelImg[k]);
		else
			v.tabBtn:setEnabled(true)
			v.tabBtnTxt:loadTexture(tabBtnNorImg[k]);
		end
	end
end

function showAwardInfo(data)
	awardList:removeAllItems();
	awardList:jumpToTop();
	if data.type == 1 then  --积分奖励
		if data.myRank == -1 then
			txtrank:setString(_G.TextManager():getText("wdh_norank"));
		else
			txtrank:setString(data.myRank)
		end
		
		txtmyscore:setString(data.myIntegration)
		curScore = data.myIntegration
		
		local scoreAwardItemTB = {}
		for i=1,3 do
			scoreAwardItemTB[i] = {}
			scoreAwardItemTB[i].item = _G.CTypeCast:findImageView(rootNode, "awarditem_"..i);
			scoreAwardItemTB[i].item:setVisible(false)
			scoreAwardItemTB[i].item:setScale(0.6)
			scoreAwardItemTB[i].itemicon = _G.CTypeCast:findImageView(rootNode, "awarditemicon"..i);
			scoreAwardItemTB[i].itemkuan = _G.CTypeCast:findImageView(rootNode, "awarditemkuan"..i);
			scoreAwardItemTB[i].itemnum =  _G.CTypeCast:findTextBMFont(rootNode, "awarditemnum"..i);
		end
		--下方:发放奖励
		for k,v in _G.pairs(data.issueAward) do
			local Type = v["t"];
			local ItemId = v["id"];
			local start = v["s"];
			local num = v["v"];

			local itemBase;
			local photoId;
			local kuangIcon;
			local bgIcon;
			local name;

			if 0 == Type then  															--金币
				itemBase = _G.ItemTable():getItemById("8717");	
				ItemId = 8717
			elseif 1 == Type then 														--钻石
				itemBase = _G.ItemTable():getItemById("8719");
				ItemId = 8719
			elseif 4 == Type then 														--道具
				itemBase = _G.ItemTable():getItemById(ItemId);
			elseif 5 == Type then 														--英雄
				ItemId = num;
				local heroData = _G.HeroTable():getItemById(ItemId);
				name = heroData.name;
				photoId =  heroData.photoId;
				kuangIcon = _G.getPinjieColor(start);
				bgIcon = _G.getPinjieBackground(start);
				num = v["n"];
			elseif 8 == Type then 														--徽章
				itemBase = _G.ItemTable():getItemById("8721");
				ItemId = 8721;
			end
			
			if Type ~= 5 then 														--除了英雄类的其他统一处理
				photoId = itemBase.photoId;
				starLv = itemBase.startLv;
				kuangIcon = _G.getPinjieColor(starLv);
				bgIcon = _G.getPinjieBackground(starLv);
				scoreAwardItemTB[k].item:setUserString("id", _G.tonumber(ItemId));
			end
			
			scoreAwardItemTB[k].itemnum:setString("x".._G.num_length_ctrl(num))
			scoreAwardItemTB[k].item:setVisible(true)
			scoreAwardItemTB[k].item:loadTexture(bgIcon)
			scoreAwardItemTB[k].itemicon:loadTexture(photoId)
			scoreAwardItemTB[k].itemkuan:loadTexture(kuangIcon)
		end

		--已领取的放后面
		local awardsTB1 = {}  --未领取
		local awardsTB2 = {}  --已领取

		for k,v in _G.pairs(data.awards) do
			if v.get == 0 then
				_G.table.insert(awardsTB1, v)
			elseif v.get == 1 then
				_G.table.insert(awardsTB2, v)
			end
		end
		for k,v in _G.pairs(awardsTB2) do
			_G.table.insert(awardsTB1, v)
		end
		
		--滚动列表
		for k,v in _G.pairs(awardsTB1) do
			local newLayout = scoreItemLayout:clone();
			awardList:pushBackCustomItem(newLayout);

			--local mod = _G.math.mod(k, 2)

			local txtscoretip = _G.CTypeCast:findText(newLayout, "txtscoretip");
			local txtresult = _G.CTypeCast:findText(newLayout, "txtresult");
			local getBtn = _G.CTypeCast:findButton(newLayout, "getBtn");
			local txtscore = _G.CTypeCast:findText(newLayout, "txtscore");

			txtscoretip:setString(_G.TextManager():getText("qitian_score"))
			txtscore:setString(v.integration)
			getBtn:setUserString("id", v.id)
			if curScore >= v.integration then
				if v.get == 0 then   --0未领取，1已领取
					getBtn:setVisible(true)
					txtresult:setVisible(false)
				else
					getBtn:setVisible(false)
					txtresult:setVisible(true)
				 	txtresult:setString(_G.TextManager():getText("santianhaoli2"))
				end
			else
			 	getBtn:setVisible(false)
				txtresult:setVisible(true)
			 	txtresult:setString(_G.TextManager():getText("worldmatch_weiwangchen"))
			end 
			
			local awardItemTB = {}
			for i=1,3 do
				awardItemTB[i] = {}
				awardItemTB[i].item = _G.CTypeCast:findImageView(newLayout, "awarditem_"..i);
				awardItemTB[i].item:setVisible(false)
				awardItemTB[i].item:setScale(0.65)
				awardItemTB[i].itemicon = _G.CTypeCast:findImageView(newLayout, "itemicon"..i);
				awardItemTB[i].itemkuan = _G.CTypeCast:findImageView(newLayout, "itemkuan"..i);
				awardItemTB[i].itemnum =  _G.CTypeCast:findTextBMFont(newLayout, "itemnum"..i);
			end

			for k2,v2 in _G.pairs(v.award) do
				awardItemTB[k2].item:setVisible(true)

				local Type = v2["t"];
				local ItemId = v2["id"];
				local start = v2["s"];
				local num = v2["v"];

				local itemBase;
				local photoId;
				local kuangIcon;
				local bgIcon;
				local name;

				if 0 == Type then  															--金币
					itemBase = _G.ItemTable():getItemById("8717");	
					ItemId = "8717"
				elseif 1 == Type then 														--钻石
					itemBase = _G.ItemTable():getItemById("8719");
					ItemId = "8719"
				elseif 4 == Type then 														--道具
					itemBase = _G.ItemTable():getItemById(ItemId);
				elseif 5 == Type then 														--英雄
					ItemId = num;
					local heroData = _G.HeroTable():getItemById(ItemId);
					name = heroData.name;
					photoId =  heroData.photoId;
					kuangIcon = _G.getPinjieColor(start);
					bgIcon = _G.getPinjieBackground(start);
					num = v["n"];
				elseif 8 == Type then 														--徽章
					itemBase = _G.ItemTable():getItemById("8721");
					ItemId = "8721";
				end

				if Type ~= 5 then 														--除了英雄类的其他统一处理
					photoId = itemBase.photoId;
					starLv = itemBase.startLv;
					kuangIcon = _G.getPinjieColor(starLv);
					bgIcon = _G.getPinjieBackground(starLv);
					awardItemTB[k2].item:setUserString("id", _G.tonumber(ItemId));
				end

				awardItemTB[k2].itemnum:setString("x".._G.num_length_ctrl(num))
				awardItemTB[k2].item:setVisible(true)
				awardItemTB[k2].item:loadTexture(bgIcon)
				awardItemTB[k2].itemicon:loadTexture(photoId)
				awardItemTB[k2].itemkuan:loadTexture(kuangIcon)
			end
		end
		
	elseif data.type == 2 then --段位奖励
		duan_icon:setVisible(data.myHighestDan > 0)
		if data.myHighestDan > 0 then
			duan_icon:loadTexture(_G.worldMatchDuanIcon[data.myHighestDan])
		end
		duan_name:setVisible(true)
		duan_name:setString(data.myHighestDanName)

		--已领取的放后面
		local awardsTB1 = {}  --未领取
		local awardsTB2 = {}  --已领取

		for k,v in _G.pairs(data.awards) do
			if v.get == 0 then
				_G.table.insert(awardsTB1, v)
			elseif v.get == 1 then
				_G.table.insert(awardsTB2, v)
			end
		end
		for k,v in _G.pairs(awardsTB2) do
			_G.table.insert(awardsTB1, v)
		end
		
		for k,v in _G.pairs(awardsTB1) do
			local newLayout = gradeItemLayout:clone();
			awardList:pushBackCustomItem(newLayout);

			local duanIcon = _G.CTypeCast:findImageView(newLayout, "duanIcon")

			local txtgrade = _G.CTypeCast:findText(newLayout, "txtgrade");
			local txtranktip = _G.CTypeCast:findText(newLayout, "txtranktip");
			local txtresult = _G.CTypeCast:findText(newLayout, "txtresult");
			local getBtn = _G.CTypeCast:findButton(newLayout, "getBtn");
			getBtn:setUserString("id", v.id)

			txtranktip:setString(v.desc)
			txtgrade:setString(v.danName)
			duanIcon:loadTexture(_G.worldMatchDuanIcon[v.dan])

			if v.get == 0 then
				if data.myHighestDan >= v.dan then
					getBtn:setVisible(true)
					txtresult:setVisible(false)
				else
					getBtn:setVisible(false)
					txtresult:setVisible(true)
					txtresult:setString(_G.TextManager():getText("worldmatch_weiwangchen"))
				end
			else
				getBtn:setVisible(false)
				txtresult:setVisible(true)
				txtresult:setString(_G.TextManager():getText("santianhaoli2"))
			end

			local awardItemTB = {}
			for i=1,3 do
				awardItemTB[i] = {}
				awardItemTB[i].item = _G.CTypeCast:findImageView(newLayout, "awarditem_"..i);
				awardItemTB[i].itemicon = _G.CTypeCast:findImageView(newLayout, "itemicon"..i);
				awardItemTB[i].itemkuan = _G.CTypeCast:findImageView(newLayout, "itemkuan"..i);
				awardItemTB[i].itemnum = _G.CTypeCast:findTextBMFont(newLayout, "itemnum"..i);
				awardItemTB[i].item:setVisible(false)
				awardItemTB[i].item:setScale(0.7)
			end

			for k2,v2 in _G.pairs(v.award) do
				awardItemTB[k2].item:setVisible(true)

				local Type = v2["t"];
				local ItemId = v2["id"];
				local start = v2["s"];
				local num = v2["v"];

				local itemBase;
				local photoId;
				local kuangIcon;
				local bgIcon;
				local name;
				
				if 0 == Type then  															--金币
					itemBase = _G.ItemTable():getItemById("8717");	
					ItemId = "8717"
				elseif 1 == Type then 														--钻石
					itemBase = _G.ItemTable():getItemById("8719");
					ItemId = "8719"
				elseif 4 == Type then 														--道具
					itemBase = _G.ItemTable():getItemById(ItemId);
				elseif 5 == Type then 														--英雄
					ItemId = num;
					local heroData = _G.HeroTable():getItemById(ItemId);
					name = heroData.name;
					photoId =  heroData.photoId;
					kuangIcon = _G.getPinjieColor(start);
					bgIcon = _G.getPinjieBackground(start);
					num = v["n"];
				elseif 8 == Type then 														--徽章
					itemBase = _G.ItemTable():getItemById("8721");
					ItemId = "8721";
				end

				if Type ~= 5 then 														--除了英雄类的其他统一处理
					photoId = itemBase.photoId;
					starLv = itemBase.startLv;
					kuangIcon = _G.getPinjieColor(starLv);
					bgIcon = _G.getPinjieBackground(starLv);
					awardItemTB[k2].item:setUserString("id", _G.tonumber(ItemId));
				end
				
				awardItemTB[k2].itemnum:setString("x".._G.num_length_ctrl(num))
				awardItemTB[k2].item:setVisible(true)
				awardItemTB[k2].item:loadTexture(bgIcon)
				awardItemTB[k2].itemicon:loadTexture(photoId)
				awardItemTB[k2].itemkuan:loadTexture(kuangIcon)
			end
		end
	end
end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender )					--邮件点击事件
	local name = _touchSender:getName();
	_G.print("onTouch  name:", name);
	if name == "getBtn" then  --领取
		local id = _touchSender:getUserString("id");
		_G.print("-getBtn--id--", id)
		if curType == 1 then --积分
			_G.sendC2SCmd("championships:getIntegrationAward:"..id);
		else  --段位
			_G.sendC2SCmd("championships:getDanAward:"..id);
		end
	elseif _G.SuperTools():hasTag(name, "awarditem") then
		local index = _G.SuperTools():getNumByWidgetName(name, "_");
		local id = _touchSender:getUserString("id");
		_G.print("--awarditem-id--", id)
		_G.UIManager():FireEvent1s(_G.UE_SHOW, _G.tonumber(id), "tanchu_tips");
	end
end


