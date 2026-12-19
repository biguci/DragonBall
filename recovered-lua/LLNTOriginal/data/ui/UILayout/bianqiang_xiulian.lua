local mHeroBtnArry = {};
local mHeroAddArry = {};	--英雄加号控件
local mHeroArry = {};
local mHeroIconArry = {};	--英雄头像
local mHeroKuangArry = {};	--英雄头像框
local mHeroLvArry = {};		--英雄等级
local mHeroSelectArry = {};	--英雄选中框
local mHeroBgArry ={};
local mHeroInfoArry = {};
local mHeroRedPointArry = {};
local mCurLvAtt = {};
local mNextAttValue = {};
local mAttBarText = {};
local mAttBar = {};
local mCurLvAttriValue = {};
local mNextLvAttriValue = {};
local mAttriLv = {};

local mTeamIndex = -1;
local currHeroId = -1;

local mAttValue = 0;
local mHpValue = 0;
local mTotalValue = 0;  --登录下发初始化

local mCurIndex = 0; --连按操作的控件索引

local mRedPoint = {};
local mLvUp = 0; --升级等级
local mSelectedAttr = -1; --用于升级特效
local mAddValue = 50; --修炼值增加幅度

local rootNode
local xiullian_attValue
local xiullian_hpValue
local xiulian_value
local xiulian_attackEff
local xiulian_hpEff
local xiulian_lvUpEff

local hasRedPointAry = {}
local attrLvArr = {}

local xiulian_additionPanel;
local xiulian_additionBtn;
local xiulian_additionList;
local xiulian_additionTitle;
local xiulian_additionText1;
local xiulian_additionText2;

local xiulian_additionRichText1;
local xiulian_additionRichText1;

