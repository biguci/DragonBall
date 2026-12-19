local mHeroItemStar = {};
local mHeroItemDead = {};
local mItemHpPanle = {};
local mItemHero = {};
local mCity = {};
local mCityEffect = {};
local mCityLineEffect = {};
local mItemIcon = {};
local mItemKuang = {};
local mItemBg = {};
local mItemExp = {};
local mCityEffectUse = {};
local mItemHp = {};
local mTotalAction = 0;

local rootNode
local sbk_score
local sbk_actionValue
local sbk_server_score
local sbk_timer
local sbk_timer_0
local sbk_hero_panel
local sbk_buff
local sbk_buffText

local leftLayoutTab = {}
local scaleLayoutTab = {}
local rightLayoutTab = {}
local hasHandleIphoneX = false

function init()
	rootNode = this:getLayout();

	for i=1,21 do
		mCity[i] = _G.CTypeCast:findButton(rootNode, "sbk_city_" .. i);
	end
	
	mCityLineEffect[1] = _G.CTypeCast:findLayout(rootNode, "sbk_cityLineEffect_1");  --连线特效  特效编号问题，导致控件索引不连续
	mCityLineEffect[2] = _G.CTypeCast:findLayout(rootNode, "sbk_cityLineEffect_2");
	mCityLineEffect[3] = _G.CTypeCast:findLayout(rootNode, "sbk_cityLineEffect_3");
	--!!!!!no 4th effect
	mCityLineEffect[5] = _G.CTypeCast:findLayout(rootNode, "sbk_cityLineEffect_5");
	mCityLineEffect[6] = _G.CTypeCast:findLayout(rootNode, "sbk_cityLineEffect_6");
	mCityLineEffect[7] = _G.CTypeCast:findLayout(rootNode, "sbk_cityLineEffect_7");
	mCityLineEffect[8] = _G.CTypeCast:findLayout(rootNode, "sbk_cityLineEffect_8");
	mCityLineEffect[9] = _G.CTypeCast:findLayout(rootNode, "sbk_cityLineEffect_9");
	mCityLineEffect[10] = _G.CTypeCast:findLayout(rootNode, "sbk_cityLineEffect_10");
	mCityLineEffect[11] = _G.CTypeCast:findLayout(rootNode, "sbk_cityLineEffect_11");
	mCityLineEffect[12] = _G.CTypeCast:findLayout(rootNode, "sbk_cityLineEffect_12");
	mCityLineEffect[13] = _G.CTypeCast:findLayout(rootNode, "sbk_cityLineEffect_13");
	mCityLineEffect[14] = _G.CTypeCast:findLayout(rootNode, "sbk_cityLineEffect_14");
	mCityLineEffect[15] = _G.CTypeCast:findLayout(rootNode, "sbk_cityLineEffect_15");
	mCityLineEffect[16] = _G.CTypeCast:findLayout(rootNode, "sbk_cityLineEffect_16");
	mCityLineEffect[17] = _G.CTypeCast:findLayout(rootNode, "sbk_cityLineEffect_17");
	mCityLineEffect[18] = _G.CTypeCast:findLayout(rootNode, "sbk_cityLineEffect_18");
	mCityLineEffect[19] = _G.CTypeCast:findLayout(rootNode, "sbk_cityLineEffect_19");
	mCityLineEffect[20] = _G.CTypeCast:findLayout(rootNode, "sbk_cityLineEffect_20");
	mCityLineEffect[21] = _G.CTypeCast:findLayout(rootNode, "sbk_cityLineEffect_21");
	mCityLineEffect[22] = _G.CTypeCast:findLayout(rootNode, "sbk_cityLineEffect_22");
	mCityLineEffect[23] = _G.CTypeCast:findLayout(rootNode, "sbk_cityLineEffect_23");
	mCityLineEffect[24] = _G.CTypeCast:findLayout(rootNode, "sbk_cityLineEffect_24");

	mCityLineEffect[27] = _G.CTypeCast:findLayout(rootNode, "sbk_cityLineEffect_27");
	
	for i=1,5 do
		mItemHero[i] = _G.CTypeCast:findLayout(rootNode, "sbk_hero_panel_" .. i);
		mItemIcon[i] = _G.CTypeCast:findImageView(rootNode, "sbk_hero_tx_" .. i);
		mItemKuang[i] = _G.CTypeCast:findImageView(rootNode, "sbk_hero_kuang_" .. i);
		mItemBg[i] = _G.CTypeCast:findImageView(rootNode, "sbk_hero_bg_" .. i);
		mItemHpPanle[i] = _G.CTypeCast:findImageView(rootNode, "sbk_yx_itemExp_" .. i);
		mItemHp[i] = _G.CTypeCast:findLoadingBar(rootNode, "sbk_hp_" .. i);
	end

	sbk_score = _G.CTypeCast:findText(rootNode, "sbk_score");
	sbk_actionValue = _G.CTypeCast:findText(rootNode, "sbk_actionValue");
	sbk_server_score = _G.CTypeCast:findText(rootNode, "sbk_server_score");
	sbk_timer = _G.CTypeCast:findText(rootNode, "sbk_timer");
	sbk_timer_0 = _G.CTypeCast:findText(rootNode, "sbk_timer_txt");
	sbk_hero_panel = _G.CTypeCast:findImageView(rootNode, "sbk_hero_panel");
	sbk_buff = _G.CTypeCast:findImageView(rootNode, "sbk_buff");
	sbk_buffText = _G.CTypeCast:findText(rootNode, "sbk_buffText");
	sbk_timer_txt = _G.CTypeCast:findText(rootNode, "sbk_timer_txt");
	curserver_score_txt = _G.CTypeCast:findText(rootNode, "curserver_score_txt");

	sbk_buffText:setString(_G.TextManager():getText("cur_buff_txt"));
	sbk_timer_txt:setString(_G.TextManager():getText("recovery_after"));
	curserver_score_txt:setString(_G.TextManager():getText("server_score"));
	
	Image_119_0 = _G.CTypeCast:findImageView(rootNode,"Image_119_0")
	Image_120_0 = _G.CTypeCast:findImageView(rootNode,"Image_120_0")
	sbk_actionValue = _G.CTypeCast:findText(rootNode,"sbk_actionValue")

	rightLayoutTab[1] = Image_119_0
	rightLayoutTab[2] = Image_120_0
	rightLayoutTab[3] = sbk_actionValue
	
	
	if hasHandleIphoneX == false then
		hasHandleIphoneX = true
		_G.IphoneXHandleRight(rightLayoutTab,-30)	
	end
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)
	if _ue == _G.UE_SHOW then
		_G.sendC2SCmd("hollow:openMain");
		_G.SuperTools():showDamper_Net(true);
	elseif _ue == _G.UE_HIDE then
		this:hide();
		hasHandleIphoneX = false
	elseif _ue == _G.UE_UPDATE then
		if(this:isShow() == false) then return end;
		_G.sendC2SCmd("hollow:openMain");
		_G.SuperTools():showDamper_Net(true);

		--清除倒计时
		_G.SuperTools():removeCountDown("recoverTimer", this:getName());
		sbk_timer:setVisible(false);
		sbk_timer_0:setVisible(false); --“后恢复一点”
	elseif _ue == _G.UE_REAPOINT_UPDATE then 	
	
	end							
