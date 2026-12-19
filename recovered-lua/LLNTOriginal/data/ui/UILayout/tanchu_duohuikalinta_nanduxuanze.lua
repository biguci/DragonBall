
local monstersTab = {};
local guankaId = nil;
local klt_nandu_guanka = nil;
local cantake_Tab = {};
local gspoint_Tab = {};
function init()

	local thisLayout = this:getLayout();
	for i=1,3 do 
		monstersTab[i] = {}
		monstersTab[i][0] = _G.CTypeCast:findText(thisLayout, "zhanli_text"..i);
		monstersTab[i][1] = _G.CTypeCast:findImageView(thisLayout, "award_bg"..i);
		monstersTab[i][2] = _G.CTypeCast:findImageView(thisLayout, "award_icon"..i);
		monstersTab[i][3] = _G.CTypeCast:findImageView(thisLayout, "award_kuang"..i);
		monstersTab[i][4] = _G.CTypeCast:findTextBMFont(thisLayout, "award_num"..i);
	end	
	klt_nandu_guanka = _G.CTypeCast:findTextBMFont(thisLayout, "klt_nandu_guanka");
	fight_diff1 = _G.CTypeCast:findButton(thisLayout, "fight_diff1");
	fight_diff2 = _G.CTypeCast:findButton(thisLayout, "fight_diff2");
	fight_diff3 = _G.CTypeCast:findButton(thisLayout, "fight_diff3");
	buff_desc = _G.CTypeCast:findText(thisLayout, "buff_desc");
	buff_num = _G.CTypeCast:findText(thisLayout, "buff_num");
	klt_nandu_close = _G.CTypeCast:findButton(thisLayout, "klt_nandu_close");
	monster_buff_txt = _G.CTypeCast:findText(thisLayout, "monster_buff_txt");

	for i=1,3 do
		cantake_Tab[i] = _G.CTypeCast:findText(thisLayout, "cantake_txt"..i);
		gspoint_Tab[i] = _G.CTypeCast:findText(thisLayout, "gspoint_txt"..i);

		cantake_Tab[i]:setString(_G.TextManager():getText("win_awards"))
		gspoint_Tab[i]:setString(_G.TextManager():getText("gsPoint"))
	end	
	monster_buff_txt:setString(_G.TextManager():getText("monster_buff"))
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)

	if _ue == _G.UE_SHOW then
		if(_G.tonumber(_arg0) > 0) then
			guankaId = _arg0;
		end

		_G.CPacketManager:sendC2SCmd("karimTower:openFloor:"..guankaId..":0");
		
		klt_nandu_guanka:setString("Ải "..guankaId.."关")
	elseif _ue == _G.UE_HIDE then
		this:hide();
	elseif _ue == _G.UE_RECEIVE_BROADCAST then
		
	end

end

