local rootNode
local quanImg

local boxImg = {}
local tabBtnData = {}
local tabBtnTxtImg = {}

local Panel_gezi
local Panel_item
local Panel_disable 
local action = nil;

local curThemeId = 1

local geziWidgetTB = {}
local itemWidgetTB = {}

local geziNum = 96 --格子总数
local OpenBoxData = {}
local ItemDataTB = {}
local mJson;
local btnBoxWidgetTB = {}
local mBoxActionTB   	= {};
local mCurClickGeZi = -1

function init()
	rootNode = this:getLayout();
	
	boxImg[1] = {"5140", "5141"}
	boxImg[2] = {"5142", "5143"}
	boxImg[3] = {"5144", "5145"}

	--正常，选中
	tabBtnTxtImg[1] = {"20533", "20532"}
	tabBtnTxtImg[2] = {"20535", "20534"}

	action = this:getActionTimeline();

	for i=1,2 do
		tabBtnData[i] = {}
		tabBtnData[i].Btn = _G.CTypeCast:findButton(rootNode, "btntab_"..i); 
		tabBtnData[i].BtnTxt = _G.CTypeCast:findImageView(rootNode, "btntabtxt_"..i);
	end

	for i=1,3 do
		btnBoxWidgetTB[i] = _G.CTypeCast:findButton(rootNode, "btnbox_"..i); 
		btnBoxWidgetTB[i]:stopAllActions();
		mBoxActionTB[i] = action:clone();
		btnBoxWidgetTB[i]:runAction(mBoxActionTB[i]);
		btnBoxWidgetTB[i]:setScale(0.75)
	end

	Panel_gezi = _G.CTypeCast:findLayout(rootNode, "Panel_gezi"); 
	Panel_item = _G.CTypeCast:findLayout(rootNode, "Panel_item"); 
	Panel_disable = _G.CTypeCast:findLayout(rootNode, "Panel_disable"); 
	Panel_disable:setVisible(false)

	-- quanImg = _G.CTypeCast:findImageView(rootNode, "quanImg"); 
	local txttitle = _G.CTypeCast:findText(rootNode, "txttitle"); 
	local txtherotip = _G.CTypeCast:findText(rootNode, "txtherotip"); 
	local txtmoretimes = _G.CTypeCast:findText(rootNode, "txtmoretimes"); 
	local txtend = _G.CTypeCast:findText(rootNode, "txtend"); 
	local txtChangeTheme = _G.CTypeCast:findText(rootNode, "txtChangeTheme"); 
	local cuotimedsc = _G.CTypeCast:findText(rootNode, "txt_cuotimedsc"); 

	txtChangeTheme:setString(_G.TextManager():getText("guaguale_changeTheme"))
	txttitle:setString(_G.TextManager():getText("guaguale_title"))
	txtherotip:setString(_G.TextManager():getText("guaguale_hero"))
	txtmoretimes:setString(_G.TextManager():getText("guaguale_moretime"))
	txtend:setString(_G.TextManager():getText("guaguale_endtime"))
	cuotimedsc:setString(_G.TextManager():getText("guaguale_cishu"))

	for i=1,geziNum do
		geziWidgetTB[i] = {}
		itemWidgetTB[i] = {}
		
		geziWidgetTB[i] = _G.CTypeCast:findButton(rootNode, "gezi_"..i); 
 		itemWidgetTB[i].btn = _G.CTypeCast:findButton(rootNode, "item_"..i);
 		itemWidgetTB[i].itemkuan = _G.CTypeCast:findImageView(rootNode, "itemkuan_"..i);
 		itemWidgetTB[i].itemicon = _G.CTypeCast:findImageView(rootNode, "itemicon_"..i);
 		itemWidgetTB[i].itemnum = _G.CTypeCast:findText(rootNode, "itemnum_"..i);

 		itemWidgetTB[i].btn:setScale(0.55)
 		itemWidgetTB[i].itemicon:setScale(0.5)
 		itemWidgetTB[i].btn:setVisible(false)
 		geziWidgetTB[i]:setVisible(true)
	end

	local txt_diamond = _G.CTypeCast:findText(rootNode, "txt_diamond");
	local txt_money = _G.CTypeCast:findText(rootNode, "txt_money");

	txt_diamond:setString(_G.UserManager():getRmb())
	txt_money:setString(_G.num_length_ctrl(_G.UserManager():getMoney()))
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)
	if _ue == _G.UE_SHOW then
		_G.UIManager():FireEvent(_G.UE_HIDE,"guaguale_theme");
		_G.sendC2SCmd("ccl:openUi");
	elseif _ue == _G.UE_HIDE then
		_G.MyTimer():unregisterAgent("clickgezi", this:getName());
		_G.SuperTools():removeAllCountDown(this:getName());
		this:hide();
	end
