--- for zqy --！


local BoxItemLayout = nil
local RewardItemLayout = nil
local ExchangeItemLayout = nil
local fanPailayer = nil
local lianzuanLayer = nil
local tuoziLayer = nil

local dayTab 
local mCurrAct = -1;
local CMD = ""
local enter = 0;
local isRedPoint = false;
local curAct_Btn;
local curAct_Btn_id;
local Btn_id = {};

local houdonng_item = {}
local item_bg = {}
local item_p = {}
local item_k = {}
local item_num = {}
local item_text = {}

local Activity_Btn = {}
local flag = 0;
local hd_list = {};

local huodong_Timer = "huodong_Timer";

local rootNode = nil;
local login_bg
local login_icon
local login_tips
local login_dengji
local houdong_currLv
local login_List
local login_List1
local login_time1
local login_time2
local login_time3
local Boxitem_List
local huodong_title
local fanPailayer = nil;
local lianzuanLayer = nil;
local tuoziLayer = nil;

local leftLayoutTab = {}
local scaleLayoutTab = {}
local hasHandleIphoneX = false

local chuochuoleLayout --精灵戳戳乐
local mCurClick = -1

function init()
	rootNode = this:getLayout();
	login_bg = _G.CTypeCast:findLayout(rootNode, "login_bg");
	login_icon = _G.CTypeCast:findImageView(rootNode, "login_icon");
	login_tips = _G.CTypeCast:findImageView(rootNode, "login_tips");
	login_dengji = _G.CTypeCast:findText(rootNode, "login_dengji");
	houdong_currLv = _G.CTypeCast:findText(rootNode, "houdong_currLv");
	login_List = _G.CTypeCast:findListView(rootNode, "login_List");
	login_List1 = _G.CTypeCast:findListView(rootNode, "login_List1");
	login_time1 = _G.CTypeCast:findText(rootNode, "login_time1");
	login_time2 = _G.CTypeCast:findText(rootNode, "login_time2");
	login_time3 = _G.CTypeCast:findText(rootNode, "login_time3");
	Boxitem_List = _G.CTypeCast:findListView(rootNode, "Boxitem_List");
	huodong_title = _G.CTypeCast:findText(rootNode, "huodong_title");
	
	--创建左边列表
	local layer = _G.UIManager():getUIViewByName("Item_yunyinghuodong_caidan"):getLayout():findChildByName("itemLayout");
	BoxItemLayout = _G.CTypeCast:cast_Layout(layer);

	--创建右边领取列表
	local layer = _G.UIManager():getUIViewByName("Item_yunyinghuodong_dengjilibao1"):getLayout():findChildByName("itemLayout");
	RewardItemLayout = _G.CTypeCast:cast_Layout(layer);

	--创建右边领取列表
	local layer = _G.UIManager():getUIViewByName("Item_yunyinghuodong_dengjilibao3"):getLayout():findChildByName("itemLayout");
	ExchangeItemLayout = _G.CTypeCast:cast_Layout(layer);

	-- 新加的独立ui活动在此下加入

	--*****************************这三个item单独处理，不是clone出来的 ！！！！begin*********************************
	--幸运翻牌
	fanPailayer = _G.UIManager():getUIViewByName("Item_yunyinghuodong_xingyunfanpai"):getBasicLayout();
	fanPailayer:removeFromParentAndCleanup(false);
	login_bg:addChild(fanPailayer);
	local pos = login_bg:getPosition();
	fanPailayer:setPosition(pos);

	--炼钻
	lianzuanLayer = _G.UIManager():getUIViewByName("Item_yunyinghuodong_jubaopen"):getBasicLayout();
	lianzuanLayer:removeFromParentAndCleanup(false);
	login_bg:addChild(lianzuanLayer);
	local pos = login_bg:getPosition();
	lianzuanLayer:setPosition(pos);

	--投资
	tuoziLayer = _G.UIManager():getUIViewByName("Item_yunyinghuodong_touzijihua"):getBasicLayout();
	tuoziLayer:removeFromParentAndCleanup(false);
	login_bg:addChild(tuoziLayer);
	local pos = login_bg:getPosition();
	tuoziLayer:setPosition(pos);
	
	--精灵戳戳乐
	chuochuoleLayout = _G.UIManager():getUIViewByName("Item_yunyinghuodong_guaguale"):getBasicLayout();
	chuochuoleLayout:removeFromParentAndCleanup(false);
	login_bg:addChild(chuochuoleLayout);
	local pos = login_bg:getPosition();
	chuochuoleLayout:setPosition(pos);
	
	--*****************************这三个item单独处理，不是clone出来的 ！！！！end*********************************

	fanPailayer:setVisible(false); lianzuanLayer:setVisible(false); tuoziLayer:setVisible(false); chuochuoleLayout:setVisible(false);
	houdonng_item[1] = "houdonng_item1"; 
	houdonng_item[2] = "houdonng_item2"; 
	houdonng_item[3] = "houdonng_item3"; 
	houdonng_item[4] = "houdonng_item4"; 

	item_bg[1] = "item_bg1"; 
	item_bg[2] = "item_bg2"; 
	item_bg[3] = "item_bg3"; 
	item_bg[4] = "item_bg4"; 

	item_p[1] = "item_p1"; 
	item_p[2] = "item_p2"; 
	item_p[3] = "item_p3"; 
	item_p[4] = "item_p4"; 

	item_k[1] = "item_k1"; 
	item_k[2] = "item_k2"; 
	item_k[3] = "item_k3"; 
	item_k[4] = "item_k4"; 

	item_num[1] = "item_num1"; 
	item_num[2] = "item_num2"; 
	item_num[3] = "item_num3"; 
	item_num[4] = "item_num4"; 

	item_text[1] = "item_text1"; 
	item_text[2] = "item_text2"; 
	item_text[3] = "item_text3"; 
	item_text[4] = "item_text4"; 

	hd_list[1] = login_List;														--为了切换达到置左的效果采用双list 不懂问杰哥
	hd_list[2] = login_List1;

	login_time3:setString(_G.TextManager():getText("activity_lefttime"))
	login_time1:setString(_G.TextManager():getText("activity_lefttime2"))
	
	leftLayoutTab[1] = Boxitem_List
	scaleLayoutTab[1] = Boxitem_List

