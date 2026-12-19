local mSelectIndex = -1;
local mPlayerData = {};  
local mStepIcon = {}; 	--段位图
local mStepName = {};  --段位名
local mNandu = {};      --难度图id
local mNanduBg = {};    --难度图背景id

local mPlayersUIArry = {}; --对手UI控件
local mStep = nil; --段位id

local mSkipFight = false;
local mSkipCost = 20; --diamond

local zqzs_stepBtn
local zqzs_curStep
local zqzs_nextStep
local zqzs_planned
local zqzs_winPoint
local zqzs_leftCount
local zqzs_nextCost
local zqzs_nobody

function init()
	-- 1阶：英勇青铜 
	-- 2阶：不屈白银 
	-- 3阶：荣耀黄金 
	-- 4阶：璀璨紫金 
	-- 5阶：地狱钻石 
	-- 6阶：史诗皇冠 
	-- 7阶：最强王者 
	mStepIcon[1] = 5303;  
	mStepIcon[2] = 5304;
	mStepIcon[3] = 5305;
	mStepIcon[4] = 5306;
	mStepIcon[5] = 5306;
	mStepIcon[6] = 5308;
	mStepIcon[7] = 5309;

	mStepName[1] = _G.TextManager():getText("kuafu_duan1");
	mStepName[2] = _G.TextManager():getText("kuafu_duan2");
	mStepName[3] = _G.TextManager():getText("kuafu_duan3");
	mStepName[4] = _G.TextManager():getText("kuafu_duan4");
	mStepName[5] = _G.TextManager():getText("kuafu_duan5");
	mStepName[6] = _G.TextManager():getText("kuafu_duan6");
	mStepName[7] = _G.TextManager():getText("kuafu_duan7");
	mStepName[8] = "--------";

	mNandu[0] = 8114;
	mNandu[1] = 8115;
	mNandu[2] = 8116;

	mNanduBg[0] = 10126;
	mNanduBg[1] = 10127;
	mNanduBg[2] = 10128;

	local rootNode = this:getLayout();
	for i=1,3 do
		mPlayersUIArry[i] = {};
		mPlayersUIArry[i].player = _G.CTypeCast:findLayout(rootNode, "zqzs_player" .. i);
		mPlayersUIArry[i].tx = _G.CTypeCast:findImageView(rootNode,"zqzs_tx" .. i);
		mPlayersUIArry[i].txKuang = _G.CTypeCast:findImageView(rootNode,"zqzs_txKuang" .. i);
		mPlayersUIArry[i].lv = _G.CTypeCast:findTextBMFont(rootNode,"zqzs_lv" .. i);
		mPlayersUIArry[i].name = _G.CTypeCast:findText(rootNode,"zqzs_name" .. i);
		mPlayersUIArry[i].nandu = _G.CTypeCast:findImageView(rootNode,"zqzs_nandu" .. i);
		mPlayersUIArry[i].nanduBg = _G.CTypeCast:findImageView(rootNode,"zqzs_nanduBg" .. i);
		mPlayersUIArry[i].selecetKuang = _G.CTypeCast:findImageView(rootNode,"zqzs_selectKuang" .. i);
		mPlayersUIArry[i].herosUI = {};

		for j=1,5 do
			mPlayersUIArry[i].herosUI[j] = {};
			mPlayersUIArry[i].herosUI[j].hero = _G.CTypeCast:findLayout(rootNode, "zqzs_player".. i .."_hero".. j);
			mPlayersUIArry[i].herosUI[j].tx = _G.CTypeCast:findImageView(rootNode, "zqzs_player".. i .."_tx".. j); 
			mPlayersUIArry[i].herosUI[j].txBg = _G.CTypeCast:findImageView(rootNode, "zqzs_player".. i .."_txBg".. j); 
			mPlayersUIArry[i].herosUI[j].txKuang = _G.CTypeCast:findImageView(rootNode, "zqzs_player".. i .."_txKuang".. j); 
		end
	end

	zqzs_stepBtn = _G.CTypeCast:findImageView(rootNode, "zqzs_stepBtn");
	zqzs_curStep = _G.CTypeCast:findText(rootNode, "zqzs_curStep");
	zqzs_nextStep = _G.CTypeCast:findText(rootNode, "zqzs_nextStep");
	zqzs_planned = _G.CTypeCast:findText(rootNode, "zqzs_planned"); 
	zqzs_winPoint = _G.CTypeCast:findText(rootNode, "zqzs_winPoint");
	zqzs_leftCount = _G.CTypeCast:findText(rootNode, "zqzs_leftCount");
	zqzs_nextCost = _G.CTypeCast:findTextBMFont(rootNode, "zqzs_nextCost");
	zqzs_nobody = _G.CTypeCast:findLayout(rootNode, "zqzs_nobody");

	zqzs_tips_txt = _G.CTypeCast:findText(rootNode, "zqzs_tips_txt");

	zqzs_tips_txt:setString(_G.TextManager():getText("zqzs_tips"))
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2, _arg3)
	if(_ue == _G.UE_SHOW) then
		_G.sendC2SCmd("skyArena:openMain");
		_G.SuperTools():showDamper_Net(true);
	elseif(_ue == _G.UE_HIDE) then
		this:hide();
	elseif(_ue == _G.UE_UPDATE) then
		_G.sendC2SCmd("skyArena:openMain");
		_G.SuperTools():showDamper_Net(true);
	end
