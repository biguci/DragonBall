local honourBtn_redpoint
local awardBtn_redpoint
local recordBtn_redpoint
local embattleBtn_redpoint
local myDuanIcon

local layoutTB = {}
local txtmyrank_num
local txtgold
local txtlefttimes_num
local txtname
local curMatchMode = 1  --赛季模式：（1禁用，2增强，3削弱）
local txtmode
local buzhenRedShow = 0
local leftChallengeTimes, maxChallenge = 5, 5
function init()
	local rootNode = this:getLayout();
	
	for i=1,4 do
		layoutTB[i] = {}
		layoutTB[i].spineLayout = _G.CTypeCast:findLayout(rootNode, "spineLayout_"..i);
		layoutTB[i].descbg = _G.CTypeCast:findImageView(rootNode, "descbg"..i);
		layoutTB[i].targetNum = _G.CTypeCast:findTextBMFont(rootNode, "txttarget_num"..i);
		--layoutTB[i].headkuan = _G.CTypeCast:findImageView(rootNode, "headkuan"..i);
		--layoutTB[i].headicon = _G.CTypeCast:findImageView(rootNode, "headicon"..i);
		--layoutTB[i].headlv = _G.CTypeCast:findText(rootNode, "headlv"..i);
		layoutTB[i].headname = _G.CTypeCast:findText(rootNode, "headname"..i);
		layoutTB[i].PanelSpine = _G.CTypeCast:findLayout(rootNode, "Panel_spine"..i);
		layoutTB[i].txtdesc = _G.CTypeCast:findText(rootNode, "txtdesc"..i);
		layoutTB[i].duanIcon = _G.CTypeCast:findImageView(rootNode, "duanIcon"..i);
		layoutTB[i].btngo = _G.CTypeCast:findButton(rootNode, "btngo_"..i);

		layoutTB[i].PanelSpine:setPositionXY(100, 63.09)
		
		--txttarget = _G.CTypeCast:findText(rootNode, "txttarget"..i);
		--txttarget:setString(_G.TextManager():getText("jbs17"));
	end
		
	local txtlefttimes = _G.CTypeCast:findText(rootNode, "txtlefttimes");
	local txtmyrank = _G.CTypeCast:findText(rootNode, "txtmyrank");
	txtmode = _G.CTypeCast:findText(rootNode, "txtmode");
	txtname = _G.CTypeCast:findText(rootNode, "txtname");

	txtmyrank_num = _G.CTypeCast:findText(rootNode, "txtmyrank_num");
	txtgold = _G.CTypeCast:findText(rootNode, "txtgold");
	txtlefttimes_num = _G.CTypeCast:findText(rootNode, "txtlefttimes_num");

	honourBtn_redpoint = _G.CTypeCast:findImageView(rootNode, "honourBtn_redpoint");
	awardBtn_redpoint = _G.CTypeCast:findImageView(rootNode, "awardBtn_redpoint");
	recordBtn_redpoint = _G.CTypeCast:findImageView(rootNode, "recordBtn_redpoint");
	embattleBtn_redpoint = _G.CTypeCast:findImageView(rootNode, "embattleBtn_redpoint");

	myDuanIcon = _G.CTypeCast:findImageView(rootNode, "myDuanIcon");

	txtlefttimes:setString(_G.TextManager():getText("jbs22"))
	
	txtmyrank:setString(_G.TextManager():getText("my_rank"))

	local rewardExplain_txt = _G.CTypeCast:findText(rootNode, "rewardExplain_txt");
	rewardExplain_txt:setString(_G.TextManager():getText("worldmatch_rewardExplainBtnTxt"))
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)
	if _ue == _G.UE_SHOW then
		for i=1,4 do
			layoutTB[i].descbg:setVisible(false)
		end
		_G.sendC2SCmd("championships:openUi")
	elseif _ue == _G.UE_UPDATE then
		if _arg0 == 2 then  --请求红点
			_G.sendC2SCmd("championships:redPointByType")  
		end
	elseif _ue == _G.UE_HIDE then
		this:hide();
	end