end

function exit()
	hasHandleIphoneX = false
end

--action回调接口
function ActionTimeLine_onFinished(_animationName, _key)
	_G.IphoneXHandleScaleX(scaleLayoutTab)
	_G.IphoneXHandleLeft(leftLayoutTab)
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)
	if _ue == _G.UE_SHOW then
		if _arg0 ~= nil then
			_G.print("------huodong--_arg0---", _arg0)
			mCurClick = _arg0
		end
		_G.YUNYINGHUODONG_GUAGUALEFIRST = true
		_G.sendC2SCmd("activity:navigationUi");
		_G.SuperTools():showDamper_Net(true);
		mCurrAct = -1;
	elseif _ue == _G.UE_HIDE then
		this:hide();
		_G.SuperTools():removeCountDown(huodong_Timer, this:getName());
	elseif _ue == _G.UE_RECEIVE_BROADCAST then
		
	end

end

function onLoadJson(_result, _jsonString)
	if(_jsonString == nil) then
		_G.print("json is null");
		return;
	end

	if(_G.Common:isEmpty(_jsonString)) then 
		_G.print("json is empty")
		return;
	end

	initData(_jsonString);												
	if (this:isShow() == false) then 
		this:show()
	end
end

function initData(_jsonString)

	local content =_G.cjson.decode(_jsonString);
	_G.print("--- houdong_onLoadJson - ".._jsonString);
	local resp = _G.tonumber(content["resp"]);
	buttom_bar_isVisible(1);
	_G.SuperTools():removeCountDown(huodong_Timer, this:getName());

 	if resp == 0 then																						-- 0:左边菜单数据
		huodongleft_data_init(_jsonString);
	elseif resp == 1 then																					-- 1:领取奖励
		huodongright_data_deal_reward(_jsonString);
	elseif resp == 2 then 																					-- 2:兑换奖励
		huodongright_data_deal_exchange(_jsonString);
	end
end

