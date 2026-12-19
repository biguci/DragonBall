local mLibaoType = 0;
local mLibaoStatus = 0;
local mRewardArry = {};
local rootNode
local libao_chongzhi
local libao_lingqu

function init()
	rootNode = this:getLayout();

	mRewardArry[1] = _G.CTypeCast:findLayout(rootNode, "xshd_item1");
	mRewardArry[2] = _G.CTypeCast:findLayout(rootNode, "xshd_item2");
	mRewardArry[3] = _G.CTypeCast:findLayout(rootNode, "xshd_item3");
	mRewardArry[4] = _G.CTypeCast:findLayout(rootNode, "xshd_item4");
	mRewardArry[5] = _G.CTypeCast:findLayout(rootNode, "xshd_item5");
	mRewardArry[6] = _G.CTypeCast:findLayout(rootNode, "xshd_item6");
	mRewardArry[7] = _G.CTypeCast:findLayout(rootNode, "xshd_item7");
	mRewardArry[8] = _G.CTypeCast:findLayout(rootNode, "xshd_item8");
	mRewardArry[9] = _G.CTypeCast:findLayout(rootNode, "xshd_item9");
	mRewardArry[10] = _G.CTypeCast:findLayout(rootNode, "xshd_item10");

	libao_title = _G.CTypeCast:findImageView(rootNode, "libao_title");
	libao_50 = _G.CTypeCast:findImageView(rootNode, "libao_50");
	libao_198 = _G.CTypeCast:findImageView(rootNode, "libao_198");
	libao_tips = _G.CTypeCast:findText(rootNode, "libao_tips");
	libao_chongzhi = _G.CTypeCast:findButton(rootNode, "libao_chongzhi");
	libao_lingqu= _G.CTypeCast:findButton(rootNode, "libao_lingqu");
end

function onLuaEvent(_ue, _arg0, _arg1)
	if(_ue == _G.UE_SHOW) then
		this:show();
	elseif(_ue == _G.UE_UPDATE) then

	elseif(_ue == _G.UE_HIDE) then
		this:hide();
	end
end

function onLoadJson(_result, _jsonString)
	if(_jsonString == "") then 
		return 
	end

	_G.print("tanchuLibao json:" .. _jsonString);

	local content = _G.cjson.decode(_jsonString);  --服务器确定   mian的cmd服务器确定
	mLibaoType = _G.tonumber(content["level"]); --50 198

	if(mLibaoType == nil) then
		this:hide();
	end
	local payMoney = content["payMoney"];
	if(payMoney < mLibaoType) then
		mLibaoStatus = 0;
	else 
		mLibaoStatus = 1;
	end
	local rewardArry = content["awards"];
	local vipDesc = content["vipDesc"];
	local vipRewardArry = content["vipAwards"];
	
	if(mLibaoType == 50) then
		libao_title:loadTexture(8522);
		libao_50:setVisible(true);
		libao_198:setVisible(false);
		libao_tips:setString(vipDesc);
	elseif(mLibaoType == 198) then
		libao_title:loadTexture(8523);
		libao_50:setVisible(false);
		libao_198:setVisible(true);
		libao_tips:setString(vipDesc);
	end

	if(mLibaoStatus == 0) then
		libao_chongzhi:setVisible(true);
		libao_lingqu:setVisible(false);
	else
		libao_chongzhi:setVisible(false);
		libao_lingqu:setVisible(true);
	end

	for i=1,10 do
		mRewardArry[i]:setVisible(false);
	end
	setAwards(rewardArry, 0);
	setAwards(vipRewardArry, 5);
	

	if(this:show() == false) then
		this:show()
	end
end

function setAwards(_rewardArry, _offset)
	for a,b in _G.ipairs(_rewardArry) do  --参考弹出奖励
		if(a > 5) then
			return;
		end
		local index = a + _offset;
   		local t = b["t"]
    	local v = b["v"]
    	local id = b["id"]
    	if id == nil then
    		id = 0
    	end

    	local photoId;
    	local frameIcon;
    	local bgIcon;
    	local itemId;
    	local name = "Rương anh hùng";

    	if t == 4 then --道具
			itemId = b["id"]
			local itemBase = _G.ItemTable():getItemById(itemId);
			photoId = itemBase.photoId;	
			local starLv = itemBase.startLv;
			frameIcon = _G.getPinjieColor(starLv)
			bgIcon = _G.getPinjieBackground(starLv);
		elseif t == 5 then --英雄	
			local start = b["s"];
			itemId = b["v"]
			local heroData = _G.HeroTable():getItemById(itemId);
			v = b["n"];
			if heroData == nil then
				itemId = b['id'];
				heroData = _G.HeroTable():getItemById(itemId);	
				start = b["start"]
				v = b["v"];
			end	
			photoId = heroData.photoId;		
			frameIcon = _G.getPinjieColor(start);
			bgIcon = _G.getPinjieBackground(start);	
		elseif t == 8 then --徽章
			photoId = _G.wupinTypeIcon[8];
			frameIcon =  _G.getPinjieColor(4);
			bgIcon = _G.getPinjieBackground(4);
			itemId = 8721;
		elseif t == 9 then  
			photoId = _G.wupinTypeIcon[4];
			frameIcon = _G.getPinjieColor(4);
			bgIcon = _G.getPinjieBackground(4);
			itemId = 8722;
		else
			photoId = _G.wupinTypeIcon[t];
			frameIcon = _G.getPinjieColor(5);
			bgIcon =  _G.getPinjieBackground(5);
			itemId = _G.itemTypeToId[t];
		end

		local itemBase 
		if(t ~= 5) then
			itemBase = _G.ItemTable():getItemById(itemId);
		else
			itemBase = _G.HeroTable():getItemById(itemId);
		end
		name = itemBase.name;

		local rewardWidget = mRewardArry[index];
		mRewardArry[index]:setUserString("id", itemId);
		local iconWidget =  _G.CTypeCast:findImageView(rewardWidget, "xshd_item_tp" .. index);
		local frameWidget = _G.CTypeCast:findImageView(rewardWidget, "xshd_item_k" .. index);
		local bgWidget = _G.CTypeCast:findImageView(rewardWidget, "xshd_item_bg" .. index);
		local countWidget =  _G.CTypeCast:findTextBMFont(rewardWidget, "xshd_item_v" .. index);
		local nameWidget = _G.CTypeCast:findText(rewardWidget, "xshd_item_n" .. index);

		rewardWidget:setVisible(true);
		iconWidget:loadTexture(photoId);
		frameWidget:loadTexture(frameIcon);
		bgWidget:loadTexture(bgIcon);
		countWidget:setString("x" .. _G.num_length_ctrl(v))
		if(name == "" or name == nil) then name = "Rương anh hùng" end
		nameWidget:setString(name);
	end
end

function onClick(_sender)

	local name = _sender:getName();
	_G.print("name:" .. name); 
	if(name == "libao_close") then
		this:close();
	elseif(name == "libao_chongzhi") then
		_G.UIManager():getUIViewByName("chongzhi"):setUserString("SrcUIName", this:getName());
		_G.UIManager():FireEvent(_G.UE_SHOW, "chongzhi");
	elseif(name == "libao_lingqu") then
		local msg = "pay:drawPayMoneyGift:" .. mLibaoType;
		_G.sendC2SCmd(msg);
	else
		for i=1, 10 do
			if(name == mRewardArry[i]:getName()) then
				local id = mRewardArry[i]:getUserString("id");
				_G.UIManager():FireEvent1s(_G.UE_SHOW, id, "tanchu_tips");
			end
		end
	end

end