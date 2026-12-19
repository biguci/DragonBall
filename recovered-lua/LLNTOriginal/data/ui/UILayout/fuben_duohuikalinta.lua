

klt_page = {}
klt_page[1] = klt_page1
klt_page[2] = klt_page2
klt_page[3] = klt_page1
klt_guanlock  = {}
local playericon = nil
local maxHeight = nil
local lastIndex = nil
local curguankaId = nil;
local scenenum = nil;
local curscene = nil;
local isfirst = true;
local canDraw = nil;
local hasDraw = nil;
local awards = nil;
local rewards = {}
local mBoxActionAry = nil;
local buff_list = nil;
local rootNode = nil;

local leftLayoutTab = {}
local scaleLayoutTab = {}
local rightLayoutTab = {}
local hasHandleIphoneX = false

function init()
	--klt_guan_lock1:setVisible(false)
	rootNode = this:getLayout();

	klt_panel1 = _G.CTypeCast:findLayout(rootNode, "klt_panel1");
	klt_Button11 = _G.CTypeCast:findButton(rootNode, "klt_Button11");
	klt_guan1_touxiang = _G.CTypeCast:findImageView(rootNode, "klt_guan1_touxiang");
	touxiang1 = _G.CTypeCast:findImageView(rootNode, "touxiang1");
	klt_guan1_txt = _G.CTypeCast:findTextBMFont(rootNode, "klt_guan1_txt");
	klt_Button12 = _G.CTypeCast:findButton(rootNode, "klt_Button12");
	klt_guan2_touxiang = _G.CTypeCast:findImageView(rootNode, "klt_guan2_touxiang");
	touxiang2 = _G.CTypeCast:findImageView(rootNode, "touxiang2");
	klt_guan2_lock = _G.CTypeCast:findImageView(rootNode, "klt_guan2_lock");
	klt_guan2_txt = _G.CTypeCast:findTextBMFont(rootNode, "klt_guan2_txt");
	klt_panel2 = _G.CTypeCast:findLayout(rootNode, "klt_panel2");
	klt_Button1 = _G.CTypeCast:findButton(rootNode, "klt_Button1");
	klt_Button2 = _G.CTypeCast:findButton(rootNode, "klt_Button2");
	klt_Button3 = _G.CTypeCast:findButton(rootNode, "klt_Button3");
	klt_Button4 = _G.CTypeCast:findButton(rootNode, "klt_Button4");
	klt_Button5 = _G.CTypeCast:findButton(rootNode, "klt_Button5");
	klt_guan4_touxiang = _G.CTypeCast:findImageView(rootNode, "klt_guan4_touxiang");
	touxiang4 = _G.CTypeCast:findImageView(rootNode, "touxiang4");
	klt_guan4_lock = _G.CTypeCast:findImageView(rootNode, "klt_guan4_lock");
	klt_guan4_txt = _G.CTypeCast:findTextBMFont(rootNode, "klt_guan4_txt");
	klt_guan5_touxiang = _G.CTypeCast:findImageView(rootNode, "klt_guan5_touxiang");
	touxiang5 = _G.CTypeCast:findImageView(rootNode, "touxiang5");
	klt_guan5_lock = _G.CTypeCast:findImageView(rootNode, "klt_guan5_lock");
	klt_guan5_txt = _G.CTypeCast:findTextBMFont(rootNode, "klt_guan5_txt");
	klt_guan6_touxiang = _G.CTypeCast:findImageView(rootNode, "klt_guan6_touxiang");
	touxiang6 = _G.CTypeCast:findImageView(rootNode, "touxiang6");
	klt_guan6_lock = _G.CTypeCast:findImageView(rootNode, "klt_guan6_lock");
	klt_guan6_txt = _G.CTypeCast:findTextBMFont(rootNode, "klt_guan6_txt");
	klt_guan7_touxiang = _G.CTypeCast:findImageView(rootNode, "klt_guan7_touxiang");
	touxiang7 = _G.CTypeCast:findImageView(rootNode, "touxiang7");
	klt_guan7_lock = _G.CTypeCast:findImageView(rootNode, "klt_guan7_lock");
	klt_guan7_txt = _G.CTypeCast:findTextBMFont(rootNode, "klt_guan7_txt");
	klt_guan8_touxiang = _G.CTypeCast:findImageView(rootNode, "klt_guan8_touxiang");
	touxiang8 = _G.CTypeCast:findImageView(rootNode, "touxiang8");
	klt_guan8_lock = _G.CTypeCast:findImageView(rootNode, "klt_guan8_lock");
	klt_guan8_txt = _G.CTypeCast:findTextBMFont(rootNode, "klt_guan8_txt");
	baoxiang_guan = _G.CTypeCast:findText(rootNode, "baoxiang_guan");
	baoxiang_btn = _G.CTypeCast:findButton(rootNode, "baoxiang_btn");
	klt_paiming_Btn = _G.CTypeCast:findImageView(rootNode, "klt_paiming_Btn");
	kalinta_up = _G.CTypeCast:findButton(rootNode, "kalinta_up");
	kalinta_down = _G.CTypeCast:findButton(rootNode, "kalinta_down");
	klt_curguan_txt = _G.CTypeCast:findTextBMFont(rootNode, "klt_curguan_txt");
	buff_duihuan_Btn = _G.CTypeCast:findButton(rootNode, "buff_duihuan_Btn");
	fight_Btn = _G.CTypeCast:findButton(rootNode, "fight_Btn");
	sweep_Btn = _G.CTypeCast:findButton(rootNode, "sweep_Btn");
	curstar_txt = _G.CTypeCast:findText(rootNode, "curstar_txt");
	maxstar_txt = _G.CTypeCast:findText(rootNode, "maxstar_txt");
	goto_shandian_Btn = _G.CTypeCast:findButton(rootNode, "goto_shandian_Btn");
	kalingta_back_main = _G.CTypeCast:findButton(rootNode, "kalingta_back_main");
	yulang_panel = _G.CTypeCast:findImageView(rootNode, "yulang_panel");
	jiangli_ok = _G.CTypeCast:findButton(rootNode, "jiangli_ok");
	fail_nums_txt = _G.CTypeCast:findText(rootNode, "fail_nums_txt");
	klt_tips_txt = _G.CTypeCast:findText(rootNode, "klt_tips_txt");
	klt_curstar_txt = _G.CTypeCast:findText(rootNode, "klt_curstar_txt");
	klt_maxstar_txt = _G.CTypeCast:findText(rootNode, "klt_maxstar_txt");
	kltbx_yulang_txt = _G.CTypeCast:findText(rootNode, "kltbx_yulang_txt");
	kltbx_tips_txt = _G.CTypeCast:findText(rootNode, "kltbx_tips_txt");

	fail_nums_txt:setString(_G.TextManager():getText("fail_nums"))
	klt_tips_txt:setString(_G.TextManager():getText("klt_tips"))
	klt_curstar_txt:setString(_G.TextManager():getText("cur_star"))
	klt_maxstar_txt:setString(_G.TextManager():getText("klt_maxstar"))
	kltbx_yulang_txt:setString(_G.TextManager():getText("kltbx_yulang"))
	kltbx_tips_txt:setString(_G.TextManager():getText("kltbx_tips"))

	action = this:getActionTimeline();

	local layer = _G.UIManager():getUIViewByName("Item_duohuikalinta_Buffjiacheng"):getLayout():findChildByName("itemlayout");
	BuffLayout = _G.CTypeCast:cast_Layout(layer);

	buff_list = _G.CTypeCast:findListView(rootNode, "buff_list");

	--local layer = _G.UIManager():getUIViewByName("Item_duohuikalinta_scene2"):getLayout():findChildByName("klt_panel2");
	--SceneLayout2 = _G.CTypeCast:cast_Layout(layer);

	for i = 1, 3 do
		rewards[i] = {};
		rewards[i][0] = _G.CTypeCast:findImageView(rootNode,"rewardBg_"..i);
		rewards[i][1] = _G.CTypeCast:findImageView(rootNode, "rewardIcon_"..i);
		rewards[i][2] = _G.CTypeCast:findImageView(rootNode, "rewardKuang_"..i);
		rewards[i][3] = _G.CTypeCast:findTextBMFont(rootNode, "rewardCount_"..i);
		rewards[i][4] = _G.CTypeCast:findLayout(rootNode, "reward_"..i);
		--friendItemList[i] = _G.CTypeCast:findLayout(thisLayout, "friendItem"..(i + 1));
	end

	--mBoxActionAry = action:clone();	
	--baoxiang_btn:runAction(mBoxActionAry);

	Image_1 = _G.CTypeCast:findImageView(rootNode,"Image_1")
	
	leftLayoutTab[1] = Image_1
	leftLayoutTab[2] = klt_paiming_Btn
	leftLayoutTab[3] = goto_shandian_Btn
	
	
	if hasHandleIphoneX == false then
		hasHandleIphoneX = true
		_G.IphoneXHandleLeft(leftLayoutTab,30)	
	end
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)

	if _ue == _G.UE_SHOW then
		_G.sendC2SCmd("karimTower:openMain")
		_G.SuperTools():showDamper_Net(true);	--显示loading
		yulang_panel:setVisible(false);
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
	elseif _ue == _G.UE_HIDE then
		this:hide();
		hasHandleIphoneX = false
	elseif _ue == _G.UE_UPDATE then
		_G.sendC2SCmd("karimTower:openMain")
		_G.SuperTools():showDamper_Net(true);	--显示loading
		yulang_panel:setVisible(false);
	end

