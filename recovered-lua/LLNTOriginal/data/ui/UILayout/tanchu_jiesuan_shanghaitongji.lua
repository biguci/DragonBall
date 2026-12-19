--widget
local rootNode = nil;
local mItem = {};
local mTxAry = {};
local mTxKuangAry = {};
local mNumAry = {};
local mBarAry = {};
local mExAry = {};

--data
local mHeroDamage = {};
local mEnemyDamage = {};

function init()
	rootNode = this:getLayout();

	for i=1,10 do
		mItem[i] = _G.CTypeCast:findLayout(rootNode, "shtj_item" .. i);
		mTxAry[i] = _G.CTypeCast:findImageView(rootNode, "shtj_tx" .. i); 
		mTxKuangAry[i] = _G.CTypeCast:findImageView(rootNode, "shtj_txKuang" .. i);
		mNumAry[i] = _G.CTypeCast:findText(rootNode, "shtj_num" .. i);
		mBarAry[i] = _G.CTypeCast:findLoadingBar(rootNode, "shtj_bar" .. i);
		mExAry[i] = _G.CTypeCast:findImageView(rootNode, "shtj_ex" .. i);
	end
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)
	if _ue == _G.UE_SHOW then
		shanghaitongji_set();
		this:show();
	elseif _ue == _G.UE_HIDE then
		this:hide();	
	elseif(_ue == _G.UE_UPDATE_DATA) then
		_G.print("this is shanghaitongji!!!!");
		shanghaitongji_info();
	end
end

function onLoadJson(_result, _jsonString)

end

function onClick(_sender)
	local name = _sender:getName();
	_G.print("widget name: " .. name);
	if(name == "shanghaitongji_close") then
		this:close();
	end
end

function exit()
	mHeroDamage = {};
	mEnemyDamage = {};
end

function shanghaitongji_info()
	--info setting
	mHeroDamage = {};
	mEnemyDamage = {};

	--heroDamage
	local index = 1;
	local heroWaveCount = 1;
	local heroCount = _G.GameMachine():getMyEnemydataSize(0);
	_G.print("heroWaveCount:" .. heroWaveCount .. "; heroCount:" .. heroCount);
	for i = 0,heroWaveCount - 1 do		
		for loop=0,heroCount-1 do
			local mHeroData = _G.GameMachine():getMyEnemydata(i, loop);
			if(mHeroData ~= nil) then
				local emId = mHeroData.templateId;
				local heroId = mHeroData.shareId;
				local damage = _G.GameMachine():getHeroDamgeById(emId);
				local star = 5;
				if(mHeroData.heroData == nil) then
					if(mHeroData.monsterData ~= nil) then
						_G.print("my god ~~~~~~~~~~");
					end
					_G.print("why heroData is nil");
				else
					star = mHeroData.heroData.star;
					_G.print("heroData is not nil");
				end

			-- local emId = _G.GameMachine():getHeroRealId(i,loop);
			-- local heroId = _G.GameMachine():getHeroId(i,loop);
			-- local damage = _G.GameMachine():getHeroDamgeById(emId);
				_G.print("heroEmId:" .. emId .. "; heroId:" .. heroId .. ";heroDamage:" .. damage .. ";star:" .. star);
		
				local tab = {};
				tab[1] = damage;
				tab[2] = heroId;
				tab[3] = emId;
				tab[4] = star;
				_G.table.insert(mHeroDamage,tab)
				index = index + 1;
			end
		end
	end

	if( heroCount <= 0 or heroWaveCount <= 0) then
		local fighterCount = _G.TeamManager():getMemberNum();
		_G.print("fighterCount:" .. fighterCount);
		for loop =0, fighterCount -1 do 
			local heroId = _G.TeamManager():getHeroIdByIndex(loop);
			_G.print("heroId:" .. heroId);
			local controlHero = _G.HeroManager():getHero(heroId);
			local emId = 0;
			if(controlHero ~= nil) then
				local heroProperty = controlHero:getProperty();
				local heroData = heroProperty:getHeroData();
				emId = heroData.id;
				_G.print("hero emId:" .. emId);
				local damage = _G.GameMachine():getHeroDamgeById(emId);
				_G.print("hero damage:" .. damage);
				local star = heroProperty:getStar();

				local tab = {};
				tab[1] = damage;
				tab[2] = emId;
				tab[3] = emId;
				tab[4] = star;
				_G.table.insert(mHeroDamage,tab)
				index = index + 1;
			end
		end
	end

	if(mHeroDamage ~= nil) then
		_G.table.sort( mHeroDamage, shanghaitongji_sort);
		if(mHeroDamage[1] ~= nil) then
			_G.UIManager():FireEvent1f(_G.UE_SHOW2, mHeroDamage[1][3], "jiesuan_shengli");
		end
	end

	--enemyDamage
	local index = 1;
	local enemyWaveCount = _G.GameMachine():getOtherEmBattleDataSize();
	local enemyCount = _G.GameMachine():getOtherEnemyDataSize(0);
	_G.print("enemyWaveCount:" .. enemyWaveCount .. "; enemyCount:" .. enemyCount);

	for i = 0,enemyWaveCount - 1 do		
		for loop=0,enemyCount-1 do
			local enemyData = _G.GameMachine():getOtherEnemyData(i, loop);
			if(enemyData ~= nil) then
				local emId = enemyData.templateId;
				local enemyId = enemyData.shareId;
				local damage = _G.GameMachine():getHeroDamgeById(emId);
				local star = 5;
				if(_G.HeroTable():getItemById(enemyId) ~= nil) then --敌人是英雄
					_G.print("enemy is hero");
					if(enemyData.heroData ~= nil) then
						star = enemyData.heroData.star;
						_G.print("enemy hero star:" .. star);
					elseif(enemyData.monsterData ~= nil) then
						star = enemyData.monsterData.star; --fuck 总是空
					end
				else 
					star = 5; --非英雄敌人都是默认5星
				end
				-- local emId = _G.GameMachine():getEnemyRealId(i,loop);
				-- local enemyId = _G.GameMachine():getEnemyId(i,loop);
				-- local damage = _G.GameMachine():getHeroDamgeById(emId);
				_G.print("enemyEmId:" .. emId .. "; ememyId:" .. enemyId .. ";enemyDamage:" .. damage .. ";star:" .. star);
				if(enemyId == -1) then
					enemyId = emId;
				end
				local tab = {};
				tab[1] = damage;
				tab[2] = enemyId;
				tab[3] = emId;
				tab[4] = star;
				_G.table.insert(mEnemyDamage,tab)
				index = index + 1;
			end
		end
	end

	if mEnemyDamage ~= nil then
		_G.table.sort( mEnemyDamage, shanghaitongji_sort)
	end

