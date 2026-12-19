local friendlist
local replaceItemLayout
local teamWidget = {}
local txtlefttime
local curLevel
local levelId
local teamLayout
local friendTeamData = {}  --只存入ID
local myTeamData = {}
local curClickFriendHero, curClickMyHero = -1, -1
local curRlaceFriendUuid = -1 --当前求助的好友id

function init()
	local rootNode = this:getLayout();

	teamLayout = _G.CTypeCast:findLayout(rootNode, "teamLayout");
	teamLayout:setVisible(false)
	friendlist = _G.CTypeCast:findListView(rootNode, "friend_list");

	local layer = _G.UIManager():getUIViewByName("Item_friendsys_replacehero"):getLayout():findChildByName("itemLayout");
	replaceItemLayout = _G.CTypeCast:cast_Layout(layer);

	for i=1,8 do
		teamWidget[i] = {};
		teamWidget[i].herobg = _G.CTypeCast:findImageView(rootNode, "herobg"..i);
		teamWidget[i].txtheropower = _G.CTypeCast:findText(rootNode, "txtheropower"..i);
		teamWidget[i].herospine = _G.CTypeCast:findLayout(rootNode, "herospine"..i);
		teamWidget[i].herospine:setPositionXY(75, -15);
		teamWidget[i].check = _G.CTypeCast:findCheckBox(rootNode, "check_"..i);

		teamWidget[i].herobg:setVisible(false)
		local txtdes = _G.CTypeCast:findText(rootNode, "txtdes"..i);
		if i < 5 then
			txtdes:setString(_G.TextManager():getText("friends_tips5"));
		else
			txtdes:setString(_G.TextManager():getText("tihuan_tips"));
		end
		
	end

	txtlefttime = _G.CTypeCast:findText(rootNode, "txtlefttime");

	local txttitle = _G.CTypeCast:findText(rootNode, "txttitle");
	local txthero1 = _G.CTypeCast:findText(rootNode, "txthero1");
	local txthero2 = _G.CTypeCast:findText(rootNode, "txthero2");
	local txtlefttip = _G.CTypeCast:findText(rootNode, "txtlefttip");
	local txtgofight = _G.CTypeCast:findText(rootNode, "txtgofight");
	
	txttitle:setString(_G.TextManager():getText("friends_tips6"));
	txthero1:setString(_G.TextManager():getText("friends_tips7"));
	txthero2:setString(_G.TextManager():getText("friends_tips8"));
	txtlefttip:setString(_G.TextManager():getText("friends_tips9"));
	txtgofight:setString(_G.TextManager():getText("friends_tips10"));
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)
	if _ue == _G.UE_SHOW then
		levelId = _arg0;
		curLevel = _arg1;
		_G.print("---levelId, curLevel---", levelId, curLevel)
		this:show();
		_G.sendC2SCmd("friend:openpkUi");
	elseif _ue == _G.UE_HIDE then
		this:hide();
	end
end

function onLoadJson(_result, _jsonString)
	if(_jsonString == nil) then
		return;
	end
	_G.print("replace  _jsonString:  ".._jsonString);
	local content = _G.cjson.decode(_jsonString);
	--type:  0表示好友列表，1表示助战队伍信息
	if content.type == 0 then
		txtlefttime:setString(content.helpCount .. "/" .. content.helpTopCount)
		initFriendData(content.friendList)
		initMyTeamData(content.heros);
	elseif content.type == 1 then
		teamLayout:setVisible(true)
		freshFriendTeam(content.heros)
		showMyTeam();
	end
end

function onClick(_sender)
	local name = _sender:getName();
	_G.print("========name:"..name);

	if name == "btnback" or name == "diLayout" then
		clearData();
		this:hide();
	elseif name == "btngofight" then
		_G.print("-btngofight--curClickFriendHero, curClickMyHero--", curClickFriendHero, curClickMyHero)
		if curClickFriendHero == -1 and curClickMyHero == -1 then
			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("friends_tips11"), "", "", "tanchukuang");
		elseif curClickFriendHero > 0 and curClickMyHero == -1 then
			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("friends_tips11"), "", "", "tanchukuang");
		elseif curClickFriendHero == -1 and curClickMyHero > 0 then
			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("friends_tips12"), "", "", "tanchukuang");
		else
			_G.table.remove(myTeamData ,curClickMyHero- 4)
			_G.table.insert(myTeamData ,friendTeamData[curClickFriendHero])
			goFight();
		end
	elseif name == "btnhelp" then
		_G.UIManager():FireEvent1s(_G.UE_SHOW, "replacehero", "tanchu_zuiqiangwangzhe_guizeshuoming");
	end

	if _G.SuperTools():hasTag(name, "check") == true then
		local index = _G.SuperTools():getNumByWidgetName(name, "_");
		showCheck(index);
	end
