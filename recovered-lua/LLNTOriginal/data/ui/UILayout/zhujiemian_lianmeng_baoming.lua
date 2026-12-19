
local flat = 0;
local mAllDataTab = {};
local rowItemCount = 3;
local flatTab = {};
local inTeamTab = {};
local teamItemEntryList = {};
local cancelSelectBoxList = {};
local starTab = {};
local tmpIdTab = {};
function init()
	local thisLayout = this:getLayout();
	layer = _G.UIManager():getUIViewByName("Item_beibao_yingxiong"):getLayout():findChildByName("itemLayout");
	heroItem = _G.CTypeCast:cast_Layout(layer);

	sign_up_ok = _G.CTypeCast:findButton(thisLayout, "sign_up_ok");
	ysbm_back = _G.CTypeCast:findButton(thisLayout, "ysbm_back");
	all_condition = _G.CTypeCast:findButton(thisLayout, "all_condition");
	all_condition_txt = _G.CTypeCast:findImageView(thisLayout, "all_condition_txt");
	star7 = _G.CTypeCast:findButton(thisLayout, "star7");
	star7_txt = _G.CTypeCast:findImageView(thisLayout, "star7_txt");
	star6 = _G.CTypeCast:findButton(thisLayout, "star6");
	star6_txt = _G.CTypeCast:findImageView(thisLayout, "star6_txt");
	star5 = _G.CTypeCast:findButton(thisLayout, "star5");
	star5_txt = _G.CTypeCast:findImageView(thisLayout, "star5_txt");
	star4 = _G.CTypeCast:findButton(thisLayout, "star4");
	star4_txt = _G.CTypeCast:findImageView(thisLayout, "star4_txt");
	hero_list = _G.CTypeCast:findListView(thisLayout, "hero_list");
	list_cover = _G.CTypeCast:findImageView(thisLayout, "list_cover");

	lmbm_tips_txt = _G.CTypeCast:findText(thisLayout, "lmbm_tips_txt");
	lmbm_tips_txt:setString(_G.TextManager():getText("lmbm_tips"))


	local heroText = _G.CTypeCast:findText(heroItem, "name");
	if heroText:findChildByName("name_richText") == nil then 
		_G.RichText:create(heroText, true);  
	end
	
	
	for i = 1, 5 do
		
		cancelSelectBoxList[i] = _G.CTypeCast:findButton(thisLayout, "cancel_btn"..i);
		
		teamItemEntryList[i] = {};
		teamItemEntryList[i][0] = _G.CTypeCast:findImageView(thisLayout, "bg"..i);
		teamItemEntryList[i][1] = _G.CTypeCast:findImageView(thisLayout, "icon"..i);
		teamItemEntryList[i][2] = _G.CTypeCast:findImageView(thisLayout, "kuang"..i);
		
	end
	for k,v in _G.pairs(cancelSelectBoxList) do 
		v:setVisible(false);
	end	
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)

	if _ue == _G.UE_SHOW then
		this:show();
		starTab = {};
		tmpIdTab = {};
		inTeamTab = {};
		flatTab = {0,0,0,0,0};
		flat = 0;
		list_init(flat);
		button_init()
		all_condition:setEnabled(false);
		all_condition_txt:loadTexture("8457");		
		list_cover:setVisible(false);	
		for i=1,5 do
			cancelSelectBoxList[i]:setVisible(false);
		end	
	elseif _ue == _G.UE_HIDE then
		this:hide();
	elseif _ue == _G.UE_RECEIVE_BROADCAST then
		
	end

end

function onLoadJson(_result, _jsonString)
	_G.print(_jsonString)

	
	this:show();
end