function init()
	rootNode = this:getLayout();

	mHeroIconArry[0] = _G.CTypeCast:findImageView(rootNode, "xiulian_heroIcon1");  --英雄位置上的头像图
	mHeroIconArry[1] = _G.CTypeCast:findImageView(rootNode, "xiulian_heroIcon2");
	mHeroIconArry[2] = _G.CTypeCast:findImageView(rootNode, "xiulian_heroIcon3");
	mHeroIconArry[3] = _G.CTypeCast:findImageView(rootNode, "xiulian_heroIcon4");
	mHeroIconArry[4] = _G.CTypeCast:findImageView(rootNode, "xiulian_heroIcon5");

	mHeroKuangArry[0] = _G.CTypeCast:findImageView(rootNode, "xiulian_heroKuang1"); --英雄位置上的头像框
	mHeroKuangArry[1] = _G.CTypeCast:findImageView(rootNode, "xiulian_heroKuang2");
	mHeroKuangArry[2] = _G.CTypeCast:findImageView(rootNode, "xiulian_heroKuang3");
	mHeroKuangArry[3] = _G.CTypeCast:findImageView(rootNode, "xiulian_heroKuang4");
	mHeroKuangArry[4] = _G.CTypeCast:findImageView(rootNode, "xiulian_heroKuang5");

	mHeroAddArry[0] = _G.CTypeCast:findImageView(rootNode, "fw_heroAdd1");
	mHeroAddArry[1] = _G.CTypeCast:findImageView(rootNode, "fw_heroAdd2");
	mHeroAddArry[2] = _G.CTypeCast:findImageView(rootNode, "fw_heroAdd3");
	mHeroAddArry[3] = _G.CTypeCast:findImageView(rootNode, "fw_heroAdd4");
	mHeroAddArry[4] = _G.CTypeCast:findImageView(rootNode, "fw_heroAdd5");

	mHeroLvArry[0] = _G.CTypeCast:findTextBMFont(rootNode, "xiulian_heroLv1");
	mHeroLvArry[1] = _G.CTypeCast:findTextBMFont(rootNode, "xiulian_heroLv2");
	mHeroLvArry[2] = _G.CTypeCast:findTextBMFont(rootNode, "xiulian_heroLv3");
	mHeroLvArry[3] = _G.CTypeCast:findTextBMFont(rootNode, "xiulian_heroLv4");
	mHeroLvArry[4] = _G.CTypeCast:findTextBMFont(rootNode, "xiulian_heroLv5");

	mHeroSelectArry[0] = _G.CTypeCast:findImageView(rootNode, "memberSelectBox_1");
	mHeroSelectArry[1] = _G.CTypeCast:findImageView(rootNode, "memberSelectBox_2");
	mHeroSelectArry[2] = _G.CTypeCast:findImageView(rootNode, "memberSelectBox_3");
	mHeroSelectArry[3] = _G.CTypeCast:findImageView(rootNode, "memberSelectBox_4");
	mHeroSelectArry[4] = _G.CTypeCast:findImageView(rootNode, "memberSelectBox_5");

	mHeroBtnArry[0] = _G.CTypeCast:findButton(rootNode, "fw_heroBtn1");
	mHeroBtnArry[1] = _G.CTypeCast:findButton(rootNode, "fw_heroBtn2");
	mHeroBtnArry[2] = _G.CTypeCast:findButton(rootNode, "fw_heroBtn3");
	mHeroBtnArry[3] = _G.CTypeCast:findButton(rootNode, "fw_heroBtn4");
	mHeroBtnArry[4] = _G.CTypeCast:findButton(rootNode, "fw_heroBtn5");

	mHeroArry[0] = _G.CTypeCast:findLayout(rootNode, "xiulian_hero1");
	mHeroArry[1] = _G.CTypeCast:findLayout(rootNode, "xiulian_hero2");
	mHeroArry[2] = _G.CTypeCast:findLayout(rootNode, "xiulian_hero3");
	mHeroArry[3] = _G.CTypeCast:findLayout(rootNode, "xiulian_hero4");
	mHeroArry[4] = _G.CTypeCast:findLayout(rootNode, "xiulian_hero5");

	mHeroBgArry[0] = _G.CTypeCast:findImageView(rootNode, "xiulian_heroBg1");
	mHeroBgArry[1] = _G.CTypeCast:findImageView(rootNode, "xiulian_heroBg2");
	mHeroBgArry[2] = _G.CTypeCast:findImageView(rootNode, "xiulian_heroBg3");
	mHeroBgArry[3] = _G.CTypeCast:findImageView(rootNode, "xiulian_heroBg4");
	mHeroBgArry[4] = _G.CTypeCast:findImageView(rootNode, "xiulian_heroBg5");

	mCurLvAttriValue[0] = _G.CTypeCast:findText(rootNode, "xiulian_curLvAttValue");
	mCurLvAttriValue[1] = _G.CTypeCast:findText(rootNode, "xiulian_curLvHpValue");

	mNextLvAttriValue[0] = _G.CTypeCast:findText(rootNode, "xiulian_nextLvAttValue");
	mNextLvAttriValue[1] = _G.CTypeCast:findText(rootNode, "xiulian_nextLvHpValue");

	mAttBarText[0] = _G.CTypeCast:findText(rootNode, "xiulian_attBarText");
	mAttBarText[1] = _G.CTypeCast:findText(rootNode, "xiulian_hpBarText");

	mAttBar[0] = _G.CTypeCast:findLoadingBar(rootNode, "xiulian_attBar");
	mAttBar[1] = _G.CTypeCast:findLoadingBar(rootNode, "xiulian_hpBar");

	mAttriLv[0] = _G.CTypeCast:findText(rootNode, "xiulian_attLv");
	mAttriLv[1] = _G.CTypeCast:findText(rootNode, "xiulian_hpLv");

	mRedPoint[1] = _G.CTypeCast:findImageView(rootNode, "xiulian_redPoint_1");
	mRedPoint[2] = _G.CTypeCast:findImageView(rootNode, "xiulian_redPoint_2");
	mRedPoint[3] = _G.CTypeCast:findImageView(rootNode, "xiulian_redPoint_3");
	mRedPoint[4] = _G.CTypeCast:findImageView(rootNode, "xiulian_redPoint_4");
	mRedPoint[5] = _G.CTypeCast:findImageView(rootNode, "xiulian_redPoint_5");

	xiullian_attValue = _G.CTypeCast:findText(rootNode, "xiullian_attValue");
	xiullian_hpValue = _G.CTypeCast:findText(rootNode, "xiullian_hpValue");
	xiulian_value = _G.CTypeCast:findText(rootNode, "xiulian_value");
	xiulian_attackEff = _G.CTypeCast:findImageView(rootNode, "xiulian_attackEff");
	xiulian_hpEff = _G.CTypeCast:findImageView(rootNode, "xiulian_hpEff");
	xiulian_lvUpEff= _G.CTypeCast:findImageView(rootNode, "xiulian_lvUpEff");
	xiulian_additionPanel = _G.CTypeCast:findLayout(rootNode, "xiulian_additionPanel")
	xiulian_additionBtn1 = _G.CTypeCast:findLayout(rootNode, "xiulian_additionBtn1")
	xiulian_additionBtn2 = _G.CTypeCast:findLayout(rootNode, "xiulian_additionBtn2")
	xiulian_additionList = _G.CTypeCast:findListView(rootNode, "xiulian_additionList")
	xiulian_additionTitle = _G.CTypeCast:findText(rootNode, "xiulian_additionTitle")
	xiulian_additionText1 = _G.CTypeCast:findText(rootNode, "xiulian_additionText1")
	xiulian_additionText2 = _G.CTypeCast:findText(rootNode, "xiulian_additionText2")

	xiulian_value_txt = _G.CTypeCast:findText(rootNode, "xiulian_value_txt")
	xiulian_tips_txt = _G.CTypeCast:findText(rootNode, "xiulian_tips_txt")
	xiulian_attack_txt =  _G.CTypeCast:findText(rootNode, "xiulian_attack_txt")
	xiulian_hp_txt = _G.CTypeCast:findText(rootNode, "xiulian_hp_txt")

	xiulian_additionRichText1 = _G.RichText:create(xiulian_additionText1);
	xiulian_additionRichText2 = _G.RichText:create(xiulian_additionText2);

	xiulian_value_txt:setString(_G.TextManager():getText("xiulian_value"));
	xiulian_tips_txt:setString(_G.TextManager():getText("xiulian_tips"));
	xiulian_attack_txt:setString(_G.TextManager():getText("xiulian_attack"));
	xiulian_hp_txt:setString(_G.TextManager():getText("xiulian_hp"));
	xiulian_additionTitle:setString(_G.TextManager():getText("xiulian_exaddup"))