end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	local name = _touchSender:getName();
	local clickItem = friendlist:getItem(_curIndex);
	local lastItem = friendlist:getItem(_lastIndex);
	local fUuid = clickItem:getUserString("fUuid")
	-- _G.print("ListView_onTouch:  _curIndex--fUuid--",_curIndex, fUuid)
	local btnhelp = clickItem:findChildByName("btnhelp");
	local btnhero = clickItem:findChildByName("btnhero");
	if lastItem ~= nil then
		local lastbtnhelp = lastItem:findChildByName("btnhelp");
		local lastbtnhero = lastItem:findChildByName("btnhero");
		lastbtnhelp:setVisible(true);
		lastbtnhero:setVisible(false);
	end
	if name == "btnhelp" then  --求助
		btnhelp:setVisible(false);
		btnhero:setVisible(true);
		teamLayout:setVisible(true)
		curRlaceFriendUuid = fUuid
		clearData()
		_G.CPacketManager:sendC2SCmd("friend:openpkInfo:"..fUuid);
	elseif name == "btnhero" then  --助战英雄
		btnhelp:setVisible(true);
		btnhero:setVisible(false);
		teamLayout:setVisible(false)
		curRlaceFriendUuid = -1
		clearData();
	end
end

function initFriendData(data)
	friendlist:removeAllItems();
	friendlist:jumpToTop();
	for k,v in _G.pairs(data) do
		local newLayout = replaceItemLayout:clone();
		friendlist:pushBackCustomItem(newLayout);
		newLayout:setUserString("fUuid", v.fUuid)

		local btnhead = _G.CTypeCast:findButton(newLayout, "btnhead");
		local headpic = _G.CTypeCast:findImageView(newLayout, "headpic");
		local txtlv = _G.CTypeCast:findText(newLayout, "txtlv");
		local txtname = _G.CTypeCast:findText(newLayout, "txtname");
		local txtpower = _G.CTypeCast:findText(newLayout, "txtpower");
		local txtfight = _G.CTypeCast:findText(newLayout, "txtfight");
		local txthero = _G.CTypeCast:findText(newLayout, "txthero");
		local txthelp = _G.CTypeCast:findText(newLayout, "txthelp");
		local btnhelp = _G.CTypeCast:findButton(newLayout, "btnhelp");
		local btnhero = _G.CTypeCast:findButton(newLayout, "btnhero");
		local bg1 = _G.CTypeCast:findImageView(newLayout, "bg1");
		local bg2 = _G.CTypeCast:findImageView(newLayout, "bg2");
		txtfight:setString(_G.TextManager():getText("zhuzhan"));
		btnhero:setVisible(false)
		btnhead:setScale(0.6)
		local mod = _G.math.mod(k, 2)
		bg1:setVisible(mod == 0);
		bg2:setVisible(mod == 1);

		btnhead:loadTextureNormal(v.iconFrame)
    	btnhead:loadTexturePressed(v.iconFrame)
    	headpic:loadTexture(v.icon)
    	if v.Helppk == 0 then
    		txthelp:setString(_G.TextManager():getText("friends_tips14"));
    		btnhelp:setEnabled(true)
    		_G.SuperTools():batchSetColor(btnhelp,  _G.Color3B.WHITE);
    	else
    		txthelp:setString(_G.TextManager():getText("yiqiuzhu"));
    		btnhelp:setEnabled(false);
    		_G.SuperTools():batchSetColor(btnhelp,  _G.Color3B.GRAY);
    	end
    	
    	txtlv:setString("LV"..v.lv)
    	txtname:setString(v.name)
    	txtpower:setString(v.gsPoint)
		txthero:setString(_G.TextManager():getText("friends_tips13"));

		
	end
end