function huodongleft_data_init(_jsonString)
	Activity_Btn = {};
	isRedPoint = false;

	local content =_G.cjson.decode(_jsonString);
	dayTab = content["navigationActivity"]	
	Boxitem_List:removeAllItems();
	Boxitem_List:jumpToTop();
	Boxitem_List:setScrollBarOpacity(0);
	login_bg:setVisible(false);

	for k,v in _G.pairs(dayTab) do
    	local actId = v["activityTypeId"];
    	local icon = v["picId"];
    	local title = v["title"];
		local status = v["status"];
		local descType = v["descType"];
		local hot = v["hot"];
		
		_G.print("huodongleft_data_init title:"..title);
		local newLayout = BoxItemLayout:clone();
		Boxitem_List:pushBackCustomItem(newLayout);								

		local huodong_name = _G.CTypeCast:findText(newLayout, "huodong_name");
		Activity_Btn[k] = _G.CTypeCast:findButton(newLayout, "Activity_Btn");
		Activity_Btn[k]:setEnabled(true);

		--红点处理 
		local houdong_red = _G.CTypeCast:findImageView(newLayout, "houdong_red");				
		if (status == 0) or (descType == 4) then 												--幸运翻牌特殊处理
			houdong_red:setVisible(false);
		else
			houdong_red:setVisible(true);
			isRedPoint = true;
		end

		--推荐处理
		local houdong_tuijian = _G.CTypeCast:findImageView(newLayout, "houdong_tuijian");
		if hot == 0 then 												
			houdong_tuijian:setVisible(false);
		else
			houdong_tuijian:setVisible(true);
		end

		huodong_name:setText(""..title);
		newLayout:setUserString("string",descType.."-"..actId.."-"..title);
		
		if mCurrAct == -1 then	
			if mCurClick ~= -1 then
				if k == mCurClick then  --定位在指定位置 	
					huodong_title:setText(""..title);
					Activity_Btn[k]:setEnabled(false);
					curAct_Btn_id = actId;
					mCurrAct = actId
					_G.print("--first activity id: "..mCurrAct);
					local cmd = "";

						Boxitem_List:setLastSelectedIndex(mCurClick - 1)
						if(descType ~= 5) then
						_G.SuperTools():removeAllCountDown("Item_yunyinghuodong_touzijihua");
					end

					if descType == 1 or descType == 0 then 					--领取类活动
						cmd = "activity:detailUi:"..mCurrAct;
					elseif descType == 2 then                               --奖励类活动
						cmd = "change:open:"..mCurrAct;
					elseif descType == 3 then 								--是幸运转盘 （此活动已移除）
						login_List:removeAllItems();
						login_List1:removeAllItems();
						login_bg:setVisible(false);
						cmd = "turnTable:open";
					elseif descType == 4 then 								--是翻牌
						login_List:removeAllItems();
						login_List1:removeAllItems();
						login_bg:setVisible(false);
						cmd = "turnCard:open";
					elseif descType == 5 then 								--投资
						login_List:removeAllItems();
						login_List1:removeAllItems();
						login_bg:setVisible(false);
						cmd = "invest:open";
					elseif descType == 6 then 								--炼钻
						login_List:removeAllItems();
						login_List1:removeAllItems();
						login_bg:setVisible(false);
						cmd = "treasure:open";	
					elseif descType == 7 then 								--精灵戳戳乐
						login_List:removeAllItems();
						login_List1:removeAllItems();
						login_bg:setVisible(false);
						cmd = "ccl:openActivity:"..actId;	
					end

					if cmd ~= "" then
						_G.print("----CMD:"..cmd);
						_G.sendC2SCmd(""..cmd);
						_G.SuperTools():showDamper_Net(true);
						CMD = cmd;
							end	
						end
				else	
					if k == 1 then  -- 打开界面 定位在第一个	
						huodong_title:setText(""..title);
						Activity_Btn[k]:setEnabled(false);
						curAct_Btn_id = actId;
						mCurrAct = actId
						_G.print("--first activity id: "..mCurrAct);
						local cmd = "";

						if(descType ~= 5) then
							_G.SuperTools():removeAllCountDown("Item_yunyinghuodong_touzijihua");
						end

						if descType == 1 or descType == 0 then 					--领取类活动
							cmd = "activity:detailUi:"..mCurrAct;
						elseif descType == 2 then                               --奖励类活动
							cmd = "change:open:"..mCurrAct;
						elseif descType == 3 then 								--是幸运转盘 （此活动已移除）
							login_List:removeAllItems();
							login_List1:removeAllItems();
							login_bg:setVisible(false);
							cmd = "turnTable:open";
						elseif descType == 4 then 								--是翻牌
							login_List:removeAllItems();
							login_List1:removeAllItems();
							login_bg:setVisible(false);
							cmd = "turnCard:open";
						elseif descType == 5 then 								--投资
							login_List:removeAllItems();
							login_List1:removeAllItems();
							login_bg:setVisible(false);
							cmd = "invest:open";
						elseif descType == 6 then 								--炼钻
							login_List:removeAllItems();
							login_List1:removeAllItems();
							login_bg:setVisible(false);
							cmd = "treasure:open";	
						elseif descType == 7 then 								--精灵戳戳乐
							login_List:removeAllItems();
							login_List1:removeAllItems();
							login_bg:setVisible(false);
							cmd = "ccl:openActivity:"..actId;	
						end

						if cmd ~= "" then
							_G.print("----CMD:"..cmd);
							_G.sendC2SCmd(""..cmd);
							_G.SuperTools():showDamper_Net(true);
							CMD = cmd;
						end		
					end	
				end
		elseif _G.tonumber(curAct_Btn_id) == _G.tonumber(actId) then
			Activity_Btn[k]:setEnabled(false);
		end
	end