end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)
	if(_ue == _G.UE_SHOW) then
		local index = xiulian_redPoint_check();
		if(index == -1) then
			index = 0;
		end
		local heroId = _G.TeamManager():getHeroIdByIndex(index);
		_G.TeamManager():setCurSelectHero(heroId);
		xiulian_initHeroData();
		xiulian_additionPanel:setVisible(false);
		this:show();
		-- Query tong diem tu luyen THAT tu server (mTotalValue mac dinh 0 neu khong hoi).
		-- hero:train:0:0:0 = chi doc, server tra UE_UPDATE_DATA(tongDiem, 0).
		_G.sendC2SCmd("hero:train:0:0:0");
	elseif(_ue == _G.UE_HIDE) then
		this:hide();
	elseif(_ue == _G.UE_UPDATE_DATA) then  
		_G.print("xiulian update ing");
		if(_arg0 == nil) then
			_G.print("xiulian update fail");
			return;
		end
		mTotalValue = _arg0;
		--if(_arg1 == -1) then return end  --服务器协议更新修炼值  
		if(_arg1 == nil or _arg1 == -1) then _arg1 = 0 end
		mLvUp = _arg1;
		xiulian_redPoint_check();

		if(this:isShow() == true) then
			_G.print("ui is show");
			xiulian_initHeroData();
		end
	elseif(_ue == _G.UE_RECEIVE_BROADCAST) then  --好像没用了
		_G.print("=================================UE_RECEIVE_BROADCAST====================");
		xiulian_redPoint_check();
		local heroIndex = _arg0;
		local heroId = _G.TeamManager():getHeroIdByIndex(heroIndex);
		if(heroId ~= "") then
			_G.TeamManager():setCurSelectHero(heroId);
			xiulian_initHeroData();
		end
	end
end

function onLoadJson(_result, _jsonString)
	_G.print("=============xiulian loadJson=============");
	if(_jsonString == nil) then
		return;
	end

	_G.print("jsonString:" .. _jsonString);
	local content = _G.cjson.decode(_jsonString);

	if(this:isShow() == false) then
		this:show();
	end
end

