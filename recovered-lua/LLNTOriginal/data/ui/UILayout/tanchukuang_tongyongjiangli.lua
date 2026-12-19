
local mItemBox;
local mType = 0; -- 1 章节奖励
local mParam = {};
local mtitleType = 1
local rewardTab;
local itype = {}
local inum = {}
local itemId = {}
local isqiandao = false;
local myVipLv = 0;
local itemVipLv = {};
local needItem;
local jianli_item_list1
local jianli_item_list2
local tongyongjiangli_yulan
local tongyongjiangli_huode
local tongyongjiangli_yulanText

function init()
	local rootNode = this:getLayout();
	local layer = _G.UIManager():getUIViewByName("Item_jiangli"):getLayout():findChildByName("itemlayout");
	jiangliItem = _G.CTypeCast:cast_Layout(layer);

	tongyongjiangli_yulanText = _G.CTypeCast:findText(rootNode, "tongyongjiangli_yulanText"); 
	jiangli_panel1 = _G.CTypeCast:findLayout(rootNode, "jiangli_panel1");
	tongyongjiangli_huode = _G.CTypeCast:findImageView(rootNode, "tongyongjiangli_huode");
	tongyongjiangli_yulan = _G.CTypeCast:findImageView(rootNode, "tongyongjiangli_yulan");
	jianli_item_list1 = _G.CTypeCast:findListView(rootNode, "jianli_item_list1");
	jianli_item_list2 = _G.CTypeCast:findListView(rootNode, "jianli_item_list2");
	tongyongjiangli_yulan = _G.CTypeCast:findImageView(rootNode, "tongyongjiangli_yulan");
	tongyongjiangli_huode = _G.CTypeCast:findImageView(rootNode, "tongyongjiangli_huode");
	tongyongjiangli_yulanText = _G.CTypeCast:findText(rootNode, "tongyongjiangli_yulanText");

	tongyongjiangli_yulanText:setString(_G.TextManager():getText("rand_award"))
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)
	_G.print("_arg0......................".._arg0);
	if(_ue == _G.UE_SHOW) then
		if _arg0 ~= nil then
			if(_arg1 == 1) then  --修炼 奖励预览用   @jt
				isqiandao = false;
				tck_commonReward_json_deal(_arg0);
				tongyongjiangli_yulanText:setVisible(true);  --逻辑有问题，没有隐藏
				tongyongjiangli_yulan:setVisible(true);
				tongyongjiangli_huode:setVisible(false);
				return;
			elseif _arg1 == 2 then  --刮刮乐宝箱预览用
				curClickBox = _arg2
				showItemYuLan(_arg0);
				tongyongjiangli_yulanText:setVisible(true);  
				tongyongjiangli_yulan:setVisible(true);
				tongyongjiangli_huode:setVisible(false);
				return;
			end

			isqiandao = true;
			_G.print("jianglijiangli-----------------")
			tck_commonReward_json_deal(_arg0)
			tongyongjiangli_yulanText:setVisible(false);
			tongyongjiangli_yulan:setVisible(false);
			tongyongjiangli_huode:setVisible(true);
		end

		

	elseif(_ue == _G.UE_HIDE) then
		this:hide();
	end


end

function onLoadJson(_result, _jsonString)
	_G.print("=============tongyong jiangli loadJson=============");
	isqiandao = false;
	if(_jsonString == nil) then
		return;
	end

	_G.print("jsonString:" .. _jsonString);
	
	tck_commonReward_json_deal(_jsonString)
	tongyongjiangli_yulanText:setVisible(false);
	tongyongjiangli_yulan:setVisible(false);
	tongyongjiangli_huode:setVisible(true);
end

function onClick(_sender)
	local name = _sender:getName();
	_G.print(name)
	if(name == "jiangli_panel1") then
		--this:hide();
		this:close();	
		jianli_item_list1:removeAllItems();
	end
end