end

function onLoadJson(_result, _jsonString)
	_G.print(_jsonString)
	playericon = _G.UserManager():getPlayerIcon()
	rootNode:stopAllActions();
	local content =_G.cjson.decode(_jsonString);
	local opentype = content["type"];
	if(this:isShow() == false) then
		this:show();
	end

	if opentype == 1 then
		canDraw = content["canDraw"];
		hasDraw = content["hasDraw"];
		awards = content["awards"];
		if canDraw == 0 then 
			baoxiang_btn:loadTextureNormal("5148")
			baoxiang_btn:loadTexturePressed("5148")
		--	rootNode:stopAllActions();
			action:gotoFrameAndPause(0);
		end	
		
		if canDraw == 1 and hasDraw == 0 then 
			baoxiang_btn:loadTextureNormal("5148")
			baoxiang_btn:loadTexturePressed("5148")
			--if(mBoxActionAry ~= nil and mBoxActionAry:isPlaying() == false) then	
				_G.print("play action=====================");
				rootNode:runAction(action);			
				action:play("animation1", true);				
			--end	
		end	
		if canDraw == 1 and hasDraw == 1  then 
			_G.print("======")
			baoxiang_btn:loadTextureNormal("5149")
			baoxiang_btn:loadTexturePressed("5149")
		--	if(mBoxActionAry ~= nil ) then
				_G.print("stop action=====================2222");
				action:gotoFrameAndPause(0);
		--	end	
		end	
		for k,v in _G.pairs(awards) do
			local t = v["t"]
			if t == 4 then --道具
				local id = v["id"]
				local nums = v["v"]
				local itemBase = _G.ItemTable():getItemById(id);--获取物品基础属性;
				local photoId = itemBase.photoId;
				local startlv = itemBase.startLv;			
				local mitembgId = _G.getPinjieBackground(startlv);				
				local mitemkuangId = _G.getPinjieColor(startlv);
				rewards[k][0]:loadTexture(mitembgId)
				rewards[k][2]:loadTexture(mitemkuangId)
				--local frameIcon = getItemFrame(itemBase)
				rewards[k][1]:loadTexture(photoId)
				rewards[k][3]:setText("x"..nums)
		--		needItem:setUserString("itemId",""..itemId[i+1]);
				rewards[k][4]:setUserString("id",id)
			elseif 	t == 0 then --金币
				--item_kuang:setVisible(false)
				--item_background:setVisible(false)
				local nums = v["v"];
				if nums > 10000 then
	    		local tmp = _G.math.ceil(nums/10000).." vạn"
		    		nums = tmp 
		    	end	
				rewards[k][1]:loadTexture("5044")
				rewards[k][3]:setText("x"..nums)
	--			needItem:setUserString("itemId", ""..0);
				rewards[k][4]:setUserString("id","8717")
			elseif 	t == 1 then --钻石
				--item_kuang:setVisible(false)
				--item_background:setVisible(false)
				local itemId = 8719
				local nums = v["v"];
				local itemBase = _G.ItemTable():getItemById(itemId);
				local startLv = itemBase.startLv;
				local kuangIcon = _G.getPinjieColor(startLv);
				local bgIcon = _G.getPinjieBackground(startLv);
				rewards[k][0]:loadTexture(bgIcon)
				rewards[k][2]:loadTexture(kuangIcon)
				rewards[k][1]:loadTexture("5030")
				rewards[k][3]:setText("x"..nums)
		--		needItem:setUserString("itemId", ""..1);	
				rewards[k][4]:setUserString("id",itemId)
			elseif t == 8 then --徽章
				--jianli_item_icon:loadTexture("5203")
				local nums = v["v"];
				local itemId = 8721
				local itemBase = _G.ItemTable():getItemById(itemId);
				local startLv = itemBase.startLv;
				local kuangIcon = _G.getPinjieColor(startLv);
				local bgIcon = _G.getPinjieBackground(startLv);
				rewards[k][0]:loadTexture(bgIcon)
				rewards[k][2]:loadTexture(kuangIcon)
				rewards[k][1]:loadTexture("5203")
				rewards[k][3]:setText("x"..nums)
		--		needItem:setUserString("itemId", ""..1);	
				rewards[k][4]:setUserString("id",itemId)
					
			end	
		end	
		return;
	end	
	maxHeight = content["maxHeight"]        --最高层数

	local curStar = content["curStar"]			  -- 当前星数
	local topStar = content["topStar"]			  --历史最高星数
	local leftFail = content["leftFail"]		  -- 当前层剩余挑战次数
	local floor = content["floor"]				  --当前层信息
	curguankaId = floor["id"]       --当前层数
	local isTop = floor["isTop"]  --是否订层
	local isComplete = floor["isComplete"]  --是否通关
	local buffList = content["buffList"]          --当前buff加成
	klt_guan2_lock:setVisible(true);