function xiulian_initHeroData()
	for i=1,5 do
		if(hasRedPointAry[i] == true) then
			mRedPoint[i]:setVisible(true);
		else
			mRedPoint[i]:setVisible(false);
		end
	end
	mTeamIndex = -1;
	currHeroId = -1;
	xiulian_value:setString(mTotalValue); 

	local teamLv = _G.UserManager():getLevel();
	local teamSize = _G.TeamManager():getMemberNum();
	_G.print("teamLv:" .. teamLv .. " teamSize:" .. teamSize);
	
	for i=0,#mHeroBtnArry do  --0~4
		local heroId = _G.TeamManager():getHeroIdByIndex(i)
		_G.print("heroId:" .. heroId);
		local unlockLv = _G.TeamSeatUnlockLvMap[i];

		mHeroAddArry[i]:loadTexture(5073);
		if teamLv >= unlockLv and heroId ~= "" then  			--队伍英雄存在，且队伍等级大于解锁等级
			local controlHero = _G.HeroManager():getHeroFromCallMap(heroId);
			local heroSt = controlHero:getProperty();
  			local heroData = heroSt:getHeroData();
			local photoId =  heroData.photoId;
			local spineId = heroData.cardSpineId;
			--local photoId = heroData:getPhotoId(subSpineId);

   			local starLv = heroSt:getStar();			--星阶
			--local rebirthLv = heroSt:getRebirthLv();	--转生等级
--			_G.print("hero starLv:" .. starLv .. ";rebirthLv" .. rebirthLv);
			local kuangIcon = _G.getPinjieColor(starLv); -- +rebirthLv);	
			local bgId = _G.getPinjieBackground(starLv);
			local lv = heroSt:getLevel();

			mHeroArry[i]:setVisible(true);  --fw_hero是icon、lv、kuang的父节点
			mHeroBtnArry[i]:setVisible(false);  --fw_button是add的父节点

			mHeroIconArry[i]:loadTexture(photoId);
			mHeroLvArry[i]:setString("LV" .. lv);
			mHeroKuangArry[i]:loadTexture(kuangIcon);
			
			mHeroBgArry[i]:loadTexture(bgId);
			mHeroInfoArry[i] = {};	 --存储5个英雄位的数据			
			mHeroInfoArry[i].HeroId = heroId;
			mHeroInfoArry[i].TeamIndex = i;
			mHeroInfoArry[i].SpineId = spineId; 
		else
			if teamLv < unlockLv then
				local content = "curLv is not enough!";
				mHeroBtnArry[i]:setColor(_G.Color3B.GRAY);
				mHeroAddArry[i]:loadTexture(5072);
				--mHeroBtnArry[i]:setEnabled(false);
			else
				_G.print("have empty space!");
				mHeroBtnArry[i]:setColor(_G.Color3B.WHITE);
				--mHeroBtnArry[i]:setEnabled(true);
			end

			mHeroArry[i]:setVisible(false);
			mHeroBtnArry[i]:setVisible(true);

			mHeroInfoArry[i] = {};				
			mHeroInfoArry[i].HeroId = "";
			mHeroInfoArry[i].TeamIndex = i;
			mHeroInfoArry[i].SpineId = "";			
		end
	end	

	local lastSelectedHeroId = _G.TeamManager():getCurSelectHero()  --获得当前选中的英雄
	_G.print("curSelectHero" .. lastSelectedHeroId);

	for i=0,#mHeroBtnArry do
		local heroId = mHeroInfoArry[i].HeroId;
		if heroId ~= "" then
			if lastSelectedHeroId ~= "" then
				if heroId == lastSelectedHeroId then
					_G.print("selected seat doesn't change ever");
					xiulian_heroBtn_onclick(i);  --当前选中不为空，遍历所有槽位（5个）,找到当前选中所在的index
					return;
				end
			else
				xiulian_heroBtn_onclick(i) --当前选中为空，设置循环中第一个不为空的英雄为选中
				return;
			end
		end
	end	
end