--戳戳乐奖励预览
function showItemYuLan(data)
	jianli_item_list1:removeAllItems();
	myVipLv = _G.UserManager():getVipLv();
	local data = _G.cjson.decode(data);
	if curClickBox == 1 then
		rewardTab = data.reward[1]["reward1"]
	elseif curClickBox == 2 then
		rewardTab = data.reward[1]["reward2"]
	elseif curClickBox == 3 then
		rewardTab = data.reward[1]["reward3"]
	end

	local len1 = #rewardTab;
	local contentsize = jianli_item_list2:getSize()
    if len1 == 1 then
	    contentsize.height = 180
	    contentsize.width = 180
	    size = jianli_item_list2:getSize()
	  	jianli_item_list1:setSize(size)
	  	jianli_item_list1:setPositionXY(655,285)
		for i = 0, len1-1  do
			local row = i / 1;
			local col = _G.SuperTools():rem(i, 1);
			needItem = nil;
			local newLayout = nil;
			if col == 0 then
			    newLayout =  _G.SuperTools():buildArrangeLayout(jiangliItem,1,0);
				jianli_item_list1:pushBackCustomItem(newLayout);				
				needItem = newLayout:getChildByName("0");
			else
				needItem = jianli_item_list1:getItem(row):getChildByName(""..col);
				needItem:setVisible(true);
			end
		    jiangli_item_num = _G.CTypeCast:findText(needItem, "jiangli_item_num");
			jianli_item_icon = _G.CTypeCast:findImageView(needItem, "jianli_item_icon");
			item_background = _G.CTypeCast:findImageView(needItem, "item_background");
			item_kuang = _G.CTypeCast:findImageView(needItem, "item_kuang");
			tongyong_deal(i)
		end
	elseif len1 == 2 then
		contentsize.height =160
	    contentsize.width = 340
	    size = jianli_item_list2:getSize()
	  	jianli_item_list1:setSize(size)
	  	jianli_item_list1:setPositionXY(650,285)
	  	for i = 0, len1-1  do
			local row = i / 2;
			local col = _G.SuperTools():rem(i, 2);
			needItem = nil;
			local newLayout = nil;
			if col == 0 then
			    newLayout =  _G.SuperTools():buildArrangeLayout(jiangliItem,2,0);
				jianli_item_list1:pushBackCustomItem(newLayout);				
				needItem = newLayout:getChildByName("0");
			else
				needItem = jianli_item_list1:getItem(row):getChildByName(""..col);
				needItem:setVisible(true);
			end
			jiangli_item_num = _G.CTypeCast:findText(needItem, "jiangli_item_num");
			jianli_item_icon = _G.CTypeCast:findImageView(needItem, "jianli_item_icon");
			item_background = _G.CTypeCast:findImageView(needItem, "item_background");
			item_kuang = _G.CTypeCast:findImageView(needItem, "item_kuang");
			tongyong_deal(i)
		end	
	elseif len1 == 3 then
		_G.print("i have 3 items")
		contentsize.height = 160
	    contentsize.width = 500
	    size = jianli_item_list2:getSize()
	  	jianli_item_list1:setSize(size)
	  	jianli_item_list1:setPositionXY(650,285)
	  	for i = 0, len1-1  do
			local row = i / 3;
			local col = _G.SuperTools():rem(i, 3);
			needItem = nil;
			local newLayout = nil;
			if col == 0 then
			    newLayout =  _G.SuperTools():buildArrangeLayout(jiangliItem,3,0);
				jianli_item_list1:pushBackCustomItem(newLayout);				
				needItem = newLayout:getChildByName("0");
			else
				needItem = jianli_item_list1:getItem(row):getChildByName(""..col);
				needItem:setVisible(true);
			end
			jiangli_item_num = _G.CTypeCast:findText(needItem, "jiangli_item_num");
			jianli_item_icon = _G.CTypeCast:findImageView(needItem, "jianli_item_icon");
			item_background = _G.CTypeCast:findImageView(needItem, "item_background");
			item_kuang = _G.CTypeCast:findImageView(needItem, "item_kuang");
			tongyong_deal(i)
		end
	elseif len1 == 4  then
		local contentsize = jianli_item_list2:getSize()
		contentsize.height = 320
	    contentsize.width = 380
	    size = jianli_item_list2:getSize()
	  	jianli_item_list1:setSize(size)
	  	jianli_item_list1:setPositionXY(670,355)
	  	for i = 0, len1-1  do
			local row = i / 2;
			local col = _G.SuperTools():rem(i, 2);
			needItem = nil;
			local newLayout = nil;
			if col == 0 then
			    newLayout =  _G.SuperTools():buildArrangeLayout(jiangliItem,2,0);
				jianli_item_list1:pushBackCustomItem(newLayout);				
				needItem = newLayout:getChildByName("0");
			else
				needItem = jianli_item_list1:getItem(row):getChildByName(""..col);
				needItem:setVisible(true);
			end
			jiangli_item_num = _G.CTypeCast:findText(needItem, "jiangli_item_num");
			jianli_item_icon = _G.CTypeCast:findImageView(needItem, "jianli_item_icon");
			item_background = _G.CTypeCast:findImageView(needItem, "item_background");
			item_kuang = _G.CTypeCast:findImageView(needItem, "item_kuang");
			tongyong_deal(i)
		end
	elseif len1 == 5 or len1 == 6  then
		local contentsize = jianli_item_list2:getSize()
		contentsize.height = 320
	    contentsize.width = 500
	    size = jianli_item_list2:getSize()
	  	jianli_item_list1:setSize(size)
	  	jianli_item_list1:setPositionXY(655,355)
	  	for i = 0, len1-1  do
			local row = i / 3;
			local col = _G.SuperTools():rem(i, 3);
			needItem = nil;
			local newLayout = nil;
			if col == 0 then
			    newLayout =  _G.SuperTools():buildArrangeLayout(jiangliItem,3,0);
				jianli_item_list1:pushBackCustomItem(newLayout);				
				needItem = newLayout:getChildByName("0");
			else
				needItem = jianli_item_list1:getItem(row):getChildByName(""..col);
				needItem:setVisible(true);
			end
			jiangli_item_num = _G.CTypeCast:findText(needItem, "jiangli_item_num");
			jianli_item_icon = _G.CTypeCast:findImageView(needItem, "jianli_item_icon");
			item_background = _G.CTypeCast:findImageView(needItem, "item_background");
			item_kuang = _G.CTypeCast:findImageView(needItem, "item_kuang");
			tongyong_deal(i)
		end	
	elseif len1 == 7 or len1 == 8  then
		local contentsize = jianli_item_list2:getSize()
		contentsize.height = 320
	    contentsize.width = 660
	    size = jianli_item_list2:getSize()
	  	jianli_item_list1:setSize(size)
	  	jianli_item_list1:setPositionXY(655,355)
	  	for i = 0, len1-1  do
			local row = i / 4;
			local col = _G.SuperTools():rem(i, 4);
			needItem = nil;
			local newLayout = nil;
			if col == 0 then
			    newLayout =  _G.SuperTools():buildArrangeLayout(jiangliItem,4,0);
				jianli_item_list1:pushBackCustomItem(newLayout);				
				needItem = newLayout:getChildByName("0");
			else
				needItem = jianli_item_list1:getItem(row):getChildByName(""..col);
				needItem:setVisible(true);
			end
			jiangli_item_num = _G.CTypeCast:findText(needItem, "jiangli_item_num");
			jianli_item_icon = _G.CTypeCast:findImageView(needItem, "jianli_item_icon");
			item_background = _G.CTypeCast:findImageView(needItem, "item_background");
			item_kuang = _G.CTypeCast:findImageView(needItem, "item_kuang");
			tongyong_deal(i)
		end	
	elseif len1 == 9 or len1 >= 10  then
		local contentsize = jianli_item_list2:getSize()
		contentsize.height = 320
	    contentsize.width = 820
	    size = jianli_item_list2:getSize()
	  	jianli_item_list1:setSize(size)
	  	jianli_item_list1:setPositionXY(655,345)
	  	for i = 0, len1-1  do
			local row = i / 5;
			local col = _G.SuperTools():rem(i, 5);
			needItem = nil;
			local newLayout = nil;
			if col == 0 then
			    newLayout =  _G.SuperTools():buildArrangeLayout(jiangliItem,5,0);
				jianli_item_list1:pushBackCustomItem(newLayout);				
				needItem = newLayout:getChildByName("0");
			else
				needItem = jianli_item_list1:getItem(row):getChildByName(""..col);
				needItem:setVisible(true);
			end
			jiangli_item_num = _G.CTypeCast:findText(needItem, "jiangli_item_num");
			jianli_item_icon = _G.CTypeCast:findImageView(needItem, "jianli_item_icon");
			item_background = _G.CTypeCast:findImageView(needItem, "item_background");
			item_kuang = _G.CTypeCast:findImageView(needItem, "item_kuang");
			tongyong_deal(i)
		end
	end
