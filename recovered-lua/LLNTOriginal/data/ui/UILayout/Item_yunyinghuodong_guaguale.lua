local rootNode
local guagualeList
local itemLayout
local taskTB = {}
local taskGoto = {};
local taskGoto2 = {};
function init()
	rootNode = this:getLayout();

	guagualeList = _G.CTypeCast:findListView(rootNode, "guaguale_list");
	local layer = _G.UIManager():getUIViewByName("Item_yunyinghuodong_guaguale2"):getLayout():findChildByName("itemLayout");
	itemLayout = _G.CTypeCast:cast_Layout(layer)

	local txttip1 = _G.CTypeCast:findText(rootNode, "txttip1");
	local txttip2 = _G.CTypeCast:findText(rootNode, "txttip2");
	local txtactdesc = _G.CTypeCast:findText(rootNode, "txtactdesc");

	txttip2:setString(_G.TextManager():getText("activity_lefttime"));
	txttip1:setString(_G.TextManager():getText("guaguale_cantime"))
	txtactdesc:setString(_G.TextManager():getText("guaguale_actdesc"))
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)
	if _ue == _G.UE_SHOW then
		this:show();
	elseif _ue == _G.UE_HIDE then
		_G.SuperTools():removeAllCountDown(this:getName());
		guagualeList:removeAllItems();
		guagualeList:jumpToTop()
		this:hide();	
	end
end

function onLoadJson(_result, _jsonString)
	if _jsonString == nil or _jsonString == "" then 
		return;
	end
	this:show();
	_G.print("Item_yunyinghuodong_guaguale   _jsonString:".._jsonString);
	initdata(_jsonString)
end

function initdata(_jsonString)
	guagualeList:removeAllItems()
	guagualeList:jumpToTop()
	local content = _G.cjson.decode(_jsonString);
	local taskBeans = content["taskBeans"];
	
	local txtlefttime = _G.CTypeCast:findText(rootNode, "txtlefttime");
	_G.SuperTools():removeCountDown("downTime", this:getName());
	if content.countDown == -1 then
		txtlefttime:setString(_G.TextManager():getText("forever"));
	else
		_G.SuperTools():createCountDown(content.countDown, "downTime", _G.UE_UPDATE_DATA, this:getName(), txtlefttime);
	end
	local txtgettimes = _G.CTypeCast:findText(rootNode, "txtgettimes");
	txtgettimes:setString(content.cclTaskDebris)

	_G.table.sort(taskBeans,function(a,b) return a.status > b.status end)  
	for k,v in _G.pairs(taskBeans) do
		local taskId = v.taskId
		local taskState = v.status  
		local plotTaskItem = _G.PlotTaskTable():getItemById(taskId);
		
		local newLayout = itemLayout:clone()
		guagualeList:pushBackCustomItem(newLayout);

		local content = _G.CTypeCast:findText(newLayout, "content");
		local times = _G.CTypeCast:findText(newLayout, "times");
		local txtgo = _G.CTypeCast:findText(newLayout, "txtgo");
		local hasget = _G.CTypeCast:findImageView(newLayout, "hasget");
		local btngo = _G.CTypeCast:findButton(newLayout, "btngo");
		local txtcontent = _G.CTypeCast:findText(newLayout, "content");
		local item_num = _G.CTypeCast:findText(newLayout, "item_num");
		local item_di = _G.CTypeCast:findButton(newLayout, "item_di");
		local item_kuan = _G.CTypeCast:findImageView(newLayout, "item_kuan");
		local item_icon = _G.CTypeCast:findImageView(newLayout, "item_icon");

		local itemId = 8435
		item_di:setUserString("itemId", itemId)
		item_di:setScale(0.6)
		item_icon:setScale(0.65)
		local itemBase = _G.ItemTable():getItemById(itemId);    --戳戳卡
		local itemIcon = itemBase.photoId;
		local itemStar = itemBase.startLv; 
		item_di:loadTextureNormal(_G.itemBackgroundMap[itemStar])
		item_di:loadTexturePressed(_G.itemBackgroundMap[itemStar])
		item_kuan:loadTexture(_G.itemKuangMap[itemStar])
		item_icon:loadTexture(itemIcon)

		btngo:setScale(0.9)
		item_num:setString("x"..v.debrisNum)
		times:setString(v.info)
		txtcontent:setString(v.taskContent)
		
		taskTB[k] = {}
		taskTB[k].taskId = v.taskId
		taskTB[k].status = v.status
		btngo:setUserString("num", k)

		btngo:setVisible(false)
		hasget:setVisible(false)

		local tasktable = _G.TaskTable():getItemById(v.taskId);
		taskGoto[k] = tasktable.m_goto
		taskGoto2[k] = _G.splitToInt(taskGoto[k], ",");
		
		--status:1未领取 2可以领取 0已经领取
		if v.status == 0 then
			hasget:setVisible(true)
			btngo:setVisible(false)
		elseif v.status == 1 then
			hasget:setVisible(false)
			btngo:setVisible(true)
			txtgo:setString(_G.TextManager():getText("huodong_qitiankuanghuantaskBtnImg1"))
		elseif v.status == 2 then
			hasget:setVisible(false)
			btngo:setVisible(true)
			txtgo:setString(_G.TextManager():getText("take"))
		end
	end