function goFight()
	--关卡数据
	local levelData = _G.GuanKaLevelTable():getItemById(levelId);
	local fightTimes = levelData.fightTimes;
	local userHp = _G.UserManager():getHp();
	local needHp = levelData.power;
	local canFightTimes = _G.math.floor(userHp / needHp);
	local teamSize = #myTeamData;
	local str = "";
	local isNull = true;
	for k,v in _G.pairs(myTeamData) do
		str = str..v.id;
		if k < teamSize then
			str = str.."#";
		elseif k == teamSize then
			str = str..":1:"..curRlaceFriendUuid..":"..v.id;
		end
	end

	--体力值判断，更改了体力补充流程
	if(userHp < 10) then
		_G.UIManager():getUIViewByName("goto_other"):setUserString("SrcUIName", this:getName());
		_G.UIManager():FireEvent(_G.UE_SHOW, "goto_other");
	else
		_G.GuanKaLevelTable():setCurLevelId(levelId);
		local fightStr = "chapter:in:"..levelId..":"..str;
		_G.CPacketManager:sendC2SCmd(fightStr);
		_G.SuperTools():showDamper_Net(true);	--显示loading
		
		--保存进入战斗前需要隐藏的脚本名，战斗加载过程中会隐藏
		_G.UIManager():addFightHideUI("guanqia_xuanguan");
		_G.UIManager():addFightHideUI("main");  --选关的时候进入队伍->背包，关闭的时候会导致主界面显示，进入战斗前手动隐藏吧
		clearData();
		this:hide();
	end
end

function showCheck(index)
	_G.print("showCheck  index: ", index);
	for k,v in _G.pairs(teamWidget) do
		if index < 5 then
			if k < 5 then
				if index ~= k then
					v.check:setSelectedState(false)
				else
					if v.check:getSelectedState() == true then
						curClickFriendHero = index;
					else
						curClickFriendHero = -1;
					end
				end
			end
		elseif index > 4 then
			if k > 4 then
				if index ~= k then
					v.check:setSelectedState(false)
				else
					if v.check:getSelectedState() == true then
						curClickMyHero = index;
					else
						curClickMyHero = -1;
					end
				end
			end
		end
	end
end

function initMyTeamData(data)
	myTeamData = {}
	local num = 0
	for k,v in _G.pairs(data) do
		num = num + 1
		if num < 5 then --最多显示4个
			_G.table.insert(myTeamData, {id = v.id, gsPoint = v.gsPoint, tpId = v.tpId});
		end
	end
end

function showMyTeam()
	for k,v in _G.pairs(myTeamData) do
		local num = k + 4;
		teamWidget[num].herobg:setVisible(true)
		teamWidget[num].txtheropower:setString(v.gsPoint);		
		_G.SuperTools():removeAllSpine(teamWidget[num].herospine);
		local spineId = _G.HeroTable():getItemById(v.tpId).animationId;
		_G.print("-280--spineId--",spineId)
		_G.SuperTools():displaySpine(teamWidget[num].herospine, spineId, "idle", 0.8, _G.SPINE_SHOW_ZHUZHAN,true);
	end
end

function freshFriendTeam(data)
	friendTeamData = {}
	local num = 0
	for k,v in _G.pairs(data) do
		num = num + 1
		if num < 5 then --最多显示4个
			local idx = k;
			_G.table.insert(friendTeamData, {id = v.id, gsPoint = v.gsPoint, tpId = v.tpId});
			teamWidget[idx].herobg:setVisible(true)
			teamWidget[idx].txtheropower:setString(v.gsPoint);
			_G.SuperTools():removeAllSpine(teamWidget[idx].herospine);
			local spineId = _G.HeroTable():getItemById(v.tpId).animationId;
			_G.print("--300-spineId--",spineId)
			_G.SuperTools():displaySpine(teamWidget[idx].herospine, spineId, "idle", 0.8, _G.SPINE_SHOW_ZHUZHAN,true);
		end
	end
end

function clearData()
	curClickFriendHero, curClickMyHero = -1, -1
	for k,v in _G.pairs(teamWidget) do
		v.check:setSelectedState(false)
	end
	for k,v in _G.pairs(myTeamData) do
		_G.SuperTools():removeAllSpine(teamWidget[k].herospine);
	end
end