end

function tck_commonReward_json_deal(_jsonString)
	-- body
	jianli_item_list1:removeAllItems();

    local content = _G.cjson.decode(_jsonString);
    rewardTab = content["reward"]
    --local t = content["t"]  --@jt 没用就删了吧
    --mtitleType = t;
    myVipLv = _G.UserManager():getVipLv();
--[[]
    -- 礼包专用标记
    if mtitleType == 1 then
    	mtitleType = 10
    	jiangli_tips_txt:setText("兑换成功") -- 兑换成功
	elseif mtitleType == 2 then
		jiangli_tips_txt:setText("首充成功") -- 首充成功
    else
    	jiangli_tips_txt:setText("您获得的奖励") -- 您获得的奖励
    end
]]--
	--local scissorStr = getEffectScissor(tck_commonReward_itemBox)
	
	local len1 = #rewardTab;
	-- this:showLog("len = "..len1);
	--if len1 == 1 then 
	--	tck_commonReward_itemBox:setPosition(140,0);
	--else
	--	tck_commonReward_itemBox:setPosition(0,0);
	--end	
	
    --tck_commonReward_releaseItems222() -- 清除数据
    local contentsize = jianli_item_list2:getSize()
    _G.print("x......:"..contentsize.width.."y.........:"..contentsize.height)
    _G.print("len1===================="..len1)
    if  len1 == 1 then
	   contentsize.height = 180
	    contentsize.width = 180
	    size = jianli_item_list2:getSize()
	  	jianli_item_list1:setSize(size)
	  	jianli_item_list1:setPositionXY(650,245)
		for i = 0, len1-1  do
			local row = i / 1;
			local col = _G.SuperTools():rem(i, 1);
			needItem = nil;
			local newLayout = nil;
			if col == 0 then
			    newLayout =  _G.SuperTools():buildArrangeLayout(jiangliItem,1,0);
				jianli_item_list1:pushBackCustomItem(newLayout);				
				needItem = newLayout:getChildByName("0");
			else
				needItem = jianli_item_list1:getItem(row):getChildByName(""..col);
				needItem:setVisible(true);
			end
		    jiangli_item_num = _G.CTypeCast:findText(needItem, "jiangli_item_num");
			jianli_item_icon = _G.CTypeCast:findImageView(needItem, "jianli_item_icon");
			item_background = _G.CTypeCast:findImageView(needItem, "item_background");
			item_kuang = _G.CTypeCast:findImageView(needItem, "item_kuang");
			tongyong_deal(i)
		end
	elseif len1 == 2 then
		contentsize.height =160
	    contentsize.width = 340
	    size = jianli_item_list2:getSize()
	  	jianli_item_list1:setSize(size)
	  	jianli_item_list1:setPositionXY(650,245)
	  	for i = 0, len1-1  do
			local row = i / 2;
			local col = _G.SuperTools():rem(i, 2);
			needItem = nil;
			local newLayout = nil;
			if col == 0 then
			    newLayout =  _G.SuperTools():buildArrangeLayout(jiangliItem,2,0);
				jianli_item_list1:pushBackCustomItem(newLayout);				
				needItem = newLayout:getChildByName("0");
			else
				needItem = jianli_item_list1:getItem(row):getChildByName(""..col);
				needItem:setVisible(true);
			end
			jiangli_item_num = _G.CTypeCast:findText(needItem, "jiangli_item_num");
			jianli_item_icon = _G.CTypeCast:findImageView(needItem, "jianli_item_icon");
			item_background = _G.CTypeCast:findImageView(needItem, "item_background");
			item_kuang = _G.CTypeCast:findImageView(needItem, "item_kuang");
			tongyong_deal(i)
		end	
	elseif len1 == 3 then
		_G.print("i have 3 items")
		contentsize.height = 160
	    contentsize.width = 500
	    size = jianli_item_list2:getSize()
	  	jianli_item_list1:setSize(size)
	  	jianli_item_list1:setPositionXY(650,245)
	  	for i = 0, len1-1  do
			local row = i / 3;
			local col = _G.SuperTools():rem(i, 3);
			needItem = nil;
			local newLayout = nil;
			if col == 0 then
			    newLayout =  _G.SuperTools():buildArrangeLayout(jiangliItem,3,0);
				jianli_item_list1:pushBackCustomItem(newLayout);				
				needItem = newLayout:getChildByName("0");
			else
				needItem = jianli_item_list1:getItem(row):getChildByName(""..col);
				needItem:setVisible(true);
			end
			jiangli_item_num = _G.CTypeCast:findText(needItem, "jiangli_item_num");
			jianli_item_icon = _G.CTypeCast:findImageView(needItem, "jianli_item_icon");
			item_background = _G.CTypeCast:findImageView(needItem, "item_background");
			item_kuang = _G.CTypeCast:findImageView(needItem, "item_kuang");
			tongyong_deal(i)
		end
	elseif len1 == 4  then
		local contentsize = jianli_item_list2:getSize()
		contentsize.height = 320
	    contentsize.width = 380
	    size = jianli_item_list2:getSize()
	  	jianli_item_list1:setSize(size)
	  	jianli_item_list1:setPositionXY(650,300)
	  	for i = 0, len1-1  do
			local row = i / 2;
			local col = _G.SuperTools():rem(i, 2);
			needItem = nil;
			local newLayout = nil;
			if col == 0 then
			    newLayout =  _G.SuperTools():buildArrangeLayout(jiangliItem,2,0);
				jianli_item_list1:pushBackCustomItem(newLayout);				
				needItem = newLayout:getChildByName("0");
			else
				needItem = jianli_item_list1:getItem(row):getChildByName(""..col);
				needItem:setVisible(true);
			end
			jiangli_item_num = _G.CTypeCast:findText(needItem, "jiangli_item_num");
			jianli_item_icon = _G.CTypeCast:findImageView(needItem, "jianli_item_icon");
			item_background = _G.CTypeCast:findImageView(needItem, "item_background");
			item_kuang = _G.CTypeCast:findImageView(needItem, "item_kuang");
			tongyong_deal(i)
		end
	elseif len1 == 5 or len1 == 6  then
		local contentsize = jianli_item_list2:getSize()
		contentsize.height = 320
	    contentsize.width = 500
	    size = jianli_item_list2:getSize()
	  	jianli_item_list1:setSize(size)
	  	jianli_item_list1:setPositionXY(650,300)
	  	for i = 0, len1-1  do
			local row = i / 3;
			local col = _G.SuperTools():rem(i, 3);
			needItem = nil;
			local newLayout = nil;
			if col == 0 then
			    newLayout =  _G.SuperTools():buildArrangeLayout(jiangliItem,3,0);
				jianli_item_list1:pushBackCustomItem(newLayout);				
				needItem = newLayout:getChildByName("0");
			else
				needItem = jianli_item_list1:getItem(row):getChildByName(""..col);
				needItem:setVisible(true);
			end
			jiangli_item_num = _G.CTypeCast:findText(needItem, "jiangli_item_num");
			jianli_item_icon = _G.CTypeCast:findImageView(needItem, "jianli_item_icon");
			item_background = _G.CTypeCast:findImageView(needItem, "item_background");
			item_kuang = _G.CTypeCast:findImageView(needItem, "item_kuang");
			tongyong_deal(i)
		end	
	elseif len1 == 7 or len1 == 8  then
		local contentsize = jianli_item_list2:getSize()
		contentsize.height = 320
	    contentsize.width = 660
	    size = jianli_item_list2:getSize()
	  	jianli_item_list1:setSize(size)
	  	jianli_item_list1:setPositionXY(650,300)
	  	for i = 0, len1-1  do
			local row = i / 4;
			local col = _G.SuperTools():rem(i, 4);
			needItem = nil;
			local newLayout = nil;
			if col == 0 then
			    newLayout =  _G.SuperTools():buildArrangeLayout(jiangliItem,4,0);
				jianli_item_list1:pushBackCustomItem(newLayout);				
				needItem = newLayout:getChildByName("0");
			else
				needItem = jianli_item_list1:getItem(row):getChildByName(""..col);
				needItem:setVisible(true);
			end
			jiangli_item_num = _G.CTypeCast:findText(needItem, "jiangli_item_num");
			jianli_item_icon = _G.CTypeCast:findImageView(needItem, "jianli_item_icon");
			item_background = _G.CTypeCast:findImageView(needItem, "item_background");
			item_kuang = _G.CTypeCast:findImageView(needItem, "item_kuang");
			tongyong_deal(i)
		end	
	elseif len1 == 9 or len1 >= 10  then
		local contentsize = jianli_item_list2:getSize()
		contentsize.height = 250
	    contentsize.width = 820
	    size = jianli_item_list2:getSize()
	  	jianli_item_list1:setSize(size)
	  	jianli_item_list1:setPositionXY(650,300)
	  	for i = 0, len1-1  do
			local row = i / 5;
			local col = _G.SuperTools():rem(i, 5);
			needItem = nil;
			local newLayout = nil;
			if col == 0 then
			    newLayout =  _G.SuperTools():buildArrangeLayout(jiangliItem,5,0);
				jianli_item_list1:pushBackCustomItem(newLayout);				
				needItem = newLayout:getChildByName("0");
			else
				needItem = jianli_item_list1:getItem(row):getChildByName(""..col);
				needItem:setVisible(true);
			end
			jiangli_item_num = _G.CTypeCast:findText(needItem, "jiangli_item_num");
			jianli_item_icon = _G.CTypeCast:findImageView(needItem, "jianli_item_icon");
			item_background = _G.CTypeCast:findImageView(needItem, "item_background");
			item_kuang = _G.CTypeCast:findImageView(needItem, "item_kuang");
			tongyong_deal(i)
		end
	end
