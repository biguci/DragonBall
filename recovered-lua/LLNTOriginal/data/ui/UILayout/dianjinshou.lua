--- for zqy --！


local djsLayout = nil
local mDataTab = {}
local mDataForList = {}
local mDataTabIndex = 1
local baojiFlag = -1
local curRmb;
local canUse;

local rootNode
local djs_money_text
local djs_zuanshi_text
local djs_percent
local djslist
local djs_exchangeDiamond
local djs_exchangeMoney
local djs_use1
local djs_use10
local reward_effect
local money_effect1
local money_effect2


function init()
	local rootNode = this:getLayout()

	djs_money_text = _G.CTypeCast:findText(rootNode, "djs_money_text");
	djs_zuanshi_text = _G.CTypeCast:findText(rootNode, "djs_zuanshi_text");
	djs_percent = _G.CTypeCast:findTextBMFont(rootNode, "djs_percent");
	djslist = _G.CTypeCast:findListView(rootNode, "djslist");
	djs_exchangeDiamond = _G.CTypeCast:findText(rootNode, "djs_exchangeDiamond");
	djs_exchangeMoney = _G.CTypeCast:findText(rootNode, "djs_exchangeMoney");
	djs_use1 = _G.CTypeCast:findButton(rootNode, "djs_use1");
	djs_use10 = _G.CTypeCast:findButton(rootNode, "djs_use10");
	reward_effect = _G.CTypeCast:findLayout(rootNode, "reward_effect");
	money_effect1 = _G.CTypeCast:findLayout(rootNode, "money_effect1");
	money_effect2 = _G.CTypeCast:findLayout(rootNode, "money_effect2");
	dianjinshou_tips_txt = _G.CTypeCast:findText(rootNode, "dianjinshou_tips_txt");

	dianjinshou_tips_txt:setString(_G.TextManager():getText("today_canuse"))

	--创建列表
	local layer = _G.UIManager():getUIViewByName("Item_dianjinshou"):getLayout():findChildByName("itemLayout");
	djsLayout = _G.CTypeCast:cast_Layout(layer);

end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)

	if _ue == _G.UE_SHOW then
		this:show();
		_G.CPacketManager:sendC2SCmd("goldFinger:openUi");
		_G.SuperTools():showDamper_Net(true);
	elseif _ue == _G.UE_HIDE then
		this:hide();
	elseif _ue == _G.UE_RECsEIVE_BROADCAST then
		
	end

end

function onLoadJson(_result, _jsonString)
	initdata(_jsonString);
	if (this:isShow() == false) then 
		this:show()
	end
end

function initdata( _jsonString )
	-- body
	djs_bar_update()

	_G.SuperTools():playUiEffectNode(40017,money_effect1, this:getName());
	_G.SuperTools():playUiEffectNode(40017,money_effect2, this:getName());

	local content =_G.cjson.decode(_jsonString);
	_G.print("--- dianjinshou_onLoadJson  ".._jsonString);
	
	local resp = _G.tonumber(content["resp"]);

	if 0 == resp then                                                              -- 打开ui
		djs_dataUpdate(content)
	elseif 1 == resp then                                                          -- 1次的纪录处理
		local powerTmp = content["power"]
		mDataTab = {} -- 清空数据
		mDataTabIndex = 1
		baojiFlag = powerTmp

		_G.table.insert(mDataTab, content)
		_G.table.insert(mDataForList, content)

		djzhishou_records_deal(); 

		_G.CPacketManager:sendC2SCmd("goldFinger:openUi");
		_G.SuperTools():showDamper_Net(true);
	elseif 2 == resp then                                                            -- 10次的纪录处理
		mDataTab = {} -- 清空数据
		mDataTabIndex = 1
		
		local records = content["records"]
		for k,v in _G.pairs(records) do
			_G.table.insert(mDataTab, v)
			_G.table.insert(mDataForList, v)

			-- 查找最大暴击率
			local powerTmp = v["power"]
			if powerTmp > baojiFlag then
				baojiFlag = powerTmp
			end
		end

		djzhishou_records_deal(); -- 记录处理
		_G.CPacketManager:sendC2SCmd("goldFinger:openUi");
		_G.SuperTools():showDamper_Net(true);
	end
end

