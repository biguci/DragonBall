local nanduArry = {};  --难度图标
local openArry = {};	--关卡开放图标
local guanqiaArry = {};
local mId = -1;
local leftCount = -1;
local mIsSkipFight = false;
local mSelectId = 0;
local jssgw_countPanel = nil;
local ndxz_skipFight = nil;
local tz_leftCount = nil;
local ndxz_skipText = nil;
local ndxz_skipCost = nil;

function init()
	local rootNode = this:getLayout();
	nanduArry = {};
	nanduArry[1] = _G.CTypeCast:findButton(rootNode, "nandu1");
	nanduArry[2] = _G.CTypeCast:findButton(rootNode, "nandu2");
	nanduArry[3] = _G.CTypeCast:findButton(rootNode, "nandu3");
	nanduArry[4] = _G.CTypeCast:findButton(rootNode, "nandu4");
	nanduArry[5] = _G.CTypeCast:findButton(rootNode, "nandu5");
	nanduArry[6] = _G.CTypeCast:findButton(rootNode, "nandu6");
	nanduArry[7] = _G.CTypeCast:findButton(rootNode, "nandu7");

	openArry = {};
	openArry[1] = _G.CTypeCast:findText(rootNode, "open_text1");
	openArry[2] = _G.CTypeCast:findText(rootNode, "open_text2");
	openArry[3] = _G.CTypeCast:findText(rootNode, "open_text3");
	openArry[4] = _G.CTypeCast:findText(rootNode, "open_text4");
	openArry[5] = _G.CTypeCast:findText(rootNode, "open_text5");
	openArry[6] = _G.CTypeCast:findText(rootNode, "open_text6");
	openArry[7] = _G.CTypeCast:findText(rootNode, "open_text7");

	tz_leftCount = _G.CTypeCast:findText(rootNode, "tz_leftCount");
	ndxz_skipText = _G.CTypeCast:findText(rootNode, "ndxz_skipText");
	ndxz_skipCost = _G.CTypeCast:findText(rootNode, "ndxz_skipCost");
	jssgw_countPanel = _G.CTypeCast:findLayout(rootNode, "jssgw_countPanel");
	ndxz_skipFight = _G.CTypeCast:findCheckBox(rootNode, "ndxz_skipFight");
	left_count_txt = _G.CTypeCast:findText(rootNode, "left_count_txt");
	skip_fight_txt = _G.CTypeCast:findText(rootNode, "skip_fight_txt");

	left_count_txt:setString(_G.TextManager():getText("challenge_count"))
	skip_fight_txt:setString(_G.TextManager():getText("skip_fight"))
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)
	if _ue == _G.UE_SHOW then
		--this:show();
		local id = _arg0;
		mSelectId = id;
		_G.sendC2SCmd("cwsk:openInstUi:" .. id);
	elseif _ue == _G.UE_HIDE then
		this:close();
	elseif _ue == _G.UE_RECEIVE_BROADCAST then
		
	elseif _ue == _G.UE_UPDATE then
		_G.sendC2SCmd("cwsk:openInstUi:" .. mSelectId);
		_G.print("cwsk:ndxz:update");
	end
	
end

function onLoadJson(_result, _jsonString)
_G.print("================jingshenshiguangwu nanduxuanze loadJson==========");
	if(_jsonString == nil) then
		return;
	end

	if(_G.Common:isEmpty(_jsonString)) then 
		return;
	end

	_G.print("jsonString:" .. _jsonString);
	local content = _G.cjson.decode(_jsonString);

	mId = content["id"];
	guanqiaArry = content["guans"];
	for i=1, #guanqiaArry do
		if(guanqiaArry[i]["isOpen"] == 1) then
			openArry[i]:setText(_G.TextManager():getText("jssgw_isopen"));
			nanduArry[i]:setColor(_G.Color3B.WHITE);
		else 
			local levelId = guanqiaArry[i]["guanId"];
			_G.print("levelId:" .. levelId);
			local levelData = _G.GuanKaLevelTable():getItemById(_G.tonumber(levelId));
			local openLevel = levelData.openLv;
			openArry[i]:setText(openLevel .. _G.TextManager():getText("jssgw_openlv"));
			nanduArry[i]:setColor(_G.Color3B.GRAY);
		end
	end

	--_G.UIManager():FireEvent(_G.UE_UPDATE, "fuben_jingshenshiguangwu");  --_G.UIManager():FireEvent1f(_G.UE_UPDATE, leftCount, "fuben_jingshenshiguangwu");  --仅更新上一级界面的剩余次数

	jssgw_countPanel:setVisible(false);

	--跳过战斗
	local vipLv = _G.UserManager():getVipLv();
	local str = "";
	mSkipCost = 20;
	if(vipLv <  3) then  
		str = "vip3" .. _G.TextManager():getText("jssgw_v3");
		mIsSkipFight = false;
	elseif(vipLv >=3 and vipLv < 5) then
		str = "vip5" .. _G.TextManager():getText("jssgw_v5");
	else
		str = _G.TextManager():getText("jssgw_free");
		mSkipCost = 0;
	end

	if(mIsSkipFight == true) then
		ndxz_skipFight:setSelectedState(true);
	else
		ndxz_skipFight:setSelectedState(false);
	end

	ndxz_skipCost:setString(mSkipCost);
	ndxz_skipText:setString(str);

	this:show();