function onClick(_sender)
	local name = _sender:getName();
	if name == "ysbm_back" then 
		--this:hide();
		this:close();
		_G.sendC2SCmd("tongWar:openMain")
	elseif name == "sign_up" then 
		_G.UIManager():FireEvent(_G.UE_SHOW,"zhujiemian_lianmeng_baoming");
	elseif name == "star7" then 
		flat = 7;
		list_init(flat);
		button_init()
		star7:setEnabled(false);		
		star7_txt:loadTexture("8495")
	elseif name == "star6" then 
		flat = 6;
		list_init(flat);
		button_init()
		star6:setEnabled(false);
		star6_txt:loadTexture("8497")
	elseif name == "star5" then 
		flat = 5;
		list_init(flat);
		button_init()
		star5:setEnabled(false);	
		star5_txt:loadTexture("8499")
	elseif name == "star4" then 
		flat = 4;
		list_init(flat);
		button_init()
		star4:setEnabled(false);
		star4_txt:loadTexture("8501")		
	elseif name == "all_condition" then 
		flat = 0;
		list_init(flat);
		button_init()
		all_condition:setEnabled(false);
		all_condition_txt:loadTexture("8457")
	elseif name == "cancel_btn1" then 
		cancel_deal(1);
	elseif name == "cancel_btn2" then 
		cancel_deal(2);
	elseif name == "cancel_btn3" then 
		cancel_deal(3);
	elseif name == "cancel_btn4" then 
		cancel_deal(4);
	elseif name == "cancel_btn5" then 
		cancel_deal(5);				
	elseif name =="sign_up_ok" then 	
		if #inTeamTab == 0 then 
			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("selectOneHero"), "", "", "tanchukuang");
			return;
		else	
			local heroIdStr = "";
			for k,v in _G.pairs(inTeamTab) do 
				heroIdStr = heroIdStr..v.."#";
			end	
			_G.print("#inTeamTab:"..#inTeamTab)
			_G.print("sign up hero str-----:"..heroIdStr)
			_G.sendC2SCmd("tongWar:preliminarySign:"..heroIdStr)
			this:hide();
			_G.sendC2SCmd("tongWar:openMain");	
		end	

	end	
end

function cancel_deal(_index)
	cancelSelectBoxList[_index]:setVisible(false);
	local bagId = cancelSelectBoxList[_index]:getUserString("id");
	local starLv = cancelSelectBoxList[_index]:getUserString("starlv");
	local tmpheroId = cancelSelectBoxList[_index]:getUserString("tmpheroId");

	_G.print("i am bagid=="..bagId)
	for k,v in _G.pairs(tmpIdTab) do 
		_G.print("tmpIdTab[k]===================="..tmpIdTab[k])
		_G.print("tmpheroId===================="..tmpheroId)
		if _G.tonumber(tmpheroId) == _G.tonumber(tmpIdTab[k]) then
			_G.print("====================================is right");
			_G.table.remove(tmpIdTab,k);
		end	
	end
	for k,v in _G.pairs(inTeamTab) do 
		if inTeamTab[k] == bagId then
			_G.table.remove(inTeamTab,k);
		end	
	end	
	for k,v in _G.pairs(starTab) do 
		if starTab[k] == starLv then
			_G.table.remove(starTab,k);
		end	
	end	

	flatTab[_index] = 0;
	list_init(flat);
end	

function button_init()
	all_condition:setEnabled(true);
	star7:setEnabled(true);
	star6:setEnabled(true);
	star5:setEnabled(true);
	star4:setEnabled(true);
	all_condition_txt:loadTexture("8456")
	star4_txt:loadTexture("8500")	
	star5_txt:loadTexture("8498")
	star6_txt:loadTexture("8496")
	star7_txt:loadTexture("8494")
end	

function list_init(_flat)

	local size = 0;
	_G.HeroManager():allHero();
    size = _G.HeroManager():getHeroPropertySize();
    mAllDataTab = {};
	local tmpIndex = 1;
	local tmpDataTab = {}
	for i=0,size-1 do
		local heroSt = _G.HeroManager():getHeroPropertyByIndex(i);
		local heroId = heroSt:getInstanceId();
		local tmpheroId = heroSt:getHeroId();
		local isKeepMine = heroSt:getKeepMine();	
		local starlv = heroSt:getStar();
		local rebirthLv = heroSt:getRebirthLv();
		local controlHero = _G.HeroManager():getHeroFromCallMap(heroId);
		local hasAddfightData = controlHero:getFightDataForView(true);	--加装备buff的数据
		local fightPower = hasAddfightData.fightPower;	--战斗力

		local itemData = {}
		itemData.index = i; -- 索引
		itemData.bagId = heroId; -- 唯一id
		itemData.tmpheroId = tmpheroId;
		itemData.selected = false; -- 是否选中
		itemData.keepMine = isKeepMine; -- 是否守矿中
		itemData.starlv = starlv   --星级
		itemData.rebirthLv = rebirthLv;  --转生等级
		itemData.fightPower = fightPower; --战力
		if _flat == 0 then 
			_G.table.insert(tmpDataTab, itemData)
		else 
			if starlv == _flat then
				_G.table.insert(tmpDataTab, itemData)
			end	
		end	
	end
	local outTeamTab = {};
	if #inTeamTab ~= 0 then
		for k,v in _G.pairs(inTeamTab) do 
			for o,p in _G.pairs(tmpDataTab) do 
				_G.print("-------------------==============="..inTeamTab[k])
				if p.bagId == inTeamTab[k] then
					_G.table.remove(tmpDataTab,o)
				end	
			end	
		end	
	end
	for k,v in _G.pairs(tmpDataTab) do
		mAllDataTab[tmpIndex] = v;
		mAllDataTab[tmpIndex].index = tmpIndex;
		tmpIndex = tmpIndex + 1;
	end
	for k,v in _G.pairs(tmpDataTab) do 
		_G.print(v.fightPower);
	end	
	_G.print("===============================");
	_G.table.sort(mAllDataTab,hero_sort);
	for k,v in _G.pairs(mAllDataTab) do 
		_G.print(v.fightPower);
	end	
	hero_list:removeAllItems();
	if mAllDataTab[1] ~= nil then 
		--mAllDataTab索引从0开始，#mAllDataTab + 1才是显示物品数
		local colNum = _G.math.ceil((#mAllDataTab + 1)/ rowItemCount); 
		--table作为child被add到listview上，pushbackCustomItem参数是widget
		curTableView = _G.CustomTableView:create(hero_list, colNum, heroItem, rowItemCount); 
	end
	_G.print(size);
	for k,v in _G.pairs(flatTab) do 
		_G.print(v);
	end	
end	


--英雄解析
function beibao_right_dataParse_hero( _itemData, needItem)
	local index = _itemData.index;
	local heroId = _itemData.bagId;
	local selected = _itemData.selected;
	local isKeepMine = _itemData.keepMine;

	local controlHero = _G.HeroManager():getHeroFromCallMap(heroId);
	local heroSt = controlHero:getProperty();
	local heroIdClientId = heroSt:getHeroId();
	
	local heroData = heroSt:getHeroData();
	local subSpineId = heroSt:getUseSubSpineId();		
--	local photoId = heroData:getPhotoId(subSpineId);   
	local photoId = heroData.photoId;
	local name = heroData.name;
	local starLv = heroSt:getStar();
	local rebirthLV = heroSt:getRebirthLv();
	local kuangIcon = _G.getPinjieColor(starLv);
	local bgIcon = _G.getPinjieBackground(starLv);
    local pinjie = heroSt:getPinjie();
    local heroType = heroData.type;-- 英雄类型
    local heroLv = heroSt:getLevel();   --
	local strengthenLv = heroSt:getStrengthenLv();
	
	local hasAddfightData = controlHero:getFightDataForView(true);	--加装备buff的数据
	local fightPower = hasAddfightData.fightPower;	--战斗力
	

	local photoImage = _G.CTypeCast:findImageView(needItem, "photo");
	local heroLvText = _G.CTypeCast:findTextBMFont(needItem, "heroLv");
	local selectImage = _G.CTypeCast:findImageView(needItem, "selected");
	local selectKuang = _G.CTypeCast:findImageView(needItem, "selectedKuang");
	local isInTeamImage = _G.CTypeCast:findImageView(needItem, "isInTeam");
	local strengthenLvText = _G.CTypeCast:findTextBMFont(needItem, "strengthenLv");
	local strengthenLvBg = _G.CTypeCast:findImageView(needItem, "strengthenLvBg");
	local kuangImage = _G.CTypeCast:findImageView(needItem, "kuang");
	local bgImage = _G.CTypeCast:findImageView(needItem, "background");
	local nameText = _G.CTypeCast:findRichText(needItem, "name_richText");
--	local nameText = _G.CTypeCast:findText(needItem, "name");
	
	photoImage:loadTexture(photoId);	
	kuangImage:loadTexture(kuangIcon);
	bgImage:loadTexture(bgIcon);
	heroLvText:setText("LV ".. heroLv);
	strengthenLvText:setText("+"..strengthenLv);
	
	if rebirthLV > 0 then 
		name = name .. " #26FEF1"..rebirthLV .. " chuyển";
	end
	if strengthenLv > 0 then 
		name = name .. " #26FEF1+" .. strengthenLv;
	end
	nameText:setText(name);
	
	local isInTeam = _G.TeamManager():isExistInTeam(heroId);
	local isInFriend =  _G.TeamManager():isExistInFriends(heroId);

	isInTeamImage:setVisible(false);
	
	if selected == true then 
		selectImage:setVisible(false);
		selectKuang:setVisible(true);
	else	
		selectImage:setVisible(false);
		selectKuang:setVisible(false);
	end
	if strengthenLv > 0 then
		strengthenLvBg:setVisible(true);
	else
		strengthenLvBg:setVisible(false);
	end
	
--	needItem:setTag(1);
	needItem:setUserString("bagId", heroId);
	needItem:setUserString("star",starLv)
	--needItem:setUserString("star",starLv)
	needItem:setVisible(true);
	
end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	--_sender 对应list , _touchSender 对应点中的控件 

end

function setTableViewCell(_layout, _row)
	
	_G.print("row = ".._row);
	_G.print("layout name = ".._layout:getName());
	
		
	--一开始将当前选择设为第一个
	if mCurIndex == -1 and _row == 0 then 
		local item = _layout:getChildByName("0");
		item = _G.CTypeCast:cast_Layout(item);
		mCurItem = item;
	end
	
	for i=0, rowItemCount-1 do
		local index = _row * rowItemCount + i;
		local item = _layout:getChildByName(""..i);
		item = _G.CTypeCast:cast_Layout(item);
		
		if index+1 <= #mAllDataTab then 		
			beibao_right_dataParse_hero( mAllDataTab[index+1], item)
		else
			item:setVisible(false);
		end
	end
end

function CustomTableViewCell_onTouch(_touchWidget, _row, _itemLayout)
	
	local col = _touchWidget:getUserString("MyIndex"); --名字就是列
	_G.print("row: " .. _row);
	_G.print("col: " .. col);
	list_cover:setVisible(true);
	_G.MyTimer():registerAgent("Key1", "cover", this:getName(), 0.5, 1, false);
	local index = _row * rowItemCount + _G.tonumber(col);
	hero_select(_touchWidget,index, _itemLayout);
end

function cover()
	list_cover:setVisible(false);
end	

function hero_select(_touchWidget,_index,_itemLayout)
	local bagId = mAllDataTab[_index+1].bagId;
	local starLv = _touchWidget:getUserString("star")
	local tmpheroId = mAllDataTab[_index+1].tmpheroId;
	_G.print("starLv===="..starLv);
	_G.print(heroId);
	
	local controlHero = _G.HeroManager():getHero(bagId);
	local heroSt = controlHero:getProperty();

	local heroData = heroSt:getHeroData()
	local photoId = heroData.photoId
	local heroId = heroData.id
	startLv = heroSt:getStar()

--	
	local mitembgId = _G.getPinjieBackground(startLv);
	local mitemkuangId = _G.getPinjieColor(startLv);
	for k,v in _G.pairs(flatTab) do 
		if v == 0 then
			if #starTab == 0 then 
				starTab[1] = starLv;
				_G.table.insert(inTeamTab,bagId);
				_G.table.insert(tmpIdTab,tmpheroId);
				cancelSelectBoxList[k]:setUserString("id",bagId)
				cancelSelectBoxList[k]:setUserString("starlv",starLv)
				cancelSelectBoxList[k]:setUserString("tmpheroId",tmpheroId)
				cancelSelectBoxList[k]:setVisible(true)
				teamItemEntryList[k][0]:loadTexture(mitembgId)
				teamItemEntryList[k][1]:loadTexture(photoId)
				teamItemEntryList[k][2]:loadTexture(mitemkuangId)
				flatTab[k] = 1;
				break;
			else
				for o,p in _G.pairs(starTab) do 
					if starTab[o] == starLv then
						for i,j in _G.pairs(tmpIdTab) do
							if tmpIdTab[i] == tmpheroId then
								_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("sameHero"), "", "", "tanchukuang");

								return;
							end	
								
						end	
						_G.table.insert(starTab,starLv);
						_G.table.insert(inTeamTab,bagId);
						_G.table.insert(tmpIdTab,tmpheroId);
						cancelSelectBoxList[k]:setUserString("id",bagId)
						cancelSelectBoxList[k]:setUserString("starlv",starLv)
						cancelSelectBoxList[k]:setUserString("tmpheroId",tmpheroId)
						cancelSelectBoxList[k]:setVisible(true)
						teamItemEntryList[k][0]:loadTexture(mitembgId)
						teamItemEntryList[k][1]:loadTexture(photoId)
						teamItemEntryList[k][2]:loadTexture(mitemkuangId)
						flatTab[k] = 1;
						break;
					else
						_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("sameStar"), "", "", "tanchukuang");
						break;
					end	

				end	
				break;
			end	
		end	
	end	

	list_init(flat);
end	

function hero_sort(_a, _b)
	local r;
	r = _a.fightPower > _b.fightPower;
	return r;
end	