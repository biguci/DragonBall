
local diantang_nandu_back = nil;
local hero_list = nil;
local guans = {};
local heroId = {};
local gsPoint = {};
local isFight = {};
local rewards = {};
local isOpen = {};
local HeroId = nil;
local frame_star5 = {};
local frame_star6 = {};
local frame_star7 = {};

function init()
	local rootNode = this:getLayout();
	diantang_nandu_back = _G.CTypeCast:findButton(rootNode, "diantang_nandu_back");
	hero_list = _G.CTypeCast:findListView(rootNode, "hero_list");
	local layer = _G.UIManager():getUIViewByName("Item_yingxiongdiantang_nandu"):getLayout():findChildByName("itemLayout");
	heroItemLayout = _G.CTypeCast:cast_Layout(layer);

	ditantang_nandu_tips = _G.CTypeCast:findText(rootNode, "ditantang_nandu_tips");

	ditantang_nandu_tips:setString(_G.TextManager():getText("ditantang_nandu_tips"))
	--五星头像框
	frame_star5[1] = "5016"
	frame_star5[2] = "5017"
	frame_star5[3] = "5018"
	--六星头像框
	frame_star6[1] = "5018"
	frame_star6[2] = "5019"
	frame_star6[3] = "5029"
	--七星头像框
	frame_star7[1] = "5029"
	frame_star7[2] = "5108"
	frame_star7[3] = "5129"

end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)

	if _ue == _G.UE_SHOW then
		if _arg0 == -1 then
			local msg = "yxdt:openGuanUi:"..HeroId
			_G.sendC2SCmd(msg);
			this:show();
		end
	elseif _ue == _G.UE_HIDE then
		this:hide();
	elseif _ue == _G.UE_RECEIVE_BROADCAST then
		
	end

end

function onLoadJson(_result, _jsonString)
	if _jsonString == nil or _jsonString == "" then
		return;
	end	
	_G.print(_jsonString);
	local content = _G.cjson.decode(_jsonString);
	local mtype = content["type"];
	guans = content["guans"]
	for k,v in _G.pairs(guans) do 
		heroId[k] = v["hId"];
		gsPoint[k] = v["gsPoint"];
		isFight[k] = v["isFight"];
		--reset[k] = v["reset"];
		--resetLimit[k] = v["resetLimit"]
		--rmb = v["rmb"];
		isOpen[k] = v["isOpen"];
		rewards[k] = v["rewards"];
		HeroId = heroId[k]
	end	
	hero_list:removeAllItems();
	tableView = _G.CustomTableView:create(hero_list, #guans, heroItemLayout,1);

	this:show();
end

function onClick(_sender)
	local name = _sender:getName();
	if name == "diantang_nandu_back" then
		
		this:close();
	end	
end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	--_sender 对应list , _touchSender 对应点中的控件 

end

function setTableViewCell(_layout, _index)
	_index = _index+1;
	local role_icon  = _layout:findChildByName("role_icon");
	local role_Kuang = _layout:findChildByName("role_Kuang");
	local role_gsPoint = _layout:findChildByName("role_gsPoint");
	local challenge_btn = _layout:findChildByName("challenge_btn");
	local challenge_img = _layout:findChildByName("challenge_img");
	local reset_img = _layout:findChildByName("reset_img");
	local reward_get = _layout:findChildByName("reward_get");

	role_icon  = _G.CTypeCast:cast_ImageView(role_icon);
	role_Kuang  = _G.CTypeCast:cast_ImageView(role_Kuang);
	role_gsPoint  = _G.CTypeCast:cast_Text(role_gsPoint);
	challenge_btn  = _G.CTypeCast:cast_Button(challenge_btn);
	challenge_img  = _G.CTypeCast:cast_ImageView(challenge_img);
	reset_img  = _G.CTypeCast:cast_ImageView(reset_img);
	reward_get = _G.CTypeCast:cast_ImageView(reward_get);

	local item_bg = {};
	local item_frame = {};
	local item_icon = {};
	local item_nums = {};
	for i=1,2 do
		item_bg[i] = _G.CTypeCast:findImageView(_layout, "item_bg"..i);
		item_frame[i] = _G.CTypeCast:findImageView(_layout,"item_frame"..i);
		item_icon[i] = _G.CTypeCast:findImageView(_layout,"item_icon"..i);
		item_nums[i] = _G.CTypeCast:findTextBMFont(_layout,"item_nums"..i);
	end	
	
	local herodata = _G.HeroTable():getItemById(heroId[_index]);
	local herostar = herodata.defaultStar;
	local heroicon = herodata.headIcon;
	if herostar == 5 then
		role_Kuang:loadTexture(frame_star5[_index])
	elseif herostar == 6 then
		role_Kuang:loadTexture(frame_star6[_index])
	elseif herostar == 7 then
		role_Kuang:loadTexture(frame_star7[_index])
	end	
	role_icon:loadTexture(heroicon);
	role_gsPoint:setString(gsPoint[_index]);
	if isFight[_index] == 0 then
		challenge_img:setVisible(true)
		reset_img:setVisible(false)
		reward_get:setVisible(false)
	elseif isFight[_index] == 1 then
		challenge_img:setVisible(false)
		reset_img:setVisible(true)
		reward_get:setVisible(true)
	end	
	if isOpen[_index] == 0 then
		_G.SuperTools():batchSetColor(_layout, _G.MyColor3B.GRAY);
	elseif isOpen[_index] == 1 then
		_G.SuperTools():batchSetColor(_layout, _G.Color3B.WHITE);
	end	
	local itemId = nil;
	for i=1,2 do 
		local t = rewards[_index][i]["t"]
		if t == 4 then
			itemId = rewards[_index][i]["id"]
		elseif t == 0 then
			itemId = "8717"
		end	
		local itemBase = _G.ItemTable():getItemById(itemId);
		local photoId = itemBase.photoId;
		local startLv = itemBase.startLv;
		local kuangIcon = _G.getPinjieColor(startLv);
		local bgIcon = _G.getPinjieBackground(startLv);
		item_icon[i]:loadTexture(photoId)
		item_frame[i]:loadTexture(kuangIcon)
		item_bg[i]:loadTexture(bgIcon)
		item_nums[i]:setString("x".._G.num_length_ctrl(rewards[_index][i]["v"]))
	end	
end

function CustomTableViewCell_onTouch(_touchWidget, _index)
	_index = _index + 1;
	local name = _touchWidget:getName();
	local difficulty = _index;
	if name == "challenge_btn" then
		if isFight[_index] == 0 then
			local msg = "yxdt:fight:"..heroId[_index]..":"..difficulty;		
			_G.print(msg)
			_G.sendC2SCmd(msg);
			_G.UIManager():addFightHideUI("yingxiong_diantang_nandu");
			_G.UIManager():addFightHideUI("zhujiemian_yingxiong_diantang");
			_G.UIManager():addFightHideUI("fuben_zhujiemian");
			_G.UIManager():addFightHideUI("main");
		elseif isFight[_index] == 1 then
			local msg = "yxdt:resetGuan:"..heroId[_index]..":"..difficulty..":0";	
			_G.print(msg)
			_G.sendC2SCmd(msg);
		end	
		_G.UIManager():addFightHideUI("yingxiong_tujian");
	end	
	
end	