end

function huodongright_data_deal_reward(_jsonString)
	flag = _G.SuperTools():rem(flag, 2);
	hd_list[flag + 1]:scrollToLeft(0, false);--jumpToLeft();
	login_List:removeAllItems();
	login_List1:removeAllItems();
	hd_list[flag + 1]:setScrollBarOpacity(0);
	hd_list[flag + 1]:setEnabled(true);

	login_bg:setVisible(false);
	local content =_G.cjson.decode(_jsonString);
	local title = content["title"]
	local activity_time = content["activity_time"]
	local contentStr = content["content"]
	local descType = _G.tonumber(content["descType"])
	local showPicId = content["showPicId"];	
	local countDown = content["countDown"];	
	local onceDesc = content["onceDesc"];	
	activity_time_show(countDown,onceDesc,descType);

	if 0 == descType then
		login_bg:setVisible(true);
		login_icon:loadTexture("6059");	
		local detailActivityTab = content["detailActivity"]	
		for k,v in _G.pairs(detailActivityTab) do
			local newLayout = RewardItemLayout:clone();
			hd_list[flag + 1]:pushBackCustomItem(newLayout);
				
			for loop = 1 , 4 do
				local houdonng_item1 = _G.CTypeCast:findLayout(newLayout, houdonng_item[loop]); 
				houdonng_item1:setVisible(false)
			end

			local id = v["id"]
			local descr = v["dasc"]
			local status = _G.tonumber(v["status"])
			local percent = v["info"]
			local rewardsName = v["rewardsName"]			
			local rewardsNameArr = _G.split(rewardsName, ",");		

			local title_text = _G.split(descr, "-");	
			local title_num = 0;		
			for i,v in _G.ipairs(title_text) do
				title_text[i] = v; 
				title_num = title_num + 1
			end 
			local title_text1 = _G.CTypeCast:findText(newLayout, "title_text1"); 
			local title_text2 = _G.CTypeCast:findText(newLayout, "title_text2"); 
			title_text1:setText(""..title_text[1]);
			
			if title_num == 1 then 																	--容错处理 避免运营填表时漏填 -
				title_text2:setText("");
			else
				title_text2:setText(""..title_text[2]);
			end

			for i,v in _G.ipairs(rewardsNameArr) do
				rewardsNameArr[i] = v; 
			end

			local rewardsTab = v["rewards"]
			for a,b in _G.pairs(rewardsTab) do
				local Type = b["t"];
				local ItemId = b["id"];
				local start = b["s"];
				local num = b["v"];

				local itemBase;
				local photoId;
				local kuangIcon;
				local bgIcon;
				local name;
				if 0 == Type then  															--金币
					itemBase = _G.ItemTable():getItemById("8717");	
					ItemId = "8717"
				elseif 1 == Type then 														--钻石
					itemBase = _G.ItemTable():getItemById("8719");
					ItemId = "8719"
				elseif 4 == Type then 														--道具
					itemBase = _G.ItemTable():getItemById(ItemId);
				elseif 5 == Type then 														--英雄
					ItemId = num;
					local heroData = _G.HeroTable():getItemById(ItemId);
					name = heroData.name;
					photoId =  heroData.photoId;
					kuangIcon = _G.getPinjieColor(start);
					bgIcon = _G.getPinjieBackground(start);
					num = b["n"];
				elseif 8 == Type then 														--徽章
					itemBase = _G.ItemTable():getItemById("8721");
					ItemId = "8721";
				end

				local item_text = _G.CTypeCast:findText(newLayout, item_text[a]);
				if Type == 4 and itemBase ~= nil and itemBase.name ~= nil then item_text:setText(""..itemBase.name); else item_text:setText(""..rewardsNameArr[a]); end

				if Type ~= 5 then 															--除了英雄类的其他统一处理
					photoId = itemBase.photoId;
					starLv = itemBase.startLv;
					kuangIcon = _G.getPinjieColor(starLv);
					bgIcon = _G.getPinjieBackground(starLv);
				end

				local item_p = _G.CTypeCast:findImageView(newLayout, item_p[a]);
				item_p:loadTexture(""..photoId);
				local item_bg = _G.CTypeCast:findImageView(newLayout, item_bg[a]);
				item_bg:loadTexture(""..bgIcon);
				local item_k = _G.CTypeCast:findImageView(newLayout, item_k[a]);
				item_k:loadTexture(""..kuangIcon);
				local item_num = _G.CTypeCast:findText(newLayout, item_num[a]);
				
				if(Type ~= 1) then
					item_num:setText("x".._G.num_length_ctrl(num));
				else
					item_num:setText("x"..num);
				end
				local houdonng_item2 = _G.CTypeCast:findLayout(newLayout, houdonng_item[a]); 
				houdonng_item2:setVisible(true);
				if start ~=nil then
					houdonng_item2:setUserString("string", "item-"..ItemId.."-"..start);     --有星级 是英雄详情
				else
					houdonng_item2:setUserString("string", "item-"..ItemId); 				 --无星级 是道具详情
				end
			end
			

			-- 4种  0未完成  1可领取  2跳转充值  3已完成
			local rewarded_bg = _G.CTypeCast:findImageView(newLayout, "rewarded_bg"); 
			local reward_Btn_bg = _G.CTypeCast:findImageView(newLayout, "reward_Btn_bg"); 
			local reward_Btn = _G.CTypeCast:findButton(newLayout, "reward_Btn"); 
			
			reward_Btn:setUserString("string", "reward-"..id);
			
			if 0 == status then 
				rewarded_bg:setVisible(false);
				reward_Btn:setVisible(true);
				reward_Btn:setColor(_G.Color3B.GRAY);
				reward_Btn_bg:setColor(_G.Color3B.GRAY);
				reward_Btn:setEnabled(false);
			elseif 1 == status then 
				rewarded_bg:setVisible(false);
				reward_Btn:setVisible(true);
				reward_Btn:setColor(_G.Color3B.WHITE);
				reward_Btn_bg:setColor(_G.Color3B.WHITE);
				reward_Btn:setEnabled(true);
			elseif 2 == status then 
				rewarded_bg:setVisible(false);
				reward_Btn:setVisible(true);
				reward_Btn:setColor(_G.Color3B.GRAY);
				reward_Btn_bg:setColor(_G.Color3B.GRAY);
				reward_Btn:setEnabled(false);
			elseif 3 == status then 
				rewarded_bg:setVisible(true);
				reward_Btn:setVisible(false);
			end
		end

			flag = flag + 1;
			flag = _G.SuperTools():rem(flag, 2);
			hd_list[flag + 1]:setEnabled(false);
			hd_list[flag + 1]:setScrollBarOpacity(0);
			_G.print("---------: "..(flag+1));
	elseif 1 == descType then 															--海报类活动
		local icon = content["showPicId"];
		buttom_bar_isVisible(0);
		login_List:setScrollBarOpacity(0);
		login_List1:setScrollBarOpacity(0);
		login_bg:setVisible(true);
		login_icon:loadTexture(""..icon);
	end 
