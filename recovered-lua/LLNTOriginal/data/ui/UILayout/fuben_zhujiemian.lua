local openLvTab = {};
local lockTab = {};
local fubenTab = {};
local openLvText = {};
local isOpenTab = {};
local redPoint = {};

local redFlagArray = {0, 0, 0, 0, 0, 0};

local rootNode;
function init()
	rootNode = this:getLayout();

	openLvTab = {};
	openLvTab[1] = _G.SYS_OPENLV_SPACE;
	openLvTab[2] = _G.SYS_OPENLV_KALINTA;
	openLvTab[3] = _G.SYS_OPENLV_QIYU;
	openLvTab[4] = _G.SYS_OPENLV_WORLD;
	openLvTab[5] = _G.SYS_OPENLV_HEROHALL;
	openLvTab[6] = _G.SYS_OPENLV_HONGCHOUJUNYAOSAI;
	openLvTab[7] = _G.SYS_OPENLV_YUZHOUWUDAOHUI;

	lockTab = {};
	lockTab[1] = _G.CTypeCast:findImageView(rootNode, "fb_lock1");
	lockTab[2] = _G.CTypeCast:findImageView(rootNode, "fb_lock2");
	lockTab[3] = _G.CTypeCast:findImageView(rootNode, "fb_lock3");
	lockTab[4] = _G.CTypeCast:findImageView(rootNode, "fb_lock4");
	lockTab[5] = _G.CTypeCast:findImageView(rootNode, "fb_lock5");
	lockTab[6] = _G.CTypeCast:findImageView(rootNode, "fb_lock6");
	lockTab[7] = _G.CTypeCast:findImageView(rootNode, "fb_lock7");

	openLvText = {};
	openLvText[1] = _G.CTypeCast:findText(rootNode, "fb_openLv1");
	openLvText[2] = _G.CTypeCast:findText(rootNode, "fb_openLv2");
	openLvText[3] = _G.CTypeCast:findText(rootNode, "fb_openLv3");
	openLvText[4] = _G.CTypeCast:findText(rootNode, "fb_openLv4");
	openLvText[5] = _G.CTypeCast:findText(rootNode, "fb_openLv5");
	openLvText[6] = _G.CTypeCast:findText(rootNode, "fb_openLv6");
	openLvText[7] = _G.CTypeCast:findText(rootNode, "fb_openLv7");

	redPoint = {};
	redPoint[1] = _G.CTypeCast:findImageView(rootNode, "redpoint1");
	redPoint[2] = _G.CTypeCast:findImageView(rootNode, "redpoint2");
	redPoint[3] = _G.CTypeCast:findImageView(rootNode, "redpoint3");
	redPoint[4] = _G.CTypeCast:findImageView(rootNode, "redpoint4");
	redPoint[5] = _G.CTypeCast:findImageView(rootNode, "redpoint5");
	redPoint[6] = _G.CTypeCast:findImageView(rootNode, "redpoint6");
	
	for i=1,6 do
		redPoint[i]:setVisible(false);
	end
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)

	if _ue == _G.UE_SHOW then
		this:show();
		initData()

		local srcUIName = this:getUserString("SrcUIName", false);
		if(srcUIName ~= nil) then
			if(srcUIName == "huodong_qitiankuanghuan") then
				_G.UIManager():FireEvent(_G.UE_HIDE, srcUIName);
				_G.UIManager():FireEvent(_G.UE_HIDE, "main");
			else
				_G.UIManager():FireEvent(_G.UE_HIDE, srcUIName);
			end
		end
	elseif _ue == _G.UE_HIDE then
		this:close();
	elseif _ue == _G.UE_RECEIVE_BROADCAST then
		
	elseif _ue == _G.UE_REAPOINT_UPDATE then 									--副本页面红点   _arg0：类型   _arg1：红点状态      1：显示  0：隐藏
		--目测还要加三个 往下加即可 协议可能需要服务端新增 在 client\trunk\Src\NetWork\RedPointManager.cpp
		_arg0 = _G.tonumber(_arg0) 
		_arg1 = _G.tonumber(_arg1)

		redPointFlagUpdate(_arg0, _arg1);

		if this:isShow() == true then
			updateRedPointWidget(_arg0, _arg1);
		end

		-- if _arg0 == 1 then  													--错位时空
		-- 	redflag1 = _arg1;
		-- 	if _arg1 == 0 then 
		-- 		redPoint[1]:setVisible(false)
		-- 	elseif _arg1 == 1 then 
		-- 		redPoint[1]:setVisible(true)	
		-- 	end
		-- elseif _arg0 == 2 then  												--卡林塔
		-- 	redflag2 = _arg1;
		-- 	if _arg1 == 0 then 
		-- 		redPoint[2]:setVisible(false)
		-- 	elseif _arg1 == 1 then 
		-- 		redPoint[2]:setVisible(false)   --策划说没有红点 @jt 2016/7/13
		-- 	end
		-- elseif _arg0 == 3 then  												--奇遇
		-- 	redflag3 = _arg1;
		-- 	if _arg1 == 0 then 
		-- 		redPoint[3]:setVisible(false)
		-- 	elseif _arg1 == 1 then 
		-- 		redPoint[3]:setVisible(true)	
		-- 	end	
		-- elseif _arg0 == 4 then  												--世界boss
		-- 	redflag4 = _arg1;
		-- 	if _arg1 == 0 then 
		-- 		redPoint[4]:setVisible(false)
		-- 	elseif _arg1 == 1 then 
		-- 		redPoint[4]:setVisible(true)	
		-- 	end			
		-- end	
		zhujiemian_redpoint_deal(redFlagArray[1], redFlagArray[2], redFlagArray[3], redFlagArray[4], redFlagArray[5], redFlagArray[6]); 				--发送主界面红点
	end
