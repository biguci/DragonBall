local rootNode

local danItemTB = {}
local ornamentItemTB = {}
local ballTB = {}
local heroWidgetTB = {}
local danfontTB = {}
local eggsData = {}
local btnStatusTB = {}

local myLv
local fatherId, motherId, inscenseId = 0, 0, 0
local propId = 0
local hatchStatus = -1 --孵化状态
local ornament_desc
local speedbar_bg
local speed_bar
local speed_bar_text
local speedBar
local curClickDanPos  --0--3
local Richreducedesc
local speed_price
local speedCostRmb = -1
local hatchLeftTime = -1
local hatchTotalTime = -1
local curMaxHasLockedDanPos = -1 --当前已解锁的蛋位最大位置  --1--4
local unClickDanScale, clickDanScale = 0.6, 0.8

function init()
	rootNode = this:getLayout();

	myLv = _G.UserManager():getLevel();
	danfontTB = {"20480", "20481", "20482"}	--可孵化，可加速，可领取
	
	--蛋位
	for i=1,4 do
		danItemTB[i] = {}
		danItemTB[i].btn = _G.CTypeCast:findButton(rootNode, "danbtn_"..i)
		danItemTB[i].btn:setScale(0.6)
		danItemTB[i].danfont = _G.CTypeCast:findImageView(rootNode, "danfont_"..i)
		danItemTB[i].dansuo = _G.CTypeCast:findImageView(rootNode, "dansuo_"..i)
	end
	danItemTB[1].dansuo:setVisible(false)

	--装饰道具
	for i=1,2 do
		ornamentItemTB[i] = {}
		ornamentItemTB[i].itemnum = _G.CTypeCast:findText(rootNode, "itemnum_"..i)
		ornamentItemTB[i].itemname = _G.CTypeCast:findText(rootNode, "itemname_"..i)
		ornamentItemTB[i].itemNull = _G.CTypeCast:findImageView(rootNode, "addnull_".. i)
		ornamentItemTB[i].itembg = _G.CTypeCast:findImageView(rootNode, "itembg_"..i)
		ornamentItemTB[i].itemicon = _G.CTypeCast:findImageView(rootNode, "itemicon_"..i)
		ornamentItemTB[i].itemkuan = _G.CTypeCast:findImageView(rootNode, "itemkuan_"..i)
		ornamentItemTB[i].itemnum:setVisible(false)
		ornamentItemTB[i].itembg:setVisible(false)
	end

	--hero
	for i=1,2 do
		heroWidgetTB[i] = {}
		heroWidgetTB[i].spineLayout = _G.CTypeCast:findLayout(rootNode, "heroSpineLayout_"..i)
		heroWidgetTB[i].heroLayout = _G.CTypeCast:findLayout(rootNode, "spineLayout"..i)
		heroWidgetTB[i].addBtn = _G.CTypeCast:findButton(rootNode, "btnaddhero_"..i)
		heroWidgetTB[i].name = _G.CTypeCast:findText(rootNode, "heroname_"..i)
		heroWidgetTB[i].ball = {}
		for j=1,7 do
			heroWidgetTB[i].ball[j] = {}
			heroWidgetTB[i].ball[j] = _G.CTypeCast:findImageView(rootNode, "ball"..i.."_"..j)
		end
		heroWidgetTB[i].addBtn:setVisible(false)
	end

	speedBar = _G.CTypeCast:findLoadingBar(rootNode, "speed_bar")
	speedbar_bg = _G.CTypeCast:findImageView(rootNode, "speedbar_bg")
	speed_bar_text = _G.CTypeCast:findText(rootNode, "speed_bar_text")
	speed_price = _G.CTypeCast:findText(rootNode, "speed_price")

	btnStatusTB[1] = _G.CTypeCast:findButton(rootNode, "btn_hatch")
	btnStatusTB[2] = _G.CTypeCast:findButton(rootNode, "btn_speed")
	btnStatusTB[3] = _G.CTypeCast:findButton(rootNode, "btn_receive")

	local title = _G.CTypeCast:findText(rootNode, "title")
	local txt_btn_ornament = _G.CTypeCast:findText(rootNode, "txt_btn_ornament")
	local txt_reducedesc = _G.CTypeCast:findText(rootNode, "txt_reducedesc")
	local txtshop = _G.CTypeCast:findText(rootNode, "txtshop")

	Richreducedesc = _G.RichText:create(txt_reducedesc,true);

	title:setString(_G.TextManager():getText("hatch_title"));
	txt_btn_ornament:setString(_G.TextManager():getText("hatch_ornamenttxt"));
	txtshop:setString(_G.TextManager():getText("hatch_shop"));

	visibleWidget()
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)
	if _ue == _G.UE_SHOW then
		local HatchData = _G.HatchTable():getItemById(1);
		_G.TeamManager():setHatchParentLv(HatchData.freeOpenLv)
		_G.sendC2SCmd("hatch:openUi:"..0); --默认选中第1个蛋位
		this:show();
	elseif _ue == _G.UE_HIDE then
		this:hide();
	end