end

function onClick(_sender)
	local name = _sender:getName();

	for i=1,3 do
		if(name == "zqzs_player"..i) then
			zqzs_onClick_player(i);
			return;
		end
	end

	if(name == "zqzs_shopBtn") then
		zqzs_onClick_shop();
	elseif(name == "zqzs_zhanjiBtn") then
		zqzs_onClick_zhanji();
	elseif(name == "zqzs_rankBtn") then
		zqzs_onClick_rank();
	elseif(name == "zqzs_chouqianBtn") then
		zqzs_onClick_chouqian();
	elseif(name == "zqzs_tiaozhanBtn") then
		zqzs_onClick_tiaozhan();
	elseif(name == "zqzs_backBtn") then
		local srcUIName = this:getUserString("SrcUIName", true);
		_G.print("srcUIName:" .. srcUIName);
		if(srcUIName ~= nil) then
			if(srcUIName == "huodong_qitiankuanghuan") then
				_G.UIManager():FireEvent(_G.UE_SHOW, "main");
				_G.UIManager():FireEvent(_G.UE_UPDATE_DATA, srcUIName);  --update,qitian记录点击的日和组
			else
				_G.UIManager():FireEvent(_G.UE_SHOW, srcUIName);
			end
			this:close();
		end
	elseif(name == "zqzs_helpBtn") then
		_G.UIManager():FireEvent1s(_G.UE_SHOW, "zuiqiangwangzhe", "tanchu_zuiqiangwangzhe_guizeshuoming");
	end
end

function exit()	

end

function onLoadJson(_result, _jsonString)
	_G.print("==============zuiqiangzhanshi loadjson=======");

	if(_jsonString == nil) then
		return;
	end

	if(_G.Common:isEmpty(_jsonString)) then
		return;
	end

	_G.print("jsonString:" .. _jsonString);

	--玩家自身的段位信息
	local content = _G.cjson.decode(_jsonString);
	local plane = content["planned"]; --进度
	mStep = content["step"]; --段位index
	local nextStep = nil;
	if(mStep <= 7) then
		nextStep = mStep + 1;
	else 
		nextStep = mStep;
	end
	local winPoint = content["point"]; -- 胜点  正负决定上升下降，没有单独属性表示胜利
	local leftCount = content["count"]; --剩余挑战数
	local nextCost = content["nextCost"]; --刷新消耗
	_G.print("winpoint:" .. winPoint);

	zqzs_curStep:setString(mStepName[mStep]);
	zqzs_nextStep:setString(mStepName[nextStep]);
	zqzs_winPoint:setString(winPoint);
	zqzs_leftCount:setString(_G.tostring(leftCount));
	zqzs_nextCost:setString(_G.tostring(nextCost));
	zqzs_stepBtn:loadTexture(_G.tonumber(mStepIcon[mStep]));
	zqzs_planned:setString(_G.TextManager():getText2("zqzs_days",plane));


	--对手信息
	mPlayerData = {};
	local index = 1;
	local playersTab = content["matchList"];

	mSelectIndex = -1;
	local havePlayer = false;
	mPlayersUIArry[1].player:setVisible(false);
	mPlayersUIArry[2].player:setVisible(false);
	mPlayersUIArry[3].player:setVisible(false);

	for i=1, #playersTab do    --3 nononono  可能只有一个，这时候，剩下两个位置空着
		local info = playersTab[i];
		local msgData = {};
		msgData[0] = info["uuid"];
		msgData[1] = index;
		msgData[2] = info;
		mPlayerData[index] = msgData;
		zqzs_inint_itemUI(msgData);
		index = index + 1;
		mPlayersUIArry[i].player:setVisible(true);
		havePlayer = true;
	end

	--有玩家，则第一个玩家被选中
	if(havePlayer == true) then
		mSelectIndex = 1;
		mPlayersUIArry[1].selecetKuang:setVisible(true);
		mPlayersUIArry[2].selecetKuang:setVisible(false);
		mPlayersUIArry[3].selecetKuang:setVisible(false);

		zqzs_nobody:setVisible(false);
	else
		zqzs_nobody:setVisible(true);
	end
	
	_G.battle_setFightType(5); --设置当前战斗类型

	this:show();
	local srcUIName = this:getUserString("SrcUIName", false);
	if(srcUIName ~= "") then
		if(srcUIName == "huodong_qitiankuanghuan") then
			_G.UIManager():FireEvent(_G.UE_HIDE, srcUIName);
			_G.UIManager():FireEvent(_G.UE_HIDE, "main");
		else
			_G.UIManager():FireEvent(_G.UE_HIDE, srcUIName);
		end
	end
