--phb：排行榜
--hyp：换一批

local mRank = -1; --玩家排名
local mSelectedIndex = -1;
local mUIArry 	= {}; --ui
local mDataArry = {}; -- data

local wdh_myRank
local wdh_myZhandouli

local wudaohui_countPanel = nil;
local wudaohui_countDown = nil;
local wudaohui_countDown2 = nil;
local rank_txt = {}
local power_txt = {}

local leftLayoutTab = {}
local scaleLayoutTab = {}
local rightLayoutTab = {}
local hasHandleIphoneX = false

function load ()
	_G.print("wudaohui_load")
end

function init()
	_G.print("wudaohui_init")
	local rootNode = this:getLayout();
	for i=1,3 do
		mUIArry[i] = {};
		mUIArry[i].name	 = _G.CTypeCast:findText(rootNode, "wdh_name" .. i);
		mUIArry[i].rank  = _G.CTypeCast:findText(rootNode, "wdh_rank" .. i);
		mUIArry[i].lv 	 = _G.CTypeCast:findTextBMFont(rootNode, "wdh_lv" .. i);
		mUIArry[i].zhandouli = _G.CTypeCast:findText(rootNode, "wdh_zhandouli" .. i);
		mUIArry[i].tx 	 = _G.CTypeCast:findImageView(rootNode, "wdh_touxiang" .. i);
		mUIArry[i].tzBtn = _G.CTypeCast:findButton(rootNode, "wdh_tiaozhan" .. i);
		mUIArry[i].txKuang = _G.CTypeCast:findImageView(rootNode, "wdh_txKuang" .. i);
		mUIArry[i].panel = _G.CTypeCast:findLayout(rootNode, "wdh_panel" .. i);

		mDataArry[i] = {};
		mDataArry[i].id = -1;
		mDataArry[i].rank = 99999;
	end

	wdh_myRank = _G.CTypeCast:findText(rootNode, "wdh_myRank");
	wdh_myZhandouli =  _G.CTypeCast:findText(rootNode, "wdh_myZhandouli");

	wudaohui_countPanel = _G.CTypeCast:findImageView(rootNode, "wudaohui_countPanel");
	wudaohui_countDown = _G.CTypeCast:findText(rootNode, "wudaohui_countDown");
	wudaohui_countDown2 = _G.CTypeCast:findText(rootNode, "wudaohui_countDown2");
	wudaohui_leftCount = _G.CTypeCast:findText(rootNode, "wudaohui_leftCount");	-- thieu bind nay = crash khi hien so luot
	wudaohui_totalCount = _G.CTypeCast:findText(rootNode, "wudaohui_totalCount");
	wdh_score_txt = _G.CTypeCast:findText(rootNode, "wdh_score_txt");
	wdh_reward_txt = _G.CTypeCast:findText(rootNode, "wdh_reward_txt");

	my_rank_txt = _G.CTypeCast:findText(rootNode, "my_rank_txt");
	my_power_txt = _G.CTypeCast:findText(rootNode, "my_power_txt");
	my_rank_txt:setString(_G.TextManager():getText("rank2"))
	my_power_txt:setString(_G.TextManager():getText("power"))
	wdh_score_txt:setString(_G.TextManager():getText("wdh_score"))
	wdh_reward_txt:setString(_G.TextManager():getText("reward"))

	for i=1,3 do 
		rank_txt[i] = _G.CTypeCast:findText(rootNode, "rank_txt"..i);
		power_txt[i] = _G.CTypeCast:findText(rootNode, "power_txt"..i);
		rank_txt[i]:setString(_G.TextManager():getText("rank2"))
		power_txt[i]:setString(_G.TextManager():getText("power"))
	end	
	
	Panel_2 = _G.CTypeCast:findLayout(rootNode,"Panel_2")
	leftLayoutTab[1] = Panel_2
	scaleLayoutTab[1] = Panel_2
	
	wdh_zhanjiBtn = _G.CTypeCast:findButton(rootNode,"wdh_zhanjiBtn")
	wdh_jiangliBtn = _G.CTypeCast:findButton(rootNode,"wdh_jiangliBtn")
	wdh_helpBtn = _G.CTypeCast:findButton(rootNode,"wdh_helpBtn")
	rightLayoutTab[1] = wdh_helpBtn
	rightLayoutTab[2] = wdh_zhanjiBtn
	rightLayoutTab[3] = wdh_jiangliBtn
	
	if hasHandleIphoneX == false then
		hasHandleIphoneX = true
		_G.IphoneXHandleScaleX(scaleLayoutTab,0.9)
		_G.IphoneXHandleLeft(leftLayoutTab,30)
		_G.IphoneXHandleRight(rightLayoutTab,-20)
	end