end

function onLoadJson(_result, _jsonString)
	if(_jsonString == nil) then
		return;
	end
	_G.print("worldmatch_main jsonString:" .. _jsonString);
	local content = _G.cjson.decode(_jsonString);
	initData(content)
	this:show();
end

function initData(data)
	if data.t == 0 then
		if data.myRank == -1 then
			txtmyrank_num:setString(_G.TextManager():getText("wdh_norank"));
		else
			txtmyrank_num:setString(data.myRank)
		end
		myDuanIcon:setVisible(data.dan > 0)
		if data.dan > 0 then
			myDuanIcon:loadTexture(_G.worldMatchDuanIcon[data.dan])
		end
		
		--1强者禁封  2天选之子  3天遣之人  
		curMatchMode = data.patternType
		if curMatchMode == _G.WORLDMACTH_QIANGMODE then 	--1强ban
			txtmode:setString(_G.TextManager():getText("jbs20"))
		elseif curMatchMode == _G.WORLDMACTH_INCMODE then 	--2增强
			txtmode:setString(_G.TextManager():getText("jbs19"))
		elseif curMatchMode == _G.WORLDMACTH_PICKMODE then  --3pick
			txtmode:setString(_G.TextManager():getText("jbs18"))
		end
		
		leftChallengeTimes, maxChallenge = data.allCount - data.leftCount, data.allCount
		txtname:setString(data.seasonName)
		txtgold:setString(data.rmb)
		txtlefttimes_num:setString(leftChallengeTimes.."/"..maxChallenge)
	elseif data.t == 1 then
		for k,v in _G.pairs(data.pkList) do
			layoutTB[k].targetNum:setString(v.rank)
			--layoutTB[k].headkuan:loadTexture(v.iconFrame)
			--layoutTB[k].headicon:loadTexture(v.icon)
			--layoutTB[k].headlv:setString("lv"..v.lv)
			layoutTB[k].headname:setString(v.name)
			layoutTB[k].spineLayout:setUserString("heroid", v.uuid)
			layoutTB[k].spineLayout:setUserString("playerName", v.name)
			layoutTB[k].spineLayout:setUserString("playerIcon", v.icon)
			layoutTB[k].spineLayout:setUserString("playerIconKuang", v.iconFrame)
			layoutTB[k].spineLayout:setUserString("playerLv", ""..v.lv)
			
			layoutTB[k].btngo:setUserString("heroid", v.uuid)
			layoutTB[k].btngo:setUserString("playerName", v.name)
			layoutTB[k].btngo:setUserString("playerIcon", v.icon)
			layoutTB[k].btngo:setUserString("playerLv", ""..v.lv)
			layoutTB[k].btngo:setUserString("playerIconKuang", v.iconFrame)
			layoutTB[k].duanIcon:setVisible(v.dan > 0)
			if v.dan > 0 then
				layoutTB[k].duanIcon:loadTexture(_G.worldMatchDuanIcon[v.dan])
			end

			layoutTB[k].txtdesc:setString(v.declaration)
			layoutTB[k].descbg:setVisible(v.declaration ~= "")
			local spineId = _G.HeroTable():getItemById(v.firstHero).animationId;
			_G.SuperTools():removeAllSpine(layoutTB[k].PanelSpine);
			_G.SuperTools():displaySpine(layoutTB[k].PanelSpine, spineId, "idle", 0.8, _G.SPINE_SHOW_WORLDMATCH_OPPONENT,true);
		end
	elseif data.t == 2 then
		--1红点，0没有
		honourBtn_redpoint:setVisible(data.like == 1)
		awardBtn_redpoint:setVisible(data.award == 1)
		recordBtn_redpoint:setVisible(data.pkLog == 1)
		embattleBtn_redpoint:setVisible(data.formation == 1)
		buzhenRedShow = data.formation
	elseif data.t == 3 then  --刷新挑战次数和钻石
		leftChallengeTimes, maxChallenge = data.allCount - data.leftCount, data.allCount
		txtgold:setString(data.rmb)
		txtlefttimes_num:setString(leftChallengeTimes.."/"..maxChallenge)
	end