function xiulian_mainUI_update()
	--_G.SuperTools():removeAllSpine(xiulian_heroSpine);

	-- local spineId = mHeroInfoArry[mTeamIndex].SpineId;
	-- local heroId = mHeroInfoArry[mTeamIndex].HeroId;
	-- local index = mTeamIndex;

	-- _G.SuperTools():displaySpine(xiulian_heroSpine, spineId);

	local xiulianInfo = _G.TeamManager():getTeamXiulian(mTeamIndex);
	if(xiulianInfo == nil) then return end
	local xiulianAttriMaxLv = _G.XiulianTable():getXiulianAttrSize(0) - 1; --不同属性最高等级应该是一样的 -1,因为从0级开始

	mIsAttMax = false;
	mIsHpMax = false;
	attrLvArr = {};
	local attrExpArr = {};

	for i=0,1 do
		if(i==0) then
			attrLvArr[i] = xiulianInfo.attackLv;
			attrExpArr[i] = xiulianInfo.attackExp;
		elseif(i==1) then
			attrLvArr[i] = xiulianInfo.hpLv;
			attrExpArr[i] = xiulianInfo.hpExp;
		end
	end

	for i=0,1 do
		--修炼等级提升，播放特效(修炼等级提升时，修炼位置没有变，不用考虑位置相关问题)
		if(mSelectedAttr == i) then
			local fightPowerAddValue;
			local nowValue = _G.common_fightPower_calculate();
			local lastValue;
			if((mSelectedAttr == 0 or mSelectedAttr == 1) and mLvUp >0) then
				if(mSelectedAttr == 0) then 
					_G.SuperTools():playUiEffectNode(40079, xiulian_attackEff, this:getName());
					_G.TeamManager():updateXiulian(mTeamIndex, attrLvArr[0]-1, attrExpArr[0],attrLvArr[1],attrExpArr[1]);
					lastValue = _G.common_fightPower_calculate();
				else
					_G.SuperTools():playUiEffectNode(40080, xiulian_hpEff, this:getName());
					_G.TeamManager():updateXiulian(mTeamIndex, attrLvArr[0], attrExpArr[0],attrLvArr[1]-1,attrExpArr[1]);
					lastValue = _G.common_fightPower_calculate();
				end
				fightPowerAddValue = nowValue - lastValue;	
				_G.SuperTools():createGradientTips(xiulian_lvUpEff, "+"..fightPowerAddValue, 0, 0);

				--还原
				mLvUp = 0;  
				mSelectedAttr = -1;
				_G.TeamManager():updateXiulian(mTeamIndex,attrLvArr[0], attrExpArr[0],attrLvArr[1],attrExpArr[1]);
			else
				_G.print("no lvUp eff");
			end
		end


		_G.print("maxLv:" .. xiulianAttriMaxLv .. ";lv:" .. attrLvArr[i] .. ";exp:" .. attrExpArr[i]);
		if(xiulianAttriMaxLv >= attrLvArr[i] and attrLvArr[i] >= 0) then --att
			local attriData;
			local attriNextData;
			if(xiulianAttriMaxLv== attrLvArr[i]) then
				attriData = _G.XiulianTable():getItem(i, attrLvArr[i]);

				attriNextData = {};
				if(i == 0) then
					attriNextData.addValue = "attack," .. _G.TextManager():getText("xiulian_maxLv");
					mIsAttMax = true;
					
				elseif(i == 1) then
					attriNextData.addValue = "hpmaxadd," .. _G.TextManager():getText("xiulian_maxLv");
					mIsHpMax = true;
					
				end
				attrExpArr[i] = attriData.needExp;
				attriNextData.needExp = attriData.needExp;
			else
				attriData = _G.XiulianTable():getItem(i, attrLvArr[i]);
				attriNextData =  _G.XiulianTable():getItem(i, attrLvArr[i] + 1);  --未达到最高修炼等级要处理
			end

			local curAddValue = _G.split(attriData.addValue, ",");
			local nextAddValue = _G.split(attriNextData.addValue, ",");				

			if(xiulianAttriMaxLv > attrLvArr[i]) then
				mAttBarText[i]:setString(attrExpArr[i] .. "/" .. attriData.needExp);
			else
				mAttBarText[i]:setString(_G.TextManager():getText("xiulian_maxLv"));
			end

			mAttBar[i]:setPercent(attrExpArr[i] / attriData.needExp * 100);
			_G.print("attribute :" .. curAddValue[1]);
			_G.print("nextAttrbute value:" .. nextAddValue[2]);
			mCurLvAttriValue[i]:setString(curAddValue[2]);
			mNextLvAttriValue[i]:setString("+" .. nextAddValue[2]);
			mAttriLv[i]:setString("Lv." .. attrLvArr[i]);
		else
			return;
		end 
	end

	mAttValue = 0;
	mHpValue = 0;
	xiullian_attValue:setString(mAttValue);
	xiullian_hpValue:setString(mHpValue);

	-- --mTotalValue = ??  json？？
	-- mTotalValue = 999;
	-- xiulian_value_att:setString(mTotalValue);
	-- xiulian_value_hp:setString(mTotalValue);

end