end

function exit()
	hasHandleIphoneX = false
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)
	if(_ue == _G.UE_SHOW) then
		--this:show();
		if(_arg0 == 1) then  --1表示更新玩家数据但不改变现有窗口显示状态
			if(this:isShow() == true) then
				_G.print("!!!!!!!!!!!!!!!!!!!!!!is show!!!!!!!!!!!!!!!");
				_G.sendC2SCmd("pvp:openUi");
				_G.SuperTools():showDamper_Net(true);
				return;
			else
				return;
			end
		end
		_G.print("this is wudaohui show");
		_G.sendC2SCmd("pvp:openUi");
		_G.SuperTools():showDamper_Net(true);
	elseif(_ue == _G.UE_HIDE) then
		hasHandleIphoneX = false
		this:hide();
	elseif(_ue == _G.UE_UPDATE) then
		
	elseif(_ue == _G.UE_RECEIVE_BROADCAST) then
		--don nothing
	end


end

function onLoadJson(_result, _jsonString)
	_G.print("=============wudaohui loadJson=============");
	if(_jsonString == nil) then
		return;
	end

	if(_G.Common:isEmpty(_jsonString)) then
		return;
	end

	_G.print("jsonString:" .. _jsonString);
	local content = _G.cjson.decode(_jsonString);
	local mType = _G.tonumber(content["t"]);    
	if(mType == 0) then
		local myrank = content["myRank"];
		mRank = _G.tonumber(myrank);
		if(mRank < 0) then
			wdh_myRank:setString(_G.TextManager():getText("wdh_norank"));
		else
			wdh_myRank:setString(myrank);
		end

		wdh_calculate_zongzhanli(); --战力设置

		--武道会挑战次数不做限制
		local leftCount = _G.tostring(content["left"]);
		local totalCount = _G.tostring(content["total"]);
		wudaohui_countPanel:setVisible(true);	-- mo lai: hien so luot con / tong
		wudaohui_countDown:setVisible(false);
		wudaohui_countDown2:setVisible(false);
		wudaohui_leftCount:setString(leftCount);
		wudaohui_totalCount:setString("/" .. totalCount);

		local leftTime = _G.tonumber(content["leftTime"]);
		-- _G.SuperTools():removeCountDown("wudaohui_countDown", this:getName());
		-- if(leftTime > 0) then
		-- 	_G.SuperTools():createCountDown(leftTime, "wudaohui_countDown", _G.UE_UPDATE, this:getName(), wudaohui_countDown);
		-- 	wudaohui_countDown:setVisible(true);
		-- 	wudaohui_countDown2:setVisible(true);
		-- else
		-- 	wudaohui_countDown:setVisible(false);
		-- 	wudaohui_countDown2:setVisible(false);
		-- end

	elseif(mType == 1) then
		local listArry = content["pkList"];
		for j=1,3 do
			mUIArry[j].panel:setVisible(false);
		end
		for i=1,#listArry do
			if(i>3) then return end
			local info 	= listArry[i];
			local name 	= info["name"];
			local rank 	= info["rank"];
			local lv 	= info["lv"];
			local zhandouli = info["gs"];
			local tx 	= _G.tonumber(info["icon"]);
			if(tx < 7000) then
				tx = 7500;
			end
			local id 	= info["id"];
			local txKuang = _G.tonumber(info["iconFrame"]);
			if(txKuang < 5000) then
				txKuang = 5029;
			end

			mUIArry[i].panel:setVisible(true);
			mUIArry[i].name:setString(name);
			mUIArry[i].rank:setString(rank);
			mUIArry[i].lv:setString("LV" .. lv);
			mUIArry[i].zhandouli:setString(zhandouli);
			mUIArry[i].tx:loadTexture(tx);
			mUIArry[i].txKuang:loadTexture(txKuang);

			mDataArry[i].id = id;
			mDataArry[i].rank = _G.tonumber(rank);

			if(this:isShow() == false) then
				this:show();
				local srcUIName = this:getUserString("SrcUIName", false);
				if(srcUIName ~= nil) then
					if(srcUIName == "huodong_qitiankuanghuan" or srcUIName == "jiangli") then
						_G.UIManager():FireEvent(_G.UE_HIDE, srcUIName);
						_G.UIManager():FireEvent(_G.UE_HIDE, "main");
					else
						_G.UIManager():FireEvent(_G.UE_HIDE, srcUIName);
					end
				else
					srcUIName = "main";
					_G.UIManager():FireEvent(_G.UE_HIDE, srcUIName);
				end
			end
		end

		mSelectedIndex = -1;
	end

	_G.battle_setFightType(2); --设置当前战斗类型

	
	--_G.UIManager():FireEvent(_G.UE_SHOW, "zhujiemian_wudaohui");