end

function shanghaitongji_set()
	--set hero
	local maxDamage = 0;
	local index = 1;
	for i,v in _G.pairs(mHeroDamage) do	  --排序后第一个为最大伤害
		if i == 1 then
			maxDamage = mHeroDamage[i][1];
		end
		
		shanghaitongji_updateHeorInFo(mHeroDamage[i][2],mHeroDamage[i][1],maxDamage,i, mHeroDamage[i][4]);
		index = index + 1;
	end
	for i=index,5 do
		mItem[i]:setVisible(false);
	end

	--set enemy
	local maxDamage = 0;
	local index = 6;
	for i,v in _G.pairs(mEnemyDamage) do
		if i < 6 then
			if i == 1 then
				maxDamage = mEnemyDamage[i][1];
			end

			shanghaitongji_updateHeorInFo(mEnemyDamage[i][2],mEnemyDamage[i][1],maxDamage,i+5, mEnemyDamage[i][4]);
			index = index + 1;
		end
	end
	for i=index,10 do
		mItem[i]:setVisible(false);
	end
end

function shanghaitongji_sort(tab1, tab2)
	return tab1[1] > tab2[1];
end

function shanghaitongji_updateHeorInFo(_heroId, _damage, _maxDamage, _index, _star)
	--set widget 
	mItem[_index]:setVisible(true);
	_G.print("Id:" .. _heroId .. "; damage:" .. _damage .. "; maxDamage:" .. _maxDamage .. "; index:" .. _index .. "; star:" .. _star);
	
	local heroData = _G.HeroTable():getItemById(_heroId);
	local txId = 0;
	local star = _star;
	local txKuangId = 0;
	if(heroData ~= nil) then
		txId = heroData.headIcon;
		-- local controlHero = _G.HeroManager():getHeroFromCallMap(_heroId);
		-- if(controlHero ~= nil) then
		-- 	local heroProperty = controlHero:getProperty();
		-- end
		_G.print("this is hero");
	else
		heroData = _G.MonsterTable():getItemById(_heroId);
		if(heroData == nil ) then
			local controlHero = _G.HeroManager():getHero(_heroId);
			if(controHero ~= nil) then
				local heroProperty = controlHero:getProperty();
				heroData = heroProperty:getHeroData();
				txId = heroData.headIcon;
				_G.print("this is hero2")
			end
		else
			txId = heroData.photoId;
			_G.print("this is monster");

		end

		if(heroData == nil) then
			mItem[_index]:setVisible(false);
			return;
		end

		
		--txKuangId = _G.heroBackgroundMap[star];
	end

	txKuangId = _G.heroBackgroundMap[star];
	_G.print("txid:" .. txId);
	mTxAry[_index]:loadTexture(txId);
	mTxKuangAry[_index]:loadTexture(txKuangId);
	mNumAry[_index]:setString(_G.num_length_ctrl(_damage));
	mBarAry[_index]:setPercent(_damage / _maxDamage * 100);

	if heroData.isColor == 1 then
		mExAry[_index]:setVisible(true)
	else
		mExAry[_index]:setVisible(false)
	end
end
