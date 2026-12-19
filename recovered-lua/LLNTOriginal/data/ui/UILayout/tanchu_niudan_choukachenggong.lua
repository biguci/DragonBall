--- for zqy --！


local mType ;
local mBtnType ;
local mMsg = "";
local ndItemLayout = nil;
local Type ;
local isxianshihuoban = false;
local numIconBg = {0,8416,8417,8418,8419}
local cost;
local drawType;
local TicketCount = {};

local rootNode
local ten_text
local one_text
local itemList
local niudan_Logo
local tcknd_rmb
local niudan_effect
local tcknd_btnIcon

function init()	
	rootNode = this:getLayout();
	ten_text = _G.CTypeCast:findText(rootNode, "ten_text");
	one_text = _G.CTypeCast:findText(rootNode, "one_text");
	itemList = _G.CTypeCast:findListView(rootNode, "itemList");
	niudan_Logo =  _G.CTypeCast:findImageView(rootNode, "niudan_Logo");
	tcknd_rmb =  _G.CTypeCast:findText(rootNode, "tcknd_rmb");
	niudan_effect =  _G.CTypeCast:findLayout(rootNode, "niudan_effect");
	tcknd_btnIcon = _G.CTypeCast:findImageView(rootNode, "tcknd_btnIcon");

	local layer = _G.UIManager():getUIViewByName("Item_niudan_choukachenggong"):getLayout():findChildByName("itemLayout");
	ndItemLayout = _G.CTypeCast:cast_Layout(layer);

	TicketCount[0] = "8960";
	TicketCount[1] = "8865";

	niudan_effect:setEnabled(false);


end



function onLuaEvent(_ue, _arg0, _arg1)
	
	if _ue == _G.UE_SHOW then
		mMsg = "";
		initData();		
		niudan_effect:setEnabled(false);
		this:show();
		tcknd_fire_pending_reveal();
	elseif _ue == _G.UE_HIDE then
		this:hide();
	elseif _ue == _G.UE_RECEIVE_BROADCAST then
		
	elseif _ue == _G.UE_UPDATE then
		
	end	
end

function onClick(_sender)
	local name = _sender:getName();
	_G.print("---->name:"..name);
	
	if name == "tcknd_okBtn" then
		this:hide();
		_G.SuperTools():removeAllCountDown(this:getName());
	elseif name == "tcknd_oneBtn" then		
		if mMsg ~= "" then

			--是否播放领取的特效判断
			local zuanshi = _G.tonumber(_G.UserManager():getRmb());
			if (drawType == 3) or (drawType == 4) or (drawType == 7) or (drawType == 8) then
				if zuanshi >= _G.tonumber(cost) then
					_G.AudioManager():playEffect("ui/drawcard");
					niudan_effect:setEnabled(true);
					_G.SuperTools():playUiEffectNode(40068, niudan_effect, this:getName());
					_G.MyTimer():registerAgent("oneKeyForge", "angin_go", this:getName(), 2.2, 1, false);
				else
					angin_go();
				end
			elseif (drawType == 1) or (drawType == 2) or (drawType == 5) or (drawType == 6) then
				if _G.tonumber(cost) > 0 then
					_G.AudioManager():playEffect("ui/drawcard");
					niudan_effect:setEnabled(true);
					_G.SuperTools():playUiEffectNode(40068, niudan_effect, this:getName());
					_G.MyTimer():registerAgent("oneKeyForge", "angin_go", this:getName(), 2.2, 1, false);
				else
					angin_go();
				end
			end
			
			--限时伙伴使用
			_G.print("--- msg:"..mMsg)
			if isxianshihuoban == true then
				_G.CPacketManager:sendC2SCmd("activity:limitedpartner:openui");
			end	
			--this:hide();
		end		
	end
end

function tcknd_fire_pending_reveal()
	if mPendingRevealHero ~= nil then
		_G.UIManager():FireEvent1s(_G.UE_SHOW, mPendingRevealHero, "biangqiang_niudan_huodeyingxiong");
	end
end

function initData()

end

