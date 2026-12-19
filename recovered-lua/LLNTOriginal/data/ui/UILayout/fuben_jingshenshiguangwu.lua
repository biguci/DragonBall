--yxxx:英雄修行
--zbxl:装备修炼
--jbky:金币考验
--fwsl:符文试炼

local mItemLevel = {};
local openArry = {};
local selectedIndex = -1;
local mUIArry = {};
local mRewardId = {};
local mIsUpdate = false;

--控件初始化
function init()
	local rootNode = this:getLayout();
	
	for i=1,4 do
		mUIArry[i] = {}
		mUIArry[i].guanqia = _G.CTypeCast:findWidget(rootNode, "jssgw_gq"..i);
		mUIArry[i].level  = _G.CTypeCast:findTextBMFont(rootNode, "jssgw_level"..i);
		mUIArry[i].reward = _G.CTypeCast:findWidget(rootNode, "jssgw_reward"..i);
		mUIArry[i].rewardIcon = _G.CTypeCast:findImageView(rootNode, "jssgw_rewardIcon" .. i);
		mUIArry[i].rewardKuang = _G.CTypeCast:findImageView(rootNode, "jssgw_rewardKuang" .. i);
		mUIArry[i].rewardBg = _G.CTypeCast:findImageView(rootNode, "jssgw_rewardBg" .. i);
		mUIArry[i].count = _G.CTypeCast:findText(rootNode, "jssgw_count_" .. i);
		mUIArry[i].panel = _G.CTypeCast:findWidget(rootNode, "fuben_panel" .. i);
	end


	mRewardId[1] = 8938
	mRewardId[2] = 8939
	mRewardId[3] = 8717
	mRewardId[4] = 8047

	mItemLevel[1] = 21;
	mItemLevel[2] = 21;
	mItemLevel[3] = 21;
	mItemLevel[4] = 21;

	jssgw_tz_count = _G.CTypeCast:findText(rootNode, "jssgw_tz_count");
	count_tips_txt1 = _G.CTypeCast:findText(rootNode, "count_tips_txt1");
	count_tips_txt2 = _G.CTypeCast:findText(rootNode, "count_tips_txt2");
	count_tips_txt3 = _G.CTypeCast:findText(rootNode, "count_tips_txt3");
	count_tips_txt4 = _G.CTypeCast:findText(rootNode, "count_tips_txt4");
	left_bug_count_txt = _G.CTypeCast:findText(rootNode, "left_bug_count_txt");

	count_tips_txt1:setString(_G.TextManager():getText("count"))
	count_tips_txt2:setString(_G.TextManager():getText("count"))
	count_tips_txt3:setString(_G.TextManager():getText("count"))
	count_tips_txt4:setString(_G.TextManager():getText("count"))
	left_bug_count_txt:setString(_G.TextManager():getText("left_bug_count"))
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)
	if(_ue == _G.UE_SHOW) then
		--mIsUpdate = false;
		_G.sendC2SCmd("cwsk:openMainUi"); --发送错位时空的cmd 
	elseif(_ue == _G.UE_HIDE) then
		this:hide();
	elseif(_ue == _G.UE_UPDATE) then
		--local leftCount = _arg0;
		--jssgw_tz_count:setText(leftCount);
		--mIsUpdate = true;
		_G.sendC2SCmd("cwsk:openMainUi"); --发送错位时空的cmd 
	end
end