end

function onLoadJson(_result, _jsonString)
	if(_jsonString == nil) then
		return;
	end

	_G.print("guaguale  play : ".._jsonString)
	mJson = _jsonString;
	local content = _G.cjson.decode(_jsonString);
	if content.type == 12 then
		_G.UIManager():FireEvent(_G.UE_HIDE,"guaguale_theme");
		ItemDataTB = content.personalDraw
		if _G.YUNYINGHUODONG_GUAGUALEFIRST then
			mCurClickGeZi = -1
			onClickTab(2)
			showHero()
		end
		_G.YUNYINGHUODONG_GUAGUALEFIRST = false
		initData(content)
		this:show();
	elseif content.type == 13 then
		_G.UIManager():FireEvent1s(_G.UE_SHOW, content.heroId, "biangqiang_niudan_huodeyingxiong");
	end
end

function onClick(_sender)
	local name = _sender:getName();
	if _G.SuperTools():hasTag(name, "btntab") == true then  
		local index = _G.SuperTools():getNumByWidgetName(name, "_");
		onClickTab(index)
		if index == 1 then
			_G.MyTimer():unregisterAgent("clickgezi", this:getName());
			showAwardItem()
		elseif index == 2 then
			showHero()
		end
		return
	end

	if _G.SuperTools():hasTag(name, "btnbox") == true then  
		local index = _G.SuperTools():getNumByWidgetName(name, "_");
		if OpenBoxData[index].status == 0 then
			_G.UIManager():FireEvent1s2f(_G.UE_SHOW, mJson, 2, index, "tanchukuang_tongyongjiangli");
		else
			btnBoxWidgetTB[index]:stopAllActions();
			btnBoxWidgetTB[index]:setRotation(0)
			btnBoxWidgetTB[index]:loadTextureNormal(boxImg[index][2]);	
			btnBoxWidgetTB[index]:loadTexturePressed(boxImg[index][2]);	
			_G.sendC2SCmd("ccl:takeReward:"..index);
			
		end
		return
	end

	if _G.SuperTools():hasTag(name, "gezi") == true then  
		local index = _G.SuperTools():getNumByWidgetName(name, "_");
		mCurClickGeZi = index
		-- quanImg:setVisible(false)
		_G.sendC2SCmd("ccl:drawcard:"..index..":0");
		return
	end

	if _G.SuperTools():hasTag(name, "item") == true then  
		local index = _G.SuperTools():getNumByWidgetName(name, "_");
		local itemId = itemWidgetTB[index].btn:getUserString("itemId")
		_G.UIManager():FireEvent1s(_G.UE_SHOW, itemId, "tanchu_tips")
		return
	end

	if name == "btn_back" then
		_G.SuperTools():removeAllCountDown(this:getName());
		_G.MyTimer():unregisterAgent("clickgezi", this:getName());
		local srcUIName = this:getUserString("SrcUIName", true);
		_G.UIManager():FireEvent(_G.UE_SHOW, srcUIName);
		this:hide();
	elseif name == "help_btn" then	
		_G.UIManager():FireEvent1s(_G.UE_SHOW, "guaguale", "tanchu_zuiqiangwangzhe_guizeshuoming");
	elseif name == "more_Btn" then	
		this:hide()
		_G.UIManager():getUIViewByName("huodong_yunyinghuodong"):setUserString("SrcUIName", this:getName());
		_G.UIManager():FireEvent1f(_G.UE_SHOW, _G.YUNYINGHUODONG_GUAGUALEPOS, "huodong_yunyinghuodong");
	elseif name == "btn_changetheme" then
		_G.sendC2SCmd("ccl:changeTheme:"..curThemeId);
	elseif name == "zuanshiBtn" then
		_G.UIManager():getUIViewByName("chongzhi"):setUserString("SrcUIName", this:getName());
		_G.UIManager():FireEvent(_G.UE_SHOW, "chongzhi");
	elseif name == "moneyBtn" then
		_G.UIManager():getUIViewByName("dianjinshou"):setUserString("SrcUIName", this:getName());						
		_G.UIManager():FireEvent(_G.UE_SHOW, "dianjinshou");
	end