function onLoadJson(_result, _jsonString)
	if _jsonString == nil then
        return;
    end
    if _jsonString == "" then
        return;
    end
    _G.print("_jsonString".._jsonString);
	mJsonString = _jsonString;
	tcknd_update();
	
	this:show();
	tcknd_fire_pending_reveal();
end

function tcknd_update()
	mPendingRevealHero = nil;	
	
	local content = _G.cjson.decode(mJsonString);	

	local _type = _G.tonumber(content["option"])
	drawType = _G.tonumber(content["type"])
	cost = _G.tonumber(content["cost"])
	local itemTab = content["items"]
	local redBag = content["redBag"];
	local leftTicketCount = _G.tonumber(content["leftTicketCount"]);

	if drawType == 6 or drawType == 8 then 
		isxianshihuoban = true;
		local itemNums = 1;
		if drawType == 6 then 
			one_text:setVisible(true);
			ten_text:setVisible(false);
			one_text:setString(_G.TextManager():getText("rmb_take1"))
			tcknd_btnIcon:loadTexture("8289")
			mMsg = "activity:limitedpartner:rmb1"
			itemNums = 1;
		elseif drawType == 8 then 
			one_text:setVisible(true);
			ten_text:setVisible(false);
			one_text:setString(_G.TextManager():getText("rmb_take10"))
			tcknd_btnIcon:loadTexture("8290")
			mMsg = "activity:limitedpartner:rmb10"
			itemNums = 10;	
		end
		itemList:removeAllItems();
		local mNums = {};
		local mIcon = {};
		local mKuang = {};
		local mStar = {};
		local mId = {};
		local mName = {};
		local count;
		for k,v in _G.pairs(itemTab) do
			if k > itemNums then
				return
			end

			local Id = _G.tonumber(v["id"])
			if  drawType == 6 then
		    	count = _G.tonumber(v["count"])
		    elseif drawType == 8 then 
		    	count = _G.tonumber(v["v"])
		    end		
			local starLv = _G.tonumber(v["start"])
			if Id > 10000 then
				local heroData = _G.HeroTable():getItemById(Id);
				local Id = heroData.id
				local name = heroData.name;
				mId[k] = Id;
				if heroData ~= nil then
					local photoId =  heroData.photoId;	
					mNums[k] = count;
					mIcon[k] = photoId;
					mKuang[k] = 0;--还没有接口
					mStar[k] = starLv;	
					mName[k] = name;
				end
			else
				local itemBase = _G.ItemTable():getItemById(Id);--获取物品基础属性
				if itemBase ~= nil then								
					local itemType = itemBase.type;
					local photoId = itemBase.photoId;
				--	local kuangIcon = getItemFrame(itemBase)		
					local name = itemBase.name;	
					local remark = itemBase.useRemark;
					local descr = itemBase.description;
					local salePrice = itemBase.outPrice;
					--local useLv = itemBase:getUseLv();
					local starLv = itemBase.startLv;
					local Id = itemBase.id
					mId[k] = Id;
					mName[k] = name;
					mNums[k] = count;
					mIcon[k] = photoId;
					mKuang[k] = 0;--还没有接口
					mStar[k] = starLv;				
				end	
			end
		end	
		for k=1,#mNums do
			local row = (k-1) / 5;--行
			local col = _G.SuperTools():rem(k-1, 5);--列
			local needItem = nil;
			if col == 0 then				
				local newLayout = _G.SuperTools():buildArrangeLayout(ndItemLayout, 5, 2);
				itemList:pushBackCustomItem(newLayout);
				needItem = newLayout:getChildByName("0");
			else
				needItem = itemList:getItem(row):getChildByName(""..col);
			end
			needItem:setVisible(true);
			needItem:setUserString("id", ""..mId[k]);
			
			local ballList = {};
			for i = 0, 6 do
				ballList[i] = _G.CTypeCast:findImageView(needItem, "star"..(i + 1));
			end
			_G.setBallStar(ballList, mStar[k]);
				
			local kuangIcon = _G.getPinjieColor(mStar[k]);
			local bgIcon = _G.getPinjieBackground(mStar[k]);	
			
			local item_nums = _G.CTypeCast:findTextBMFont(needItem, "nd_item_nums");
			item_nums:setString("x"..mNums[k]);
					
			local item_icon = _G.CTypeCast:findImageView(needItem, "nd_item_icon");
			item_icon:loadTexture(""..mIcon[k]);

			local item_kuang = _G.CTypeCast:findImageView(needItem, "nd_item_kuang");
			item_kuang:loadTexture(""..kuangIcon);

			local item_bg = _G.CTypeCast:findImageView(needItem, "nd_item_bg");
			item_bg:loadTexture(""..bgIcon);

			local item_name = _G.CTypeCast:findText(needItem, "nd_item_name");
			item_name:setString(""..mName[k]);
		end

	else
		local itemNums = 1;
		if _type == 1 then --是装备
			if drawType == 1 then
				mType = 3 
				mBtnType = 5
				itemNums = 1;
			elseif drawType == 2 then
				mType = 1 
				mBtnType = 6
				itemNums = 10;
			elseif drawType == 3 then
				mType = 3 
				mBtnType = 7
				itemNums = 1;
			elseif drawType == 4 then
				mType = 1 
				mBtnType = 8
				itemNums = 10;
			end
		else		
			if drawType == 1 then
				mType = 4 
				mBtnType = 1
				itemNums = 1;
			elseif drawType == 2 then
				mType = 2 
				mBtnType = 2
				itemNums = 10;
			elseif drawType == 3 then
				mType = 4 
				mBtnType = 3
				itemNums = 1;
			elseif drawType == 4 then
				mType = 2 
				mBtnType = 4
				itemNums = 10;
			end
		end
		
		_G.print("------- drawType..."..drawType);
	--	_G.print("------- mType:"..mType.." table size:".._G.table.maxn(itemTab))
		
		local icon = "";
		if mBtnType == 1 or mBtnType == 3 or mBtnType == 5 or mBtnType == 7 then
			one_text:setString(_G.TextManager():getText("niudan_one"))
		else
			ten_text:setString(_G.TextManager():getText("niudan_ten"))
		end	
		if mBtnType == 1 then
			icon = "8289"--"再扭一次"
			mMsg = _G.recruitCmdMap[1]
			one_text:setVisible(true);
			ten_text:setVisible(false);
			niudan_Logo:loadTexture(""..5278);
		elseif mBtnType == 2 then
			icon = "8290"--"再扭十次"
			mMsg = _G.recruitCmdMap[2]
			one_text:setVisible(false);
			ten_text:setVisible(true);
			niudan_Logo:loadTexture(""..5278);
		elseif mBtnType == 3 then
			icon = "8289"
			mMsg = _G.recruitCmdMap[3]
			one_text:setVisible(true);
			ten_text:setVisible(false);
			niudan_Logo:loadTexture(""..5030);
		elseif mBtnType == 4 then
			icon = "8290"
			mMsg = _G.recruitCmdMap[4]
			one_text:setVisible(false);
			ten_text:setVisible(true);
			niudan_Logo:loadTexture(""..5030);
		elseif mBtnType == 5 then
			icon = "8289"
			mMsg = _G.recruitCmdMap[5]
			one_text:setVisible(true);
			ten_text:setVisible(false);
			niudan_Logo:loadTexture(""..5278);
		elseif mBtnType == 6 then
			icon = "8290"
			mMsg = _G.recruitCmdMap[6]
			one_text:setVisible(false);
			ten_text:setVisible(true);
			niudan_Logo:loadTexture(""..5278);
		elseif mBtnType == 7 then
			icon = "8289"
			mMsg = _G.recruitCmdMap[7];
			--特殊处理
			local value = _G.ConfigManager():getLastWishingHeroTId();
			mMsg = mMsg..":"..value;
		
			one_text:setVisible(true);
			ten_text:setVisible(false);
			niudan_Logo:loadTexture(""..5030);
		elseif mBtnType == 8 then
			icon = "8290"
			mMsg = _G.recruitCmdMap[8];
			--特殊处理
			local value = _G.ConfigManager():getLastWishingHeroTId();
			mMsg = mMsg..":"..value;
			
			one_text:setVisible(false);
			ten_text:setVisible(true);
			niudan_Logo:loadTexture(""..5030);
		end
		
		tcknd_btnIcon:loadTexture(icon)	
		tcknd_rmb:setString(""..cost);	

		if leftTicketCount == nil or leftTicketCount == 0 then

		elseif leftTicketCount > 0 then
			local itemBase = _G.ItemTable():getItemById(TicketCount[_type]);
			local photoId = itemBase.photoId;	
			tcknd_rmb:setString(""..leftTicketCount);
			niudan_Logo:loadTexture(""..photoId);
		end
		
		itemList:removeAllItems();
		local mNums = {};
		local mIcon = {};
		local mKuang = {};
		local mStar = {};
		local mId = {};
		local mName = {};
		if mType == 1 or mType == 3 then
			Type = 1
			local mValueHeroId = nil; --@jt
			local mIntelligence = -1;
			for k,v in _G.pairs(itemTab) do
				if k > itemNums then
					return
				end
				local vType = _G.tonumber(v["vType"])
				if vType == 1 then 
					local heroId = _G.tonumber(v["id"])
					--做个判断,抽到指定的英雄,要弹出一个界面
					local curWishingHeroTId = _G.ConfigManager():getLastWishingHeroTId();--当前许愿的英雄模板id
					_G.print("================heroId:"..heroId);
					-- if heroId == curWishingHeroTId then  --指定英雄就是最高级别英雄，不用下面的判断了
					-- 	mValueHeroId = heroId;
					-- else 
													--比较所有英雄模板，找到最高级的(包含关系，所以把if注掉也是可以得)
						curHeroBasicProp = _G.HeroTable():getItemById(heroId);
						if curHeroBasicProp == nil then return end
						if(curHeroBasicProp.isValue == 1 and curHeroBasicProp.intelligence > mIntelligence) then
							mValueHeroId = heroId;
							mIntelligence = curHeroBasicProp.intelligence;
						end
					--end
					
					local count = _G.tonumber(v["count"])
					local starLv = _G.tonumber(v["star"])
					local heroData = _G.HeroTable():getItemById(heroId);
					local Id = heroData.id
					local name = heroData.name;
					mId[k] = Id;
					if heroData ~= nil then
						local photoId =  heroData.photoId;	
						mNums[k] = count;
						mIcon[k] = photoId;
						mKuang[k] = 0;--还没有接口
						mStar[k] = starLv;	
						mName[k] = name;
					end
				elseif vType == 0 then 
					local itemId = _G.tonumber(v["id"])
					local count = _G.tonumber(v["count"])
					local starLv = _G.tonumber(v["star"])
					--local numIcon = _G.getRecruitNumIcon(count)

					local itemBase = _G.ItemTable():getItemById(itemId);--获取物品基础属性
					if itemBase ~= nil then								
						local itemType = itemBase.type;
						local photoId = itemBase.photoId;
					--	local kuangIcon = getItemFrame(itemBase)		
						local name = itemBase.name;	
						local remark = itemBase.useRemark;
						local descr = itemBase.description;
						local salePrice = itemBase.outPrice;
						--local useLv = itemBase:getUseLv();
						local starLv = itemBase.startLv;
						local Id = itemBase.id
						mId[k] = Id;
						mName[k] = name;
						mNums[k] = count;
						mIcon[k] = photoId;
						mKuang[k] = 0;--还没有接口
						mStar[k] = starLv;				
					end
				end
			end
			if(mValueHeroId ~= nil) then
				mPendingRevealHero = mValueHeroId;
			end
		elseif mType == 2 or mType == 4 then
			Type = 0 ;
			for k,v in _G.pairs(itemTab) do
				if k > itemNums then
					return
				end
				
				local itemId = _G.tonumber(v["id"])
				local count = _G.tonumber(v["count"])
				local starLv = _G.tonumber(v["star"])
				--local numIcon = _G.getRecruitNumIcon(count)

				local itemBase = _G.ItemTable():getItemById(itemId);--获取物品基础属性
				if itemBase ~= nil then								
					local itemType = itemBase.type;
					local photoId = itemBase.photoId;
				--	local kuangIcon = getItemFrame(itemBase)		
					local name = itemBase.name;	
					local remark = itemBase.useRemark;
					local descr = itemBase.description;
					local salePrice = itemBase.outPrice;
					--local useLv = itemBase:getUseLv();
					local starLv = itemBase.startLv;
					local Id = itemBase.id
					mId[k] = Id;
					mName[k] = name;
					mNums[k] = count;
					mIcon[k] = photoId;
					mKuang[k] = 0;--还没有接口
					mStar[k] = starLv;				
				end
			end
		end	
		
		for k=1,#mNums do
			local row = (k-1) / 5;--行
			local col = _G.SuperTools():rem(k-1, 5);--列
			local needItem = nil;
			if col == 0 then				
				local newLayout = _G.SuperTools():buildArrangeLayout(ndItemLayout, 5, 2);
				itemList:pushBackCustomItem(newLayout);
				needItem = newLayout:getChildByName("0");
			else
				needItem = itemList:getItem(row):getChildByName(""..col);
			end
			needItem:setVisible(true);

			needItem:setUserString("id", ""..mId[k].."-"..mStar[k]);
			
			local ballList = {};
			for i = 0, 6 do
				ballList[i] = _G.CTypeCast:findImageView(needItem, "star"..(i + 1));
			end
			_G.setBallStar(ballList, mStar[k]);
				
			local kuangIcon = _G.getPinjieColor(mStar[k]);
			local bgIcon = _G.getPinjieBackground(mStar[k]);	

			local item_nums = _G.CTypeCast:findTextBMFont(needItem, "nd_item_nums");
			item_nums:setString("x"..mNums[k]);
			
			local item_IconBg = _G.CTypeCast:findImageView(needItem, "numIconBg");
			local num = _G.tonumber(mNums[k])
			if num == 1 then
				item_IconBg:setVisible(false);
			else
				item_IconBg:setVisible(true);
				item_IconBg:loadTexture(""..numIconBg[num]);
			end
					
			local item_icon = _G.CTypeCast:findImageView(needItem, "nd_item_icon");
			item_icon:loadTexture(""..mIcon[k]);

			local item_kuang = _G.CTypeCast:findImageView(needItem, "nd_item_kuang");
			item_kuang:loadTexture(""..kuangIcon);

			local item_bg = _G.CTypeCast:findImageView(needItem, "nd_item_bg");
			item_bg:loadTexture(""..bgIcon);

			local item_name = _G.CTypeCast:findText(needItem, "nd_item_name");
			item_name:setString(""..mName[k]);
		end
	end	