end

function onLoadJson(_result, _jsonString)
	if _jsonString == nil then
		return;
	end
	_G.print("---hatch main:  ".._jsonString);
	local content = _G.cjson.decode(_jsonString);
	initData(content)
end

function initData(data)
	speedCostRmb = data.costRmb
	if data.costRmb == 0 then
		speed_price:setString(_G.TextManager():getText("free"));
	else
		speed_price:setString(data.costRmb)
	end
		
	fatherId = data.father
	motherId = data.mother

	propId = data.prop
	inscenseId = data.incense
	onClickDan(data.currentEggId+1) 

	local incenseId = data.incense
	eggsData = data.eggs  --3未解锁, 4代表可解锁
	hatchLeftTime = data.leftTime
	hatchTotalTime = data.totalTime

	hatchStatus = data.hatchStatus  ----0:可孵化，1：可加速，2：可领取，3：未解锁

	btnStatusTB[1]:setVisible(hatchStatus == 0)
	btnStatusTB[2]:setVisible(hatchStatus == 1)
	btnStatusTB[3]:setVisible(hatchStatus == 2)

	local txt_condiction = _G.CTypeCast:findText(rootNode, "txt_condiction")
	txt_condiction:setString(data.hatchCondiction)
	Richreducedesc:setString(data.adorningDesc)

	heroWidgetTB[1].addBtn:setVisible(fatherId == 0)
	heroWidgetTB[2].addBtn:setVisible(motherId == 0)
	heroWidgetTB[1].spineLayout:setVisible(fatherId > 0)
	heroWidgetTB[2].spineLayout:setVisible(motherId > 0)

	_G.SuperTools():removeAllSpine(heroWidgetTB[1].heroLayout);
	_G.SuperTools():removeAllSpine(heroWidgetTB[2].heroLayout);

	if fatherId > 0 then
		local heroData = _G.HeroTable():getItemById(fatherId)
		local heroName = heroData.name
		local heroStar = heroData.defaultStar
		heroWidgetTB[1].name:setString(heroName) 
		_G.setBallStar2(heroWidgetTB[1].ball, heroStar);
		local spineId = heroData.animationId;
		_G.print("--spineId--", spineId)
		_G.SuperTools():displaySpine(heroWidgetTB[1].heroLayout, spineId, "idle", 1.0, _G.SPINE_SHOW_HatchMain,true);
	end

	if motherId > 0 then
		local heroData = _G.HeroTable():getItemById(motherId)
		local heroName = heroData.name
		local heroStar = heroData.defaultStar
		heroWidgetTB[2].name:setString(heroName) 
		_G.setBallStar2(heroWidgetTB[2].ball, heroStar);
		local spineId = heroData.animationId;
		_G.SuperTools():displaySpine(heroWidgetTB[2].heroLayout, spineId, "idle", 1.0, _G.SPINE_SHOW_HatchMain,true);
	end

	ornamentItemTB[1].itemNull:setVisible(propId <= 0)
	ornamentItemTB[1].itembg:setVisible(propId > 0)

	ornamentItemTB[2].itemNull:setVisible(incenseId <= 0)
	ornamentItemTB[2].itembg:setVisible(incenseId > 0)

	if propId > 0 then
		local itemBase = _G.ItemTable():getItemById(propId);
		local starLv = itemBase.startLv
		ornamentItemTB[1].itembg:loadTexture(_G.getPinjieBackground(starLv));
		ornamentItemTB[1].itemicon:loadTexture(itemBase.photoId)
		ornamentItemTB[1].itemkuan:loadTexture(_G.getPinjieColor(starLv));
		ornamentItemTB[1].itemname:setString(itemBase.name)
		-- ornamentItemTB[1].itemname:setTextColor(_G.STAR_COLOR[starLv])
	end

	if incenseId > 0 then
		local itemBase = _G.ItemTable():getItemById(incenseId);
		local starLv = itemBase.startLv
		ornamentItemTB[2].itembg:loadTexture(_G.getPinjieBackground(starLv));
		ornamentItemTB[2].itemicon:loadTexture(itemBase.photoId)
		ornamentItemTB[2].itemkuan:loadTexture(_G.getPinjieColor(starLv));
		ornamentItemTB[2].itemnum:setString("x"..data.incenseNum)
		ornamentItemTB[2].itemnum:setVisible(true)
		ornamentItemTB[2].itemname:setString(itemBase.name)
		-- ornamentItemTB[2].itemname:setTextColor(_G.STAR_COLOR[starLv])
	end

	--0:可孵化，1：可加速，2：可领取，3：未解锁
	local eggsDataTemp = _G.split(eggsData, "_")
	for k,v in _G.pairs(eggsDataTemp) do
		v = _G.tonumber(v)
		local stateDan = v
		if stateDan > 3 then
			stateDan = 3
		elseif stateDan < 3 then
			curMaxHasLockedDanPos = k
		end
		danItemTB[k].danfont:loadTexture(danfontTB[stateDan+1])
		danItemTB[k].dansuo:setVisible(v == 3 or v == 4)
		danItemTB[k].danfont:setVisible(not danItemTB[k].dansuo:isVisible())
		if v == 3 or v == 4 then
			_G.SuperTools():batchSetColor(danItemTB[k].btn,_G.MyColor3B.GRAY3);
		else
			_G.SuperTools():batchSetColor(danItemTB[k].btn,_G.Color3B.WHITE);
		end
	end

	speedbar_bg:setVisible(hatchLeftTime > 0)
	_G.MyTimer():unregisterAgent("HatchLeftTime_Key", this:getName());
	if hatchLeftTime > 0 then
		_G.MyTimer():registerAgent("HatchLeftTime_Key", "hatchDownTime", this:getName(), 1, -1, true);
	end
