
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
local colorTable = {};
local unlockRmb = 0;
local unlockPondId = 0;
function init()
	local rootNode = this:getLayout();

	colorTable = {"#ffffff","#ff0000"}

	tanchukuang_layout = _G.CTypeCast:findLayout(rootNode, "tanchukuang_layout");
	noOperation = _G.CTypeCast:findLayout(rootNode, "noOperation");
	tips = _G.CTypeCast:findText(rootNode, "tips");
	content = _G.CTypeCast:findText(rootNode, "content");
	content2 = _G.CTypeCast:findText(rootNode, "content2");
	content2:setVisible(false)

	btn_cancel_txt = _G.CTypeCast:findText(rootNode, "btn_cancel_txt");
	btn_ok_txt = _G.CTypeCast:findText(rootNode, "btn_ok_txt");

	btn_cancel_txt:setString(_G.TextManager():getText("tanchu_shezhi_bianjimingzitxtno"))
	btn_ok_txt:setString(_G.TextManager():getText("tanchu_shezhi_bianjimingzitxtyes"))
	unlockRmb = 0;
	unlockPondId = 0;
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2, _arg3)
	if _ue == _G.UE_SHOW then
		this:show();
		_G.print("UE_SHOW:  _arg0, _arg1, _arg2, _arg3:  ", _arg0, _arg1, _arg2, _arg3);
		if _arg2 =="fishingUnlock"  then
		   _G.print("_arg3=======".._arg3);
		   --1008#23
		   unlockRmb =  _G.SuperTools():splitString(_arg3, "#", 0);
		   unlockPondId =  _G.SuperTools():splitString(_arg3, "#", 1);
           _G.print("unlockRmb="..unlockRmb);
		   _G.print("unlockPondId="..unlockPondId);
		   
		end
	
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
		elseif _arg0 == "kuafuliaotian" then --跨服聊天
			tanchukuang_layout:setVisible(true);
			noOperation:setVisible(false);
			message = _arg2
			cur_mode = _G.tonumber(_arg3)
			initData(_arg1, "", "kuafuliaotian")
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
		elseif _G.SuperTools():hasTag(CMD_ok, "hero:heroNatureUpdate:") == true then --性格升级
			_G.UIManager():FireEvent1s(_G.UE_SHOW, CMD_ok,"tanchu_character_jingyan");
			this:close();
			return
		elseif(CMD_ok == "kuafuliaotian") then  --跨服聊天
			_G.print("---CMD_ok---kuafuliaotian----")
			liaotian_go(message, cur_mode);
		elseif _G.SuperTools():hasTag(CMD_ok, "hero:heroNatureFlush") == true then --性格重刷
			local cmdTab = _G.split(CMD_ok,";")
			for i = 1 ,#cmdTab do
				_G.sendC2SCmd(cmdTab[i]);
			end
			this:close();
			return
		elseif (CMD_ok == "fishingUnlock")  then --钓鱼系统
		      local zuanshi = _G.tonumber(_G.UserManager():getRmb());
			  if _G.tonumber(unlockRmb) >= zuanshi then --解锁
			     local msg = "fish:unlockFish:"..unlockPondId;
	             _G.sendC2SCmd(msg);
			  else --跳转商店
			     _G.UIManager():FireEvent1f(_G.UE_SHOW,1, "zhujiemian_shangdian");
			  end
			  this:close();
		elseif (CMD_ok == "fishingMainBack")  then --返回鱼池界面
		      local msg = "fish:openUi";
			 _G.sendC2SCmd(msg);
			 _G.UIManager():FireEvent(_G.UE_HIDE, "fishing_main");
		elseif (CMD_ok == "NoRmbKey")  then --跳转商店界面
              --_G.UIManager():FireEvent1f(_G.UE_SHOW,1, "zhujiemian_shangdian");
			  _G.UIManager():FireEvent(_G.UE_SHOW, "chongzhi");
			  this:close();
			 return
		elseif (CMD_ok == "fishingNoMoneyKey")  then --跳转金币商店界面
		     _G.print("+++++fishingNoMoneyKey");
             _G.UIManager():FireEvent(_G.UE_SHOW, "dianjinshou");
			 this:close();
			return
		elseif (CMD_ok == "xiaZhuBtnKey")  then --下注
		     --local msg = "kursaal:race:betConfirm:下注砖石:下注英雄";   
		    --_G.sendC2SCmd(msg);
			_G.UIManager():FireEvent(_G.UE_UPDATE, "racehorse_xiazhu");
			this:close();
			return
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
	if _okCmd == "karimTower:sweep:1" then
		content2:setString(_content);
		content2:setVisible(true);
		content:setVisible(false);
	else
		content2:setVisible(false);
		content:setVisible(true);
		content = _G.RichText:create(content, true);
		content:setText(_content);
	end
end

function tanchukuang_Hide()
	_G.MyTimer():unregisterAgent("tanchukuangHide", this:getName());
	this:close();
end

function liaotian_go(message, cur_mode)
	local charTab = {}
	charTab["<"] = "＜"
	charTab[">"] = "＞"
	charTab["#"] = "＃"
	message = _G.common_specialCharReplace(message, charTab)
	local cur_mode = _G.tonumber(cur_mode)
	_G.print("liaotian_go: message, cur_mode:  ", message, cur_mode);
		
	local soundUrl = "";
	local receiver = "";
	message = _G.ChatManager():chatInsertColorCode(message,colorTable[2]);
	_G.ChatManager():sendKuaFuChatMessage(receiver, cur_mode, message,soundUrl);
	this:hide();
end