function onLoadJson(_result, _jsonString)
	_G.print("================jingshenshiguangwu loadJson==========");

	if(_jsonString == nil) then
		_G.print("json is null");
		return;
	end

	if(_G.Common:isEmpty(_jsonString)) then 
		_G.print("json is empty")
		return;
	end

	--_jsonString = "{\"insts\":}"
	_G.print("jsonString:" .. _jsonString);
	local content = _G.cjson.decode(_jsonString);

	local array = content["insts"];
	for i=1,#array do 
		if(i>4) then
			break;
		end
		local data = array[i];
		local userLv = _G.UserManager():getLevel();
		local isOpen = false;
		if(userLv >= mItemLevel[i]) then
			isOpen = true;
		end
		--local isOpen = data["isOpen"];     --本地处理，不使用json
		openArry[i] = isOpen;
		-- if(isOpen == 1) then
		-- 	isOpen = true;
		-- else 
		-- 	isOpen = false;
		-- end

		local id = data["id"];

		local lv =  mItemLevel[i] --data["lv"];  --本地处理，不使用json
		local lvTip = "Lv." .. lv .. " mở";
		_G.print(lvTip);
		mUIArry[i].level:setString(lvTip);

		if(isOpen == false) then
			mUIArry[i].level:setVisible(true);
			mUIArry[i].guanqia:setColor(_G.Color3B.GRAY);  --设置为灰色
			mUIArry[i].panel:setVisible(false);
		else 
			mUIArry[i].level:setVisible(false);
			mUIArry[i].guanqia:setColor(_G.Color3B.WHITE);  --设置为白色
			mUIArry[i].panel:setVisible(true);
		end

		local maxCount = data["maxCount"];
		local leftCount = data["leftCount"];
		mUIArry[i].count:setString(leftCount .. "/" .. maxCount);

	end

	-- --剩余购买次数
	local leftCount = content["leftBuyCount"];
	jssgw_tz_count:setText(leftCount);

	--奖励图标和图框
	 for i=1, 4 do
    	local itemBase = _G.ItemTable():getItemById(mRewardId[i]);
    	local starLv = itemBase.startLv;
    	local photoId = itemBase.photoId
    	local kuangIcon = _G.getPinjieColor(starLv);
    	local bgIcon = _G.getPinjieBackground(starLv);
		
		_G.print("rewardIconId:" .. photoId .. " rewardKuangId:" .. kuangIcon);
    	mUIArry[i].rewardIcon:loadTexture(photoId);
		mUIArry[i].rewardKuang:loadTexture(kuangIcon);
		mUIArry[i].rewardBg:loadTexture(bgIcon);

    end

    if(this:isShow()) then return end
    this:show();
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
	_G.battle_setFightType(3); --设置战斗类型 错位时空
end

function onClick(_sender)	
	local name = _sender:getName();

	--返回主界面
	if(name == "jssgw_back_main") then
		mIsUpdate = false;
		selectedIndex = -1;
		local srcUIName = this:getUserString("SrcUIName", true);
		_G.print("srcUIName:" .. srcUIName);
		if(srcUIName ~= nil) then
			if(srcUIName == "huodong_qitiankuanghuan") then
				_G.UIManager():FireEvent(_G.UE_SHOW, "main");
				_G.UIManager():FireEvent(_G.UE_UPDATE_DATA, srcUIName);  --update,qitian记录点击的日和组
			elseif(srcUIName == "Item_yunyinghuodong_guaguale") then
				_G.UIManager():FireEvent(_G.UE_SHOW, "main");
				_G.UIManager():FireEvent1f(_G.UE_SHOW, _G.YUNYINGHUODONG_GUAGUALEPOS, "huodong_yunyinghuodong");
			else
				_G.UIManager():FireEvent(_G.UE_SHOW, srcUIName);
			end
		end
		this:close();
		return;
	end

	--点击图标
	for i=1, #mUIArry do
		if(name == "jssgw_gq" .. i) then
			_G.print("guanqia " .. i);
			if(openArry[i] == true) then
				selectedIndex = i;
				local id = i;
				_G.UIManager():FireEvent1f(_G.UE_SHOW, id, "tanchu_jingshenshiguangwu_nanduxuanze");
				return;
			end
		end
	end

	--显示奖励提示
	for i=1, #mUIArry do
		if(name == "jssgw_reward" .. i) then
			_G.print("show reward tip");

 			local id = mRewardId[i];
			_G.UIManager():FireEvent1s(_G.UE_SHOW, id, "tanchu_tips");

			return;
		end
	end

	if(name == "jssgw_tips_btn") then
		_G.UIManager():FireEvent1s(_G.UE_SHOW, "jingshenshiguangwu", "tanchu_zuiqiangwangzhe_guizeshuoming");
	end
end

function exit()

end