end

function hatchDownTime()
    local hour = _G.math.floor(hatchLeftTime/3600);
    local minute = _G.math.mod(_G.math.floor(hatchLeftTime/60), 60)
    local second = _G.math.mod(hatchLeftTime, 60) 
	speed_bar_text:setString(hour..":"..minute..":"..second)
	hatchLeftTime = hatchLeftTime - 1
	speedBar:setPercent((hatchLeftTime/hatchTotalTime)*100)
	if hatchLeftTime <= 0 then
		speedbar_bg:setVisible(false)
		_G.MyTimer():unregisterAgent("HatchLeftTime_Key", this:getName());
	end
end

function onEggBtnStatus(eggIdx)
	btn_hatch:setVisible(false)
end

function onClick(_sender)
	local name = _sender:getName();
	_G.print("onClick name:  ", name)
	if _G.SuperTools():hasTag(name, "danbtn") == true then
		local index = _G.SuperTools():getNumByWidgetName(name, "_")
		local HatchData = _G.HatchTable():getItemById(index);
		local HatchData2 = _G.HatchTable():getItemById(1);
		-- local freeOpenLv = HatchData.freeOpenLv
		local openRmb = HatchData.openRmb

		if index == curMaxHasLockedDanPos + 1 then
			-- local content = _G.TextManager():getText2("hatch_deblockingDanLv",freeOpenLv)
			-- _G.UIManager():FireEvent3s(_G.UE_SHOW, content, "", "", "tanchukuang");
			_G.UIManager():FireEvent4s(_G.UE_SHOW, _G.TextManager():getText2("hatch_jiesuopay", openRmb),  "", "hatch:unlockTip:"..index-1, openRmb, "tanchukuang");
			return
		elseif index >= curMaxHasLockedDanPos + 2 then 
			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("hatch_deblockingLast"), "", "", "tanchukuang");
			return
		end
		
		local eggsDataTemp = _G.split(eggsData, "_")
		local danState = -1
		for k,v in _G.pairs(eggsDataTemp) do
			if k == index then
				danState = _G.tonumber(v)
				break;
			end
		end

		----0:可孵化，1：可加速，2：可领取，3：未解锁
		if danState == 3 or danState == 4 then  --用钻石解锁
			_G.UIManager():FireEvent4s(_G.UE_SHOW, _G.TextManager():getText2("hatch_jiesuopay", openRmb),  "", "hatch:unlockTip:"..index-1, openRmb, "tanchukuang");
		else
			local index2 = index-1
			if danState == 2 then
				_G.sendC2SCmd("hatch:hatch:"..index2..":0")
			else
				onClickDan(index)
				_G.TeamManager():setHatchParentLv(HatchData2.freeOpenLv)
				_G.sendC2SCmd("hatch:openUi:"..index2);
			end
		end
		
		return
	end

	if _G.SuperTools():hasTag(name, "heroSpineLayout") == true then
		local index = _G.SuperTools():getNumByWidgetName(name, "_")
		if hatchStatus > 0 then
			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("hatch_nochange"), "", "", "tanchukuang");
			return
		end
		_G.UIManager():FireEvent3s(_G.UE_SHOW, "hatchDan", ""..curClickDanPos, ""..index, "tanchu_shangzhenxuanze_yxhb");
		return
	end
	

	if _G.SuperTools():hasTag(name, "btnaddhero") == true then
		local index = _G.SuperTools():getNumByWidgetName(name, "_")
		_G.UIManager():FireEvent3s(_G.UE_SHOW, "hatchDan", ""..curClickDanPos, ""..index, "tanchu_shangzhenxuanze_yxhb");
		return
	end
	
	if name == "help_btn" then
		_G.UIManager():FireEvent1s(_G.UE_SHOW, "hatch", "tanchu_zuiqiangwangzhe_guizeshuoming");
	elseif name == "back_main" then
		_G.MyTimer():unregisterAgent("HatchLeftTime_Key", this:getName());
		local srcUIName = this:getUserString("SrcUIName", true);
		if(srcUIName ~= nil) then
			_G.UIManager():FireEvent(_G.UE_SHOW, srcUIName);
		end
		this:close();
	elseif name == "btn_ornament" then  --装饰物
		if hatchStatus > 0 then
			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("hatch_nochange"), "", "", "tanchukuang");
			return
		end
		_G.UIManager():FireEvent2f(_G.UE_SHOW, curClickDanPos, curMaxHasLockedDanPos, "hatch_ornament");
	elseif name == "btn_prop" then  --道具
		if hatchStatus > 0 then
			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("hatch_nochange"), "", "", "tanchukuang");
			return
		end

		local isHaveprop = false
		for i=8296, 8298 do
			local item = _G.BagManager():getItem(i);
			if item and item.num > 0 then
				isHaveprop = true
				break
			end
		end
		if isHaveprop then
			_G.UIManager():FireEvent2f(_G.UE_SHOW, curClickDanPos, propId, "hatch_chooseprop");
		else
			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("hatch_buyprop"), "", "hatchLessProp", "tanchukuang");
		end
	elseif name == "btn_incense" then  --熏香
		-- if fatherId == 0 or motherId == 0 then
		-- 	_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("hatch_nochoosehero"), "", "", "tanchukuang");
		-- 	return
		-- end
		if hatchStatus > 0 then
			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("hatch_nochange"), "", "", "tanchukuang");
			return
		end
		local isHaveIncense = false
		for i=8299, 8302 do
			local item = _G.BagManager():getItem(i);
			if item and item.num > 0 then
				isHaveIncense = true
				break
			end
		end
		if isHaveIncense then
			_G.UIManager():FireEvent4f(_G.UE_SHOW, curClickDanPos, fatherId, motherId, inscenseId, "hatch_chooseincense");
		else
			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("hatch_buyincense"), "", "hatchLessIncense", "tanchukuang");
		end
	elseif name == "btn_receive" then
		_G.sendC2SCmd("hatch:hatch:"..curClickDanPos..":0")
	elseif name == "btn_hatch" then
		if fatherId == 0 or motherId == 0 then
			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("hatch_heroless"), "", "", "tanchukuang");
			return
		end
		_G.sendC2SCmd("hatch:hatch:"..curClickDanPos..":0")
	elseif name == "btn_speed" then
		btnStatusTB[2]:setEnabled(false)
		_G.MyTimer():registerAgent("delay", "delayFun", this:getName(), 1.5, 1, false);
		_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText2("hatch_continue", speedCostRmb), "", "hatch:hatch:"..curClickDanPos..":0", "tanchukuang");
	elseif name == "btn_shop" then
		_G.UIManager():getUIViewByName("zhujiemian_shangdian"):setUserString("SrcUIName", this:getName());
		_G.UIManager():FireEvent1f(_G.UE_SHOW, 14, "zhujiemian_shangdian");
	end
end

function delayFun()
	btnStatusTB[2]:setEnabled(true)
	_G.MyTimer():unregisterAgent("delay", this:getName())
end
		
function visibleWidget()
	speedbar_bg:setVisible(false)
	for k,v in _G.pairs(btnStatusTB) do
		v:setVisible(false)
	end
	heroWidgetTB[1].spineLayout:setVisible(false)
	heroWidgetTB[2].spineLayout:setVisible(false)
end

function onClickDan(idx)
	curClickDanPos = idx - 1
	for k,v in _G.pairs(danItemTB) do
		if k == idx then
			v.btn:setEnabled(false)
			v.btn:setScale(0.8)
		else
			v.btn:setEnabled(true)
			v.btn:setScale(0.6)
		end
	end
end