end

function onClick(_sender)
	local name = _sender:getName();
	if _G.SuperTools():hasTag(name, "btngo") then  
		if leftChallengeTimes < 1 then
			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("worldmatch_notimes"), "", "", "tanchukuang");
			return
		end 
		local index = _G.SuperTools():getNumByWidgetName(name, "_");
		
		--进入战斗
		_G.battle_setFightType(14);
		_G.UIManager():addFightHideUI("worldmatch_main");
		_G.UIManager():addFightHideUI("main");
		--_G.sendC2SCmd("championships:fightTest:1:3_2_4_2_2_1")
		local uuid = _sender:getUserString("heroid")
		_G.Worldmatch_emeny_info.headIcon = _sender:getUserString("playerIcon")
		_G.Worldmatch_emeny_info.name = _sender:getUserString("playerName")
		_G.Worldmatch_emeny_info.iconKuang = _sender:getUserString("playerIconKuang")
		_G.Worldmatch_emeny_info.lv = _sender:getUserString("playerLv")
		
		--_G.print("championships:fight:"..uuid)
		_G.sendC2SCmd("championships:fight:"..uuid)
		_G.SuperTools():setDelayTimeForBtn(_sender)
		return
	end

	if _G.SuperTools():hasTag(name, "spineLayout") then  
		local index = _G.SuperTools():getNumByWidgetName(name, "_");
		local uuid = _sender:getUserString("heroid")
		--worldmatch_opponentinfo 里面也可以挑战 这里保存对手的信息
		_G.Worldmatch_emeny_info.headIcon = _sender:getUserString("playerIcon")
		_G.Worldmatch_emeny_info.name = _sender:getUserString("playerName")
		_G.Worldmatch_emeny_info.iconKuang = _sender:getUserString("playerIconKuang")
		_G.Worldmatch_emeny_info.lv = _sender:getUserString("playerLv")
		
		_G.UIManager():FireEvent1s(_G.UE_SHOW, uuid, "worldmatch_opponentinfo");
	end
	
	if name == "btnhelp" then
		_G.UIManager():FireEvent1s(_G.UE_SHOW, "worldmatch", "tanchu_zuiqiangwangzhe_guizeshuoming");
	elseif name == "btn_close" then
		_G.UIManager():FireEvent(_G.UE_SHOW, "main");
		this:hide()
	elseif name == "honourBtn" then
		_G.UIManager():FireEvent(_G.UE_SHOW, "worldmatch_honour");
	elseif name == "awardBtn" then
		_G.UIManager():FireEvent(_G.UE_SHOW, "worldmatch_award");
	elseif name == "recordBtn" then
		_G.UIManager():FireEvent(_G.UE_SHOW, "worldmatch_fight_record");
	elseif name == "embattleBtn" then
		_G.UIManager():FireEvent1f(_G.UE_SHOW, buzhenRedShow, "worldmatch_embattle");
	elseif name == "freshBtn" then
		_G.sendC2SCmd("championships:sendMatchPkList")
	elseif name == "modeBtn" then
		_G.UIManager():FireEvent1s(_G.UE_SHOW, curMatchMode, "worldmatch_mode");
	elseif name == "btnadd_times" then
		if leftChallengeTimes == maxChallenge then
			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("worldmatch_buyfull"), "", "", "tanchukuang");
			return
		else
			_G.sendC2SCmd("championships:reqBuyAttCount")
		end
	elseif name == "btnadd_gold" then
		_G.UIManager():getUIViewByName("chongzhi"):setUserString("SrcUIName", this:getName());
		_G.UIManager():FireEvent(_G.UE_SHOW, "chongzhi");
	elseif name == "rewardExplainBtn" then
		_G.UIManager():FireEvent1s(_G.UE_SHOW, "worldmatch_rewardExplain","tanchu_wudaohui_jiangli_yulan");
	end
end
