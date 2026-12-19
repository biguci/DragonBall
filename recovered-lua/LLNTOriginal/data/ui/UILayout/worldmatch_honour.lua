--[[
	荣耀
--]]
local rootNode
local tabBtnTB = {}
local rankList
local Panel_rank
local Panel_star
local rankItemLayout
local txtrank
local txtstarpower
local txtrankpower
local starspineLayout

local duanIcon
local duanname
local union_name
local dianzanBtntxt
local curClickStarBtn = 1
local laybtn_sel
local dianzanBtn
local rank_bg
local union_bg
local announcebg
local txtannounce

local itemWidgetTB = {}
local starData = {}  --名人堂数据
local layWidgetTB = {}

function init()
	rootNode = this:getLayout();
	itemWidgetTB.bg = {"41067", "41068"}
	itemWidgetTB.left = {"41069", "41070"}
	itemWidgetTB.right = {"41106", "41105"}
	itemWidgetTB.bg2 = {"40112", "40113"}

	local layer = _G.UIManager():getUIViewByName("Item_worldmatch_honour_rank"):getLayout():findChildByName("itemLayout");
	rankItemLayout = _G.CTypeCast:cast_Layout(layer);

	for i=1,2 do
		tabBtnTB[i] = {}
		tabBtnTB[i].tabBtnTxt = _G.CTypeCast:findImageView(rootNode, "tabBtnTxt"..i);
		tabBtnTB[i].tabBtn = _G.CTypeCast:findButton(rootNode, "tabBtn_"..i);
	end

	rankList = _G.CTypeCast:findListView(rootNode, "rank_list");
	Panel_rank = _G.CTypeCast:findLayout(rootNode, "Panel_rank");
	Panel_star = _G.CTypeCast:findLayout(rootNode, "Panel_star");
	starspineLayout = _G.CTypeCast:findLayout(rootNode, "starspine_layout");

	txtannounce = _G.CTypeCast:findText(rootNode, "txt_announce");
	txtrank = _G.CTypeCast:findText(rootNode, "txtrank");
	txtstarpower = _G.CTypeCast:findText(rootNode, "txtstarpower");
	txtrankpower = _G.CTypeCast:findText(rootNode, "txtrankpower");

	laybtn_sel = _G.CTypeCast:findImageView(rootNode, "laybtn_sel");
	announcebg = _G.CTypeCast:findImageView(rootNode, "announcebg");
	duanIcon = _G.CTypeCast:findImageView(rootNode, "duanIcon");
	duanname = _G.CTypeCast:findText(rootNode, "duanname");
	union_name = _G.CTypeCast:findText(rootNode, "union_name");

	duanIcon:setVisible(false)
	laybtn_sel:setVisible(false)
	announcebg:setVisible(false)
	local txtstartitle1 = _G.CTypeCast:findText(rootNode, "txtstartitle1");
	local txtstartitle2 = _G.CTypeCast:findText(rootNode, "txtstartitle2");
	local txtstartitle3 = _G.CTypeCast:findText(rootNode, "txtstartitle3");
	local txtstartitle4 = _G.CTypeCast:findText(rootNode, "txtstartitle4");

	txtstartitle1:setString(_G.TextManager():getText("jbs14"))
	txtstartitle2:setString(_G.TextManager():getText("jbs15"))
	txtstartitle3:setString(_G.TextManager():getText("fuwuqititleName"))
	txtstartitle4:setString(_G.TextManager():getText("zhujiemian_zuiqiangwangzhemrt_dianzan_txt"))
	
	dianzanBtntxt = _G.CTypeCast:findText(rootNode, "dianzanBtntxt");
	local detailBtntxt = _G.CTypeCast:findText(rootNode, "detailBtntxt");
	local detailBtn = _G.CTypeCast:findButton(rootNode, "detailBtn");
	detailBtn:setVisible(false)

	detailBtntxt:setString(_G.TextManager():getText("look_detail"))

	local txtstartip = _G.CTypeCast:findText(rootNode, "txtstartip");
	local txtranktip = _G.CTypeCast:findText(rootNode, "txtranktip");
	local txt1 = _G.CTypeCast:findText(rootNode, "txt1");
	local txt3 = _G.CTypeCast:findText(rootNode, "txt3");
	txt1:setString(_G.TextManager():getText("rank2"))
	txt3:setString(_G.TextManager():getText("power"))
	txtranktip:setString(_G.TextManager():getText("worldmatch_updatetip"))
	txtstartip:setString(_G.TextManager():getText("worldmatch_updatetip2"))
	dianzanBtn = _G.CTypeCast:findButton(rootNode, "dianzanBtn");
	union_bg = _G.CTypeCast:findImageView(rootNode, "union_bg");
	rank_bg = _G.CTypeCast:findImageView(rootNode, "rank_bg");
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)
	if _ue == _G.UE_SHOW then
		onClickTabBtn(1)
		this:show();
	elseif _ue == _G.UE_HIDE then
		this:hide();
	end