end

function huodongright_data_deal_exchange(_jsonString)
	flag = _G.SuperTools():rem(flag, 2);
	hd_list[flag + 1]:scrollToLeft(0, false);---jumpToLeft();
	login_List:removeAllItems();
	login_List1:removeAllItems();
	hd_list[flag + 1]:setScrollBarOpacity(0);
	hd_list[flag + 1]:setEnabled(true);
	_G.print("---------: "..(flag+1));

	login_bg:setVisible(false);
	local content =_G.cjson.decode(_jsonString);
	local activity_time = content["activity_time"]
	local contentStr = content["content"]
	local detailActivityTab = content["detailActivity"]
	local countDown = content["countDown"];	
	local onceDesc = content["onceDesc"];
	activity_time_show(countDown,onceDesc,0);

	login_bg:setVisible(true);	
	login_icon:loadTexture("6059");	
	for k,v in _G.pairs(detailActivityTab) do
		local newLayout = ExchangeItemLayout:clone();
		hd_list[flag + 1]:pushBackCustomItem(newLayout);

		local id = v["id"];
		local times = v["times"]	
		local maxTimes = v["maxTimes"]	
		local srcItems = v["srcItems"]	
		local targetItems = v["targetItems"]

		local percent_text = ""..(maxTimes-times).."/"..maxTimes;
		local reward_num = _G.CTypeCast:findText(newLayout, "reward_num");
		reward_num:setText(""..percent_text);

		local reward_Btn = _G.CTypeCast:findButton(newLayout, "reward_Btn"); 
		reward_Btn:setUserString("string", "exchange-"..id);

		local exchange_count = _G.CTypeCast:findText(newLayout, "exchange_count");
		exchange_count:setString(_G.TextManager():getText("exchangeNum"))

		if (maxTimes - times) == 0 then
			reward_Btn:setColor(_G.Color3B.GRAY);
			reward_Btn:setEnabled(false);
		else
			reward_Btn:setColor(_G.Color3B.WHITE);
			reward_Btn:setEnabled(true);
		end

		for i,j in _G.pairs(srcItems) do
			local t = j["t"];
			local ItemId = j["id"];
			local count = j["v"];
			local start = j["s"];
			
			local itembase;
			local photoId;
			local kuangIcon;
			local bgIcon;
			local name;
			
			if t == 0 then 
				itembase = _G.ItemTable():getItemById("8717");	
				ItemId = "8717"
				nums = nil;
			elseif t == 1 then
				itembase = _G.ItemTable():getItemById("8719");
				ItemId = "8719"
				nums = nil;
			elseif t == 4 then
				itembase = _G.ItemTable():getItemById(ItemId);
				nums = j["c"];
			elseif t == 5 then
				ItemId = count;
				local heroData = _G.HeroTable():getItemById(ItemId);
				name = heroData.name;
				photoId =  heroData.photoId;
				kuangIcon = _G.getPinjieColor(start);
				bgIcon = _G.getPinjieBackground(start);
				count = j["n"];
				nums = j["c"];
			elseif t == 8 then
				itemBase = _G.ItemTable():getItemById("8721");
				ItemId = "8721";
			end

			if t ~= 5 then
				name = itembase.name;
				photoId = itembase.photoId;
				local starLv = itembase.startLv;
				kuangIcon = _G.getPinjieColor(starLv);
				bgIcon = _G.getPinjieBackground(starLv);
			end
			local item_text1 = _G.CTypeCast:findText(newLayout, "item_text1");
			item_text1:setText(""..name);
			local item_p = _G.CTypeCast:findImageView(newLayout, item_p[1]);
			item_p:loadTexture(""..photoId);
			local item_bg = _G.CTypeCast:findImageView(newLayout, item_bg[1]);
			item_bg:loadTexture(""..bgIcon);
			local item_k = _G.CTypeCast:findImageView(newLayout, item_k[1]);
			item_k:loadTexture(""..kuangIcon);
			local item_num = _G.CTypeCast:findText(newLayout, item_num[1]);
				
			if nums == nil then
				item_num:setText(""..count);
			else
				item_num:setText(""..nums.."/"..count);
			end

			local houdonng_item2 = _G.CTypeCast:findLayout(newLayout, houdonng_item[1]); 
			houdonng_item2:setVisible(true);
			houdonng_item2:setUserString("string", "item-"..ItemId);
		end

		for m,n in _G.pairs(targetItems) do
			local t = n["t"];
			local ItemId = n["id"];
			local count = n["v"];
			local start = n["s"];
			
			local itembase;
			local photoId;
			local kuangIcon;
			local bgIcon;
			local name;
			
			if t == 0 then 
				itembase = _G.ItemTable():getItemById("8717");	
				ItemId = "8717"
			elseif t == 1 then
				itembase = _G.ItemTable():getItemById("8719");
				ItemId = "8719"
			elseif t == 4 then
				itembase = _G.ItemTable():getItemById(ItemId);
			elseif t == 5 then
				ItemId = count;
				local heroData = _G.HeroTable():getItemById(ItemId);
				name = heroData.name;
				photoId =  heroData.photoId;
				kuangIcon = _G.getPinjieColor(start);
				bgIcon = _G.getPinjieBackground(start);
			elseif t == 8 then
				itemBase = _G.ItemTable():getItemById("8721");
				ItemId = "8721";
			end

			if t ~= 5 then
				name = itembase.name;
				photoId = itembase.photoId;
				local starLv = itembase.startLv;
				kuangIcon = _G.getPinjieColor(starLv);
				bgIcon = _G.getPinjieBackground(starLv);
			end

		
			local item_text2 = _G.CTypeCast:findText(newLayout, "item_text2");
			item_text2:setText(""..name);
			local item_p = _G.CTypeCast:findImageView(newLayout, item_p[2]);
			item_p:loadTexture(""..photoId);
			local item_bg = _G.CTypeCast:findImageView(newLayout, item_bg[2]);
			item_bg:loadTexture(""..bgIcon);
			local item_k = _G.CTypeCast:findImageView(newLayout, item_k[2]);
			item_k:loadTexture(""..kuangIcon);
			local item_num = _G.CTypeCast:findText(newLayout, item_num[2]);

			item_num:setText("x"..count)

			local houdonng_item2 = _G.CTypeCast:findLayout(newLayout, houdonng_item[2]); 
			houdonng_item2:setVisible(true);
			houdonng_item2:setUserString("string", "item-"..ItemId);

		end
	end
	flag = flag + 1;
	flag = _G.SuperTools():rem(flag, 2);
	_G.print("---------: "..(flag+1));
	hd_list[flag + 1]:setEnabled(false);
	hd_list[flag + 1]:setScrollBarOpacity(0);