function onClick(_sender)
	local name = _sender:getName();

	for i=0, #mHeroArry do
		if(name == mHeroArry[i]:getName()) then
			_G.print("this is aaaaaaaaa");
			xiulian_heroBtn_onclick(i);
			return;
		end
	end

	for k=0, #mHeroBtnArry do 
		if(name == mHeroBtnArry[k]:getName()) then
			xiulian_heroAdd_onClick(k);
			return;
		end
	end

	if(name == "xiulian_back") then
		this:close();
	elseif(name == "xiulian_get") then
		_G.UIManager():FireEvent(_G.UE_SHOW, "zhujiemian_xiulian_room");
	elseif(name == "xiullian_attBtn") then
		if(mIsAttMax == true) then
			local content = _G.TextManager():getText("xiulianLvMax");
			_G.UIManager():FireEvent3s(_G.UE_SHOW, content, "", "", "tanchukuang");
			mAttValue = 0;
			xiullian_attValue:setString(mAttValue);
			return;
		end
		if(mTotalValue == 0) then
			local content = _G.TextManager():getText("Goto");
			_G.UIManager():FireEvent3s(_G.UE_SHOW, content, "", "xiulianshi", "tanchukuang");
		elseif(mAttValue == 0) then
			local content = _G.TextManager():getText("Addexp");
			_G.UIManager():FireEvent3s(_G.UE_SHOW, content, "", "", "tanchukuang");
		end
		local msg = "hero:train:0:" .. mAttValue .. ":" .. mTeamIndex;  --update xiulian
		_G.sendC2SCmd(msg);

		mSelectedAttr = 0;  --记录下升级属性，用于升级特效处理
	elseif(name == "xiullian_hpBtn") then
		if(mIsHpMax == true) then
			local content = _G.TextManager():getText("xiulianLvMax");
			_G.UIManager():FireEvent3s(_G.UE_SHOW, content, "", "", "tanchukuang");
			mHpValue = 0;
			xiullian_hpValue:setString(mHpValue);
			return;
		end
		if(mTotalValue == 0) then
			local content = _G.TextManager():getText("Goto");
			_G.UIManager():FireEvent3s(_G.UE_SHOW, content, "", "xiulianshi", "tanchukuang");
		elseif(mHpValue == 0) then
			local content = _G.TextManager():getText("Addexp");
			_G.UIManager():FireEvent3s(_G.UE_SHOW, content, "", "", "tanchukuang");
		end
		local msg = "hero:train:1:" .. mHpValue .. ":" .. mTeamIndex;	 --update xiulian
		_G.sendC2SCmd(msg);

		mSelectedAttr = 1;
	elseif(name == "xiulian_additionBtn1") then
		xiulian_additionPanel:setVisible(true);
		showTrainAdditionContent();
	elseif(name == "xiulian_additionBtn2" or name =="xiulian_additionPanel") then
		xiulian_additionPanel:setVisible(false);
	end
end

function xiulian_heroBtn_onclick(_index)
	local heroId = mHeroInfoArry[_index].HeroId;

	--当前选中英雄 如果已经选过
	_G.print("curheroId" .. currHeroId);
	if currHeroId == heroId then
		_G.print("curheroId doesn't change");
		return
	end

	currHeroId = heroId;
	mTeamIndex = mHeroInfoArry[_index].TeamIndex;
	_G.TeamManager():setCurSelectHero(currHeroId);
	for j=0, 4 do
		mHeroSelectArry[j]:setVisible(false);
	end
	mHeroSelectArry[mTeamIndex]:setVisible(true);
	
	xiulian_mainUI_update();

end

function xiulian_heroAdd_onClick(_index)
	_G.print("fuck click" .. _index);
	local heroId = mHeroInfoArry[_index].HeroId;
	local teamIndex = mHeroInfoArry[_index].TeamIndex;
	local teamLv = _G.UserManager():getLevel();

	_G.print("heroId" .. heroId);
	if heroId == "" then  
		-- 解锁等级判断
		teamIndex = _G.tonumber(teamIndex);
		local unlockLv = _G.TeamSeatUnlockLvMap[teamIndex];

		if teamLv < unlockLv then     --等级不够弹出提示
			_G.print("wei jie suo");
			local content = _G.TextManager():getText2("lockLv",unlockLv)
			_G.UIManager():FireEvent3s(_G.UE_SHOW, content, "", "", "tanchukuang");
			return
		else
			local heroCallSize = _G.HeroManager():getHeroToCallSize();  --?
			local teamSize = _G.TeamManager():getMemberNum();
			local index = 0;
			for i=0,teamSize-1 do
				local heroId = _G.TeamManager():getHeroIdByIndex(i);
				if heroId ~= "" then
					index = index + 1;
				end
			end
		
			if heroCallSize < index+1 then 
				local content = _G.TextManager():getText("nohero");
				--local msg = "drawCard:opne:1";
				_G.UIManager():FireEvent3s(_G.UE_SHOW, content, "", "", "tanchukuang");--msg, "tanchukuang");
				--_G.UIManager():FireEvent(_G.UE_SHOW, "bianqiang_niudan");
			else			 
				_G.print("xuan ze ying xiong");
				_G.UIManager():FireEvent1s1f(_G.UE_SHOW, "newMember", teamIndex, "tanchu_shangzhenxuanze_yxhb");
			end
			return
		end
	end