end

function onLoadJson(_result, _jsonString)
	if(_jsonString == nil) then
		return;
	end
	_G.print("honour jsonString:" .. _jsonString);
	local content = _G.cjson.decode(_jsonString);
	if content.type == 1 then --名人堂
		starData = content
		showStarInfo(content)
	else
		--排行榜
		if content.rank == -1 then
			txtrank:setString(_G.TextManager():getText("wdh_norank"))
		else
			txtrank:setString(content.rank)
		end
		if _G.tonumber(content.gsPoint) < 0 then
			txtrankpower:setString("0")
		else
			txtrankpower:setString(content.gsPoint)
		end
		
		duanIcon:setVisible(content.dan ~= -1)
		if content.dan ~= -1 then
			duanIcon:loadTexture(content.danIcon)
		end	
		duanname:setString(content.danName)
		showRankList(content.ranks)
	end
end

function onClick(_sender)
	local name = _sender:getName();

	if _G.SuperTools():hasTag(name, "tabBtn") == true then 
		local index = _G.SuperTools():getNumByWidgetName(name, "_");
		onClickTabBtn(index)
		return
	end

	if _G.SuperTools():hasTag(name, "laybtn") == true then 
		local index = _G.SuperTools():getNumByWidgetName(name, "_");
		curClickStarBtn = index
		freshRightInfo(index)
		return
	end

	if name == "btnclose" then
		_G.UIManager():FireEvent1f(_G.UE_UPDATE, 2, "worldmatch_main");
		this:hide()
	elseif name == "dianzanBtn" then
		local idx = layWidgetTB[curClickStarBtn].layBtn:getUserString("seasonNum");
		idx = _G.tonumber(idx)
		local data = starData.history[idx]
		_G.sendC2SCmd("championships:giveLike:"..data.uuid..":"..data.season..":"..data.name)
	elseif name == "detailBtn" then


	end
end

function freshRightInfo(_index)
	if #starData.history < 1 then return end
	local data = starData.history[_index]
	laybtn_sel:setVisible(true)
	laybtn_sel:setPositionXY(-0.12, layWidgetTB[_index].layBtn:getPosition().y)
	
	if data.tongName == "" then
		union_name:setString(_G.TextManager():getText("worldmatch_wulianmeng"))
	else
		union_name:setString(data.tongName)
	end

	announcebg:setVisible(data.declaration ~= "")
	if data.declaration ~= "" then
		txtannounce:setString(data.declaration)
	end
		
	if data.gsPoint == -1 then
		txtstarpower:setString(_G.TextManager():getText("wdh_norank"));
	else
		txtstarpower:setString(data.gsPoint)
	end
	
	if starData.myId == data.uuid then
		dianzanBtntxt:setString(_G.TextManager():getText("worldmatch_zilian"))
	else
		dianzanBtntxt:setString(_G.TextManager():getText("zhujiemian_zuiqiangwangzhemrt_dianzan_txt"))
	end
	
	_G.SuperTools():removeAllSpine(starspineLayout);
	if data.firstHero ~= -1 then  
		local spineId = _G.HeroTable():getItemById(data.firstHero).animationId;
		_G.SuperTools():displaySpine(starspineLayout, spineId, "idle", 0.9, _G.SPINE_SHOW_WORLDMATCH_STAR,true);
	end
end

local tabBtnSelImg = {}
local tabBtnNorImg = {}
tabBtnSelImg[1] = "20200"
tabBtnSelImg[2] = "20242"
tabBtnNorImg[1] = "20199"
tabBtnNorImg[2] = "20241"
function onClickTabBtn(idx)
	if idx == 1 then
		Panel_star:setVisible(true)
		Panel_rank:setVisible(false)
		_G.sendC2SCmd("championships:hallOfFame")  --名人堂
	else
		--排行榜
		rankList:removeAllItems();
		rankList:jumpToTop();
		Panel_rank:setVisible(true)
		Panel_star:setVisible(false)
		_G.sendC2SCmd("championships:rankList") 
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

