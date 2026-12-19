
local tanchukuang_layout = nil;
local noOperation = nil;
local tips = nil;
local content = nil;
local CMD_cancel = "";
local CMD_ok = "";
local CMD_yes = "";
local MyArg3 = nil;

local btn_ok;
local btn_cancel;
local btn_close;
local close_txt;
function init()
	local rootNode = this:getLayout();
	tanchukuang_layout = _G.CTypeCast:findLayout(rootNode, "tanchukuang_layout");
	noOperation = _G.CTypeCast:findLayout(rootNode, "noOperation");
	tips = _G.CTypeCast:findText(rootNode, "tips");
	content = _G.CTypeCast:findText(rootNode, "content");
	btn_ok = _G.CTypeCast:findButton(rootNode, "btn_ok");
	btn_cancel = _G.CTypeCast:findButton(rootNode, "btn_cancel");
	btn_close = _G.CTypeCast:findButton(rootNode, "btn_close");
	close_txt = _G.CTypeCast:findText(rootNode, "close_txt");
	close_txt:setString(_G.TextManager():getText("st_secret_guanbi"));
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2,_arg3)

	if _ue == _G.UE_SHOW then
		this:show();
		MyArg3 = _arg3;
		_G.print("--------------_arg0:".._arg0.." _arg1:".._arg1.." _arg2:".._arg2);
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
			tanchukuang_layout:setVisible(true);
			noOperation:setVisible(false);

			initData(_arg0, _arg1, _arg2);
		end
		
	elseif _ue == _G.UE_HIDE then
		this:close();
	elseif _ue == _G.UE_SHOW2 then
		this:show();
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
		elseif (CMD_ok == "skxld:refresh") then
		    local uuid = _G.UserManager():getUuid(); --刷新任务
		    _G.sendC2SCmd("universeTask:refreshTask:"..uuid)
        elseif (CMD_ok == "skxld:lijiwancheng") then --立即完成任务
		    _G.print("skxld:lijiwancheng");
            local uuid = _G.UserManager():getUuid(); --刷新任务
		    _G.sendC2SCmd("universeTask:atOnceFinish:".._G.tonumber(MyArg3)..":"..uuid)	
        elseif (CMD_ok == "skxld:oneKeyRefresh") then --一键刷新
		    _G.print("skxld:oneKeyRefresh");
            --local uuid = _G.UserManager():getUuid(); 
		    _G.sendC2SCmd("universeTask:oneKeyRefresh")	--		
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
	elseif name == "btn_close" then --关闭弹框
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
	btn_close:setVisible(false);
	if CMD_ok == "vip_No_refresh" then
	   btn_ok:setVisible(false);
       btn_cancel:setVisible(false);
       btn_close:setVisible(true);
	end
	content:setString(_content);
end

function tanchukuang_Hide()
	_G.MyTimer():unregisterAgent("tanchukuangHide", this:getName());
	this:close();
end