function onLoadJson(_result, _jsonString)
	_G.print(_jsonString);
	local content  = _G.cjson.decode(_jsonString);
	local id = content["id"]
	local buffId = content["buff"]
	local buff_st = _G.BufferTable():getItemById(buffId);
	local desc = buff_st.description;
	local descTab = _G.split(desc, "+")
	buff_desc:setString(descTab[1])
	buff_num:setString("+"..descTab[2])
		
	local monsters = content["monsters"]
	for k,v in _G.pairs(monsters) do
		local diff = v["diff"]
		local rgs = v["rgs"]
		monstersTab[k][0]:setString(rgs)
		local awards = {};
		awards = v["awards"]
		local itype = awards[1]["t"]
		_G.print(itype)
		local inum = awards[1]["v"]
		if itype == 0 then      
			monstersTab[k][2]:loadTexture("5044");
			monstersTab[k][2]:setUserString("itemId",0)
			monstersTab[k][4]:setString("x"..inum)
		elseif	itype == 1 then     --钻石
			local itemId = 8719 
			local itemBase = _G.ItemTable():getItemById(itemId);
			local startLv = itemBase.startLv;
			local kuangIcon = _G.getPinjieColor(startLv);
			local bgIcon = _G.getPinjieBackground(startLv);
			monstersTab[k][1]:loadTexture(bgIcon)
			monstersTab[k][2]:loadTexture("5030");
			monstersTab[k][2]:setUserString("itemId",itemId)
			monstersTab[k][3]:loadTexture(kuangIcon);
			monstersTab[k][4]:setString("x"..inum)
		elseif	itype == 4 then
			local itemId = awards[1]["id"]
			local itemBase = _G.ItemTable():getItemById(itemId);
			local photoId = itemBase.photoId;
			local startLv = itemBase.startLv;
			local kuangIcon = _G.getPinjieColor(startLv);
			local bgIcon = _G.getPinjieBackground(startLv);
			monstersTab[k][1]:loadTexture(bgIcon)
			monstersTab[k][2]:loadTexture(photoId);
			monstersTab[k][2]:setUserString("itemId",itemId)
			monstersTab[k][3]:loadTexture(kuangIcon);
			monstersTab[k][4]:setString("x"..inum)	
		elseif itype == 8 then --徽章
			
			local itemId = 8721
			local itemBase = _G.ItemTable():getItemById(itemId);
			local startLv = itemBase.startLv;
			local kuangIcon = _G.getPinjieColor(startLv);
			local bgIcon = _G.getPinjieBackground(startLv);
			monstersTab[k][1]:loadTexture(bgIcon)
			monstersTab[k][2]:loadTexture("5203");
			monstersTab[k][2]:setUserString("itemId",itemId)
			monstersTab[k][3]:loadTexture(kuangIcon);
			monstersTab[k][4]:setString("x"..inum)	
		end	
	end	

	this:show();
end

function onClick(_sender)
	local name = _sender:getName();
	if name == "klt_nandu_close" then
		this:close();
	-- elseif name == "fight_diff1" then	
	-- 	_G.print("karimTower:challenge:0:0");
	-- 	_G.CPacketManager:sendC2SCmd("karimTower:challenge:"..guankaId..":0:0");
	-- 	_G.SuperTools():showDamper_Net(true);
	-- 	this:close();
	-- elseif name == "fight_diff2" then	
	-- 	_G.CPacketManager:sendC2SCmd("karimTower:challenge:"..guankaId..":0:1");
	-- 	_G.SuperTools():showDamper_Net(true);
	-- 	this:close();
	-- elseif name == "fight_diff3" then	
	-- 	_G.CPacketManager:sendC2SCmd("karimTower:challenge:"..guankaId..":0:2");	
	-- 	_G.SuperTools():showDamper_Net(true);
	-- 	this:close();
	elseif name =="award_icon1"	then
		local id = monstersTab[1][2]:getUserString("itemId")
		_G.UIManager():FireEvent1s(_G.UE_SHOW, id, "tanchu_tips");
	elseif name =="award_icon2"	then
		local id = monstersTab[2][2]:getUserString("itemId")
		_G.UIManager():FireEvent1s(_G.UE_SHOW, id, "tanchu_tips");
	elseif name =="award_icon3"	then	
		local id = monstersTab[3][2]:getUserString("itemId")
		_G.UIManager():FireEvent1s(_G.UE_SHOW, id, "tanchu_tips");
	end	

	for i=1,3 do
		if(name == "fight_diff" .. i) then
			_G.CPacketManager:sendC2SCmd("karimTower:challenge:"..guankaId..":0:" .. i-1);
			_G.SuperTools():showDamper_Net(true);
			--保存进入战斗前需要隐藏的脚本名，战斗加载过程中会隐藏
			_G.UIManager():addFightHideUI("tanchu_duohuikalinta_nanduxuanze");
			_G.UIManager():addFightHideUI("fuben_duohuikalinta");
			return;
		end
	end
end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	--_sender 对应list , _touchSender 对应点中的控件 

end