function showStarInfo(data)
	for i=1,4 do
		layWidgetTB[i] = {}
		layWidgetTB[i].layBtn = _G.CTypeCast:findLayout(rootNode, "laybtn_"..i);
		layWidgetTB[i].layBtn:setVisible(false)
	end
	txtstarpower:setString("0")
	
	local isLike = data.isLike
	--0 未点赞 1 以点赞
	if isLike == 0 then
		dianzanBtn:setColor(_G.Color3B.WHITE)
	else
		dianzanBtn:setColor(_G.Color3B.GRAY)
	end
	
	if #data.history == 0 then
		dianzanBtn:setVisible(false)
		union_bg:setVisible(false)
		rank_bg:setVisible(false)
		return
	end
	dianzanBtn:setVisible(true)
	rank_bg:setVisible(true)
	union_bg:setVisible(true)
	
	--右边默认显示第1个赛季的数据
	freshRightInfo(1)

	for k,v in _G.pairs(data.history) do
		layWidgetTB[k].layBtn:setVisible(true)
		layWidgetTB[k].layBtn:setUserString("seasonNum", v.season)
		local gamename = _G.CTypeCast:findText(rootNode, "gamename"..k);
		local pname = _G.CTypeCast:findText(rootNode, "pname"..k);
		local sername = _G.CTypeCast:findText(rootNode, "sername"..k);
		local zannum = _G.CTypeCast:findText(rootNode, "zannum"..k);

		gamename:setString(v.seasonName)
		pname:setString(v.name)
		sername:setString(v.serverName)
		zannum:setString(v.like)
	end

end

function showRankList(data)
	_G.table.sort(data,function(a,b) return a.rank < b.rank end)

	for k,v in _G.pairs(data) do
		local newLayout = rankItemLayout:clone();
		rankList:pushBackCustomItem(newLayout);	
		newLayout:setUserString("rank", v.rank);

		local bg = _G.CTypeCast:findImageView(newLayout, "bg");
		local nameBg = _G.CTypeCast:findImageView(newLayout, "nameBg");
		local serverBg = _G.CTypeCast:findImageView(newLayout, "serverBg");

		local pangming_img = _G.CTypeCast:findImageView(newLayout, "pangming_img");
		pangming = _G.CTypeCast:findTextBMFont(newLayout, "pangming");
		pangming:setString(v.rank)
		pangming:setVisible(k > 3)
		pangming_img:setVisible(k < 4)
		
		bg:loadTexture("10063")
		nameBg:loadTexture("10133")
		serverBg:loadTexture("10068")
		if k == 1 then
			pangming_img:loadTexture(8136)
			bg:loadTexture("10137")
			nameBg:loadTexture("10167")
			serverBg:loadTexture("10143")
		elseif k == 2 then
			pangming_img:loadTexture(8137)
			bg:loadTexture("10138")
			nameBg:loadTexture("10166")
			serverBg:loadTexture("10144")
		elseif k == 3 then
			pangming_img:loadTexture(8138)
			bg:loadTexture("10139")
			nameBg:loadTexture("10165")
			serverBg:loadTexture("10145")
		end

		local headkuan = _G.CTypeCast:findImageView(newLayout, "headkuan");
		local head = _G.CTypeCast:findImageView(newLayout, "head");
		local txtname = _G.CTypeCast:findText(newLayout, "txtname");
		local txtpower = _G.CTypeCast:findText(newLayout, "txtpower");
		local txtduanname = _G.CTypeCast:findText(newLayout, "txtduanname");
		local servername = _G.CTypeCast:findText(newLayout, "servername");
		local txtlv = _G.CTypeCast:findText(newLayout, "txtlv");

		_G.Print("v.icon : "..v.icon)
		headkuan:loadTexture(v.iconFrame)
		head:loadTexture(v.icon)
		txtname:setString(v.name)
		txtpower:setString(v.gsPoint)
		txtduanname:setString(v.danName)
		servername:setString(v.serverName)
		txtlv:setString("lv"..v.lv)
	end
end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender )					--邮件点击事件
	local name = _sender:getName();
	local _curId = rankList:getItem(_curIndex);
	local rank = _curId:getUserString("rank");
	if (name == "rank_list") then
		_G.UIManager():FireEvent1f(_G.UE_SHOW, rank, "tanchu_worldmatch_honourItemDetail");
	end
end