function onClick(_sender)
	local name = _sender:getName();
		_G.print("===========onClick name:"..name);
		if name == "djs_back_main" then
			
			local srcUIName = this:getUserString("SrcUIName", true);
			_G.print("srcUIName:" .. srcUIName);
			if(srcUIName ~= nil) then
				if(srcUIName == "huodong_qitiankuanghuan") then
					_G.UIManager():FireEvent(_G.UE_UPDATE_DATA, srcUIName);  --update,qitian记录点击的日和组
				elseif(srcUIName == "Item_yunyinghuodong_guaguale") then
					_G.UIManager():FireEvent1f(_G.UE_SHOW, _G.YUNYINGHUODONG_GUAGUALEPOS, "huodong_yunyinghuodong");
				else
					_G.UIManager():FireEvent(_G.UE_SHOW, srcUIName);  --战斗结束将所有ui关闭，所以这里用show，不是update
				end
			end
			-- 	this:hide();
			-- _G.SuperTools():removeUIEffect(this:getName());
			_G.UIManager():FireEvent(_G.UE_UPDATE, "zhujiemian_peiyangshi");
			_G.UIManager():FireEvent(_G.UE_UPDATE, "tanchu_peiyangshi_gaizao");
			this:close();
		elseif name == "djs_use1" then
			reward_delay(1);
		elseif name == "djs_use10" then
			reward_delay(10);
		elseif name == "djs_money_btn" then
			_G.UIManager():FireEvent(_G.UE_SHOW, "dianjinshou");
		elseif name == "djs_zuanshi_btn" then
			_G.UIManager():FireEvent(_G.UE_SHOW, "chongzhi");
			this:hide();
		end
end

function exit()

end

function djs_bar_update()
	local money = _G.UserManager():getMoney();  -- 游戏币
	local zuanshi = _G.UserManager():getRmb(); -- 钻石


	djs_money_text:setText("".._G.num_length_ctrl(money));
	djs_zuanshi_text:setText(""..zuanshi);
end

function djs_dataUpdate(content)

	mDataForList = {}

	canUse = _G.tonumber(content["canUse"])
	local limitCount = _G.tonumber(content["limitCount"])
	local costCount = _G.tonumber(content["costCount"])
	local basicGold = _G.tonumber(content["basicGold"])
	local isFree = _G.tonumber(content["isFree"])

	djs_exchangeDiamond:setText(""..costCount)
	djs_exchangeMoney:setText(""..basicGold)
	curRmb = costCount;

	local usePercent = canUse.."/"..limitCount
	djs_percent:setText(""..usePercent)
end

-- 记录处理
function djzhishou_records_deal()
	-- body
	local strTmp1 = ""
	local strTmp2 = ""
	for k,v in _G.pairs(mDataForList) do
		local power = _G.tonumber(v["power"]);
		local costRmb = v["costRmb"];
		local reward = v["reward"];

	--	strTmp1 = "使用"..costRmb.."钻石获得了"..reward.."金币!";
	--	strTmp2 = "暴击x"..power;
		strTmp1 = _G.TextManager():getText2("Tips_cost", costRmb.."#"..reward);
		strTmp2 = _G.TextManager():getText("Tips_critrate").."x"..power;
		
		_G.print("str:"..strTmp1.." "..strTmp2);
		local newLayout = djsLayout:clone();
		djslist:pushBackCustomItem(newLayout);								--复制列表框

		local item_djs_text = _G.CTypeCast:findText(newLayout, "item_djs_text");
		local item_bj_text = _G.CTypeCast:findTextBMFont(newLayout, "item_bj_text");


		item_djs_text:setString(""..strTmp1);
		if power == 1 then
			item_bj_text:setText("");
		else
			item_bj_text:setText(""..strTmp2);
		end
		djslist:jumpToBottom();
	end
end

function djs_use1_onClicked()
	-- body
	_G.SuperTools():removeUIEffect(this:getName());
	djs_use1:setEnabled(true);
	djs_use10:setEnabled(true);
	_G.CPacketManager:sendC2SCmd("goldFinger:use1");
	_G.SuperTools():showDamper_Net(true);
end

function djs_use10_onClicked()
	-- body
	_G.SuperTools():removeUIEffect(this:getName());
	djs_use1:setEnabled(true);
	djs_use10:setEnabled(true);
	_G.CPacketManager:sendC2SCmd("goldFinger:use10");
	_G.SuperTools():showDamper_Net(true);
end

function reward_delay(flag)
	djs_use1:setEnabled(false);
	djs_use10:setEnabled(false);

	local zuanshi = _G.tonumber(_G.UserManager():getRmb());

	if (zuanshi >= curRmb) and (canUse > 0) then
		_G.SuperTools():playUiEffectNode(40041,reward_effect, this:getName());
		if flag == 1 then
			_G.MyTimer():registerAgent("oneKeyForge1", "djs_use1_onClicked", this:getName(), 0.4, 1, false);
		elseif flag == 10 then
			_G.MyTimer():registerAgent("oneKeyForge2", "djs_use10_onClicked", this:getName(), 0.4, 1, false);
		end
	else
		if flag == 1 then
			djs_use1_onClicked();
		elseif flag == 10 then
			djs_use10_onClicked();
		end
	end
end