end

function onClick(_sender)
	local name = _sender:getName();
	_G.print("onClick  name:  ", name)
end

function onClick_guanqia_page(_qianwangType)
	if(_qianwangType == 1) then 
		local normalRaidListSize = _G.GuanKaLevelTable():getNormalRaidListSize();
		if(normalRaidListSize > 0) then --至少打了一关
			local destLevelId = _G.common_openNextLevel_judge(0, normalRaidListSize);  --0：普通 1：精英
			_G.GuanKaLevelTable():setCurLevelId(destLevelId);
		else 
			local destLevelId 	= 2000;  --first levle’s id
			local levelData = _G.GuanKaLevelTable():getItemById(destLevelId);
			levelData.isOpen = 1;
			_G.GuanKaLevelTable():setCurLevelId(destLevelId);
			--_G.GuanKaLevelTable():setCurNormalRaidId(destLevelId);
			_G.print("set setCurLevelId " .. destLevelId);
		end

		_G.GuanKaLevelTable():setLevelStatus(_G.GuanKaLevelTable().LS_NORMAL);
	else
		local userLv = _G.UserManager():getLevel();
		local normalGuanSize = _G.GuanKaLevelTable():getNormalRaidListSize();
		if(userLv < 30) then
			local content = _G.TextManager():getText("needlv");
			_G.UIManager():FireEvent3s(_G.UE_SHOW, content , "", "", "tanchukuang");
			return;
		elseif(normalGuanSize < 10) then
			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("tips"), "", "", "tanchukuang");
			return;	
		end
		local secondRaidListSize = _G.GuanKaLevelTable():getSecondRaidListSize();
		local destLevelId = nil;
		if(secondRaidListSize > 0) then
			destLevelId = _G.common_openNextLevel_judge(1, secondRaidListSize);
			_G.GuanKaLevelTable():setCurLevelId(destLevelId);
		else 
			local chapterId, destLevelId = _G.common_openJingyingNextLevel_judge();
			if destLevelId ~= -1 then
				_G.GuanKaLevelTable():setCurLevelId(destLevelId);
			end
		end
		_G.GuanKaLevelTable():setLevelStatus(_G.GuanKaLevelTable().LS_SECOND);
	end

	_G.UIManager():FireEvent(_G.UE_RUNE_UPDATE, "guanqia_page");   --mCurChapterIndex = -1;
	_G.UIManager():FireEvent(_G.UE_SHOW, "guanqia_page");