end

function onClickTab(idx)
	_G.print("--onClickTab--idx--", idx)
	for k,v in _G.pairs(tabBtnData) do
		if k == idx then
			v.BtnTxt:loadTexture(tabBtnTxtImg[k][2])
			v.Btn:setEnabled(false)
		else
			v.BtnTxt:loadTexture(tabBtnTxtImg[k][1])
			v.Btn:setEnabled(true)
		end
	end
end

function initData(data)
	local heroSpine1 = _G.CTypeCast:findLayout(rootNode, "heroSpine1");
	local heroSpine2 = _G.CTypeCast:findLayout(rootNode, "heroSpine2");

	local heroData = _G.HeroTable():getItemById(data.heroId);
	local animationId = heroData.cardSpineId;
	_G.SuperTools():removeAllSpine(heroSpine1);
	_G.SuperTools():removeAllSpine(heroSpine2);
	_G.SuperTools():displaySpine(heroSpine1, ""..animationId,"action0", 0.7);
	_G.SuperTools():displaySpine(heroSpine2, ""..animationId,"action0", 0.5);

	local txtendtime = _G.CTypeCast:findText(rootNode, "txtendtime");
	local boxnum1 = _G.CTypeCast:findText(rootNode, "boxnum_1");
	local boxnum2 = _G.CTypeCast:findText(rootNode, "boxnum_2");
	local boxnum3 = _G.CTypeCast:findText(rootNode, "boxnum_3");
	local LoadingBarBox = _G.CTypeCast:findLoadingBar(rootNode, "LoadingBar_box");
	local themehero_name = _G.CTypeCast:findText(rootNode, "themehero_name"); 
	local txtcuotime = _G.CTypeCast:findText(rootNode, "txt_cuotime"); 

	local heroName = _G.HeroTable():getItemById(data.heroId).name;
	themehero_name:setString(heroName)
	boxnum1:setString(data.totalCount.."/"..30)
	boxnum2:setString(data.totalCount.."/"..60)
	boxnum3:setString(data.totalCount.."/"..90)
	LoadingBarBox:setPercent((data.totalCount/90)*100)
	txtcuotime:setString(data.cclTaskDebris)

	_G.SuperTools():removeAllCountDown(this:getName());
	_G.SuperTools():createCountDown(data.leftTime, "downtime", _G.UE_UPDATE, this:getName(), txtendtime);--倒计时

	local heroData = _G.HeroTable():getItemById(data.heroId);

	--宝箱状态,status:0不可领取，1：可领取，2：已领取
	_G.table.sort(data.alreadyOpenBox,function(a,b) return a.id < b.id end)  --从小到大排序
	OpenBoxData = data.alreadyOpenBox

	for k,v in _G.pairs(data.alreadyOpenBox) do
		if v.status == 0 then
			btnBoxWidgetTB[k]:loadTextureNormal(boxImg[k][1]);	
			btnBoxWidgetTB[k]:loadTexturePressed(boxImg[k][1])
		elseif v.status == 1 then
			btnBoxWidgetTB[k]:loadTextureNormal(boxImg[k][1]);	
			btnBoxWidgetTB[k]:loadTexturePressed(boxImg[k][1])
			mBoxActionTB[k]:play("animation1", true);
		elseif v.status == 2 then
			btnBoxWidgetTB[k]:loadTextureNormal(boxImg[k][2]);	
			btnBoxWidgetTB[k]:loadTexturePressed(boxImg[k][2])
		end
	end

	--奖励
	-- quanImg:setVisible(#data.personalDraw <= 0)
	if #data.personalDraw > 0 then
		setAwardItem(data.personalDraw)
	end
end

--显示点击格子后的奖励物品
function setAwardItem(data)
	for k,v in _G.pairs(data) do
		local pos = v.index
		local Type = v["t"];
        local ItemId = v["id"];
        local start = v["s"];
        local num = v["v"];

        local itemBase;
        local photoId;
        local kuangIcon;
        local bgIcon;
        local name;
        
        if 0 == Type then                                                              --金币
            itemBase = _G.ItemTable():getItemById("8717");    
            ItemId = 8717
        elseif 1 == Type then                                                         --钻石
            itemBase = _G.ItemTable():getItemById("8719");
            ItemId = 8719
        elseif 4 == Type then                                                         --道具
            itemBase = _G.ItemTable():getItemById(ItemId);
        elseif 5 == Type then                                                         --英雄
            ItemId = num;
            local heroData = _G.HeroTable():getItemById(ItemId);
            name = heroData.name;
            photoId =  heroData.photoId;
            kuangIcon = _G.getPinjieColor(start);
            bgIcon = _G.getPinjieBackground(start);
            num = v["n"];
        elseif 8 == Type then                                                         --徽章
            itemBase = _G.ItemTable():getItemById("8721");
            ItemId = 8721;
        end

        if Type ~= 5 then                                                 --除了英雄类的其他统一处理
            photoId = itemBase.photoId;
            starLv = itemBase.startLv;
            kuangIcon = _G.getPinjieColor(starLv);
            bgIcon = _G.getPinjieBackground(starLv);
            itemWidgetTB[pos].btn:setUserString("itemId", ItemId); 
        end

        geziWidgetTB[pos]:setVisible(false)
        -- itemWidgetTB[pos].btn:setVisible(true)
        if pos == mCurClickGeZi then
        	itemWidgetTB[mCurClickGeZi].btn:setVisible(true)
        	_G.MyTimer():unregisterAgent("clickgezi", this:getName());
        	_G.print("-----320-----clickgezi-----")
        	_G.MyTimer():registerAgent("clickgezi", "showItemCallFun", this:getName(), 3, 1, false);
        end
        itemWidgetTB[pos].btn:loadTextureNormal(bgIcon)
        itemWidgetTB[pos].btn:loadTexturePressed(bgIcon)
        itemWidgetTB[pos].itemicon:loadTexture(photoId)
        itemWidgetTB[pos].itemkuan:loadTexture(kuangIcon)
        itemWidgetTB[pos].itemnum:setString("x".._G.num_length_ctrl(num))
	end
end

function showItemCallFun()
	for k,v in _G.pairs(itemWidgetTB) do
		v.btn:setVisible(false)
	end
	_G.MyTimer():unregisterAgent("clickgezi", this:getName());
end

--显示奖励
function showAwardItem()
	for k,v in _G.pairs(ItemDataTB) do
		geziWidgetTB[v.index]:setVisible(false)
		itemWidgetTB[v.index].btn:setVisible(true)
		-- quanImg:setVisible(false)
	end

	for k,v in _G.pairs(geziWidgetTB) do
		v:setEnabled(false)
	end
end

--显示底图
function showHero()
	for k,v in _G.pairs(geziWidgetTB) do
		v:setEnabled(true)
	end

	for k,v in _G.pairs(ItemDataTB) do
		geziWidgetTB[v.index]:setVisible(false)
		itemWidgetTB[v.index].btn:setVisible(false)
		-- quanImg:setVisible(false)
	end
end