--	klt_guan3_lock:setVisible(true);
	curstar_txt:setString(curStar)
	maxstar_txt:setString(topStar)
	if curguankaId >=2 then 
		klt_guan2_lock:setVisible(false);
	end
--	if curguankaId>=3 then 
--		klt_guan3_lock:setVisible(false);
--	end	

	scenenum = _G.math.floor((maxHeight-2)/5+1);

	curscene = _G.math.floor((curguankaId-3)/5)+1;
	_G.print("curscene========"..curscene)
	guangka_init(curscene);
	klt_curguan_txt:setString(_G.TextManager():getText2("guan",curguankaId));
	--Scene_init();
	--kalinta_scroll_list:scrollToBottom(0,false);
	buff_list:removeAllItems();
	for i=0,#buffList-1 do 
		local row = i / 2;
		local col = _G.SuperTools():rem(i, 2);
		local needItem = nil;
		local newLayout = nil;
		if col == 0 then
		    newLayout =  _G.SuperTools():buildArrangeLayout(BuffLayout,2,5);
			buff_list:pushBackCustomItem(newLayout);	
			--newLayout:setUserString("qiandaoid", ""..i);				
			needItem = newLayout:getChildByName("0");
		else
			needItem = buff_list:getItem(row):getChildByName(""..col);
			needItem:setVisible(true);
		end	
		buff_name = _G.CTypeCast:findText(needItem, "buff_name");
		buff_nums = _G.CTypeCast:findText(needItem, "buff_nums");
		local buffId = buffList[i+1]["id"];
		local bufftime = buffList[i+1]["times"]
		local buffs = nil;
		local buff_st = _G.BufferTable():getItemById(buffId);

		local attributeStr = buff_st.description;
		local attributeTab = _G.split(attributeStr, "+")
		if (buffId == 1100001) or (buffId == 1100002) or (buffId == 1100007) or (buffId == 1100008) then
			--local index = _G.string.find(attributeTab[2],"%%");
			--local str = _G.string.sub(attributeTab[2], 1, index - 1);
			--_G.print("-----str = "..str);
			local attributeTab1 = _G.tonumber(_G.SuperTools():splitString(attributeTab[2], "%",0));
			buffs = attributeTab1*bufftime;
		else
			buffs = (_G.tonumber(attributeTab[2]))*bufftime;
		end	
		if (buffId == 1100001) or (buffId == 1100002) or (buffId == 1100007) or (buffId == 1100008)then
			if bufftime == 0 then
				buff_name:setString(attributeTab[1])
				buff_nums:setString("+0");
			else
				buff_name:setString(attributeTab[1])
				buff_nums:setString("+"..buffs.."%");
			end
		else
			if bufftime == 0 then
				buff_name:setString(attributeTab[1])
				buff_nums:setString("+0");
			else
				buff_name:setString(attributeTab[1])
				buff_nums:setString("+"..buffs);
			end	
		end	

	end

	_G.battle_setFightType(7);
	
	