end

function onClick(_sender)
	local name = _sender:getName();
		_G.print("===========onClick name:"..name);
		if name == "hd_back_main" then
			local srcUIName = this:getUserString("SrcUIName");
			_G.print("srcUIName:" .. srcUIName);
			if(srcUIName ~= nil) then
				if(srcUIName == "huodong_qitiankuanghuan") then
					_G.UIManager():FireEvent(_G.UE_UPDATE_DATA, srcUIName);  --update,qitian记录点击的日和组
				else
					_G.UIManager():FireEvent(_G.UE_SHOW, srcUIName);  --战斗结束将所有ui关闭，所以这里用show，不是update
				end
			end
			
			-- 每次切换活动都要清除独立的ui活动，避免重叠
			_G.UIManager():FireEvent1f(_G.UE_HIDE, 1, "Item_yunyinghuodong_xingyunfanpai");
			_G.UIManager():FireEvent1f(_G.UE_HIDE, 1, "Item_yunyinghuodong_jubaopen");
			_G.UIManager():FireEvent1f(_G.UE_HIDE, 1, "Item_yunyinghuodong_touzijihua");	
			_G.UIManager():FireEvent1f(_G.UE_HIDE, 1, "Item_yunyinghuodong_guaguale");	
			login_List:removeAllItems();
			login_List1:removeAllItems();
			Boxitem_List:removeAllItems();
			mCurClick = -1

			zhuejiemian_redpoint_deal();
			_G.SuperTools():removeCountDown(huodong_Timer, this:getName());
			this:close();
		end
