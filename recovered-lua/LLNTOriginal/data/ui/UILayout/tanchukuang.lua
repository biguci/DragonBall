
local tanchukuang_layout = nil;
local noOperation = nil;
local tips = nil;
local content = nil;
local content2 = nil;
local CMD_cancel = "";
local CMD_ok = "";
local CMD_yes = "";
local btn_cancel_txt = nil
local btn_ok_txt = nil

local message = ""
local cur_mode = -1
local guaguale_curTheme = -1
local colorTable = {};
local ornamentInfo = nil
local deblockingDanRmb = -1

function init()
	local rootNode = this:getLayout();
	tanchukuang_layout = _G.CTypeCast:findLayout(rootNode, "tanchukuang_layout");
	noOperation = _G.CTypeCast:findLayout(rootNode, "noOperation");
	tips = _G.CTypeCast:findText(rootNode, "tips");
	content = _G.CTypeCast:findText(rootNode, "content");
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2, _arg3)
	if _ue == _G.UE_SHOW then
		this:show();
		_G.print("UE_SHOW:  _arg0, _arg1, _arg2, _arg3:  ", _arg0, _arg1, _arg2, _arg3);
		if _arg2 == "" then --有的地方只要一个确定按钮，但是也带cmd（比如账号在其他地方登陆，服务器下发被踢掉的提示）
			tanchukuang_layout:setVisible(false);
			noOperation:setVisible(true);

			CMD_cancel = "";
			CMD_ok = "";
			CMD_yes = _arg1;
			--content:setString(_arg0);
			tips:setString(_arg0);

			--定时
			_G.MyTimer():registerAgent("tanchukuangHide", "tanchukuang_Hide", this:getName(), 2.5, 1, false);
		else
			if _arg2 == "sell_ornament" then
				ornamentInfo = _arg3
			elseif _G.SuperTools():hasTag(_arg2, "hatch:unlockTip:") == true then
				deblockingDanRmb = _G.tonumber(_arg3) 
			end

			tanchukuang_layout:setVisible(true);
			noOperation:setVisible(false);

			initData(_arg0, _arg1, _arg2);
		end
		
	elseif _ue == _G.UE_HIDE then
		this:close();
	elseif _ue == _G.UE_SHOW2 then
		this:show();
		_G.print("UE_SHOW2:  _arg0, _arg1, _arg2, _arg3:  ", _arg0, _arg1, _arg2, _arg3);
		if _arg0=="gameDataError" or _arg0=="NetDisconnect" or _arg0=="NetConnectFailed" or _arg0=="CanNotConnectServer" then --游戏数据异常 网络断开 我只要确定按钮
			tanchukuang_layout:setVisible(false);
			noOperation:setVisible(true);

			local showMsg = _G.TextManager():getText(_arg0); --游戏数据异常
			--content:setString(showMsg);
			tips:setString(showMsg);
			CMD_yes = _arg0;
		elseif _arg0 == "AccountLoginedAgain" then --异地登陆
			tanchukuang_layout:setVisible(false);
			noOperation:setVisible(true);
			tips:setString(_arg1);
			CMD_yes = _arg0;
		elseif _arg0 == "guaguale_ChooseTheme" then --刮刮乐选择主题
			tanchukuang_layout:setVisible(true);
			noOperation:setVisible(false);
			message = _arg1
			_G.YUNYINGHUODONG_GUAGUALEFIRST = true
			cur_mode = _G.tonumber(_arg2)
			initData(_arg1, "", "guaguale_ChooseTheme")
		else
			CMD_yes = "";
		end
	end

end

function onLoadJson(_result, _jsonString)
	_G.print("===========_jsonString:".._jsonString);
end