end

function onClick(_sender)
	local name = _sender:getName();
	if(name == "nandu_close") then
		this:close();
	elseif(name == "nandu1") then
		_G.SuperTools():setDelayTimeForBtn(nanduArry[1], 2);
		jssgw_nandu_select(1);
	elseif(name == "nandu2") then
		_G.SuperTools():setDelayTimeForBtn(nanduArry[2], 2);
		jssgw_nandu_select(2);
	elseif(name == "nandu3") then
		_G.SuperTools():setDelayTimeForBtn(nanduArry[3], 2);
		jssgw_nandu_select(3);
	elseif(name == "nandu4") then
		_G.SuperTools():setDelayTimeForBtn(nanduArry[4], 2);
		jssgw_nandu_select(4);
	elseif(name == "nandu5") then
		_G.SuperTools():setDelayTimeForBtn(nanduArry[5], 2);
		jssgw_nandu_select(5);
	elseif(name == "nandu6") then
		_G.SuperTools():setDelayTimeForBtn(nanduArry[6], 2);
		jssgw_nandu_select(6);
	elseif(name == "nandu7") then
		_G.SuperTools():setDelayTimeForBtn(nanduArry[7], 2);
		jssgw_nandu_select(7);
	elseif(name == "ndxz_skipFight") then
		_G.print("ndxz_skipFight");
		local vipLv = _G.UserManager():getVipLv();
		if(vipLv < 3) then
			ndxz_skipFight:setSelectedState(false);
			mIsSkipFight = false;

			local content = _G.TextManager():getText("jiesuoTips");
			_G.UIManager():FireEvent3s(_G.UE_SHOW, content, "", "", "tanchukuang");
			return;
		end

		local status = ndxz_skipFight:getSelectedState();
		if(status == true) then
			_G.print("status: true");
			mIsSkipFight = true;
		else
			_G.print("status: false");
			mIsSkipFight = false;
		end
	elseif(name == "jssgw_buyBtn") then
		_G.sendC2SCmd("cwsk:buyJoinCount:" .. mId);
	end
end

function jssgw_nandu_select(_index)
	local index = _index;
	local data = guanqiaArry[index];
	local levelId = data["guanId"];
	local levelData = _G.GuanKaLevelTable():getItemById(levelId);
	local openLv = levelData.openLv;
	local chapterId = levelData.chapterId;

	if(data["isOpen"] == 0) then
		_G.print("sorry,openLv is " .. openLv);
		local content = _G.TextManager():getText2("lvlimit",openLv)
		_G.UIManager():FireEvent3s(_G.UE_SHOW, content, "", "", "tanchukuang");
	else
		_G.print("guanqia is open");
		local isOk, fightList = _G.getHeroList();
		if(isOk == true) then
			if(mIsSkipFight == false) then
				_G.SuperTools():showDamper_Net(true);
				_G.print("cwsk:fight" )
				_G.sendC2SCmd("cwsk:fight:" .. mId .. ":" .. _index .. ":" .. fightList);
				--保存进入战斗前需要隐藏的脚本名，战斗加载过程中会隐藏
				_G.UIManager():addFightHideUI("tanchu_jingshenshiguangwu_nanduxuanze");
				_G.UIManager():addFightHideUI("fuben_jingshenshiguangwu");
			else
				_G.SuperTools():showDamper_Net(true);
				_G.print("cwsk:breakfight")
				_G.sendC2SCmd("cwsk:breakfight:" .. mId .. ":" .. _index);
				--this:close();
			end
		end
	end
end