end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	--_sender 对应list , _touchSender 对应点中的控件 
	local name = _sender:getName();
	_G.print("========================name:"..name);
	if (name == "login_List") or (name == "login_List1")  then 								--右边所有按钮
		reward_onClick( _sender, _lastIndex, _curIndex, _touchSender);	
	elseif (name == "Boxitem_List") then 													--左边切换页面
		list_onClick( _sender, _lastIndex, _curIndex, _touchSender);
	end
end

function reward_onClick(_sender, _lastIndex, _curIndex, _touchSender)
	local str = _touchSender:getUserString("string");
	_G.print("========================string:"..str);

	local rewardsNameArr = _G.split(str, "-");			
		for i,v in _G.ipairs(rewardsNameArr) do
			rewardsNameArr[i] = v; 
			_G.print(""..rewardsNameArr[i]);
		end

		-- reward：领取按钮    item：道具详情说明    exchange：兑换按键

		if rewardsNameArr[1] == "reward" then
			local msg = "activity:takeReward:"..rewardsNameArr[2]
	 		_G.sendC2SCmd(msg)
	 		_G.SuperTools():showDamper_Net(true);
	 	elseif rewardsNameArr[1] == "item" then
			if rewardsNameArr[3] == nil then
				_G.UIManager():FireEvent1s(_G.UE_SHOW, rewardsNameArr[2], "tanchu_tips");
			else
				_G.UIManager():FireEvent2s(_G.UE_SHOW, rewardsNameArr[2],rewardsNameArr[3], "tanchu_tips");
			end
	 elseif rewardsNameArr[1] == "exchange" then
	 		local msg = "change:reward:"..rewardsNameArr[2]
 			_G.sendC2SCmd(msg)
	 		_G.SuperTools():showDamper_Net(true);
		end 
end