end

function redPointFlagUpdate( type, redFlag )
	-- body
	redFlagArray[type] = redFlag;
end

function updateRedPointWidget(type, redFlag)
	-- body
	if redFlag == 0 then
		redPoint[type]:setVisible(false);
	elseif redFlag == 1 then
		redPoint[type]:setVisible(true);
	end
end

function onLoadJson(_result, _jsonString)

end

function onClick(_sender)
	local name = _sender:getName();
	_G.print("click name:" .. name);
	local content = _G.TextManager():getText("unlock");
	if(name == "jingshenshiguangwu") then
		if(isOpenTab[1] == false) then
			_G.UIManager():FireEvent3s(_G.UE_SHOW, content, "", "", "tanchukuang");
			return;
		end
		_G.UIManager():getUIViewByName("fuben_jingshenshiguangwu"):setUserString("SrcUIName", this:getName());
		_G.UIManager():FireEvent(_G.UE_SHOW, "fuben_jingshenshiguangwu");
	elseif(name == "kalinta") then
		if(isOpenTab[2] == false) then
			_G.UIManager():FireEvent3s(_G.UE_SHOW, content, "", "", "tanchukuang");
			return;
		end
		_G.UIManager():getUIViewByName("fuben_duohuikalinta"):setUserString("SrcUIName", this:getName());
		_G.UIManager():FireEvent(_G.UE_SHOW, "fuben_duohuikalinta");
	elseif(name == "qiyu") then
		if(isOpenTab[3] == false) then
			_G.UIManager():FireEvent3s(_G.UE_SHOW, content, "", "", "tanchukuang");
			return;
		end
		_G.UIManager():getUIViewByName("fuben_babidifeichuan"):setUserString("SrcUIName", this:getName());
		_G.UIManager():FireEvent(_G.UE_SHOW, "fuben_babidifeichuan");
	elseif(name == "shijieboss") then
		if(isOpenTab[4] == false) then
			_G.UIManager():FireEvent3s(_G.UE_SHOW, content, "", "", "tanchukuang");
			return;
		end
		_G.UIManager():getUIViewByName("fuben_shijieboss"):setUserString("SrcUIName", this:getName());
		_G.UIManager():FireEvent(_G.UE_SHOW, "fuben_shijieboss");  
	elseif(name == "yinxiongdiantang") then
		if _G.ConfigManager():getResType() == 1 then
			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("coming_soon"), "", "", "tanchukuang");
		else
			if(isOpenTab[5] == false) then
				_G.UIManager():FireEvent3s(_G.UE_SHOW, content, "", "", "tanchukuang");
				
				return;
			end
			_G.UIManager():getUIViewByName("zhujiemian_yingxiong_diantang"):setUserString("SrcUIName", this:getName());
			_G.UIManager():FireEvent(_G.UE_SHOW, "zhujiemian_yingxiong_diantang"); 
		end
	elseif(name == "hongchoujunjidi") then
		--_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("coming_soon"), "", "", "tanchukuang");
		 if(isOpenTab[6] == false) then
			_G.UIManager():FireEvent3s(_G.UE_SHOW, content, "", "", "tanchukuang");
		 	return;
		 end
		 _G.UIManager():getUIViewByName("fuben_hongchoujunyaosai"):setUserString("SrcUIName", this:getName());
		 _G.UIManager():FireEvent(_G.UE_SHOW, "fuben_hongchoujunyaosai");	
	elseif(name == "other") then
		--_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("coming_soon"), "", "", "tanchukuang");
		 if(isOpenTab[7] == false) then
			_G.UIManager():FireEvent3s(_G.UE_SHOW, content, "", "", "tanchukuang");
		 	return;
		 end
		_G.UIManager():getUIViewByName("zhujiemian_yuzhouwudaohui"):setUserString("SrcUIName", this:getName());
		_G.UIManager():FireEvent1s(_G.UE_SHOW, "", "zhujiemian_yuzhouwudaohui");
	elseif(name == "fuben_back_main") then
		local srcUIName = this:getUserString("SrcUIName", true);
		_G.print("srcUIName:" .. srcUIName);
		if(srcUIName ~= nil) then
			if(srcUIName == "huodong_qitiankuanghuan") then
				_G.UIManager():FireEvent(_G.UE_SHOW, "main");
				_G.UIManager():FireEvent(_G.UE_UPDATE_DATA, srcUIName);  --update,qitian记录点击的日和组
			else
				_G.UIManager():FireEvent(_G.UE_SHOW, srcUIName);
			end
		end
		this:close();
		zhujiemian_redpoint_deal(redFlagArray[1], redFlagArray[2], redFlagArray[3], redFlagArray[4], redFlagArray[5], redFlagArray[6]);
	end
end

function initData()
	local playerLv = _G.UserManager():getLevel();
	_G.print("playerLv " .. playerLv);

	for i=1 , 7 do
		local openLv = openLvTab[i];
		openLvText[i]:setString(_G.TextManager():getText2("fuben_openlv",openLv));

		if(openLvTab[i] <= playerLv) then
			lockTab[i]:setVisible(false);
			openLvText[i]:setVisible(false);
			isOpenTab[i] = true;
		else
			lockTab[i]:setVisible(true);
			openLvText[i]:setVisible(true);
			isOpenTab[i] = false;
		end

		updateRedPointWidget(i, redFlagArray[i]);
	end

end

function zhujiemian_redpoint_deal(flag1, flag2, flag3, flag4, flag5, flag6)

	if flag1 == 0 and flag2 == 0 and flag3 == 0 and flag4 == 0 and flag5 == 0 and flag6 == 0 then
		_G.UIManager():FireEvent2f(_G.UE_REAPOINT_UPDATE, 7, 0, "main");
	else
		_G.UIManager():FireEvent2f(_G.UE_REAPOINT_UPDATE, 7, 1, "main");
	end
end