end

function zqzs_inint_itemUI(_msgData)
	local info = _msgData[2];
	local nandu = info["type"]; --难度类型
	local name = info["name"];
	local lv = info["lv"];
	local head = info["head"]; --头像
	local headFrame = info["headFrame"]; --头像框
	local index = _msgData[1];

	mPlayersUIArry[index].nandu:loadTexture(_G.tostring(mNandu[nandu]));
	mPlayersUIArry[index].nanduBg:loadTexture(_G.tostring(mNanduBg[nandu]));
	if(name == "") then
		name = "Chưa đặt tên";
	end
	mPlayersUIArry[index].name:setString(name);
	mPlayersUIArry[index].lv:setString("LV" .. lv);
	head = _G.tonumber(head);
	if(head < 7000) then       	--因为目前阶段，服务器中还有乱斗玩家数据，资源id不同，做强制转换
		head = 7500;
	end
	mPlayersUIArry[index].tx:loadTexture(head);

	headFrame = _G.tonumber(headFrame);
	_G.print("headKuang:" .. headFrame);
	if(headFrame < 5000) then
		headFrame = 5029;
	end
	mPlayersUIArry[index].txKuang:loadTexture(headFrame);

	local herosInfo = info["heros"];
	--local heroIndex = 1;  --作为hero控件后缀，从1开始，到4
	local heroNum = _G.table.maxn(herosInfo);  --英雄数
	for k, content in _G.pairs(herosInfo) do 
		local heroTpId = content["heroTpId"];
		local star = content["star"];
		local skinId = content["skinId"];

		--转换为正确的资源id
		_G.print("heroTpId:" .. heroTpId);
		local photoId = _G.HeroTable():getItemById(heroTpId).photoId; --dataMgr:getHeroData(heroTpId):getPhotoId(skinId);
		_G.print("photoId:" .. photoId);
		mPlayersUIArry[index].herosUI[k].tx:loadTexture(photoId);

		local kuangId = _G.getPinjieColor(star);
		_G.print("kuangId:" .. kuangId);
		_G.print("index:" .. index .. ";k:" .. k);
		mPlayersUIArry[index].herosUI[k].txKuang:loadTexture(kuangId);

		--mPlayersUIArry[index].herosUI[heroIndex].txBg:loadTexture();
		--heroIndex = heroIndex + 1;
	end

	for i=1,5 do
		if(i <= heroNum) then
			mPlayersUIArry[index].herosUI[i].hero:setVisible(true);
		else
			mPlayersUIArry[index].herosUI[i].hero:setVisible(false);
		end
	end
end	

function zqzs_onClick_shop()
	_G.print("click shopBtn");
	--_G.sendC2SCmd("shop:open:" .. 2);  --2 神秘商店   --没有ui，先不做
	_G.UIManager():FireEvent1f(_G.UE_SHOW, 2, "zhujiemian_shangdian");
end

function zqzs_onClick_zhanji()
	_G.print("click zhanjiBtn");
	_G.sendC2SCmd("skyArena:openLogList");  --tanchu_zuiqiangzhanshi_zhanji.lua
end

function zqzs_onClick_rank()
	_G.print("click rankBtn");
	_G.sendC2SCmd("skyArena:openRankList"); --tanchu_zuiqiangzhanshi_paihangbang.lua

	_G.UIManager():FireEvent1f(_G.UE_SHOW, mStep, "tanchu_zuiqiangzhanshi_paihangbang");
end

function zqzs_onClick_chouqian()
	_G.print("click chouqianBtn");
	_G.sendC2SCmd("skyArena:match");  --fuben_zuiqiangzhanshi.lua
end

function zqzs_onClick_tiaozhan()
	_G.print("click tiaozhanBtn");
	if(mSelectIndex == -1) then
		local content = "Không tìm thấy đối thủ phù hợp";
		_G.UIManager():FireEvent3s(_G.UE_SHOW, content, "", "", "tanchukuang");
		return;
	end
	local itemData = mPlayerData[mSelectIndex];
	_G.sendC2SCmd("skyArena:fight:" .. itemData[0]);
	_G.SuperTools():showDamper_Net(true);
	--保存进入战斗前需要隐藏的脚本名，战斗加载过程中会隐藏
	_G.UIManager():addFightHideUI("fuben_zuiqiangzhanshi");

	local info = itemData[2];
	_G.Battle_Setting.tk_jingjichang_fight_type = tonumber(info["type"]); --挑战难度
end

function zqzs_onClick_player(_index)
	mSelectIndex = _index;
	for i=1,3 do
		if(i == mSelectIndex) then
			mPlayersUIArry[i].selecetKuang:setVisible(true);
		else
			mPlayersUIArry[i].selecetKuang:setVisible(false);
		end
	end
end