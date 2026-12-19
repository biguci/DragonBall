--- for zqy --！


local iscancel;
local canGet;
local myType;
local xshd_Timer = "xshd_Timer"

local xshd_item = {}
local item_bg = {}
local item_p = {}
local item_k = {}
local item_num = {}
local item_text = {}

local rootNode
local xshd_percent
local xshd_chenge
local xshd_btnOk
local xshd_btnText
local desc_text


function init()
	rootNode = this:getLayout();
	xshd_percent = _G.CTypeCast:findText(rootNode, "xshd_percent");
	xshd_chenge = _G.CTypeCast:findCheckBox(rootNode, "xshd_chenge");
	xshd_btnOk = _G.CTypeCast:findButton(rootNode, "xshd_btnOk");
	xshd_btnText = _G.CTypeCast:findImageView(rootNode, "xshd_btnText");
	desc_text = _G.CTypeCast:findText(rootNode, "desc_text");

	xshd_item[1] = _G.CTypeCast:findLayout(rootNode, "xshd_item1");
	xshd_item[2] = _G.CTypeCast:findLayout(rootNode, "xshd_item2");
	xshd_item[3] = _G.CTypeCast:findLayout(rootNode, "xshd_item3");

	item_bg[1] = _G.CTypeCast:findImageView(rootNode, "xshd_item_bg1");
	item_bg[2] = _G.CTypeCast:findImageView(rootNode, "xshd_item_bg2");
	item_bg[3] = _G.CTypeCast:findImageView(rootNode, "xshd_item_bg3");

	item_p[1] = _G.CTypeCast:findImageView(rootNode, "xshd_item_tp1");
	item_p[2] = _G.CTypeCast:findImageView(rootNode, "xshd_item_tp2");
	item_p[3] = _G.CTypeCast:findImageView(rootNode, "xshd_item_tp3");

	item_k[1] = _G.CTypeCast:findImageView(rootNode, "xshd_item_k1");
	item_k[2] = _G.CTypeCast:findImageView(rootNode, "xshd_item_k2");
	item_k[3] = _G.CTypeCast:findImageView(rootNode, "xshd_item_k3");

	item_num[1] = _G.CTypeCast:findTextBMFont(rootNode, "xshd_item_v1");
	item_num[2] = _G.CTypeCast:findTextBMFont(rootNode, "xshd_item_v2");
	item_num[3] = _G.CTypeCast:findTextBMFont(rootNode, "xshd_item_v3");

	item_text[1] = _G.CTypeCast:findText(rootNode, "xshd_item_n1");
	item_text[2] = _G.CTypeCast:findText(rootNode, "xshd_item_n2");
	item_text[3] = _G.CTypeCast:findText(rootNode, "xshd_item_n3");

	left_time_txt = _G.CTypeCast:findText(rootNode, "left_time_txt");
	never_pop_txt = _G.CTypeCast:findText(rootNode, "never_pop_txt");

	left_time_txt:setString(_G.TextManager():getText("left_time2"));
	never_pop_txt:setString(_G.TextManager():getText("no_pop"));
	

	for loop = 1 ,3 do
		xshd_item[loop]:setVisible(false);
	end
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)

	if _ue == _G.UE_SHOW then 
		_G.sendC2SCmd("pop:open:2");
		_G.SuperTools():removeAllCountDown(this:getName());
	elseif _ue == _G.UE_HIDE then
		this:hide();
	elseif _ue == _G.UE_RECEIVE_BROADCAST then
		
	elseif _ue == _G.UE_UPDATE then
		_G.SuperTools():removeAllCountDown(this:getName());
		_G.sendC2SCmd("pop:open:2");
	end

end