end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	--_sender 对应list , _touchSender 对应点中的控件 
	local name = _sender:getName();
	if name == "itemList" then
		selectItem(_curIndex);
		tips_onClick( _sender, _curIndex, _touchSender);
	end
end

function selectItem(_row, _col)	
	if _row >= itemList:getItemCount() or _row < 0 then
		return;
	end
	local item = itemList:getItem(_row);
end

function tips_onClick( _sender, _curIndex, _touchSender)
	-- body
	local _curId = itemList:getItem(_curIndex);
	local MyIndex =_touchSender:getUserString("MyIndex");
	local index = _curIndex*5+MyIndex;
	local needItem = itemList:getItem(_curIndex):getChildByName(MyIndex);
	local id = needItem:getUserString("id");
	_G.print("index...."..index..";id..."..id);

	local item_tip = _G.split(id, "-");			
		for i,v in _G.ipairs(item_tip) do
			item_tip[i] = v; 
		end

	if Type == 0 then
		_G.UIManager():FireEvent2s(_G.UE_SHOW, item_tip[1], item_tip[2], "tanchu_tips");
	elseif Type == 1 then
		_G.UIManager():FireEvent2s(_G.UE_SHOW, item_tip[1], item_tip[2], "tanchu_tips");  
	end
end

function angin_go()
	-- body
	niudan_effect:setEnabled(false);
	_G.SuperTools():removeUIEffect(this:getName());
	_G.sendC2SCmd(mMsg);
end