end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	local name = _touchSender:getName();
	_G.print("---ListView_onTouch   name-----", name)
	if name == "btngo" then
		local num = _touchSender:getUserString("num")
		num = _G.tonumber(num)
		--status:1未领取 2可以领取 0已经领取
		if taskTB[num].status == 2 then
			_G.sendC2SCmd("ccl:getTaskReward:"..taskTB[num].taskId..":1536")
		elseif taskTB[num].status == 1 then
			local taskId = taskTB[num].taskId
			local tasktable = _G.TaskTable():getItemById(taskId);
			
			local taskGoto = {}
			local taskGoto2 = {}
			taskGoto[num] = tasktable.m_goto
		    taskGoto2[num] = _G.splitToInt(taskGoto[num], ",");
		    _G.print("--taskGoto2[num][1]---", taskGoto2[num][1])
			local lv = _G.UserManager():getLevel();

		    if taskGoto2[num][1] == 0 then  --领取体力
		    	_G.UIManager():getUIViewByName("jiangli"):setUserString("SrcUIName", "Item_yunyinghuodong_guaguale");
				_G.UIManager():FireEvent(_G.UE_SHOW, "jiangli");	
			elseif taskGoto2[num][1] == 1 then  --普通 副本
				_G.UIManager():getUIViewByName("guanqia_page"):setUserString("SrcUIName", "Item_yunyinghuodong_guaguale");
				onClick_guanqia_page(1)									
			elseif taskGoto2[num][1] == 2 then 	--精英副本
				if lv < _G.SYS_OPENLV_BATTLE then
					_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText2("Tips",_G.SYS_OPENLV_BATTLE), "", "", "tanchukuang");
					return
				end
				_G.UIManager():getUIViewByName("guanqia_page"):setUserString("SrcUIName", "Item_yunyinghuodong_guaguale");
				onClick_guanqia_page(2)
			elseif taskGoto2[num][1] == 3 then 	--英雄界面
				--_G.UIManager():FireEvent1f(_G.UE_SHOW, _G.OPEN_BAG_TYPE.NORMAL_OPEN, "");	
			elseif taskGoto2[num][1] == 4 then 	--裂缝飞盘
				--_G.UIManager():FireEvent1f(_G.UE_SHOW, _G.OPEN_BAG_TYPE.NORMAL_OPEN, "beibao");	
			elseif taskGoto2[num][1] == 5 then 	--点金手
				_G.UIManager():getUIViewByName("dianjinshou"):setUserString("SrcUIName", "Item_yunyinghuodong_guaguale");
				_G.UIManager():FireEvent(_G.UE_SHOW,  "dianjinshou");	
			elseif taskGoto2[num][1] == 6 then 	--抽扭蛋
				_G.UIManager():getUIViewByName("bianqiang_niudan"):setUserString("SrcUIName", "Item_yunyinghuodong_guaguale");
				_G.UIManager():FireEvent(_G.UE_SHOW, "bianqiang_niudan");	
			elseif taskGoto2[num][1] == 7 then 	--精神时光屋
				if lv < _G.SYS_OPENLV_JSSGW then
					_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText2("Tips",_G.SYS_OPENLV_BATTLE), "", "", "tanchukuang");
					return
				end
				_G.UIManager():FireEvent(_G.UE_HIDE, "main");
				_G.UIManager():getUIViewByName("fuben_jingshenshiguangwu"):setUserString("SrcUIName", "Item_yunyinghuodong_guaguale");
				_G.UIManager():FireEvent(_G.UE_SHOW, "fuben_jingshenshiguangwu");	
			elseif taskGoto2[num][1] == 8 then 	--商店
				_G.UIManager():getUIViewByName("zhujiemian_shangdian"):setUserString("SrcUIName", "Item_yunyinghuodong_guaguale");
				_G.UIManager():FireEvent(_G.UE_SHOW,  "zhujiemian_shangdian");					
			elseif taskGoto2[num][1] == 9 then 	--充值界面
				_G.UIManager():getUIViewByName("chongzhi"):setUserString("SrcUIName", "Item_yunyinghuodong_guaguale");
				_G.UIManager():FireEvent(_G.UE_SHOW,  "chongzhi");	
			elseif taskGoto2[num][1] == 10 then 	--竞技场
				if lv < _G.SYS_OPENLV_ARENA then
					_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText2("Tips",_G.SYS_OPENLV_ARENA), "", "", "tanchukuang");
					return
				end
				_G.UIManager():getUIViewByName("zhujiemian_wudaohui"):setUserString("SrcUIName", "Item_yunyinghuodong_guaguale");
				_G.UIManager():FireEvent(_G.UE_SHOW,  "zhujiemian_wudaohui");	
			elseif taskGoto2[num][1] == 11 then 	--英雄界面
				_G.UIManager():getUIViewByName("beibao"):setUserString("SrcUIName", "Item_yunyinghuodong_guaguale");
				_G.UIManager():FireEvent1f(_G.UE_SHOW, _G.OPEN_BAG_TYPE.HERO_SELECT_EQUIP, "beibao");	
			elseif taskGoto2[num][1] == 12 then 	--附魔界面
				--_G.UIManager():FireEvent1f(_G.UE_SHOW, _G.OPEN_BAG_TYPE.NORMAL_OPEN, "beibao");	
			elseif taskGoto2[num][1] == 13 then 	--挖矿界面
				_G.UIManager():getUIViewByName("zhujiemian_xingqiushouwei"):setUserString("SrcUIName", "Item_yunyinghuodong_guaguale");
				_G.UIManager():FireEvent1s(_G.UE_SHOW, "open","zhujiemian_xingqiushouwei");	
			elseif taskGoto2[num][1] == 14 then    --背包
				_G.UIManager():getUIViewByName("beibao"):setUserString("SrcUIName", "Item_yunyinghuodong_guaguale");
				_G.UIManager():FireEvent1f(_G.UE_SHOW, _G.OPEN_BAG_TYPE.NORMAL_OPEN, "beibao");	
			elseif taskGoto2[num][1] == 15 then 	--刀锋迷宫
				if lv < _G.SYS_OPENLV_KALINTA then
					_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText2("Tips",_G.SYS_OPENLV_KALINTA), "", "", "tanchukuang");
					return
				end
				_G.UIManager():getUIViewByName("fuben_duohuikalinta"):setUserString("SrcUIName", "Item_yunyinghuodong_guaguale");
				_G.UIManager():FireEvent(_G.UE_SHOW, "fuben_duohuikalinta");
			elseif taskGoto2[num][1] == 16 then 	--队伍界面	
				_G.UIManager():getUIViewByName("yingxiong_xiangqing"):setUserString("SrcUIName", "Item_yunyinghuodong_guaguale");
				_G.UIManager():FireEvent(_G.UE_SHOW, "yingxiong_xiangqing");	
			elseif taskGoto2[num][1] == 17 then 	--熔炉界面
				_G.UIManager():getUIViewByName("zhujiemian_ronglu_hecheng"):setUserString("SrcUIName", "Item_yunyinghuodong_guaguale");
				_G.UIManager():FireEvent1s(_G.UE_SHOW, "open", "zhujiemian_ronglu_hecheng");	
			elseif taskGoto2[num][1] == 18 then    --冒险
				if lv < _G.SYS_OPENLV_RISK then
					_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText2("Tips",_G.SYS_OPENLV_RISK), "", "", "tanchukuang");
					return
				end
				_G.UIManager():getUIViewByName("zhujiemian_tansuo"):setUserString("SrcUIName", "Item_yunyinghuodong_guaguale");
				_G.UIManager():FireEvent(_G.UE_SHOW, "zhujiemian_tansuo")
			elseif taskGoto2[num][1] == 19 then    --英雄殿堂
				if lv < _G.SYS_OPENLV_HEROHALL then
					_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText2("Tips",_G.SYS_OPENLV_KALINTA), "", "", "tanchukuang");
					return
				end
				_G.UIManager():getUIViewByName("zhujiemian_yingxiong_diantang"):setUserString("SrcUIName", "Item_yunyinghuodong_guaguale");
				_G.UIManager():FireEvent(_G.UE_SHOW, "zhujiemian_yingxiong_diantang")
			end 
			_G.UIManager():FireEvent1f(_G.UE_HIDE, 1, "Item_yunyinghuodong_xingyunfanpai");
			_G.UIManager():FireEvent1f(_G.UE_HIDE, 1, "Item_yunyinghuodong_jubaopen");
			_G.UIManager():FireEvent1f(_G.UE_HIDE, 1, "Item_yunyinghuodong_touzijihua");	
			_G.UIManager():FireEvent1f(_G.UE_HIDE, 1, "Item_yunyinghuodong_guaguale");	
			_G.UIManager():FireEvent(_G.UE_HIDE, "huodong_yunyinghuodong");
			this:hide()
		end
	elseif name == "item_di" then
		local itemId = _touchSender:getUserString("itemId")
		_G.UIManager():FireEvent1s(_G.UE_SHOW, itemId, "tanchu_tips");
	end
end