function onLoadJson(_result, _jsonString)
	
	_G.print("===========_jsonString:".._jsonString);
	local content = _G.cjson.decode(_jsonString);
	xshd_btnOk:setEnabled(true);

	myType = content["type"];
	local desc = content["desc"];														--活动描述
	iscancel = content["iscancel"];														--是否已经勾选
	local aim = content["aim"]; 														--活动完成条件
	canGet = content["canGet"];
	local rechargeCount = content["rechargeCount"];										--已充值数目
	local consumeCount = content["consumeCount"];										--已消费
	local leftTime = content["leftTime"];
	local reward = content["reward"];

	desc_text:setText(""..desc);

	for k,v in _G.pairs(reward) do 
		xshd_item[k]:setVisible(true);
		local id = v["id"];
		local count = v["v"];
		local t = v["t"];
		local start = v["s"];
		if start == nil then
			start = 1;
		end

		local itembase;
		local photoId;
		local kuangIcon;
		local bgIcon;
		local name;

		if 0 == t then 
			itembase = _G.ItemTable():getItemById("8717");	
			id = "0"
		elseif 1 == t then
			itembase = _G.ItemTable():getItemById("8719");
			id = "1"
		elseif 4 == t then
			itembase = _G.ItemTable():getItemById(id);
		elseif t == 5 then
			id = v["v"];
			count = v["n"];
			local heroData = _G.HeroTable():getItemById(id);
			name = heroData.name;
			photoId =  heroData.photoId;
			kuangIcon = _G.getPinjieColor(start);
			bgIcon = _G.getPinjieBackground(start);
		elseif t == 8 then
			itembase = _G.ItemTable():getItemById("8717");	
			id = "3"
		end

			if t ~= 5 then
				name = itembase.name;
				photoId = itembase.photoId;
				local starLv = itembase.startLv;
				kuangIcon = _G.getPinjieColor(starLv);
				bgIcon = _G.getPinjieBackground(starLv);
			end

		item_p[k]:loadTexture(""..photoId);
		item_bg[k]:loadTexture(""..bgIcon);
		item_k[k]:loadTexture(""..kuangIcon);
		item_text[k]:setText(""..name);


		item_num[k]:setText("x".."".._G.num_length_ctrl(count));


		xshd_item[k]:setUserString("id", id);
	end

	if leftTime > 0 then 
		local xshd_cd = _G.CTypeCast:findText(this:getLayout(), "xshd_cd");
		_G.SuperTools():createCountDown(leftTime, xshd_Timer, _G.UE_UPDATE, this:getName(), xshd_cd);
	end

	xshd_btnText:setColor(_G.Color3B.WHITE);
	xshd_btnOk:setColor(_G.Color3B.WHITE);

	--myType 1：充值后领取类  2：直接购买类  3：消耗后领取类

	if myType == 1 then 
		if canGet == 1 then
			xshd_btnText:loadTexture("8411");												 --领取奖励
		else
			xshd_btnText:loadTexture("8043");												 --立即充值
		end
	
		xshd_percent:setText(rechargeCount.."/"..aim);
	elseif myType == 2 then
		xshd_btnText:loadTexture("8410");
		xshd_percent:setText(""..aim);
	elseif myType == 3 then
		if canGet == 1 then
			xshd_btnText:setColor(_G.Color3B.WHITE);
			xshd_btnOk:setColor(_G.Color3B.WHITE);
			xshd_btnText:loadTexture("8411"); 
		else
			xshd_btnText:setColor(_G.MyColor3B.GRAY2);
			xshd_btnOk:setColor(_G.MyColor3B.GRAY2);
			xshd_btnOk:setEnabled(false);
			xshd_btnText:loadTexture("8411");
		end		
		xshd_percent:setText(consumeCount.."/"..aim);
	end

	if iscancel == 1 then
		xshd_chenge:setSelectedState(true);
	else 
		xshd_chenge:setSelectedState(false);
	end
	this:show();
end

function onClick(_sender)
	local name = _sender:getName();
	_G.print("---->name:"..name);
	
	if name == "btn_back"  then
		_G.SuperTools():removeAllCountDown(this:getName());
		this:close();
	elseif name == "xshd_btnOk" then
		xshd_btnOk_onClicked(sender);
	else
		for loop = 1 ,3 do
			if name == xshd_item[loop]:getName() then
				local id = _sender:getUserString("id");
				_G.UIManager():FireEvent1s(_G.UE_SHOW, id, "tanchu_tips");
			end
		end
	end
end

function xshd_btnOk_onClicked(sender)
	_G.print(" myType = "..myType.."   "..canGet);
	if (myType == 1 and canGet == 1) or myType == 2 or (myType == 3 and canGet == 1) then 
		local cmd = "pop:getReward";
		_G.sendC2SCmd(cmd);	
		this:hide();
	else
		this:hide();
		_G.UIManager():FireEvent(_G.UE_SHOW, "chongzhi");
		_G.SuperTools():removeAllCountDown(this:getName());
	end
end

function onTouch(_sender, _touchEventType)
	-- body
	if _touchEventType == 0 then 	 --BEGAN
		_G.sendC2SCmd("pop:cancel")
		_G.print("pop:cancel");
	elseif _touchEventType == 1 then --MOVED
		
	elseif _touchEventType == 2 then --ENDED
		
	elseif _touchEventType == 3 then

	end
end