end


function tongyong_deal(i)
    	itype[i+1] = rewardTab[i+1]["t"]
    	inum[i+1] = rewardTab[i+1]["v"]
    	itemId[i+1] = rewardTab[i+1]["id"]
    	if isqiandao == true then
    		itemVipLv[i+1] = rewardTab[i+1]["vipLv"]
    		if itemVipLv[i+1] > 0 then
    			if myVipLv >= itemVipLv[i+1] then
    				inum[i+1] = inum[i+1]*2;
    			end	
    		end	
    	end	
    	if itemId[i+1] == nil then
    		itemId[i+1] = 0
    	end

    	if(itype[i+1] == 1) then
    		--nothing
    	else
	    	if inum[i+1] > 10000 then
	    		local tmp = _G.math.ceil(inum[i+1]/10000).. _G.TextManager():getText("ten_thousand");
	    		inum[i+1] = tmp 
	    	end	
	    end

		local isBool = true;
		
		--local moneyIcon = wupinTypeIcon[t] -- 为nil说明是道具
		--_G.print("type......................-----------"..t);

    	if itype[i+1] == 4 then --道具
			
			local itemBase = _G.ItemTable():getItemById(itemId[i+1]);--获取物品基础属性;
			local photoId = itemBase.photoId;
			local startlv = itemBase.startLv;
			_G.print("startlv------------------"..startlv)
			local mitembgId = _G.getPinjieBackground(startlv);
			_G.print("mitembgId------------------"..mitembgId)
			local mitemkuangId = _G.getPinjieColor(startlv);
			item_background:loadTexture(mitembgId)
			item_kuang:loadTexture(mitemkuangId)
			--local frameIcon = getItemFrame(itemBase)
			jianli_item_icon:loadTexture(photoId)
			jiangli_item_num:setText("x"..inum[i+1])
			needItem:setUserString("itemId",""..itemId[i+1]);
		elseif 	itype[i+1] == 0 then --金币
			local itemId = 8717
			local itemBase = _G.ItemTable():getItemById(itemId);
			local startLv = itemBase.startLv;
			local kuangIcon = _G.getPinjieColor(startLv);
			local bgIcon = _G.getPinjieBackground(startLv);
			item_background:loadTexture(bgIcon)
			item_kuang:loadTexture(kuangIcon)
			jianli_item_icon:loadTexture("5044")
			jiangli_item_num:setText("x"..inum[i+1])
			needItem:setUserString("itemId", ""..0);
		elseif 	itype[i+1] == 1 then --钻石
			local itemId = 8719
			local itemBase = _G.ItemTable():getItemById(itemId);
			local startLv = itemBase.startLv;
			local kuangIcon = _G.getPinjieColor(startLv);
			local bgIcon = _G.getPinjieBackground(startLv);
			item_background:loadTexture(bgIcon)
			item_kuang:loadTexture(kuangIcon)
			jianli_item_icon:loadTexture("5030")
			jiangli_item_num:setText("x"..inum[i+1])
			needItem:setUserString("itemId", ""..1);	
		elseif itype[i+1] == 2 then --经验
			local itemId = 8720
			local itemBase = _G.ItemTable():getItemById(itemId);
			local startLv = itemBase.startLv;
			local kuangIcon = _G.getPinjieColor(startLv);
			local bgIcon = _G.getPinjieBackground(startLv);
			item_background:loadTexture(bgIcon)
			item_kuang:loadTexture(kuangIcon)
			jianli_item_icon:loadTexture("".._G.wupinTypeIcon[2])
			jiangli_item_num:setText("x"..inum[i+1])
			needItem:setUserString("itemId", ""..itemId);	
		elseif itype[i+1] == 5 then --英雄	
			--isBool = false;
			local start = rewardTab[i+1]["s"];
			local heroId = rewardTab[i+1]["v"];
			local heroData = _G.HeroTable():getItemById(heroId);
			v = rewardTab[i+1]["n"];
			if heroData == nil then --表示是从转盘来
				itemId = rewardTab[i+1]['id'];
				heroData = _G.HeroTable():getItemById(itemId);	
				start = rewardTab[i+1]["start"]
				v = rewardTab[i+1]["v"];
			end
			local mitembgId = _G.getPinjieBackground(start);
			local mitemkuangId = _G.getPinjieColor(start);
			item_background:loadTexture(mitembgId)
			item_kuang:loadTexture(mitemkuangId)
			photoId = heroData.photoId;
			--local xingji = heroData:getStartLv();			
			--local frameIcon = getPinjieColor(start)
			jianli_item_icon:loadTexture(photoId)
			jiangli_item_num:setText("x"..v)
			needItem:setUserString("itemId",""..heroId);
			needItem:setUserString("star",""..start)
		elseif itype[i+1] == 8 then --徽章
			jianli_item_icon:loadTexture("5203")
			local itemId = 8721
			local itemBase = _G.ItemTable():getItemById(itemId);
			local startLv = itemBase.startLv;
			local kuangIcon = _G.getPinjieColor(startLv);
			local bgIcon = _G.getPinjieBackground(startLv);
			item_background:loadTexture(bgIcon)
			item_kuang:loadTexture(kuangIcon)
			jiangli_item_num:setText("x"..inum[i+1])
			needItem:setUserString("itemId", ""..8);
		elseif itype[i+1] == 9 then --斗士币/宇宙货币
			local itemId = 8722;
			local itemBase = _G.ItemTable():getItemById(itemId);
			local startLv = itemBase.startLv;
			local kuangIcon = _G.getPinjieColor(startLv);
			local bgIcon = _G.getPinjieBackground(startLv);
			item_background:loadTexture(bgIcon)
			item_kuang:loadTexture(kuangIcon)
			jianli_item_icon:loadTexture("5264")
			jiangli_item_num:setText("x"..inum[i+1])
			needItem:setUserString("itemId", ""..9);
		elseif itype[i+1] == 3 then --体力
			jianli_item_icon:loadTexture("5031")
			jiangli_item_num:setText("x"..inum[i+1])
			needItem:setUserString("itemId", ""..2);
		elseif itype[i+1] == 10 then -- 联盟币
			local itemId = 8772;
			local itemBase = _G.ItemTable():getItemById(itemId);
			local startLv = itemBase.startLv;
			local kuangIcon = _G.getPinjieColor(startLv);
			local bgIcon = _G.getPinjieBackground(startLv);
			item_background:loadTexture(bgIcon)
			item_kuang:loadTexture(kuangIcon)
			jianli_item_icon:loadTexture("5286")
			jiangli_item_num:setText("x"..inum[i+1])
			needItem:setUserString("itemId", ""..8772);	
		elseif itype[i+1] == 17 then --星球探索积分
			jianli_item_icon:loadTexture("5612")
			jiangli_item_num:setText("x"..inum[i+1])
			needItem:setUserString("itemId", ""..8040);
		elseif itype[i+1] == 12 then --好友技能

		elseif 	itype[i+1] == 13 then --活跃度
			return;
		else
			if moneyIcon == nil then
				-- this:showLog("--- 类型错误:"..t)
				moneyIcon = "1017"
				t = 0
			end		
			
		end	
		this:show();	
		jianli_item_list1:jumpToTop();
end

function selectItem(_row)
		if _row >= jianli_item_list1:getItemCount() or _row < 0 then
			return;
		end
		local item = jianli_item_list1:getItem(_row);
end


function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	--_sender 对应list , _touchSender 对应点中的控件 
	local name = _sender:getName();
	_G.print(name)
	if name == "jianli_item_list1" then
		--selectItem(_curIndex);
		Jiangli_onClick( _sender, _curIndex, _touchSender);
	end
end

function Jiangli_onClick( _sender , _curIndex , _touchSender)
	local _curId = jianli_item_list1:getItem(_curIndex);
	local MyIndex = _touchSender:getUserString("MyIndex");
	needItem = jianli_item_list1:getItem(_curIndex):getChildByName(MyIndex);
	local itemId = needItem:getUserString("itemId");
	local star = needItem:getUserString("star");
	if star == nil then 
		_G.UIManager():FireEvent1s(_G.UE_SHOW, itemId, "tanchu_tips");
	else 
		_G.UIManager():FireEvent2s(_G.UE_SHOW, itemId, star,"tanchu_tips");
	end	
end