end

function onTouch(_sender, _type)
	local name = _sender:getName();
	_G.print("name:" .. name);
	if _G.SuperTools():hasTag(name, "xiulian_changeValue") == true then
		mCurIndex = _G.SuperTools():getNumByWidgetName(name, "_");
		if _G.SuperTools():setDribble(_type, "changeValue", this) == true then
			changeValue();
		end
	end
end

function changeValue()
	_G.print("curIndex:" .. mCurIndex);
	local btnIndex = mCurIndex;
	if(btnIndex == 1 or btnIndex == 2) then
		mAddValue = _G.math.floor(attrLvArr[0] / 10) * 100 + 100;
	elseif(btnIndex == 3 or btnIndex == 4) then
		mAddValue = _G.math.floor(attrLvArr[1] / 10) * 100 + 100;
	end
 	local content = "";
	if(btnIndex == 1) then
		if(mAttValue > 0) then
			if(mAttValue - mAddValue >= 0) then
				mAttValue = mAttValue -mAddValue;
			else
				mAttValue = 0;
			end
			xiullian_attValue:setString(mAttValue);
		end
	elseif(btnIndex == 2) then
		if(mTotalValue == 0) then
			content = _G.TextManager():getText("Goto");
			_G.UIManager():FireEvent3s(_G.UE_SHOW, content, "", "xiulianshi", "tanchukuang");
			return;
		end
		if(mAttValue < mTotalValue) then
			if(mAttValue + mAddValue <= mTotalValue) then
				mAttValue = mAttValue + mAddValue;
			else
				mAttValue = mTotalValue;
			end
			xiullian_attValue:setString(mAttValue);
		end
	elseif(btnIndex == 3) then
		if(mHpValue > 0) then
			if(mHpValue - mAddValue >= 0) then
				mHpValue = mHpValue -mAddValue;
			else
				mHpValue = 0;
			end
			xiullian_hpValue:setString(mHpValue);
		end
	elseif(btnIndex == 4) then
		if(mTotalValue == 0) then
			content = _G.TextManager():getText("Goto");
			_G.UIManager():FireEvent3s(_G.UE_SHOW, content, "", "xiulianshi", "tanchukuang");
			return;
		end
		if(mHpValue < mTotalValue) then
			if(mHpValue + mAddValue <= mTotalValue) then
				mHpValue = mHpValue + mAddValue;
			else
				mHpValue = mTotalValue;
			end
			xiullian_hpValue:setString(mHpValue);
		end
	end
end

function xiulian_redPoint_check()
	--判断总修炼值是否够升级
	--默认选中能够升级的英雄
	local lv = _G.UserManager():getLevel();
	local teamMemberSize = _G.TeamManager():getMemberNum();
	hasRedPointAry = {};  --保存红点状态
	for i=1,5 do
		--mRedPoint[i]:setVisible(false);
		hasRedPointAry[i] = false;
		local heroId = _G.TeamManager():getHeroIdByIndex(i-1);
		if(heroId ~= "" and lv >= _G.TeamSeatUnlockLvMap[i-1] and mTotalValue ~= 0) then  --有红点的基本条件：有英雄和解锁坑位和总修炼值
			local xiulianInfo = _G.TeamManager():getTeamXiulian(i-1);
			if(xiulianInfo == nil) then return end  --error
			local xiulianAttriMaxLv = _G.XiulianTable():getXiulianAttrSize(0) - 1; --不同属性最高等级应该是一样的 -1,因为从0级开始

			for j=0,1 do
				local attrtType = j;
				local attriLv
				local attriExp 
				local attriData
				if(j==0) then
					attriLv =xiulianInfo.attackLv;
					attriExp =xiulianInfo.attackExp;
				elseif(j==1)then
					attriLv =xiulianInfo.hpLv;
					attriExp =xiulianInfo.hpExp;
				end
				attriData = _G.XiulianTable():getItem(attrtType, attriLv);
				if(attriLv < xiulianAttriMaxLv and attriData.needExp - attriExp <= mTotalValue) then
					hasRedPointAry[i] = true;
					--mRedPoint[i]:setVisible(true);
				end
			end
		end
	end

	local hasRedPoint = false;  --main 
	local index = -1;
	for j=1,5 do
		if(hasRedPointAry[j] == true) then
			local heroId = _G.TeamManager():getHeroIdByIndex(j-1);
			if(heroId ~= "") then
				hasRedPoint = true;
				index = j-1;
				if(this:isShow() == false) then
					_G.TeamManager():setCurSelectHero(heroId);
				end
				
				break;
			end
		end
	end

	if(hasRedPoint == true and _G.UserManager():getLevel() >= _G.SYS_OPENLV_HEROTRAIN) then
		_G.UIManager():FireEvent2f(_G.UE_REAPOINT_UPDATE, 26, 1, "main");
		_G.print("xiulian redPoint show")
	else
	 	_G.UIManager():FireEvent2f(_G.UE_REAPOINT_UPDATE, 26, 0, "main");
	 	_G.print("xiulian redPoint hide")
	end

	return index;