end

function onLoadJson(_result, _jsonString)
	if(_jsonString == nil) then
		return;
	end
	_G.print("===fuben_hongchoujun json:" .. _jsonString .. "===");
	local content = _G.cjson.decode(_jsonString);
	local serverScore = content["serverScore"];
	local points = content["points"];  --据点数据
	local leftRecoverTime = content["leftRecoverTime"];
	mTotalAction = content["totalAction"];

	sbk_server_score:setString(serverScore);
	sbk_hero_panel:setVisible(false);  --队伍panel
	sbk_buff:setVisible(false);
	sbk_buffText:setVisible(false);
	_G.SuperTools():removeUIEffect(this:getName());

	sbk_info_update();

	local tempArry = {}; --保存每个据点的显示类型
	for k, v in _G.pairs(points) do 
		tempArry[k] = v["showType"];
	end

	local isMine = false;  --自己占有据点
	mCityEffectUse = {};
	for k, v in _G.pairs(points) do
		local showType = v["showType"];
		local id = v["id"];
		local isShow = false;
		_G.print("k:" .. k);
		mCity[k]:setUserString("index", id);

		if(showType == 0) then  --无关的人占领

		elseif(showType == 1) then  --无人占领
		
		elseif(showType == 2) then  --自己占领
			isMine = true;
			isShow = true;
			sbk_hero_panel:setVisible(true);
			_G.SuperTools():playUiEffectNode(40125, mCity[k], this:getName());  --自己占领据点特效

			local myOccupier = v["myOccupier"];  --队伍数据
			local index = 1;
			for l, heros in _G.pairs(myOccupier["heros"]) do
				local tpId = heros["tpId"];
				local star = heros["star"];
				local skinId = heros["skinId"];
				local maxHp = _G.tonumber(heros["maxHp"]);
				local currentHp = _G.tonumber(heros["currentHp"]);

				local iconId = _G.HeroTable():getItemById(tpId).photoId;
				local kuangId = _G.getPinjieColor(star);
				local bgId = _G.getPinjieBackground(star);
				mItemHero[l]:setVisible(true);
				mItemIcon[l]:loadTexture(iconId);
				mItemKuang[l]:loadTexture(kuangId);
				mItemBg[l]:loadTexture(bgId);


				if(currentHp <= 0) then
					_G.SuperTools():batchSetColor(mItemHero[l],  _G.Color3B.GRAY);
					mItemHp[l]:setPercent(0);
				else
					_G.SuperTools():batchSetColor(mItemHero[l], _G.Color3B.WHITE);
					mItemHp[l]:setPercent(currentHp / maxHp * 100);
				end

				index = index + 1;
			end

			for i=index, 5 do
				mItemHero[i]:setVisible(false);
			end
		elseif(showType == 3) then  --同一公会占领
			isShow = true;
		elseif(showType == 4) then  --同一服务器占领
			isShow = true;
		end

		local hollowData = _G.HollowTable():getItemById(id);
		if(hollowData == nil) then return end;
		local icon = hollowData.icon;
		local name = hollowData.name;
		local point = hollowData.relatePoints;
		local relateroad = hollowData.relateroad;

		_G.print("icon:" .. icon);
		mCity[k]:loadTextureNormal(icon);
		mCity[k]:loadTexturePressed(icon);

		if(id == 21 and isShow ==true) then --主城是自己人的
			_G.SuperTools():playUiEffectNode(40106, mCity[k], this:getName());
			sbk_buff:setVisible(true);
			sbk_buffText:setVisible(true);
			sbk_buff:loadTexture(13004);
		elseif(id <= 20 and isShow == true) then
			_G.SuperTools():playUiEffectNode(40105, mCity[k], this:getName());
			local tab = _G.split(point, ",");
			for j,b in _G.pairs(tab) do 
				local type1 = _G.tonumber(tempArry[b+0]);  --showType
				if type1 >= 2 then -- 是连线
					local tab = _G.split(relateroad,",");
					local pos = tab[j];    --pos为特效id，也能计算特效索引id
					local id = pos - 40080;    
					mCityEffectUse[id] = pos;  
					_G.print("pos:" .. pos .. ";id:" .. id); 
				end
			end
		end
	end

	for k,v in _G.pairs(mCityEffectUse) do  --使用pairs而不是ipairs,便利table所有内容
		_G.print("k:" .. k .. ";v:" .. v);
		_G.print("effName:" .. mCityLineEffect[k]:getName());
		_G.SuperTools():playUiEffectNode(v, mCityLineEffect[k], this:getName());  --连线特效
	end

	_G.SuperTools():removeCountDown("recoverTimer", this:getName());
	if(leftRecoverTime == nil) then leftRecoverTime = 1000; end
	if(leftRecoverTime > 0 and isMine == false) then
		_G.SuperTools():createCountDown(leftRecoverTime, "recoverTimer", _G.UE_UPDATE, this:getName(), sbk_timer);
		sbk_timer:setVisible(true);
		sbk_timer_0:setVisible(true);
	else
		sbk_timer:setVisible(false);
		sbk_timer_0:setVisible(false);
	end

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
			srcUIName = "fuben_zhujiemian";
			_G.UIManager():FireEvent(_G.UE_HIDE, srcUIName);
		end
	end