function list_onClick( _sender, _lastIndex, _curIndex, _touchSender)
	updata_Activity_Btn();
	local _curId = Boxitem_List:getItem(_curIndex);
	local str = _curId:getUserString("string");
	_G.print("========================str:"..str);

	curAct_Btn = _G.CTypeCast:findWidget(_curId, "Activity_Btn");
	curAct_Btn:setEnabled(false);
	local rewardsNameArr = _G.split(str, "-");			
		for i,v in _G.ipairs(rewardsNameArr) do
			rewardsNameArr[i] = v; 
			_G.print(""..rewardsNameArr[i]);
		end
		
		local cmd = "";
		local descType = _G.tonumber(rewardsNameArr[1]);
		local actId = rewardsNameArr[2] ;
		curAct_Btn_id = actId;
		_G.print("--------------descType-------curAct_Btn_id:",descType,curAct_Btn_id);
		huodong_title:setText(""..rewardsNameArr[3]);
		if mCurrAct ~= actId then 
			mCurrAct = actId
		
			if descType == 3 then --幸运转盘
				login_List:removeAllItems();
				login_List1:removeAllItems();
				login_bg:setVisible(false);
				
			elseif descType == 4 then-- 翻牌
				login_List:removeAllItems();
				login_List1:removeAllItems();
				login_bg:setVisible(false);
				cmd = "turnCard:open";
			elseif descType == 5 then-- 投资活动
				cmd = "invest:open";
				login_List:removeAllItems();
				login_List1:removeAllItems();
				login_bg:setVisible(false);
			elseif descType == 2 then --兑换活动
				cmd = "change:open:"..mCurrAct;
			elseif descType == 1 or descType == 0 then
				cmd = "activity:detailUi:"..actId;	
			elseif descType == 6 then-- 炼钻
				login_List:removeAllItems();
				login_List1:removeAllItems();
				login_bg:setVisible(false);
				cmd = "treasure:open";
			elseif descType == 7 then 								--精灵戳戳乐
				login_List:removeAllItems();
				login_List1:removeAllItems();
				login_bg:setVisible(false);
				cmd = "ccl:openActivity:"..mCurrAct;				
			elseif descType == 8 then	--doi Ngoc Rong (man huodong_longhun)
				login_List:removeAllItems();
				login_List1:removeAllItems();
				login_bg:setVisible(false);
				_G.UIManager():getUIViewByName("huodong_longhun"):setUserString("SrcUIName", this:getName());
				_G.UIManager():FireEvent(_G.UE_SHOW, "huodong_longhun");
			end
	
			_G.sendC2SCmd(cmd);
			_G.SuperTools():showDamper_Net(true);
			CMD = cmd;
			if cmd ~= "turnCard:open" then
				_G.UIManager():FireEvent1f(_G.UE_HIDE, 0, "Item_yunyinghuodong_xingyunfanpai");
			end	
			if cmd ~= "treasure:open" then	
				_G.UIManager():FireEvent1f(_G.UE_HIDE, 0, "Item_yunyinghuodong_jubaopen");	
			end
			if cmd ~= "invest:open" then	
				_G.UIManager():FireEvent1f(_G.UE_HIDE, 0, "Item_yunyinghuodong_touzijihua");	
			end
			if cmd ~= "ccl:openActivity:"..mCurrAct then	
				_G.UIManager():FireEvent1f(_G.UE_HIDE, 0, "Item_yunyinghuodong_guaguale");	
			end
		end
end

function updata_Activity_Btn() 																		--定位当前页签
	-- body
	local itemLen = #Activity_Btn;
	_G.print("itemLen:" .. itemLen);
	if itemLen ~= 0 then
		for i = 1,itemLen do
			_G.print("i:" .. i);
			if Activity_Btn[i] ~= nil then
				local name = Activity_Btn[i]:getName();
				_G.print("name" .. name);
				Activity_Btn[i]:setEnabled(true);
			end
		end
	end
end

function zhuejiemian_redpoint_deal() 
	if isRedPoint == true then
		_G.UIManager():FireEvent2f(_G.UE_REAPOINT_UPDATE, 3, 1, "main");
	else
		_G.UIManager():FireEvent2f(_G.UE_REAPOINT_UPDATE, 3, 0, "main");
	end
end

function buttom_bar_isVisible(isture)
	if isture == 1 then
		login_tips:setVisible(true);
		login_dengji:setVisible(true);
		houdong_currLv:setVisible(true);
	elseif isture == 0 then
		login_tips:setVisible(false);
		login_dengji:setVisible(false);
		houdong_currLv:setVisible(false);
	end
end

function activity_time_show(flag,dasc,huodongtype) 				--低栏显示
	-- body
	if flag ~= nil then
		flag = _G.tonumber(flag);
	end
	
	if flag == -1 or flag == nil then
		login_time1:setVisible(true);
		login_time2:setVisible(false);
		login_time3:setVisible(false);
	elseif flag > 0 then
		login_time1:setVisible(false);
		login_time2:setVisible(true);
		login_time3:setVisible(true);
		_G.SuperTools():createCountDown(flag, huodong_Timer, _G.UE_UPDATE, this:getName(), login_time2);
	end 

	huodongtype = _G.tonumber(huodongtype);
	if huodongtype ~= 1 then
		if dasc == nil then
			houdong_currLv:setVisible(true);
			login_tips:setVisible(true);
			login_dengji:setText(_G.TextManager():getText("curlv"));
			local curLv = _G.UserManager():getLevel();
			houdong_currLv:setText(""..curLv);
		else
			houdong_currLv:setVisible(false);
			login_tips:setVisible(false);
			login_dengji:setText(""..dasc);
		end
	end
end