end

function showTrainAdditionContent()
	local xiulianStr = _G.TeamManager():getTeamXiulian(mTeamIndex);
	if(xiulianStr == "-1") then 
		return 
	end

	local additionLv  --修炼激活等级
	local attLv = _G.math.floor(attrLvArr[0] / 5) * 5;
	local hpLv = _G.math.floor(attrLvArr[1] / 5) * 5;
	local additionLv = compareLv(attLv, hpLv);  --0/5/10/15……
	_G.print("additionlv:" .. additionLv);

	--当前激活加成
	local addition = _G.TrainAdditionTable():getItemByLv(additionLv);  --"attack,1%,1;hpmaxadd,1%";
	local additionStr = addition.attribute;
	local additionArry = {};
	local additionData;
	_G.print("additionStr:" .. additionStr);
	additionData = _G.split(additionStr, ";");
	for k, v in _G.pairs(additionData) do
		if(k>2) then  --加成属性有两个
		 	break;
		end
		_G.print("v:" .. v);
		local tab = _G.split(v, ",");
		additionArry[k] = {}
		additionArry[k].attr = xiulian_TranslateForAttr(tab[1]);
		additionArry[k].value = tab[2];
	end
	xiulian_additionRichText1:setString("#D5C779" .. additionArry[1].attr .. "#00FF0A+" .. additionArry[1].value .. "  #D5C779" .. 
		additionArry[2].attr .. "#00FF0A+" .. additionArry[2].value .."#FFFF00(".. _G.TextManager():getText("gongji") .."LV" .. additionLv .. ",".. _G.TextManager():getText("shengming").."LV" .. additionLv .. ")");
	--xiulian_additionRichText1:setColor(_G.Color3B.GREEN);

	--下一等级激活
	local additionStr2 = nil;
	addition = _G.TrainAdditionTable():getItemByLv(additionLv+5); --下一等级加成  --"attack,1%,1;hpmaxadd,1%"
	if(addition == nil) then --最高级
		xiulian_additionText2:setVisible(false);
		return;
	else
		xiulian_additionText2:setVisible(true);
		additionStr2 = addition.attribute;
	end
	additionArry = {};
	additionData = _G.split(additionStr2, ";");
	for k, v in _G.pairs(additionData) do
		if(k>2) then 
		 		break;
		end
		local tab = _G.split(v, ",");
		additionArry[k] = {}
		additionArry[k].attr = xiulian_TranslateForAttr(tab[1]);
		additionArry[k].value = tab[2];
	end
	xiulian_additionRichText2:setString(additionArry[1].attr .. "+" .. additionArry[1].value .. "  " .. additionArry[2].attr .. "+" .. additionArry[2].value ..
			"(".. _G.TextManager():getText("gongji") .."LV" .. additionLv+5 .. ",".. _G.TextManager():getText("shengming") .."LV" .. additionLv+5 .. ")");
	xiulian_additionRichText2:setTextColor(_G.Color3B.GRAY);
end

function compareLv(a,b)
	if(a<b) then
		return a;
	else
		return b;
	end
end

function xiulian_TranslateForAttr(_attr)
	if(_attr == "attack") then 
		return _G.TextManager():getText("gongji")   --攻击
	elseif(_attr == "hpmaxadd") then 
		return _G.TextManager():getText("shengming")  --生命
	else
		return _G.TextManager():getText("xiulian_shuxing")         --属性
	end
end