end

function onClick(_sender)
	local name = _sender:getName();

	--tiaozhan
	for i=1,#mUIArry do
		if(_sender == mUIArry[i].tzBtn) then
			mSelectedIndex = i;

			local isOk, fightList = _G.getHeroList();
			if(isOk == true) then
				_G.print("id:"..mDataArry[mSelectedIndex].id..", rank:"..mDataArry[mSelectedIndex].rank);
				_G.sendC2SCmd("pvp:fight:" .. mDataArry[mSelectedIndex].id .. ":" .. mDataArry[mSelectedIndex].rank .. ":" .. fightList);
				_G.UIManager():addFightHideUI("zhujiemian_wudaohui");
			end

			return;
		end
	end

	--show teamInfo
	for i=1,#mUIArry do
		if(_sender == mUIArry[i].tx) then
			_G.print("pk:" .. i);
			_G.sendC2SCmd("pvp:pkTeamInfo:" .. mDataArry[i].id);
			_G.SuperTools():showDamper_Net(true);
			return;
		end
	end

	--
	if(name == "wdh_shopBtn") then
		wdh_onClick_shop();
	elseif(name == "wdh_zhanjiBtn") then
		wdh_onClick_zhanji();
	elseif(name == "wdh_hypBtn") then  --换一批
		wdh_onClick_hyp()
	elseif(name == "wdh_phbBtn") then  --排行榜
		wdh_onClick_phb();
	elseif(name == "wdh_helpBtn") then
		wdh_onClick_help();
	elseif(name == "wdh_backBtn") then
		wdh_onClick_back();
	elseif(name == "wdh_jiangliBtn") then  --奖励说明
		wdh_onClick_reward();
	end

end

function wdh_calculate_zongzhanli()
	local totalFightPower = _G.common_fightPower_calculate();
	wdh_myZhandouli:setString(_G.tostring(totalFightPower));
end

function wdh_onClick_shop()
	_G.print("wdh:shop");
	_G.sendC2SCmd("pvp:buyPKCount");
	--show loding tip
end

function wdh_onClick_back()
	local srcUIName = this:getUserString("SrcUIName", true);
	_G.print("srcUIName:" .. srcUIName);
	if(srcUIName ~= nil) then
		if(srcUIName == "huodong_qitiankuanghuan") then
			_G.UIManager():FireEvent(_G.UE_SHOW, "main");
			_G.UIManager():FireEvent(_G.UE_UPDATE_DATA, srcUIName);  --update,qitian记录点击的日和组
		elseif(srcUIName == "Item_yunyinghuodong_guaguale") then
			_G.UIManager():FireEvent1f(_G.UE_SHOW, _G.YUNYINGHUODONG_GUAGUALEPOS, "huodong_yunyinghuodong");
		else
			_G.UIManager():FireEvent(_G.UE_SHOW, srcUIName);
		end
	end
	hasHandleIphoneX = false
	this:close();
end


function wdh_onClick_zhanji()
	_G.print("wdh:zhanji");
	_G.sendC2SCmd("pvp:pkRecords");
	--show loding tip

	--_G.UIManager():FireEvent(_G.UE_SHOW, "tanchu_wudaohui_zhanji");
end

function wdh_onClick_help()
	--_G.sendC2SCmd("")
	_G.UIManager():FireEvent1s(_G.UE_SHOW, "wudaohui", "tanchu_zuiqiangwangzhe_guizeshuoming");
end

function wdh_onClick_hyp()  --换一批
	_G.print("wdh:huan yi pi");
	_G.sendC2SCmd("pvp:matchPkList");
	--show loading tip

end

function wdh_onClick_phb() --排行榜
	_G.print("whd:pai hang bang");
	--_G.sendC2SCmd("pvp:heroCharts");

	--show loading tip

	_G.UIManager():FireEvent(_G.UE_SHOW, "tanchu_wudaohui_paihangbang");
end

function wdh_onClick_reward()
	_G.UIManager():FireEvent(_G.UE_SHOW, "tanchu_wudaohui_jiangli_yulan");
end