function onClick(_sender)
	local name = _sender:getName();
	if name == "btn_cancel" then	
		if CMD_cancel == "updateCurHeroLv" then
			_G.UIManager():FireEvent1s(_G.UE_UPDATE, "updateCurHeroLv", "yingxiong_xiangqing");
		else
			if(CMD_cancel == "") then 
				this:close();
				return;
			end
			_G.sendC2SCmd(CMD_cancel);
			_G.SuperTools():showDamper_Net(true);
		end
		this:close();
		
	elseif name == "btn_ok" then
		local isLock = true;
		_G.print("-btn_ok--CMD_ok--",CMD_ok)
		if CMD_ok == "pay:openUi" then
			_G.UIManager():FireEvent(_G.UE_SHOW, "chongzhi");
		elseif CMD_ok == "player:buyEnergy:1" then
			_G.UIManager():FireEvent1s(_G.UE_UPDATE, "power_update","zhujiemian_tansuo");	
		elseif CMD_ok == "shop:openUi" then	
			_G.UIManager():FireEvent1f(_G.UE_SHOW,1, "zhujiemian_shangdian");
		elseif CMD_ok == "closeGuide" then
			isLock = false;
			 _G.GuideManager():closeGuide();
		elseif CMD_ok == "closeGuideS" then
			isLock = false;
			 _G.GuideSManager():closeGuide();
		elseif CMD_ok == "askShengJie" then
			 _G.UIManager():FireEvent1s(_G.UE_UPDATE, "sureUpgrade", "yingxiong_shengjie");
		elseif CMD_ok == "jumpToNiuDan" then
			 _G.UIManager():FireEvent1s(_G.UE_UPDATE, "jumpToNiuDan", "tanchu_shangzhenxuanze_yxhb");	 
		elseif CMD_ok == "jumpToNiuDan2" then
		     _G.UIManager():FireEvent1s(_G.UE_UPDATE, "jumpToNiuDan2", "tanchu_shangzhenxuanze_skxld"); 
		elseif CMD_ok == "xingqiushouwei:openUi" then  --发事件不发cmd
			--_G.UIManager():getUIViewByName("zhujiemian_xingqiushouwei"):setUserString("SrcUIName", "bianqiang_fuwen");  --符文48开放，星球守卫25开放
			_G.UIManager():FireEvent2s(_G.UE_SHOW, "open", "0", "zhujiemian_xingqiushouwei");
			this:close();
			return;
		elseif CMD_ok == "guanqia:tilibuzu" then
			_G.UIManager():FireEvent1f(_G.UE_UPDATE, 1, "guanqia_xuanguan"); --显示“冒险/补充体力面板”
			this:close();
			return;
		elseif _G.SuperTools():hasTag(CMD_ok, "tong:passOnHost:") == true then --联盟传位的二次确认框 点确定要关掉前面所有UI回到联盟主界面
			_G.UIManager():FireEvent(_G.UE_HIDE, "tanchu_caidanlan");
			_G.UIManager():FireEvent(_G.UE_HIDE, "tanchu_lianmeng_chengyuanguanli");
			_G.UIManager():FireEvent(_G.UE_HIDE, "tanchu_lianmeng_guanli");
			_G.UIManager():FireEvent(_G.UE_HIDE, "zhujiemian_lianmeng_xiangqing");
		elseif(CMD_ok == "xiulianshi") then
			_G.UIManager():FireEvent(_G.UE_SHOW, "zhujiemian_xiulian_room");
		elseif(CMD_ok == "cometoniudan") then
			_G.UIManager():FireEvent(_G.UE_RECEIVE_BROADCAST, "bianqiang_niudan");
			this:close();
			return;	
		elseif(CMD_ok == "dianjinshou") then
			_G.UIManager():FireEvent(_G.UE_SHOW, "dianjinshou");
			this:close();
			return;	
		elseif(CMD_ok == "character_fresh") then
			_G.UIManager():getUIViewByName("beibao"):setUserString("SrcUIName", "yingxiong_xiangqing");
			_G.UIManager():FireEvent1f(_G.UE_SHOW, _G.OPEN_BAG_TYPE.NORMAL_OPEN, "beibao");
			this:close();
			return
		elseif(CMD_ok == "character_upgrade") then
			_G.UIManager():getUIViewByName("beibao"):setUserString("SrcUIName", "yingxiong_xiangqing");
			_G.UIManager():FireEvent1f(_G.UE_SHOW, _G.OPEN_BAG_TYPE.NORMAL_OPEN, "beibao");
			this:close();
			return
		elseif _G.SuperTools():hasTag(CMD_ok, "hero:heroNatureUpdate:") == true then --性格升级
			_G.UIManager():FireEvent1s(_G.UE_SHOW, CMD_ok,"tanchu_character_jingyan");
			this:close();
			return
		elseif CMD_ok == "close_qa" then
			_G.UIManager():FireEvent(_G.UE_HIDE, "qa_main");
			this:close();
			return;
		elseif _G.SuperTools():hasTag(CMD_ok, "crystal:useNewCrystal:") == true then --性格重刷
			_G.sendC2SCmd(CMD_ok);
			_G.UIManager():FireEvent(_G.UE_HIDE,"tanchu_crystal_guanzhu_result");
			this:close();
			return	
		elseif _G.SuperTools():hasTag(CMD_ok, "hero:heroNatureFlush") == true then --性格重刷
			local cmdTab = _G.split(CMD_ok,";")
			for i = 1 ,#cmdTab do
				_G.sendC2SCmd(cmdTab[i]);
			end
			this:close();
			return	
		elseif _G.SuperTools():hasTag(CMD_ok, "hatch:hatch:") == true then --加速孵化
			_G.sendC2SCmd(CMD_ok);
			this:close();
			return
		elseif(CMD_ok == "sell_ornament") then  --出售装饰物
			local dataTab = _G.split(ornamentInfo, "_")
			local eggId = dataTab[1]
			local curPositionId = dataTab[2]
			local curBagId = dataTab[3]
			local curAdorningId = dataTab[4]
			_G.UIManager():FireEvent4s(_G.UE_SHOW, eggId, curPositionId, curBagId, curAdorningId, "tanchu_hatch_chushou");
			this:close();
			return;	
		elseif(CMD_ok == "hatchLessProp") then
			_G.UIManager():FireEvent1f(_G.UE_SHOW,14, "zhujiemian_shangdian");
			this:close();
			return;	
		elseif(CMD_ok == "hatchLessIncense") then
			_G.UIManager():FireEvent1f(_G.UE_SHOW,15, "zhujiemian_shangdian");
			this:close();
			return;	
		elseif(CMD_ok == "diceLessGem") then
			_G.UIManager():getUIViewByName("chongzhi"):setUserString("SrcUIName", "dice_play");
			_G.UIManager():FireEvent(_G.UE_SHOW, "chongzhi");
			this:close();
			return;
		elseif _G.SuperTools():hasTag(CMD_ok, "hatch:unlockTip:") == true then  --解锁蛋位
			local diamondNum = _G.UserManager():getRmb();
			if diamondNum < deblockingDanRmb then
				_G.UIManager():FireEvent3s(_G.UE_SHOW,_G.TextManager():getText("hatch_buygem"),"","pay:openUi","tanchukuang");
				return
			end
			_G.sendC2SCmd(CMD_ok);
			this:close();
			return;	
		elseif CMD_ok == "close_qa" then
			_G.UIManager():FireEvent(_G.UE_HIDE, "qa_main");
			this:close();
			return;
		elseif (CMD_ok == "kursaal:dice:cancel") then
			_G.sendC2SCmd(CMD_ok);
			_G.UIManager():FireEvent(_G.UE_HIDE, "dice_play");
			this:close();
			return;	
		elseif CMD_ok == "guaguale_ChooseTheme" then
			_G.UIManager():FireEvent(_G.UE_HIDE,"guaguale_theme");
			_G.sendC2SCmd("ccl:chooseTheme:"..cur_mode);
		elseif CMD_ok == "ccl:changeTheme:1:1" then
			_G.sendC2SCmd(CMD_ok)
			_G.UIManager():FireEvent(_G.UE_HIDE,"guaguale_play");
		end
		
		if isLock == true then
			_G.SuperTools():showDamper_Net(true);
		end
		_G.sendC2SCmd(CMD_ok);
		
		this:close();
		local srcUIName = this:getUserString("SrcUIName", true);
		_G.print("srcUIName:" .. srcUIName);
		if(srcUIName ~= nil) then
			_G.UIManager():FireEvent(_G.UE_UPDATE, srcUIName);
		end
	elseif name == "btn_yes" then  --新tips的btn沿用原来的
		if CMD_yes == "AccountLoginedAgain" then
			_G.GameStateManager():exitGame();
		elseif CMD_yes == "gameDataError" or CMD_yes == "NetDisconnect" or CMD_yes == "NetConnectFailed" or CMD_yes=="CanNotConnectServer" then --游戏数据异常，退出游戏 || 网络断开
			_G.GameStateManager():exitGame();
		end	

		_G.MyTimer():unregisterAgent("tanchukuangHide", this:getName());

		this:close();
	end
end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	--_sender 对应list , _touchSender 对应点中的控件 

end

function initData(_content, _cancelCmd, _okCmd) --双选框使用
	CMD_cancel = _cancelCmd;
	CMD_ok = _okCmd;
	CMD_yes = "";
	content:setString(_content);
end

function tanchukuang_Hide()
	_G.MyTimer():unregisterAgent("tanchukuangHide", this:getName());
	this:close();
end