end

function onClick(_sender)
	local name = _sender:getName();
	_G.print("name:" .. name);
	if(name == "sbk_back") then
		local srcUIName = this:getUserString("SrcUIName", true);
		if(srcUIName ~= nil) then
			_G.SuperTools():removeCountDown("recoverTimer", this:getName());
			_G.UIManager():FireEvent(_G.UE_SHOW, srcUIName);
			_G.SuperTools():removeAllCountDown(this:getName());
			this:close();
			hasHandleIphoneX = false
		end
	elseif(name == "sbk_help") then
		_G.print("======== help ==========");
		_G.UIManager():FireEvent1s(_G.UE_SHOW, "hongchoujunyaosai", "tanchu_zuiqiangwangzhe_guizeshuoming"); --tanchu_zuiqiangwangzhe_guizeshuoming 通用的规则说明界面
	elseif(name == "sbk_buy_actionValue") then
		_G.print("======== buy ==========");
		local manorPower = _G.UserManager():getManorPower();
		if(mTotalAction == manorPower) then
			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("cannotBuy"), "", "", "tanchukuang");
			return;
		end
		local msg = "hollow:buyAction";
		_G.sendC2SCmd(msg);
		_G.SuperTools():showDamper_Net(true);
	elseif(name == "sbk_shop") then
		_G.print("======== shop ==========");
		_G.UIManager():FireEvent1f(_G.UE_SHOW, 9, "zhujiemian_shangdian");
	elseif(name == "sbk_buff") then
		_G.print("======== buff ==========");
		_G.UIManager():FireEvent1f(_G.UE_SHOW , 920013, "Tips_jineng");
	else
		local index = _sender:getUserString("index");
		if(index ~= nil) then
			local msg = "hollow:openPoint:"..index; --打开据点界面
			_G.print(msg);
			_G.sendC2SCmd(msg);
			_G.SuperTools():showDamper_Net(true);
		end
	end
end

function sbk_info_update()  --更新行动力等数据
	local manorIntegral = _G.UserManager():getManorIntegral();  --积分
	local manorPower = _G.UserManager():getManorPower(); 	--行动力
	sbk_actionValue:setString(manorPower .. "/" .. mTotalAction);
	sbk_score:setString(manorIntegral);
end