end

function onClick(_sender)
	local name = _sender:getName();
	if name == "kalingta_back_main" then
		local srcUIName = this:getUserString("SrcUIName", true);
		_G.print("srcUIName:" .. srcUIName);
		if(srcUIName ~= nil) then
			if(srcUIName == "huodong_qitiankuanghuan" ) then
				_G.UIManager():FireEvent(_G.UE_SHOW, "main");
				_G.UIManager():FireEvent(_G.UE_UPDATE_DATA, srcUIName);  --update,qitian记录点击的日和组
			elseif srcUIName == "Item_yunyinghuodong_guaguale" then
				_G.UIManager():FireEvent1f(_G.UE_SHOW, _G.YUNYINGHUODONG_GUAGUALEPOS, "huodong_yunyinghuodong");
			else
				_G.UIManager():FireEvent(_G.UE_SHOW, srcUIName);
			end
		end
		this:close();
		hasHandleIphoneX = false
	elseif name == "klt_paiming_Btn" then
		_G.UIManager():FireEvent(_G.UE_SHOW,"tanchu_duohuikalinta_paihangbang");
	elseif name == "buff_duihuan_Btn" then	
		_G.UIManager():FireEvent(_G.UE_SHOW,"tanchu_duohuikalinta_BUFFxuanze");	
	elseif name == "fight_Btn" then 
		_G.UIManager():FireEvent1s(_G.UE_SHOW,curguankaId,"tanchu_duohuikalinta_nanduxuanze");
	elseif name == "sweep_Btn"	then
		_G.sendC2SCmd("karimTower:sweep")
	elseif name == "goto_shandian_Btn" then
		_G.UIManager():FireEvent(_G.UE_SHOW, "zhujiemian_shangdian");	
	elseif name == "kalinta_up" then
		curscene = curscene+1;
		guangka_init(curscene)
	elseif name == "kalinta_down" then
		curscene = curscene-1;
		guangka_init(curscene)
	elseif name =="klt_Button1" then
		if (maxHeight-5*(scenenum-curscene)+1) > curguankaId then
			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("tips1"), "", "", "tanchukuang");
		elseif (maxHeight-5*(scenenum-curscene)+1) < curguankaId then
			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("tips2"), "", "", "tanchukuang");
		else	
			_G.UIManager():FireEvent1s(_G.UE_SHOW,curguankaId,"tanchu_duohuikalinta_nanduxuanze");	
		end
	elseif name =="klt_Button2" then
		if (maxHeight-5*(scenenum-curscene)+2) > curguankaId then
			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("tips1"), "", "", "tanchukuang");
		elseif (maxHeight-5*(scenenum-curscene)+2) < curguankaId then
			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("tips2"), "", "", "tanchukuang");
		else	
			_G.UIManager():FireEvent1s(_G.UE_SHOW,curguankaId,"tanchu_duohuikalinta_nanduxuanze");	
		end
	elseif name =="klt_Button3" then
		if (maxHeight-5*(scenenum-curscene)+3) > curguankaId then
			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("tips1"), "", "", "tanchukuang");
		elseif (maxHeight-5*(scenenum-curscene)+3) < curguankaId then
			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("tips2"), "", "", "tanchukuang");
		else	
			_G.UIManager():FireEvent1s(_G.UE_SHOW,curguankaId,"tanchu_duohuikalinta_nanduxuanze");	
		end
	elseif name =="klt_Button4" then
		if (maxHeight-5*(scenenum-curscene)+4) > curguankaId then
			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("tips1"), "", "", "tanchukuang");
		elseif (maxHeight-5*(scenenum-curscene)+4) < curguankaId then
			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("tips2"), "", "", "tanchukuang");
		else	
			_G.UIManager():FireEvent1s(_G.UE_SHOW,curguankaId,"tanchu_duohuikalinta_nanduxuanze");	
		end
	elseif name =="klt_Button5" then
		if (maxHeight-5*(scenenum-curscene)+5) > curguankaId then
			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("tips1"), "", "", "tanchukuang");
		elseif (maxHeight-5*(scenenum-curscene)+5) < curguankaId then
			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("tips2"), "", "", "tanchukuang");
		else	
			_G.UIManager():FireEvent1s(_G.UE_SHOW,curguankaId,"tanchu_duohuikalinta_nanduxuanze");	
		end
	elseif name =="klt_Button11" then
		if curguankaId > 1 then
			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("tips2"), "", "", "tanchukuang");
		elseif 	curguankaId == 1 then
			_G.UIManager():FireEvent1s(_G.UE_SHOW,curguankaId,"tanchu_duohuikalinta_nanduxuanze");	
		end	
	elseif name =="klt_Button12" then
		if curguankaId > 2 then
			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("tips2"), "", "", "tanchukuang");
		elseif curguankaId < 2	then
			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("tips1"), "", "", "tanchukuang");
		elseif 	curguankaId == 2 then
			_G.UIManager():FireEvent1s(_G.UE_SHOW,curguankaId,"tanchu_duohuikalinta_nanduxuanze");	
		end	
	elseif name == "baoxiang_btn" then
		local guanId = baoxiang_btn:getUserString("guanId")
		if hasDraw == 1 then 
			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("hasDraw"), "", "", "tanchukuang");
		end	
		if canDraw == 0 then
			yulang_panel:setVisible(true);

		elseif canDraw == 1 then
			_G.print("guanId============="..guanId);
			_G.sendC2SCmd("karimTower:drawFloorBox:"..guanId..":0")
		end	
	elseif name == "jiangli_ok" then

		yulang_panel:setVisible(false);
	elseif name == "reward_1" then
		local itemId = reward_1:getUserString("id");
		_G.UIManager():FireEvent1s(_G.UE_SHOW, itemId, "tanchu_tips");
	elseif name == "reward_2" then
		local itemId = reward_2:getUserString("id");
		_G.UIManager():FireEvent1s(_G.UE_SHOW, itemId, "tanchu_tips");
	elseif name == "reward_3" then
		local itemId = reward_3:getUserString("id");
		_G.UIManager():FireEvent1s(_G.UE_SHOW, itemId, "tanchu_tips");		
 --	elseif name =="klt_Button13" then	
--		if curguankaId > 3 then
--		elseif curguankaId < 3	then
--			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("tips1"), "", "", "tanchukuang");
--		elseif 	curguankaId == 3 then
--			_G.UIManager():FireEvent1s(_G.UE_SHOW,curguankaId,"tanchu_duohuikalinta_nanduxuanze");	
--		end	
	end	
end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	--_sender 对应list , _touchSender 对应点中的控件 

end

function guangka_init(_index) 
	_G.print("_index...".._index.."    scenenum"..scenenum)
	if _index == 0 then

		klt_panel1:setVisible(true)
		klt_panel2:setVisible(false)
		kalinta_down:setVisible(false)
		kalinta_up:setVisible(true)
		klt_guan1_touxiang:setVisible(false);
		klt_guan2_touxiang:setVisible(false);
	--	klt_guan3_touxiang:setVisible(false);
		if curguankaId == 1 then
			klt_guan1_touxiang:setVisible(true)
			touxiang1:loadTexture(playericon)
		elseif curguankaId == 2 then
			klt_guan2_touxiang:setVisible(true)
			touxiang2:loadTexture(playericon)
	--	elseif	curguankaId == 3 then
	--		klt_guan3_touxiang:setVisible(true)
	--		touxiang3:loadTexture(playericon)
		end	


	else
		_G.sendC2SCmd("karimTower:openFloorBox:"..(maxHeight-5*(scenenum-_index)+3)..":0")
		klt_guan4_lock:setVisible(true)
		klt_guan5_lock:setVisible(true)
		klt_guan6_lock:setVisible(true)
		klt_guan7_lock:setVisible(true)
		klt_guan8_lock:setVisible(true)
		klt_guan4_touxiang:setVisible(false)
		klt_guan5_touxiang:setVisible(false)
		klt_guan6_touxiang:setVisible(false)
		klt_guan7_touxiang:setVisible(false)
		klt_guan8_touxiang:setVisible(false)
		klt_panel1:setVisible(false)
		klt_panel2:setVisible(true)
		kalinta_down:setVisible(true)
		kalinta_up:setVisible(true)
		klt_guan4_txt:setString(_G.TextManager():getText2("guan",(maxHeight-5*(scenenum-_index)+1)))
		klt_guan5_txt:setString(_G.TextManager():getText2("guan",(maxHeight-5*(scenenum-_index)+2)))
		klt_guan6_txt:setString(_G.TextManager():getText2("guan",(maxHeight-5*(scenenum-_index)+3)))
		klt_guan7_txt:setString(_G.TextManager():getText2("guan",(maxHeight-5*(scenenum-_index)+4)))
		klt_guan8_txt:setString(_G.TextManager():getText2("guan",(maxHeight-5*(scenenum-_index)+5)))
		baoxiang_guan:setString(_G.TextManager():getText2("klt_case",(maxHeight-5*(scenenum-_index)+3)))
		baoxiang_btn:setUserString("guanId",(maxHeight-5*(scenenum-_index)+3));
		if curguankaId >= (maxHeight-5*(scenenum-_index)+1) then
			klt_guan4_lock:setVisible(false)
		end	
		if curguankaId >= (maxHeight-5*(scenenum-_index)+2) then
			klt_guan5_lock:setVisible(false)
		end
		if curguankaId >= (maxHeight-5*(scenenum-_index)+3) then
			klt_guan6_lock:setVisible(false)
		
		end
		if curguankaId >= (maxHeight-5*(scenenum-_index)+4) then
			klt_guan7_lock:setVisible(false)
		end
		if curguankaId >= (maxHeight-5*(scenenum-_index)+5) then
			klt_guan8_lock:setVisible(false)
		end	
		if _index+1 == scenenum then
			kalinta_up:setVisible(false)
		end	
		if curguankaId == (maxHeight-5*(scenenum-_index)+1) then
			klt_guan4_touxiang:setVisible(true)
			touxiang4:loadTexture(playericon)
		end	
		if curguankaId == (maxHeight-5*(scenenum-_index)+2) then
			klt_guan5_touxiang:setVisible(true)
			touxiang5:loadTexture(playericon)
		end	
		if curguankaId == (maxHeight-5*(scenenum-_index)+3) then
			klt_guan6_touxiang:setVisible(true)
			touxiang6:loadTexture(playericon)
		end	
		if curguankaId == (maxHeight-5*(scenenum-_index)+4) then
			klt_guan7_touxiang:setVisible(true)
			touxiang7:loadTexture(playericon)
		end	
		if curguankaId == (maxHeight-5*(scenenum-_index)+5) then
			klt_guan8_touxiang:setVisible(true)
			touxiang8:loadTexture(playericon)
		end	
	end	
end	
